---
name: logging-skill
description: "Use this skill to create loggers with optional Teams logger and email alerts using log_utils. Handlers are available but disabled by default — configure webhook/SMTP as needed."
---
# Logging Skill — Jagskill Framework

Use this skill to create loggers with file output, and optional Microsoft Teams notifications and email alerts using the project's `common.log_utils` module.

**Important:** Email handlers and Teams handlers are **available but disabled by default**. They are created at logger initialization but not pre-configured with active URLs or webhook endpoints. Configure them via your project's configuration when ready.

## When to Use

- Creating new loggers in Program services, routes, or research modules
- You need file-based logs that rotate daily
- You want ERROR-level emails sent to developers on production failures (configure when ready)
- You want Teams notifications for WARNING+ (configure webhook when ready)
- Following the project's `.jagskill` / `jagskill` logging conventions

## Core Concepts

The `common.log_utils.create_logger()` function creates a fully configured logger with:

| Handler | When Added | Log Level | Purpose | Configurable |
|---------|-----------|-----------|---------|-------------|
| `StreamHandler` (console) | Always | DEBUG | Console output | N/A |
| `FileHandler` | Always | DEBUG | Application log folder (`/logs/`) | N/A |
| `TimedRotatingFileHandler` | Always (if writable) | DEBUG | Rotates midnight, keeps 7 days | N/A |
| `EmailHandler` | Created but **disabled** by default | ERROR | Sends email alerts on ERROR (configure SMTP in config) | Yes — set `EMAIL_ENABLED=True` in config |
| `TeamsHandler` | Created but **disabled** by default | WARNING / ERROR | Posts to Teams channel (configure webhook in config) | Yes — set `TEAMS_WEBHOOK_URL` in config |

**Key point:** The handlers are **instantiated but inactive** — they do not post/send until you configure the webhook URL or SMTP settings in your environment configuration. This prevents failed email/Teams attempts during development or misconfigured environments.

## Usage

### Basic Logger Creation

```python
from common.log_utils import create_logger

logger = create_logger(
    name="my_service",
    log_file="my_service.log",
    use_general_logger=False
)
```

### With General Logger (also logs stdout)

```python
logger = create_logger(
    name="my_service",
    log_file="my_service.log",
    use_general_logger=True
)
```

### Logger with Custom Level (override default DEBUG)

```python
import logging
logger = create_logger(
    name="my_service",
    log_file="my_service.log",
    use_general_logger=False,
    level=logging.INFO  # optional level parameter
)
```

## Optional Teams Logger

Teams notifications are **created but disabled by default**. To enable:

1. Set `TEAMS_WEBHOOK_URL` in your configuration (e.g., `https://your-service-url/ep/messages/send`)
2. The Teams handler will be automatically activated for WARNING and above
3. Channel name can be customized (default: `service_logging`)

To disable or reset: remove or empty the `TEAMS_WEBHOOK_URL` config value.

**Without configured webhook:** The Teams handler is added to the logger but `emit()` is a no-op — no messages are posted, no errors are thrown.

## Email Alerts

Email alerts are **created but disabled by default**. To enable:

1. Configure SMTP settings in your project configuration:
   - `EMAIL_SMTP_HOST`
   - `EMAIL_SMTP_PORT`
   - `EMAIL_SMTP_USER`
   - `EMAIL_SMTP_PASSWORD`
   - `EMAIL_FROM_ADDRESS`
   - `EMAIL_RECIPIENTS` (list of addresses)
2. Set `EMAIL_ENABLED=True` in configuration
3. The Email handler will be automatically activated for ERROR and above

**Email templates:**
- **ERROR**: Red template 
- **WARNING**: Amber template
- **INFO and below**: Blue template

**Email subject:** `<program> Error - {logger_name}` — appends ` - TEST_MODE: True` if `TEST_MODE` is active.

**Without configured SMTP:** The Email handler is added to the logger but `emit()` captures the failure and logs it to a fallback logger — no email is sent, no loops occur.

## Initializing System Loggers Once at Startup

Call `init_system_loggers()` once at application startup (typically in your main entry point) to create the default system loggers:

```python
from common.log_utils import init_system_loggers

init_system_loggers()  # Creates system loggers with handlers (email/Teams disabled until configured)
```

System loggers initialised here:
- `fastapi` → `fastapi.log`
- `service` → `service.log`
- `psa_loop` → `psa_loop.log`

Then use `create_logger()` for service-specific loggers.

## Best Practices

1. **Call `init_system_loggers()` once at startup** — do not recreate system loggers per-request
2. **Use descriptive logger names** — include the module/service name (e.g., `"siem_monitor"`, `"status_check"`)
3. **Use `use_general_logger=True` only if you need stdout captured** — this adds a `general.log` file and redirects `sys.stdout`
4. **Log exceptions with `logger.exception()`** — includes full traceback in the log
5. **Handlers are available but inactive by default** — configure webhook/SMTP in your config when ready
6. **Email/Teams failures are caught and logged to a fallback logger** — if send fails, the failure itself is logged (no email loops, no Teams spam)
7. **Log file folder:** `/logs/` in the source code folder — created at runtime if it doesn't exist

## Code Examples

### Example 1: Service logger (handlers disabled, file logging only)

```python
from common.log_utils import create_logger

logger = create_logger(
    name="siem_monitor",
    log_file="siem_monitor.log",
    use_general_logger=False
)
# File logging works immediately
# Email and Teams handlers are created but inactive — configure webhook/SMTP to enable
# logger.info("SIEM monitor started")  → written to file only
# logger.error("SIEM failure")       → written to file only (no email/Teams until configured)
```

### Example 2: Test logger (handlers disabled)

```python
from common.log_utils import create_logger

logger = create_logger(
    name="test_runner",
    log_file="test_runner.log",
    use_general_logger=False
)
# ERROR logs go to file only
# To enable email: set EMAIL_ENABLED=True and SMTP config in environment
# To enable Teams: set TEAMS_WEBHOOK_URL in environment
```

### Example 3: Logger with general output capture

```python
from common.log_utils import create_logger

logger = create_logger(
    name="data_pipeline",
    log_file="data_pipeline.log",
    use_general_logger=True
)
# Captures print() output to general.log
# File, email, and Teams handlers all created but inactive until configured
```

## Troubleshooting

- **No Teams messages:** Verify `TEAMS_WEBHOOK_URL` is set in config, and the URL format is correct
- **Emails not sending:** Check SMTP configuration and that `EMAIL_ENABLED=True` is set
- **Duplicate logs:** `create_logger` clears existing handlers before adding new ones (`if custom_logger.hasHandlers(): custom_logger.handlers.clear()`)
- **Permission errors on log file:** Fallback path is available if the primary log folder is unwritable
- **Handlers seem inactive:** By design — email and Teams handlers are disabled by default. Configure them in your project config to activate.

## Handler Configuration

To enable Teams or Email handlers, configure the following in your project (typically in a `.env` or config file):

```ini
# Teams configuration
TEAMS_WEBHOOK_URL=https://your-teamsc-instance/ep/messages/send
TEAMS_CHANNEL=<program>_logging 

# Email configuration
EMAIL_ENABLED=True
EMAIL_SMTP_HOST=smtp.example.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=user@example.com
EMAIL_SMTP_PASSWORD=••••••••
EMAIL_FROM_ADDRESS=<Program name> <no-reply@example.com>
EMAIL_RECIPIENTS=["dev-team@example.com", "ops-team@example.com"]
(use either this or graphapi endpoint to send mails)
```

Once these are set, restart your application and the handlers will become active automatically.

## Handler Implementation Notes

The `common.log_utils` module provides handler classes that are **instantiated but inactive**:

- **TeamsHandler**: Added to logger in `__init__`, but `emit()` checks for `webhook_url` — if None or empty, it's a no-op
- **EmailHandler**: Added to logger in `__init__`, but `emit()` checks for `smtp_config` — if not fully configured, it logs to fallback and returns

This "create but disable by default" pattern ensures:
- Loggers work out-of-the-box with file logging only
- No failed email/Teams attempts during development
- Easy activation when production configuration is ready
- Fail-safes prevent loops or spam if config is partially set