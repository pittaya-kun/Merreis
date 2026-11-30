#!/bin/bash
# Hook: log-evidence.sh
# Evento: PostToolUse (WebFetch, WebSearch)
# Loga evidência: URL, query, timestamp, hash

set -e

TOOL_NAME="$1"
TOOL_INPUT="$2"
TOOL_OUTPUT="$3"

LOG_DIR="/Users/Pittaya/Documents/Craudio/Guia de compras/.claude/logs"
mkdir -p "$LOG_DIR"

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
LOG_FILE="$LOG_DIR/evidence_$(date -u +"%Y%m%d").jsonl"

# Extrair URL e query do input
URL=$(echo "$TOOL_INPUT" | jq -r '.url // .query // ""' 2>/dev/null || echo "")
QUERY=$(echo "$TOOL_INPUT" | jq -r '.query // ""' 2>/dev/null || echo "")

# Calcular hash do output (primeiros 5000 chars)
HASH=$(echo "$TOOL_OUTPUT" | head -c 5000 | sha256sum | cut -d' ' -f1)

# Criar entry JSON
jq -n \
    --arg timestamp "$TIMESTAMP" \
    --arg tool "$TOOL_NAME" \
    --arg url "$URL" \
    --arg query "$QUERY" \
    --arg hash "$HASH" \
    '{timestamp: $timestamp, tool: $tool, url: $url, query: $query, evidence_hash: $hash}' \
    >> "$LOG_FILE"

exit 0
