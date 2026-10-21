---
name: backend-architecture
description: "Use when adding backend functionality or deciding where new code belongs in a Python/Django/FastAPI service: 4-tier layered structure (routes/views -> services -> processors -> managers -> clients), dependency direction, data access, AI model adapters, lifecycle, testing layout."
---

# Backend Architecture (4-Tier Separation: Clients, Managers, Processors, Services)

Enforce a strict separation of concerns across four domain tiers beneath a thin HTTP/CLI/MCP route layer:

```text
routes / views → Thin HTTP/API/UI transport layer
services/      → Top-level application & tenant lifecycle services (boots app, multi-tenant/update services)
processors/    → Global orchestrators coordinating operations across multiple managers
managers/      → Single-domain process handlers that talk to clients and domain models
clients/       → External system & I/O adapters (AI SDKs, browsers, filesystems, external APIs)
schemas/       → API request/response validation models (Pydantic)
```

Exact folder names may be nested inside a Django app (e.g. `documents/{clients,managers,processors,services}/`) or under `src/`; the responsibility boundaries must never blur.

## Directory Layout (Django & Service Pattern)

```text
project/
├── app_or_package/
│   ├── apps.py                  # Boots AppService on startup
│   ├── views.py / routes/       # Thin HTTP/UI/API transport handlers
│   ├── schemas.py               # Pydantic request/response boundary models
│   ├── services/                # Top-level services (AppService, TenantService, UpdateService)
│   ├── processors/              # Multi-manager orchestrators (DocumentProcessor, InvoiceProcessor)
│   ├── managers/                # Single-domain process managers (ConfigManager, PricingManager, AIManager)
│   └── clients/                 # External I/O & SDK clients (AIClient, PDFClient, StorageClient)
├── tests/                       # Unit, contract, and integration suites mirroring the tiers
├── config/                      # Settings and environment configuration
└── .jagskill                    # Project-specific architecture & coding conventions
```

## Layer Responsibilities

| Layer | Handles | Must NOT handle |
|---|---|---|
| **routes / views** | HTTP in/out, URL params, `@validate_body`, `@rate_limit`, `@api_errors`, template rendering, redirects | Domain math, direct file/SDK I/O, multi-step orchestration |
| **services** | Top-level application startup (`AppService`), Django/frontend lifecycle, multi-tenant service operations (`TenantService`), system-wide update/sync services (`UpdateService`) | Low-level binary/network I/O or raw third-party SDK calls |
| **processors** | Global orchestration across multiple managers (e.g. `InvoiceProcessor` combining `PricingManager`, `RenderingManager`, and `ArtifactManager`) | Raw HTTP request objects or direct third-party library calls |
| **managers** | Single-domain process logic, validation rules, and state transitions; talks to `clients/` and ORM models | Cross-domain orchestration or raw socket/subprocess management |
| **clients** | Anything that talks to an external system, SDK, binary, or filesystem (`apple-fm-sdk`, Ollama, OpenRouter, Playwright, PyMuPDF, `python-docx`, YAML disk I/O) | Business rules, pricing guardrails, or HTTP view responses |
| **schemas** | API boundary data shapes (`RequestModel` with `extra="forbid"`, `ResponseModel` with `extra="allow"`) | Database queries or side effects |

Routes/views stay thin — validate, delegate to a Service or Processor, and return:

```python
@require_POST
@rate_limit(limit=20, window=60, scope="invoice_quick")
@api_errors("invoice.quick")
@validate_body(QuickInvoiceRequest)
def api_quick_invoice(request: HttpRequest, payload: QuickInvoiceRequest) -> JsonResponse:
    result = InvoiceProcessor.create_quick_invoice(slug=_active_slug(request), payload=payload)
    return json_ok(**result)
```

## Dependency Direction

Flows strictly inward/downward:

```text
HTTP/CLI/MCP → views/routes → services → processors → managers → clients
```

- `views → services` or `views → processors`: allowed.
- `services → processors → managers → clients`: standard downward flow.
- `clients → managers`, `managers → processors`, or any tier importing `views`: **never**.
- No circular dependencies.

## External Systems & AI Pipeline (`clients/ai_client.py` + `managers/ai_manager.py`)

All external systems live behind dedicated clients in `clients/` so vendor SDKs and network calls never leak into business logic:

- **AI Rewriting Pipeline**:
  1. **On-Device Apple Intelligence (`apple-fm-sdk`)**: Primary local provider on macOS (`https://github.com/apple/python-apple-fm-sdk.git`) via `fm.SystemLanguageModel()` and `fm.LanguageModelSession()`, or via a lightweight host bridge (`APPLE_FM_BRIDGE_URL`, e.g. `http://host.docker.internal:11435`) when running inside a Linux Docker container on a Mac host.
  2. **Ollama (`OLLAMA_BASE_URL`)**: Local/container LLM fallback (`http://localhost:11434` or `http://host.docker.internal:11434`) for free open-weights rewriting.
  3. **OpenRouter (`OPENROUTER_API_KEY`)**: Cloud fallback (`https://openrouter.ai/api/v1/chat/completions`) targeting free-tier models (`meta-llama/llama-3.3-70b-instruct:free`).
  4. **Deterministic Fallback**: Offline safe text normalization when no AI runtime is reachable.

## Placement Rule

Before adding code, ask which responsibility it owns:

```text
Talks to external API, SDK, binary, or disk?   → clients/
Manages one domain process using a client?     → managers/
Orchestrates a workflow across 2+ managers?    → processors/
Top-level app startup, tenant, or sync service? → services/
HTTP request/response or HTML template view?   → views.py / routes/
API request/response validation model?         → schemas.py
```

Never place code by convenience. A newcomer should be able to locate any feature's API boundary, logic, integrations, and tests without understanding the whole app.

## Design Principles

1. Thin routes; no business logic in handlers. 2. Isolated integrations. 3. Small focused modules. 4. DI where it improves testability. 5. No unnecessary abstractions or circular deps. 6. Domain logic framework-independent where practical. 7. Explicit over clever. 8. One responsibility per function/class. 9. No duplicated business logic. 10. Consistent naming. 11. Explicit dependencies. 12. Centralised config. 13. Write for the next developer.
