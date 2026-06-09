# Changelog — claude-devenv

---

## [2.0.0] — 2026-06-09

### Added — Full startup OS (Business + Operations + Product)

BUSINESS DOMAIN
- 5 new agent templates: biz-ceo, biz-market, biz-growth, biz-metrics, biz-pricing
- 4 artifact templates: biz-brief, CONSTITUTION, CLAUDE.md, AGENTS.md for business repo
- /biz:conduct command: unified status board reading Business + SDLC + Ops
- /dev:setup now creates business repo with full agent setup on intake

COMMANDS — prefix namespacing
- All SDLC commands renamed with sdlc: prefix
- All ops commands renamed with ops: prefix
- Plugin management commands use dev: prefix
- New: biz:conduct covering all three domains

GITHUB ENFORCEMENT
- New: tech:initiative issue template with business justification fields
- New: labels tech:debt, tech:cost, tech:productivity, tech:enabler, tech:initiative
- New: labels biz:pending-eval, biz:accepted, biz:rejected, missing-biz-context
- Upgraded: req:approved now validates Business Context (Story + OKR) before allowing transition
- New: cross-repo-notify workflow notifies business issues when product issues close

PLUGIN
- Renamed: claude-devenv → claude-startup
- Skills renamed: setup-devenv → dev:setup, update-devenv → dev:update

### Changed
- CLAUDE.md.template: includes business domain in workspace structure table
- AGENTS.md.template: includes business domain handoffs section

---

## [1.3.1] — 2026-06-02

### Changed

- `templates/hooks/block-direct-main.sh` — direct push to main/master now returns
  `decision:block` (exit 2) instead of `decision:warn`; force push was already blocked
- `templates/hooks/require-issue-ref.sh` — commits without `Refs #N` or `Closes #N`
  now return `decision:block` (exit 2) instead of `decision:warn`
- `templates/root/CLAUDE.md.template` — "Process — Non-negotiable" section added at the
  top: 4-step rule (issue → branch → commit with `#N` → PR), states hooks block not warn

---

## [1.3.0] — 2026-06-02

### Added

- `templates/commands/iac-audit.md` — detects IaC drift: diffs live cloud resources against
  Terraform state, writes `docs/infra/manual-resources.md`, opens GitHub Issues for
  untracked resources; designed to run weekly and before every production deployment
- `templates/commands/debt-sweep.md` — audits `# MANUAL INTERVENTION` blocks across all IaC
  files, cross-references with GitHub Issues, flags overdue entries, upserts the
  MANUAL INTERVENTION Log section in `docs/infra/manual-resources.md`

Both skills produce `docs/infra/manual-resources.md` as a persistent artifact that all
agents load at session start, eliminating per-session re-derivation of manual infra state.

---

## [1.2.0] — 2026-06-02

### Changed

Agent template improvements synced from re9.ai agent audit (PRs #139, #142):

- `templates/agents/orchestrator.md` — model `sonnet` → `opus` (orchestrators make cascading
  decisions); add `Agent` tool (needed to spawn specialists); add security/auth ownership and
  negative boundary to description
- `templates/agents/backend.md` — model `opus` → `sonnet` (spec-driven single-domain
  implementation; judgment lives in the spec); add negative boundary to description
- `templates/agents/docs.md` — add `Edit, Write` to tools (was missing; can't write docs
  without them); add negative boundary to description
- `templates/agents/qa.md` — add negative boundary to description

---

## [1.1.1] — 2026-06-02

### Added

- `templates/agents/devops.md` — **Infrastructure Mandate** section: IaC-first rule, explicit ban
  on direct interventions, 3-step exception protocol (confirm → document MANUAL INTERVENTION block
  in `.tf` → open tech-debt issue), `terraform import` requirement before next prod deploy

### Fixed

- `templates/hooks/cleanup-worktrees.sh` — added merge-commit detection via
  `git log --merges --format="%s" origin/main | grep -qF "$branch"` to correctly remove worktrees
  whose branches were merged via a squash/merge PR but whose remote tip isn't a strict ancestor of
  main (the `merge-base --is-ancestor` check alone missed these)

---

## [1.1.0] — 2026-06-02

### Added

- `templates/hooks/cleanup-worktrees.sh` — auto-removes merged parallel worktrees on the `Stop`
  event; derived REPO_ROOT and WORKTREES_DIR dynamically so the hook works from any location
- `templates/commands/new-service.md` — scaffold a new microservice with the correct Dockerfile
  pattern, CI template copy, and uv/go/node setup (was missing from 1.0.0)
- `hooks-settings.json` — `Stop` event entry for `cleanup-worktrees.sh`

### Changed

- `templates/agents/devops.md` — expanded with: ARM64-ready Dockerfile patterns for Go/Python/Node,
  multi-arch CI requirements, observability standards (health endpoint, Prometheus, OTLP), SLO
  table template, full incident response protocol, Trivy scanning requirement
- `templates/github/workflows/ci-go.yml` — full rewrite: added `lint` job (golangci-lint), `docker`
  job with multi-arch build (`linux/amd64,linux/arm64`) + QEMU + Buildx + Trivy vulnerability scan,
  `spec-compliance` job (validates generated files), `issue-link` job (PR body must reference issue)
- `templates/github/workflows/ci-python.yml` — full rewrite: added `docker` job with multi-arch
  build + Trivy scan, `issue-link` job; uses `astral-sh/setup-uv@v4` with cache enabled

All notable changes to this plugin are documented here.
Format: [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## [1.0.0] — 2026-06-01

### Added

- `skills/setup-devenv` — interactive project setup: agents, hooks, commands, GitHub workflows,
  unified project board, label taxonomy, version lockfile
- `skills/update-devenv` — intelligent update workflow with per-file review, conflict detection,
  and `devenv.json` history tracking; includes pre-flight guard that offers to run setup if the
  project is not yet initialized
- `scripts/setup-board.sh` — provisions a GitHub Projects v2 board with 5 status columns and
  stores all IDs as repository variables for use by `project-board-sync.yml`
- Agent templates: orchestrator, pm, backend, frontend, devops, ai, qa, docs, sdlc (9 roles)
- Hook templates: require-issue-ref, block-direct-main, auto-format, uv-not-python,
  pnpm-not-npm, wiki-readonly, spec-before-code (7 hooks)
- Command templates: plan, start, review, done, standup, done-session, changelog,
  hotfix, deploy-check (9 commands)
- GitHub workflow templates: project-board-sync (uses `vars.*` — no hardcoded IDs),
  update-devenv (weekly self-update check), commit-lint, claude-review, label-sync,
  requirement-automation, ci-go, ci-python (8 workflows)
- GitHub static templates: labels.yml, pull_request_template.md, CODEOWNERS.template,
  copilot-instructions.md.template, requirement issue template
- Root doc templates: CLAUDE.md, AGENTS.md, renovate.json
- `.claude/base/` + `.claude/local/` split — base is managed by the plugin, local is
  project-specific and never touched by updates
- `devenv.json` version lockfile with setup config and update history
