#!/usr/bin/env bash
set -euo pipefail

# Import one URL into Eagle via MCP.
# Supports Pinterest pin page URL by resolving to direct i.pinimg.com image URL.

if ! command -v curl >/dev/null 2>&1; then
  echo "error: curl is required" >&2
  exit 1
fi

if ! command -v rg >/dev/null 2>&1; then
  echo "error: rg (ripgrep) is required" >&2
  exit 1
fi

INPUT_URL="${1:-}"
NAME="${2:-}"
TAGS_CSV="${3:-pinterest,mcp-import}"
MCP_URL="${EAGLE_MCP_URL:-http://127.0.0.1:41596/mcp}"

if [[ -z "$INPUT_URL" ]]; then
  echo "usage: scripts/import-to-eagle-mcp.sh <url> [name] [tags_csv]" >&2
  exit 1
fi

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  printf '%s' "$s"
}

if [[ "$INPUT_URL" =~ pinterest\.(com|[a-z]{2})/pin/ ]]; then
  RESOLVED_URL="$(curl -sS --max-time 30 "https://r.jina.ai/http://${INPUT_URL#https://}" \
    | rg -o 'https://i\.pinimg\.com[^ )"?]+' \
    | head -n 1 || true)"
else
  RESOLVED_URL="$INPUT_URL"
fi

if [[ -z "$RESOLVED_URL" ]]; then
  echo "error: failed to resolve image url from input" >&2
  exit 1
fi

if [[ -z "$NAME" ]]; then
  NAME="import-$(date +%s)"
fi

TAGS_JSON=""
IFS=',' read -r -a TAGS <<< "$TAGS_CSV"
for t in "${TAGS[@]}"; do
  t="$(echo "$t" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [[ -z "$t" ]] && continue
  if [[ -n "$TAGS_JSON" ]]; then
    TAGS_JSON+=","
  fi
  TAGS_JSON+="\"$(json_escape "$t")\""
done
TAGS_JSON="[${TAGS_JSON}]"

PAYLOAD="$(cat <<JSON
{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"item_add","arguments":{"items":[{"source":{"type":"url","url":"$(json_escape "$RESOLVED_URL")","website":"$(json_escape "$INPUT_URL")"},"name":"$(json_escape "$NAME")","tags":$TAGS_JSON}]}}}
JSON
)"

RESPONSE="$(curl -sS --max-time 30 -X POST "$MCP_URL" \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d "$PAYLOAD")"

echo "$RESPONSE"
