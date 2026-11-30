#!/bin/bash
# Hook: test-on-stop.sh
# Evento: Stop
# Roda pytest antes de finalizar

set -e

PROJECT_ROOT="/Users/Pittaya/Documents/Craudio/Guia de compras"

if [[ -f "$PROJECT_ROOT/pyproject.toml" ]] || [[ -f "$PROJECT_ROOT/requirements.txt" ]]; then
    cd "$PROJECT_ROOT"
    python -m pytest core/ -v --tb=short 2>&1 | tail -20
fi

exit 0
