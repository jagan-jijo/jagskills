---
name: code-quality
description: "Use when writing or reviewing Python code: ruff lint/format setup, mypy config, type hint patterns, type aliases, and common anti-patterns to avoid."
---

# Python Code Quality

## Quick Reference

| Tool | Purpose | Command |
|------|---------|---------|
| ruff | Lint + format | `ruff check src && ruff format src` |
| mypy | Type check | `mypy src` |

## Ruff Configuration

Minimal config in pyproject.toml. Replace target placeholders with values derived
from the project's declared runtime support:

```toml
[tool.ruff]
line-length = 88
target-version = "<project-python-target>"

[tool.ruff.lint]
select = ["E", "W", "F", "I", "B", "C4", "UP"]
```

For full configuration options, see the [Ruff documentation](https://docs.astral.sh/ruff/).

## Ruff Select Codes

- **E**: pycodestyle errors
- **W**: pycodestyle warnings
- **F**: Pyflakes
- **I**: isort import ordering
- **B**: flake8-bugbear
- **C4**: flake8-comprehensions
- **UP**: pyupgrade

## MyPy Configuration

```toml
[tool.mypy]
python_version = "<project-python-version>"
disallow_untyped_defs = true
warn_return_any = true
```

For strict settings and overrides, see the [mypy documentation](https://mypy.readthedocs.io).

## Type Hints Patterns

- **Basic**: `def process(items: list[str]) -> dict[str, int]: ...`
- **Optional**: `def fetch(url: str, timeout: int | None = None) -> bytes: ...`
- **Callable**: `def apply(func: Callable[[int], str], value: int) -> str: ...`
- **Generic**: `T = TypeVar("T"); def first(items: Sequence[T]) -> T | None: ...`

## Type Aliases

```python
# Reusable type alias
TransitionFn = Callable[[State], State | None]

# Using the alias
def advance(state: State) -> TransitionFn:
    ...
```

## Common Anti-Patterns

- Mixed `Optional[X]` and `X | None` styles
- Forgetting to annotate return types
- Using `Any` instead of proper types
- Inconsistent naming conventions (camelCase vs snake_case)
- Missing docstrings on public functions
- Inconsistent error handling patterns
