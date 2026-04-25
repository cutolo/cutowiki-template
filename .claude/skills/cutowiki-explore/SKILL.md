---
name: cutowiki-explore
description: "Browse and validate wiki pages interactively. Invoke when the user says /cutowiki-explore, 'show me the wiki', 'browse my knowledge base', 'what's in my wiki', 'review wiki pages', 'what's unreviewed', 'validate pages', or wants to navigate through their compiled knowledge and mark pages as reviewed."
---

# Wiki Explore

## Process

### Step 1: Show the landscape

Read `wiki/index.md` and `wiki/log.md`. If `wiki/work/` exists and contains files, also list files in `wiki/work/concepts/`, `wiki/work/entities/`, `wiki/work/sources/`. Report:
- Total pages by section (personal wiki + work pages separately)
- How many are `explored: true` vs `explored: false` (across both)
- Most recently added pages

Note: work pages are local-only (gitignored) and not listed in index.md — scan the directory directly.

### Step 2: Navigate on request

Respond to navigation commands:
- "Show me [page name]" → read and display that page
- "Show me all concepts / entities" → list with TLDRs
- "What's unreviewed?" → list pages where `status: "explored: false"`
- "Show connections to [topic]" → Grep for `[[topic]]` across all pages

### Step 3: Validate pages

When the user confirms a page looks accurate, use Edit to change:
```
status: "explored: false"  →  status: "explored: true"
```

Never mark a page as explored without explicit user confirmation.

### Step 4: Suggest improvements

Flag: orphan pages (no incoming `[[links]]`), thin pages (under 3 points), missing cross-references.

### Step 5: Commit if changes were made

```bash
git add -A && git commit -m "Explore: validated [N] pages" && git push origin main
```
