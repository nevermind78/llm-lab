#!/usr/bin/env bash
# Déploie le modèle déclaré dans deploy/modele.env sur l'instance EC2.
set -Eeuo pipefail

PROFILE="${1:-deploy/modele.env}"
REPO_DIR="$(pwd)"
LLM_DIR="${LLM_DIR:-/opt/llm}"
[[ -f "$PROFILE" ]] || { echo "Profil introuvable: $PROFILE" >&2; exit 2; }
# shellcheck disable=SC1090
source "$PROFILE"

: "${MODEL_NOM:?MODEL_NOM manquant}"
: "${MODEL_VERSION:?MODEL_VERSION manquant}"
: "${MODEL_S3:?MODEL_S3 manquant}"
: "${MODEL_SHA256:?MODEL_SHA256 manquant}"
: "${SYSTEM_PROMPT:?SYSTEM_PROMPT manquant}"

[[ "$MODEL_NOM" =~ ^[a-z0-9][a-z0-9._-]{0,63}$ ]] || { echo "MODEL_NOM invalide" >&2; exit 2; }
[[ "$MODEL_VERSION" =~ ^v[0-9]+$ ]] || { echo "MODEL_VERSION invalide (ex: v1)" >&2; exit 2; }
[[ "$MODEL_S3" == s3://*/"$MODEL_NOM"/"$MODEL_VERSION"/model.gguf ]] || { echo "MODEL_S3 doit suivre s3://bucket/NOM/VERSION/model.gguf" >&2; exit 2; }
[[ "$MODEL_SHA256" =~ ^[a-fA-F0-9]{64}$ ]] || { echo "MODEL_SHA256 doit contenir 64 caractères hexadécimaux" >&2; exit 2; }
[[ "$SYSTEM_PROMPT" != *'"'* && "$SYSTEM_PROMPT" != *$'\n'* ]] || { echo "SYSTEM_PROMPT ne doit contenir ni guillemet double ni nouvelle ligne" >&2; exit 2; }
[[ -d "$LLM_DIR" && -f "$LLM_DIR/docker-compose.yml" && -f "$LLM_DIR/.env" ]] || {
  echo "Installation Ollama incomplète dans $LLM_DIR" >&2; exit 2;
}

MODEL_TAG="$MODEL_NOM:$MODEL_VERSION"
TEMP_FILE="$LLM_DIR/.modele-en-cours.gguf"
trap 'rm -f "$TEMP_FILE"' EXIT
cd "$LLM_DIR"
ollama() { docker compose exec -T ollama ollama "$@"; }

echo "== Modèle demandé : $MODEL_TAG"
if ollama list | awk 'NR>1 {print $1}' | grep -Fxq "$MODEL_TAG"; then
  echo "Déjà présent dans Ollama : rien à télécharger"
else
  echo "== 1/3 Téléchargement depuis le registre : $MODEL_S3"
  aws s3 cp "$MODEL_S3" "$TEMP_FILE" --no-progress
  echo "== 2/3 Vérification SHA-256"
  echo "$MODEL_SHA256  $TEMP_FILE" | sha256sum --check -
  echo "== 3/3 Création dans Ollama"
  docker compose cp "$TEMP_FILE" ollama:/tmp/modele.gguf
  docker compose cp "$REPO_DIR/finetune/creer_modele.sh" ollama:/tmp/creer_modele.sh
  docker compose exec -T ollama sh /tmp/creer_modele.sh /tmp/modele.gguf "$MODEL_TAG"
fi

# Mise à jour du .env uniquement après téléchargement/vérification/création réussis.
ENV_FILE="$LLM_DIR/.env"
TMP_ENV="$(mktemp "$LLM_DIR/.env.XXXXXX")"
trap 'rm -f "$TEMP_FILE" "$TMP_ENV"' EXIT
cp "$ENV_FILE" "$TMP_ENV"
if grep -q '^MODEL=' "$TMP_ENV"; then
  sed -i "s|^MODEL=.*|MODEL=$MODEL_TAG|" "$TMP_ENV"
else
  printf 'MODEL=%s\n' "$MODEL_TAG" >> "$TMP_ENV"
fi
sed -i '/^SYSTEM_PROMPT=/d' "$TMP_ENV"
printf 'SYSTEM_PROMPT="%s"\n' "$SYSTEM_PROMPT" >> "$TMP_ENV"
chmod --reference="$ENV_FILE" "$TMP_ENV"
mv "$TMP_ENV" "$ENV_FILE"
echo "Fichier .env mis à jour pour $MODEL_TAG"
