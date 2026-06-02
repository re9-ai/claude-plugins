# Debt Sweep — Audit MANUAL INTERVENTION Blocks

Greps all IaC files for `# MANUAL INTERVENTION` blocks, cross-references each with
its GitHub Issue, flags overdue entries, and appends findings to
`docs/infra/manual-resources.md`.

Run weekly. Feeds the IaC audit artifact so all agents always have current context.

---

## Step 1 — Find all MANUAL INTERVENTION blocks

```bash
grep -rn "# MANUAL INTERVENTION" <INFRA_REPO>/ --include="*.tf" -A 6
```

For each block, parse:
- **Date and issue number** — `# MANUAL INTERVENTION — YYYY-MM-DD — Issue #N`
- **What was done** — `# What was done:` line
- **Why** — `# Why IaC was not used:` line
- **Follow-up command** — `# terraform import ...` line
- **File path and line number**

---

## Step 2 — Cross-reference with GitHub Issues

For each block that has an issue reference:

```bash
gh issue view <N> --repo {{ORG}}/{{REPO}} \
  --json number,state,title,labels,closedAt
```

Classify:

| Status | Condition |
|---|---|
| ✓ Resolved | Issue closed AND `terraform import`/`apply` commit exists after block date |
| ⚠️ Open — on track | Issue open, age < 30 days |
| ✗ Overdue | Issue open, age ≥ 30 days |
| ✗ No issue | Block has no issue reference |
| ✗ Closed without codification | Issue closed but no import/apply commit found |

---

## Step 3 — Create issues for untracked blocks

For blocks with no issue reference, open one and update the `.tf` file to add it:

```bash
gh issue create \
  --title "infra: codify MANUAL INTERVENTION in <file> (<date>)" \
  --label "tech-debt,infra,priority:high" \
  --repo {{ORG}}/{{REPO}}
```

---

## Step 4 — Update `docs/infra/manual-resources.md`

Upsert the `## MANUAL INTERVENTION Log` section:

```markdown
## MANUAL INTERVENTION Log
Last swept: YYYY-MM-DD

| Date | File | Issue | Age | Status | Description |
|---|---|---|---|---|---|
| YYYY-MM-DD | modules/x/main.tf:42 | #87 | 18d | ⚠️ open | <what was done> |
| YYYY-MM-DD | modules/y/main.tf:91 | #63 | — | ✓ resolved | <what was done> |
```

---

## Step 5 — Commit

```bash
git add docs/infra/manual-resources.md
git commit -m "chore(infra): debt-sweep $(date +%Y-%m-%d)"
```

---

## Report

```
Debt Sweep — YYYY-MM-DD

Total blocks:         N
  ✓ Resolved:         N
  ⚠️ Open, on track:  N
  ✗ Overdue:          N  ← action required before next prod deploy
  ✗ No issue:         N  ← issues created
```

Print overdue entries prominently — they must be resolved before the next production
deployment per the Infrastructure Mandate.
