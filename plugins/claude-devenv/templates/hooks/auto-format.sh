#!/usr/bin/env bash
# Auto-formats files after Write/Edit based on file extension.
# Adapt the case statement to your project's active languages.
set -uo pipefail
input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // ""' 2>/dev/null || echo "")
if [[ -z "$file_path" || ! -f "$file_path" ]]; then exit 0; fi
ext="${file_path##*.}"
case "$ext" in
  py)
    dir="$file_path"
    while [[ "$dir" != "/" ]]; do
      dir=$(dirname "$dir")
      if [[ -f "$dir/pyproject.toml" ]]; then
        (cd "$dir" && uv run ruff format "$file_path" 2>/dev/null) || true
        break
      fi
    done ;;
  go)
    gofmt -w "$file_path" 2>/dev/null || true ;;
  ts|tsx|js|jsx)
    dir=$(dirname "$file_path")
    pkg_dir="$dir"
    while [[ "$pkg_dir" != "/" ]]; do
      if [[ -f "$pkg_dir/package.json" ]]; then
        (cd "$pkg_dir" && pnpm exec prettier --write "$file_path" 2>/dev/null) || true
        break
      fi
      pkg_dir=$(dirname "$pkg_dir")
    done ;;
esac
exit 0
