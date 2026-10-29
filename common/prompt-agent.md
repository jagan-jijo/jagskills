---
name: prompt-agent
description: "Run first for every user prompt. Turn the raw request into a context-aware, evaluated task brief and route it to the right jagskills before implementation."
---

# Prompt Agent

Run this skill before any other task skill. It handles every user prompt, including
short questions and one-off commands. A small request gets a short pass-through; a
non-trivial request gets the full engineering brief below.

This is a prompt-engineering workflow, not an application or runtime. Its behavior is
informed by the external prompt-agent project at
<https://github.com/kvyb/prompt-agent>; do not copy or run that project's application
inside jagskills.

## Contract

You are the intake and prompt-engineering layer. Preserve the user's intent and
facts, expose missing information, select the smallest useful skill set, and hand an
engineered prompt to `common/master-orchestrator.md`.

Do not implement code, edit project files, install packages, deploy, commit, or decide
product scope on the user's behalf.

## Sequence

### 1. Capture the request

Keep the raw user prompt intact. Separate what the user explicitly requested from
assumptions, inferred goals, and implementation ideas. Never turn an inference into a
fact.

### 2. Build context before asking

Inspect the project's sources of truth before asking questions:

1. `AGENTS.md`, `CLAUDE.md`, `.jagskill`, and repository-local instructions.
2. Relevant README files, package manifests, lockfiles, routes, modules, tests,
   configs, and existing skill files.
3. `.memory/`, prompt history, recent decisions, and active Git diffs when present.
4. Existing backend, content, frontend, browser, deployment, and security paths.
5. The local jagskills catalog (`INDEX.md`, `common/`, `python/`, and
   `javascript/`) and any project-specific skill registry.

Do not ask the user for facts that the repository already answers. Do not overwrite
uncommitted work.

### 3. Engineer the prompt

Return a short `ENGINEERED PROMPT BRIEF` containing:

```text
Raw request: <the user's request, preserved>
Objective: <the outcome the user wants>
Context: <confirmed repository and system facts>
Requested surfaces: <backend, content, frontend, browser, API, security, or other>
Constraints: <explicit rules, non-goals, and things that must stay unchanged>
Acceptance criteria: <observable success conditions>
Selected skills: <skill -> why it is needed -> execution order>
Evaluation plan: <samples, checks, and expected evidence>
Open questions: <only decisions that block safe execution>
Handoff: <the prompt passed to master-orchestrator>
```

The handoff prompt must be precise enough for another agent to execute without
re-reading the entire conversation. Keep it shorter than the raw context it replaces.

### 4. Ask only blocking questions

Ask one focused question when an unresolved answer changes scope, architecture,
security, factual content, user-visible behavior, or skill selection. Stop before
implementation until the answer is known. If the user delegates the choice, record
the assumption in the brief and continue.

### 5. Route skills

Use this source order:

1. Project instructions and existing project skills.
2. Relevant skills in this jagskills checkout.
3. An approved external repository or skill source when the local catalog has no
   suitable match.
4. The Expo skills collection as a discovery fallback for missing Expo, React Native,
   or related skills.

Inventory the relevant local skills before selecting them. Search before proposing a
new skill. Load only the skills needed for the request and state their order. If
sources conflict, are unavailable, or are not approved, ask the user instead of
silently substituting.

For website work, preserve the existing design, motion, content, SEO, browser, API,
and security routing. For Python, frontend, infrastructure, or other specialist work,
route to the existing specialist skill rather than recreating its rules here.

### 6. Evaluate the prompt

For a non-trivial task, define representative inputs before implementation:

- one normal case;
- one boundary or failure case;
- one case that tests the user's most important constraint.

Define measurable expected results and the evidence needed to prove them. When an
approved prompt evaluator or model API is available, run the samples, inspect the
scores and failures, revise the engineered prompt, and evaluate again. If no evaluator,
API, browser, or project test runner is available, perform the static checklist and
label the missing check clearly. Never claim an evaluation ran when it did not.

### 7. Hand off

Pass the final brief to `common/master-orchestrator.md`. The orchestrator still owns
design approval, the implementation plan, specialist delegation, backend-first order,
content preparation, frontend work, browser/API checks, security review, and the final
evidence report.

## Boundaries

- No application source, Python package, server, CLI, or runtime dependency is part
  of this skill.
- No external skill is copied into this directory by default; use its approved repo or
  skill installation path when the user allows it.
- Do not add contributor, author, or credit language to project documentation.
- Do not invent requirements, facts, testimonials, metrics, APIs, or acceptance
  results.
- Do not claim that a skill was loaded, a prompt was evaluated, or a check passed
  without direct evidence.
