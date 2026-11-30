# ARCHITECTURE.md — Merreis: Curva de Valor Inteligente

**Versão:** 1.0  
**Data:** 2026-11-30  
**Status:** Decisões arquiteturais aprovadas — pronto para implementação  
**Projeto:** Merreis (Standalone Product)  
**Orquestrador Build-Time:** ECC  

---

## 1. System Architecture Diagram (Text-Based)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           MERREIS STANDALONE PRODUCT                         │
│                    (Zero ECC Runtime Dependency)                             │
└─────────────────────────────────────────────────────────────────────────────┘

┌──────────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│   EXTERNAL   │────▶│    FETCHER   │────▶│  NORMALIZER  │────▶│  VERIFIER    │
│   SOURCES    │     │  (Playwright)│     │  (Schema)    │     │  (Rules)     │
│              │     │              │     │              │     │              │
│ • Lojas BR   │     │ • Navega     │     │ • HTML/JSON  │     │ • Identidade │
│ • Comparadores    │ • Extrai       │     │   → Canonical│     │ • Preço      │
│ • Qualidade  │     │ • Retorna    │     │   Product/   │     │   Efetivo    │
│ • Comunidades│     │   Raw Data   │     │   Offer      │     │ • Reputação  │
└──────────────┘     └──────────────┘     └──────────────┘     └──────┬───────┘
                                                                       │
┌──────────────┐     ┌──────────────┐     ┌──────────────┐             │
│   STORE      │◀────│   SCORER     │◀────│  BASELINE    │◀────────────┘
│  (SQLite)    │     │  (Outliers)  │     │ (Regression) │
│              │     │              │     │              │
│ • Products   │     │ • Marginal   │     │ • Logistic   │
│ • Offers     │     │   Efficiency │     │   Regression │
│ • Evidence   │     │ • 2σ Outlier │     │ • Per        │
│ • Baselines  │     │ • 4-Section  │     │   Subcategory│
│ • Alerts     │     │   Classify   │     │ • R² ≥ 0.75  │
└──────────────┘     └──────────────┘     └──────────────┘
         │                   │                   │
         ▼                   ▼                   ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                            INTERFACE LAYER                                   │
├─────────────────┬─────────────────┬─────────────────┬───────────────────────┤
│     CLI         │      TUI        │      API        │      SKILL            │
│  (Typer)        │  (Textual)      │   (FastAPI)     │  (merreis-value-     │
│                 │                 │                 │   curve)              │
│ merreis         │ merreis         │ /discover       │ /merreis-value-curve  │
│ descobrir ...   │ dashboard       │ /validate       │   discover ...        │
│ merreis         │                 │ /watch          │                       │
│ validar ...     │                 │ /alerts         │                       │
└─────────────────┴─────────────────┴─────────────────┴───────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│                         ECC BUILD-TIME ORCHESTRATION                         │
│  (Agents: planner, architect, chief-of-staff, code-reviewer, build-resolver,│
│   security-reviewer, researcher, analyst)                                    │
│  (Skills: tdd-workflow, blueprint, agentic-engineering, search-first,        │
│   data-analysis, research-methodology, competitive-platform-analysis,        │
│   benchmark-methodology, api-connector-builder, ponytail)                    │
│  (Hooks: validate-brazil-urls, log-evidence, tdd-enforcer, lint-format,     │
│   test-on-stop)                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Technology Stack Decisions with Justification

| Layer | Choice | Justification |
|-------|--------|---------------|
| **Language** | Python 3.11+ | Ecosystem (Playwright, FastAPI, Typer, Pydantic, SQLModel), type safety, performance |
| **Core Framework** | No framework — pure Python modules | Zero dependencies, full control, YAGNI, testable |
| **CLI** | Typer | Modern, type-hint based, auto-completion, Rich integration |
| **TUI** | Textual | Native Python, reactive, CSS styling, runs in terminal |
| **API** | FastAPI | Async, OpenAPI auto-gen, Pydantic validation, Uvicorn |
| **Web Scraping** | Playwright (Python) | Real browser, handles JS, stealth mode, screenshots for evidence |
| **Data Validation** | Pydantic v2 | Fast, strict schemas, serialization, JSON Schema export |
| **Database** | SQLite + SQLModel | Embedded, zero-config, ACID, SQLModel = Pydantic + SQLAlchemy |
| **Scheduling** | APScheduler | Mature, persistent jobs, timezone-aware, SQLite job store |
| **Config** | Pydantic Settings (BaseSettings) | Env vars + .env + YAML, validation, nested models |
| **Testing** | pytest + pytest-asyncio | TDD mandatory, fixtures, parametrize, coverage |
| **Lint/Format** | Ruff + Black | Fast, comprehensive, drop-in for flake8/isort/black |
| **Type Checking** | mypy (strict) | Catches bugs early, required for core/ |
| **Packaging** | Hatch / PyInstaller | `pip install merreis` + standalone binary |
| **Serialization** | msgpack (internal) + JSON (API) | Compact storage, interoperable API |

**Explicitly Rejected:**
- ❌ ECC runtime / framework inheritance — Merreis is standalone product
- ❌ Django/Flask — overkill, sync-first
- ❌ Scrapy — Playwright handles dynamic sites better
- ❌ PostgreSQL — embedded SQLite is sufficient, portable
- ❌ Redis — APScheduler SQLite job store covers scheduling
- ❌ Celery — no distributed workers needed (single-process CLI/TUI/API)

---

## 3. Module Breakdown

```
merreis/
├── core/                      # Deterministic orchestration (TDD mandatory)
│   ├── __init__.py
│   ├── models.py              # Pydantic models: Product, Offer, Evidence, QualityScore, Baseline, ScoredProduct, Alert
│   ├── store.py               # SQLite CRUD + migrations + indexes (SQLModel)
│   ├── fetcher.py             # Playwright: navigate, extract selectors, return raw HTML + JSON
│   ├── normalizer.py          # Raw HTML/JSON → canonical schema (models.py)
│   ├── verifier.py            # Identity (GTIN/MPN), effective price, seller reputation
│   ├── baseline.py            # Logistic regression price → expected_quality per subcategory
│   ├── scorer.py              # Marginal efficiency + 2σ outliers → 4-section classification
│   ├── scheduler.py           # APScheduler: periodic checks for active alerts (30min default)
│   └── config.py              # Pydantic Settings: all runtime config
│
├── agents/                    # Specialized subagents (Claude Code + ECC)
│   ├── merreis-researcher.md  # Multi-source collection BR (WebFetch, WebSearch, Bash)
│   ├── merreis-analyst.md     # Baseline, scoring, outliers (Python, data analysis)
│   ├── merreis-validator.md   # Single link → full verdict (WebFetch, validation)
│   ├── merreis-monitor.md     # Continuous watch + alert (scheduler integration)
│   └── merreis-builder.md     # Implements core/ + CLI (ponytail + tdd-workflow)
│
├── data/                      # Persistent state + curated knowledge
│   ├── products.yaml          # Catalog: model → {identifiers, variants, specs_chave}
│   ├── retailers.yaml         # Stores: selectors, reputation, known APIs, cashback
│   ├── quality_sources.yaml   # Quality sources: RTings, NotebookCheck, TechPowerUp, YouTube BR
│   ├── alerts.db              # SQLite: active alerts + trigger history
│   └── baselines/             # Per-subcategory baseline models (JSON)
│
├── ui/                        # AI as interface
│   ├── __init__.py
│   ├── cli.py                 # Typer: `merreis descobrir`, `validar`, `monitorar`, `alertas`, `catalogo`, `dashboard`
│   ├── tui.py                 # Textual: interactive dashboard with 4-section table, drill-down
│   ├── api.py                 # FastAPI: /discover, /validate, /watch, /alerts, /catalog
│   └── formatters.py          # Output: markdown tables + JSON + evidence (links + snapshots)
│
├── skills/                    # ECC skills + custom
│   └── merreis-value-curve/   # Main skill: orchestrates researcher → analyst → validator → monitor → builder
│       ├── SKILL.md
│       └── hooks/
│
└── tests/                     # Mirror core/ structure (TDD)
    ├── unit/
    ├── integration/
    └── e2e/
```

---

## 4. Data Flow: Fetcher → Normalizer → Verifier → Baseline → Scorer → Store

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐     ┌─────────────┐
│   FETCHER   │────▶│  NORMALIZER  │────▶│  VERIFIER   │────▶│  BASELINE   │
│             │     │              │     │             │     │             │
│ Input:      │     │ Input:       │     │ Input:      │     │ Input:      │
│ - URLs      │     │ - Raw HTML   │     │ - Normalized│     │ - Verified  │
│ - Selectors │     │ - JSON       │     │   Offers    │     │   Offers    │
│ - Credentials   │ - Selectors    │     │ - Catalog   │     │ - Quality   │
│               │   mapping      │     │   (products)│     │   Scores    │
│ Output:     │     │ Output:      │     │ Output:     │     │ Output:     │
│ - Raw HTML  │     │ - Product[]  │     │ - Verified  │     │ - Baseline  │
│ - JSON data │     │ - Offer[]    │     │   Offer[]   │     │   Model     │
│ - Screenshots   │ - Evidence[] │     │ - Evidence  │     │ - R² score  │
└─────────────┘     └──────────────┘     └──────────────┘     └──────┬──────┘
                                                                       │
┌─────────────┐     ┌──────────────┐     ┌─────────────┐             │
│   STORE     │◀────│   SCORER     │◀────┤             │             │
│             │     │              │     │             │             │
│ Input:      │     │ Input:       │     │             │             │
│ - All above │     │ - Verified   │     │             │             │
│   entities  │     │   Offers     │     │             │             │
│ - Scored    │     │ - Baseline   │     │             │             │
│   Products  │     │ - Quality    │     │             │             │
│ - Alerts    │     │   Scores     │     │             │             │
│             │     │ Output:      │     │             │             │
│ Output:     │     │ - Scored     │     │             │             │
│ - Persisted │     │   Product[]  │     │             │             │
│   state     │     │   (4-section)│     │             │             │
└─────────────┘     └──────────────┘     └─────────────┘             │
        │                   │                                        │
        │                   ▼                                        │
        │          ┌──────────────┐                                  │
        │          │  SCHEDULER   │                                  │
        │          │  (Alerts)    │                                  │
        │          │              │                                  │
        └─────────▶│ Re-runs      │                                  │
                   │ fetcher →    │                                  │
                   │ scorer for   │                                  │
                   │ active alerts│                                  │
                   └──────────────┘                                  │
```

**Key Invariants:**
1. **Fetcher** never writes to Store — only returns raw data
2. **Normalizer** is pure function: `raw_data → canonical_models` (testable, no side effects)
3. **Verifier** enriches with catalog data, computes `price_effective`, validates identity
4. **Baseline** is trained per subcategory, persisted to `data/baselines/`, versioned
5. **Scorer** produces final `ScoredProduct` with classification — single source of truth for UI
6. **Store** is the only persistence layer — all modules read/write through it

---

## 5. Database Schema (SQLite via SQLModel)

```sql
-- products: canonical product catalog
CREATE TABLE products (
    id              TEXT PRIMARY KEY,           -- slug: "sony-wh-1000xm5"
    name            TEXT NOT NULL,
    category        TEXT NOT NULL,              -- "headphones", "laptops", "gpus"
    subcategory     TEXT NOT NULL,              -- "over-ear-anc", "ultrabook", "rtx-40-series"
    brand           TEXT NOT NULL,
    model           TEXT NOT NULL,
    identifiers_gtin    TEXT,                   -- JSON array of EAN/UPC
    identifiers_mpn     TEXT,                   -- JSON array of MPN
    identifiers_parts   TEXT,                   -- JSON array of part numbers
    variants        TEXT,                       -- JSON: [{capacity, color, condition}]
    specs_chave     TEXT,                       -- JSON: quality-determining specs
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_subcategory ON products(subcategory);
CREATE INDEX idx_products_brand_model ON products(brand, model);

-- retailers: known stores with extraction config
CREATE TABLE retailers (
    id              TEXT PRIMARY KEY,           -- "kabum", "amazon_br", "mercadolivre"
    name            TEXT NOT NULL,
    base_url        TEXT NOT NULL,
    reputation      TEXT NOT NULL,              -- "high", "medium", "low"
    cashback_pct    REAL DEFAULT 0,
    free_shipping_threshold REAL,
    selectors       TEXT,                       -- JSON: CSS/XPath for price, seller, availability
    api_config      TEXT,                       -- JSON: if official API exists
    is_marketplace  BOOLEAN DEFAULT FALSE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- offers: each price observation from a retailer
CREATE TABLE offers (
    id              TEXT PRIMARY KEY,           -- UUID
    product_id      TEXT NOT NULL REFERENCES products(id),
    retailer_id     TEXT NOT NULL REFERENCES retailers(id),
    seller          TEXT,                       -- marketplace seller name
    price_raw       REAL NOT NULL,
    shipping        REAL DEFAULT 0,
    payment_method  TEXT NOT NULL,              -- "pix", "boleto", "card_1x", "card_parcelado"
    coupon_code     TEXT,
    coupon_value    REAL DEFAULT 0,
    cashback        REAL DEFAULT 0,
    price_effective REAL NOT NULL,              -- price_raw + shipping - coupon - cashback
    installments    INTEGER DEFAULT 1,
    availability    TEXT NOT NULL,              -- "in_stock", "limited", "pre_order", "out_of_stock"
    url             TEXT NOT NULL,
    collected_at    TIMESTAMP NOT NULL,
    evidence_hash   TEXT NOT NULL,              -- SHA256 of HTML snapshot
    evidence_path   TEXT,                       -- path to stored HTML screenshot
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (retailer_id) REFERENCES retailers(id)
);
CREATE INDEX idx_offers_product ON offers(product_id);
CREATE INDEX idx_offers_retailer ON offers(retailer_id);
CREATE INDEX idx_offers_collected ON offers(collected_at);
CREATE INDEX idx_offers_effective_price ON offers(price_effective);

-- quality_scores: independent quality assessments
CREATE TABLE quality_scores (
    id              TEXT PRIMARY KEY,           -- UUID
    product_id      TEXT NOT NULL REFERENCES products(id),
    source          TEXT NOT NULL,              -- "rtings", "notebookcheck", "techpowerup", "youtube:canal"
    overall         REAL NOT NULL,              -- 0-10 normalized
    sub_scores      TEXT,                       -- JSON: category-specific scores
    reviewer        TEXT,
    url             TEXT NOT NULL,
    date            DATE NOT NULL,
    weight          REAL DEFAULT 1.0,           -- source reliability weight
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_quality_product ON quality_scores(product_id);
CREATE INDEX idx_quality_source ON quality_scores(source);

-- baselines: logistic regression models per subcategory
CREATE TABLE baselines (
    subcategory     TEXT PRIMARY KEY,
    model_params    TEXT NOT NULL,              -- JSON: regression coefficients
    samples         INTEGER NOT NULL,
    r_squared       REAL NOT NULL,
    updated_at      TIMESTAMP NOT NULL,
    version         INTEGER DEFAULT 1
);

-- scored_products: computed results (materialized view, refreshed on scorer run)
CREATE TABLE scored_products (
    product_id      TEXT PRIMARY KEY REFERENCES products(id),
    best_offer_id   TEXT REFERENCES offers(id),
    quality_score   REAL NOT NULL,              -- weighted average of quality_scores
    expected_quality REAL NOT NULL,             -- baseline.predict(price_effective)
    efficiency_marginal REAL NOT NULL,          -- (quality - expected) / price_effective
    residual        REAL NOT NULL,              -- quality - expected
    classification  TEXT NOT NULL,              -- "sweet_spot", "undervalued", "ferrari_deal", "overvalued", "avoid"
    rationale       TEXT NOT NULL,
    computed_at     TIMESTAMP NOT NULL
);
CREATE INDEX idx_scored_classification ON scored_products(classification);
CREATE INDEX idx_scored_efficiency ON scored_products(efficiency_marginal);

-- alerts: user watch criteria
CREATE TABLE alerts (
    id              TEXT PRIMARY KEY,           -- UUID
    product_id      TEXT REFERENCES products(id),   -- NULL = category watch
    subcategory     TEXT,                       -- for category-level alerts
    max_price       REAL,                       -- trigger when price_effective ≤ max_price
    target_classification TEXT,                 -- trigger when classification matches
    cep             TEXT,                       -- for shipping calculation
    is_active       BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_checked    TIMESTAMP,
    last_triggered  TIMESTAMP,
    trigger_count   INTEGER DEFAULT 0
);
CREATE INDEX idx_alerts_active ON alerts(is_active);
CREATE INDEX idx_alerts_product ON alerts(product_id);

-- alert_triggers: history of alert activations
CREATE TABLE alert_triggers (
    id              TEXT PRIMARY KEY,           -- UUID
    alert_id        TEXT NOT NULL REFERENCES alerts(id),
    offer_id        TEXT NOT NULL REFERENCES offers(id),
    triggered_at    TIMESTAMP NOT NULL,
    price_effective REAL NOT NULL,
    classification  TEXT NOT NULL,
    notified        BOOLEAN DEFAULT FALSE
);
CREATE INDEX idx_triggers_alert ON alert_triggers(alert_id);
CREATE INDEX idx_triggers_time ON alert_triggers(triggered_at);

-- evidence: HTML snapshots for audit trail
CREATE TABLE evidence (
    hash            TEXT PRIMARY KEY,           -- SHA256
    content         BLOB NOT NULL,              -- compressed HTML
    source_url      TEXT NOT NULL,
    collected_at    TIMESTAMP NOT NULL,
    source_type     TEXT NOT NULL               -- "retailer", "quality", "comparator", "community"
);
```

---

## 6. API Interfaces

### 6.1 Internal API (Python Module Interface)

```python
# core/models.py — Canonical schemas (Pydantic v2)

class Product(BaseModel):
    id: str
    name: str
    category: str
    subcategory: str
    brand: str
    model: str
    identifiers: Identifiers
    variants: list[Variant]
    specs_chave: dict[str, Any]

class Offer(BaseModel):
    id: str
    product_id: str
    retailer_id: str
    seller: str | None
    price_raw: float
    shipping: float
    payment_method: PaymentMethod
    coupon: Coupon | None
    cashback: float
    price_effective: float  # computed
    installments: int
    availability: Availability
    url: HttpUrl
    collected_at: datetime
    evidence_hash: str

class QualityScore(BaseModel):
    id: str
    product_id: str
    source: str
    overall: float  # 0-10
    sub_scores: dict[str, float]
    reviewer: str | None
    url: HttpUrl
    date: date
    weight: float = 1.0

class Baseline(BaseModel):
    subcategory: str
    model: dict  # regression coefficients
    samples: int
    r_squared: float
    updated_at: datetime

class ScoredProduct(BaseModel):
    product: Product
    best_offer: Offer
    quality_score: float
    expected_quality: float
    efficiency_marginal: float
    residual: float
    classification: Classification  # Enum: sweet_spot, undervalued, ferrari_deal, overvalued, avoid
    rationale: str

class Alert(BaseModel):
    id: str
    product_id: str | None
    subcategory: str | None
    max_price: float | None
    target_classification: Classification | None
    cep: str | None
    is_active: bool
    created_at: datetime
```

### 6.2 Internal Module Functions

```python
# core/fetcher.py
async def fetch_product_offers(urls: list[str], selectors: RetailerSelectors) -> list[RawOfferData]:
    """Navigate with Playwright, extract price/seller/availability, return raw + screenshots."""

# core/normalizer.py
def normalize_offers(raw: list[RawOfferData], catalog: ProductCatalog) -> tuple[list[Product], list[Offer], list[Evidence]]:
    """Pure function: raw HTML/JSON → canonical Product, Offer, Evidence."""

# core/verifier.py
def verify_offers(offers: list[Offer], products: list[Product], retailers: list[Retailer]) -> list[VerifiedOffer]:
    """Identity match (GTIN/MPN), compute price_effective, seller reputation check."""

# core/baseline.py
class BaselineEngine:
    def train(self, subcategory: str, offers: list[VerifiedOffer], quality: list[QualityScore]) -> Baseline:
        """Logistic regression: price_effective → expected_quality. Persist to data/baselines/."""
    def predict(self, baseline: Baseline, price: float) -> float:
        """Return expected_quality for given price."""

# core/scorer.py
def score_products(
    verified_offers: list[VerifiedOffer],
    quality_scores: list[QualityScore],
    baseline: Baseline
) -> list[ScoredProduct]:
    """Compute marginal efficiency, 2σ residuals, classify into 4 sections."""

# core/store.py
class Store:
    # Products
    def upsert_products(self, products: list[Product]) -> None
    def get_products(self, category: str | None = None, subcategory: str | None = None) -> list[Product]
    
    # Offers
    def insert_offers(self, offers: list[Offer]) -> None
    def get_latest_offers(self, product_id: str) -> list[Offer]
    def get_offers_for_scoring(self, subcategory: str) -> list[VerifiedOffer]
    
    # Quality
    def upsert_quality_scores(self, scores: list[QualityScore]) -> None
    
    # Baselines
    def save_baseline(self, baseline: Baseline) -> None
    def load_baseline(self, subcategory: str) -> Baseline | None
    
    # Scored
    def upsert_scored(self, scored: list[ScoredProduct]) -> None
    def get_scored(self, classification: Classification | None = None) -> list[ScoredProduct]
    
    # Alerts
    def create_alert(self, alert: Alert) -> str
    def get_active_alerts(self) -> list[Alert]
    def record_trigger(self, trigger: AlertTrigger) -> None
    
    # Evidence
    def store_evidence(self, hash: str, content: bytes, meta: EvidenceMeta) -> None
    def get_evidence(self, hash: str) -> bytes | None

# core/scheduler.py
class AlertScheduler:
    def add_alert_job(self, alert: Alert, callback: Callable) -> None
    def remove_alert_job(self, alert_id: str) -> None
    async def run_check(self, alert: Alert) -> list[AlertTrigger]:
        """Fetch → normalize → verify → score → check trigger conditions."""
```

### 6.3 External API (FastAPI)

```python
# ui/api.py — OpenAPI spec generated automatically

app = FastAPI(title="Merreis API", version="1.0")

# POST /discover — Curva de Valor discovery
@app.post("/discover", response_model=DiscoverResponse)
async def discover(request: DiscoverRequest):
    """
    Input: category, budget, use_case, cep (optional), condition_preference
    Output: { sweet_spots, undervalued, ferrari_deals, avoid } with ScoredProduct[]
    """

# POST /validate — Single offer validation
@app.post("/validate", response_model=ValidateResponse)
async def validate(request: ValidateRequest):
    """
    Input: url, cep (optional)
    Output: verdict with verified offer, classification, rationale, evidence links
    """

# POST /watch — Create price watch
@app.post("/watch", response_model=WatchResponse)
async def watch(request: WatchRequest):
    """
    Input: product_id OR subcategory, max_price, target_classification, cep
    Output: alert_id
    """

# GET /alerts — List active alerts
@app.get("/alerts", response_model=list[AlertSummary])
async def list_alerts(active_only: bool = True)

# DELETE /alerts/{alert_id}
@app.delete("/alerts/{alert_id}")
async def remove_alert(alert_id: str)

# GET /catalog — Browse curated catalog
@app.get("/catalog", response_model=CatalogResponse)
async def catalog(category: str | None = None, subcategory: str | None = None)

# GET /catalog/{product_id}
@app.get("/catalog/{product_id}", response_model=ProductDetail)
async def product_detail(product_id: str)

# POST /catalog/update — Trigger catalog refresh from quality sources
@app.post("/catalog/update")
async def update_catalog(source: str | None = None)  # "rtings", "notebookcheck", etc.

# WebSocket /ws/dashboard — Real-time TUI/dashboard updates
@app.websocket("/ws/dashboard")
async def ws_dashboard(websocket: WebSocket):
    """Push scored product updates, alert triggers"""
```

**Request/Response Models:**

```python
class DiscoverRequest(BaseModel):
    category: str
    subcategory: str | None = None
    budget: float | None = None
    use_case: str  # free text: "casa/trabalho", "programacao/estudos", "1440p/raytracing"
    cep: str | None = None
    condition: Condition = Condition.NEW  # new, open_box, refurbished
    priority: Priority = Priority.BEST_OVERALL  # best_overall, lowest_price, best_value

class DiscoverResponse(BaseModel):
    category: str
    subcategory: str
    budget: float | None
    sweet_spots: list[ScoredProductSummary]
    undervalued: list[ScoredProductSummary]
    ferrari_deals: list[ScoredProductSummary]
    avoid: list[ScoredProductSummary]
    computed_at: datetime
    baseline_r_squared: float

class ValidateRequest(BaseModel):
    url: HttpUrl
    cep: str | None = None

class ValidateResponse(BaseModel):
    product: Product
    offer: VerifiedOffer
    classification: Classification
    rationale: str
    evidence_urls: list[str]
    warnings: list[str]
    verified_at: datetime

class WatchRequest(BaseModel):
    product_id: str | None = None
    subcategory: str | None = None
    max_price: float | None = None
    target_classification: Classification | None = None
    cep: str | None = None
```

---

## 7. Configuration Management

```python
# core/config.py — Pydantic Settings (validated, nested)

class Settings(BaseSettings):
    # App
    app_name: str = "merreis"
    environment: Literal["development", "production"] = "development"
    log_level: str = "INFO"
    data_dir: Path = Path.home() / ".local" / "share" / "merreis"
    
    # Database
    database_url: str = "sqlite:///{data_dir}/merreis.db"
    alerts_database_url: str = "sqlite:///{data_dir}/alerts.db"
    
    # Fetcher (Playwright)
    fetcher_headless: bool = True
    fetcher_timeout_ms: int = 30000
    fetcher_user_agent: str = "Mozilla/5.0 (compatible; Merreis/1.0; +https://merreis.dev)"
    fetcher_max_concurrent: int = 3
    fetcher_screenshot_on_error: bool = True
    fetcher_stealth: bool = True
    
    # Scheduler
    scheduler_check_interval_minutes: int = 30
    scheduler_max_instances: int = 1
    scheduler_timezone: str = "America/Sao_Paulo"
    
    # Baseline
    baseline_min_samples: int = 20
    baseline_retrain_interval_hours: int = 24
    baseline_outlier_threshold_sigma: float = 2.0
    
    # Scorer
    scorer_classification_thresholds: dict = {
        "sweet_spot_efficiency_min": 0.15,
        "undervalued_residual_min": 1.5,
        "ferrari_deal_quality_min": 8.5,
        "overvalued_residual_max": -1.5,
        "avoid_residual_max": -2.0,
    }
    
    # Brazil-specific
    default_cep: str = "01310-000"  # São Paulo fallback
    allowed_domains: list[str] = [
        "amazon.com.br", "mercadolivre.com.br", "magazineluiza.com.br",
        "kabum.com.br", "pichau.com.br", "terabyteshop.com.br",
        "fastshop.com.br", "casasbahia.com.br", "carrefour.com.br",
        "leroymerlin.com.br", "zoom.com.br", "buscape.com.br",
        "pelando.com.br", "promobit.com.br", "rtings.com",
        "notebookcheck.net", "techpowerup.com"
    ]
    
    # External APIs (optional, env-only)
    keepa_api_key: str | None = None
    shopsavvy_api_key: str | None = None
    
    # Security
    secrets_file: Path = Path.home() / ".config" / "merreis" / "secrets.yaml"
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        env_nested_delimiter = "__"
        extra = "ignore"

# Usage:
# settings = Settings()
# Settings _must_ be instantiated once at startup, passed as dependency
```

**Configuration Files (precedence: CLI args > env vars > .env > secrets.yaml > defaults):**
- `.env` — project-local overrides (gitignored)
- `~/.config/merreis/secrets.yaml` — API keys, sensitive (never in repo)
- `data/products.yaml`, `data/retailers.yaml`, `data/quality_sources.yaml` — curated knowledge (in repo)

---

## 8. Deployment Strategy

### 8.1 PyPI Package (`pip install merreis`)

```toml
# pyproject.toml (Hatch)
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[project]
name = "merreis"
version = "1.0.0"
description = "Curva de Valor Inteligente — Price intelligence for Brazil"
readme = "README.md"
license = {text = "MIT"}
requires-python = ">=3.11"
dependencies = [
    "typer[all]>=0.12",
    "textual>=0.70",
    "fastapi>=0.110",
    "uvicorn[standard]>=0.29",
    "playwright>=1.40",
    "pydantic>=2.7",
    "pydantic-settings>=2.3",
    "sqlmodel>=0.0.14",
    "apscheduler>=3.10",
    "ruff>=0.4",
    "black>=24.0",
    "mypy>=1.9",
    "pytest>=8.0",
    "pytest-asyncio>=0.23",
    "httpx>=0.27",
    "python-dotenv>=1.0",
    "pyyaml>=6.0",
    "msgpack>=1.0",
]

[project.optional-dependencies]
dev = ["pytest-cov", "pre-commit", "mypy", "ruff"]
api = ["fastapi", "uvicorn"]
tui = ["textual"]

[project.scripts]
merreis = "merreis.ui.cli:app"
merreis-api = "merreis.ui.api:run"
merreis-tui = "merreis.ui.tui:run"

[tool.hatch.build.targets.wheel]
packages = ["merreis"]

[tool.pytest.ini_options]
asyncio_mode = "auto"
testpaths = ["tests"]
python_files = "test_*.py"
python_functions = "test_*"

[tool.ruff]
line-length = 100
target-version = "py311"
lint.select = ["E", "F", "I", "W", "UP", "B", "C4", "T20"]
format.quote-style = "single"

[tool.black]
line-length = 100
target-version = ["py311"]

[tool.mypy]
python_version = "3.11"
strict = true
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
```

### 8.2 Standalone Binary (PyInstaller)

```yaml
# .github/workflows/build-binary.yml
name: Build Standalone Binary
on:
  release:
    types: [published]

jobs:
  build:
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
        python: ["3.11"]
    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with: {python-version: ${{ matrix.python }}}
      - name: Install dependencies
        run: |
          pip install hatch pyinstaller
          hatch env create
      - name: Install Playwright browsers
        run: hatch run playwright install chromium
      - name: Build binary
        run: |
          pyinstaller --onefile \
            --name merreis \
            --add-data "data:data" \
            --add-data "merreis/core/config.py:merreis/core" \
            --hidden-import=playwright \
            --hidden-import=playwright.sync_api \
            --hidden-import=playwright.async_api \
            src/merreis/ui/cli.py
      - name: Upload artifact
        uses: actions/upload-artifact@v4
        with:
          name: merreis-${{ matrix.os }}
          path: dist/merreis*
```

**Distribution:**
- `pip install merreis` — installs with Playwright browser download on first run
- Binary releases on GitHub — no Python needed, includes Chromium
- Homebrew formula (optional): `brew install merreis`

### 8.3 Runtime Data Directory

```
~/.local/share/merreis/
├── merreis.db              # Main SQLite database
├── alerts.db               # Alerts + triggers
├── baselines/              # JSON baseline models per subcategory
├── evidence/               # HTML snapshots (SHA256 named)
├── logs/                   # Structured logs (JSONL)
└── config.yaml             # User overrides (generated on first run)
```

---

## 9. Security Boundaries

### 9.1 Scraper Isolation

```
┌─────────────────────────────────────────────────────────────────┐
│                      MERREIS PROCESS                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│  │   FETCHER    │  │  NORMALIZER  │  │   VERIFIER/SCORER    │  │
│  │  (Playwright)│──▶│  (Pure fn)   │──▶│   (Pure fn + SQL)    │  │
│  │              │  │              │  │                      │  │
│  │ • Chromium   │  │ • No I/O     │  │ • No network         │  │
│  │ • Sandboxed  │  │ • No network │  │ • No browser         │  │
│  │ • No secrets │  │ • Deterministic│                    │  │
│  └──────────────┘  └──────────────┘  └──────────────────────┘  │
│         │                                                    │   │
│         ▼                                                    ▼   │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                    STORE (SQLite)                         │  │
│  │  • Only trusted data written                            │  │
│  │  • Evidence hashes verified on read                     │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

**Rules:**
- **Fetcher** runs Playwright in headless mode with `--no-sandbox` disabled (uses OS sandbox)
- **Fetcher** never receives secrets — cookies/auth via environment only
- **Normalizer/Verifier/Scorer** are pure functions — no network, no browser, no filesystem
- **Store** is the only component with write access to databases
- **Evidence** stored as SHA256-addressed blobs — content-addressed, tamper-evident

### 9.2 Secrets Management

```yaml
# ~/.config/merreis/secrets.yaml (gitignored, 600 permissions)
keepa_api_key: "xxx"
shopsavvy_api_key: "xxx"
# No other secrets — no database passwords, no JWT keys, no OAuth
```

- **No secrets in repository** — verified by `security-reviewer` agent + pre-commit hook
- **No credentials in code** — all external API keys via `Settings` (env/secrets.yaml)
- **CEP handling** — accepted as CLI arg / API param, used for shipping calc, **never persisted** beyond alert scope
- **HTML snapshots** — stored locally, never uploaded

### 9.3 Network Boundaries

- **Allowed domains only** — `Settings.allowed_domains` enforced by `validate-brazil-urls` hook
- **No external POST** — only GET/HEAD for scraping
- **Rate limiting** — `fetcher_max_concurrent: 3`, randomized delays between requests
- **Robots.txt respected** — Playwright checks before scrape (configurable per retailer)

---

## 10. Integration Points: ECC Hooks, Skills, Agents

### 10.1 ECC Hooks (`.claude/settings.json` + `.claude/hooks/`)

| Hook | Event | Script | Purpose |
|------|-------|--------|---------|
| `inject-merreis-context` | `SessionStart` | `hooks/inject-merreis-context.sh` | Load CEP, budget, preferences, catalog into context |
| `validate-brazil-urls` | `PreToolUse` (WebFetch/WebSearch/Bash) | `hooks/validate-brazil-urls.sh` | Block non-.br domains, phishing, non-allowed |
| `log-evidence` | `PostToolUse` (WebFetch/WebSearch) | `hooks/log-evidence.sh` | Log URL, query, timestamp, content hash to evidence log |
| `tdd-enforcer` | `PreToolUse` (Write/Edit in `core/`) | `hooks/tdd-enforcer.sh` | Require failing test before implementation |
| `lint-format` | `PostToolUse` (Write/Edit) | `hooks/lint-format.sh` | Auto ruff + black on save |
| `test-on-stop` | `Stop` | `hooks/test-on-stop.sh` | Run pytest before session end |

### 10.2 ECC Skills (`.claude/skills/`)

| Skill | Used By | Purpose |
|-------|---------|---------|
| `tdd-workflow` | `merreis-builder`, `chief-of-staff` | Red-Green-Refactor mandatory in `core/` |
| `blueprint` | `architect`, `planner` | Generate SPEC.md before coding |
| `agentic-engineering` | `chief-of-staff` | Parallel task delegation patterns |
| `search-first` | `merreis-researcher`, `researcher` | Web research before decisions |
| `data-analysis` | `merreis-analyst`, `analyst` | Regression, outliers, statistics |
| `research-methodology` | `merreis-researcher` | Rigor in data collection |
| `competitive-platform-analysis` | `merreis-researcher` | Compare retailers/comparators BR |
| `benchmark-methodology` | `merreis-analyst` | Product benchmarking |
| `api-connector-builder` | `merreis-builder` | Keepa/Zoom/retailer connectors |
| `ponytail` (full/ultra) | `merreis-builder` | Minimal, YAGNI, readable code |

### 10.3 Custom Merreis Agents (`.claude/agents/`)

```markdown
# merreis-researcher.md
---
name: merreis-researcher
description: Multi-source price/quality collection for Brazil market
tools: [Read, Glob, Grep, Bash, WebFetch, WebSearch]
hooks: [validate-brazil-urls, log-evidence]
---
# Collects from: lojas BR, comparadores, fontes qualidade, comunidades
# Outputs: products.yaml, retailers.yaml, quality_sources.yaml

# merreis-analyst.md
---
name: merreis-analyst
description: Baseline training, scoring, outlier detection
tools: [Read, Write, Bash, Python]
hooks: [tdd-enforcer, lint-format]
---
# Inputs: verified offers, quality scores
# Outputs: baseline models, scored products, classification

# merreis-validator.md
---
name: merreis-validator
description: Single link → complete verdict
tools: [Read, WebFetch, WebSearch]
hooks: [validate-brazil-urls, log-evidence]
---
# Input: URL + optional CEP
# Output: verified offer, classification, rationale, evidence

# merreis-monitor.md
---
name: merreis-monitor
description: Continuous watch + alert triggering
tools: [Read, Bash, WebFetch]
hooks: [SubagentStart schedules, SubagentStop logs]
---
# Manages alert lifecycle, triggers fetcher→scorer pipeline

# merreis-builder.md
---
name: merreis-builder
description: Implements core/, CLI, TUI, API
skills: [ponytail, tdd-workflow, blueprint]
hooks: [tdd-enforcer, lint-format, test-on-stop]
---
# The only agent that writes production code
```

### 10.4 Main Skill: `merreis-value-curve`

```markdown
# .claude/skills/merreis-value-curve/SKILL.md
---
name: merreis-value-curve
description: Orquestra pesquisa → análise → validação → monitoramento → build do Merreis
---
## Comandos

/merreis-value-curve discover <categoria> --orcamento <valor> --uso <descricao>
/merreis-value-curve validar <url> --cep <cep>
/merreis-value-curve monitorar <produto> --abaixo <preco> --cep <cep>
/merreis-value-curve catalogo atualizar --fonte <rtings|notebookcheck|...>

## Orquestração Interna
1. researcher → coleta multi-fonte paralela
2. analyst → baseline + scoring + outliers
3. validator → verifica ofertas específicas
4. monitor → agenda alerts contínuos
5. builder → implementa core/ + UI se necessário
```

---

## 11. Appendix: Key Architectural Decisions Log

| Decision | Date | Rationale |
|----------|------|-----------|
| Standalone product, zero ECC runtime | 2026-11-30 | Deployable independently, no framework lock-in |
| Python 3.11+ only | 2026-11-30 | Type hints, performance, ecosystem |
| SQLite + SQLModel | 2026-11-30 | Embedded, portable, Pydantic integration |
| Playwright over Scrapy/Requests | 2026-11-30 | JS-heavy Brazilian retail sites |
| TDD mandatory in `core/` | 2026-11-30 | Correctness of pipeline stages critical |
| Logistic regression baseline | 2026-11-30 | Interpretable, works with small samples, probabilistic |
| 2σ outlier threshold | 2026-11-30 | Standard statistical practice, tunable |
| 4-section classification | 2026-11-30 | Maps directly to Curva de Valor value prop |
| Brazil-only domains | 2026-11-30 | Legal, relevance, security |
| No secrets in repo | 2026-11-30 | Security reviewer requirement |
| Pydantic Settings for config | 2026-11-30 | Validation, env/.env/YAML, type-safe |
| PyInstaller for binary | 2026-11-30 | Single-file, cross-platform, no Python needed |

---

## 12. Next Steps

1. **Planner** → Generate `docs/SPEC.md` with detailed function signatures
2. **Architect** → Review this ARCHITECTURE.md, approve/amend
3. **Chief-of-Staff** → Bootstrap ECC agents/hooks/skills in `.claude/`
4. **Merreis-Researcher** → Populate `data/products.yaml`, `retailers.yaml`, `quality_sources.yaml`
5. **Merreis-Builder** (with ponytail + tdd-workflow) → Implement `core/models.py` → `store.py` → `fetcher.py` → `normalizer.py` → `verifier.py` → `baseline.py` → `scorer.py` → `scheduler.py`
6. **Merreis-Builder** → Implement `ui/cli.py`, `ui/tui.py`, `ui/api.py`
7. **Skill Author** → Create `.claude/skills/merreis-value-curve/SKILL.md`
8. **E2E Validation** → Test full pipeline on "fones over-ear ANC" category

---

*This document is the architectural source of truth for Merreis. All agents must adhere to these decisions. Update via Architect agent when decisions change.*