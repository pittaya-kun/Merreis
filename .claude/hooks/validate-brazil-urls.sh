#!/bin/bash
# Hook: validate-brazil-urls.sh
# Evento: PreToolUse (WebFetch, WebSearch, Bash)
# Bloqueia domínios não-BR / phishing para pesquisa de ofertas

set -e

TOOL_NAME="$1"
TOOL_INPUT="$2"

# Extrair URL do input JSON
URL=$(echo "$TOOL_INPUT" | jq -r '.url // .command // ""' 2>/dev/null || echo "")

if [[ -z "$URL" ]]; then
    exit 0
fi

# Lista de domínios permitidos (BR + comparadores confiáveis)
ALLOWED_DOMAINS=(
    "amazon.com.br"
    "mercadolivre.com.br"
    "magazineluiza.com.br"
    "kabum.com.br"
    "pichau.com.br"
    "terabyteshop.com.br"
    "fastshop.com.br"
    "casasbahia.com.br"
    "carrefour.com.br"
    "leroymerlin.com.br"
    "zoom.com.br"
    "buscape.com.br"
    "google.com.br"
    "google.com"
    "pelando.com.br"
    "promobit.com.br"
    "reddit.com"
    "rtings.com"
    "notebookcheck.net"
    "techpowerup.com"
    "youtube.com"
    "youtu.be"
)

# Verificar se URL contém domínio permitido
ALLOWED=false
for domain in "${ALLOWED_DOMAINS[@]}"; do
    if [[ "$URL" == *"$domain"* ]]; then
        ALLOWED=true
        break
    fi
done

if [[ "$ALLOWED" == "false" ]]; then
    echo "❌ Bloqueado: domínio não permitido para pesquisa BR: $URL" >&2
    exit 2
fi

exit 0
