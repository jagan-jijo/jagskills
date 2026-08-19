---
name: debugging
description: "Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes. Enforces 4-phase root cause investigation: trace, analyze, hypothesize, fix."
---

# Systematic Debugging

## Overview

Random fixes waste time and create new bugs. Quick patches mask underlying issues.

**Core principle:** ALWAYS find root cause before attempting fixes. Symptom fixes are failure. Try to simulate why this errors happen and instead of doing small fixes,
 try to fix the root problem or handle the errors properly with logging and warnings when required.

## The Iron Law

```
NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST
```

## The Four Phases

### Phase 1: Root Cause Investigation

1. **Read Error Messages Carefully** — stack traces, line numbers, error codes
2. **Reproduce Consistently** — can you trigger it reliably? Exact steps?
3. **Check Recent Changes** — `git diff`, recent commits, new dependencies
4. **Trace Data Flow** — use backward tracing to find where bad value originates
5. **Check Project Patterns** — look for:
   - Logging patterns (are exceptions being swallowed?)
   - Error handling patterns (are return values checked?)
   - Configuration loading (are keys correct?)
   - Data flow (where does the bad data come from?)

### Phase 2: Pattern Analysis

1. **Find Working Examples** — locate similar working code in the codebase
2. **Compare Against References** — what's different between working and broken?
3. **Understand Dependencies** — what components, config, env does this need?

### Phase 3: Hypothesis and Testing

1. **Form Single Hypothesis** — "I think X is the root cause because Y"
2. **Test Minimally** — smallest possible change, one variable at a time
3. **Verify Before Continuing** — did it work? Yes → Phase 4. No → new hypothesis

### Phase 4: Implementation

1. **Create Failing Test Case** — simplest reproduction, automated
2. **Use TDD skill** — follow RED-GREEN-REFACTOR
3. **Implement Single Fix** — address root cause, ONE change
4. **Verify Fix** — test passes, no regressions

## General Debugging Checklist

For bugs in any project, check these in order:

- [ ] **Error handling**: Is the error being caught and swallowed silently?
- [ ] **Null/None check**: Is a value None/null when it shouldn't be?
- [ ] **Type mismatch**: Is data in the wrong format (string vs int, dict vs list)?
- [ ] **Async context**: Is the function called in async context without `await`?
- [ ] **Path resolution**: Are file paths constructed correctly across platforms?
- [ ] **Config keys**: Does the config access match the actual config structure?
- [ ] **Imports**: Is there a circular import?
- [ ] **Environment**: Are required environment variables set?

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Issue is simple, don't need process" | Simple bugs have root causes too. |
| "Emergency, no time" | Systematic debugging is FASTER than guess-and-check. |
| "Just try this first" | First fix sets the pattern. Do it right. |
| "Multiple fixes at once saves time" | Can't isolate what worked. Causes new bugs. |

## Red Flags - STOP and Follow Process

If you catch yourself thinking:
- "Quick fix for now, investigate later"
- "Just try changing X and see if it works"
- "Add multiple changes, run tests"
- "Skip the test, I'll manually verify"
- "I don't fully understand but this might work"
- "Here are the main problems: [lists fixes without investigation]"

**ALL of these mean: STOP. Return to Phase 1.**
