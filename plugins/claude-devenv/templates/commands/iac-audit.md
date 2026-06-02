# IaC Audit — Detect Infrastructure Drift

Compares live cloud resources against IaC state to find what is managed by Terraform
(or equivalent IaC) and what was created or modified manually. Writes findings to
`docs/infra/manual-resources.md` and opens GitHub Issues for untracked resources.

Run weekly or before any production deployment.

---

## Pre-flight

1. Verify cloud CLI credentials (e.g. `aws sts get-caller-identity` / `gcloud auth list`)
2. Verify IaC CLI is available (e.g. `terraform version`)
3. If either fails, stop and report what is missing.

---

## Step 1 — Collect IaC-managed resource IDs

For each environment that has a state:

```bash
# Terraform example — adapt path to your infra repo structure
for env in dev staging prod; do
  dir="<INFRA_REPO>/environments/$env"
  [ -d "$dir" ] || continue
  echo "=== $env ===" && (cd "$dir" && terraform state list 2>/dev/null)
done
```

Build a combined set of all state-managed resource identifiers.

---

## Step 2 — Collect live cloud resources tagged for this project

```bash
# AWS example — adapt tag key/value to your project
aws resourcegroupstaggingapi get-resources \
  --tag-filters Key=Project,Values={{PROJECT}} \
  --query 'ResourceTagMappingList[].ResourceARN' \
  --output text
```

Also check resource types that are commonly untagged (security groups, parameter groups,
repositories) by querying them directly and filtering by name pattern.

---

## Step 3 — Diff

- **In cloud + in IaC state** → managed ✓
- **In cloud but NOT in state** → manually created, needs documentation and import
- **In state but not in cloud** → orphaned state entry, needs `terraform state rm`

---

## Step 4 — Describe each unmanaged resource

For each unmanaged resource, capture its configuration via the cloud CLI. Then check:
- Does any IaC file contain a `# MANUAL INTERVENTION` block referencing this resource?
- Does a GitHub Issue with label `tech-debt,infra` already track it?

---

## Step 5 — Write `docs/infra/manual-resources.md`

Create or overwrite completely on each run:

```markdown
# Manual Infrastructure — {{PROJECT}}
Last audited: YYYY-MM-DD by devops agent

## Summary
| Status | Count |
|---|---|
| Unmanaged (manual) | N |
| Orphaned in state | N |
| Documented with MANUAL INTERVENTION block | N |
| Pending import | N |

## Unmanaged Resources

### <resource-id> — <type> — <environment>
- **Description**: what this resource does in the platform
- **MANUAL INTERVENTION block**: yes — `<path>.tf` / no
- **GitHub Issue**: #N / none
- **Import command**: `terraform import <resource_type>.<name> <resource_id>`
- **Blast radius if state diverges**: <what breaks if IaC overwrites it>

## Orphaned State Entries

### <resource-address>
- **Action**: `terraform state rm <address>` after confirming truly gone

## Managed (no action needed)
<N> resources fully under IaC control.
```

---

## Step 6 — Open GitHub Issues for new untracked resources

For each unmanaged resource with no existing tracking issue:

```bash
gh issue create \
  --title "infra: import <resource-type> <resource-id> into IaC" \
  --label "tech-debt,infra,priority:medium" \
  --repo {{ORG}}/{{REPO}} \
  --body "Untracked resource detected by /iac-audit on YYYY-MM-DD. See docs/infra/manual-resources.md for details and import command."
```

---

## Step 7 — Commit

```bash
mkdir -p docs/infra
git add docs/infra/manual-resources.md
git commit -m "chore(infra): iac-audit $(date +%Y-%m-%d) — N unmanaged, N orphaned"
```

---

## Report

Print the summary table. List new issues opened. Highlight resources pending import
for more than 30 days — these must be resolved before the next production deployment.
