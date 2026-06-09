---
# biz:conduct — Global Orchestration Status Board

Master coordination command. Run at the start of every work session.
Reads all three domains — Business, Product, Operations — and delivers a prioritized gate queue.

## Step 0 — Load Business Context (ALWAYS FIRST)

Read in parallel:
- ../business/strategy/biz-brief.md
- ../business/strategy/command-center.md
- ../business/financial/biz-dashboard.md (if exists)

Display at TOP of status board:

  BUSINESS CONTEXT
  Phase: <current phase>
  ARR: <from dashboard or "not yet tracked">
  Churn this week: <from dashboard or "—">
  Margin: <from dashboard or "—">
  Active P0: <title> → <OKR>
  Infra constraint: <from phase section of biz-brief>
  Alerts: <from command-center or "none">

Rule: every gate recommendation must state which P0/P1 it advances, or note "maintenance — does not advance current P0/P1".

If biz-brief cannot be read: add warning "⚠️ Business context unavailable" and continue with technical board only.

## Step 1 — Load Project Context

Read: AGENTS.md, CLAUDE.md

## Step 2 — Fetch Live GitHub State

Run in parallel:
  gh issue list --repo {{ORG}}/{{REPO}} --label "req:pending-review" --state open --json number,title,labels,createdAt
  gh issue list --repo {{ORG}}/{{REPO}} --label "req:approved" --state open --json number,title,labels,createdAt
  gh issue list --repo {{ORG}}/{{REPO}} --label "req:in-dev" --state open --json number,title,labels,createdAt
  gh pr list --repo {{ORG}}/{{REPO}} --state open --json number,title,headRefName,isDraft,createdAt
  gh issue list --repo {{ORG}}/{{REPO}} --label "biz:pending-eval" --state open --json number,title,labels

## Step 2b — Check Session Registry

  ls status/sessions/*.json 2>/dev/null && jq -r '{agent,issue,scope,last_heartbeat}' status/sessions/*.json
  ls -t status/broadcasts/ 2>/dev/null | head -10

## Step 3 — Ask for Session Reports

Ask: "Any running sessions to report on? Paste outcomes or type 'none'."

## Step 4 — Build Status Board

Sections (in order):
1. BUSINESS CONTEXT (from Step 0)
2. Active broadcasts / cross-team alerts
3. PRs to merge (manual action)
4. URGENT — blocking P0 or losing money
5. Approval gate — {{OWNER}} decision needed
6. Business approval — content/pricing awaiting {{OWNER}}
7. Tech initiatives — biz:pending-eval awaiting andre-ceo evaluation
8. Ready to start — no gate blocking

## Step 5 — Sequence Recommendation

Map parallel vs sequential dependencies.
State: "Sessions X and Y can run in parallel. Session Z must wait for X."

## Step 6 — Generate Session Prompts

For each "Ready to start", generate a self-contained prompt block.
Wrap with ~~~ (tilde fences) not backtick fences.

## Step 7 — Priority Recommendation

Single recommendation: "Highest leverage: [action] → unlocks [sessions]."
