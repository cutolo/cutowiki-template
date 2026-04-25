# cutowiki — Claude Code Instructions

This repo is a personal knowledge base. Claude Code is the sole operator.
Run `claude` from the repo root to interact with it.

## Repo Layout

```
wiki/                    # compiled knowledge pages (committed to git)
  index.md               # master index — one-line TLDR per page
  log.md                 # append-only operation log
  profile.md             # YOUR interest profile — edit this first
  concepts/              # ideas, frameworks, patterns
  entities/              # people, companies, tools, projects
  sources/               # one summary per raw source
  outputs/               # answers to /cutowiki queries
  syntheses/             # cross-cutting analysis
  sops/                  # repeatable processes
  work/                  # GITIGNORED — work-domain pages (local only)

raw/                     # inbox — drop anything here for next ingest
  clippings/
  ideas/
  bookmarks/
  articles/
  papers/

templates/               # page frontmatter templates
.claude/skills/          # all cutowiki skills
```

## MCP Dependencies

- **Craft MCP** — reads and writes Craft daily notes (`dailyNotes_search`, `blocks_get`, `markdown_add`)
- **keep.md MCP** — reads bookmarks and saved items for nightly ingest

Both are connected via claude.ai account settings (Settings → Integrations).
See `setup.sh` for step-by-step instructions.

**Note on Craft sub-pages:** During ingest, all sub-pages in a daily note are read,
except AI-generated ones titled "Morning Briefing", "Daily Digest", or "Weekly Digest".
User notes, Slack recaps, event notes, and calendar pages are all fair game.

**Note on MCP tool names:** In local interactive sessions, MCP tools are prefixed
`mcp__claude_ai_Craft_MCP__` and `mcp__claude_ai_Keep_md__`. In remote scheduled
routines (CCR), the prefix depends on the connector name — skills handle this automatically.

---

## Automation

cutowiki can run fully automated via Claude Code Routines (scheduled remote agents).
After setup, create 4 routines at https://claude.ai/code/routines:

| Name | Schedule (your timezone) | What it does |
|---|---|---|
| cutowiki-ingest-craft | Daily 00:00 | Reads Craft daily notes → wiki pages, git push |
| cutowiki-ingest-keepmd | Daily 00:30 | Reads keep.md saved items → wiki pages, git push |
| cutowiki-daily-summary | Tue–Sun 08:00 | Morning briefing → Craft |
| cutowiki-review-weekly | Monday 08:00 | Weekly digest → Craft |

**Before creating routines:** always run `RemoteTrigger {action: "list"}` first to avoid duplicates (duplicates cannot be deleted, only disabled).

---

## Skills

| Skill | Trigger | What it does |
|---|---|---|
| `/cutowiki` | question about knowledge | Cited answer from wiki + Craft notes |
| `/cutowiki-ingest` | ingest, update wiki | Craft notes + raw/bookmarks/ → wiki pages |
| `/cutowiki-ingest-keepmd` | import keep.md | keep.md saved items → wiki pages |
| `/cutowiki-explore` | browse, validate | Browse pages, mark reviewed |
| `/cutowiki-lint` | audit, clean up | Find duplicates, contradictions, orphans |
| `/cutowiki-review` | weekly review | Weekly digest → Craft |
| `/cutowiki-daily-summary` | morning briefing | Yesterday's highlights → Craft |

---

## Page Schema

Every wiki page uses this frontmatter:

```yaml
---
title: Page Title
type: concept | entity | source | output | synthesis | sop
domain: work | learning | tech | media | travel | health | home | multi
status: "explored: false"
confidence: high | medium | low
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: []
tags: []
---
```

`explored: false` on every AI-generated page. Only human review sets it to `true`.

## Quality Rules

- **Never create tasks** — you manage your own tasks. No task lists in any generated content.
- Never include sensitive info: passwords, meeting dial-ins, PINs
- Confidence: `high` = detailed notes, `medium` = brief bullets, `low` = ambiguous/single source
- Work domain pages go to `wiki/work/` (gitignored) — never pushed to GitHub
