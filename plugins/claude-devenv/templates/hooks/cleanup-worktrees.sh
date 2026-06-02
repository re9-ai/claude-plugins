#!/usr/bin/env bash
# Removes parallel worktrees whose branches have been merged into main.
# Registered on the Stop event — runs automatically when Claude finishes a session.
# Safe to run manually at any time.

set -euo pipefail

REPO_ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
WORKTREES_DIR="$(dirname "$REPO_ROOT")/parallel-work-trees"

[[ -d "$WORKTREES_DIR" ]] || exit 0

cd "$REPO_ROOT"

git fetch --quiet origin main 2>/dev/null || true
git worktree prune 2>/dev/null || true

removed=0

while IFS= read -r line; do
  [[ "$line" == worktree* ]] || continue
  wt_path="${line#worktree }"

  # Only manage worktrees inside our parallel-work-trees directory
  [[ "$wt_path" == "$WORKTREES_DIR"* ]] || continue

  branch=$(git -C "$wt_path" rev-parse --abbrev-ref HEAD 2>/dev/null || true)
  [[ -z "$branch" || "$branch" == "HEAD" ]] && branch=""

  should_remove=false

  if [[ -z "$branch" ]]; then
    should_remove=true
  elif git merge-base --is-ancestor "origin/$branch" origin/main 2>/dev/null; then
    # Remote tip is fully in main (clean merge or fast-forward)
    should_remove=true
  elif git log --merges --format="%s" origin/main | grep -qF "$branch"; then
    # Merge commit exists on main referencing this branch (handles post-merge pushes)
    should_remove=true
  fi

  if $should_remove; then
    echo "cleanup-worktrees: removing $wt_path${branch:+ (branch: $branch)}"
    git worktree remove --force "$wt_path" 2>/dev/null || rm -rf "$wt_path"
    (( removed++ )) || true
  fi
done < <(git worktree list --porcelain)

[[ $removed -gt 0 ]] && echo "cleanup-worktrees: removed $removed worktree(s)" || true
