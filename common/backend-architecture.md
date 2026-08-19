# Backend Application Architecture

## Overview

This document defines the recommended backend application structure for a Python/FastAPI application. The architecture is designed around clear separation of concerns, predictable dependencies, maintainability, testability, and human-readable code.

The backend should follow a layered structure:

```text
routes/     → HTTP/API layer
services/   → Business logic and integrations
core/       → Domain logic and orchestration
common/     → Shared infrastructure and utilities
```

Each layer should have a clearly defined responsibility and should avoid taking on responsibilities belonging to another layer.

---

## Recommended Directory Structure

```text
project/
├── requirements.txt
├── service/
│   └── application.service
│
├── src/
│   ├── main.py                    # Application entry point
│   │
│   ├── common/                    # Shared infrastructure and utilities
│   │   ├── __init__.py
│   │   ├── app.py                 # FastAPI application factory
│   │   ├── logging.py             # Centralised logging configuration
│   │   ├── config.py              # Configuration loading
│   │   ├── exceptions.py          # Shared application exceptions
│   │   └── utils.py               # Generic reusable utilities
│   │
│   ├── core/                      # Domain logic and orchestration
│   │   ├── __init__.py
│   │   ├── models.py              # Core domain models
│   │   ├── processor.py           # Main workflow orchestration
│   │   ├── validation.py          # Domain validation
│   │   └── algorithms/            # Complex domain algorithms
│   │
│   ├── services/                  # Business logic and integrations
│   │   ├── __init__.py
│   │   ├── example.py             # Business/domain service
│   │   ├── database.py            # Database abstraction
│   │   ├── external_api.py        # External API integration
│   │   └── workers.py             # Background processing
│   │
│   ├── routes/                    # HTTP/API layer
│   │   ├── __init__.py
│   │   ├── example.py             # API endpoints
│   │   ├── health.py              # Health/status endpoints
│   │   └── middleware.py          # HTTP middleware
│   │
│   └── schemas/                   # API request/response schemas
│       ├── __init__.py
│       └── example.py
│
├── tests/
│   ├── test_routes/
│   ├── test_services/
│   ├── test_core/
│   └── test_common/
│
├── config/
│   ├── config_template.py
│   └── config_local.py
│
├── static/
│   └── templates/
│
└── knowledgebase/
    └── skills/
```

The exact names can change depending on the application, but the separation between responsibilities should remain consistent.

---

# Layer Responsibilities

## Routes Layer

**Location:** `src/routes/`

The routes layer is the HTTP boundary of the application.

Routes should be **thin**. They should receive HTTP input, validate it, call the appropriate service, and return the response.

### Routes should handle

* HTTP requests and responses
* Path and query parameters
* Request body parsing
* Authentication/authorisation dependencies
* API response formatting
* HTTP-specific error handling
* FastAPI router configuration

### Routes should not handle

* Complex business logic
* Database queries
* External API implementation
* Long-running processing
* Complex data transformation
* Domain algorithms

Example:

```python
@router.post("/items")
async def create_item(request: CreateItemRequest):
    result = item_service.create(request)
    return result
```

The route should delegate the actual work rather than implementing it.

---

# Services Layer

**Location:** `src/services/`

Services contain application-level business logic and integrations.

A service should represent a meaningful operation or integration rather than becoming a general-purpose dumping ground.

### Services should handle

* Business operations
* Database interaction through dedicated abstractions
* External API communication
* Data enrichment
* Background processing coordination
* Integration-specific logic
* Transactions and persistence workflows

Examples:

```text
services/
├── user.py
├── incident.py
├── notification.py
├── database.py
├── external_api.py
└── workers.py
```

External integrations should be isolated behind service interfaces so the rest of the application does not need to understand vendor-specific implementation details.

---

# Core Layer

**Location:** `src/core/`

The core layer contains the application's important domain behaviour and complex orchestration.

This is where business workflows, domain rules, algorithms, processing pipelines, and complex decision-making should live.

### Core should handle

* Domain rules
* Complex workflows
* Processing pipelines
* Algorithms
* Correlation and matching
* Domain validation
* Orchestration between multiple services

The core should not contain HTTP-specific behaviour.

For example:

```text
core/
├── processor.py
├── validation.py
├── grouping.py
├── similarity.py
└── algorithms/
```

The core should remain as independent as practical from frameworks and infrastructure.

---

# Common Layer

**Location:** `src/common/`

The common layer contains infrastructure and genuinely shared functionality.

Examples include:

* Application factory
* Logging
* Configuration
* Shared exceptions
* Generic utilities
* Application lifecycle management
* Common infrastructure helpers

Only place code here when it is genuinely shared.

Avoid turning `common/` into a miscellaneous collection of unrelated functions.

---

# Schemas Layer

**Location:** `src/schemas/`

Schemas define the structure of data crossing application boundaries.

Use schemas for:

* API requests
* API responses
* Validation models
* External integration payloads where appropriate

Keep API schemas separate from internal domain models when their purposes differ.

For example:

```text
schemas/
├── user.py
├── incident.py
└── authentication.py
```

---

# Data Access

Database access should be abstracted away from routes and core domain logic.

A typical structure is:

```text
services/
└── database.py
```

or, for larger applications:

```text
services/
└── database/
    ├── __init__.py
    ├── client.py
    ├── repositories/
    │   ├── users.py
    │   └── incidents.py
    └── models/
```

The rest of the application should not need to know how the database connection, queries, pooling, or transactions are implemented.

---

# External Integrations

External systems should be isolated behind dedicated adapters or services.

```text
services/
├── integrations/
│   ├── external_api.py
│   ├── notification.py
│   └── ticketing.py
```

The application should interact with these through clear interfaces rather than spreading vendor-specific API calls throughout the codebase.

This makes integrations easier to:

* Test
* Replace
* Mock
* Debug
* Maintain

---

# Dependency Direction

Dependencies should generally flow inward:

```text
HTTP
 ↓
routes
 ↓
services
 ↓
core
 ↓
shared infrastructure / abstractions
```

Avoid circular dependencies.

For example:

```text
routes → services
routes → core             acceptable where appropriate
services → core
core → services           should be carefully controlled
core → routes             avoid
services → routes         avoid
```

The domain/core layer should not depend on FastAPI route handlers.

---

# Background Processing

Long-running or asynchronous work should not be performed directly inside HTTP request handlers.

Use dedicated workers or processing services:

```text
routes/
    ↓
services/
    ↓
workers/
    ↓
core/
```

Workers should be responsible for execution and scheduling, while the actual business logic remains inside services/core components.

This keeps API requests responsive and makes background processing independently testable.

---

# Application Lifecycle

The application should have a single clear startup and shutdown mechanism.

```text
Application Factory
        │
        ├── Load configuration
        ├── Configure logging
        ├── Initialise dependencies
        ├── Initialise database connections
        ├── Start background workers
        │
        └── FastAPI application
```

Shutdown should reverse this process cleanly:

```text
Application Shutdown
        │
        ├── Stop accepting work
        ├── Stop background workers
        ├── Close external connections
        ├── Close database connections
        └── Release resources
```

---

# Configuration

Configuration should have one clearly defined source and loading mechanism.

```text
config/
├── config_template.py
└── config_local.py
```

Application code should access configuration through a central configuration interface rather than repeatedly reading environment variables or configuration files throughout the codebase.

Secrets should never be committed to source control.

---

# Testing Structure

Tests should broadly mirror the application structure:

```text
tests/
├── test_routes/
├── test_services/
├── test_core/
├── test_common/
└── integration/
```

### Unit tests

Test individual functions, classes, and domain behaviours in isolation.

### Integration tests

Test interactions between components such as:

* Database access
* External integrations
* Service workflows
* API endpoints

### End-to-end tests

Test important complete application workflows from the API boundary through to the required backend operations.

---

# Design Principles

The backend should follow these principles:

1. **Keep routes thin.**
2. **Keep business logic out of HTTP handlers.**
3. **Keep integrations isolated.**
4. **Prefer small, focused modules.**
5. **Use dependency injection where it improves testability.**
6. **Avoid unnecessary abstractions.**
7. **Avoid circular dependencies.**
8. **Keep domain logic independent from frameworks where practical.**
9. **Prefer explicit code over clever code.**
10. **Keep functions and classes focused on one responsibility.**
11. **Do not duplicate business logic across routes or services.**
12. **Use consistent naming and project-wide conventions.**
13. **Make dependencies explicit.**
14. **Keep configuration centralised.**
15. **Write code for the next developer, not just the current implementation.**

---

# Architecture Rule

When adding new backend functionality, first determine **which responsibility the code belongs to**.

Ask:

```text
Is this HTTP handling?
        ↓
      routes/

Is this business logic or an integration?
        ↓
      services/

Is this domain logic, orchestration, or an algorithm?
        ↓
      core/

Is this shared infrastructure?
        ↓
      common/

Is this an API/data validation model?
        ↓
      schemas/
```

Do not add code to a directory simply because it is convenient. Place it according to its responsibility.

The structure should make it possible for a developer unfamiliar with a feature to locate its API boundary, business logic, domain behaviour, integrations, data access, and tests without having to understand the entire application first.
