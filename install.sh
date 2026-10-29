#!/usr/bin/env bash
# install.sh — Install jagskills prompt-agent/humanize/ai-check skills to agent directories
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
COMMON_DIR="$REPO_ROOT/common"

usage() {
  echo "Usage: $0 [claude|codex|chatgpt|all]"
  echo "  all      Install to all three agent skill directories"
  echo "  claude   Install to Claude Code / Desktop skills dir"
  echo "  codex    Install to Codex CLI skills dir"
  echo "  chatgpt  Install to ChatGPT Custom Instructions dir"
  exit 1
}

# Determine target directories based on OS and agent
CLAUDE_SKILLS_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
CODEX_SKILLS_DIR="${CODEX_SKILLS_DIR:-$HOME/.codex/skills}"
CHATGPT_SKILLS_DIR="${CHATGPT_SKILLS_DIR:-$HOME/.config/chatgpt/skills}"

# Normalize paths - ensure they exist or create them
ensure_dir() {
  local d="$1"
  if [ ! -d "$d" ]; then
    mkdir -p "$d"
    echo "Created: $d"
  fi
}

ensure_dir "$CLAUDE_SKILLS_DIR"
ensure_dir "$CODEX_SKILLS_DIR"
ensure_dir "$CHATGPT_SKILLS_DIR"

case "${1:-all}" in
  claude)
    # Claude Code / Desktop: copy the first-pass prompt skill and writing skills
    cp "$COMMON_DIR/prompt-agent.md" "$CLAUDE_SKILLS_DIR/prompt-agent.md"
    cp "$COMMON_DIR/humanise.md" "$CLAUDE_SKILLS_DIR/humanise.md"
    cp "$COMMON_DIR/ai-check.md" "$CLAUDE_SKILLS_DIR/ai-check.md"
    echo "✅ Installed prompt-agent + humanize + ai-check to Claude Code skills dir: $CLAUDE_SKILLS_DIR"
    ;;
  codex)
    # Codex CLI: copy the first-pass prompt skill and writing skills
    cp "$COMMON_DIR/prompt-agent.md" "$CODEX_SKILLS_DIR/prompt-agent.md"
    cp "$COMMON_DIR/humanise.md" "$CODEX_SKILLS_DIR/humanise.md"
    cp "$COMMON_DIR/ai-check.md" "$CODEX_SKILLS_DIR/ai-check.md"
    echo "✅ Installed prompt-agent + humanize + ai-check to Codex CLI skills dir: $CODEX_SKILLS_DIR"
    ;;
  chatgpt)
    # ChatGPT: copy the first-pass prompt skill and writing skills
    cp "$COMMON_DIR/prompt-agent.md" "$CHATGPT_SKILLS_DIR/prompt-agent.md"
    cp "$COMMON_DIR/humanise.md" "$CHATGPT_SKILLS_DIR/humanize_skill.md"
    cp "$COMMON_DIR/ai-check.md" "$CHATGPT_SKILLS_DIR/ai_check_skill.md"
    echo "✅ Installed prompt-agent + humanize + ai-check to ChatGPT skills dir: $CHATGPT_SKILLS_DIR"
    ;;
  all)
    # Install to all three
    "$0" claude
    "$0" codex
    "$0" chatgpt
    echo "✅ Installed to all three agent directories"
    ;;
  *)
    usage
    ;;
esac

echo ""
echo "Installed files:"
ls -la "$CLAUDE_SKILLS_DIR"/prompt-agent.md "$CLAUDE_SKILLS_DIR"/humanise.md "$CLAUDE_SKILLS_DIR"/ai-check.md 2>/dev/null || echo "  (Claude dir check)"
ls -la "$CODEX_SKILLS_DIR"/prompt-agent.md "$CODEX_SKILLS_DIR"/humanise.md "$CODEX_SKILLS_DIR"/ai-check.md 2>/dev/null || echo "  (Codex dir check)"
ls -la "$CHATGPT_SKILLS_DIR"/prompt-agent.md "$CHATGPT_SKILLS_DIR"/humanize_skill.md "$CHATGPT_SKILLS_DIR"/ai_check_skill.md 2>/dev/null || echo "  (ChatGPT dir check)"
