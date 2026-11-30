# Merreis — Functional Specification

**Version:** 1.0
**Status:** Draft (Phase 1 output)
**Source:** ROADMAP.md

---

## 1. Product Overview

**Merreis** is a standalone CLI product ("Curva de Valor Inteligente") that maps the price × quality curve for Brazilian product categories, detects bidirectional outliers (undervalued/overvalued), and presents four actionable sections:

1. **Sweet Spots** — upgrades worth the marginal gain
2. **Achados Anômalos** — quality far above price (undervalued)
3. **"Ferrari a Preço de Civic"** — real top-tier promotions
4. **Evite** — overpriced / marketing > substance

**Key Differentiator:** Unlike traditional price search (lowest price = best), Merreis computes **marginal efficiency**: `(quality_real - quality_expected) / price_effective`, flags outliers at |residual| > 2σ, and contextualizes for user's use case.

---

## 2. User Flows

### 2.1 Guided Discovery (Curva de Valor)
```
User → merreis descobrir <categoria> --orcamento X --uso Y
       → System fetches live offers from BR retailers
       → Normalizes → Verifies → Scores against baseline
       → Presents 4-section markdown table + JSON
       → User decides
```

### 2.2 Single Offer Validation
```
User → merreis validar <URL> --cep ZZZZZ-ZZZ
       → Fetches page → Extracts product identity + price + shipping
       → Verifies GTIN/MPN match, effective price, seller reputation
       → Returns verdict: COMPRAR / CUIDADO / EVITAR with rationale
```

### 2.3 Continuous Monitoring
```
User → merreis monitorar "<produto>" --abaixo R$X --cep ZZZZZ-ZZZ
       → Creates alert in SQLite with target price + CEP
       → Scheduler checks every 30 min (configurable)
       → On trigger: notification (stdout/webhook) with offer link
```

### 2.4 Catalog Management
```
merreis catalogo listar --categoria <cat>
merreis catalogo atualizar --fonte <rtings|notebookcheck|...>
```

### 2.5 Interactive Dashboard (TUI)
```
merreis dashboard
→ Textual TUI with 4-section table, drill-down, live refresh
```

---

## 3. CLI Commands (Target)

| Command | Description | Key Options |
|---------|-------------|-------------|
| `merreis descobrir <categoria>` | Curva de Valor discovery | `--orcamento`, `--uso`, `--cep`, `--output json|md|table` |
| `merreis validar <url>` | Single offer verification | `--cep`, `--output json|md` |
| `merreis monitorar <produto>` | Create price watch | `--abaixo`, `--cep`, `--intervalo` |
| `merreis alertas listar` | List active alerts | `--status active|triggered` |
| `merreis alertas remover <id>` | Remove alert | - |
| `merreis catalogo listar` | Browse curated catalog | `--categoria`, `--subcategoria` |
| `merreis catalogo atualizar` | Refresh quality scores | `--fonte`, `--categoria` |
| `merreis dashboard` | Launch TUI | - |

**Categories (Phase 1):** `fone`, `notebook`, `gpu`, `smartphone`
**Subcategories (Phase 1):** `over-ear-anc`, `ultrabook`, `rtx-40-series`, `flagship-smartphone`

---

## 4. Output Formats

### 4.1 Markdown Table (Default for CLI)
```markdown
## Sweet Spots — Upgrade que vale a pena
| Produto | Preço Efetivo | Qualidade | Esperada | Eficiência | Loja |
|---------|---------------|-----------|----------|------------|------|
| Sony WH-1000XM5 | R$ 1.199 | 9.2 | 8.5 | +0.0058 | KaBuM! |

## Achados Anômalos — Qualidade >> Preço
| Produto | Preço Efetivo | Qualidade | Esperada | Eficiência | Loja |
|---------|---------------|-----------|----------|------------|------|
| Edifier WH950NB | R$ 599 | 8.1 | 6.8 | +0.0022 | Amazon |

## "Ferrari a Preço de Civic" — Topo de linha em promo real
| Produto | Preço Efetivo | Qualidade | Esperada | Eficiência | Loja |
|---------|---------------|-----------|----------|------------|------|
| Bose QC Ultra | R$ 1.899 | 9.5 | 9.3 | +0.0001 | Fast Shop |

## Evite — Overpriced / Marketing > Substance
| Produto | Preço Efetivo | Qualidade | Esperada | Eficiência | Loja |
|---------|---------------|-----------|----------|------------|------|
| Beats Studio Pro | R$ 2.399 | 7.8 | 8.9 | -0.0046 | Apple Store |
```

### 4.2 JSON (Machine-readable)
```json
{
  "category": "over-ear-anc",
  "budget": 1500,
  "use_case": "casa/trabalho",
  "generated_at": "2026-11-30T10:00:00-03:00",
  "sections": {
    "sweet_spots": [
      {
        "product_id": "sony-wh-1000xm5",
        "offer": { "retailer": "kabum", "price_effective": 1199, "url": "..." },
        "quality_score": 9.2,
        "expected_quality": 8.5,
        "efficiency_marginal": 0.0058,
        "classification": "sweet_spot",
        "rationale": "ANC líder, 30h bateria, multipoint — melhor ganho marginal até R$1500"
      }
    ],
    "undervalued": [...],
    "ferrari_deal": [...],
    "overvalued": [...]
  },
  "baseline": { "subcategory": "over-ear-anc", "r_squared": 0.82, "samples": 47 }
}
```

### 4.3 Evidence Package (Per Recommendation)
- Direct product URL
- Direct offer URL (retailer page)
- Quality source URLs (RTings, NotebookCheck, etc.)
- HTML snapshot hash (SHA256) for audit
- Collected timestamp (with timezone)

---

## 5. Data Requirements (from ROADMAP §5)

### 5.1 Product (Canonical)
- `id`: slug (e.g., `sony-wh-1000xm5`)
- `name`, `category`, `subcategory`
- `identifiers`: `gtin[]`, `mpn[]`, `part_numbers[]`
- `variants[]`: `{capacity, color, condition: new|open_box|refurbished}`
- `specs_chave`: dict of quality-determining specs

### 5.2 Offer (Normalized)
- `product_id`, `retailer_id`, `seller`
- `price_raw`, `shipping`, `payment_method` (pix|boleto|card_1x|card_parcelado)
- `coupon`, `cashback`
- `price_effective = price_raw + shipping - coupon - cashback`
- `availability`, `url`, `collected_at`, `evidence_hash`

### 5.3 QualityScore (Curated)
- `product_id`, `source` (rtings|notebookcheck|techpowerup|youtube:canal)
- `overall` (0-10 normalized), `sub_scores` (category-specific)
- `reviewer`, `url`, `date`

### 5.4 Baseline (Computed)
- `subcategory`, `model` (logistic regression params), `samples`
- `updated_at`, `r_squared`

### 5.5 ScoredProduct (Output)
- `product`, `best_offer`, `quality_score` (weighted avg)
- `expected_quality` (baseline.predict), `efficiency_marginal`
- `residual`, `classification`, `rationale`

---

## 6. Quality Gates (from ROADMAP §7)

| Metric | Target |
|--------|--------|
| Catalog coverage | ≥10 products/subcategory × 4 subcategories |
| Quality sources/product | ≥3 independent |
| Retailers monitored | ≥10 BR retailers |
| Baseline R² | ≥0.75 |
| False positive "achado" | <10% (manual validation) |
| CLI response time | <5s (cache) / <30s (live) |
| Test coverage | ≥80% core/ |
| Zero secrets in repo | Verified |

---

## 7. Non-Functional Requirements

- **Standalone deployable**: `pip install merreis` or binary — zero ECC runtime dependency
- **Brazil-only sources**: Hooks block non-BR domains
- **Evidence-first**: Every recommendation cites primary sources (retailer page + quality review)
- **No purchase automation**: Read-only, no checkout, no credentials
- **CEP handling**: Transient only, never stored
- **Respect ToS/robots.txt**: Rate limits, no CAPTCHA bypass