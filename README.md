# Jagskill: AI Coding Skills Framework

A collection of pre-built skills that teach AI assistants (Copilot, Codex, opencode, Cursor, Windsurf) how to work on your Python projects the way you want.

Think of it as a **standardized workbench** for AI coding. Drop it in once, and every assistant follows the same disciplined patterns — no re-teaching needed.

---

## Why You'll Want This

| Problem | How This Helps |
|---------|----------------|
| AI assistants write inconsistent code | One framework — everyone follows the same conventions |
| Forget to write tests? | Skills automatically trigger TDD workflow |
| Bugs slip into production | Structured debugging and verification gates |
| Team grows but quality drops | New members pick up conventions instantly |
| Switching between assistants? | Same skills work across Copilot, opencode, Cursor, Windsurf |

**Bottom line:** Save time, reduce errors, and keep code consistent across your team and sessions.

---

## Quick Start — 3 Minutes

```bash
# 1. Clone and copy into your project
git clone https://github.com/jagan-jijo/jagskills.git /tmp/jagskills
cp -r /tmp/jagskills /skills
cp /tmp/jagskill .jagskill
rm -rf /tmp/jagskills

# 2. Customize once (.jagskill at project root)
# Edit to match your project:
#   - Directory structure
#   - Python version & framework
#   - Import style, naming, type hints
#   - Error handling & testing conventions
#   - Logging approach

# 3. Configure your AI assistant
# Pick your platform (Copilot, opencode, Cursor, Windsurf — see ai-assistant-integration.md)
# The setup takes ~5 minutes per assistant.

# 4. Start working
# Ask for a feature, bug fix, or refactor —
# assistants follow the workflow automatically.
```

---

## Built-In Workflows

The framework includes proven patterns for common scenarios:

| Scenario | Workflow Triggered |
|----------|-------------------|
| **New feature** | brainstorming → design → TDD (tests first) → implement → verify → code review |
| **Bug fix** | debugging (root cause) → regression test → fix → verify → code review |
| **Multiple features** | Parallel agents handle independent features simultaneously → code review → integration |

Each workflow is built into the skills — no need to remind your assistant each time.

---

## Skills at a Glance

| Skill | What It Does | When to Use |
|-------|-------------|-------------|
| **Brainstorming** | Refine ideas into designs | Before any creative work |
| **TDD** | Write failing tests first | Before implementation code |
| **Debugging** | Root cause investigation | Bugs, test failures, unexpected behavior |
| **Parallel Agents** | Handle 2+ independent tasks | When facing multiple features |
| **Verification** | Evidence-before-claims gate | Before claiming work is complete |
| **Code Review** | Structured peer review | After tasks, before merging |
| **Frontend Dev** | UI components and pages | Building frontend interfaces |
| **AI Integration** | Assistant configuration | Setting up AI assistants for a project |

*(see INDEX.md for all 29 skills)*

---

## Project Structure

After setup, your project looks like this:

```
your-project/
├── .jagskill           ← Your project's coding conventions (edit once)
├── skills/             ← This framework folder
│   ├── README.md
│   ├── INDEX.md
│   ├── jagskill        ← Master Python conventions
│   ├── api-design.md
│   ├── cli-development.md
│   ├── code-quality.md
│   ├── testing-strategy.md
│   ├── gsap-skill.md
│   ├── logging-skill.md
│   └── ... (all 29 skills)
├── .cursorrules        ← Cursor config (auto-generated)
├── .windsurfrules      ← Windsurf config (auto-generated)
├── .github/copilot-instructions.md  ← Copilot config
└── ... (your source code)
```

---

## What You Get

✅ **One-time setup, lifelong benefit** - Configure once, use across all sessions  
✅ **AI assistants that just work** - Follow conventions without being told  
✅ **Consistent code across team** - New members adopt patterns immediately  
✅ **Reduced bugs** - TDD and verification built into every task  
✅ **Switch assistants freely** - Same skills work across OpenCode, Codex CLI, Claude Code, Cursor, Windsurf
✅ **29 skills organized** - Cover Python, frontend, testing, quality, memory, agents, and more  

---

## Need Help?

- **Setup questions:** See `ai-assistant-integration.md` for platform-specific configs
- **Skill references:** Check `INDEX.md` for all 13 skill categories
- **Project conventions:** Edit `.jagskill` to match your codebase
- **New to the framework?** Start with `brainstorming.md` and `test-driven-development.md`

---

*Framework: https://github.com/jagan-jijo/jagskills.git*  
*License: MIT*
