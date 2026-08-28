---
name: api-design
description: "Use when designing Python APIs, adding public functions/classes, changing signatures, deprecating, or versioning. Covers additive vs breaking changes, deprecation lifecycle, keyword-only args, exception hierarchies, structured returns, and fail-loud error handling."
---

# Python API Design

Principles: simple things simple, complex things possible · similar operations work similarly · least surprise · discoverable via autocomplete.

## Additive vs Breaking Change

Dividing question: can code written against the old API still run unchanged?

**Additive (minor release):**
- New function, class, or method.
- Keyword-only parameter *with a default*.
- Widening what an argument accepts (`str` → `str | Path`).
- Appending a field to a returned dataclass/NamedTuple — never reorder.

**Breaking (major release only):**
- Removing/renaming anything public; removing a parameter; making optional required.
- Changing return type, defaults, or observable behavior.
- Tightening accepted types; reordering positionals.

When in doubt, assume someone depends on current behavior — including behavior you consider a bug.

## What "Public" Means

- `__all__` declares public names; everything else is fair game to change.
- Leading `_` marks private regardless of `__all__`.
- Documented + reachable without underscore = public, even if unlisted.

Keep the public surface small: every export is a promise maintained forever.

## Deprecation Lifecycle

Three phases across versions — never skip from working to removed in one release:

1. **Warn** (minor): keep old working, emit `DeprecationWarning` naming replacement.
2. **Document**: docstring/docs state removal version + migration path.
3. **Remove** (major only, after users had an overlap window).

```python
from .release_policy import OLD_ENCODE_REMOVAL_RELEASE

def old_encode(value):
    warnings.warn(
        f"old_encode() is deprecated and will be removed in {OLD_ENCODE_REMOVAL_RELEASE}; use encode().",
        DeprecationWarning,
        stacklevel=2,   # points at the caller's line, not yours
    )
    return encode(value)
```

Deprecate a changed default with a sentinel so you can warn during overlap:

```python
from .release_policy import VERIFY_DEFAULT_CHANGE_RELEASE

_UNSET = object()

def fetch(url, *, verify=_UNSET):
    if verify is _UNSET:
        warnings.warn(
            f"verify will default to True in {VERIFY_DEFAULT_CHANGE_RELEASE}; pass it explicitly.",
            DeprecationWarning,
            stacklevel=2,
        )
        verify = False
```

Feature-flag risky new behavior off by default (`strict=False`), flip the default in a future major release. Name flags for behavior, not chronology (`strict=`, not `new_mode=`); retire the flag once transitioned.

## Signature and Return Patterns

**Keyword-only options** keep call sites readable and signatures evolvable:

```python
def connect(host: str, *, port: int = 5432, tls: bool = True, timeout: float = 30.0) -> Connection: ...
connect("db.internal", port=6432, timeout=5.0)   # readable; no boolean trap
```

**Config object over ballooning signature** (prefer dataclass; fluent builder only when construction is genuinely stepwise):

```python
@dataclass(frozen=True)
class RetryPolicy:
    attempts: int = 3
    backoff: float = 0.5

client = Client(retry=RetryPolicy(attempts=5))
```

**Factories:** classmethod for alternate constructors of known type (`Image.from_path`); module-level function when concrete type should stay hidden (`open_store(url)` by scheme).

**Structured returns** over bare tuples/dicts — self-documenting, extensible without breaking unpackers:

```python
class ParsedURL(NamedTuple):
    scheme: str
    host: str
    port: int
    path: str
```

**Context managers** for anything that must be released (connections, locks, transactions):

```python
@contextmanager
def managed_transaction(connection):
    active_transaction = connection.begin()
    try:
        yield active_transaction
        active_transaction.commit()
    except Exception:
        active_transaction.rollback()
        raise
```

**Protocols** for extension by shape instead of inheritance:

```python
@runtime_checkable
class Serializer(Protocol):
    def dumps(self, value: object) -> bytes: ...
    def loads(self, data: bytes) -> object: ...
```

## Exception Hierarchy

One base so callers can catch everything from your library with one `except`; subclass by what the caller does about it, not where thrown:

```python
class LibraryError(Exception): ...
class ValidationError(LibraryError): ...
class TimeoutError(LibraryError): ...

raise ValidationError(f"Latitude is out of range: {latitude}. Check coordinate order.")
```

Never raise bare `Exception` or naked built-ins from library code.

## Fail Loud, Not Silent

The most expensive bugs make failure indistinguishable from success.

- **No success sentinel on the failure path.** `except Exception: status = "READY"` reports failed jobs as complete. Use distinct terminal states (`READY` / `ERROR`) and `log.exception()`.
- **Don't collapse distinct failures into one generic message** — catch specific exceptions; let unknown ones propagate.
- **Empty/partial results are not error signals.** A truncated fetch aggregated as complete produces silently wrong analytics. Raise or return an explicit "incomplete" marker the caller must check.
- **A no-op on unexpected input is silent corruption.** Skipping bad rows/keys quietly leaves callers believing work applied — raise, warn, or return per-item errors.
- **Validation before mutation.** Validate every parameter before the first side effect; otherwise a late validation error corrupts caller state. Test: snapshot state, trigger late error, assert unchanged.
- **Empty filter ≠ all clear.** `[r for r in rules if ...] == []` must raise "no rules match", not report a perfect score.
- **Never fabricate fallback data** on fetch failure — surface the failure; a visible error beats a plausible lie.
- **Meter external spend at the request boundary**, not around a paginated helper that hides N requests behind one call.

## Review Checklist

```text
Naming:      self-documenting; consistent patterns; booleans read naturally
Parameters:  minimal required; sensible safe defaults; keyword-only options
Errors:      library base exception; context + hints; failures fail loud
             empty/partial never masquerades as complete; no silent no-ops
             validation precedes mutation
Evolution:   additive vs breaking classified correctly; deprecations warn first
Surface:     __all__ minimal; private names underscored
```
