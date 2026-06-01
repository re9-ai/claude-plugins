# Review — Pre-commit Code Review

Review staged or recent changes before committing.

## What to Check

1. **Correctness** — does the code satisfy the issue's acceptance criteria?
2. **Security** — SQL injection, XSS, auth bypass, secrets in code, OWASP Top 10
3. **Process** — does the commit message include `Refs #N` or `Closes #N`?
4. **Tests** — are there tests for the changed logic?
5. **Spec compliance** — if this is an API change, does it match the OpenAPI spec?

## Steps

1. Run `git diff --staged` (or `git diff HEAD~1` if already committed)
2. Read the associated issue if a number is available
3. Report findings: ✓ (OK), ⚠️ (warning), ✗ (must fix before merge)
4. Do not approve if there are ✗ items
