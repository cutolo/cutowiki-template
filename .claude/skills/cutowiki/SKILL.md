---
name: cutowiki
description: "Ask questions to your personal knowledge base and get cited answers. Invoke whenever the user says /cutowiki, /cutowiki-query, 'what do I know about X', 'search my notes', 'what have I written about', 'ask the wiki', or asks any question that should be answered from personal notes rather than general knowledge — even if the user doesn't say 'wiki' explicitly."
---

# Wiki Query

## Process

### Step 1: Read the index

Read `wiki/index.md` to scan available pages and their TLDRs.

If `wiki/work/` exists and contains files, also scan it directly:
- Read filenames in `wiki/work/concepts/`, `wiki/work/entities/`, `wiki/work/sources/`
- These are local-only work pages (gitignored) — they are valid sources, just not in the main index

### Step 2: Read relevant pages

Based on the index and the work/ scan, read 3–7 relevant wiki pages (from either location). Also search Craft daily notes for fresh un-ingested content:

```
dailyNotes_search(startDate: "...", endDate: "today", regexps: ["keyword"])
```

### Step 3: Synthesize answer

- Lead with wiki knowledge, clearly cited
- Supplement with general knowledge only if needed, and label it as such
- Cite sources with `[[Page Title]]` for wiki pages, date for daily notes
- Flag gaps — if something's missing from the wiki, say so

### Step 4: File the answer

Write to `wiki/outputs/[slug].md`:

```yaml
---
title: "Q: [question]"
type: output
domain: [best matching domain]
status: "explored: false"
created: YYYY-MM-DD
tags: []
---
```

Update `wiki/index.md` (Outputs section) and append to `wiki/log.md`.

### Step 5: Git commit + push

```bash
git add -A && git commit -m "Query: [short question]" && git push origin main
```

## Rules

- Every filed answer makes future queries richer — always file it
- If the query reveals missing context, suggest running /cutowiki-ingest
