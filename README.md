# Merreis — Curva de Valor Inteligente

CLI standalone para mapear a curva **preço × qualidade** do mercado brasileiro, detectar outliers bidirecionais e apresentar 4 seções acionáveis:

1. **Sweet Spots** — upgrades que valem o ganho marginal
2. **Achados Anômalos** — qualidade muito acima do preço (subvalorizados)
3. **"Ferrari a Preço de Civic"** — topo de linha em promoção real
4. **Evite** — overpriced / marketing > substância

## Diferencial
Não busca "menor preço". Calcula **eficiência marginal**: `(qualidade_real - qualidade_esperada) / preço_efetivo`, flagga outliers em |resíduo| > 2σ, contextualiza para seu caso de uso.

## Stack
- Python 3.11+, Playwright (scraping), Typer (CLI), Textual (TUI), FastAPI (API), Pydantic v2
- **Armazenamento**: Session logs (markdown append-only) + JSON cache (quality scores 7d, ofertas 1h) — **sem SQLite**
- Brazil-first: só domínios .br, preços em BRL, frete por CEP, UI em PT-BR

## Estado Atual
- ✅ Fase 0: Bootstrap ECC (agents, skills, hooks, rules)
- ✅ Fase 1: Planejamento (SPEC.md, ARCHITECTURE.md v2, TASKS.md)
- 🔄 Fase 2: Catálogo curado + fontes de qualidade (em andamento)

## Comandos (planejados)
```bash
merreis descobrir <categoria> --orcamento X --uso Y
merreis validar <URL> --cep ZZZZZ-ZZZ
merreis catalogo listar|atualizar
merreis dashboard   
