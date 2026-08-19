# API Evolution

Changing a published API without breaking the people who depend on it. This file
covers the *design* decisions of evolution. For the mechanics of emitting
deprecation warnings and coordinating them with version bumps, changelogs, and
release timing, see the `managing-python-releases` skill.

## Contents

- [Additive vs Breaking Change](#additive-vs-breaking-change)
- [What "Public" Means](#what-public-means)
- [The Deprecation Lifecycle](#the-deprecation-lifecycle)
- [Backward-Compatible Signature Changes](#backward-compatible-signature-changes)
- [Feature-Flagging New Behavior](#feature-flagging-new-behavior)

## Additive vs Breaking Change

The dividing question: can code written against the old API still run unchanged?

**Additive (safe, minor release):**

- Adding a new function, class, or method.
- Adding a keyword-only parameter *with a default*.
- Widening what an argument accepts (accepting `str | Path` where it took `str`).
- Adding a field to a returned dataclass or `NamedTuple` (see the structured
  return types pattern in PATTERNS.md) — but note callers who unpack a
  fixed-length tuple can still break, so append fields, never reorder.

**Breaking (major release only):**

- Removing or renaming anything public.
- Removing a parameter, or making an optional one required.
- Changing a return type, a default value, or observable behavior.
- Tightening what an argument accepts.
- Reordering positional parameters.

When in doubt, assume some user relies on the current behavior — including
behavior you consider a bug. "Nobody could depend on that" is usually wrong.

## What "Public" Means

You are only obligated to preserve what you promised. Make the boundary explicit
so you can refactor internals freely.

- **`__all__`** declares a module's public names. It controls `from mod import *`
  and signals intent to readers and tools. Everything not in `__all__` is fair
  game to change.

```python
__all__ = ["encode", "decode", "Encoder"]

def encode(...): ...
def _normalize(...): ...   # private: refactor or delete anytime
```

- **Leading underscore** marks a name private regardless of `__all__`. A module,
  function, attribute, or class starting with `_` carries no compatibility
  guarantee.
- **Document the contract.** If it's in the public docs and reachable without an
  underscore, users will depend on it — treat it as public even if you forgot to
  list it. Conversely, an underscore-prefixed name that leaks into examples has
  effectively become public; either support it or fix the examples.

Keep the public surface small. Every exported name is a promise you maintain
across every future release.

## The Deprecation Lifecycle

Removing something public is a three-phase process spanning a major version, so
users always have a working overlap window.

1. **Warn.** Keep the old thing working, but emit a `DeprecationWarning` that
   names the replacement (see the deprecation example in SKILL.md). The old and
   new APIs coexist. Do this in a minor release.
2. **Document.** Mark it deprecated in the docstring and docs, state the version
   it will be removed in, and show the migration. A user who reads the docs or
   sees the warning must be able to fix their code before removal.
3. **Remove.** Delete it — only in a major release, and only after the warning
   has shipped in a prior release users have had time to adopt.

```python
def old_encode(value):
    warnings.warn(
        "old_encode() is deprecated and will be removed in 3.0; use encode().",
        DeprecationWarning,
        stacklevel=2,
    )
    return encode(value)
```

Never skip straight from working to removed in a minor release, and never remove
something the same release you deprecated it. The warning window is the whole
point. `stacklevel=2` makes the warning point at the caller's line, not yours.

## Backward-Compatible Signature Changes

Most additions can be made without a breaking release if you shape them right.

**Add options as keyword-only with defaults.** A parameter after `*` can never
collide with an existing positional argument, so adding one is purely additive:

```python
# Before
def render(template, context):
    ...

# After — existing calls render(t, c) still work unchanged
def render(template, context, *, autoescape=True, cache=None):
    ...
```

**Use `*args` / `**kwargs` to accept more without committing to names**, e.g. to
pass through to a wrapped callable — but only where the extra arguments are
genuinely open-ended. Overusing them hides the real signature from users and
tools, so prefer explicit keyword-only parameters when you know the options.

**Deprecate a parameter with a sentinel** when you must change a default. A
plain new default is a breaking behavior change; route through a sentinel so you
can warn during the overlap window:

```python
_UNSET = object()

def fetch(url, *, verify=_UNSET):
    if verify is _UNSET:
        warnings.warn(
            "The default for verify will change to True in 4.0; "
            "pass verify explicitly to silence this.",
            DeprecationWarning, stacklevel=2,
        )
        verify = False
    ...
```

For the mutable-default-argument trap (`def f(x=[])`), see the `python-code-quality`
skill — it owns that anti-pattern.

## Feature-Flagging New Behavior

When new behavior would break existing users, ship it *off by default* behind an
opt-in flag, then flip the default in a later major release using the sentinel
deprecation above. This lets early adopters migrate on their own schedule while
the default stays stable.

```python
def parse(text, *, strict=False):
    """strict=True enables the stricter parser that will become the default in 5.0."""
    ...
```

Guidelines:

- Prefer a **keyword flag** on the relevant function over a global toggle; global
  mutable state makes behavior depend on import order and is hard to reason about.
- Name the flag for the behavior, not the version (`strict=`, not `v2_mode=`) —
  the flag outlives the version that introduced it.
- Plan the **retirement** of every flag. A flag that's permanently on-by-default
  is just a parameter; deprecate and remove the toggle once the transition is
  done, following the lifecycle above.


# API Design Patterns

Concrete patterns for building intuitive Python library APIs. Applies the core
principles (simplicity, consistency, least surprise, discoverability) to specific
design decisions.

## Contents

- [Keyword-Only Arguments](#keyword-only-arguments)
- [Config Objects vs Fluent Builders](#config-objects-vs-fluent-builders)
- [Factory Functions vs Classmethods](#factory-functions-vs-classmethods)
- [Context Managers for Resource Lifecycle](#context-managers-for-resource-lifecycle)
- [Protocols and Duck Typing](#protocols-and-duck-typing)
- [Sensible Defaults and Progressive Disclosure](#sensible-defaults-and-progressive-disclosure)
- [Structured Return Types](#structured-return-types)
- [Exception Hierarchy Design](#exception-hierarchy-design)

## Keyword-Only Arguments

Force callers to name options so call sites stay readable and signatures stay
free to evolve. Put everything after `*` that isn't an obvious positional.

```python
# Bad: boolean trap, order-dependent, unreadable at the call site
def connect(host, 5432, True, False, 30):
    ...

# Good: one clear positional, the rest keyword-only
def connect(host: str, *, port: int = 5432, tls: bool = True,
            retry: bool = False, timeout: float = 30.0) -> Connection:
    ...

connect("db.internal", port=6432, tls=True, timeout=5.0)
```

Keyword-only options are also the safest to add later: a new `*, verbose=False`
never shifts an existing positional. Reserve positional slots for the one or two
arguments a caller could never confuse (the subject of the verb).

## Config Objects vs Fluent Builders

When options grow past a handful, group them instead of ballooning the
signature. Two idiomatic shapes:

**Config object (dataclass)** — a plain, inspectable value. Prefer this. It is
easy to construct, compare, serialize, and pass around.

```python
from dataclasses import dataclass

@dataclass(frozen=True)
class RetryPolicy:
    attempts: int = 3
    backoff: float = 0.5
    jitter: bool = True

client = Client(retry=RetryPolicy(attempts=5))
```

**Fluent builder** — chained calls returning `self` (or a new immutable copy).
Reach for it only when construction is genuinely stepwise or conditional. Return
a *new* instance from each step so a half-built builder can't leak shared state.

```python
query = (
    Query.select("id", "name")
    .where(active=True)
    .order_by("name")
    .limit(50)
)
```

Prefer config objects by default; a fluent builder earns its keep only when the
chaining reads better than a single constructor call. Don't offer both for the
same thing.

## Factory Functions vs Classmethods

Both create instances without exposing a cluttered `__init__`. Choose by whose
name reads better at the call site.

Use a **classmethod** for an alternate constructor of a known type — the class
name adds context:

```python
class Image:
    @classmethod
    def from_bytes(cls, data: bytes) -> "Image": ...
    @classmethod
    def from_path(cls, path: str) -> "Image": ...

Image.from_path("logo.png")
```

Use a **module-level factory function** when the caller shouldn't need to know
the concrete class, or when the return type varies:

```python
def open_store(url: str) -> Store:
    """Return a RedisStore, S3Store, or MemoryStore based on the URL scheme."""
    ...

store = open_store("redis://localhost")  # concrete type is an implementation detail
```

Keep `__init__` as the plain "I already have all the fields" path; layer named
constructors on top for the common ways users actually start.

## Context Managers for Resource Lifecycle

Anything that must be released — connections, files, locks, transactions,
temporary state — should be a context manager so cleanup can't be forgotten.

```python
from contextlib import contextmanager

@contextmanager
def transaction(conn):
    tx = conn.begin()
    try:
        yield tx
        tx.commit()
    except Exception:
        tx.rollback()
        raise

with transaction(conn) as tx:
    tx.execute(...)   # commits on success, rolls back on error
```

Offer the `with` form as the primary API. If you also expose manual
`open()`/`close()`, make the object usable both ways (implement `__enter__`/
`__exit__`) rather than forcing one style.

## Protocols and Duck Typing

Extend a library by defining the *shape* callers must satisfy, not a base class
they must inherit. `typing.Protocol` documents that shape and type-checks it
without coupling users to your hierarchy.

```python
from typing import Protocol, runtime_checkable

@runtime_checkable
class Serializer(Protocol):
    def dumps(self, obj: object) -> bytes: ...
    def loads(self, data: bytes) -> object: ...

def save(obj: object, *, serializer: Serializer) -> bytes:
    return serializer.dumps(obj)
```

Any object with matching methods works — including ones the user wrote and
third-party types you've never seen. Accept the protocol; don't demand a
subclass. Reserve abstract base classes for cases where you must share
implementation, not merely an interface.

## Sensible Defaults and Progressive Disclosure

Every parameter that can have a good default should have one, so the zero-config
call does the right thing. Layer power on top for those who need it (see the
progressive disclosure pattern in SKILL.md).

```python
# The 90% call is trivial...
tokens = tokenize(text)

# ...and the knobs exist when needed, without changing the simple path.
tokens = tokenize(text, *, lowercase=False, max_len=512, strip_accents=True)
```

Defaults should encode the safest, most common intent. A caller who reads only
the function name and its first argument should still get correct behavior.

## Structured Return Types

Returning a bare tuple or dict forces callers to remember index order or string
keys, and quietly breaks them when you add a field. Return a named type.

```python
# Bad: what is [2]? what keys exist? adding a field shifts every index.
def parse(url): return (scheme, host, port, path)

# Good: self-documenting, autocompletes, extensible
from typing import NamedTuple

class ParsedURL(NamedTuple):
    scheme: str
    host: str
    port: int
    path: str

result = parse("https://x.com/y")
result.host        # clear at the call site
scheme, host, *_ = result   # still unpacks if the caller wants tuples
```

Use a `NamedTuple` when positional unpacking is a feature; use a `@dataclass`
when the result is a richer object with methods or mutability. Either way,
adding a field is backward compatible in a way that tuple indices and dict keys
are not.

## Exception Hierarchy Design

Give the library a single base exception so callers can catch everything from it
with one `except`, then subclass for specific, catchable failures.

```python
class LibraryError(Exception):
    """Base for every error this library raises."""

class ValidationError(LibraryError):
    """Input failed validation."""

class ConnectionError(LibraryError):
    """Could not reach the backend."""

class TimeoutError(ConnectionError):
    """A connection attempt exceeded its deadline."""
```

Rules that keep the hierarchy useful:

- **Everything raised inherits from `LibraryError`.** Callers can write
  `except LibraryError` and know they've contained your library.
- **Subclass by what the caller will do about it**, not by where it was thrown.
  If two errors are always handled identically, they can be one class.
- **Subclass built-ins when the semantics genuinely match** (e.g. inherit from
  both `LibraryError` and `ValueError`) so existing `except ValueError` handlers
  keep working — but keep `LibraryError` in the bases.
- **Attach context** (offending value, hint) as in the SKILL.md error-handling
  example, rather than baking everything into the message string.

Never raise a bare `Exception` or a naked built-in from library code — it gives
callers nothing specific to catch and nothing shared to catch broadly.


---
name: designing-python-apis
description: Designs intuitive Python library APIs following principles of simplicity, consistency, and discoverability. Handles API evolution, deprecation, breaking changes, and error handling. Use when designing new library APIs, reviewing existing APIs for improvements, or managing API versioning and deprecations.
---

# Python API Design

## Core Principles

1. **Simplicity**: Simple things simple, complex things possible
2. **Consistency**: Similar operations work similarly
3. **Least Surprise**: Behave as users expect
4. **Discoverability**: Find via autocomplete and help

## Progressive Disclosure Pattern

```python
# Level 1: Simple functions
from mylib import encode, decode
result = encode(37.7749, -122.4194)

# Level 2: Configurable classes
from mylib import Encoder
encoder = Encoder(precision=15)

# Level 3: Low-level access
from mylib.internals import BitEncoder
```

## Naming Conventions

```python
# Actions: verbs
encode(), decode(), validate()

# Retrieval: get_*
get_user(), get_config()

# Boolean: is_*, has_*, can_*
is_valid(), has_permission()

# Conversion: to_*, from_*
to_dict(), from_json()
```

## Error Handling

```python
class MyLibError(Exception):
    """Base exception with helpful messages."""
    def __init__(self, message: str, *, hint: str = None):
        super().__init__(message)
        self.hint = hint

# Usage
raise ValidationError(
    f"Latitude must be -90 to 90, got {lat}",
    hint="Did you swap latitude and longitude?"
)
```

### Fail Loud, Not Silent

The most expensive bugs are the ones where **failure is indistinguishable from
success**. A caller who gets no error assumes everything worked. These patterns
all turned a real failure into a silent wrong answer in shipped code — guard
against every one.

**Don't write the success sentinel on the failure path.** An `except` block that
sets the same state a successful run would makes failed jobs look complete.

```python
# BAD — any failure is reported to the user as a finished result.
try:
    result = run_job()
    status = "READY"
except Exception:
    status = "READY"        # failure now looks identical to success

# GOOD — distinct terminal states; the UI/caller can react.
try:
    result = run_job()
    status = "READY"
except Exception:
    log.exception("job failed")
    status = "ERROR"
```

**Don't swallow distinct failures into one generic message.** A broad
`except Exception` that returns `"error: something went wrong"` (or worse, an
empty result) collapses parse errors, missing files, and bugs into the same
opaque string — undebuggable and often mistaken for "no problems found." Catch
the specific exceptions you can handle; let the rest propagate.

**An empty/partial result is not an error signal.** Returning `[]`, an empty
`DataFrame`, or "what I fetched before the connection dropped" looks like a valid
answer. Pagination that returns partial pages on a mid-stream `RequestError`, then
gets aggregated as if complete, produces silently wrong analytics. Either raise,
or return an explicit "incomplete" marker the caller must check — never let
truncation masquerade as the full set.

**Meter external work where it actually happens.** A quota or request budget
charged once around `list_all_items()` undercounts whenever that helper follows
pagination internally: one budget unit can hide ten HTTP requests. Spend at the
lowest shared request boundary so every page, retry, and detail fetch is counted.

```python
# BAD — the helper may issue an unbounded number of requests.
budget.spend()
items = client.list_all_items()

# GOOD — pagination cannot bypass the meter.
def request(method, url, *, budget, **kwargs):
    budget.spend()
    return http.request(method, url, **kwargs)
```

Keep the budget above the raw HTTP call if cache hits should be free, and below
retry logic if every retry consumes provider quota. Test with a fake paginated
transport that returns multiple pages and assert both the result values and the
exact number of budget spends; a one-page fake cannot prove this contract.

**A no-op on unexpected input is a silent corruption.** Code that skips columns
of the wrong type, ignores a key it doesn't recognize, or `continue`s past a file
it can't parse — with no error and no report — leaves the caller believing the
operation applied. If you can't act on an input, say so (raise, warn, or return a
per-item error list); don't quietly do nothing.

**Validation errors must not leave partial mutations behind.** An `inplace=True`
API that renames caller-owned columns and only then validates another argument can
raise the right exception while still corrupting the caller's next operation.
Validate every parameter and precondition before the first mutation. When work
cannot be validated up front, stage it on a copy and commit only after success.

```python
# BAD — invalid max_fraction still changes the caller's dataframe.
def detect(data, *, max_fraction=0.1, inplace=True):
    target = data if inplace else data.copy()
    target.rename(columns={"time": "timestamp"}, inplace=True)
    if not 0 < max_fraction < 0.5:
        raise ValueError("max_fraction must be between 0 and 0.5")
    return analyze(target)

# GOOD — the error path is side-effect free.
def detect(data, *, max_fraction=0.1, inplace=True):
    if not 0 < max_fraction < 0.5:
        raise ValueError("max_fraction must be between 0 and 0.5")
    target = data if inplace else data.copy()
    target.rename(columns={"time": "timestamp"}, inplace=True)
    return analyze(target)
```

Pin the contract in tests: snapshot caller-owned state, trigger a late validation
error with `inplace=True`, and assert the object is unchanged. Testing only the
exception type misses the damaging half of this bug.

```python
before = frame.copy(deep=True)
with pytest.raises(ValueError, match="max_fraction"):
    detect(frame, max_fraction=0.5, inplace=True)
pd.testing.assert_frame_equal(frame, before)
```

**Filtering down to empty must never read as "all clear."** When you narrow a rule
set, check set, or work list and the filter yields nothing, an "evaluate all →
0 problems" path reports a perfect score while actually checking nothing. Guard
the empty case explicitly:

```python
selected = [r for r in rules if r.category in requested]
if not selected:                       # empty filter ≠ everything passed
    raise ValueError(f"no rules match {requested!r}")
```

**Never fabricate a fallback that looks real.** Substituting sample/random data
when a fetch fails (so the UI "has something to show") presents invented numbers
as genuine. Surface the failure instead; a visible error beats a plausible lie.

**Don't discard the real output on a non-zero exit.** A subprocess wrapper that
returns `f"Error: {stderr}"` whenever `returncode != 0` loses the answer for tools
that exit non-zero by design and write results to **stdout** — reporting a
successful run as an empty `"Error: "`. Inspect stdout and the actual exit
semantics before deciding it failed.

## Deprecation

Deprecate gracefully: warn now, document the removal version, and remove only in a
major release. The warning mechanics (including deprecating parameters, classes,
and modules) and the migration-guide template are owned by the
`managing-python-releases` skill — see
**[../release-management/MIGRATION.md](../release-management/MIGRATION.md)**.

## Anti-Patterns

```python
# Bad: Boolean trap
process(data, True, False, True)

# Good: Keyword arguments
process(data, validate=True, cache=False)
```

The mutable-default-argument trap (`def f(x: list = [])`) is covered by the
`improving-python-code-quality` skill.

For detailed patterns, see:
- **[PATTERNS.md](PATTERNS.md)** - Builder, factory, and advanced patterns
- **[EVOLUTION.md](EVOLUTION.md)** - API versioning and migration guides

## Review Checklist

```
Naming:
- [ ] Clear, self-documenting names
- [ ] Consistent patterns throughout
- [ ] Boolean params read naturally

Parameters:
- [ ] Minimal required parameters
- [ ] Sensible defaults
- [ ] Keyword-only after positional clarity

Errors:
- [ ] Custom exceptions with context
- [ ] Helpful error messages
- [ ] Documented in docstrings
- [ ] Failures fail loud — no success sentinel on the error path
- [ ] Empty/partial results never masquerade as a complete answer
- [ ] No silent no-ops or fabricated fallback data
- [ ] Validation failures leave caller-owned inputs unchanged
```

## Learn More

This skill is based on the [Ergonomics](https://mcginniscommawill.com/guides/python-library-development/#ergonomics-the-joy-of-good-design) section of the [Guide to Developing High-Quality Python Libraries](https://mcginniscommawill.com/guides/python-library-development/) by [Will McGinnis](https://mcginniscommawill.com/). See these posts for deeper coverage:

- [The Art of API Design](https://mcginniscommawill.com/posts/2025-02-03-art-of-api-design/)
- [Designing for Developer Joy](https://mcginniscommawill.com/posts/2025-02-06-designing-for-developer-joy/)
