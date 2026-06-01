# re9-ai Claude Plugins

Custom Claude Code plugin marketplace for the re9-ai organization.

## Available Plugins

| Plugin | Description |
|---|---|
| [claude-devenv](plugins/claude-devenv/) | Agentic dev environment: agents, hooks, commands, GitHub workflows, project board |

## Installing

Add this marketplace to Claude Code once:

```
/claude plugin add-marketplace https://github.com/re9-ai/claude-plugins
```

Then install plugins:

```
/claude plugin install claude-devenv          # latest
/claude plugin install claude-devenv@1.0.0    # pinned version
/claude plugin update claude-devenv           # update to latest
```

## Adding Plugins

Create a new directory under `plugins/` following the structure of an existing plugin:

```
plugins/
  your-plugin/
    .claude-plugin/
      plugin.json     ← name, version, description, author
    skills/
      your-skill/
        SKILL.md
    README.md
```

Tag the repo with the plugin version (e.g. `claude-devenv@1.1.0`) after each release.
