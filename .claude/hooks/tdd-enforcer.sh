#!/bin/bash
# Hook: tdd-enforcer.sh
# Evento: PreToolUse (Write, Edit)
# Exige teste antes de implementação no core/

set -e

TOOL_NAME="$1"
TOOL_INPUT="$2"
FILE_PATH=$(echo "$TOOL_INPUT" | jq -r '.file_path // ""' 2>/dev/null || echo "")

# Só aplica no core/ do Merreis
if [[ "$FILE_PATH" != *"/core/"* ]]; then
    exit 0
fi

# Se é arquivo de teste, permite
if [[ "$FILE_PATH" == *"_test.py" ]] || [[ "$FILE_PATH" == *"test_"* ]] || [[ "$FILE_PATH" == *"/tests/"* ]]; then
    exit 0
fi

# Se é arquivo de implementação (models.py, store.py, fetcher.py, etc.), verifica se teste existe
IMPL_FILE=$(basename "$FILE_PATH")
TEST_FILE="test_${IMPL_FILE}"
TEST_PATH=$(dirname "$FILE_PATH")/../tests/$TEST_FILE

if [[ ! -f "$TEST_PATH" ]]; then
    echo "❌ TDD: Teste não encontrado para $FILE_PATH. Crie $TEST_PATH primeiro." >&2
    exit 2
fi

exit 0
