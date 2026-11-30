#!/bin/bash
# Hook: lint-format.sh
# Evento: PostToolUse (Write, Edit)
# Ruff + Black auto no core/

set -e

TOOL_NAME="$1"
TOOL_INPUT="$2"
FILE_PATH=$(echo "$TOOL_INPUT" | jq -r '.file_path // ""' 2>/dev/null || echo "")

# Só aplica em arquivos Python do core/
if [[ "$FILE_PATH" != *"/core/"* ]] || [[ "$FILE_PATH" != *.py ]]; then
    exit 0
fi

# Rodar ruff fix
ruff check --fix "$FILE_PATH" 2>/dev/null || true
# Rodar black
black "$FILE_PATH" 2>/dev/null || true

exit 0
