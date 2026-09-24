# Jagskill: AI Coding Skills Framework

`jagskills` teaches your coding clients to work like one disciplined engineering system instead of a pile of unrelated prompts.

The core idea is simple: load a **master orchestrator** first, let it recover memory and project context, force it to clarify intent before coding, then have it write a short spec, create a TDD-first plan, and route work to the right specialist agents.
Drop it in once, and every assistant follows the same disciplined patterns — no re-teaching needed.
Build from realworld development methodologies and practices to teahc your coding agents on how to write clean, simple and maintainable code

## Why Use It

| Problem | What jagskills changes |
|---------|------------------------|
| AI assistants jump into code too early | The master orchestrator clarifies intent before implementation |
| Sessions forget prior decisions and rules | Memory, prompt history, and durable notes are checked first |
| Code quality drifts between tools | One shared workflow works across OpenCode, Codex CLI, Claude Code, Cursor, Windsurf, and Copilot-adjacent setups |
| Testing gets skipped | TDD, verification, and review are part of the plan, not an afterthought |
| Multi-agent work gets chaotic | The orchestrator owns scope, planning, dispatch, and review |

**Bottom line:** Save time, reduce errors, and keep code consistent across your team and sessions.


## Quick Start

### One-Prompt Setup

Paste this into your AI coding assistant at your project root — it fetches and sets up everything itself:

```
Set up the jagskills framework in this project.

1. Fetch: if skills/common/master-orchestrator.md is missing, run
   git clone https://github.com/jagan-jijo/jagskills.git ./skills && rm -rf ./skills/.git
   If it already exists, refresh with: git -C ./skills pull --ff-only
2. Read skills/common/ai-assistant-integration.md and follow its
   "During setup" section exactly. Ask me: FULL setup (interview)
   or DEFAULT setup (infer from repo, mark every assumption).
3. Install the OpenCode agent team via skills/common/opencode-team-setup.md
   (all agents incl. reviewer install by default; LSP enabled for review)
   unless I explicitly decline part of it.
4. Offer SigMap (.context/ maps) and Caveman token reduction per
   skills/common/ai-mem.md and the README.
5. Generate .jagskill, AGENTS.md, and the memory skeleton, then show me
   everything generated and wait for my corrections before treating any
   of it as trusted context.
6. Run the validation checklist from opencode-team-setup.md and report
   results in <=20 lines.
```

### Or Set It Up Manually

```bash
# 1. Vendor the framework into your project
git clone https://github.com/jagan-jijo/jagskills.git ./skills

# 2. Remove the nested git repo if you are embedding it into another project
rm -rf ./skills/.git

# 3. Copy the project-conventions template to the repo root
cp ./skills/jagskill ./.jagskill
```

Then:

1. Edit `.jagskill` to match your real project structure, stack, naming, testing, and logging conventions.
2. Create `AGENTS.md` using `skills/common/ai-assistant-integration.md`. Your assistant offers **full setup** (asks about your project) or **default setup** (inspects the repo, infers everything, marks assumptions for your review) — pick either.
3. Start every non-trivial task with `skills/common/master-orchestrator.md`.
4. If you use OpenCode subagents, install the team from `skills/common/opencode-team-setup.md`.
5. Review what setup generated (`.jagskill`, `AGENTS.md`, `.context/`, `.memory/`) and correct it — your corrections become durable memory, and the system keeps learning and updating them as development grows.

If you want to keep `jagskills` as its own synced checkout, keep its `.git/` folder outside the project repo and point `AGENTS.md` plus your client config at that real checkout path.

## The Default Workflow

For real engineering work, the expected flow is:

```
master orchestrator -> memory/LSP/context check -> clarify objective -> short spec -> approval -> TDD-first plan -> specialist execution -> verification -> review
```

The orchestrator is the entry point. Specialist agents are executors, not free-roaming architects.

## Built-In Workflows

| Scenario | Workflow |
|----------|----------|
| **New feature** | master orchestrator -> clarify -> design -> TDD -> implement -> verify -> review |
| **Bug fix** | master orchestrator -> memory/context check -> debugging -> regression test -> fix -> verify -> review |
| **Multi-step change** | master orchestrator -> plan -> route work to specialists -> integrate -> verify |
| **Frontend work** | master orchestrator -> design direction -> frontend specialist -> visual verification |
| **SaltStack infrastructure** | master orchestrator -> inspect existing roots -> generate pillar/states -> validate -> operator-approved apply |


Each workflow is built into the skills — no need to remind your assistant each time.

## Skills At A Glance

| Skill | What it does | When to use |
|-------|--------------|-------------|
| **Master Orchestrator** | Runs the repo-aware workflow contract | First for any non-trivial engineering task |
| **Brainstorming** | Refines ideas into designs | When requirements or product shape are still fuzzy |
| **TDD** | Enforces red/green/refactor | Before implementation code |
| **Debugging** | Finds root cause before fixes | Bugs, test failures, unexpected behavior |
| **Parallel Agents** | Orchestrator splits independent tasks across the specialist team | When facing multiple features — via `opencode-team-setup` + master orchestrator Phase 5 |
| **Verification** | Requires evidence before success claims | Before claiming work is complete |
| **Incremental Dev** | Enforces minimal diffs, extends existing code, prevents whole-file rewrites | Any coding, scaling, or bug fix task |
| **Code Review** | Requests structured review | After major work, before merge |
| **Frontend Dev** | UI components and pages (`javascript/frontend-development.md` + `frontend` specialist) | Building frontend interfaces |
| **SaltStack Infrastructure** | Generates and validates the `/srv/salt/main/pillar` + `/srv/salt/main/states` tree | Infrastructure-as-code for Salt masters/minions |
| **AI Memory** | Recovers `.memory/`, vector DB, and prompt history context | Before implementation planning |
| **AI Integration** | Wires the framework into each client | During project setup |

See `INDEX.md` for the full catalog.

## Multi-Agent And Multi-Model

The framework supports a specialist-agent setup, but the **master orchestrator stays in charge**.

- `plan` is the primary orchestrator in OpenCode-style setups.
- `python`, `build`, `frontend`, `tester`, `ops`, `researcher`, `reporter`, and `reviewer` are specialists — all installed by default, no per-agent permission prompts.
- If the client supports per-agent model overrides, you can route stronger models to orchestration/review and faster models to research/reporting.
- Only enable multi-model routing when the user or project configuration allows it.


## Need Help?

- Setup wiring: `common/ai-assistant-integration.md`
- OpenCode team install: `common/opencode-team-setup.md`
- Memory and LSP preflight: `common/ai-mem.md`
- Skill catalog: `INDEX.md`
- Use with ChatGPT/Claude: Run `./install.sh all` to install humanize + ai-check to all three agent skill directories, or see `common/humanise.md` for exact git repo commands to paste as system prompts.
