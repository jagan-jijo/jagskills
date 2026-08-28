---
name: logging-skill
description: "Use when creating loggers or adding logging to services, routes, or modules: repository-aligned configuration, rotation, structured context, exception tracebacks, and optional provider-neutral alert adapters."
---

# Logging

Use the repository's existing logging configuration. Do not create a second logging
stack when the project already has one. Keep transport-specific alerting behind an
adapter configured by the deployment environment.

## Usage

```python
import logging

logger = logging.getLogger(__name__)
```

Configure handlers once at the application entry point, never per request or per
operation. Prefer the project's established configuration function when one exists.

## Handler guidance

| Handler | Typical use | Guidance |
|---|---|---|
| Console | Local development and container output | Use the deployment's configured level and format |
| Rotating file | Hosts that require local log files | Configure path and retention outside application code |
| Structured output | Searchable production logs | Add stable fields without leaking secrets |
| Alert adapter | High-severity operational notifications | Keep provider-neutral and disabled without configuration |

An alert adapter must fail safely: logging must not crash application work, recurse
through the same failing handler, or send when required configuration is absent.

## Rules

1. Configure logging once at startup; module loggers use `logging.getLogger(__name__)`.
2. Use `logger.exception()` inside exception handlers when a traceback is useful.
3. Add structured context with descriptive field names derived from the current project.
4. Never log secrets, credentials, access tokens, or unnecessary personal data.
5. If messages are duplicated, inspect logger propagation and repeated handler setup.

Log levels: `debug` detail · `info` operational · `warning` unexpected-but-handled · `error` handled failure · `critical` severe · `exception` handled failure with traceback.
