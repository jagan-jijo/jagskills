---
name: ponytail-overseer
description: "Optional external review/oversight reference. Pin to v5.3.3; do not install hooks, telemetry, or runtime dependencies. Use only as a documented posture, not an active skill."
---

# Ponytail Overseer — Reference Only

**Status:** Documentation reference. Not wired into any jagskills workflow. Not installed, not activated, no runtime dependency.

## Purpose

This file documents the Ponytail project (`https://github.com/DietrichGebert/ponytail.git`) as an optional review/oversight posture for teams that want a structured code-review checklist. It is **not** a jagskills skill, not part of the prompt-agent/orchestrator pipeline, and not wired into any harness.

## Pin

- Version: `v5.3.3` (commit `7801d06`, 2026-10-29)
- Repository: <https://github.com/DietrichGebert/ponytail.git>
- Core SKILL.md: `skills/ponytail-review/SKILL.md`
- Audit SKILL.md: `skills/ponytail-audit/SKILL.md`

## What This Does NOT Do

- No application source, Python package, server, CLI, or runtime dependency is part of this reference.
- No external skill is copied into this directory by default.
- No hooks, telemetry, webhooks, or Node/plugin installation is required or recommended.
- No contributor, author, or credit language is added to project documentation.
- This file is never passed to `prompt-agent`, the orchestrator, or any specialist agent.
- It does not modify, block, or gate any development workflow.

## When It Might Be Used

- A team may voluntarily adopt Ponytail’s review checklist as a **human/organizational practice** outside of automated tooling.
- It can be cited in CODE_REVIEW or CONTRIBUTING documentation as an optional reference.
- It is **not** invoked by `prompt-agent`, the master orchestrator, or any agent in this repo.

## Boundary

If a developer or team wishes to use Ponytail’s review posture, they should do so as a separate practice, not through jagskills’ prompt-agent/orchestrator pipeline. This file exists solely so that the reference is findable within this repo without activating it.

---