---
name: verification
description: "Use when about to claim work is complete, fixed, or passing, before committing or creating PRs. Requires running verification commands and confirming output before making any success claims."
---

# Verification Before Completion

## Overview

Claiming work is complete without verification is dishonesty, not efficiency.

**Core principle:** Evidence before claims, always.

## The Iron Law

```
NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE
```

If you haven't run the verification command in this message, you cannot claim it passes.

## The Gate Function

```
BEFORE claiming any status or expressing satisfaction:

1. IDENTIFY: What command proves this claim?
2. RUN: Execute the FULL command (fresh, complete)
3. READ: Full output, check exit code, count failures
4. VERIFY: Does output confirm the claim?
5. ONLY THEN: Make the claim WITH evidence
```

## Generic Verification Commands (EDIT for your project)

| Claim | Verification Command | Evidence Required |
|-------|---------------------|-------------------|
| Tests pass | `pytest tests/ -v` | Output: "X passed", 0 failures |
| Specific test passes | `pytest tests/path/to/test.py -v` | Output: PASS for each test |
| Linter clean | `ruff check src/ tests/` | Output: 0 errors |
| Type checks pass | `mypy src/` | Output: 0 errors |
| Build succeeds | `python -m build` | Exit code 0 |
| Code runs | `python -c "from app import main; print('OK')"` | Exit code 0 |
| Bug fixed | Re-run the reproduction script | Symptom no longer occurs |
| No regressions | Full test suite before AND after | Same or better results |

## Quick Verification Reference

```bash
# Single test file
pytest tests/test_module.py -v

# All tests with timing
pytest tests/ -v --durations=5

# With coverage
pytest tests/ --cov=src/ --cov-report=term-missing

# Linting
ruff check src/ tests/
ruff format --check src/ tests/

# Type checking
mypy src/
```

## Red Flags - STOP

- Using "should", "probably", "seems to"
- Expressing satisfaction before verification ("Great!", "Perfect!", "Done!")
- About to commit/push/PR without verification
- Relying on partial verification (lint passes ≠ tests pass)
- Trusting agent success reports without independent verification

## Verification Checklist (EDIT for your project)

Before marking any task complete:

- [ ] All existing tests still pass
- [ ] New code has tests (TDD: watched each test fail first)
- [ ] Logger uses the project's logging utility (see `.jagskill`)
- [ ] Error handling follows project conventions
- [ ] No hardcoded secrets (use env vars or secrets manager)
- [ ] Input validation is applied
- [ ] Exception blocks use `logger.exception()` with traceback
- [ ] Type hints on all public functions
