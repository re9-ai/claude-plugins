# Changelog — claude-devenv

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
