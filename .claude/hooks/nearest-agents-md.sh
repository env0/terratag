#!/usr/bin/env bash
# .claude/hooks/nearest-agents-md.sh — PreToolUse hook for Edit|Write.
# Injects the nearest nested AGENTS.md once per session when the agent creates a new file.
# Existing files were read first, which already loaded their nested CLAUDE.md; the root one loads at startup.
input=$(cat)
path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
[ -z "$path" ] && exit 0
[ -e "$path" ] && exit 0
root=$(cd "$(printf '%s' "$input" | jq -r '.cwd // "."')" && pwd)
dir=$(dirname "$path")
while [ "$dir" != "$root" ] && [ "$dir" != "/" ] && [ "$dir" != "." ]; do
  if [ -f "$dir/AGENTS.md" ]; then
    marker="${TMPDIR:-/tmp}/agents-md-seen-${CLAUDE_SESSION_ID:-nosession}-$(printf '%s' "$dir" | shasum | cut -c1-12)"
    [ -f "$marker" ] && exit 0
    touch "$marker"
    jq -n --rawfile c "$dir/AGENTS.md" --arg d "$dir" \
      '{hookSpecificOutput:{hookEventName:"PreToolUse",additionalContext:("Instructions covering \($d):\n\n" + $c)}}'
    exit 0
  fi
  dir=$(dirname "$dir")
done
