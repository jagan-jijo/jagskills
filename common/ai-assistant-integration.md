---
name: ai-assistant-integration
description: "Use when configuring AI coding assistants (GitHub Copilot, Ollama, Codex, opencode, Cursor, Windsurf) for a project."
---

# AI Assistant Integration

## Overview

Configure all major AI coding assistants to follow the `.jagskill` coding conventions and the skills in this framework. Each platform has its own configuration mechanism. Create the AGENTS.MD using the skills mentioned here and specify to refer the skills for development.

## GitHub Copilot

### `.github/copilot-instructions.md`
```markdown
# Copilot Instructions

This project follows the conventions defined in `.jagskill` at the project root.

Key patterns:
- {{LANGUAGE}} {{VERSION}}, {{FRAMEWORK}}, {{DATABASE}}
- {{TEST_FRAMEWORK}} class-based tests with parametrize
- Service classes with constructor DI (logger first param)
- {{ERROR_HANDLING_PATTERN}}
- Logging via `create_logger()` from `common.logging_utils`
- Exception logging: `logger.exception(f"...\n")`
- Type hints on all public functions
- Imports grouped: stdlib / third-party / local
```

### `.github/copilot-rules.json`
```json
{
  "rules": [
    {
      "pattern": "**/*.py",
      "instructions": "Follow .jagskill conventions."
    }
  ]
}
```

## Roo Code (Roo)

### `roo.json`
```json
{
  "skills": {
    "enabled": true,
    "paths": [".skills"]
  },
  "instructions": "Follow .jagskill for coding conventions. Use skills from .skills for workflows.",
}
```


## Ollama + Continue.dev

### `~/.continue/config.json`
```json
{
  "models": [
    {
      "title": "Ollama Local",
      "provider": "ollama",
      "model": "codellama:34b",
      "contextLength": 16384
    }
  ],
  "rules": [
    {
      "title": "Project Conventions",
      "content": "Follow the coding conventions in .jagskill at the project root."
    }
  ],
  "tabAutocompleteModel": {
    "title": "Ollama Starcoder",
    "provider": "ollama",
    "model": "starcoder2:15b"
  },
  "systemPrompt": "Follow the patterns in .jagskill strictly."
}
```

### `.continuerc.json`
```json
{
  "rules": [
    {
      "file": ".jagskill",
      "description": "Project coding conventions"
    }
  ],
  "skills": {
    "paths": [".skills"],
    "autoLoad": true
  }
}
```

## OpenAI Codex

Add project context when working with Codex CLI or the Codex app:

```markdown
# Project Context for Codex

This project uses the jagskill skills framework (.skills).

CONVENTIONS (from .jagskill):
- {{LANGUAGE}} {{VERSION}}, {{FRAMEWORK}}, {{DATABASE}}
- {{TEST_FRAMEWORK}} tests with parametrize
- Functions return (result, error) tuples (or whatever the project uses)
- Logging via create_logger(name, log_file)
- Exception blocks: logger.exception(f"...\n")
- Type hints required on all public functions

WORKFLOW SKILLS (in .skills):
- brainstorming.md → Design first
- test-driven-development.md → RED-GREEN-REFACTOR
- debugging.md → 4-phase root cause
- code-review.md → Review before merging
- verification.md → Evidence before claims
- parallel-agent-deployment.md → Parallel execution
- frontend-development.md → UI patterns
- ai-assistant-integration.md → This file

ARCHITECTURE:
- routes/ → API endpoints (thin)
- services/ → Business logic (constructor DI)
- core/ → Domain logic / orchestration
- common/ → Shared utilities
```

## OpenCode

### `.opencode/plugins/jagskill.md`
jagskills is installed as a plugin. Skills are loaded from `.skills`:
```json
{
  "plugin": ["jagan-jijo@git+https://github.com/jagan-jijo/jagskills.git"],
  "skills.paths": [".skills"]
}
```

## Cursor

### `.cursorrules`
```markdown
You are working on {{PROJECT_NAME}} — a {{DESCRIPTION}}.

CRITICAL RULES:
1. Follow .jagskill conventions exactly
2. Use the project's logging utility (from common.logging_utils or similar)
3. {{ERROR_HANDLING_RULE}}
4. Service classes take logger as first constructor param
5. Exception blocks use: logger.exception(f"...\n")
6. TDD: Write tests first, watch them fail, then implement
7. Verify claims with fresh command output (verification.md skill)
8. Check knowledgebase/ before implementing new patterns

WORKFLOW:
- New feature: brainstorming → design → TDD → verification → code review
- Bug fix: debugging (find root cause first) → TDD → verification
- Multi-task: parallel-agent-deployment
```

## Windsurf

### `.windsurfrules`
Same as `.cursorrules` above — follow `.jagskill` conventions, use skills from `.skills`.

## Summary: Files to Create Per Project

| File | Platform | Purpose |
|------|----------|---------|
| `.jagskill` | All | Master coding conventions (EDIT for each project) |
| `.github/copilot-instructions.md` | GitHub Copilot | Instructions for Copilot |
| `roo.json` | Roo Code | Skills config |
| `.roo/rules.md` | Roo Code | Additional rules |
| `.continuerc.json` | Continue.dev (Ollama) | Rules + skills config |
| `.cursorrules` | Cursor | Cursor instructions |
| `.windsurfrules` | Windsurf | Windsurf instructions |
| `.skills*.md` | All | Workflow skills |
| `AGENTS.md` | All | Agent instructions |
