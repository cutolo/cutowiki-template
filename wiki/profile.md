---
title: Interest Profile
type: sop
domain: multi
status: "explored: true"
confidence: high
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: []
tags: [meta, profile]
---

# Interest Profile

This file controls what the ingest skills keep, expand, or skip.
Edit it to match your actual interests — it is the single source of truth for all filtering decisions.

---

## Core Interests
*Deep coverage. Full wiki pages. Confidence: high/medium.*

- **[Interest 1]** — e.g. Design systems, product design, typography
- **[Interest 2]** — e.g. AI tools, LLMs, developer workflows
- **[Interest 3]** — e.g. Music production, a specific genre or practice

## Secondary Interests
*Brief entries. Source-page bullets only. Confidence: medium.*

- **[Interest A]** — e.g. Architecture, urbanism
- **[Interest B]** — e.g. Finance, investing
- **[Interest C]** — e.g. Health, nutrition

## Light Interests
*Surface only if exceptional. Confidence: low.*

- **[Interest X]** — e.g. Politics (skip news recaps, keep long-form analysis only)
- **[Interest Y]** — e.g. Sports

## Always Skip
Regardless of topic match:
- News recaps and daily briefings
- Job listings and event announcements
- Product pages and portfolios (unless exceptional)
- Social media noise (low-context posts, engagement bait)
- Generic tutorials and "top 10" lists

---

## Work Domain Signals
*Pages with these signals go to `wiki/work/` (gitignored, not pushed to GitHub).*

List your employer, team name, internal project names, and colleagues here so the ingest skill can route them correctly:

- Employer / company name
- Key colleagues (first name is enough)
- Internal project names or codenames
- Internal tools or systems

---

## Domain Definitions
Customize these labels or add your own:

| Domain | What it covers |
|---|---|
| `work` | Professional work — goes to `wiki/work/` (gitignored) |
| `learning` | Concepts to absorb — your default personal domain |
| `tech` | Coding, AI tools, dev workflows |
| `media` | Movies, music, games, art (consumption) |
| `travel` | Trips, places, itineraries |
| `health` | Food, exercise, wellbeing |
| `home` | Home projects |
| `multi` | Sources spanning multiple domains |
