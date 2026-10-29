# Prompt-Agent-First Workflow Design

**Status:** Approved in conversation on 2026-10-29

## Goal

Make prompt engineering the first instruction layer for every request handled by
jagskills. The layer turns the user's raw request into a clear, context-aware task
brief, selects the relevant skills, evaluates the prompt when possible, and then
hands the result to the master orchestrator.

## Decision

Add a documentation-only `common/prompt-agent.md` skill. It is a workflow contract,
not a Python package, server, CLI, or application. The external prompt-agent project
is a reference for the conversation and evaluation behavior only:
`https://github.com/kvyb/prompt-agent`.

The prompt-agent layer runs before task-specific work for every user prompt. Simple
requests receive a short pass-through brief; non-trivial requests receive the full
context, skill-routing, and evaluation flow.

## Workflow

1. Capture the raw user prompt without changing its intent.
2. Inspect project instructions, current files, active diffs, memory, recent decisions,
   and available local skills before asking questions.
3. Produce an engineered prompt containing:
   - objective and user outcome;
   - repository facts and existing implementation context;
   - constraints, non-goals, and facts that must not be invented;
   - acceptance criteria and affected surfaces;
   - selected jagskills and the reason for each;
   - open questions, risks, and an evaluation plan.
4. Ask one focused question when an unresolved choice changes scope, architecture,
   factual content, safety, or skill selection. Do not start implementation while that
   choice is unresolved.
5. Select existing jagskills first. If no suitable local skill exists, inspect an
   approved external skill repository or the Expo skills collection. Ask the user
   before using a source that is unclear, conflicting, or not approved.
6. Generate representative test inputs and measurable success criteria for prompts
   that will guide non-trivial work. Run the available evaluation workflow, iterate
   on the engineered prompt when it misses the criteria, and report unavailable
   evaluator/API tooling instead of pretending it ran.
7. Hand the final engineered prompt and skill map to `master-orchestrator`, which then
   performs design approval, planning, implementation, and verification.

## Boundaries

- The prompt-agent skill never edits application code, installs packages, deploys,
  commits, or decides product scope without the user.
- It does not replace `master-orchestrator`; it prepares the input that the
  orchestrator executes.
- No prompt-agent application source, dependency tree, runtime, or vendor snapshot is
  added to jagskills.
- No author credits, contributor acknowledgements, or authorship claims are added.
- The external URL is a source reference only.

## Acceptance criteria

- Every harness integration points to `common/prompt-agent.md` before normal task
  routing.
- The skill explicitly covers context generation, prompt construction, skill
  selection, external/Expo discovery, user clarification, and evaluation.
- The existing orchestrator approval, TDD, backend-first, content, frontend,
  browser, integration, security, and evidence gates remain intact.
- No `vendor/` directory, prompt-agent application, runtime dependency, or generated
  attribution file remains from this change.
