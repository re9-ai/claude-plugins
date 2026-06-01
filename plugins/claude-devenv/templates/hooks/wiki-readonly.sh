#!/usr/bin/env bash
# Blocks writes to a protected read-only directory.
# Duplicate this file and change PROTECTED_PATH for each protected directory.
set -uo pipefail

# CUSTOMIZE: set the path(s) this hook protects
PROTECTED_PATH="wiki/"

input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // .tool_input.path // ""' 2>/dev/null || echo "")
if [[ -z "$file_path" ]]; then exit 0; fi

if echo "$file_path" | grep -q "$PROTECTED_PATH"; then
  echo "{\"decision\":\"block\",\"reason\":\"${PROTECTED_PATH} is read-only. Do not write to protected directories.\"}" >&2
  exit 2
fi
exit 0
