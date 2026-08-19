# Python Library Testing

## Quick Start

```bash
uv run pytest                       # Run tests
uv run pytest --cov=my_library      # With coverage
uv run pytest -x                    # Stop on first failure
uv run pytest -k "test_encode"      # Run matching tests
```

## Pytest Configuration

```toml
# pyproject.toml
[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = "-ra -q --cov=my_library --cov-fail-under=85"

[tool.coverage.run]
branch = true
source = ["src/my_library"]
```

## Test Structure

```
tests/
├── conftest.py           # Shared fixtures
├── test_encoding.py
└── test_decoding.py
```

## Essential Patterns

**Basic test:**
```python
def test_encode_valid_input():
    result = encode(37.7749, -122.4194)
    assert isinstance(result, str)
    assert len(result) == 12
```

**Parametrization:**
```python
import pytest

@pytest.mark.parametrize("lat,lon,expected", [
    (37.7749, -74.01, "9q8yy"),
    (40.7128, -74.0060, "dr5ru"),
])
def test_known_values(lat, lon, expected):
    assert encode(lat, lon, precision=5) == expected
```

**Fixtures:**
```python
@pytest.fixture
def sample_data():
    return [(37.7749, -122.4194), (40.7128, -74.0060)]

def test_batch(sample_data):
    results = batch_encode(sample_data)
    assert len(results) == 2
```

**Mocking:**
```python
def test_api_call(mocker):
    mocker.patch("my_lib.client.fetch", return_value={"data": []})
    result = my_lib.get_data()
    assert result == []
```

**Exception testing:**
```python
def test_invalid_raises():
    with pytest.raises(ValueError, match="latitude"):
        encode(91.0, 0.0)
```

## Prove the Test Can Fail: Mutate the Fix

Every regression test makes an implicit claim — *this would have caught the bug*. The only way to check the claim is to put the bug back and watch the test go red.

```bash
# 1. revert the fix (git stash, or hand-edit the guard back to its broken form)
# 2. run ONLY the new test — it must FAIL, and for the right reason
uv run pytest tests/test_paths.py::test_symlink_escape_rejected -q
# 3. restore the fix — it must pass
```

### Mutate in Both Directions

A fix that adds a conditional — a warning on incomplete data, a validation check, a flag that suppresses a claim — has *two* plausible wrong implementations, not one: it never fires (the original bug), or it always fires (over-broad). The regression test you naturally write covers only the first. Mutate both ways.

```python
# The fix: warn when a sub-fetch failed, so a partial total isn't read as complete.
if failed_sources:
    log.warning("counts UNDERCOUNT: no data from %s", ", ".join(failed_sources))

# Mutation 1 — the original bug. Delete the tracking so the list is always empty.
# Mutation 2 — over-broad. Drop the condition, or write `if not sources:`.
```

### The control test is the one that catches mutation 2, and it looks vacuous

A test asserting that a fully successful run emits *no* warning passes on the pre-fix code by construction, so it reads like it proves nothing and gets cut in review. It is the only test that fails when the warning becomes unconditional. Keep it, and name the pairing explicitly in the PR body so a reviewer doesn't delete half the coverage:

| mutation                              | test that goes red                 |
| ------------------------------------- | ---------------------------------- |
| tracking removed (never warns)        | `test_failed_source_warns`         |
| condition removed (always warns)      | `test_healthy_run_emits_no_warning`|

### Truthiness is how guards become over-broad

The over-firing mutation is rarely a deliberate edit — it is `if not x:` where the intent was "this value is absent". `None` means *unmeasurable / the fetch failed*; `[]`, `0`, `0.0` and `""` are legitimate healthy results that a truthiness check silently folds in with it.

```python
# BAD — fires on a resource that genuinely has no referrers, or a real count of 0.
if not referrers:
    warn_incomplete(name)

# GOOD — only the sentinel means "we don't know".
if referrers is None:
    warn_incomplete(name)
```

### Attribute each mutation to exactly one test

When a fix has several parts, revert them one at a time and record which test fails for each. "Deleting only the `bool` short-circuit fails exactly one test" is a checked statement; "the suite covers this" is not. A part whose removal leaves the suite green is a gap.

## Pick Fixture Values That Separate the Bug From the Fix

A test survives mutation most often because its *data* cannot tell the two implementations apart. Before writing the assertion, work out what the buggy version would produce from your fixture. If it produces the same number, the fixture is the problem — change it, not the assertion.

### Order-sensitive readings need a fixture whose ends differ

A summary that prints the latest value from an already-sorted frame reads `.iloc[0]` when the sort is descending and `.iloc[-1]` when it is ascending; both are one character apart and only one is right. A single-row or flat fixture makes them agree.

```python
# BAD — every row carries the same total, so first and last agree and the
# assertion holds against either reading.
rows = [{"day": "2024-01-01", "cumulative": 5}]

# GOOD — strictly increasing across three days: 2, then 5, then 9. Only the
# correct reading yields 9.
rows = [
    {"day": "2024-01-01", "cumulative": 2},
    {"day": "2024-01-02", "cumulative": 5},
    {"day": "2024-01-03", "cumulative": 9},
]
assert "Final cumulative stars: 9" in captured.messages
```

### For per-group derived columns, the two readings must disagree on every row

A gap/delta/rank column computed per group and the same column computed over the globally sorted table often coincide for most rows; interleaving two groups is not enough on its own — the values have to come out different. Two items per group, timed so the within-group spacing and the global spacing diverge, is the smallest fixture that pins it:

| group | dates                    | per-group gaps | global-sort gaps |
| ----- | ------------------------ | -------------- | ---------------- |
| A     | 2024-01-01, 2024-01-11   | 10.0           | 5.0, 5.0, 10.0   |
| B     | 2024-01-06, 2024-01-21   | 15.0           | (one blank)      |

Per group there are two blanks and gaps of 10.0 and 15.0; globally there is one blank and no value matches. Assert the exact numbers *and* the blank count.

### A fixture that reproduces the bug's magic constant proves nothing

When the defect is a redundant fixed wait of 60 seconds and the legitimate code path also falls back to 60 seconds when a header is missing, a fixture that omits the header passes on both. Supply a value that makes the legitimate result distinct — a reset header five seconds out — so the extra wait is visible.

### Record the sequence, not the fact

A no-op stub answers "did it sleep?" and nothing else. Collect the arguments instead and assert the whole call sequence; that is what catches one extra call in the middle.

```python
# BAD — passes whether the code sleeps once or twice.
monkeypatch.setattr("mypkg.client.time.sleep", lambda _s: None)

# GOOD — the sequence is the assertion.
sleeps: list[float] = []
monkeypatch.setattr("mypkg.client.time.sleep", sleeps.append)
...
assert sleeps == [reset_wait, 0.1]   # reset wait, then the post-success pause
```

## Ambient State: Tests That Only Pass on Your Machine

A test that reads state it never set — environment variables, a module-level cache, the working directory, the clock — is testing the machine as much as the code. These are the tests that pass locally and fail in CI, or pass or fail depending on which test ran first. Pin every input the code reads.

### Pin every variable that feeds a lookup, not just the one you know about

Config-directory resolution is the classic trap: setting `HOME` looks sufficient, but on Linux the XDG variables are set independently of `HOME`, so the lookup ignores your temp dir and every test shares one real config directory. One test's corrupt fixture then leaks into the next, and run order decides who fails.

```python
# BAD — HOME alone. macOS ignores XDG entirely, so this passes locally forever
# and only ever fails on Linux CI.
monkeypatch.setenv("HOME", str(tmp_path))

# GOOD — pin every input to the resolution.
monkeypatch.setenv("HOME", str(tmp_path))
monkeypatch.setenv("XDG_CONFIG_HOME", str(tmp_path / "config"))
```

When a platform difference decides whether a variable is read, the incomplete version of the test is not "mostly right" — it is untested on exactly the platform that runs CI.

### Import-time configuration breaks collection, not tests

A settings object built at module scope (`settings = Settings()`) is evaluated on import, so a missing variable fails *collection* — before any fixture runs, so no fixture can fix it. Declare the variables where collection can see them (pytest config, or a root `conftest.py`), mirroring the `env:` block CI uses. Better: build config in a factory the test can call with overrides, so importing the module is inert.

### Module-level globals outlive the test that populated them

A cache like `_analyzers = None` keeps one test's mocks alive for every later test. Reset it *before and after* — the trailing reset is what stops the last test in a file from leaking into the next file.

```python
@pytest.fixture(autouse=True)
def reset_analyzer_cache():
    app._analyzers = None
    yield
    app._analyzers = None
```

Resetting a mock has the same trap: `reset_mock()` clears recorded calls but **keeps** `return_value` and `side_effect`, so a stub set in one test still answers in the next.

```python
m.reset_mock()                                       # calls cleared; stub still returns 42
m.reset_mock(return_value=True, side_effect=True)    # actually resets the stub
```

### The working directory is an input

Code that shells out inherits the process CWD. A test asserting "runs against the path I passed" is vacuous when the test's own CWD is already a valid project — it passes whether or not the path is threaded through at all. Move away first, so the fallback would actually fail.

```python
def test_runs_against_given_path(tmp_path, monkeypatch, project):
    monkeypatch.chdir(tmp_path)          # empty: a CWD fallback errors here
    assert not run_tool(project_path=str(project)).startswith("Error")
```

### Freeze the clock and keep it frozen

Restoring the real clock mid-test — to wait on something — silently hands wall-clock time back to any date logic that runs afterward. A business-hours branch then follows whatever the runner's local time happens to be, so the suite is green during the day and red at night. Drive the pending work deterministically instead of sleeping inside a frozen-clock test.

## Checklist

```
Testing:
- [ ] Tests exist for public API
- [ ] Edge cases covered (empty, boundary, error)
- [ ] No external service dependencies (mock them)
- [ ] Each regression test verified red against the reverted fix
- [ ] New guards mutated both ways (never fires / always fires), each mutation attributed to one test; control test for the healthy case kept
- [ ] Absence checked with `is None`, not truthiness (`[]`/`0`/`""` are real values)
- [ ] Fixture values make the buggy and correct readings produce different results
- [ ] No ambient state read unpinned (env vars, module globals, CWD, clock)
- [ ] Coverage > 85%
- [ ] Tests run in CI
```

## Learn More

This skill is based on the [Code Quality](https://mcginniscommawill.com/guides/python-library-development/#code-quality-the-foundation) section of the [Guide to Developing High-Quality Python Libraries](https://mcginniscommawill.com/guides/python-library-development/) by [Will McGinnis](https://mcginniscommawill.com/). See these posts for deeper coverage:

- [Testing with Pytest](https://mcginniscommawill.com/posts/2025-02-04-testing-pytest-intro/)
- [Testing Coverage](https://mcginniscommawill.com/posts/2025-02-09-testing-coverage/)
- [Testing with Tox](https://mcginniscommawill.com/posts/2025-02-13-testing-tox/)
- [Testing with Mocking](https://mcginniscommawill.com/posts/2025-02-16-testing-mocking/)