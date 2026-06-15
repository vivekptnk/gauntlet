#!/usr/bin/env bash
# uninstall.sh - remove the gauntlet skill
# Usage:
#   ./uninstall.sh                    # remove from ~/.claude/skills/gauntlet/
#   ./uninstall.sh --claude           # remove from ~/.claude/skills/gauntlet/
#   ./uninstall.sh --codex            # remove from ${CODEX_HOME:-$HOME/.codex}/skills/gauntlet/
#   ./uninstall.sh --project          # remove from ./.claude/skills/gauntlet/
#   ./uninstall.sh --codex --project  # remove from ./.codex/skills/gauntlet/

set -euo pipefail

# ---------------------------------------------------------------------------
# Parse flags
# ---------------------------------------------------------------------------
PROJECT_MODE=false
PLATFORM="claude"
PLATFORM_EXPLICIT=false
for arg in "$@"; do
  case "$arg" in
    --claude)
      if [ "$PLATFORM_EXPLICIT" = true ] && [ "$PLATFORM" != "claude" ]; then
        printf 'Cannot combine --claude and --codex.\n' >&2
        exit 1
      fi
      PLATFORM="claude"
      PLATFORM_EXPLICIT=true
      ;;
    --codex)
      if [ "$PLATFORM_EXPLICIT" = true ] && [ "$PLATFORM" != "codex" ]; then
        printf 'Cannot combine --claude and --codex.\n' >&2
        exit 1
      fi
      PLATFORM="codex"
      PLATFORM_EXPLICIT=true
      ;;
    --project)
      PROJECT_MODE=true
      ;;
    --help|-h)
      printf 'Usage: %s [--claude|--codex] [--project]\n' "$0"
      printf '  (no flag)           remove from ~/.claude/skills/gauntlet/\n'
      printf '  --claude            remove from ~/.claude/skills/gauntlet/\n'
      printf '  --codex             remove from CODEX_HOME/skills/gauntlet, or ~/.codex/skills/gauntlet when unset\n'
      printf '  --project           remove from ./.claude/skills/gauntlet/\n'
      printf '  --codex --project   remove from ./.codex/skills/gauntlet/\n'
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
if [ "$PLATFORM" = "codex" ]; then
  if [ "$PROJECT_MODE" = true ]; then
    TARGET_DIR=".codex/skills/gauntlet"
  else
    CODEX_ROOT="${CODEX_HOME:-${HOME}/.codex}"
    TARGET_DIR="${CODEX_ROOT}/skills/gauntlet"
  fi
else
  if [ "$PROJECT_MODE" = true ]; then
    TARGET_DIR=".claude/skills/gauntlet"
  else
    TARGET_DIR="${HOME}/.claude/skills/gauntlet"
  fi
fi

# ---------------------------------------------------------------------------
# Remove
# ---------------------------------------------------------------------------
if [ ! -d "$TARGET_DIR" ]; then
  printf '[gauntlet] Nothing to remove - %s does not exist.\n' "$TARGET_DIR"
  exit 0
fi

rm -rf "$TARGET_DIR"
printf '[gauntlet] Removed %s\n' "$TARGET_DIR"
