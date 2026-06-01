#!/usr/bin/env bash
# Blocks force-push to main; warns on direct push to main.
set -uo pipefail
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command // ""' 2>/dev/null || echo "")
if ! echo "$command" | grep -q "git push"; then exit 0; fi
if echo "$command" | grep -qE "git push.*--force.*(main|master)|git push.*(main|master).*--force"; then
  echo '{"decision":"block","reason":"Force push to main/master is forbidden. Use a PR."}' >&2
  exit 2
fi
if echo "$command" | grep -qE "git push (origin )?(main|master)|git push.*:(main|master)"; then
  echo '{"decision":"warn","reason":"Pushing directly to main/master bypasses PR review. Use a feature branch and PR instead."}' >&2
fi
exit 0
