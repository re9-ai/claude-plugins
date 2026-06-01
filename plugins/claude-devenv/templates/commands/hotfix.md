# Hotfix — Create and Deploy an Emergency Fix

Create a hotfix branch from main, implement the fix, and fast-track to production.

The user describes the production issue.

## Steps

1. Create a hotfix branch: `git checkout -b hotfix/<slug> origin/main`

2. Create a GitHub Issue labeled `priority:critical`:
   ```
   gh issue create --title "[HOTFIX] <description>" \
     --label "bug,priority:critical" --repo {{ORG}}/{{REPO}}
   ```

3. Implement the minimum fix. No refactoring — scope is strictly the reported issue.

4. Commit: `git commit -m "fix(component): <description>\n\nCloses #<N>"`

5. Push and open a PR: `gh pr create --title "hotfix: <description>" --label "priority:critical"`

6. After merge, tag the release: `git tag -a v<X.Y.Z> -m "hotfix: <description>"`

7. Report: issue number, branch, PR link, deploy steps.
