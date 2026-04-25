#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WIKI_DIR="$REPO_DIR/wiki"

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║           cutowiki setup                 ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# ── 1. Check Claude Code ──────────────────────────────────────────────────────
echo "▶ Checking Claude Code..."
if ! command -v claude &>/dev/null; then
  echo "  ✗ Claude Code not found."
  echo "    Install it: https://claude.ai/code"
  exit 1
fi
echo "  ✓ Claude Code found: $(claude --version 2>/dev/null || echo 'installed')"

# ── 2. Check git ──────────────────────────────────────────────────────────────
echo ""
echo "▶ Checking git..."
if ! command -v git &>/dev/null; then
  echo "  ✗ git not found. Install Xcode Command Line Tools: xcode-select --install"
  exit 1
fi
echo "  ✓ git found"

# ── 3. Ensure directory structure ─────────────────────────────────────────────
echo ""
echo "▶ Creating directory structure..."
mkdir -p \
  "$WIKI_DIR/concepts" \
  "$WIKI_DIR/entities" \
  "$WIKI_DIR/sources" \
  "$WIKI_DIR/outputs" \
  "$WIKI_DIR/syntheses" \
  "$WIKI_DIR/sops" \
  "$WIKI_DIR/work" \
  "$REPO_DIR/raw/clippings" \
  "$REPO_DIR/raw/ideas" \
  "$REPO_DIR/raw/bookmarks" \
  "$REPO_DIR/raw/articles" \
  "$REPO_DIR/raw/papers"
echo "  ✓ Directory structure ready"

# ── 4. Check profile.md ───────────────────────────────────────────────────────
echo ""
echo "▶ Checking wiki/profile.md..."
if grep -q "\[Interest 1\]" "$WIKI_DIR/profile.md" 2>/dev/null; then
  echo "  ⚠ wiki/profile.md still has placeholder content."
  echo "    Edit it before running your first ingest — it controls everything."
else
  echo "  ✓ wiki/profile.md looks configured"
fi

# ── 5. MCP setup instructions ─────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════"
echo "  MCP SETUP  (manual — takes ~2 minutes)"
echo "══════════════════════════════════════════════"
echo ""
echo "You need two MCP integrations connected to your claude.ai account:"
echo ""
echo "  1. Craft MCP  ──────────────────────────────"
echo "     Required for: reading/writing Craft daily notes"
echo "     → Open: https://www.craft.do/integrations"
echo "        or search 'Craft' in https://claude.ai/settings/integrations"
echo "     → Click Connect, authorize with your Craft account"
echo ""
echo "  2. keep.md MCP  ────────────────────────────"
echo "     Required for: ingesting bookmarks from keep.md (free tool)"
echo "     → Open: https://keep.md"
echo "        or search 'keep.md' in https://claude.ai/settings/integrations"
echo "     → Click Connect, authorize with your keep.md account"
echo ""
echo "  Both MCPs work through your claude.ai account — no local install needed."
echo ""
echo "══════════════════════════════════════════════"
echo ""

# ── 6. Git remote check ───────────────────────────────────────────────────────
echo "▶ Checking git remote..."
if git -C "$REPO_DIR" remote get-url origin &>/dev/null; then
  echo "  ✓ Remote configured: $(git -C "$REPO_DIR" remote get-url origin)"
else
  echo "  ⚠ No git remote set. To enable nightly auto-push, run:"
  echo "    git remote add origin https://github.com/YOUR_USERNAME/cutowiki.git"
  echo "    git push --set-upstream origin main"
fi

# ── 7. Done ───────────────────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════"
echo "  NEXT STEPS"
echo "══════════════════════════════════════════════"
echo ""
echo "  1. Edit wiki/profile.md with your interests (critical)"
echo "  2. Connect Craft + keep.md MCPs (see above)"
echo "  3. Run: claude"
echo "  4. Try: /cutowiki-ingest   (imports your Craft notes)"
echo "  5. Try: /cutowiki-ingest-keepmd   (imports your keep.md bookmarks)"
echo "  6. Optional: set up automated routines at https://claude.ai/code/routines"
echo ""
echo "  Docs → README.md"
echo ""
