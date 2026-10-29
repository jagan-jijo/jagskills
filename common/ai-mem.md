---
name: ai-mem
description: "Use before working in a repo with .memory/ project memory: prompt-agent and the master orchestrator check Obsidian-style notes, vector DB for prior context first, log every interaction to prompt_history.md, and use LSP or semantic feedback before planning or dispatching implementation work."
---
# Language Server Protocol (LSP) Setup for the coding assistants and IDEs

Prompt-agent and the master orchestrator should consume this context before implementation planning and before dispatching specialist agents.

Setup LSP servers for the tools to use diagnostics as feedbacks for the agents.

## Opencode setup
If using opencode use the built in LSP server functionalities, optimise the config to check the file extenstions againt all enabled LSP servers, start the appropriate LSP server if not already running.
Use this to help the agent find and fix issues by providing diagnostics from language servers. This is useful in some projects, but it is not always a net positive. 
When you see this as not helpfull, check the overall codebase and see how things work/implemented to make a system wide refactor, Making sure the project objectives are met. 
Document those commands in instruction files such as AGENTS.md or skills so the agent knows what to run. Enable LSP when your project benefits from additional language-server feedback.
Optimise this when the project uses significant memory, and slow down agent workflows.
You can enable and customize LSP servers through the lsp section in your opencode config.
To enable all built-in LSP servers, set lsp to true.
```opencode.json
{
  "$schema": "https://opencode.ai/config.json",
  "lsp": true
}
```
Use an object to keep built-ins enabled while configuring overrides or custom servers.
```opencode.json
{
  "$schema": "https://opencode.ai/config.json",
  "lsp": {}
}
```
Server entries need command unless they only disable a server.
Property	| Type	| Description
disabled	| boolean	| Set this to true to disable the LSP server
command	| string[]	| The command to start the LSP server
extensions	| string[]	| ile extensions this LSP server should handle
env	object	| Environment | variables to set when starting server
initialization	| object	| Initialization options to send to the LSP server

Refer https://opencode.ai/docs/lsp/ for more if needed.

Critically check LSP as the codebase and threads grow larger. Ask the user if they want to use multiple IDE and suggest Serena(https://oraios.github.io/serena/)
to operate faster, more efficiently and more reliably, especially in larger and more complex codebases.

## Codex, Claude, Antigravity and other tools - Or when using multiple IDEs or Clients
Use the docs and LSP support to find the inbuilt LSP servers and enable this to optimise development. If there is no support built in or if you see the support is weak, Implement Serena(https://oraios.github.io/serena/)
Serena provides essential semantic code retrieval, editing, refactoring and debugging tools that are akin to an IDE’s capabilities, operating at the symbol level and exploiting relational structure.
It integrates with any client/LLM via the model context protocol (MCP).
Serena’s agent-first tool design involves robust high-level abstractions, distinguishing it from approaches that rely on low-level concepts like line numbers or primitive search patterns.

Serena can extend the functionality of your existing AI client via the model context protocol (MCP). Most modern AI chat clients directly support MCP, including
> terminal-based clients like Claude Code, Codex, OpenCode, or Gemini-CLI,
> IDEs and IDE assistant plugins for VSCode, Cursor and JetBrains IDEs (Copilot, Junie, JetBrains AI Assistant, etc.),
> desktop and web clients like Claude Desktop, Codex App, or OpenWebUI.
To connect the Serena MCP server to your client, start the Serena MCP server yourself in HTTP mode and provide the client with the URL.

Find the full list of Serena’s tools : https://oraios.github.io/serena/01-about/035_tools.html


# Deterministic Grounding With SigMap

SigMap builds a deterministic, auditable signature-and-evidence map of the codebase — no embeddings, no LLM calls, byte-stable output, fully offline. Same repo in, same map out, every time. Use it as the cheap, verifiable first pass of context recovery; fall back to the vector DB for semantic or historical questions.

Repo: https://github.com/manojmallick/sigmap

Setup (once per project):

```bash
npx sigmap                      # generate the signature map into .context/
sigmap mcp install opencode     # optional live MCP access (also: claude, cursor, codex, gemini)
```

Commit the generated `.context/` plain-text files so every agent and CI run sees the same map.

## The Loop: Ask → Rank → Context → Validate → Judge → Learn

| Step | Command | Purpose |
|------|---------|---------|
| Ask | `sigmap ask "Where is auth handled?"` | ranked file list for the task |
| Rank | automatic | TF-IDF scores every file against the query |
| Context | writes compact signatures to the AI context file | grounded context instead of re-reading files |
| Validate | `sigmap validate --query "auth login token"` | confirm coverage before trusting scope |
| Judge | `sigmap judge --response out.txt --context .context/query-context.md` | score the answer's groundedness |
| Learn | `sigmap weights` | boost files that keep solving tasks |

Orchestrator rules:

- If `.context/` exists, prefer `sigmap ask` / `sigmap evidence "<task>"` over broad grepping during preflight; hand specialists the Evidence Pack instead of pasted files.
- Before accepting non-trivial AI claims, run `sigmap verify <file>` — it flags fabricated files, symbols, imports, and npm scripts. CI can gate on `--json` exit code.
- Use `sigmap doctor` when the map looks stale or MCP wiring fails.

## Setup Conversation Rules

When an assistant sets up memory or grounding in a project, it MUST:

1. Ask the user targeted questions about project goals, hot paths, and conventions before generating anything.
2. Generate the docs: `.context/` maps, `.memory/` notes, prompt history skeleton.
3. Show the user what was generated and ask them to review and correct it — their corrections become durable memory, never silent defaults.

## Self-Learning & Drift Checks

Memory is not write-once. It grows as development grows:

During work:

- Discovered a durable fact — decision, convention, gotcha, failed approach? Record it in `.memory/decisions|patterns|knowledge/` as soon as it is confirmed, not batched until session end.
- Team installed? `reporter` owns recording. Otherwise the acting specialist returns the fact to the orchestrator.

Drift checks:

- If code contradicts `.memory/`, `.jagskill`, `AGENTS.md`, or the `.context/` map, never silently trust either side. Surface the mismatch, ask the user which is current, clarify doubts, then update both sides.
- Structure changed (files moved, modules added or removed)? Update the `.jagskill` tree and affected docs, then regenerate the SigMap map (`npx sigmap` — deterministic, cheap).

Session close:

- Reconcile `.task/` state into `.memory/`.
- Log interactions to `prompt_history.md` (format above).
- List anything still assumed-but-unconfirmed so the next session can verify or discard it.


# AI Memory & Obsidian Integration

Persistent project memory across sessions via `.memory/` (Obsidian-style notes) + local Turso/libSQL vector DB. Prompt-agent should recover the relevant context first; the master orchestrator validates it before planning or dispatch. Specialists should re-check memory directly only when the plan asks for it or when their work depends on unresolved historical context.

## Absolute Priority Rule

Before prompt-agent and the master orchestrator inspect code or start planning, they MUST:

1. Check `.memory/` — review `decisions/`, `knowledge/`, `patterns/` for relevant context
2. Query the vector DB for similar memories, solutions, code patterns
3. Review `prompt_history.md` — avoid repeating failed approaches

Delegated agents should consume the orchestrator's recovered context by default instead of repeating the entire preflight unless the task explicitly needs it.

## Directory Structure

```text
.memory/
├── vector_db.sqlite      # Turso/libSQL vector database
├── decisions/            # Architectural decisions + rationale
├── knowledge/            # Domain-specific knowledge
├── patterns/             # Reusable solutions
├── agents/
└── interactions/
```

## Vector Database Schema

Local libSQL DB at `<project-root>/.memory/vector_db.sqlite`. Vector search runs directly in libSQL via DiskANN (`vector_top_k`); inserts update the index automatically — no manual re-indexing. Replace `{{EMBEDDING_DIMENSIONS}}` from the configured model and reject the schema if the token remains unresolved.

```sql
LOAD 'vector';

CREATE TABLE IF NOT EXISTS memories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    prompt_text TEXT NOT NULL,
    response_summary TEXT,
    embedding VECTOR({{EMBEDDING_DIMENSIONS}}),
    model_provider TEXT,
    model_name TEXT,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    session_id TEXT,
    tags TEXT,
    relevance_score DEFAULT 0.0
);

CREATE VIRTUAL INDEX IF NOT EXISTS mem_embedding_idx ON memories(embedding) USING diskann;

CREATE TABLE IF NOT EXISTS user_profiles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT UNIQUE,
    learning_patterns TEXT,
    preferred_approaches TEXT,
    historical_context TEXT,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

Search: `vector_top_k(embedding, k)` returns top-k nearest; add a radius argument for threshold-based results.

### Embedding models

Choose an embedding model per project. Record the configured provider, model identifier, dimensions, and local-or-remote constraint in project configuration rather than hardcoding a framework-wide choice.

### Provider requirements

Auto-capture and profile learning need a provider that returns structured/tool-call output (OpenAI function calling, Anthropic tool use). Without one: auto-capture is disabled, but manual logging and all core memory operations (add, search, list, query, delete) still work.

## Prompt History Audit Log

Every interaction MUST be logged to `<project-root>/prompt_history.md`:

```markdown
## [2024-01-15 10:30:12] Session: abc123 | Model: <provider>/<model>

**User Query:** "Implement user authentication"
**AI Response Summary:** Added JWT auth with refresh tokens
**Tokens:** 128 in / 256 out
**Memory Tags:** #auth #security #jwt
**Relevance Score:** 0.92
**Audit Notes:** User previously asked about the configured authentication protocol (2024-01-10)
```

Required per entry: exact query text, timestamp/session, provider + model name, token usage, response summary (what was actually done), embedding status, tags, relevance score.

## Pre-Work Check Hook

Run before any agent work:

```bash
#!/bin/bash
echo "=== AI Memory Pre-Work Check ==="
[ -d .memory/knowledge ] && echo "1. Knowledge base found" || echo "1. ! No knowledge base"
[ -d .context ] && echo "2. SigMap map found" || echo "2. (no .context/ — SigMap not set up; ask user if wanted)"
if [ -f .memory/vector_db.sqlite ]; then
  echo "3. Vector DB found"
else
  echo "3. ! No vector DB — initializing"; sqlite3 .memory/vector_db.sqlite < setup_vector_db.sql
fi
[ -f prompt_history.md ] && echo "4. Prompt history found" || { echo "4. ! Creating prompt_history.md"; echo "# Prompt History Audit Log" > prompt_history.md; }
```

Setup from scratch:

```bash
sqlite3 .memory/vector_db.sqlite < setup_vector_db.sql
echo "# Prompt History Audit Log" > prompt_history.md
mkdir -p .memory/{agents,decisions,patterns,knowledge,interactions}
ln -s ~/obsidian/vault .memory/vault-link   # optional Obsidian vault link
```

## Memory Extraction & Deduplication

```python
def extract_memories(query: str, limit: int = 5) -> list[dict]:
    similar = vector_db.search(embed_query(query), limit=limit)
    filtered = [m for m in similar if m.relevance > 0.7]
    return rank(deduplicate(filtered))[:limit]
```

Dedup rules: cosine similarity ≥ 0.85 = duplicate · temporal dedup keeps the most recent of similar memories · content-aware skip when same intent, different phrasing.

Multi-provider support: OpenAI, Anthropic, local (Llama/Mistral via Ollama).

## Privacy

All data stays local under `.memory/` — no automatic external upload, user controls what gets embedded, opt-out available for profile learning, encryption optional for sensitive memories.
