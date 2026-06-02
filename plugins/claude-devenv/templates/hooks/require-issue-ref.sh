#!/usr/bin/env bash
# Warns when a git commit command has no issue reference (Refs #N or Closes #N).
set -uo pipefail
input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command // ""' 2>/dev/null || echo "")
if ! echo "$command" | grep -q "git commit"; then exit 0; fi
if echo "$command" | grep -q "\-\-no\-edit\|Merge branch\|Merge pull"; then exit 0; fi
if echo "$command" | grep -qE "#[0-9]+"; then exit 0; fi
echo '{"decision":"block","reason":"Commit message missing issue reference. Add Refs #N (in-progress) or Closes #N (final). Create an issue first with /plan if none exists."}' >&2
exit 2
