---
name: backend-architecture
description: "Use when adding backend functionality or deciding where new code belongs in a Python/FastAPI service: layered structure (routes/services/core/common/schemas), dependency direction, data access, background work, lifecycle, testing layout."
---

# Backend Architecture

Layered structure with clear separation of concerns:

```text
routes/     → HTTP/API layer
services/   → Business logic and integrations
core/       → Domain logic and orchestration
common/     → Shared infrastructure
schemas/    → API request/response models
```

Exact names may vary per app; the responsibility separation must not.

## Directory Layout

```text
project/
├── src/
│   ├── main.py                  # Entry point
│   ├── common/                  # app factory, logging, config, exceptions, utils
│   ├── core/                    # domain models, orchestration, validation, algorithms/
│   ├── services/                # business services, database abstraction, external APIs, workers
│   ├── routes/                  # endpoints, health, middleware
│   └── schemas/                 # API request/response models
├── tests/                       # test_routes/ test_services/ test_core/ test_common/ integration/
├── config/                      # config_template + config_local (local only, never committed)
└── requirements.txt / pyproject.toml
```

## Layer Responsibilities

| Layer | Handles | Must NOT handle |
|---|---|---|
| **routes** | HTTP in/out, params, body parsing, auth deps, response formatting, HTTP errors | business logic, DB queries, external API calls, long processing |
| **services** | business operations, DB access via abstractions, external integrations, transactions | HTTP concerns, domain algorithms |
| **core** | domain rules, workflows, pipelines, algorithms, correlation/matching, multi-service orchestration | anything HTTP-specific; framework coupling where practical |
| **common** | genuinely shared infrastructure: app factory, logging, config, exceptions | a dumping ground for unrelated functions |
| **schemas** | API boundary data shapes; keep separate from internal domain models | internal-only types |

Routes stay thin — validate, delegate to a service, return:

```python
@router.post("/items")
async def create_item(request: CreateItemRequest):
    return item_service.create(request)
```

## Dependency Direction

Flows inward: `HTTP → routes → services → core → shared infra`.

- `routes → services`, `routes → core`, `services → core`: fine.
- `core → services`: carefully controlled. `core → routes`, `services → routes`: never.

No circular dependencies.

## Data Access & Integrations

DB access lives behind an abstraction (`services/database.py`, or `database/client.py` + `repositories/` for larger apps). Nothing outside knows about connection pooling or query details.

External systems are isolated behind dedicated adapters (`services/integrations/`) so vendor calls don't spread through the codebase — easier to test, replace, mock, debug.

## Background Work

Never run long work inside HTTP handlers. Routes → services → workers → core. Workers own execution/scheduling; business logic stays in services/core so both are independently testable.

## Lifecycle

One clear startup path (factory): load config → configure logging → init dependencies → init DB → start workers. Shutdown reverses it cleanly. Configuration has one source and one loading mechanism accessed via a central interface — secrets never committed.

## Testing

Tests mirror the structure (`tests/test_routes|test_services|test_core|test_common` + `integration/`):

- **Unit**: functions/classes/domain behavior isolated
- **Integration**: DB access, external integrations, service workflows, endpoints
- **E2E**: complete workflows from the API boundary

## Placement Rule

Before adding code, ask which responsibility it is:

```text
HTTP handling?            → routes/
Business logic/integration? → services/
Domain/orchestration/algorithm? → core/
Shared infrastructure?    → common/
API/data validation model? → schemas/
```

Never place code by convenience. A newcomer should be able to locate any feature's API boundary, logic, integrations, and tests without understanding the whole app.

## Design Principles

1. Thin routes; no business logic in handlers. 2. Isolated integrations. 3. Small focused modules. 4. DI where it improves testability. 5. No unnecessary abstractions or circular deps. 6. Domain logic framework-independent where practical. 7. Explicit over clever. 8. One responsibility per function/class. 9. No duplicated business logic. 10. Consistent naming. 11. Explicit dependencies. 12. Centralised config. 13. Write for the next developer.
