#!/bin/bash
# Hook: inject-merreis-context.sh
# Evento: SessionStart
# Injeta CEP, orçamento, preferências, catálogo atual

CONTEXT_FILE="/Users/Pittaya/Documents/Craudio/Guia de compras/.claude/context/merreis-context.md"

if [[ -f "$CONTEXT_FILE" ]]; then
    cat "$CONTEXT_FILE"
else
    cat << 'CONTEXTEOF'
# Contexto Merreis - Sessão Ativa

## Preferências do Usuário (Pitta)
- CEP padrão: 01310-000 (São Paulo - SP)
- Orçamentos típicos: fones até R$ 1500, notebooks até R$ 4000, GPUs até R$ 5000
- Categorias de interesse: fones ANC over-ear, notebooks ultrabook, GPUs RTX 40-series, smartphones flagship
- Prioridade: custo-benefício > menor preço > durabilidade > desempenho
- Aceita: open_box de vendedor confiável, refurbished oficial
- Não aceita: marketplace sem reputação, importação direta sem garantia BR

## Catálogo Atual (data/products.yaml)
- Fones: Sony WH-1000XM5, Bose QC Ultra, Apple AirPods Max, Sennheiser Momentum 4, etc.
- Notebooks: MacBook Air M3, Dell XPS 13, Lenovo ThinkPad X1 Carbon, ASUS ZenBook 14, etc.
- GPUs: RTX 4090, 4080 Super, 4070 Ti Super, 4070 Super, 4060 Ti, etc.
- Smartphones: iPhone 16 Pro, Galaxy S25 Ultra, Pixel 9 Pro, Xiaomi 14 Ultra, etc.

## Lojas Monitoradas (data/retailers.yaml)
- Amazon BR, Mercado Livre, KaBuM!, Pichau, TerabyteShop, Fast Shop, Magazine Luiza, Casas Bahia, Carrefour, Leroy Merlin

## Fontes Qualidade (data/quality_sources.yaml)
- RTings (áudio, TV, monitor), NotebookCheck (laptops), TechPowerUp (GPUs)
- Canais YouTube BR: Hardware.com.br, TecMundo, Adrenaline, etc.
- Comunidades: Pelando, Promobit, Reddit r/hardwarebr

## Baseline Atual (data/baselines/)
- over-ear-anc: R²=0.0 (precisa dados)
- ultrabook: R²=0.0 (precisa dados)
- rtx-40-series: R²=0.0 (precisa dados)
- flagship-smartphone: R²=0.0 (precisa dados)

## Alertas Ativos (data/alerts.db)
- (vazio - aguardando Fase 4)

---
*Atualize este arquivo conforme o projeto evolui*
CONTEXTEOF
fi

exit 0
