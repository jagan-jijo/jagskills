# AI Memory & Obsidian Integration

## Overview
This skill covers the integration of AI memory with Obsidian note-taking, enabling persistent memory across sessions and projects. It references the `opencode-meme` framework and provides guidance on maintaining project-specific obsidian memory under `.memory/` in the project folder. **This skill is automatically triggered whenever any AI agent works on the repository.**

## Core Requirements & Strict Rules

### 1. Absolute Priority Rule
**Before any AI agent looks at code or starts any work, it MUST:**
- Check the Obsidian memory under `.memory/` for relevant project context, decisions, and patterns
- Query the local Turso/libSQL vector database for similar memories, solutions, and code patterns
- Review `prompt_history.md` for audit trail and previous interactions

**This is the absolute first step** - agents must not inspect code or repositories until these memory checks are complete.

### 2. Turso/libSQL Vector Database Setup
Create a local TurSQL/libSQL database at `<project-root>/.memory/vector_db.sqlite` with:

```sql
-- Enable vector extension
LOAD 'vector';

-- Create tables for persistent project memories
CREATE TABLE IF NOT EXISTS memories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    prompt_text TEXT NOT NULL,
    response_summary TEXT,
    embedding VECTOR(768),
    model_provider TEXT,  -- 'openai', 'anthropic', or local
    model_name TEXT,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    user_profile_id TEXT,
    session_id TEXT,
    tags TEXT,
    relevance_score DEFAULT 0.0
);

-- Vector index is automatically maintained - inserts update the DiskANN index
-- DiskANN provides approximate nearest neighbor search for fast similarity
CREATE VIRTUAL INDEX IF NOT EXISTS mem_embedding_idx ON memories(embedding) USING diskann;

-- Search function using libSQL's vector_top_k for approximate nearest neighbors
-- vector_top_k(embedding, k) returns top-k most similar memories
-- vector_top_k(embedding, k, radius) returns memories within similarity radius
```

**Key Properties:**
- Vector embeddings are stored and searched **directly in Turso/libSQL**
- **Inserts automatically update the vector index** - no manual re-indexing needed
- Vector search uses **libSQL's DiskANN index** via `vector_top_k` function
- DiskANN provides **approximate nearest neighbors** for fast similarity search
- Default search: `vector_top_k(embedding, k)` returns top-k most similar memories
- Can specify radius: `vector_top_k(embedding, k, radius)` for threshold-based results
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT UNIQUE,
    learning_patterns TEXT,
    preferred_approaches TEXT,
    historical_context TEXT,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS prompt_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_query TEXT NOT NULL,
    ai_response TEXT,
    model_provider TEXT,
    model_name TEXT,
    tokens_used INTEGER,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    session_id TEXT,
    task_context TEXT,
    success boolean DEFAULT NULL
);
```

### 3. Consciousness: 12+ Local Embedding Models
Support for multiple local embedding models (selectable per project):

```python
EMBEDDING_MODELS = [
    "all-minilm:336m",        # Fast, good general purpose
    "mxbai-embed-large",      # High quality
    "nomic-embed-text",       # Balanced performance
    "bge-small-en",           # Small & efficient
    "bge-large-en-v1.5",      # High quality large
    "gte-small",              # General purpose
    "gte-large",              # High quality large
    "sbert-all-MiniLM-L6",    # SBERT variant
    "paraphrase-multilingual", # Multi-language support
    "qwen-embedding",         # Qwen model
    "snowflake-arctic-embed" # Arctic embeddings
]
```

### 4. Automatic User Profile Learning
System automatically learns from interactions:

```python
def learn_user_profile(interaction_data):
    """Automatically learn user preferences and patterns."""
    profile = query_memory("user_profile")
    if not profile:
        profile = {
            "preferred_styles": [],
            "avoid_patterns": [],
            "favorite_libraries": [],
            "common_tasks": []
        }
    
    # Update based on new interaction
    # ... learning logic
    
    save_profile(profile)
```

### 6. Auto-Capture & Provider Requirements
**Auto-capture and user profile learning require an AI provider that can return structured/tool-call output.**

- Providers must support tool calls or structured output (OpenAI function calling, Anthropic tool use)
- If provider does not support structured output, auto-capture is disabled but manual logging still works
- Memory search/add/list operations **still work without auto-capture provider configuration**
- All core memory functions available: add, search, list, query, delete
- User profile learning can be done manually or via separate training pipeline

```python
def capture_with_provider(user_query, ai_response, model_info):
    """Capture interaction - requires structured output provider."""
    if model_info["supports_tool_calls"]:
        # Auto-extract memories, update profiles, generate embeddings
        return auto_capture(user_query, ai_response, model_info)
    else:
        # Manual capture - log to prompt_history.md only, no auto-learning
        manual_log(user_query, ai_response, model_info)
        return {"auto_capture": False, "manual": True}
```

### 7. Upgrading from Legacy SQLite Shards
If migrating from older SQLite-based memory system:

```bash
# 1. Export legacy SQLite data
sqlite3 legacy_memory.db ".dump" > legacy_dump.sql

# 2. Convert SQLite embeddings to libSQL format
python3 convert_sqlite_to_libsql.py legacy_memory.db .memory/vector_db.sqlite

# 3. Migrate DiskANN index
# Old SQLite: manually managed FTS/index
# New libSQL: automatic DiskANN - just re-insert all records
sqlite3 .memory/vector_db.sqlite "SELECT * FROM memories;" | while read line; do
    # libSQL auto-updates DiskANN index on insert
    echo "Migrated: $line"
done

# 4. Update prompt_history.md format if needed
# 5. Verify vector search works
python3 -c "
from libsql import VectorDB
db = VectorDB('.memory/vector_db.sqlite')
results = db.search(query_embedding, k=5)
print(f'Migration successful - found {len(results)} memories')
"
```

**Migration Checklist:**
- [ ] Export all memories from legacy SQLite
- [ ] Convert embedding format if different
- [ ] Re-insert into libSQL (index auto-updates)
- [ ] Migrate user_profiles table
- [ ] Update prompt_history.md to new format
- [ ] Test vector search returns results
- [ ] Update any custom indexing code (disabled - libSQL handles it)
```
Every prompt and response creates a timeline entry:

```
# Prompt History Timeline

## 2024-01-15 10:30 - Session: session-abc123
**Query:** "Implement user authentication"
**Model:** OpenAI gpt-4o
**Response:** Added JWT auth with refresh tokens
**Embedding:** [vector values]
**Tags:** #auth #security #jwt

## 2024-01-14 14:20 - Session: session-abc123  
**Query:** "Fix database connection leak"
**Model:** Anthropic claude-3
**Response:** Closed session handles properly
**Embedding:** [vector values]
**Tags:** #database #connection-leak
```

### 6. Full-Featured Web UI
Local web interface at `http://localhost:8080/.memory/ui` providing:
- Vector search interface
- Prompt history viewer
- Memory browser and search
- User profile management
- Embedding model selector
- Deduplication dashboard
- Privacy settings

### 7. Intelligent Prompt-Based Memory Extraction
```python
def extract_memories(query: str, limit: int = 5) -> list[dict]:
    """Intelligently extract relevant memories based on query."""
    # 1. Embed the query
    query_embedding = embed_query(query)
    
    # 2. Search vector DB for similar memories
    similar = vector_db.search(query_embedding, limit=limit)
    
    # 3. Filter by relevance and recency
    filtered = [m for m in similar if m.relevance > 0.7]
    
    # 4. Deduplicate similar memories
    deduped = deduplicate_memories(filtered)
    
    # 5. Rank by relevance + recency + user_profile_match
    ranked = rank_memories(deduped)
    
    return ranked[:limit]
```

### 8. Multi-Provider AI Support
- **OpenAI:** gpt-4o, gpt-4, gpt-3.5-turbo
- **Anthropic:** claude-3-opus, claude-3-sonnet, claude-3-haiku
- **Local:** Llama 3, Mistral, Nemotron, etc. via Ollama

### 9. Smart Deduplication
- Cosine similarity threshold: 0.85+ considered duplicate
- Temporal dedup: keep most recent of similar memories
- Content-aware: skip if same intent, different phrasing

### 10. Built-in Privacy Protection
- All data stored locally in `.memory/` directory
- No automatic upload to external services
- User controls what gets embedded and stored
- Option to opt-out of user profile learning
- Encryption option for sensitive memories

---

## prompt_history.md - Required Logging File

### Location
`<project-root>/prompt_history.md`

### Format
Every user message to AI models AND every AI response MUST be logged:

```
# Prompt History Audit Log

## [2024-01-15 10:30:12] Session: session-abc123 | Model: openai/gpt-4o

**User Query:** "Implement user authentication with JWT tokens"
**Query Data:** 
- Length: 45 characters
- Hashtags: #auth #security
- Urgency: normal
- Complexity: medium

**AI Model Response (detailed):**
- Tokens used: 128 input, 256 output
- Model parameters: temperature=0.7, max_tokens=500
- Response time: 1.2s
- Key actions taken:
  1. Analyzed existing auth system
  2. Generated JWT implementation
  3. Created refresh token mechanism
  4. Added security headers
  5. Tested token validation

**Embedding Generated:** true (stored in vector DB)
**Memory Tags:** #auth #security #jwt #implementation
**Relevance Score:** 0.92

**Audit Notes:** 
- Pattern recognized: authentication implementation
- User previously asked about OAuth2 (2024-01-10)
- Stored for future reference and deduplication
```

### Strict Logging Requirements

**Mandatory for EVERY AI interaction:**

1. **User Query** - Exact prompt text sent
2. **Query Metadata** - Time, session ID, context tags
3. **Model Provider** - openai, anthropic, local, etc.
4. **Model Name** - Specific model identifier
5. **Token Usage** - Input and output token counts
6. **Response Summary** - What the AI actually did
7. **Actions Taken** - Detailed breakdown of AI operations
8. **Embedding Status** - Whether embedding was generated
9. **Memory Tags** - Categories for vector DB search
10. **Relevance Score** - AI-generated relevance metric
11. **Audit Notes** - Manual or system notes for review

### Logging Enforcement
```python
def log_interaction(user_query, ai_response, model_info):
    """Strict logging - must be called for every interaction."""
    log_entry = {
        "timestamp": datetime.utcnow().isoformat(),
        "user_query": user_query,
        "ai_response": ai_response,
        "model_provider": model_info["provider"],
        "model_name": model_info["name"],
        "tokens": model_info["tokens"],
        "embedding_generated": False,  # Set after embedding
        "tags": extract_tags(user_query),
        "relevance": 0.0
    }
    
    # Write to prompt_history.md
    with open("prompt_history.md", "a") as f:
        f.write(format_log_entry(log_entry) + "\n\n")
    
    # Also update vector DB
    embedding = embed_query(user_query)
    vector_db.insert(log_entry, embedding)
    log_entry["embedding_generated"] = True
    
    return log_entry
```

---

## Memory Check Protocol - Absolute Rule

### Before Any Code Inspection

**STRICT ORDER OF OPERATION:**

1. **Check Obsidian Memory** (`<project-root>/.memory/`)
   - Review `decisions/` for relevant architectural decisions
   - Check `knowledge/` for domain-specific knowledge
   - Review `patterns/` for reusable solutions

2. **Query Vector Database** (Turso/libSQL)
   - Search for similar embeddings
   - Retrieve relevant memories and solutions
   - Check user profile learning

3. **Review prompt_history.md**
   - Check recent interactions
   - Avoid repeating failed approaches
   - Learn from previous successful patterns

4. **ONLY THEN** inspect code or repository structure

### Implementation - Pre-Work Hook

Create a pre-work hook that agents must run:

```bash
#!/bin/bash
# pre_work_check.sh - MUST run before any AI agent work

echo "=== AI Memory Pre-Work Check ==="

# 1. Check Obsidian memory
echo "1. Checking .memory/ obsidian directory..."
if [ -d .memory/knowledge ]; then
    echo "   ✓ Knowledge base found"
    # Load relevant knowledge
    grep -r "relevant-pattern" .memory/knowledge/ | head -5
else
    echo "   ! No knowledge base initialized"
fi

# 2. Query vector database
echo "2. Querying vector database..."
if [ -f .memory/vector_db.sqlite ]; then
    echo "   ✓ Vector DB found"
    # Quick search for similar patterns
    sqlite3 .memory/vector_db.sqlite \
        "SELECT prompt_text, relevance_score FROM memories 
         WHERE relevance_score > 0.7 
         ORDER BY timestamp DESC LIMIT 5;"
else
    echo "   ! No vector database, initializing..."
    # Initialize vector DB
    init_vector_db
fi

# 3. Review prompt history
echo "3. Reviewing prompt_history.md..."
if [ -f prompt_history.md ]; then
    echo "   ✓ Prompt history found"
    LAST_QUERY=$(tail -1 prompt_history.md | grep -o 'User Query:.*' || echo "none")
    echo "   Last user query: $LAST_QUERY"
else
    echo "   ! No prompt history, creating..."
    touch prompt_history.md
fi

echo ""
echo "=== All checks complete. May proceed with code inspection. ==="
```

### Violation Consequences
If an AI agent bypasses these memory checks:
1. Log the violation in `prompt_history.md` under "violations" section
2. Flag the agent session for review
3. Reduce trust score for future interactions
4. Consider requiring explicit override approval

### Quick Start - Memory Check Setup

```bash
# 1. Initialize the vector database
sqlite3 .memory/vector_db.sqlite < setup_vector_db.sql

# 2. Create prompt_history.md
echo "# Prompt History Audit Log" > prompt_history.md

# 3. Create .memory/ structure
mkdir -p .memory/agents .memory/decisions .memory/patterns .memory/knowledge .memory/interactions

# 4. Link Obsidian vault
ln -s ~/obsidian/vault .memory/vault-link

# 5. Add to agent startup (required)
# This check MUST run before any agent work
bash /opt/program_core/python/program/.skills/common/ai-mem.md pre_work_check.sh

# 6. Verify setup
echo "Setup complete. Memory checks enforced."
```

## opencode-meme References

### Memory-Related Memes
- `opencode-meme:vector-db-init` - Initialize Turso/libSQL vector database
- `opencode-meme:prompt-history-log` - Log every AI interaction
- `opencode-meme:obsidian-first` - Check Obsidian before code
- `opencode-meme:memory-before-code` - Absolute priority rule
- `opencode-meme:user-learning` - Automatic profile learning
- `opencode-meme:dedup-smart` - Intelligent deduplication
- `opencode-meme:privacy-first` - Built-in privacy protection

### Usage
```markdown
# Meme: opencode-meme:memory-before-code
Tags: #ai-memory #obsidian #vector-db #privacy
Summary: Absolute rule - check memory before code
Context: Every AI agent work session
Implementation: Run pre_work_check.sh before any code inspection
Related: opencode-meme:prompt-history-log, opencode-meme:vector-db-init
```