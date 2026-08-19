---
name: code-review
description: "Use when completing tasks, implementing major features, or before merging. Dispatches a reviewer subagent to verify work meets requirements and catches issues before they compound."
---

# Requesting Code Review

## Overview

Catch issues before they cascade. The reviewer receives precisely crafted context — never your session's history.

**Core principle:** Review early, review often.

## When to Request Review

**Mandatory:**
- After each task in parallel agent deployment
- After completing major feature
- Before merge to main

**Optional but valuable:**
- When stuck (fresh perspective)
- Before refactoring (baseline check)
- After fixing complex bug

## Code Review Checklist

### Architecture & Design
- [ ] Follows project's layer separation
- [ ] No circular imports
- [ ] Service classes accept dependencies via constructor injection
- [ ] Follows `.jagskill` conventions

### Error Handling
- [ ] All external calls have error handling
- [ ] Exception blocks use `logger.exception()` with traceback
- [ ] No bare `except:` blocks
- [ ] Return safe defaults on recoverable errors

### Logging
- [ ] Logger created via the project's logging utility (see `.jagskill`)
- [ ] Logger is first parameter in service class constructors
- [ ] No `print()` statements in production code
- [ ] Log levels used appropriately (debug/info/warning/error/critical)

### Security
- [ ] No hardcoded secrets, API keys, or passwords
- [ ] Secrets loaded from environment variables or secrets manager
- [ ] Input validated (Pydantic, dataclass, or schema validation)
- [ ] Auth middleware applied where needed
- [ ] No SQL injection (parameterized queries)
- [ ] No command injection (avoid `os.system()`, `subprocess(shell=True)`)

### Testing
- [ ] All new code has corresponding tests
- [ ] Tests follow RED-GREEN-REFACTOR (watched fail first)
- [ ] Tests use parametrize for edge cases
- [ ] External APIs mocked
- [ ] Database mocked or uses test fixtures
- [ ] Both happy path AND error path tested

### Code Style
- [ ] Follows `.jagskill` conventions
- [ ] Type hints on all public functions
- [ ] Imports grouped: stdlib / third-party / local
- [ ] No unused imports or variables
- [ ] No commented-out code

## How to Request

### 1. Get git SHAs
```bash
BASE_SHA=$(git rev-parse HEAD~1)
HEAD_SHA=$(git rev-parse HEAD)
```

### 2. Dispatch Review Subagent

Dispatch a general-purpose subagent with:
- **DESCRIPTION**: Brief summary of what you built
- **REQUIREMENTS**: What it should do (from plan/spec)
- **BASE_SHA** and **HEAD_SHA**: Git range
- **FOCUS AREAS**: Specific concerns (e.g., "error handling", "performance")

### 3. Act on Feedback
- Fix **Critical** issues immediately
- Fix **Important** issues before proceeding
- Note **Minor** issues for later
- Push back if reviewer is wrong (with reasoning)

## Issue Severity Levels

| Level | Description | Action |
|-------|-------------|--------|
| **Critical** | Bug, security issue, or spec violation | Fix now, block progress |
| **Important** | Code quality, missing tests, unclear logic | Fix before merge |
| **Minor** | Naming, style, documentation | Note for later |
