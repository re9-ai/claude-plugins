# Changelog — Generate Release Notes from Closed Issues

Generate a CHANGELOG entry from issues closed since the last git tag.

The user optionally provides a version (e.g. `/changelog v1.2.0`). If not provided, suggest
the next version based on semver and the nature of the changes.

## Steps

1. Find the last tag: `git describe --tags --abbrev=0`
2. List closed issues since that tag:
   ```
   gh issue list --state closed --repo {{ORG}}/{{REPO}} \
     --search "closed:>$(git log <last-tag> --format=%aI | head -1)"
   ```
3. Categorize by label: `feature` → Added, `bug` → Fixed, `tech-debt` → Changed, `docs` → Docs
4. Format as Keep-a-Changelog markdown:

   ```markdown
   ## [v1.2.0] — YYYY-MM-DD

   ### Added
   - Description (#N)

   ### Fixed
   - Description (#N)

   ### Changed
   - Description (#N)
   ```

5. Prepend to `CHANGELOG.md` (create if missing)
6. Commit: `git commit -m "chore(release): update CHANGELOG for v1.2.0"`
