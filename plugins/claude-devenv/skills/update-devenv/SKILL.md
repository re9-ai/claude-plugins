# Update DevEnv — Apply claude-devenv Template Updates

Checks the installed plugin version against what's recorded in this project and applies
changes to `.claude/base/` and `.github/`. Never modifies `.claude/local/` or anything outside
the managed paths.

---

## Pre-flight

1. Check if `.claude/devenv.json` exists in the project root.

   If NOT found:
   > "This project hasn't been set up with claude-devenv yet.
   > Run `/setup-devenv` to initialize — or should I start that now? (yes/no)"

   If yes → run the `/setup-devenv` flow inline, then stop (no update needed on a fresh setup).
   If no → stop here.

2. Read current state:
   ```bash
   cat .claude/devenv.json
   ```
   Extract `version` (current), `marketplace`, and `modules` (which modules were enabled at setup).

3. Read the installed plugin version:
   ```bash
   cat "${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json" | grep version
   ```

4. Compare.
   - **Same version**: "Already up to date (`v{VERSION}`). Nothing to apply." Stop.
   - **Behind**: "Update available: `v{CURRENT}` → `v{LATEST}`. Fetching changelog..."

---

## Step 1 — Show Changelog

Read `${CLAUDE_PLUGIN_ROOT}/CHANGELOG.md`. Display only the entries between `v{CURRENT}` and
`v{LATEST}` (inclusive of latest, exclusive of current).

Ask the user:
> "Apply these changes? (a) apply all  (r) review each change  (s) skip"

If (s): stop. Record the skip in `devenv.json` under `update_history`.

---

## Step 2 — Apply Changes

### Apply-all mode

Overwrite every file under `.claude/base/` and the managed `.github/` paths with the new
template versions. Skip files in `.claude/local/`. After writing, jump to Step 3.

### Review mode

For each changed file, show:

```
[agents/backend.md] Model updated: haiku → sonnet
  - was: model: claude-haiku-4-5-20251001
  + now: model: claude-sonnet-4-6
Apply? (y/n/v=view full file)
```

Then write or skip based on the answer.

### Special cases — always flag explicitly regardless of mode

| Situation | What to say |
|---|---|
| New agent template available | "New agent `<role>` added in v{NEW}. Add to this project? It handles [description]. (y/n)" |
| Board sync workflow changed | "project-board-sync.yml updated. After applying, re-run `bash ${CLAUDE_PLUGIN_ROOT}/scripts/setup-board.sh {{ORG}} {{REPO}}` to refresh board IDs." |
| New lifecycle module available | "v{NEW} adds the `<module>` module (`<label-set>` labels + workflow). Enable for this project? (y/n)" |
| Hook logic changed | "Hook `require-issue-ref.sh` updated — apply? This replaces `.claude/base/hooks/require-issue-ref.sh`." |
| Workflow requires new GitHub secret | "Workflow `<name>.yml` now requires secret `<SECRET_NAME>`. Add it at: https://github.com/{{ORG}}/{{REPO}}/settings/secrets/actions" |

---

## Step 3 — Update Lockfile

Update `.claude/devenv.json`:

- Set `version` to the new version
- Append to `update_history` (create the array if it doesn't exist):
  ```json
  {
    "from": "v{OLD}",
    "to": "v{NEW}",
    "applied_at": "<ISO 8601 timestamp>",
    "skipped_files": ["<file if skipped>"]
  }
  ```

---

## Completion Report

```
Update complete: v{OLD} → v{NEW}

Applied:  N files
Skipped:  N files

[⚠️  Action needed: re-run setup-board.sh — board sync workflow changed]
[⚠️  New secret needed: <SECRET_NAME> — see link above]

Commit the changes:
  git add .claude/ .github/ CLAUDE.md AGENTS.md renovate.json devenv.json
  git commit -m "chore: update claude-devenv v{OLD} → v{NEW}"
```
