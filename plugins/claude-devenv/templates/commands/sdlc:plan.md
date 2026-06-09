# Plan — Create a GitHub Issue Before Starting Work

Create a GitHub Issue for work about to begin. No development starts without an issue.

The user describes what they want to build or fix. Turn it into a well-formed issue.

## Steps

1. Ask clarifying questions if scope is ambiguous
2. Draft the issue:
   - Title: `[Component] Short description`
   - Body: user story, acceptance criteria as checkboxes, affected modules, labels
3. Create it: `gh issue create --title "..." --body "..." --label feature --repo {{ORG}}/{{REPO}}`
4. Return the issue number — the implementing agent will use it in every commit

## Issue Body Template

```
## Description
As a [persona], I want [action] so that [outcome].

## Acceptance Criteria
- [ ] ...
- [ ] ...

## Affected Modules
- ...

## Notes
...
```
