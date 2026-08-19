---
name: brainstorming
description: "Use before any creative work - creating features, building components, adding functionality, or modifying behavior. Explores user intent, requirements and design before implementation."
---

# Brainstorming Ideas Into Designs

Turn rough ideas into fully formed designs and specs through structured questioning. Before any code is written, ensure the problem, constraints, and approach are clear.

<HARD-GATE>
Do NOT invoke any implementation skill, write any code, scaffold any project, or take any implementation action until you have presented a design and the user has approved it.
</HARD-GATE>

## Anti-Pattern: "This Is Too Simple"

Every project goes through this process. "Simple" tasks are where unexamined assumptions cause the most wasted work. The design can be short, but you MUST present it and get approval.

## Checklist

1. **Explore project context** — check files, docs, recent commits, `.jagskill` conventions
2. **Check existing code** — search the codebase for relevant patterns before proposing new code
3. **Ask clarifying questions** — one at a time, understand purpose/constraints/success criteria
4. **Propose 2-3 approaches** — with trade-offs and your recommendation
5. **Present design** — in sections, get user approval after each section
6. **Write design doc** — save to a spec file
7. **Transition to implementation** — invoke the appropriate skill (TDD, parallel agents, etc.)

## Process Flow

```dot
digraph brainstorming {
    "Explore context & .jagskill" [shape=box];
    "Check existing code" [shape=box];
    "Ask clarifying questions" [shape=box];
    "Propose 2-3 approaches" [shape=box];
    "Present design sections" [shape=box];
    "User approves?" [shape=diamond];
    "Write design doc" [shape=box];
    "Self-review spec" [shape=box];
    "User reviews spec?" [shape=diamond];
    "Begin implementation" [shape=doublecircle];

    "Explore context & .jagskill" -> "Check existing code";
    "Check existing code" -> "Ask clarifying questions";
    "Ask clarifying questions" -> "Propose 2-3 approaches";
    "Propose 2-3 approaches" -> "Present design sections";
    "Present design sections" -> "User approves?";
    "User approves?" -> "Present design sections" [label="no, revise"];
    "User approves?" -> "Write design doc" [label="yes"];
    "Write design doc" -> "Self-review spec";
    "Self-review spec" -> "User reviews spec?";
    "User reviews spec?" -> "Write design doc" [label="changes"];
    "User reviews spec?" -> "Begin implementation" [label="approved"];
}
```

## Key Principles

- **One question at a time** — Don't overwhelm with multiple questions
- **Research before building** — Check existing code for patterns before proposing new approaches
- **YAGNI ruthlessly** — Remove unnecessary features from all designs
- **Explore alternatives** — Always propose 2-3 approaches before settling
- **Incremental validation** — Present design, get approval before moving on
