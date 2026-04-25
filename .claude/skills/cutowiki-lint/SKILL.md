---
name: cutowiki-lint
description: "Audit and clean up the wiki — find contradictions, stale content, orphan pages, and duplicates. Invoke when the user says /cutowiki-lint, 'clean up the wiki', 'audit my knowledge base', 'find contradictions', 'check for duplicates', 'find stale pages', or whenever the wiki might be getting messy or inconsistent."
---

# Wiki Lint

## Process

### Step 1: Scan all pages

```
Glob: wiki/**/*.md
```

Read each file to build a full picture of content and metadata.

### Step 2: Run checks

- **Duplicates** — pages covering the same topic under different names
- **Contradictions** — conflicting claims across pages
- **Stale** — pages not updated in 30+ days (check `updated:` frontmatter)
- **Orphans** — pages with no incoming `[[wikilinks]]` (Grep to verify)
- **Broken links** — `[[Page Title]]` references to pages that don't exist
- **Thin pages** — fewer than 3 substantive points
- **Missing cross-refs** — pages mentioning a concept that has its own page but no `[[link]]`
- **One-sided** — topics where all sources agree with no counter-perspective noted

### Step 3: Auto-fix safe issues

Without asking: add missing `[[wikilinks]]` where a page mentions another page's title, and update the index if pages exist but aren't listed.

### Step 4: Report judgment calls

Present issues that need a human decision: duplicates (merge?), contradictions (which is right?), stale pages (update or archive?), orphans (link or archive?).

### Step 5: Apply decisions and commit

After user decides, apply changes. Then:

```bash
git add -A && git commit -m "Lint: [summary of changes]" && git push origin main
```

Append a summary to `wiki/log.md`.

## Rules

- Never delete pages without user confirmation
- Auto-fix only safe operations: adding links, updating the index, fixing frontmatter formatting
