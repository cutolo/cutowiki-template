# cutowiki

A personal knowledge base that runs inside [Claude Code](https://claude.ai/code). It reads your [Craft](https://www.craft.do) daily notes and [keep.md](https://keep.md) bookmarks every night, builds a structured wiki, and delivers a morning briefing to your Craft notes every day — all automatically, all free.

---

## What it does

- **Nightly ingest** — reads your Craft daily notes and keep.md bookmarks, filters for what matters, and writes structured wiki pages
- **Morning briefing** — every morning (Tue–Sun) a short digest appears in your Craft daily note: what happened at work, your personal notes, interesting reads from your bookmarks, and any tasks slipping
- **Weekly digest** — every Monday, a richer summary of the full week
- **On-demand queries** — ask `/cutowiki what do I know about X` and get a cited answer from your own notes

Everything runs on Claude Code + two free integrations. No servers, no subscriptions beyond what you already use.

---

## Requirements

- [Claude Code](https://claude.ai/code) — the AI coding agent (free tier works)
- [Craft](https://www.craft.do) — for daily notes (free plan works)
- [keep.md](https://keep.md) — for bookmark ingestion (free)
- A GitHub account — to store and sync your wiki

---

## Installation

### 1. Clone this repo

```bash
git clone https://github.com/YOUR_USERNAME/cutowiki.git ~/Developer/wiki
cd ~/Developer/wiki
```

Or click **Use this template** on GitHub to create your own copy first.

### 2. Run setup

```bash
chmod +x setup.sh && ./setup.sh
```

The script checks dependencies, creates the directory structure, and walks you through the two MCP integrations below.

### 3. Connect Craft MCP

1. Go to [claude.ai/settings/integrations](https://claude.ai/settings/integrations)
2. Search for **Craft** and click Connect
3. Authorize with your Craft account

This gives Claude Code read/write access to your Craft daily notes.

### 4. Connect keep.md MCP

1. Go to [claude.ai/settings/integrations](https://claude.ai/settings/integrations)
2. Search for **keep.md** and click Connect
3. Authorize with your keep.md account

This gives Claude Code access to your saved bookmarks and newsletters.

### 5. Edit your interest profile

Open `wiki/profile.md` and replace the placeholder content with your actual interests. This file controls everything — what gets kept, what gets expanded, what gets skipped.

```
wiki/profile.md → your interests, your work signals, your domain labels
```

### 6. Run your first ingest

```bash
cd ~/Developer/wiki && claude
```

Then type:
```
/cutowiki-ingest
```

Claude will read your last 7 days of Craft notes and build your first wiki pages.

---

## Skills (slash commands)

| Command | What it does |
|---|---|
| `/cutowiki` | Ask a question — get a cited answer from your notes |
| `/cutowiki-ingest` | Import Craft daily notes + raw/bookmarks/ into the wiki |
| `/cutowiki-ingest-keepmd` | Import keep.md bookmarks into the wiki |
| `/cutowiki-daily-summary` | Write today's morning briefing to Craft |
| `/cutowiki-review` | Write this week's digest to Craft |
| `/cutowiki-explore` | Browse and validate wiki pages |
| `/cutowiki-lint` | Audit for duplicates, orphans, broken links |

---

## Automation (optional)

Set up 4 scheduled agents at [claude.ai/code/routines](https://claude.ai/code/routines) to run everything hands-free:

| Routine | Schedule | What it does |
|---|---|---|
| cutowiki-ingest-craft | Daily 00:00 | Craft notes → wiki + git push |
| cutowiki-ingest-keepmd | Daily 00:30 | keep.md bookmarks → wiki + git push |
| cutowiki-daily-summary | Tue–Sun 08:00 | Morning briefing → Craft |
| cutowiki-review-weekly | Monday 08:00 | Weekly digest → Craft |

Each routine uses the corresponding skill above. Set the working directory to your repo path and the prompt to the skill name (e.g. `/cutowiki-ingest`).

---

## How the wiki is structured

```
wiki/
  profile.md       ← edit this first
  index.md         ← auto-maintained master index
  log.md           ← append-only operation log
  concepts/        ← ideas, frameworks, patterns
  entities/        ← people, companies, tools
  sources/         ← one page per source (daily note, bookmark batch)
  outputs/         ← answered queries
  work/            ← GITIGNORED — work domain pages stay local

raw/               ← drop .md files here for manual ingest
  bookmarks/
  articles/
  clippings/
```

Work-domain content (detected via signals in `wiki/profile.md`) goes to `wiki/work/` which is gitignored — it stays on your machine and never gets pushed to GitHub.

---

## Page format

Every wiki page uses standard frontmatter:

```yaml
---
title: Page Title
type: concept | entity | source | output
domain: learning | tech | media | travel | health | home | work | multi
status: "explored: false"
confidence: high | medium | low
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: []
tags: []
---
```

Pages link to each other with `[[Page Title]]` wikilinks.

---

## Privacy

- Your wiki lives in your own GitHub repo — you control visibility
- Work-domain pages are gitignored and never leave your machine
- The Claude Code agent only reads what you point it at

---

## License

MIT — do whatever you want with it.
