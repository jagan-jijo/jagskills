---
name: ai-mem
description: "Use before working in a repo with .memory/ project memory: check Obsidian-style notes and vector DB for prior context first, log every interaction to prompt_history.md, dedup rules, privacy. Auto-triggers for any agent work on the repository."
---

# AI Memory & Obsidian Integration

Persistent project memory across sessions via `.memory/` (Obsidian-style notes) + local Turso/libSQL vector DB. **Automatically triggered whenever any AI agent works on the repository.**

## Absolute Priority Rule

Before any AI agent inspects code or starts work, it MUST:

1. Check `.memory/` — review `decisions/`, `knowledge/`, `patterns/` for relevant context
2. Query the vector DB for similar memories, solutions, code patterns
3. Review `prompt_history.md` — avoid repeating failed approaches

Only then inspect code or repository structure.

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

Local libSQL DB at `<project-root>/.memory/vector_db.sqlite`. Vector search runs directly in libSQL via DiskANN (`vector_top_k`); inserts update the index automatically — no manual re-indexing.

```sql
LOAD 'vector';

CREATE TABLE IF NOT EXISTS memories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    prompt_text TEXT NOT NULL,
    response_summary TEXT,
    embedding VECTOR(768),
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

Selectable per project, all local: `all-minilm:336m`, `mxbai-embed-large`, `nomic-embed-text`, `bge-small-en`, `bge-large-en-v1.5`, `gte-small`, `gte-large`, `qwen-embedding`, `snowflake-arctic-embed`.

### Provider requirements

Auto-capture and profile learning need a provider that returns structured/tool-call output (OpenAI function calling, Anthropic tool use). Without one: auto-capture is disabled, but manual logging and all core memory operations (add, search, list, query, delete) still work.

## Prompt History Audit Log

Every interaction MUST be logged to `<project-root>/prompt_history.md`:

```markdown
## [2024-01-15 10:30:12] Session: abc123 | Model: openai/gpt-4o

**User Query:** "Implement user authentication"
**AI Response Summary:** Added JWT auth with refresh tokens
**Tokens:** 128 in / 256 out
**Memory Tags:** #auth #security #jwt
**Relevance Score:** 0.92
**Audit Notes:** User previously asked about OAuth2 (2024-01-10)
```

Required per entry: exact query text, timestamp/session, provider + model name, token usage, response summary (what was actually done), embedding status, tags, relevance score.

## Pre-Work Check Hook

Run before any agent work:

```bash
#!/bin/bash
echo "=== AI Memory Pre-Work Check ==="
[ -d .memory/knowledge ] && echo "1. Knowledge base found" || echo "1. ! No knowledge base"
if [ -f .memory/vector_db.sqlite ]; then
  echo "2. Vector DB found"
else
  echo "2. ! No vector DB — initializing"; sqlite3 .memory/vector_db.sqlite < setup_vector_db.sql
fi
[ -f prompt_history.md ] && echo "3. Prompt history found" || { echo "3. ! Creating prompt_history.md"; echo "# Prompt History Audit Log" > prompt_history.md; }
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
