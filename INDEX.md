# Universal Skills Framework

A comprehensive set of workflow skills for AI coding assistants (GitHub Copilot, Roo Code, Ollama, OpenAI Codex, opencode, Cursor, Windsurf, Claude Code). Drop into any project for disciplined, consistent development workflows.

## Quick Start

1. Copy `.skills` into your project
2. Edit `jagskill` with your project's actual conventions
3. Configure your AI assistant per `ai-assistant-integration.md`
4. Start working — assistants auto-load relevant skills

## Skills Overview

| Skill | File | When to Use |
|-------|------|-------------|
| **Brainstorming** | `brainstorming.md` | Before ANY creative work — refine ideas into designs |
| **TDD** | `test-driven-development.md` | Before writing ANY implementation code — RED-GREEN-REFACTOR |
| **Debugging** | `debugging.md` | When encountering bugs, test failures, unexpected behavior |
| **Parallel Agents** | `parallel-agent-deployment.md` | When facing 2+ independent tasks |
| **Verification** | `verification.md` | Before claiming work is complete — evidence before claims |
| **Code Review** | `code-review.md` | After completing tasks, before merging |
| **Frontend Development** | `frontend-development.md` | UI/UX patterns + API-driven architecture; master orchestrator skill |
| **AI Integration** | `ai-assistant-integration.md` | Config files for every platform (Copilot, Roo Code, Codex, opencode, Cursor, Windsurf) |
| **AI Memory** | `common/ai-mem.md` | Obsidian integration, project memory under .memory/, opencode-meme references, persistent across sessions |
| **Jagskill** | `jagskill` | Project-level Python coding conventions, threading, TDD, FastAPI |
| **API Design** | `python/api-design.md` | Progressive disclosure, naming conventions, API evolution |
| **CLI Development** | `python/cli-development.md` | Click vs Typer, entry points, common patterns |
| **Code Quality** | `python/code-quality.md` | Ruff + mypy config, type hints, anti-patterns |
| **Logging** | `python/logging-skill.md` | Loggers with optional Teams/email (disabled by default) |
| **GSAP** | `javascript/gsap-skill.md` | Animation + memory vault integration |
| **Testing Strategy** | `python/testing-strategy.md` | pytest config, fixtures, parametrization, coverage |

## Workflow Templates

### Feature Development
```
brainstorming → design doc → TDD (per component) → verification → code review
```

### Bug Fix
```
debugging (root cause) → TDD (regression test) → fix → verification → code review
```

### Multi-Feature Sprint
```
brainstorming (per feature) → design docs → parallel-agent-deployment
  ├── Agent 1: Feature A → TDD → verification
  ├── Agent 2: Feature B → TDD → verification
  └── Agent 3: Feature C → TDD → verification
→ code review → integration → verification
```

## Skill Discovery

AI assistants automatically discover skills by:
1. Scanning `.skills` directory
2. Matching skill `description` field in YAML frontmatter
3. Loading relevant skills based on the current task

## Extending

To add a new skill:
1. Create `.skillsyour-skill.md`
2. Add YAML frontmatter with `name` and `description`
3. Follow the Superpowers skill format (see existing files)
4. Reference it from this INDEX.md

## Integration with Superpowers


- **OpenCode**: `{"plugin": ["jagskills@git+https://github.com/jagan-jijo/jagskills.git"]}`
- **Codex CLI**: `/plugins` → search "Superpowers" → Install

Superpowers provides the general development workflow; this folder provides project-level conventions and per-platform configuration.

## Customizing for Your Project

After copying this folder, edit these files for your project:

| File | What to Change |
|------|----------------|
| `jagskill` | Project name, architecture tree, actual module paths, language version, framework, database, dependencies |
| `ai-assistant-integration.md` | Replace example code with your actual module paths and patterns |
| `frontend-development.md` | Replace example API endpoints with your actual API |
| `code-review.md` | Adjust checklist items to match your project's patterns |
| `verification.md` | Replace verification commands with your project's actual commands |
