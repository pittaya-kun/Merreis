# ROADMAP MERREIS — Curva de Valor Inteligente

**Público-alvo:** Agentes IA (ECC planner, architect, chief-of-staff, subagentes)
**Projeto:** Guia de compras / Merreis
**Orquestrador:** ECC (já instalado em `../ECC`)
**Data:** 2026-11-30

---

## 0. PRINCÍPIO ARQUITETURAL FUNDAMENTAL ⚠️ LEIA PRIMEIRO

**Merreis = Projeto Standalone Produto Final**
- Código final: `merreis/` (Python, CLI, SQLite, Playwright, Typer, Textual, FastAPI)
- **Zero dependência de runtime do ECC**
- **Zero herança de framework ECC**
- Deployável independentemente: `pip install merreis` ou binary standalone

**ECC = Empresa de Software / Orquestrador (Build-Time Only)**
- Agents ECC (`planner`, `architect`, `chief-of-staff`, `code-reviewer`, `build-error-resolver`, `security-reviewer`, `researcher`, `analyst`) **planejam, codam, revisam, testam, validam**
- Skills ECC (`tdd-workflow`, `blueprint`, `agentic-engineering`, `data-analysis`, `search-first`, `research-methodology`, `competitive-platform-analysis`, `benchmark-methodology`, `api-connector-builder`, **`ponytail`**) **são metodologias que os agents seguem durante a construção**
- Hooks ECC + custom **validam qualidade durante o build** (lint, testes, URLs permitidas, evidência)
- Rules ECC **são padrões que os agents obedecem enquanto constroem** (common + merreis-standards)
- Memory ECC **persiste decisões do projeto Merreis entre sessões** (project/user/agent scopes)

**Analogia:** ECC = equipe de engenharia contratada. Merreis = produto que eles entregam. No final, a equipe vai embora, o produto fica.

**Regra de Ouro:** Se o código gerado importar `ecc` ou depender de runtime ECC para rodar, **está errado**. Reescreva.

---

## SKILL PONYTAIL PARA AGENTE BUILDER

O agente que escreve código (`merreis-builder.md` ou `chief-of-staff` delegando) **DEVE USAR a skill `ponytail`** (modo `full` ou `ultra`):

```yaml
# No merreis-builder.md ou no agente que for codar:
skills: [ponytail, tdd-workflow, blueprint]
```

**Por que:** Menor mudança que resolve o problema. Sem over-engineering. YAGNI. Código legível, testável, deletável.

**Como invocar:** O planner/architect deve instruir: "Use a skill ponytail (full) para implementar este módulo."

**Referência skill:** `../ECC/skills/ponytail/` (ou `ponytail-pt` para PT-BR)

---

## 1. VISÃO GERAL

### Problema
Usuário brasileiro quer comprar produto X mas não sabe:
- Qual produto escolher (não conhece categoria)
- Qual faixa de preço realista
- O que é "bom custo-benefício" subjetivamente
- Quais são anomalias: achados (qualidade >> preço) vs overpriced (marketing > substance)

### Solução: **Curva de Valor Inteligente**
Mapear a curva **preço × qualidade esperada** por categoria/subcategoria, detectar **outliers bidirecionais** e apresentar 4 seções acionáveis:
1. **Sweet Spots** — upgrade que vale a pena (marginal gain alto)
2. **Achados Anômalos** — qualidade muito acima do preço (undervalued)
3. **"Ferrari a Preço de Civic"** — promo real de topo de linha
4. **Evite** — overpriced / marketing > substance

### Diferencial vs Busca Tradicional
| Tradicional | Curva de Valor |
|-------------|----------------|
| Lista por preço | Curva + outliers + contextualização |
| "Menor preço = melhor" | Eficiência marginal: (qualidade_real - esperada) / preço |
| Ignora anomalias | Flag bidirecional: undervalued + overvalued |
| Sem contexto de uso | "Para seu uso X, sweet spot é Y porque Z" |

---

## 2. ARQUITETURA DO SISTEMA

```
merreis/
├── core/                    # Orquestração determinística (Python)
│   ├── scheduler.py         # APScheduler: checks periódicos
│   ├── fetcher.py           # Playwright/Firecrawl: páginas reais
│   ├── normalizer.py        # Schema unificado: produto, oferta, evidência
│   ├── verifier.py          # Regras: identidade, preço efetivo, reputação
│   ├── baseline.py          # Regressão logística preço → qualidade_esperada
│   ├── scorer.py            # Eficiência marginal + detecção outliers (2σ)
│   └── store.py             # SQLite: histórico, alerts, catálogo, decisões
├── agents/                  # Subagentes especializados (Claude Code + ECC)
│   ├── merreis-researcher.md    # Coleta multi-fonte BR
│   ├── merreis-analyst.md       # Baseline, scoring, outliers
│   ├── merreis-validator.md     # Verifica oferta específica (link → verdict)
│   ├── merreis-monitor.md       # Watch contínuo + alerta
│   └── merreis-builder.md       # Implementa core/ + CLI
├── data/                    # Estado persistente + conhecimento curado
│   ├── products.yaml        # Catálogo: modelo → {identifiers, variants, specs_chave}
│   ├── retailers.yaml       # Lojas: seletores, reputação, APIs conhecidas
│   ├── quality_sources.yaml # Fontes qualidade: RTings, NotebookCheck, etc.
│   ├── alerts.db            # Alertas ativos + histórico triggers
│   └── baselines/           # Curvas por subcategoria (JSON)
├── ui/                      # IA como interface
│   ├── cli.py               # `merreis descobrir fone --orcamento 500 --uso casa`
│   ├── tui.py               # Textual: dashboard interativo
│   └── api.py               # FastAPI: webhook/bot externo
└── skills/                  # Skills ECC + custom
    └── merreis-value-curve/     # Skill principal: orquestra tudo
```

---

## 3. ECC COMO ORQUESTRADOR

### Agents ECC a Usar (copiar para `.claude/agents/`)
| Agent | Papel no Projeto |
|-------|------------------|
| `planner.md` | Planeja Merreis: specs, tasks, arquitetura, roadmap |
| `architect.md` | Decisões de arquitetura: schema, APIs, stack |
| `chief-of-staff.md` | Orquestra execução: delega tasks paralelas, monitora via hooks |
| `code-reviewer.md` | Revisa código do core/ + CLI + agents |
| `build-error-resolver.md` | Corrige erros de build/teste |
| `security-reviewer.md` | Valida scrapers/coletores |
| `researcher.md` | Apoio: pesquisa web para decisões técnicas |
| `analyst.md` | Apoio: análise de dados para baseline |

### Skills ECC a Usar (copiar para `.claude/skills/`)
| Skill | Uso |
|-------|-----|
| `tdd-workflow` | TDD obrigatório no core/ |
| `blueprint` | Gera spec técnica antes de codar |
| `agentic-engineering` | Padrões de engenharia com agents |
| `search-first` | Pesquisa web estruturada (decisões técnicas) |
| `data-analysis` | Regressão, outliers, estatística |
| `research-methodology` | Rigor na coleta de dados |
| `competitive-platform-analysis` | Compara lojas/comparadores BR |
| `benchmark-methodology` | Benchmark de produtos |
| `api-connector-builder` | Conectores Keepa/Zoom/lojas |

### Hooks ECC + Custom (em `.claude/settings.json` + `.claude/hooks/`)
| Hook | Evento | Função |
|------|--------|--------|
| `inject-merreis-context.sh` | `SessionStart` | Injeta CEP, orçamento, preferências, catálogo atual |
| `validate-brazil-urls.sh` | `PreToolUse` (WebFetch/WebSearch/Bash) | Bloqueia domínios não-BR / phishing |
| `log-evidence.sh` | `PostToolUse` (WebFetch/WebSearch) | Loga evidência: URL, query, timestamp, hash |
| `tdd-enforcer.sh` | `PreToolUse` (Write/Edit) | Exige teste antes de implementação |
| `lint-format.sh` | `PostToolUse` (Write/Edit) | Ruff + Black auto |
| `test-on-stop.sh` | `Stop` | Roda pytest antes de finalizar |

### Rules ECC (em `.claude/rules/ecc/common/`)
- `common/` — padrões base (já no ECC)
- Adicionar: `merreis-standards.md` — "sempre cite fonte primária", "nunca recomende sem verificação", "schema obrigatório"

---

## 4. FASES DE IMPLEMENTAÇÃO

### FASE 0 — Bootstrap ECC no Projeto (JÁ FEITO / FAZER AGORA)
- [ ] Instalar ECC no projeto: `/plugin install ecc@ecc` ou `npx ecc-universal@2.2.3 setup`
- [ ] Copiar agents ECC essenciais para `.claude/agents/`
- [ ] Copiar skills ECC essenciais para `.claude/skills/`
- [ ] Copiar rules ECC para `.claude/rules/ecc/`
- [ ] Criar hooks custom em `.claude/hooks/`
- [ ] Registrar hooks em `.claude/settings.json`

### FASE 1 — Planejamento Formal (ECC Planner + Architect)
**Agent:** `planner.md` + `architect.md`
**Entrada:** Este ROADMAP + conversa toda
**Saída:** `docs/SPEC.md` + `docs/ARCHITECTURE.md` + `docs/TASKS.md`

Tasks:
1. Definir schema canônico (produto, oferta, evidência, quality_score)
2. Definir subcategorias iniciais (fones ANC, notebooks, GPUs, smartphones)
3. Escolher stack: Python 3.11+, SQLite, Playwright, Typer/Click, Pydantic
4. Definir API interna: `fetcher → normalizer → verifier → baseline → scorer`
5. Planejar catálogo `products.yaml` + `retailers.yaml` + `quality_sources.yaml`
6. Definir CLI commands e output format (markdown tabelas + JSON)

### FASE 2 — Catálogo Curado + Fontes Qualidade (Merreis-Researcher)
**Agent:** `merreis-researcher.md` (custom) + `search-first` skill
**Saída:** `data/products.yaml`, `data/retailers.yaml`, `data/quality_sources.yaml`

Tasks:
1. **Produtos:** 10-20 modelos por subcategoria inicial com:
   - identifiers: GTIN, MPN, part numbers
   - variants: capacidade, cor, condição (new/open_box/refurbished)
   - specs_chave: specs que determinam qualidade
2. **Lojas:** 10-15 varejistas BR com:
   - base_url, seletores CSS/XPath para preço/seller/disponibilidade
   - reputação (alta/média/baixa), cashback conhecido, frete grátis threshold
3. **Fontes Qualidade:** 5-10 fontes independentes por categoria:
   - RTings (áudio, TV, monitor), NotebookCheck (laptops), TechPowerUp (GPUs)
   - Canais YouTube BR de confiança (lista curada)
   - Consenso Reddit/Pelando/Promobit (como sinal, não fonte primária)

### FASE 3 — Core Pipeline (Merreis-Builder + TDD)
**Agent:** `merreis-builder.md` (custom) + `tdd-workflow` + `blueprint` skills
**Orquestrador:** `chief-of-staff.md` delega tasks paralelas

Tasks (ordem TDD):
1. **Schema Pydantic** (`core/models.py`) — Product, Offer, Evidence, QualityScore, Baseline, Alert
2. **Store SQLite** (`core/store.py`) — CRUD + migrações + índices
3. **Fetcher Playwright** (`core/fetcher.py`) — navega, extrai seletores, retorna HTML + JSON
4. **Normalizer** (`core/normalizer.py`) — HTML/JSON bruto → schema canônico
5. **Verifier** (`core/verifier.py`) — identidade (GTIN/MPN match), preço efetivo (frete+taxas-cupons), reputação seller
6. **Baseline Engine** (`core/baseline.py`) — regressão logística preço → qualidade_esperada por subcategoria; persiste em `data/baselines/`
7. **Scorer** (`core/scorer.py`) — eficiência_marginal = (q_real - q_esperada) / preço; outliers |resíduo| > 2σ; classifica 4 seções
8. **Scheduler** (`core/scheduler.py`) — APScheduler: check a cada 30min para alerts ativos

### FASE 4 — Agents Customizados (Merreis-Researcher, Analyst, Validator, Monitor)
**Agents:** Criar `.claude/agents/merreis-*.md` com hooks scoped

| Agent | Função | Tools | Hooks Internos |
|-------|--------|-------|----------------|
| `merreis-researcher` | Coleta multi-fonte paralela | Read, Glob, Grep, Bash, WebFetch, WebSearch | `validate-brazil-urls`, `log-evidence` |
| `merreis-analyst` | Processa dados → baseline + scoring | Read, Write, Bash, Python | `tdd-enforcer`, `lint-format` |
| `merreis-validator` | Link único → verdict completo | Read, WebFetch, WebSearch | `validate-brazil-urls`, `log-evidence` |
| `merreis-monitor` | Watch contínuo + alerta | Read, Bash, WebFetch | `SubagentStart` agenda, `SubagentStop` loga |

### FASE 5 — CLI + UI (Merreis-Builder)
**Agent:** `merreis-builder.md` + `tdd-workflow`

Tasks:
1. `ui/cli.py` — Typer: `merreis descobrir <categoria> --orcamento X --uso Y`
2. `ui/tui.py` — Textual: dashboard interativo com tabela 4 seções, drill-down
3. `ui/api.py` — FastAPI: `/discover`, `/validate`, `/watch`, `/alerts`
4. Output formatter: markdown tabelas + JSON + evidência (links + snapshots)

### FASE 6 — Skill Principal: merreis-value-curve
**Local:** `.claude/skills/merreis-value-curve/SKILL.md`
**Orquestra:** researcher → analyst → validator → monitor → builder
**Interface:** `/merreis-value-curve discover headphones --budget 500 --use "casa/trabalho"`

### FASE 7 — Validação End-to-End + Documentação
- [ ] Testar categoria completa: fones over-ear ANC (10+ produtos)
- [ ] Verificar: sweet spots, achados, Ferrari, evite — todos fazem sentido
- [ ] Documentar: `docs/USER_GUIDE.md`, `docs/AGENTS.md` (atualizar), `docs/ARCHITECTURE.md`
- [ ] CI: GitHub Actions com pytest + ruff + black + mypy

---

## 5. SCHEMA CANÔNICO (Definir na Fase 1)

```yaml
# core/models.py (Pydantic)
Product:
  id: str                    # slug: "sony-wh-1000xm5"
  name: str
  category: str              # "headphones", "laptops", "gpus"
  subcategory: str           # "over-ear-anc", "ultrabook", "rtx-40-series"
  identifiers:
    gtin: [str]              # EAN/UPC
    mpn: [str]               # Manufacturer Part Number
    part_numbers: [str]      # Part numbers conhecidos
  variants:
    - capacity: str          # "128GB", "12GB"
      color: str
      condition: enum[new, open_box, refurbished]
  specs_chave: dict          # specs que determinam qualidade

Offer:
  product_id: str
  retailer_id: str
  seller: str
  price_raw: float
  shipping: float
  payment_method: enum[pix, boleto, card_1x, card_parcelado]
  coupon: str | null
  cashback: float
  price_effective: float     # price_raw + shipping - coupon - cashback
  availability: enum[in_stock, limited, pre_order, out_of_stock]
  url: str
  collected_at: datetime
  evidence_hash: str         # SHA256 do HTML snapshot

QualityScore:
  product_id: str
  source: str                # "rtings", "notebookcheck", "techpowerup", "youtube:canal"
  overall: float             # 0-10 normalizado
  sub_scores: dict           # categoria-específico
  reviewer: str
  url: str
  date: date

Baseline:
  subcategory: str
  model: dict                # parâmetros regressão logística
  samples: int
  updated_at: datetime
  r_squared: float

ScoredProduct:
  product: Product
  best_offer: Offer
  quality_score: float       # média ponderada fontes
  expected_quality: float    # baseline.predict(price_effective)
  efficiency_marginal: float # (quality - expected) / price_effective
  residual: float            # quality - expected
  classification: enum[sweet_spot, undervalued, ferrari_deal, overvalued, avoid]
  rationale: str
```

---

## 6. COMANDOS CLI ALVO

```bash
# Descoberta guiada (Curva de Valor)
merreis descobrir fone --orcamento 500 --uso "casa/trabalho"
merreis descobrir notebook --orcamento 3000 --uso "programacao/estudos"
merreis descobrir gpu --orcamento 4000 --uso "1440p/raytracing"

# Validação de oferta específica
merreis validar "https://kabum.com.br/produto/12345" --cep 01310-000

# Monitoramento contínuo
merreis monitorar "sony wh-1000xm5" --abaixo 1200 --cep 01310-000
merreis alertas listar
merreis alertas remover <id>

# Catálogo
merreis catalogo listar --categoria fones
merreis catalogo atualizar --fonte rtings

# Dashboard
merreis dashboard  # TUI interativo
```

---

## 7. CRITÉRIOS DE SUCESSO

| Métrica | Alvo |
|---------|------|
| Cobertura catálogo inicial | ≥10 produtos / subcategoria × 4 subcategorias |
| Fontes qualidade por produto | ≥3 independentes |
| Lojas monitoradas | ≥10 varejistas BR |
| Precisão baseline (R²) | ≥0.75 |
| Falsos positivos "achado" | <10% (validação manual) |
| Tempo resposta CLI | <5s (cache) / <30s (live) |
| Cobertura testes | ≥80% core/ |
| Zero secrets no repo | Verificado por security-reviewer |

---

## 8. ORDEM DE EXECUÇÃO SUGERIDA PELO CHIEF-OF-STAFF

```
Parallel Group 1 (Fase 1):
  - planner.md → SPEC.md
  - architect.md → ARCHITECTURE.md
  - researcher.md (ECC) → decisões técnicas (stack, libs)

Sequential (Fase 2):
  - merreis-researcher → products.yaml + retailers.yaml + quality_sources.yaml

Parallel Group 2 (Fase 3 - TDD cada):
  - builder → models.py (test first)
  - builder → store.py (test first)
  - builder → fetcher.py (test first)
  - builder → normalizer.py (test first)
  - builder → verifier.py (test first)
  - builder → baseline.py (test first)
  - builder → scorer.py (test first)
  - builder → scheduler.py (test first)

Parallel Group 3 (Fase 4):
  - merreis-researcher.md (agent custom)
  - merreis-analyst.md (agent custom)
  - merreis-validator.md (agent custom)
  - merreis-monitor.md (agent custom)

Sequential (Fase 5):
  - builder → cli.py
  - builder → tui.py
  - builder → api.py

Final (Fase 6-7):
  - skill merreis-value-curve
  - E2E test + docs
```

---

## 9. MEMÓRIA PERSISTENTE (ECC Memory)

| Escopo | Conteúdo |
|--------|----------|
| `project` | Decisões arquiteturais, schema versions, baseline parameters |
| `user` | Preferências do Pitta: CEP padrão, orçamentos típicos, categorias de interesse |
| `agent:merreis-researcher` | URLs que funcionam, seletores que quebraram, lojas bloqueadas |
| `agent:merreis-analyst` | Modelos baseline por subcategoria, thresholds outlier ajustados |

---

## 10. PRÓXIMO PASSO IMEDIATO

**Para o ECC Planner executar AGORA:**

```bash
# Em nova sessão Claude Code no projeto:
"use the planner agent to create SPEC.md, ARCHITECTURE.md, and TASKS.md for the Merreis project based on ROADMAP.md. Use the architect agent for architectural decisions. Output to docs/."
```

---

## 11. REFERÊNCIAS

- ECC instalado em: `/Users/Pittaya/Documents/Craudio/ECC/`
- Agents ECC: `../ECC/agents/`
- Skills ECC: `../ECC/skills/`
- Rules ECC: `../ECC/rules/common/`
- Skill Merreis original: `.claude/skills/Merreis/SKILL.md`
- AGENTS.md do projeto: `AGENTS.md`

---

*Este documento é fonte de verdade para todos os agents ECC trabalhando no Merreis. Atualize conforme decisões forem tomadas.*