# claude-devenv

Agentic dev environment plugin for Claude Code.

Sets up and maintains a full agentic development stack: specialist AI agents, enforcement hooks,
SDLC slash commands, GitHub Actions workflows, unified project board, and label taxonomy —
across any project, in any GitHub org.

## Skills

| Skill | Trigger | What it does |
|---|---|---|
| Setup DevEnv | `/setup-devenv` | Interactive setup for a new project |
| Update DevEnv | `/update-devenv` | Apply template updates with per-file review |

## What Gets Created

```
project/
├── .claude/
│   ├── base/              ← managed by this plugin
│   │   ├── agents/        ← 9 role-based specialist agents
│   │   ├── commands/      ← SDLC slash commands
│   │   ├── hooks/         ← enforcement scripts
│   │   └── settings.json  ← hook registrations
│   ├── local/             ← project-specific overrides (never touched by updates)
│   └── devenv.json        ← version lockfile
├── .github/
│   ├── workflows/         ← CI, board sync, update check, requirement automation
│   ├── ISSUE_TEMPLATE/    ← requirement, bug, spec-problem templates
│   ├── labels.yml         ← canonical label taxonomy
│   ├── CODEOWNERS
│   └── pull_request_template.md
├── CLAUDE.md
├── AGENTS.md
└── renovate.json
```

## Setup

1. Open Claude Code in your project directory
2. Run `/setup-devenv`
3. Answer the conversational intake (project name, org, stack, modules)
4. The skill creates all files and provisions the GitHub board

## Updates

Updates are delivered weekly via a GitHub Action in each project. When a new version is available,
the action opens a GitHub Issue. Open Claude Code and run `/update-devenv` to review and apply.

## Versioning

This plugin follows semver. Changes are documented in [CHANGELOG.md](CHANGELOG.md).

`/update-devenv` compares the version in `.claude/devenv.json` against the installed plugin
version and shows a diff of changed templates before applying anything.
