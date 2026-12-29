#!/usr/bin/env bash
set -euo pipefail
source "${1:-deploy/modele.env}"
LLM_DIR=${LLM_DIR:-/opt/llm}
NOM="$MODEL_NOM:$MODEL_VERSION"
FICHIER="$LLM_DIR/model-${MODEL_NOM}-${MODEL_VERSION}-${MODEL_SHA256}.gguf"
CONTENEUR="/tmp/model-${MODEL_SHA256}.gguf"
compose() { (cd "$LLM_DIR" && docker compose "$@"); }

echo "Modèle demandé : $NOM"
if compose exec -T ollama ollama list | awk -v nom="$NOM" '$1 == nom { found=1 } END { exit !found }'; then
  echo "Déjà présent dans Ollama : rien à télécharger"
else
  echo "Téléchargement : $MODEL_S3"
  if [ ! -e "$FICHIER" ]; then
    aws s3 cp "$MODEL_S3" "$FICHIER" --no-progress
  fi
  sha256sum "$FICHIER"
  echo "$MODEL_SHA256  $FICHIER" | sha256sum -c -
  if ! compose exec -T ollama test -f "$CONTENEUR"; then
    compose cp "$FICHIER" "ollama:$CONTENEUR"
  fi
  compose exec -T ollama sh -c 'echo "$1  $2" | sha256sum -c -' sh "$MODEL_SHA256" "$CONTENEUR"
  compose exec -T ollama ollama show --modelfile llama3.2:3b |
    awk -v path="$CONTENEUR" '/^FROM / {print "FROM " path; next} /^LICENSE/ {exit} !/^#/ {print}' |
    compose exec -T ollama ollama create "$NOM" -f /dev/stdin
fi

case "$SYSTEM_PROMPT" in *'"'*) echo "SYSTEM_PROMPT contient un guillemet double"; exit 1;; esac
if grep -q '^MODEL=' "$LLM_DIR/.env"; then
  sed -i "s|^MODEL=.*|MODEL=$NOM|" "$LLM_DIR/.env"
else
  printf '\nMODEL=%s\n' "$NOM" >> "$LLM_DIR/.env"
fi
sed -i '/^SYSTEM_PROMPT=/d' "$LLM_DIR/.env"
printf 'SYSTEM_PROMPT="%s"\n' "$SYSTEM_PROMPT" >> "$LLM_DIR/.env"
echo "Application configurée sur $NOM"
