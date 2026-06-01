# Done Session — Capture Handoff Notes

Summarize the current session into `.claude/session-notes.md` so the next session starts
with full context instead of re-deriving it.

## Steps

1. Review the conversation: goal, decisions, what was built, next steps, blockers, issues touched

2. Write `.claude/session-notes.md`:

   ```markdown
   # Session Notes

   ## Date
   YYYY-MM-DD

   ## Goal
   <one-line summary>

   ## Decisions
   - <decision and brief rationale>

   ## Artifacts Produced
   - `path/to/file` — what changed

   ## Next Steps
   - [ ] <atomic next task>

   ## Blocked On
   - <blocker or "none">

   ## Refs
   - Refs #N
   ```

3. Optionally commit: `git add .claude/session-notes.md && git commit -m "chore: session notes Refs #N"`

4. Print a one-paragraph summary suitable for a standup or GitHub comment.

## Why

Each turn pays for the full prior context. A 20-tool-call session costs ~4× more per turn
than a 10-call session. Breaking at `/done-session` keeps costs predictable.
