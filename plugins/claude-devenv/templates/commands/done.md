# Done — Complete and Close a GitHub Issue

Finalize work on a GitHub Issue: verify the implementation, make the closing commit, close the issue.

The user provides an issue number (e.g. `/done 12`).

## Steps

1. Read the issue: `gh issue view <N> --repo {{ORG}}/{{REPO}}`
2. Verify every acceptance criterion is satisfied
3. Confirm tests pass
4. Ensure the final commit includes `Closes #<N>`
5. Close the issue:
   ```
   gh issue close <N> --repo {{ORG}}/{{REPO}} --comment "Implemented in <commit>."
   ```
6. Remove the `in-progress` label if present
