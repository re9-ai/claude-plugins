# Deploy Check — Pre-deployment Readiness Checklist

Verify a service is ready to deploy before promoting to the next environment.

The user provides a service name and target environment (e.g. `/deploy-check api-service staging`).

## Checks

1. **Tests pass** — confirm CI is green on the branch/tag being deployed
2. **No open P0 issues** — `gh issue list --label "priority:critical" --state open`
3. **Database migrations** — are there pending migrations? Are they backwards-compatible?
4. **Environment variables** — are all required vars set in the target environment?
5. **Rollback plan** — what's the rollback procedure if this deploy fails?
6. **Dependencies** — does this deploy require other services to deploy first?

## Output

Checklist format — ✓ or ✗ per item, with specific remediation for each ✗.
Do not approve deployment if any ✗ items are unresolved.
