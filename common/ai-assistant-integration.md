---
name: ai-assistant-integration
description: "Use when configuring AI coding assistants (OpenCode, Codex CLI, Claude Code, Cursor, Windsurf) for a project. Defines the universal AGENTS.md anchor plus per-harness wiring for jagskills."
---

# AI Assistant Integration

## Universal anchor: AGENTS.md

OpenCode, Codex CLI, and Claude Code all read `AGENTS.md` at the project root (Claude Code also reads `CLAUDE.md`). Generate ONE `AGENTS.md` that points at this framework — it works everywhere:

```markdown
# Project Agent Instructions

Stack: {{LANGUAGE}} {{VERSION}} · {{FRAMEWORK}} · {{DATABASE}}

## Conventions (read before writing code)
- Master conventions: `.jagskill` at project root
- Workflow skills live in `skills/common/`, `skills/python/`, `skills/javascript/`
  - TDD before implementation code        -> skills/common/test-driven-development.md
  - Root cause before fixes               -> skills/common/debugging.md
  - Evidence before completion claims     -> skills/python/verification.md
  - Code quality / lint / types           -> skills/python/code-quality.md
  - Testing patterns                      -> skills/python/testing-strategy.md
  - API design & deprecation              -> skills/python/api-design.md

## Rules
1. Match existing repo style over generic best practices.
2. Type hints on all public functions; imports grouped stdlib/third-party/local.
3. Exceptions: catch specific, log with traceback, never silent.
4. No secrets in code or commits.
5. Never claim a command passed unless you ran it and saw the output.
```

Keep `AGENTS.md` under ~100 lines — it loads into every session on every harness.

## Per-harness wiring

### OpenCode

Skills auto-discovered via config (`~/.config/opencode/opencode.json(c)`):

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "skills": { "paths": ["./skills"] }
}
```

Multi-agent team: invoke the `opencode-team-setup` skill (`common/opencode-team-setup.md`) — installs plan/build/python/researcher/webbot/tester/ops/reporter subagents into `.opencode/agents/`.

### Codex CLI

No native skill loader — relies entirely on `AGENTS.md` (above). Optionally add `~/.codex/AGENTS.md` for personal/global instructions. Keep project facts in the root file.

### Claude Code

- Reads `AGENTS.md` and/or `CLAUDE.md`.
- Native skills: place copies (or symlinks) of this folder's files under `.claude/skills/<name>/SKILL.md` with the same YAML frontmatter.
- Multi-agent equivalent of the OpenCode team: same agent definitions work as `.claude/agents/*.md` (same frontmatter fields: `description`, `mode` maps to agent type, `permission` ignored — use Claude Code permission syntax).

### Cursor / Windsurf

`.cursorrules` / `.windsurfrules`: point at `.jagskill` + `AGENTS.md`:

```markdown
Follow coding conventions in .jagskill and workflow rules in AGENTS.md.
```

## Files to create per project

| File | Purpose | Loaded by |
|---|---|---|
| `AGENTS.md` | Universal anchor + skill index | OpenCode, Codex, Claude Code |
| `.jagskill` | Project coding conventions | All (referenced) |
| `CLAUDE.md` | Optional symlink/copy of AGENTS.md | Claude Code |
| `.opencode/agents/*` | Subagent team (via opencode-team-setup) | OpenCode |
| `.claude/skills/*` | Optional native skill copies | Claude Code |

## Portability rules

1. Skill bodies are tool-neutral: never reference harness-specific tools ("Task tool", "@mentions"). Say "delegate to a subagent if supported; otherwise perform the role inline".
2. Platform-specific configuration lives ONLY in this file — never inside skill bodies.
3. Frontmatter `name` + `description` on every skill: description doubles as the routing trigger for OpenCode and Claude Code discovery.
