# Merreis — Task Breakdown & Execution Plan

**Version:** 1.0  
**Source:** ROADMAP.md + SPEC.md + ARCHITECTURE.md  
**Methodology:** Blueprint (one-PR-sized steps, self-contained context briefs, dependency graph, adversarial review gate)  
**Date:** 2026-11-30  

---

## 1. Phase Overview (from ROADMAP §4 + §8)

| Phase | Name | Type | Duration | Key Output |
|-------|------|------|----------|------------|
| 0 | Bootstrap ECC | Sequential | 1 day | `.claude/` with agents, skills, hooks, rules |
| 1 | Formal Planning | Parallel Group 1 | 1 day | SPEC.md, ARCHITECTURE.md, TASKS.md |
| 2 | Curated Catalog + Quality Sources | Sequential | 3-5 days | `data/products.yaml`, `retailers.yaml`, `quality_sources.yaml` |
| 3 | Core Pipeline (TDD) | Parallel Group 2 | 8-12 days | `core/models.py` → `store.py` → `fetcher.py` → `normalizer.py` → `verifier.py` → `baseline.py` → `scorer.py` → `scheduler.py` |
| 4 | Custom Agents | Parallel Group 3 | 4-6 days | 4 agents in `.claude/agents/merreis-*.md` |
| 5 | CLI + UI | Sequential | 5-7 days | `ui/cli.py`, `ui/tui.py`, `ui/api.py` |
| 6 | Main Skill | Sequential | 2 days | `.claude/skills/merreis-value-curve/SKILL.md` |
| 7 | E2E Validation + Docs | Sequential | 3-4 days | Tested pipeline, USER_GUIDE.md, updated AGENTS.md |

**Total Estimate:** 27-38 working days (single builder + researcher)

---

## 2. Task Definitions

### Phase 0 — Bootstrap ECC (Sequential)

| Task ID | Description | Dependencies | Effort | Agent/Skill | Acceptance Criteria |
|---------|-------------|--------------|--------|-------------|---------------------|
| **P0-T1** | Install ECC in project (`npx ecc-universal@2.2.3 setup` or plugin install) | None | 0.5 day | chief-of-staff | `ecc` CLI works; version verified |
| **P0-T2** | Copy essential ECC agents to `.claude/agents/` (planner, architect, chief-of-staff, code-reviewer, build-error-resolver, security-reviewer, researcher, analyst) | P0-T1 | 0.5 day | chief-of-staff | All 8 agents present and loadable |
| **P0-T3** | Copy essential ECC skills to `.claude/skills/` (tdd-workflow, blueprint, agentic-engineering, search-first, data-analysis, research-methodology, competitive-platform-analysis, benchmark-methodology, api-connector-builder, ponytail) | P0-T1 | 0.5 day | chief-of-staff | All 10 skills present and invokable |
| **P0-T4** | Copy ECC rules to `.claude/rules/ecc/common/` + create `merreis-standards.md` | P0-T1 | 0.5 day | chief-of-staff | Rules directory exists; merreis-standards.md has 3 core rules |
| **P0-T5** | Create custom hooks in `.claude/hooks/` (6 scripts from ROADMAP §3) | P0-T2 | 1 day | chief-of-staff + builder | All 6 hooks executable; test pass |
| **P0-T6** | Register hooks in `.claude/settings.json` with correct event mappings | P0-T5 | 0.5 day | chief-of-staff | Settings validate; hooks fire on test events |

---

### Phase 1 — Formal Planning (Parallel Group 1)

| Task ID | Description | Dependencies | Effort | Agent/Skill | Acceptance Criteria |
|---------|-------------|--------------|--------|-------------|---------------------|
| **P1-T1** | Generate SPEC.md with detailed function signatures, CLI commands, output formats, quality gates | P0 (all) | 1 day | planner + architect | SPEC.md complete per ROADMAP §5-§7 |
| **P1-T2** | Generate ARCHITECTURE.md with module breakdown, data flow, DB schema, API interfaces, security boundaries | P0 (all) | 1 day | architect | ARCHITECTURE.md complete per ROADMAP §2 |
| **P1-T3** | Generate TASKS.md (this file) with dependency graph, milestones | P0 (all) | 0.5 day | planner | TASKS.md complete; dependency graph valid |
| **P1-T4** | Technical decisions: stack confirmation (Python 3.11, SQLite, Playwright, Typer, Pydantic), subcategories (4 initial) | P0 (all) | 0.5 day | researcher (ECC) | Decisions logged in ARCHITECTURE.md Appendix |

---

### Phase 2 — Curated Catalog + Quality Sources (Sequential)

| Task ID | Description | Dependencies | Effort | Agent/Skill | Acceptance Criteria |
|---------|-------------|--------------|--------|-------------|---------------------|
| **P2-T1** | Research & populate `data/products.yaml`: 10-20 models × 4 subcats (over-ear-anc, ultrabook, rtx-40-series, flagship-smartphone) with GTIN/MPN, variants, specs_chave | P1 (all) | 2 days | merreis-researcher + search-first | ≥40 products; each has identifiers, variants, key specs; sources cited |
| **P2-T2** | Research & populate `data/retailers.yaml`: 10-15 BR retailers with base_url, CSS/XPath selectors for price/seller/availability, reputation tier, cashback %, free shipping threshold | P2-T1 | 1.5 days | merreis-researcher + competitive-platform-analysis | ≥10 retailers; selectors tested on live pages; reputation sourced |
| **P2-T3** | Research & populate `data/quality_sources.yaml`: 5-10 independent quality sources per category (RTings, NotebookCheck, TechPowerUp, YouTube BR channels) with URL patterns, scoring methodology, weight | P2-T1 | 1.5 days | merreis-researcher + benchmark-methodology | ≥5 sources/category; methodology documented; weights justified |
| **P2-T4** | Validate catalog: cross-reference GTINs across retailers, verify selector accuracy on 3+ pages per retailer, spot-check quality source scores | P2-T1, P2-T2, P2-T3 | 1 day | merreis-researcher + merreis-validator | Zero critical mismatches; selector accuracy ≥90% |

---

### Phase 3 — Core Pipeline (Parallel Group 2, TDD Each)

> **Rule:** Each module follows strict TDD: write failing test → watch fail → implement minimal pass → refactor. Coverage target: ≥80% core/. Skill: `tdd-workflow` + `ponytail` (full/ultra).

| Task ID | Description | Dependencies | Effort | Agent/Skill | Acceptance Criteria |
|---------|-------------|--------------|--------|-------------|---------------------|
| **P3-T1** | `core/models.py` — Pydantic v2 models: Product, Offer, Evidence, QualityScore, Baseline, ScoredProduct, Alert, enums (Classification, PaymentMethod, Availability, Condition) | P1 (all), P2 (all) | 1 day | merreis-builder + tdd-workflow + ponytail | All models validate; serialization round-trip; JSON Schema exports |
| **P3-T2** | `core/store.py` — SQLModel + SQLite: CRUD for all tables, migrations (alembic or custom), indexes per ARCHITECTURE.md §5, connection pooling | P3-T1 | 1.5 days | merreis-builder + tdd-workflow + ponytail | All CRUD ops tested; migrations idempotent; indexes created; queries <10ms |
| **P3-T3** | `core/fetcher.py` — Playwright async: navigate, extract via retailer selectors, return RawOfferData + HTML screenshots, stealth mode, rate limiting (max 3 concurrent), error handling | P3-T1 | 2 days | merreis-builder + tdd-workflow + ponytail | Fetches 3+ retailer test pages; returns structured data; screenshots saved; respects robots.txt |
| **P3-T4** | `core/normalizer.py` — Pure function: RawOfferData + catalog → (Product[], Offer[], Evidence[]); GTIN/MPN matching, variant resolution, price_effective computation | P3-T1, P3-T2 | 1.5 days | merreis-builder + tdd-workflow + ponytail | Pure (no I/O); deterministic; handles missing selectors gracefully; 100% test coverage |
| **P3-T5** | `core/verifier.py` — Identity verification (GTIN/MPN exact match), price_effective = raw + shipping - coupon - cashback, seller reputation lookup, availability normalization | P3-T1, P3-T2, P3-T4 | 1.5 days | merreis-builder + tdd-workflow + ponytail | Verifies known products; computes effective price correctly; flags mismatches |
| **P3-T6** | `core/baseline.py` — LogisticRegression (sklearn or custom): train per subcategory on (price_effective, quality_score), persist model + R² to `data/baselines/`, predict expected_quality | P3-T1, P3-T2, P2-T3 | 2 days | merreis-builder + tdd-workflow + ponytail + data-analysis | Trains on ≥20 samples; R² ≥0.75; model persisted/loaded; prediction deterministic |
| **P3-T7** | `core/scorer.py` — Marginal efficiency = (q_real - q_exp) / price; residual = q_real - q_exp; 2σ outlier threshold; classify into 5 classes (sweet_spot, undervalued, ferrari_deal, overvalued, avoid); rationale generation | P3-T1, P3-T2, P3-T5, P3-T6 | 2 days | merreis-builder + tdd-workflow + ponytail + data-analysis | Classification matches manual verification on test set; rationale non-empty |
| **P3-T8** | `core/scheduler.py` — APScheduler with SQLite job store: add/remove alert jobs, run_check(alert) → fetcher→normalizer→verifier→scorer pipeline, trigger recording, 30min default interval, timezone America/Sao_Paulo | P3-T1, P3-T2, P3-T3, P3-T4, P3-T5, P3-T6, P3-T7 | 1.5 days | merreis-builder + tdd-workflow + ponytail | Schedules jobs; executes pipeline on interval; records triggers; survives restart |

---

### Phase 4 — Custom Agents (Parallel Group 3)

| Task ID | Description | Dependencies | Effort | Agent/Skill | Acceptance Criteria |
|---------|-------------|--------------|--------|-------------|---------------------|
| **P4-T1** | Create `.claude/agents/merreis-researcher.md` — multi-source collection (lojas, comparadores, qualidade, comunidades), tools: Read, Glob, Grep, Bash, WebFetch, WebSearch; hooks: validate-brazil-urls, log-evidence | P2 (all), P3-T1, P3-T3 | 1 day | chief-of-staff + architect | Agent loads; runs collection on test category; outputs structured data |
| **P4-T2** | Create `.claude/agents/merreis-analyst.md` — baseline training, scoring, outlier detection; tools: Read, Write, Bash, Python; hooks: tdd-enforcer, lint-format | P3-T6, P3-T7 | 1 day | chief-of-staff + architect | Agent loads; retrains baselines; produces scored products |
| **P4-T3** | Create `.claude/agents/merreis-validator.md` — single URL → full verdict; tools: Read, WebFetch, WebSearch; hooks: validate-brazil-urls, log-evidence | P3-T3, P3-T4, P3-T5 | 1 day | chief-of-staff + architect | Agent loads; validates test URL; returns verdict with evidence |
| **P4-T4** | Create `.claude/agents/merreis-monitor.md` — continuous watch + alert; tools: Read, Bash, WebFetch; hooks: SubagentStart (schedules), SubagentStop (logs) | P3-T8, P3-T2 | 1 day | chief-of-staff + architect | Agent loads; creates alert; triggers on price drop; logs history |
| **P4-T5** | Create `.claude/agents/merreis-builder.md` — implements core/ + UI; skills: ponytail, tdd-workflow, blueprint; hooks: tdd-enforcer, lint-format, test-on-stop | P3 (all) | 0.5 day | chief-of-staff + architect | Agent loads; implements test module end-to-end |

---

### Phase 5 — CLI + UI (Sequential)

| Task ID | Description | Dependencies | Effort | Agent/Skill | Acceptance Criteria |
|---------|-------------|--------------|--------|-------------|---------------------|
| **P5-T1** | `ui/cli.py` — Typer app with 7 commands (descobrir, validar, monitorar, alertas listar/remover, catalogo listar/atualizar, dashboard); Rich tables + JSON output; help texts | P3 (all), P4-T5 | 2 days | merreis-builder + tdd-workflow + ponytail | All commands parse; output matches SPEC.md §4; --help complete |
| **P5-T2** | `ui/tui.py` — Textual dashboard: 4-section table (sweet_spots, undervalued, ferrari_deals, avoid), drill-down on row, live refresh (30s), keybindings (q=quit, r=refresh, /=search) | P3 (all), P5-T1 | 2 days | merreis-builder + tdd-workflow + ponytail | TUI launches; displays scored products; navigation works; no crashes |
| **P5-T3** | `ui/api.py` — FastAPI with 7 endpoints (/discover, /validate, /watch, /alerts GET/DELETE, /catalog GET/GET/{id}, /catalog/update POST, /ws/dashboard WebSocket); OpenAPI auto-gen; Pydantic request/response | P3 (all), P5-T1 | 2 days | merreis-builder + tdd-workflow + ponytail | All endpoints return 200 on valid input; OpenAPI loads; WebSocket pushes updates |
| **P5-T4** | `ui/formatters.py` — Shared output: markdown tables (CLI/TUI), JSON (API), evidence package (links + snapshot hashes + timestamps) | P5-T1, P5-T2, P5-T3 | 0.5 day | merreis-builder + ponytail | Formatters produce identical data across all three interfaces |

---

### Phase 6 — Main Skill (Sequential)

| Task ID | Description | Dependencies | Effort | Agent/Skill | Acceptance Criteria |
|---------|-------------|--------------|--------|-------------|---------------------|
| **P6-T1** | Create `.claude/skills/merreis-value-curve/SKILL.md` with commands (discover, validar, monitorar, catalogo atualizar) and internal orchestration (researcher → analyst → validator → monitor → builder) | P4 (all), P5 (all) | 1 day | architect + chief-of-staff | Skill loads; /merreis-value-curve discover works end-to-end |
| **P6-T2** | Create skill hooks in `.claude/skills/merreis-value-curve/hooks/` for pre/post orchestration steps | P6-T1 | 0.5 day | chief-of-staff | Hooks fire; log orchestration steps |

---

### Phase 7 — E2E Validation + Documentation (Sequential)

| Task ID | Description | Dependencies | Effort | Agent/Skill | Acceptance Criteria |
|---------|-------------|--------------|--------|-------------|---------------------|
| **P7-T1** | Full pipeline test on "fones over-ear ANC": run `merreis descobrir fone --orcamento 1500 --uso "casa/trabalho"` → verify 4 sections populated, sweet_spots + undervalued + ferrari_deal + avoid all have ≥1 entry, rationale makes sense | P5 (all), P6 (all) | 1.5 days | merreis-builder + merreis-analyst + merreis-validator | Pipeline completes <30s live; all 4 sections non-empty; manual spot-check ≥90% accuracy |
| **P7-T2** | Validate quality gates (ROADMAP §7): catalog coverage ≥10/subcat, quality sources ≥3/product, retailers ≥10, baseline R² ≥0.75, false positive <10%, CLI <5s cache/<30s live, test coverage ≥80% core/ | P7-T1 | 1 day | code-reviewer + security-reviewer + analyst | All gates pass; report generated |
| **P7-T3** | Write `docs/USER_GUIDE.md` — installation, CLI usage, TUI guide, API examples, configuration, troubleshooting | P5 (all) | 1 day | builder (ponytail) | Guide complete; examples runnable; no dead links |
| **P7-T4** | Update `docs/AGENTS.md` and `docs/ARCHITECTURE.md` to reflect final implementation | P7-T2 | 0.5 day | architect | Docs match reality; no stale decisions |
| **P7-T5** | CI: GitHub Actions workflow with pytest + ruff + black + mypy on push/PR | P3 (all) | 0.5 day | chief-of-staff | Workflow runs; all checks pass on main |

---

## 3. Dependency Graph

```mermaid
graph TD
    %% Phase 0
    P0T1[P0-T1: Install ECC]
    P0T2[P0-T2: Copy Agents]
    P0T3[P0-T3: Copy Skills]
    P0T4[P0-T4: Copy Rules + merreis-standards]
    P0T5[P0-T5: Create Hooks]
    P0T6[P0-T6: Register Hooks]
    
    %% Phase 1
    P1T1[P1-T1: SPEC.md]
    P1T2[P1-T2: ARCHITECTURE.md]
    P1T3[P1-T3: TASKS.md]
    P1T4[P1-T4: Tech Decisions]
    
    %% Phase 2
    P2T1[P2-T1: products.yaml]
    P2T2[P2-T2: retailers.yaml]
    P2T3[P2-T3: quality_sources.yaml]
    P2T4[P2-T4: Validate Catalog]
    
    %% Phase 3 (Parallel Group 2)
    P3T1[P3-T1: models.py]
    P3T2[P3-T2: store.py]
    P3T3[P3-T3: fetcher.py]
    P3T4[P3-T4: normalizer.py]
    P3T5[P3-T5: verifier.py]
    P3T6[P3-T6: baseline.py]
    P3T7[P3-T7: scorer.py]
    P3T8[P3-T8: scheduler.py]
    
    %% Phase 4 (Parallel Group 3)
    P4T1[P4-T1: merreis-researcher.md]
    P4T2[P4-T2: merreis-analyst.md]
    P4T3[P4-T3: merreis-validator.md]
    P4T4[P4-T4: merreis-monitor.md]
    P4T5[P4-T5: merreis-builder.md]
    
    %% Phase 5
    P5T1[P5-T1: cli.py]
    P5T2[P5-T2: tui.py]
    P5T3[P5-T3: api.py]
    P5T4[P5-T4: formatters.py]
    
    %% Phase 6
    P6T1[P6-T1: merreis-value-curve Skill]
    P6T2[P6-T2: Skill Hooks]
    
    %% Phase 7
    P7T1[P7-T1: E2E Test]
    P7T2[P7-T2: Quality Gates]
    P7T3[P7-T3: USER_GUIDE.md]
    P7T4[P7-T4: Update Docs]
    P7T5[P7-T5: CI Workflow]

    %% Dependencies
    P0T1 --> P0T2
    P0T1 --> P0T3
    P0T1 --> P0T4
    P0T2 --> P0T5
    P0T5 --> P0T6
    
    P0T6 --> P1T1
    P0T6 --> P1T2
    P0T6 --> P1T3
    P0T6 --> P1T4
    
    P1T1 --> P2T1
    P1T2 --> P2T1
    P1T3 --> P2T1
    P1T4 --> P2T1
    
    P2T1 --> P2T2
    P2T1 --> P2T3
    P2T2 --> P2T4
    P2T3 --> P2T4
    
    P2T4 --> P3T1
    P3T1 --> P3T2
    P3T1 --> P3T3
    P3T1 --> P3T4
    P3T2 --> P3T5
    P3T3 --> P3T4
    P3T4 --> P3T5
    P3T2 --> P3T6
    P2T3 --> P3T6
    P3T5 --> P3T7
    P3T6 --> P3T7
    P3T3 --> P3T8
    P3T4 --> P3T8
    P3T5 --> P3T8
    P3T6 --> P3T8
    P3T7 --> P3T8
    
    P2T4 --> P4T1
    P3T1 --> P4T1
    P3T3 --> P4T1
    P3T6 --> P4T2
    P3T7 --> P4T2
    P3T3 --> P4T3
    P3T4 --> P4T3
    P3T5 --> P4T3
    P3T8 --> P4T4
    P3T2 --> P4T4
    P3T1 --> P4T5
    P3T2 --> P4T5
    P3T3 --> P4T5
    P3T4 --> P4T5
    P3T5 --> P4T5
    P3T6 --> P4T5
    P3T7 --> P4T5
    P3T8 --> P4T5
    
    P3T8 --> P5T1
    P4T5 --> P5T1
    P5T1 --> P5T2
    P5T1 --> P5T3
    P5T1 --> P5T4
    P5T2 --> P5T4
    P5T3 --> P5T4
    
    P4T1 --> P6T1
    P4T2 --> P6T1
    P4T3 --> P6T1
    P4T4 --> P6T1
    P4T5 --> P6T1
    P5T1 --> P6T1
    P5T2 --> P6T1
    P5T3 --> P6T1
    P6T1 --> P6T2
    
    P5T1 --> P7T1
    P5T2 --> P7T1
    P5T3 --> P7T1
    P6T1 --> P7T1
    P7T1 --> P7T2
    P5T1 --> P7T3
    P7T2 --> P7T4
    P3T1 --> P7T5
```

### Parallel vs Sequential Summary

| Group | Tasks | Can Run Parallel | Blocking Dependencies |
|-------|-------|------------------|----------------------|
| **Phase 0** | P0-T1 → P0-T6 | No (strict sequence) | Each depends on previous |
| **Phase 1** | P1-T1, P1-T2, P1-T3, P1-T4 | **Yes** (all after P0) | P0 complete |
| **Phase 2** | P2-T1 → P2-T2 → P2-T3 → P2-T4 | No (sequence) | P2-T1 first; P2-T2/P2-T3 after P2-T1; P2-T4 last |
| **Phase 3** | P3-T1 → (P3-T2, P3-T3) → (P3-T4, P3-T5, P3-T6) → P3-T7 → P3-T8 | **Partial** | P3-T1 first; P3-T2/P3-T3 parallel after P3-T1; P3-T4/P3-T5/P3-T6 parallel after their deps; P3-T7 after P3-T5+P3-T6; P3-T8 last |
| **Phase 4** | P4-T1, P4-T2, P4-T3, P4-T4, P4-T5 | **Yes** (all after P2+P3 deps) | Each has different P3 deps; can start when deps met |
| **Phase 5** | P5-T1 → (P5-T2, P5-T3) → P5-T4 | **Partial** | P5-T1 first; P5-T2/P5-T3 parallel after P5-T1; P5-T4 after all |
| **Phase 6** | P6-T1 → P6-T2 | No (sequence) | All P4+P5 done |
| **Phase 7** | P7-T1 → P7-T2 → P7-T4; P7-T3 parallel with P7-T2 | **Partial** | P7-T1 first; P7-T2/P7-T3 parallel; P7-T4 after P7-T2; P7-T5 anytime after P3 |

---

## 4. Milestones with Target Dates

| Milestone | Target Date | Tasks Completed | Deliverable |
|-----------|-------------|-----------------|-------------|
| **M0: ECC Bootstrap Complete** | 2026-12-02 | P0-T1..P0-T6 | `.claude/` fully configured; hooks firing |
| **M1: Planning Docs Approved** | 2026-12-03 | P1-T1..P1-T4 | SPEC.md, ARCHITECTURE.md, TASKS.md signed off |
| **M2: Curated Data Ready** | 2026-12-08 | P2-T1..P2-T4 | `data/products.yaml`, `retailers.yaml`, `quality_sources.yaml` validated |
| **M3: Core Models + Store** | 2026-12-10 | P3-T1, P3-T2 | `models.py`, `store.py` with tests ≥80% |
| **M4: Fetcher + Normalizer + Verifier** | 2026-12-14 | P3-T3, P3-T4, P3-T5 | Pipeline: raw HTML → verified offers working |
| **M5: Baseline + Scorer** | 2026-12-18 | P3-T6, P3-T7 | Baseline trains (R²≥0.75); scorer classifies 4 sections |
| **M6: Scheduler + Core Complete** | 2026-12-19 | P3-T8 | Full core pipeline runs end-to-end on schedule |
| **M7: Custom Agents Deployed** | 2026-12-23 | P4-T1..P4-T5 | 5 agents in `.claude/agents/`; all load and execute |
| **M8: CLI Functional** | 2026-12-26 | P5-T1 | `merreis descobrir/validar/monitorar` work |
| **M9: TUI + API Functional** | 2026-12-29 | P5-T2, P5-T3, P5-T4 | Dashboard launches; API serves all endpoints |
| **M10: Skill Ready** | 2026-12-31 | P6-T1, P6-T2 | `/merreis-value-curve` orchestrates full flow |
| **M11: E2E Validated** | 2027-01-03 | P7-T1, P7-T2 | Full pipeline tested on fones ANC; all quality gates pass |
| **M12: Documentation + CI Complete** | 2027-01-06 | P7-T3..P7-T5 | USER_GUIDE.md, updated AGENTS/ARCHITECTURE, CI passing |

**Total Timeline:** ~27 working days (2026-12-02 → 2027-01-06)  
**Buffer:** +5 days for unforeseen complexity → **Target: 2027-01-13**

---

## 5. Context Briefs for Each PR (Blueprint Methodology)

Each task above is one-PR-sized. When delegating to `merreis-builder` (or `chief-of-staff`), use this template:

```markdown
# PR Context Brief: [Task ID] — [Description]

## Objective
[One sentence: what this PR delivers]

## Inputs (Already Done)
- [List: files, data, decisions that exist and are stable]
- [Reference: SPEC.md §X, ARCHITECTURE.md §Y, data/*.yaml]

## Scope (This PR Only)
- [Exact files to create/modify]
- [Exact functions/classes to implement]
- [Out of scope: explicitly what NOT to do]

## Acceptance Criteria (from TASKS.md)
- [Copy from table above]

## TDD Requirement
- Write failing test first in `tests/unit/test_[module].py`
- Test must fail before implementation
- Coverage target: ≥80% for this module

## Ponytail Constraints (full/ultra)
- Minimal change that solves the problem
- No abstraction layers not needed yet
- No config options without demonstrated need
- Delete dead code, don't comment it

## Dependencies
- [Task IDs that must be complete before starting]
- [External: Python packages, Playwright browsers]

## Risk / Gotchas
- [Known issues from ARCHITECTURE.md §11 or research]
- [Hooks that will fire: tdd-enforcer, lint-format, test-on-stop]

## Definition of Done
- All tests pass (pytest)
- Ruff + Black clean
- Mypy strict passes
- Hook `test-on-stop` runs without error
```

---

## 6. Adversarial Review Gates (Blueprint)

| Gate | When | Reviewer | Criteria |
|------|------|----------|----------|
| **G1: Spec Review** | After M1 | architect + planner | SPEC/ARCHITECTURE/TASKS consistent; no contradictions |
| **G2: Data Quality** | After M2 | merreis-validator + security-reviewer | Catalog IDs verified; selectors work; no phishing domains |
| **G3: Core Architecture** | After M3 | architect | Models match schema; Store schema matches ARCHITECTURE.md §5 |
| **G4: Pipeline Correctness** | After M6 | code-reviewer + analyst | Fetcher→Normalizer→Verifier→Baseline→Scorer data flow verified; no leakage |
| **G5: Agent Integration** | After M7 | chief-of-staff | All 5 agents load; hooks fire; orchestration works |
| **G6: UI Consistency** | After M9 | code-reviewer | CLI/TUI/API show identical data for same query |
| **G7: E2E Validation** | After M11 | analyst + merreis-validator | Fones ANC test: 4 sections populated; rationale accurate; <10% false positive |
| **G8: Release Readiness** | After M12 | security-reviewer + code-reviewer | Zero secrets; CI passes; docs accurate; binary builds |

**Gate Failure Protocol:** If gate fails, task returns to builder with specific findings. No phase advancement until gate passes.

---

## 7. Plan Mutation Protocol

Per blueprint methodology, this plan can mutate under:

| Trigger | Process |
|---------|---------|
| **Scope change** (new category, new UI) | Planner creates amendment PR; architect reviews impact on dependency graph; chief-of-staff re-estimates |
| **Technical blocker** (library incompatibility, selector breaks) | Builder documents in PR; researcher finds alternative; architect approves substitution; TASKS.md updated |
| **Quality gate failure** (R² < 0.75, false positive > 10%) | Analyst investigates root cause; proposes fix (more data, different model, threshold tuning); planner schedules rework |
| **Priority shift** (user wants API first) | Chief-of-staff reorders Phase 5 (api.py before cli.py); updates dependency graph; communicates to all agents |

**Mutation Log** (append to this file):
- `2026-11-30`: Initial version created from ROADMAP.md + SPEC.md + ARCHITECTURE.md

---

## 8. Quick Reference: Task → File Mapping

| Task | Primary File(s) Created | Test File(s) |
|------|------------------------|--------------|
| P3-T1 | `merreis/core/models.py` | `tests/unit/test_models.py` |
| P3-T2 | `merreis/core/store.py` | `tests/unit/test_store.py` |
| P3-T3 | `merreis/core/fetcher.py` | `tests/unit/test_fetcher.py` |
| P3-T4 | `merreis/core/normalizer.py` | `tests/unit/test_normalizer.py` |
| P3-T5 | `merreis/core/verifier.py` | `tests/unit/test_verifier.py` |
| P3-T6 | `merreis/core/baseline.py` | `tests/unit/test_baseline.py` |
| P3-T7 | `merreis/core/scorer.py` | `tests/unit/test_scorer.py` |
| P3-T8 | `merreis/core/scheduler.py` | `tests/unit/test_scheduler.py` |
| P5-T1 | `merreis/ui/cli.py` | `tests/integration/test_cli.py` |
| P5-T2 | `merreis/ui/tui.py` | `tests/integration/test_tui.py` |
| P5-T3 | `merreis/ui/api.py` | `tests/integration/test_api.py` |
| P5-T4 | `merreis/ui/formatters.py` | `tests/unit/test_formatters.py` |
| P6-T1 | `.claude/skills/merreis-value-curve/SKILL.md` | N/A (skill tested via E2E) |
| P4-T1..T5 | `.claude/agents/merreis-*.md` | N/A (agents tested via invocation) |

---

*This TASKS.md is the execution contract for Merreis. All agents reference it for scope, order, and acceptance. Update via Planner agent when mutations occur.*