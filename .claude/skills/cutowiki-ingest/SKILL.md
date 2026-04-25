---
name: cutowiki-ingest
description: "Process raw content from Craft daily notes and raw/bookmarks/ files into structured wiki pages. Invoke whenever the user says /cutowiki-ingest, 'ingest my notes', 'process my notes', 'update the wiki', 'compile my notes', or wants new content turned into wiki pages. Also runs nightly automatically."
---

# Wiki Ingest

## Process

### Step 1: Read Craft daily notes

Default date range: last 1 day for automated runs, last 7 days for manual runs (adjust if user specifies).

Use `dailyNotes_search` with `regexps: [".*"]` and the date range. For each note found:

**Deduplication check (automated runs only):** Before processing, check if `wiki/sources/daily-note-YYYY-MM-DD.md` already exists for that date. If it does, skip that note — it was fully processed in a previous run. For manual runs, process all notes in range regardless.

For notes that pass the check:

1. Call `blocks_get` with `format: "markdown"`, `maxDepth: -1` on the daily note's pageId.
2. In the returned blocks, look for any blocks of type `page` — these are sub-pages embedded in the daily note.
3. For each sub-page block found:
   - **Skip** sub-pages whose title contains "Morning Briefing", "Daily Digest", or "Weekly Digest" — those are AI-generated.
   - **Read** all other sub-pages (user notes, Slack recaps, event notes, calendar pages) by calling `blocks_get` with their pageId, `format: "markdown"`, `maxDepth: -1`.
4. Merge the top-level content and all read sub-pages into a single content body for classification.

### Step 2: Read raw/bookmarks/ files

Check `raw/bookmarks/` for any `.md` files. If none exist, skip this step silently.

For each file found, read its full content. Apply topic scoring from `wiki/profile.md`; cap relevance at `medium` unless it's a strong Core Interest match.

After all files are processed, move each to `raw/bookmarks/processed/`:

```bash
mkdir -p raw/bookmarks/processed
mv raw/bookmarks/*.md raw/bookmarks/processed/
```

### Step 3: Read current wiki state

Read `wiki/index.md` to see what pages already exist. Avoid creating duplicates — update existing pages instead.

### Step 4: Classify content blocks

- `concept` — ideas, frameworks, patterns, observations
- `entity` — people, companies, tools, projects
- `source` — one summary page per daily note

Skip: dial-in numbers, meeting links, room bookings, calendar invites, routine tasks with no insight.

**Domain assignment:**
- `work` domain → save to `wiki/work/concepts/`, `wiki/work/entities/`, `wiki/work/sources/` (gitignored)
- All other domains → save to `wiki/concepts/`, `wiki/entities/`, `wiki/sources/`

Work domain signals: use the signals defined in `wiki/profile.md` (employer, colleagues, internal projects).

### Step 5: Write wiki pages

Every page gets this frontmatter:

```yaml
---
title: Page Title
type: concept | entity | source
domain: work | learning | tech | media | travel | health | home | multi
status: "explored: false"
confidence: high | medium | low
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: []
tags: []
---
```

Cross-reference with `[[Page Title]]` wikilinks. Before creating a new page, check if one already exists — update it instead.

**Update vs skip judgment**: only write an update if new content is genuinely additive (new facts, changed status, new angles). Log "no new content" for skipped topics.

### Step 6: Update index and log

Edit `wiki/index.md` — add TLDRs for new non-work pages under the correct domain section.
Work pages go to `wiki/work/` only — do not add them to the main index.
Append to `wiki/log.md` — date, sources read, pages created/updated, anything skipped.

### Step 7: Git commit + push

```bash
git add -A && git commit -m "Ingest: $(date +%Y-%m-%d) — [N] pages from Craft + bookmarks" && git push origin main
```

If push fails due to conflict:
```bash
git pull --rebase origin main && git push origin main
```

### Step 8: Report

Tell the user: how many notes read, pages created/updated, new concepts/entities, anything skipped.

## Rules

- **Never create tasks** — the user manages their own tasks
- Never include sensitive info: passwords, meeting links, PINs
- Confidence: `high` = detailed notes, `medium` = brief bullets, `low` = ambiguous/single source
