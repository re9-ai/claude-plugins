#!/usr/bin/env bash
# Blocks direct python/python3/pip invocations; enforces uv run / uv add.
set -uo pipefail
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command // ""' 2>/dev/null || echo "")
if echo "$command" | grep -qE '^\s*(python3?|pip3?) '; then
  echo '{"decision":"block","reason":"Use `uv run` instead of python/python3, and `uv add` instead of pip. See global CLAUDE.md for the full uv reference."}' >&2
  exit 2
fi
exit 0
