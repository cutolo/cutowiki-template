---
name: cutowiki-daily-summary
description: "Write a short morning briefing to today's Craft daily note summarizing yesterday's ingested content. Invoke when the user says /cutowiki-daily-summary, 'morning briefing', 'daily summary', 'what happened yesterday in my wiki', or when triggered automatically on Tue–Sun mornings at 08:00."
---

# Daily Summary

Write a concise morning briefing to today's Craft daily note. Runs automatically Tue–Sun at 08:00 (your timezone); Monday uses the weekly digest instead.

## Process

### Step 1: Read yesterday's wiki activity

Read `wiki/log.md` — find entries from yesterday. Note which pages were created or updated.

Read up to 5 of those pages for context (check both `wiki/` and `wiki/work/` if it exists). When reading bookmark or article source pages, note URLs of the most relevant items.

### Step 2: Check previous briefings for already-surfaced items

Use `dailyNotes_search` for the last 3 days. For each note found, use `blocks_get` to extract any "On the radar" sections. Collect all bullet points — these should NOT be repeated unless there is a concrete new development.

### Step 3: Read yesterday's Craft note

Use `dailyNotes_search` for yesterday's date, then `blocks_get` with `format: "markdown"`, `maxDepth: -1`. Traverse any sub-pages found.

**Strip AI-generated sections before reading:** skip sub-pages titled "Morning Briefing", "Daily Digest", or "Weekly Digest". Only read what the user actually wrote.

### Step 4: Fetch keep.md highlights

Use the keep.md **`list_items`** tool with:
- `since`: 48 hours ago (ISO timestamp)
- `limit`: 20
- `includeContent`: false

> **Tool name note:** base name is `list_items`. Local sessions: `mcp__claude_ai_Keep_md__list_items`; remote CCR: prefix depends on connector name — check available tools if needed.

For each item that looks relevant, call the keep.md **`get_item`** tool with `includeContent: true` to get the full summary. Score against `wiki/profile.md` interest profile, then sort by `createdAt` descending — items saved in the last 24 hours rank above equally-scored older ones. Pick 2–3 highest-signal items for the **Interesting** section. Skip news recaps, job listings, social noise.

For newsletter items (tag: `email`): extract individual embedded links from the content, score each independently, surface the best 1–2 as separate bullets. Credit as `[Newsletter Name]`.

### Step 5: Scan open tasks for anything slipping

Use `tasks_get` with `scope: "active"`, then `scope: "upcoming"`, then `scope: "inbox"`. Scan for:
- Tasks with a `scheduleDate` in the past that are not done (overdue)
- Tasks that look stale or forgotten based on their description

**Do NOT create, modify, or complete any tasks.** Read only. Surface at most 1–2 items under "On the radar" if genuinely concerning. Skip if nothing stands out.

### Step 6: Check for existing briefing and replace if found

Before writing, read today's note: use `blocks_get` with `date: "today"`, `format: "json"`, `maxDepth: 1`.

Scan top-level blocks for any `page` type block whose title starts with "Morning Briefing". If found, delete it with `blocks_delete` using its block ID.

### Step 7: Write briefing to today's Craft note

Use `markdown_add` with `position: "start"` and `date: "today"`. Wrap in a `<page>` block:

```markdown
<page><pageTitle>Morning Briefing — [weekday, date]</pageTitle><content>
### Work
- [work project updates, colleague mentions — if any]

### Summary
- [user's own notes: personal life, travel, home, health, misc — if any]

### Interesting
- [2–3 high-signal keep.md picks with URLs — articles, threads, newsletters]

### On the radar
- [overdue tasks or open threads that need attention — max 2, read-only]
</content></page>
```

Only include sections that have content — omit empty sections entirely. **Max 2–3 bullets per section.** Max 150 words total. Write all content in English.

**Links**: always include the URL inline — e.g. `- "Article title" by Author — https://...`

**Images**: if an item has a cover image URL, embed it as `![](url)` on its own line.

If yesterday had no activity at all, write nothing rather than a placeholder.

## Rules

- **Never create tasks** — the user manages their own tasks
- **Never repeat "On the radar" items from previous briefings** unless something new happened
- No git commit needed — writes only to Craft
- Keep it tight: this is a glance, not a report
- If Craft MCP is unavailable, exit silently
