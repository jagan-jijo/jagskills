---
name: ai-assistant-integration
description: "Use when configuring AI coding assistants (OpenCode, Codex CLI, Claude Code, Cursor, Windsurf) for a project. Defines the universal AGENTS.md anchor, the prompt-agent-first workflow, per-harness wiring, and optional per-agent model routing for jagskills."
---

# AI Assistant Integration

## Universal anchor: AGENTS.md

OpenCode, Codex CLI, and Claude Code all read `AGENTS.md` at the project root (Claude Code also reads `CLAUDE.md`). Generate ONE `AGENTS.md` that points at this framework — it works everywhere:

```markdown
# Project Agent Instructions

Stack: {{LANGUAGE}} {{VERSION}} · {{FRAMEWORK}} · {{DATABASE}}

## First workflow (read before writing code)
- Run `skills/common/prompt-agent.md` first for every user prompt. It preserves the
  raw request, builds repository context, engineers the prompt, selects skills, and
  defines evaluation evidence before handing off.
- Then start every non-trivial task with `skills/common/master-orchestrator.md`
- Before proposing changes, recover context from `.memory/`, `prompt_history.md`, recent decisions, and LSP diagnostics when available
- For build/change work: clarify objective -> short spec -> approval -> TDD-first plan -> specialist execution -> verification
- Follow the universal delivery order in `skills/common/master-orchestrator.md`:
  backend when needed -> factual content -> frontend -> backend reassessment ->
  Playwright/browser check -> backend/API integration check -> security audit
- Route multi-step work through the primary orchestrator agent; specialists do not invent scope on their own

## Conventions
- Master conventions: `.jagskill` at project root
- Workflow skills live in `skills/common/`, `skills/python/`, `skills/javascript/`
  - Orchestrator execution            -> skills/common/master-orchestrator.md
  - Prompt engineering and routing    -> skills/common/prompt-agent.md
  - Memory and LSP preflight          -> skills/common/ai-mem.md
  - TDD before implementation code    -> skills/common/test-driven-development.md
  - Root cause before fixes           -> skills/common/debugging.md
  - Evidence before completion claims -> skills/python/verification.md
  - Code quality / lint / types       -> skills/python/code-quality.md
  - Testing patterns                  -> skills/python/testing-strategy.md
  - API design & deprecation          -> skills/python/api-design.md
  - SaltStack infrastructure          -> skills/common/saltstack-infrastructure-setup.md
  - Website design/development        -> skills/common/website-development.md
  - Website skill sources/fallbacks   -> skills/common/website-skill-sources.md

## Rules
1. Match existing repo style over generic best practices.
2. Type hints on all public functions; imports grouped stdlib/third-party/local.
3. Exceptions: catch specific, log with traceback, never silent.
4. No secrets in code or commits.
5. Never claim a command passed unless you ran it and saw the output.
6. For new infrastructure-as-code, prefer SaltStack via `skills/common/saltstack-infrastructure-setup.md` unless the project/user explicitly selects another tool.
7. Agents never run `git commit`, `git push`, force-push, deploy, or destructive
   Git operations. Report the diff and verification evidence to the developer.
```

Keep `AGENTS.md` under ~100 lines — it loads into every session on every harness.

## Keeping this repo as a skills directory

If you clone `jagskills` into a project as `./skills`, remove the nested `.git/` directory before committing the parent project:

```bash
git clone https://github.com/jagan-jijo/jagskills.git ./skills
rm -rf ./skills/.git
```

Keep the nested `.git/` folder only if `jagskills` is meant to remain a separate standalone checkout that you sync independently.

If you keep `jagskills` outside the project repo instead of copying it into `./skills`, point `AGENTS.md` at the real checkout path (e.g. `/absolute/path/to/jagskills/common/master-orchestrator.md`), and for OpenCode native discovery place SKILL.md wrappers under `~/.config/opencode/skills/` that reference that path.

## During setup: talk to the user

When an assistant sets up jagskills in a project, offer two modes first:

- **Full setup (interview)** — ask the questions below in order, then generate.
- **Default setup** — inspect the repo yourself (`pyproject.toml`/`package.json`, CI configs, directory tree, lint/test/logging configs), infer every answer, generate everything, and mark every assumption inline (`<!-- ASSUMED: reason -->`) for review. Fast now, corrected at the review gate.

Either way, ask only what inspection cannot answer from the repo itself:

1. **Project facts** — language/version, framework, database, test runner, directory structure, logging utility (fills `.jagskill` placeholders).
2. **Conventions** — typing depth, import style, error handling, anything the code does not already make obvious.
3. **Git layout** — copy into `./skills` (then remove nested `.git/`), or keep as an external standalone checkout?
4. **Agent team** — The full OpenCode team, including `reviewer`, installs automatically. Only note if the user explicitly declines part of it.
5. **Model routing** — may different agents use different models? If yes, which IDs (`opencode models`)? Never wire overrides without explicit approval.
6. **Memory & grounding** — set up `.memory/`, vector DB, prompt history? Set up SigMap (`npx sigmap`, optional MCP install)?
7. **Aggressive token reduction** — want Caveman installed after setup? Skill only, proxy, or neither?

In default mode, skip questions the repo answers confidently and assume safe defaults for the rest (full agent team incl. `reviewer` installed, no model overrides, memory yes, Caveman/SigMap offered but not installed).

Then generate: `.jagskill`, `AGENTS.md`, agent files if approved, `.context/` maps and `.memory/` notes if approved.

Finally present everything that was generated and ask the user to review and correct before treating any of it as trusted context. Corrections become durable memory; never silently default.

## Per-harness wiring

### OpenCode

OpenCode discovers skills natively from these locations — there is no `skills.paths` config key:

- Project: `.opencode/skills/<name>/SKILL.md`
- Global: `~/.config/opencode/skills/<name>/SKILL.md`
- Also read: `.claude/skills/*/SKILL.md` and `.agents/skills/*/SKILL.md`

The jagskill files here are flat Markdown, so wrap each skill you want auto-discovered as `<name>/SKILL.md` with frontmatter (`name` + `description`) plus a pointer to the full file. At minimum, expose `prompt-agent` before `master-orchestrator`:

```bash
mkdir -p .opencode/skills/prompt-agent
cat > .opencode/skills/prompt-agent/SKILL.md <<'EOF'
---
name: prompt-agent
description: "Run first for every user prompt. Build context, engineer the prompt, select skills, and define evaluation evidence."
---
Follow skills/common/prompt-agent.md before loading any task-specific skill.
EOF

mkdir -p .opencode/skills/master-orchestrator
cat > .opencode/skills/master-orchestrator/SKILL.md <<'EOF'
---
name: master-orchestrator
description: "Use after prompt-agent for any non-trivial build, refactor, bug fix, or architecture task."
---
Follow skills/common/master-orchestrator.md for the complete execution workflow after prompt-agent.
EOF
```

Keep `AGENTS.md` as the universal anchor regardless — every harness reads it without extra setup.

Multi-agent team: invoke the `opencode-team-setup` skill (`common/opencode-team-setup.md`) — installs read-only `prompt-agent`, then `plan` as the master orchestrator, plus build/python/researcher/webbot/tester/ops/reporter/frontend/reviewer specialists into `.opencode/agents/`, with LSP enabled for reviewer's symbol-level code review.

Optional per-agent model routing is supported directly by OpenCode. Only enable it if the user or project config allows alternate model usage. Replace the model IDs below with real values from `opencode models`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "agent": {
    "plan": { "model": "provider/strong-model" },
    "python": { "model": "provider/default-model" },
    "build": { "model": "provider/default-model" },
    "frontend": { "model": "provider/default-model" },
    "researcher": { "model": "provider/fast-model" },
    "reporter": { "model": "provider/fast-model" }
  }
}
```

### Codex CLI

No native skill loader — relies entirely on `AGENTS.md` (above). Optionally add `~/.codex/AGENTS.md` for personal/global instructions. Keep project facts in the root file.

Codex CLI does not get native `jagskills` discovery from this repo alone, so the AGENTS file needs to state the prompt-agent-first workflow explicitly.

### Claude Code

- Reads `AGENTS.md` and/or `CLAUDE.md`.
- Native skills: place copies (or symlinks) of this folder's files under `.claude/skills/<name>/SKILL.md` with the same YAML frontmatter.
- Multi-agent equivalent of the OpenCode team: same agent definitions work as `.claude/agents/*.md` (same frontmatter fields: `description`, `mode` maps to agent type, `permission` ignored — use Claude Code permission syntax).
- Mirror the same prompt-agent-first behavior: normalize the request, then use one primary planning/orchestrator agent and specialist agents. If Claude-side per-agent model selection is unavailable, keep one model and preserve the workflow.

### Cursor / Windsurf

`.cursorrules` / `.windsurfrules`: point at `.jagskill` + `AGENTS.md`:

```markdown
Follow coding conventions in .jagskill and workflow rules in AGENTS.md.
```

## Files to create per project

| File | Purpose | Loaded by |
|---|---|---|
| `AGENTS.md` | Universal anchor + prompt-agent-first workflow | OpenCode, Codex, Claude Code |
| `.jagskill` | Project coding conventions | All (referenced) |
| `CLAUDE.md` | Optional symlink/copy of AGENTS.md | Claude Code |
| `.opencode/agents/*` | Orchestrator + specialist team (via opencode-team-setup) | OpenCode |
| `.claude/skills/*` | Optional native skill copies | Claude Code |

## Multi-model policy

Use multiple models only when both are true:

1. The harness documents per-agent or per-role model overrides.
2. The user or project configuration allows alternate model usage.

Recommended role split:

- strong model: orchestrator, review, tricky debugging, ambiguous implementation
- default model: python, build, frontend, tester
- fast model: researcher, reporter, lightweight summarization

## Portability rules

1. Core workflow skills should stay tool-neutral: never reference harness-specific tools ("Task tool", "@mentions"). Say "delegate to a subagent if supported; otherwise perform the role inline".
2. Harness wiring lives here. Dedicated setup/reference skills may include platform examples when the topic itself is platform capability (for example LSP or agent installation), but the workflow contract itself should stay portable.
3. Frontmatter `name` + `description` on every skill: description doubles as the routing trigger for OpenCode and Claude Code discovery.
