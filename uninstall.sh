#!/usr/bin/env bash
# uninstall.sh — remove the gauntlet skill
# Usage:
#   ./uninstall.sh              # remove from ~/.claude/skills/gauntlet/
#   ./uninstall.sh --project    # remove from ./.claude/skills/gauntlet/

set -euo pipefail

# ---------------------------------------------------------------------------
# Parse flags
# ---------------------------------------------------------------------------
PROJECT_MODE=false
for arg in "$@"; do
  case "$arg" in
    --project)
      PROJECT_MODE=true
      ;;
    --help|-h)
      printf 'Usage: %s [--project]\n' "$0"
      printf '  (no flag)   remove from ~/.claude/skills/gauntlet/\n'
      printf '  --project   remove from ./.claude/skills/gauntlet/\n'
      exit 0
      ;;
    *)
      printf 'Unknown flag: %s\n' "$arg" >&2
      exit 1
      ;;
  esac
done

# ---------------------------------------------------------------------------
# Determine target
# ---------------------------------------------------------------------------
if [ "$PROJECT_MODE" = true ]; then
  TARGET_DIR=".claude/skills/gauntlet"
else
  TARGET_DIR="${HOME}/.claude/skills/gauntlet"
fi

# ---------------------------------------------------------------------------
# Remove
# ---------------------------------------------------------------------------
if [ ! -d "$TARGET_DIR" ]; then
  printf '[gauntlet] Nothing to remove — %s does not exist.\n' "$TARGET_DIR"
  exit 0
fi

rm -rf "$TARGET_DIR"
printf '[gauntlet] Removed %s\n' "$TARGET_DIR"
