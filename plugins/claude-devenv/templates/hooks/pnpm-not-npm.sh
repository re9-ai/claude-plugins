#!/usr/bin/env bash
# Blocks npm/yarn in directories that use pnpm (presence of pnpm-lock.yaml).
set -uo pipefail
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command // ""' 2>/dev/null || echo "")
if ! echo "$command" | grep -qE '^\s*(npm|yarn) '; then exit 0; fi
if echo "$command" | grep -qE '(^|\s)(npm|yarn) (install|add|remove|run|exec|dlx)'; then
  echo '{"decision":"block","reason":"This project uses pnpm. Use `pnpm install`, `pnpm add`, `pnpm exec`, etc. instead of npm/yarn."}' >&2
  exit 2
fi
exit 0
