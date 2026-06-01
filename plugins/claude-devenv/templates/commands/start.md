# Start — Begin Work on a GitHub Issue

Mark an issue in-progress and set up implementation context.

The user provides an issue number (e.g. `/start 12`).

## Steps

1. Fetch the issue:
   ```
   gh issue view <N> --repo {{ORG}}/{{REPO}}
   ```

2. Label as in-progress:
   ```
   gh issue edit <N> --repo {{ORG}}/{{REPO}} --add-label "in-progress"
   ```

3. Print a short implementation plan:
   - What needs to be done (from ACs)
   - Which files/services will be touched
   - Which agent should handle it
   - Commit structure

4. Remind about commit convention:
   > All commits for this issue: `Refs #<N>` (intermediate) or `Closes #<N>` (final).

5. Delegate to the right specialist immediately if the work is clear.
