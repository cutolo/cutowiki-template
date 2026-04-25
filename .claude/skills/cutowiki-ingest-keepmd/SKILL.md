---
name: cutowiki-ingest-keepmd
description: "Read new items saved in keep.md and ingest them into the wiki. Invoke when the user says /cutowiki-ingest-keepmd, 'import my keep.md', 'ingest bookmarks from keep', or when triggered by the nightly cron (~00:30)."
---

# Keep.md Ingest

Reads items recently saved in keep.md, filters for relevance, and writes wiki source pages.

## Process

### Step 1: Fetch recent keep.md items

Use the keep.md **`list_items`** tool with:
- `since`: ISO timestamp — 24 hours ago for automated runs, 7 days ago for manual runs
- `limit`: 50
- `includeContent`: false (get IDs first, fetch content selectively)

> **Tool name note:** The base tool name is `list_items`. In local sessions the full name is `mcp__claude_ai_Keep_md__list_items`; in remote CCR it depends on the connector name. Check available MCP tools if the known name fails.

For each item returned, note: id, title, URL, type, date saved, tags.

If the MCP is unavailable or returns an error, exit silently and log `keep.md MCP unavailable` to `wiki/log.md`.

### Step 2: Read current wiki state and interest profile

Read `wiki/index.md` to check what already exists. Skip items whose URL or title already appears in the wiki.

Read `wiki/profile.md` for interest filters and relevance scoring.

### Step 3: Filter and score for relevance

Apply the interest profile from `wiki/profile.md`:

- **Core Interests** → deep coverage, full wiki page possible, confidence: high/medium
- **Secondary Interests** → brief entry in the source page, confidence: medium
- **Peripheral** → skip unless exceptional

**Hard skips** regardless of category: news recaps, job listings, event announcements, product pages, portfolios, social media noise, generic tutorials.

Target 3–8 high-signal items per run. Quality over quantity.

### Step 4: Fetch full content for kept items

For each item that passed the filter, call the keep.md **`get_item`** tool with `id` and `includeContent: true`. (Full name in local sessions: `mcp__claude_ai_Keep_md__get_item`.)

**Special handling for newsletters:** newsletters contain multiple embedded links. After fetching full content:
1. Extract individual article links mentioned in the body
2. Score each embedded link against the interest profile independently
3. High-signal embedded links become separate bullets
4. Credit as: `[Newsletter Name] via keep.md`

### Step 5: Write wiki pages

Group items by domain into source pages:

```
wiki/sources/keepmd-[YYYY-MM-DD].md   ← default, domain: multi
wiki/work/sources/keepmd-[YYYY-MM-DD].md  ← if item is work domain
```

Frontmatter:
```yaml
---
title: "keep.md: [date]"
type: source
domain: multi | learning | tech | ...
status: "explored: false"
confidence: medium
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: ["keep.md"]
tags: []
---
```

### Step 6: Update index and log

Edit `wiki/index.md` — add the new source page under the appropriate domain section (or **Multi-domain Sources** if mixed).

Append to `wiki/log.md` — date, items fetched, items kept (and why), newsletters expanded, pages created.

### Step 7: Git commit + push

```bash
git add -A && git commit -m "Ingest: $(date +%Y-%m-%d) — keep.md [N] items" && git push origin main
```

## Rules

- **Never create tasks** — the user manages their own tasks
- Never fabricate content; if an item has no notes and the URL can't be fetched, capture title + URL only
- Confidence cap: `medium` unless item has rich annotations or matches a Core Interest with full content
- If all items are already in the wiki, write nothing and exit silently
- Newsletters: always expand for embedded links — the wrapper summary alone is low-signal
