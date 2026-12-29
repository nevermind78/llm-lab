#!/usr/bin/env bash
# Deploy a model described by an env file on the existing llm-lab host.
# This script never deletes AWS resources or existing Ollama models.
set -Eeuo pipefail

PROFILE="${1:-deploy/modele.env}"
LLM_DIR="${LLM_DIR:-/opt/llm}"
WORK_FILE="$LLM_DIR/.modele-en-cours.gguf"
CONTAINER_FILE="/tmp/modele-en-cours.gguf"

fail() { echo "ERROR: $*" >&2; exit 1; }
[[ -f "$PROFILE" ]] || fail "Profile not found: $PROFILE"
[[ -d "$LLM_DIR" ]] || fail "Application directory not found: $LLM_DIR"
command -v aws >/dev/null || fail "AWS CLI is required"
command -v sha256sum >/dev/null || fail "sha256sum is required"

# shellcheck disable=SC1090
source "$PROFILE"
: "${MODEL_NOM:?MODEL_NOM is required}"
: "${MODEL_VERSION:?MODEL_VERSION is required}"
: "${MODEL_S3:?MODEL_S3 is required}"
: "${MODEL_SHA256:?MODEL_SHA256 is required}"
: "${SYSTEM_PROMPT:?SYSTEM_PROMPT is required}"

[[ "$MODEL_NOM" =~ ^[a-zA-Z0-9_-]{1,50}$ ]] || fail "Invalid MODEL_NOM"
[[ "$MODEL_VERSION" =~ ^v[0-9]+$ ]] || fail "Invalid MODEL_VERSION"
[[ "$MODEL_S3" =~ ^s3://[a-z0-9.-]+/[a-zA-Z0-9_./-]+$ ]] || fail "Invalid MODEL_S3"
[[ "$MODEL_SHA256" =~ ^[a-fA-F0-9]{64}$ ]] || fail "MODEL_SHA256 must be 64 hex characters"
[[ "$SYSTEM_PROMPT" != *'"'* ]] || fail 'SYSTEM_PROMPT must not contain a double quote'

MODEL_TAG="$MODEL_NOM:$MODEL_VERSION"
OLLAMA() { (cd "$LLM_DIR" && docker compose exec -T ollama ollama "$@"); }

cleanup() { rm -f "$WORK_FILE"; }
trap cleanup EXIT

echo "== Requested model: $MODEL_TAG"
if OLLAMA list | awk 'NR>1 {print $1}' | grep -Fxq "$MODEL_TAG"; then
  echo "Already present in Ollama; download skipped."
else
  echo "== Downloading model from $MODEL_S3"
  aws s3 cp "$MODEL_S3" "$WORK_FILE" --no-progress
  echo "== Verifying SHA-256"
  printf '%s  %s\n' "$MODEL_SHA256" "$WORK_FILE" | sha256sum -c -
  echo "== Copying model into Ollama container"
  (cd "$LLM_DIR" && docker compose cp "$WORK_FILE" "ollama:$CONTAINER_FILE")
  echo "== Creating versioned Ollama model"
  OLLAMA create "$MODEL_TAG" -f /tmp/Modelfile 2>/dev/null && true
  # Use the repository's canonical model-creation script and its pinned base model.
  (cd "$LLM_DIR" && docker compose cp "$PWD/finetune/creer_modele.sh" ollama:/tmp/creer_modele.sh)
  OLLAMA sh /tmp/creer_modele.sh "$CONTAINER_FILE" "$MODEL_TAG"
fi

ENV_FILE="$LLM_DIR/.env"
[[ -f "$ENV_FILE" ]] || fail "Missing $ENV_FILE; refusing to create an incomplete runtime config"
TMP_ENV="$(mktemp)"
grep -v -E '^(MODEL|SYSTEM_PROMPT)=' "$ENV_FILE" > "$TMP_ENV" || true
printf 'MODEL=%s\nSYSTEM_PROMPT="%s"\n' "$MODEL_TAG" "$SYSTEM_PROMPT" >> "$TMP_ENV"
install -m 600 "$TMP_ENV" "$ENV_FILE"
rm -f "$TMP_ENV"
echo "Model profile applied. The caller must restart the app and verify /api/health."
