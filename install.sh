#!/usr/bin/env bash
# install.sh - install the gauntlet skill for Claude Code or Codex
# Usage:
#   ./install.sh                    # install to ~/.claude/skills/gauntlet/
#   ./install.sh --claude           # install to ~/.claude/skills/gauntlet/
#   ./install.sh --codex            # install to ${CODEX_HOME:-$HOME/.codex}/skills/gauntlet/
#   ./install.sh --project          # install to ./.claude/skills/gauntlet/
#   ./install.sh --codex --project  # install to ./.codex/skills/gauntlet/
#   curl ... | bash                 # remote install to ~/.claude/skills/gauntlet/
#   curl ... | bash -s -- --codex   # remote install to ${CODEX_HOME:-$HOME/.codex}/skills/gauntlet/

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
REPO="vivekptnk/gauntlet"
BRANCH="main"
SKILL_FILE="skills/gauntlet/SKILL.md"
REMOTE_BASE="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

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
      printf '  (no flag)           install to ~/.claude/skills/gauntlet/\n'
      printf '  --claude            install to ~/.claude/skills/gauntlet/\n'
      printf '  --codex             install to CODEX_HOME/skills/gauntlet, or ~/.codex/skills/gauntlet when unset\n'
      printf '  --project           install to ./.claude/skills/gauntlet/\n'
      printf '  --codex --project   install to ./.codex/skills/gauntlet/\n'
      exit 0
      ;;
    *)
      printf 'Unknown flag: %s\n' "$arg" >&2
      exit 1
      ;;
  esac
done

# ---------------------------------------------------------------------------
# Determine destination
# ---------------------------------------------------------------------------
if [ "$PLATFORM" = "codex" ]; then
  PLATFORM_LABEL="Codex"
  if [ "$PROJECT_MODE" = true ]; then
    DEST_DIR=".codex/skills/gauntlet"
  else
    CODEX_ROOT="${CODEX_HOME:-${HOME}/.codex}"
    DEST_DIR="${CODEX_ROOT}/skills/gauntlet"
  fi
else
  PLATFORM_LABEL="Claude Code"
  if [ "$PROJECT_MODE" = true ]; then
    DEST_DIR=".claude/skills/gauntlet"
  else
    DEST_DIR="${HOME}/.claude/skills/gauntlet"
  fi
fi

# ---------------------------------------------------------------------------
# Detect local vs remote install
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCAL_SKILL="${SCRIPT_DIR}/${SKILL_FILE}"

if [ -f "$LOCAL_SKILL" ]; then
  INSTALL_MODE="local"
else
  INSTALL_MODE="remote"
fi

# ---------------------------------------------------------------------------
# Create destination
# ---------------------------------------------------------------------------
mkdir -p "$DEST_DIR"

# ---------------------------------------------------------------------------
# Install
# ---------------------------------------------------------------------------
if [ "$INSTALL_MODE" = "local" ]; then
  cp "$LOCAL_SKILL" "${DEST_DIR}/SKILL.md"
  printf '[gauntlet] Installed from local clone -> %s/SKILL.md\n' "$DEST_DIR"
else
  REMOTE_URL="${REMOTE_BASE}/${SKILL_FILE}"
  printf '[gauntlet] Fetching skill from %s\n' "$REMOTE_URL"

  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$REMOTE_URL" -o "${DEST_DIR}/SKILL.md"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "${DEST_DIR}/SKILL.md" "$REMOTE_URL"
  else
    printf 'Error: neither curl nor wget found. Install one and retry.\n' >&2
    exit 1
  fi

  printf '[gauntlet] Installed from remote -> %s/SKILL.md\n' "$DEST_DIR"
fi

# ---------------------------------------------------------------------------
# Verify the skill is in place and discoverable by the host skill loader
# ---------------------------------------------------------------------------
INSTALLED_SKILL="${DEST_DIR}/SKILL.md"
if [ ! -s "$INSTALLED_SKILL" ]; then
  printf '[gauntlet] ERROR: %s is missing or empty after install.\n' "$INSTALLED_SKILL" >&2
  exit 1
fi
if ! grep -q '^name:' "$INSTALLED_SKILL" || ! grep -q '^description:' "$INSTALLED_SKILL"; then
  printf '[gauntlet] ERROR: %s lacks the name:/description: frontmatter skill loaders need.\n' "$INSTALLED_SKILL" >&2
  exit 1
fi
printf '[gauntlet] Verified: SKILL.md is present with name/description frontmatter.\n'

printf '\n'
if [ "$PLATFORM" = "codex" ]; then
  printf '  Done! Ask Codex to use gauntlet in a repo to start the harness.\n'
else
  printf '  Done! Now run /gauntlet in Claude Code to start the harness.\n'
fi
printf '  Platform: %s\n' "$PLATFORM_LABEL"
printf '  Skill location: %s/SKILL.md\n' "$DEST_DIR"
printf '\n'
