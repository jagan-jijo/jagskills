# Universal Skills Framework

A comprehensive set of workflow skills for AI coding assistants (OpenCode, Codex CLI, Claude Code, GitHub Copilot, Cursor, Windsurf). Drop into any project for disciplined, consistent development workflows with minimal token usage.

## Quick Start

1. Copy this folder into your project as `skills/`
2. Remove `skills/.git/` if you copied this repo into another repo
3. Copy `skills/jagskill` to `./.jagskill`, then edit it with your project's actual conventions
4. Generate `AGENTS.md` per `common/ai-assistant-integration.md`
5. Run `common/prompt-agent.md` first for every prompt
6. Start non-trivial work with `common/master-orchestrator.md`
7. Optional: invoke `opencode-team-setup` to install a multi-agent subagent team
8. Optional: ask about Caveman / SigMap for aggressive token reduction (`common/ai-mem.md`)

## Skills Overview

### Workflow (`common/`)

| Skill | File | When to Use |
|-------|------|-------------|
| **Prompt Agent** | `prompt-agent.md` | First for every prompt — context, prompt engineering, skill routing, and evaluation |
| **Master Orchestrator** | `master-orchestrator.md` | Execution owner after prompt-agent for non-trivial engineering tasks |
| **Brainstorming** | `brainstorming.md` | Before ANY creative work — refine ideas into designs |
| **TDD** | `test-driven-development.md` | Before writing ANY implementation code — RED-GREEN-REFACTOR |
| **Debugging** | `debugging.md` | Bugs/test failures/unexpected behavior — root cause before fixes |
| **Verification** | `python/verification.md` | Before claiming work is complete — evidence or it didn't happen |
| **Code Review** | `code-review.md` | After completing tasks, before merging |
| **Ponytail Overseer** | `ponytail-overseer.md` | Optional external review/oversight reference (v5.3.3). Documented posture only; not installed, not activated, no runtime dependency. |
| **AI Integration** | `ai-assistant-integration.md` | AGENTS.md anchor + per-harness wiring (OpenCode, Codex, Claude) |
| **OpenCode Team Setup** | `opencode-team-setup.md` | Installs prompt-agent + plan + build/python/frontend/researcher/webbot/tester/ops/reporter/reviewer by default, LSP-enabled review subagents |
| **SaltStack Infrastructure** | `saltstack-infrastructure-setup.md` | Generates `/srv/salt/main/pillar` + `/srv/salt/main/states`, validates them, and hands apply commands to the operator |
| **Website Development** | `website-development.md` | Premium interactive websites, copy, Lenis/GSAP motion, SEO, security, rebuilds, and visual verification |
| **Website Skill Sources** | `website-skill-sources.md` | Routes website work to local skill paths, runtime dependencies, and upstream sources |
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

### Website workflow

```text
prompt-agent → master orchestrator → website-development → inspect project + Websites context → design/read brief
→ impeccable + taste + scroll-craft + ui-ux-pro-max
→ LottieFiles → Genjutsu thesis approval → Emil → GSAP/Lenis/Three.js
→ backend/API reassessment → Playwright/browser + integration checks
→ SEO audit → security audit → developer handoff
```

### External website skill routes

The complete source map, install notes, and fallback rules live in
`common/website-skill-sources.md`:

| Route | Role |
|---|---|
| `impeccable` | Design audit, hierarchy, accessibility, and polish |
| `design-taste-frontend` | Custom visual direction and anti-template checks |
| `scroll-craft` | Page grammar, scroll composition, and signature move |
| `lenis` | Runtime smooth scrolling and scroll synchronization |
| `gsap-*` | Motion, ScrollTrigger, timelines, plugins, frameworks, and performance |
| `humanizer` | Human-sounding customer-facing copy |
| `seo` / `seo-audit` | Technical SEO and crawl audit |
| `security-audit` | Post-development security review |
| `expo-overview` | Missing-skill discovery fallback |
| `replica-recon` / `replica` | Rebuild and clean-room reconstruction workflow |
| `ui-ux-pro-max` | Component and product UI patterns |
| `lottiefiles-motion-design` | Base motion principles and patterns |
| `genjutsu` | Interaction thesis and interaction quality gate |
| `emil` | Animation, micro-interaction, review, and performance guidance |
| `three.js` | Runtime 3D/WebGL dependency when the brief needs 3D |

## Workflow Templates

### Feature Development
```text
prompt-agent → master orchestrator → memory/context check → design doc → TDD (per component) → verification → code review → ponytail-overseer (optional)
```

### Bug Fix
```text
prompt-agent → master orchestrator → debugging (root cause) → TDD (regression test) → fix → verification → code review → ponytail-overseer (optional)
```

### Multi-Agent Sprint (OpenCode team installed)
```text
prompt-agent briefs → plan master-orchestrator routes tasks → researcher/webbot inspect → python/build/frontend implement
→ tester verifies → ops checks runtime → reporter records context
```

## Skill Discovery

Assistants discover skills by:
1. Reading `AGENTS.md` at the project root (all major harnesses)
2. Matching YAML frontmatter `description` triggers (OpenCode, Claude Code native)
3. Loading `prompt-agent.md` first for every prompt, then loading
   `master-orchestrator.md` and role-specific skills based on the current task
4. For website work, loading `common/website-development.md` and
   `common/website-skill-sources.md` before narrower frontend or animation skills

## Extending

To add a new skill:
1. Create `<category>/your-skill.md`
2. Add YAML frontmatter with `name` and trigger-rich `description`
3. Keep it dense: rules, tables, checklists — not prose
4. Reference local files and external sources through a named registry; do not
   pretend an unavailable external skill is installed
5. Add it to this INDEX.md and the relevant orchestrator routing

## Customizing for Your Project

After copying this folder, edit these files:

| File | What to Change |
|------|----------------|
| `.jagskill` | Project name, architecture tree, module paths, language version, framework, database, dependencies |
| `AGENTS.md` | Replace example module paths with your actual ones |
| `javascript/frontend-development.md` | Replace example API endpoints with your actual API |
