# Universal Skills Framework

A comprehensive set of workflow skills for AI coding assistants (OpenCode, Codex CLI, Claude Code, GitHub Copilot, Cursor, Windsurf). Drop into any project for disciplined, consistent development workflows with minimal token usage.

## Quick Start

1. Copy this folder into your project as `skills/`
2. Remove `skills/.git/` if you vendored this repo into another repo
3. Copy `skills/jagskill` to `./.jagskill`, then edit it with your project's actual conventions
4. Generate `AGENTS.md` per `common/ai-assistant-integration.md`
5. Start non-trivial work with `common/master-orchestrator.md`
6. Optional: invoke `opencode-team-setup` to install a multi-agent subagent team
7. Optional: ask about Caveman / SigMap for aggressive token reduction (`common/ai-mem.md`)

## Skills Overview

### Workflow (`common/`)

| Skill | File | When to Use |
|-------|------|-------------|
| **Master Orchestrator** | `master-orchestrator.md` | First for any non-trivial engineering task |
| **Brainstorming** | `brainstorming.md` | Before ANY creative work — refine ideas into designs |
| **TDD** | `test-driven-development.md` | Before writing ANY implementation code — RED-GREEN-REFACTOR |
| **Debugging** | `debugging.md` | Bugs/test failures/unexpected behavior — root cause before fixes |
| **Verification** | `python/verification.md` | Before claiming work is complete — evidence or it didn't happen |
| **Code Review** | `code-review.md` | After completing tasks, before merging |
| **AI Integration** | `ai-assistant-integration.md` | AGENTS.md anchor + per-harness wiring (OpenCode, Codex, Claude) |
| **OpenCode Team Setup** | `opencode-team-setup.md` | Installs plan + build/python/frontend/researcher/webbot/tester/ops/reporter/reviewer by default, LSP-enabled review subagents |
| **SaltStack Infrastructure** | `saltstack-infrastructure-setup.md` | Generates `/srv/salt/main/pillar` + `/srv/salt/main/states`, validates them, and hands apply commands to the operator |
| **AI Memory** | `ai-mem.md` | Obsidian-style memory under `.memory/`, vector DB, prompt history, LSP preflight, SigMap grounding |
| **Backend Architecture** | `backend-architecture.md` | Where code belongs in layered FastAPI services |
| **Git Hygiene** | `git-hygiene.md` | Secrets/artifacts in repos: prevent, detect, remediate |
| **GitHub Actions** | `github-actions.md` | Cut CI minutes/wall-clock without losing coverage |
| **Cross-Surface Changes** | `cross-surface-changes.md` | Land user-facing facts everywhere they're stated |
| **Derived Metrics** | `derived-metrics.md` | Statistics/thresholds on small samples; undefined ≠ zero |
| **External Behaviour** | `external_behaviour.md` | Probe third-party libs/APIs before depending on them |
| **Untrusted Content** | `rendering-untrusted-content.md` | Render authored content without XSS |
| **Build Artifacts** | `shipping-build-artifacts.md` | Make build/package/release scripts real gates |
| **Incremental Engineering** | `incremental-engineering.md` | Enforce minimal diffs, reuse architecture, and prevent full rewrites |
| **Humanize Writing** | `humanise.md` | Clear, direct, human voice for READMEs, docs, and comments — zero AI tells |
| **Security Audit** | `security-audit.md` | Defensive codebase vulnerability audit, attack-class hunting, and remediation |

### Python (`python/`)

| Skill | File | When to Use |
|-------|------|-------------|
| **Jagskill Master** | `../jagskill` | Project-derived Python conventions, architecture, and TDD |
| **Code Quality** | `code-quality.md` | Ruff + mypy config, type hints, anti-patterns |
| **Testing Strategy** | `testing-strategy.md` | pytest config, fixtures, mutation testing, ambient state |
| **Verification** | `verification.md` | Verification commands per claim type |
| **API Design** | `api-design.md` | API evolution, deprecation lifecycle, fail-loud errors |
| **CLI Development** | `cli-development.md` | Click vs Typer, entry points, CliRunner testing |
| **Logging** | `logging-skill.md` | Standard logging, rotation, and provider-neutral alert adapters |
| **Performance** | `performance.md` | Benchmarking gates, profiling tool selection |
| **Packaging** | `packaging.md` | pyproject.toml, wheel verification, clean-install proof |
| **Project Setup** | `project-setup.md` | CI matrix, pinned tooling, pre-commit, .gitignore |
| **Documentation** | `documentation.md` | Docstrings, Sphinx setup, README template |
| **Library Review** | `library-review.md` | Evaluate third-party libraries before adopting |
| **Community** | `community.md` | CONTRIBUTING, templates, labels |

### JavaScript (`javascript/`)

| Skill | File | When to Use |
|-------|------|-------------|
| **Frontend Development** | `frontend-development.md` | UI/API-driven architecture orchestrator |
| **GSAP** | `gsap-skill.md` | Animation patterns + reduced-motion |
| **Browser Extensions** | `browser-extensions.md` | Service-worker lifecycle and chrome.storage safety |

## Workflow Templates

### Feature Development
```text
master orchestrator → memory/context check → design doc → TDD (per component) → verification → code review
```

### Bug Fix
```text
master orchestrator → debugging (root cause) → TDD (regression test) → fix → verification → code review
```

### Multi-Agent Sprint (OpenCode team installed)
```text
plan master-orchestrator routes tasks → researcher/webbot inspect → python/build/frontend implement
→ tester verifies → ops checks runtime → reporter records context
```

## Skill Discovery

Assistants discover skills by:
1. Reading `AGENTS.md` at the project root (all major harnesses)
2. Matching YAML frontmatter `description` triggers (OpenCode, Claude Code native)
3. Loading `master-orchestrator.md` first for non-trivial tasks, then loading role-specific skills based on the current task

## Extending

To add a new skill:
1. Create `<category>/your-skill.md`
2. Add YAML frontmatter with `name` and trigger-rich `description`
3. Keep it dense: rules, tables, checklists — not prose
4. Reference only files/skills that exist in this repo
5. Add it to this INDEX.md

## Customizing for Your Project

After copying this folder, edit these files:

| File | What to Change |
|------|----------------|
| `.jagskill` | Project name, architecture tree, module paths, language version, framework, database, dependencies |
| `AGENTS.md` | Replace example module paths with your actual ones |
| `javascript/frontend-development.md` | Replace example API endpoints with your actual API |
