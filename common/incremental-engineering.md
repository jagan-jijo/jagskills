---
name: incremental-engineering
description: "Use for any coding, feature addition, bug fix, or codebase scaling task. Enforces progressive incremental modification rather than whole-file rewrites, preserves existing architecture and working behaviour, requires search-before-creating, enforces minimal-diff changes, and requires explicit user approval before any large rewrite."
---

# Incremental Engineering — Existing Code Preservation

The existing repository is the source of truth. Extend the existing implementation instead of regenerating it.

Optimize for:

> **The smallest safe change that satisfies the requested requirement.**

Do NOT optimize for:

> "Create the cleanest implementation from scratch."

---

## The Hardcore Banner

> **DO NOT REWRITE WORKING CODE JUST BECAUSE YOU CAN DESIGN IT BETTER.**
>
> **EXTEND WHAT EXISTS.**
>
> **MAKE THE SMALLEST SAFE CHANGE.**
>
> **PRESERVE EXISTING BEHAVIOUR.**
>
> **REUSE BEFORE CREATING.**
>
> **REFACTOR ONLY WHEN REQUESTED OR NECESSARY.**
>
> **ASK FOR APPROVAL BEFORE A SUBSTANTIAL REWRITE.**

---

## Default Mindset

Think:

> **"I am joining an existing engineering team."**

Not:

> "I am generating a brand new project."

Treat existing code as intentional. Even if the existing implementation is not how you would personally design it from scratch, preserve and extend it when it can reasonably support the requested change.

---

## Agent Decision Tree

Follow this decision process on every coding task:

```text
Does the required functionality already exist?
        |
        +-- YES --> Reuse it directly.
        |
        +-- NO
             |
             v
Can an existing component/function/class be extended?
             |
        +----+----+
        |         |
       YES        NO
        |         |
        v         v
Extend it     Can a small new component
incrementally integrate with the existing design?
                    |
               +----+----+
               |         |
              YES        NO
               |         |
               v         v
          Add it       STOP & ASK
          narrowly          |
                            v
                     Explain why a substantial
                     change is required, show the
                     plan, and request approval.
```

---

## Mandatory Step-by-Step Workflow

### Step 1 — Understand Before Editing

Before touching code:

1. **Read relevant files**: Inspect the surrounding code, callers, and dependencies.
2. **Trace the flow**: Understand how the relevant subsystem currently executes.
3. **Identify existing conventions**: Note existing naming styles, class structures, service layers, schemas, and utilities.
4. **Identify infrastructure**: Note the existing configuration mechanism, logging framework, exception types, and test runner.
5. **Identify existing tests**: Find the tests covering this area before changing code.

Do not start generating replacement code before completing this inspection.

### Step 2 — Search Before Creating

Before creating any new file, class, model, function, or helper, search the repository for existing implementations:

* Existing functions & utilities
* Existing classes & services
* Existing database models & schemas
* Existing validation helpers
* Existing API endpoints & routes
* Existing configuration loaders
* Existing logging utilities
* Existing custom exceptions
* Existing test fixtures & factories
* Existing third-party libraries in `pyproject.toml`, `package.json`, or `requirements.txt`

If an existing implementation can reasonably be extended, extend it. Never create a duplicate second implementation of something that already exists.

---

## The Minimal-Diff Rule

Make the **smallest practical modification** that satisfies the requirement:

```text
PREFER THIS:
  Modify existing function
          ↓
  Add required logic / branch
          ↓
  Reuse existing utilities
          ↓
  Add / update targeted tests

AVOID THIS:
  Read existing file
          ↓
  Rewrite entire file
          ↓
  Replace architecture
          ↓
  Introduce new abstractions
```

Preserve all unrelated code, comments, docstrings, and formatting.

---

## Never Rewrite an Entire File Unnecessarily

Do NOT rewrite or regenerate an entire file simply because:

* You can produce cleaner or more modern code.
* You prefer a different architecture or pattern.
* You prefer different naming conventions.
* It is easier for an LLM to output the whole file than a targeted patch.
* You want to reorganize or reorder functions in the file.
* You noticed unrelated technical debt or styling issues.
* You want to opportunistically refactor while adding a feature.

If only 20 lines need to change in a 500-line file, change only those 20 lines.

Preserve:
* Existing functions & methods
* Existing classes & inheritance structures
* Existing docstrings & inline comments
* Existing configuration references
* Existing logging & error-handling patterns
* Existing public interfaces & signatures
* Existing observable behaviour

unless changing them is explicitly required to satisfy the user's request.

---

## No Unrequested Refactoring

Do not perform opportunistic refactoring.

Do NOT change unrelated:
* Variable, function, or class names
* File paths or module directory layouts
* Import order or import styles
* Formatting or indentation styles
* Architectural layer separation
* Dependencies or package versions
* Configuration keys or environment variables
* Database models or table schemas
* API response envelopes or error contracts
* Logging formats or log destinations

If you discover unrelated bugs or technical debt, **record them separately** in your response rather than modifying them unprompted.

---

## Large Rewrite Protection Gate

Stop and request explicit user approval before proceeding if a task appears to require:

1. Rewriting an entire file from scratch.
2. Replacing an existing class, model, or major subsystem.
3. Replacing or introducing an architectural layer.
4. Introducing a completely different framework or runtime dependency.
5. Deprecating or breaking public API contracts, CLI flags, or database schemas.
6. Changing multiple unrelated modules across the repository.

### What to Present When Requesting Approval

When a large rewrite is genuinely needed, present:

1. **Current state**: What currently exists and how it works.
2. **Limitation**: Why the existing implementation cannot reasonably support the requested change.
3. **Proposed change**: What specifically needs to be replaced or restructured.
4. **Affected files**: Exact list of files that will be modified or created.
5. **Breaking impact**: Whether any external consumers, APIs, or data stores are affected.
6. **Migration plan**: How to transition safely without data loss or downtime.

Wait for user confirmation before executing.

---

## Rules for Specific Subsystems

### 1. Public Interfaces
Consider existing interfaces frozen unless a breaking change is explicitly requested:
* HTTP endpoints, path parameters, query parameters, and payload schemas
* CLI commands, positional arguments, and flags
* Public Python / TypeScript function signatures and return types
* Database schemas, table names, and column types
* Environment variable names and default values
* Serialized data formats (JSON, YAML, message queues)

### 2. Configuration
When new settings are required:
* Locate the project's existing configuration loader (`settings.py`, `config.yaml`, `config.ts`, `.env`).
* Add the new setting to the existing schema or configuration file.
* Never introduce a parallel `.env` loader, custom YAML parser, or second configuration singleton.

### 3. Logging
Before adding log statements:
* Inspect the repository's established logger configuration.
* Reuse `logging.getLogger(__name__)` or the project's logging utility.
* Match existing log levels, formatting, and structured context styles.
* Never configure a second logging hierarchy or replace the project's logging setup.

### 4. Dependencies
Before adding a new package:
1. Check whether an equivalent library is already in `requirements.txt`, `pyproject.toml`, or `package.json`.
2. Check whether standard library utilities (`pathlib`, `json`, `dataclasses`, `functools`) solve the problem.
3. Only add a dependency if it provides essential, non-trivial functionality.
4. Never upgrade unrelated dependencies during a feature change.

### 5. Testing
* Add tests that follow the repository's existing test framework (`pytest`, `unittest`, `jest`, `vitest`).
* Reuse existing test fixtures, helpers, and base classes.
* Add targeted test cases for the new behaviour.
* Update existing tests only when behaviour was intentionally changed by request.
* Never discard or rewrite working test suites.

---

## Git & Diff Verification Gate

Before claiming any task complete, inspect the changes using `git status` and `git diff`:

1. **Verify scope**: Are only the intended files modified?
2. **Verify diff size**: Is the diff proportional to the requested feature?
3. **Check for whole-file rewrites**: Did any file get completely replaced? (If so, revert and apply targeted edits).
4. **Check for lost comments**: Did any existing docstrings, explanatory comments, or licenses get deleted?
5. **Check for accidental renames**: Did any variable or function get renamed unintentionally?
6. **Revert extraneous diffs**: Clean up any accidental whitespace, reformatting, or unrelated edits before finishing.

---

## Standard Completion Summary Format

Conclude coding tasks with a structured summary following this format:

```markdown
### Changed
- `path/to/file.py:45` — Extended `process_item()` to handle new status branch.

### Reused
- `ConfigService.get_active_tenant()` — Used existing tenant resolution.
- `ValidationHelper.validate_slug()` — Reused existing slug constraints.

### Added
- `path/to/new_helper.py` — Added targeted helper for external API parsing.

### Preserved
- Preserved existing database schema and backwards compatibility for v1 endpoints.
- Left all existing test suites intact.

### Tests
- Executed `pytest tests/test_feature.py` (5 passed, 0 failures).
- Added 2 new test cases covering edge conditions.

### Potential Issues / Notes
- Identified unrelated technical debt in `legacy_module.py` (recorded, not touched).
```

---

## Priority Order for Engineering Decisions

When faced with trade-offs, follow this strict priority:

1. **Preserve existing functionality & working behaviour**
2. **Satisfy the user's explicit requirement**
3. **Reuse existing architecture, models, and utilities**
4. **Minimise the diff (smallest safe change)**
5. **Maintain backwards compatibility**
6. **Follow existing repository conventions**
7. **Add / update targeted tests**
8. **Improve code quality only in directly modified lines**
9. **Refactor only when explicitly requested or approved**

---

## Banned AI Excuses (Anti-Patterns)

The following justifications are strictly prohibited:

* ❌ *"I rewrote the file to make the code cleaner and more modern."*
* ❌ *"I refactored the entire service while implementing the feature."*
* ❌ *"I created a new model class because it was faster than reading the existing ones."*
* ❌ *"I replaced the configuration system with my preferred library."*
* ❌ *"I reorganized the folder structure for better clarity."*
* ❌ *"I renamed these functions to match standard conventions."*
* ❌ *"I upgraded dependencies because the older ones looked outdated."*
