#!/usr/bin/env bash
# Blocks all direct pushes to main/master — force push and direct push alike.
set -uo pipefail
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command // ""' 2>/dev/null || echo "")
if ! echo "$command" | grep -q "git push"; then exit 0; fi
if echo "$command" | grep -qE "git push.*--force.*(main|master)|git push.*(main|master).*--force"; then
  echo '{"decision":"block","reason":"Force push to main/master is forbidden. Use a PR."}' >&2
  exit 2
fi
if echo "$command" | grep -qE "git push (origin )?(main|master)|git push.*:(main|master)"; then
  echo '{"decision":"block","reason":"Direct push to main/master is forbidden. Create a branch (feat/#N-slug or fix/#N-slug), open a PR, and merge via GitHub."}' >&2
  exit 2
fi
exit 0
