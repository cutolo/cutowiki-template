---
name: cutowiki-review
description: "Write a weekly digest to Craft summarizing the most interesting content from the past 7 days. Invoke when the user says /cutowiki-review, 'write my weekly review', 'summarize the week', 'what happened this week', or on Monday mornings via the cron trigger."
---

# Wiki Review

## Process

### Step 1: Read Craft daily notes (last 7 days)

Use `dailyNotes_search` with `regexps: [".*"]` for the past 7 days. For each note, use `blocks_get` with `format: "markdown"`, `maxDepth: -1`. Traverse sub-pages (skip AI-generated ones titled "Morning Briefing", "Daily Digest", or "Weekly Digest"; read user notes and Slack recaps).

### Step 2: Read recent wiki pages

Read `wiki/log.md` to see what was created or updated in the last 7 days. Read those pages for context (check both `wiki/` and `wiki/work/` if present).

### Step 3: Fetch keep.md highlights (last 7 days)

Use the keep.md **`list_items`** tool with:
- `since`: 7 days ago (ISO timestamp)
- `limit`: 50
- `includeContent`: false

> **Tool name note:** base name is `list_items`. Local sessions: `mcp__claude_ai_Keep_md__list_items`; remote CCR: prefix depends on connector name — check available tools if needed.

For each relevant item, call the keep.md **`get_item`** tool with `includeContent: true`. Score against `wiki/profile.md`, then sort by `createdAt` descending — items saved in the last 2–3 days rank above equally-scored older ones from the 7-day window. Pick the top 3–5 highest-signal items for the **Interesting** section. Skip news recaps, job listings, social noise.

For newsletter items (tag: `email`): extract embedded links, score each independently, surface the best as separate bullets. Credit as `[Newsletter Name]`.

### Step 4: Scan open tasks for anything slipping

Use `tasks_get` with `scope: "active"`, `scope: "upcoming"`, and `scope: "inbox"`. Identify:
- Tasks with a past `scheduleDate` that are not done (overdue)
- Tasks that appear stale — no recent progress, vague description, possibly forgotten

**Do NOT create, modify, or complete any tasks.** Read only. Surface in the "On the radar" section if genuinely concerning (max 3 items).

### Step 5: Synthesize

Group content into the four sections:

- **Work** — work projects, org changes, colleagues
- **Summary** — personal life: taxes, travel plans, home projects, health, admin
- **Interesting** — top keep.md picks: design articles, AI, concepts, reads, newsletters
- **On the radar** — overdue or forgotten tasks + open threads that need follow-up next week

Apply editorial judgment: skip routine logistics, one-off admin. Focus on signal.

### Step 6: Check for existing digest and replace if found

Before writing, read today's note: use `blocks_get` with `date: "today"`, `format: "json"`, `maxDepth: 1`.

Scan top-level blocks for any `page` type block whose title starts with "Weekly Digest". If found, delete it with `blocks_delete` using its block ID.

### Step 7: Write digest to Craft

Use `markdown_add` with `position: "start"` and `date: "today"`. Wrap in a `<page>` block:

```markdown
<page><pageTitle>Weekly Digest — [Mon DD – Sun DD]</pageTitle><content>
### Work
- [key work events, project updates, open threads]

### Summary
- [personal life highlights, upcoming things to handle]

### Interesting
- [3–5 keep.md picks worth remembering — with URLs and images where available]

### On the radar
- [overdue/forgotten tasks + 2–3 threads to follow up next week]
</content></page>
```

Only include sections that have content — omit empty ones. **Max 2–3 bullets per section.** Max 350 words total.

**Links**: always include the URL inline for any article, bookmark, or newsletter item.

**Images**: if an item has a cover image URL, embed it as `![](url)` on its own line.

### Step 8: Report

Print to stdout: `"Weekly digest written: [date range] — [N categories with content]"`

## Rules

- **Never create tasks** — the user manages their own tasks
- No git commit needed — writes only to Craft
- Less is more: only high-signal items
- If Craft MCP is unavailable, print the error and exit
