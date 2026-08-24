---
name: logging-skill
description: "Use when creating loggers or adding logging to services/routes/modules: create_logger from common.log_utils, rotation, system loggers at startup, optional disabled-by-default Teams/email handlers."
---

# Logging Skill — Jagskill Framework

File-based logging via the project's `common.log_utils` module, with optional Teams/email alerts that are **created but disabled by default** — they no-op until webhook/SMTP config exists.

## Usage

```python
from common.log_utils import create_logger

logger = create_logger(name="siem_monitor", log_file="siem_monitor.log")
logger = create_logger(name="my_service", log_file="svc.log", use_general_logger=True)  # + captures stdout to general.log
logger = create_logger(name="my_service", log_file="svc.log", level=logging.INFO)       # override default DEBUG
```

Once at application startup (main entry point):

```python
from common.log_utils import init_system_loggers
init_system_loggers()   # creates fastapi.log, service.log, psa_loop.log — never per-request
```

## Handlers created by `create_logger()`

| Handler | Active by default | Level | Notes |
|---|---|---|---|
| StreamHandler (console) | yes | DEBUG | |
| FileHandler → `/logs/` | yes | DEBUG | folder created at runtime; fallback path if unwritable |
| TimedRotatingFileHandler | yes | DEBUG | rotates midnight, keeps 7 days |
| TeamsHandler | **no** | WARNING+ | activates when `TEAMS_WEBHOOK_URL` set |
| EmailHandler | **no** | ERROR+ | activates when `EMAIL_ENABLED=True` + SMTP config |

Disabled handlers are inert by design: `emit()` checks config and returns without sending — no failed attempts in dev, no loops, no spam. Failures while sending log to a fallback logger.

### Enabling notifications (config/.env)

```ini
TEAMS_WEBHOOK_URL=https://your-teams-instance/ep/messages/send
TEAMS_CHANNEL=<program>_logging

EMAIL_ENABLED=True
EMAIL_SMTP_HOST=smtp.example.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=user@example.com
EMAIL_SMTP_PASSWORD=***
EMAIL_FROM_ADDRESS=<Program> <no-reply@example.com>
EMAIL_RECIPIENTS=["dev-team@example.com"]
# graphapi endpoint may be used instead of SMTP for mail
```

Email templates: ERROR red / WARNING amber / INFO+ blue. Subject: `<program> Error - {logger_name}` (` - TEST_MODE: True` appended when TEST_MODE).

## Rules

1. `init_system_loggers()` once at startup; per-module loggers via `create_logger()` with descriptive names (`"siem_monitor"`, not `"log1"`).
2. Exceptions: always `logger.exception()` inside except blocks (includes traceback).
3. `use_general_logger=True` only when stdout capture is needed.
4. Duplicate-log troubleshooting: `create_logger` clears existing handlers before adding new ones.

Log levels: `debug` detail · `info` operational · `warning` unexpected-but-handled · `error` handled failure · `critical` severe · `exception` ALWAYS for exception blocks.
