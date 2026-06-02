#!/usr/bin/env bash
# Warns when writing handler/service implementation files without a corresponding spec.
# Only fires when writing files that match implementation path patterns.
# CUSTOMIZE: adjust IMPL_PATTERN and SPEC_DIR for your project layout.
set -uo pipefail

IMPL_PATTERN="internal/api/|handlers/|routes/"
SPEC_DIR="specs/"

input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // ""' 2>/dev/null || echo "")
if [[ -z "$file_path" ]]; then exit 0; fi

# Only check implementation files (not generated ones)
if ! echo "$file_path" | grep -qE "$IMPL_PATTERN"; then exit 0; fi
if echo "$file_path" | grep -qE "\.gen\.|_gen\."; then exit 0; fi

# Check if a spec exists for this service
service=$(echo "$file_path" | grep -oE '[^/]+' | head -3 | tail -1)
if [[ -d "${SPEC_DIR}" ]] && ! find "${SPEC_DIR}" -name "*.yaml" -o -name "*.yml" 2>/dev/null | grep -q "$service"; then
  echo '{"decision":"warn","reason":"Writing implementation without a spec. Run /spec first to define the API contract."}' >&2
fi
exit 0
