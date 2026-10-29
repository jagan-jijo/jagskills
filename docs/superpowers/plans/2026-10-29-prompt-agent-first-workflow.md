# Prompt-Agent-First Workflow Implementation Plan

> **For agentic workers:** Use the existing jagskills workflow and verify each
> documentation change before reporting it. Do not commit, push, deploy, or delete
> outside the explicitly approved cleanup paths.

**Goal:** Add a prompt-engineering gate that runs before every jagskills task and
remove the application-style vendor snapshot work from this checkout.

**Architecture:** Add one standalone Markdown skill, then wire it into the existing
orchestrator, assistant setup instructions, OpenCode team template, README, index, and
website source registry. Keep the external prompt-agent repository as a reference
only; do not copy its Python application or dependencies.

**Tech Stack:** Markdown with YAML frontmatter and repository shell/documentation
checks. No runtime code or package changes.

---

### Task 1: Remove the rejected vendor implementation

**Files: remove only the approved generated paths**

- `vendor/`
- `scripts/sync-vendor-skills.sh`
- `docs/superpowers/plans/2026-10-29-universal-development-workflow-and-vendor-sync.md`
- `docs/superpowers/specs/2026-10-29-universal-development-workflow-design.md`

- [x] Confirm the paths above contained only the vendor implementation generated in
  this session.
- [x] Remove those exact paths, without using `git reset`, broad cleanup, or deleting
  pre-existing website-suite files.
- [x] Confirm `git status --short` contains no `vendor/` or sync-script paths.

### Task 2: Add the prompt-agent skill

**Files:**

- Create: `common/prompt-agent.md`

- [x] Add YAML frontmatter with the name `prompt-agent` and a description stating
  that it runs first for every user prompt.
- [x] Define raw-prompt capture, repository-context generation, engineered-prompt
  output, acceptance criteria, skill selection, one-question clarification, and
  handoff to `master-orchestrator`.
- [x] State that local jagskills are preferred, Expo skills are a discovery fallback,
  and uncertain or conflicting sources require user input.
- [x] Define prompt sample generation and evaluation behavior, including an honest
  unavailable-tooling path.
- [x] State the no-application, no-runtime, no-commit, no-deploy, and no-authorship
  boundaries.

### Task 3: Make prompt-agent the first routing layer

**Files:**

- Modify: `common/master-orchestrator.md`
- Modify: `common/ai-assistant-integration.md`
- Modify: `common/opencode-team-setup.md`

- [x] Add `prompt-agent` before objective clarification in the master workflow.
- [x] Keep the orchestrator as the owner of design approval, plans, specialist
  routing, and final verification.
- [x] Add `prompt-agent` to generated AGENTS.md instructions and the OpenCode plan
  agent's delegation permissions.
- [x] Add an OpenCode `prompt-agent` subagent template that is read-only, returns the
  engineered prompt and selected skill map, and never implements code.
- [x] Preserve the existing specialist ownership and no-commit/no-push boundaries.

### Task 4: Update discovery documentation and remove vendor wording

**Files:**

- Modify: `README.md`
- Modify: `INDEX.md`
- Modify: `common/website-skill-sources.md`
- Modify: `install.sh`

- [x] Document prompt-agent as the first step for every request.
- [x] Document the external prompt-agent repository as a reference-only source.
- [x] Replace vendor snapshot and sync instructions with upstream repository/skill
  lookup instructions.
- [x] Keep runtime libraries and external skills as project-level or approved skill
  sources, not copied application code.
- [x] Install the prompt-agent skill alongside the existing writing/checking skills for
  Claude, Codex, and ChatGPT targets.
- [x] Avoid contributor, author, or credit language.

### Task 5: Verify

- [x] Run `bash -n install.sh` after updating the cross-harness installer.
- [x] Run frontmatter/path/reference checks available in the repository.
- [x] Run `git diff --check HEAD`.
- [x] Search active documentation for stale `vendor/`, `sync-vendor-skills`, and
  prompt-agent application references; only the cleanup plan/spec mention rejected
  paths.
- [x] Review `git status --short` and `git diff --stat HEAD`; confirm no unrelated
  files were removed or changed by this cleanup.
- [x] Report unavailable runtime, browser, SEO, security, or prompt-evaluation checks
  honestly.
- [x] Do not commit or push.
