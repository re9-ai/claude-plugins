# Setup DevEnv — Initialize a Project with the Agentic Dev Stack

Sets up a project with the full agentic dev environment: specialist AI agents, enforcement hooks,
SDLC slash commands, GitHub Actions workflows, unified project board, and label taxonomy.

Reads templates from `${CLAUDE_PLUGIN_ROOT}/templates/` and adapts them to the project context.

---

## Pre-flight

1. Check if `.claude/devenv.json` exists in the project root.
   - If yes: "This project already has claude-devenv `{version}`. Re-run setup?
     `.claude/base/` will be overwritten; your `.claude/local/` customizations are safe. (yes/no)"
   - If no: proceed.

2. Verify `gh` CLI is authenticated: `gh auth status 2>&1`. If not authenticated: stop and ask the
   user to run `gh auth login` first.

---

## Step 1 — Gather Project Context

Ask conversationally — not as a form. Collect:

- **Project name** — human-readable (e.g. "Acme Platform")
- **GitHub org** — org or user slug (e.g. `acme-org`)
- **Repo name** — workspace repo slug (e.g. `acme-platform`)
- **Owner handle** — tech lead GitHub handle, without `@` (e.g. `johndoe`) — used in CODEOWNERS and
  automation comments
- **Tech stack:**
  - Backend language(s): Go / Python / Node.js / Java / other
  - Frontend: Next.js / React / Vue / none
  - AI/ML services: yes / no
  - Infra: Kubernetes / Docker Compose / serverless / other
  - JS package manager: pnpm / npm / yarn (if frontend exists)
  - Python package manager: uv / pip (if Python exists)
- **Protected directories** — read-only paths (e.g. `wiki/`, `docs/read-only/`) or "none"
- **Team roles** — which agents to create? Default: all. User may drop roles that don't apply
  (e.g. no `frontend` agent if there's no frontend, no `ai` agent if no ML)
- **Lifecycle modules** — ask each:
  - Requirement pipeline (`req:*` labels, intake issue template, requirement-automation workflow)? yes/no
  - External tester workflow (`ext:*` labels, kickoff automation)? yes/no
  - Unified project board (GitHub Projects v2, synced to labels)? yes/no

BUSINESS DOMAIN (new in v2.0)
- Business repo name: {{PROJECT}}-business (or custom)
- Revenue model: take-rate / subscription / marketplace / services / other
- Primary distribution channel: WhatsApp / Web / mobile / email / other
- Operational margin target (%): [default: 75]
- Gross margin target (%): [default: 80]
- Margin alert threshold (%): [default: 70]
- Escalation threshold (financial): [default: $1000 / R$5000]
- Business output language: en / pt-BR / es / other
- CEO agent name: [default: ceo-agent]
- Churn alert threshold: [default: 1 client/week]
- Create business repo now? yes / no

Confirm the summary with the user before writing any files.

---

## Step 2 — Create Agent Team

Create `.claude/base/agents/`. For each selected role, copy the template from
`${CLAUDE_PLUGIN_ROOT}/templates/agents/<role>.md` and substitute:

- `{{PROJECT}}` → project name
- `{{ORG}}` → GitHub org
- `{{REPO}}` → repo slug
- `{{OWNER}}` → owner handle
- `{{BACKEND_LANGS}}` → comma-separated backend languages
- `{{FRONTEND}}` → frontend framework or "none"
- `{{INFRA}}` → infra type
- `{{JS_PM}}` → JS package manager
- `{{PYTHON_PM}}` → Python package manager

Fill `[CUSTOMIZE]` sections based on the collected stack info.

IF business repo requested:
Create {{BIZ_REPO}}/.claude/agents/ with business templates:
  biz-ceo.md (from biz-ceo.md template)
  biz-market.md (from biz-market.md template)
  biz-growth.md (from biz-growth.md template)
  biz-metrics.md (from biz-metrics.md template)
  biz-pricing.md (from biz-pricing.md template)
Substitute all {{VARIABLES}} with collected values.
Create {{BIZ_REPO}}/strategy/biz-brief.md from biz-brief.md.template
Create {{BIZ_REPO}}/CLAUDE.md from business/CLAUDE.md.template
Create {{BIZ_REPO}}/AGENTS.md from business/AGENTS.md.template
Create {{BIZ_REPO}}/CONSTITUTION.md from business/CONSTITUTION.md.template

| Role | Template | Include when |
|---|---|---|
| orchestrator | `orchestrator.md` | always |
| pm | `pm.md` | always |
| backend | `backend.md` | always |
| frontend | `frontend.md` | frontend != none |
| devops | `devops.md` | always |
| ai | `ai.md` | AI/ML = yes |
| qa | `qa.md` | always |
| docs | `docs.md` | always |
| sdlc | `sdlc.md` | always |

---

## Step 3 — Create Enforcement Hooks

Create `.claude/base/hooks/`. Copy from `${CLAUDE_PLUGIN_ROOT}/templates/hooks/` and substitute
protected directory paths.

| Hook | Include when |
|---|---|
| `require-issue-ref.sh` | always |
| `block-direct-main.sh` | always |
| `auto-format.sh` | always — adapt language cases to detected stack |
| `uv-not-python.sh` | Python in stack AND uv selected |
| `pnpm-not-npm.sh` | pnpm selected |
| `wiki-readonly.sh` | protected directories specified — duplicate per protected path |
| `spec-before-code.sh` | requirement pipeline = yes |

Copy `${CLAUDE_PLUGIN_ROOT}/templates/hooks/hooks-settings.json` to `.claude/base/settings.json`,
removing entries for hooks that were not created.

Run `chmod +x .claude/base/hooks/*.sh` after writing.

---

## Step 4 — Create Slash Commands

Create `.claude/base/commands/`. Copy from `${CLAUDE_PLUGIN_ROOT}/templates/commands/`:

Core (always): `plan.md`, `review.md`, `done.md`, `standup.md`, `start.md`, `done-session.md`,
`changelog.md`

If requirement pipeline: `spec.md`, `generate.md`, `mock.md`

If deployments mentioned: `deploy-check.md`, `hotfix.md`

Substitute `{{PROJECT}}`, `{{ORG}}`, `{{REPO}}`, `{{OWNER}}` throughout.

---

## Step 5 — Create Override Layer

Create `.claude/local/agents/.gitkeep` and `.claude/local/commands/.gitkeep`.

These directories are project-specific and are never modified by `/dev:update`.

---

## Step 6 — Create GitHub Files

Create `.github/` from `${CLAUDE_PLUGIN_ROOT}/templates/github/`.

### Always

- `labels.yml` — copy the full taxonomy; remove the `req:*` block if requirement pipeline = no;
  remove the `ext:*` block if external tester = no; replace every `auto:<role>` label with the
  actual agent names chosen in Step 2
- `CODEOWNERS` — from `CODEOWNERS.template`; substitute `{{OWNER}}`
- `copilot-instructions.md` — from `copilot-instructions.md.template`; substitute project vars
- `pull_request_template.md` — copy verbatim
- `chatmodes/` — copy one file per agent created in Step 2; substitute agent names
- `workflows/commit-lint.yml` — copy verbatim
- `workflows/claude-review.yml` — substitute `{{OWNER}}` in the review system prompt
- `workflows/label-sync.yml` — substitute `{{ORG}}/{{REPO}}` in the repos list
- `workflows/update-devenv.yml` — copy verbatim (the self-update workflow)
- `label-sync-repos.txt` — create with one line: `{{ORG}}/{{REPO}}`

### If requirement pipeline

- `ISSUE_TEMPLATE/requirement.yml` — copy from `templates/github/issue-templates/`; substitute
  product areas with `[CUSTOMIZE: add your product areas]` placeholders
- `workflows/requirement-automation.yml` — substitute `{{OWNER}}` and agent names
- `workflows/project-board-sync.yml` — uses `${{ vars.* }}` placeholders; copy verbatim

### If external tester

- `ISSUE_TEMPLATE/ext-bug.yml`
- `ISSUE_TEMPLATE/ext-spec-problem.yml`

### Tech stack CI

- `workflows/ci-go.yml` — if Go in stack
- `workflows/ci-python.yml` — if Python in stack

---

## Step 7 — Root Documentation

Create from `${CLAUDE_PLUGIN_ROOT}/templates/root/`:

- `CLAUDE.md` — from `CLAUDE.md.template`; fill project name, structure, stack, agent table,
  custom commands list
- `AGENTS.md` — from `AGENTS.md.template`; substitute project vars
- `renovate.json` — copy verbatim; update `ignorePaths` if project has non-standard ignored dirs

IF business repo requested:
Update CLAUDE.md workspace root to include business domain in repo table.
Update .code-workspace to include {{BIZ_REPO}} as "business — {{BIZ_REPO}}" folder.

---

## Step 8 — Provision GitHub Resources

### Labels

```bash
gh workflow run label-sync.yml --repo {{ORG}}/{{REPO}}
```

If the workflow isn't pushed yet, sync labels directly:

```bash
gh label create ... # or use: npx github-label-sync
```

### Project board (if requested)

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/setup-board.sh" "{{ORG}}" "{{REPO}}"
```

This creates the board and sets `vars.PROJECT_BOARD_ID`, `vars.PROJECT_STATUS_FIELD_ID`, and
`vars.STATUS_*_ID` on the repo. These variables are read by `project-board-sync.yml` at runtime.

---

## Step 9 — Write Version Lockfile

Create `.claude/devenv.json`:

```json
{
  "plugin": "claude-devenv",
  "marketplace": "re9-ai/claude-plugins",
  "version": "<current plugin version from .claude-plugin/plugin.json>",
  "setup": {
    "project": "{{PROJECT}}",
    "org": "{{ORG}}",
    "repo": "{{REPO}}",
    "owner": "{{OWNER}}",
    "stack": {
      "backend": ["<list of backend langs>"],
      "frontend": "<framework or none>",
      "ai": <true|false>,
      "infra": "<type>"
    },
    "modules": {
      "requirement_pipeline": <true|false>,
      "external_tester": <true|false>,
      "project_board": <true|false>
    }
  },
  "installed_at": "<ISO 8601 timestamp>"
}
```

---

## Completion Report

```
✓ .claude/base/agents/    — N agents
✓ .claude/base/commands/  — N commands
✓ .claude/base/hooks/     — N hooks registered in settings.json
✓ .claude/local/          — override layer ready (never touched by updates)
✓ .github/workflows/      — N workflows
✓ .github/labels.yml      — label taxonomy
✓ CLAUDE.md, AGENTS.md, renovate.json
[✓ Project board provisioned — IDs stored in repo vars]
✓ .claude/devenv.json     — v<VERSION> recorded

[if business repo created]
✓ {{BIZ_REPO}}/.claude/agents/   — 5 business agents
✓ {{BIZ_REPO}}/strategy/          — biz-brief, command-center (empty)
✓ {{BIZ_REPO}}/CLAUDE.md, AGENTS.md, CONSTITUTION.md

Next steps:
1. Fill [CUSTOMIZE] sections in .claude/base/agents/
2. Add other repos to .github/label-sync-repos.txt if using label sync across multiple repos
3. Commit everything: git add -A && git commit -m "chore: initialize claude-devenv v<VERSION>"
4. Run /plan to create your first issue
[if business repo created]
5. Fill [CUSTOMIZE] sections in {{BIZ_REPO}}/CONSTITUTION.md
6. Add first P0 to {{BIZ_REPO}}/strategy/biz-brief.md
7. Run /biz:conduct to see the first unified status board
```
