# Standup — Daily Development Status Report

Generate a standup: what was done, what's in progress, what's blocked.

## Steps

1. `git log --oneline --since="yesterday" --all` — recent commits
2. `gh issue list --state open --label "in-progress" --repo {{ORG}}/{{REPO}}` — in progress
3. `gh pr list --repo {{ORG}}/{{REPO}}` — open PRs
4. Look for issues with no commits in 3+ days — potential blockers

## Output Format

**Done:** [bullet list of commits/merges since yesterday]
**In Progress:** [open issues with in-progress label]
**Blocked:** [issues with no recent activity or explicit blocker label]
**PRs Waiting:** [open PRs in review]
