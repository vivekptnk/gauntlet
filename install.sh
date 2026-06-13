#!/usr/bin/env bash
# install.sh - install the gauntlet skill for Claude Code
# Usage:
#   ./install.sh              # install to ~/.claude/skills/gauntlet/  (user-wide)
#   ./install.sh --project    # install to ./.claude/skills/gauntlet/  (project-local)
#   curl ... | bash           # remote install to ~/.claude/skills/gauntlet/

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
for arg in "$@"; do
  case "$arg" in
    --project)
      PROJECT_MODE=true
      ;;
    --help|-h)
      printf 'Usage: %s [--project]\n' "$0"
      printf '  (no flag)   install to ~/.claude/skills/gauntlet/\n'
      printf '  --project   install to ./.claude/skills/gauntlet/\n'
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
if [ "$PROJECT_MODE" = true ]; then
  DEST_DIR=".claude/skills/gauntlet"
else
  DEST_DIR="${HOME}/.claude/skills/gauntlet"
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
# Verify the skill is in place and discoverable by Claude Code
# ---------------------------------------------------------------------------
INSTALLED_SKILL="${DEST_DIR}/SKILL.md"
if [ ! -s "$INSTALLED_SKILL" ]; then
  printf '[gauntlet] ERROR: %s is missing or empty after install.\n' "$INSTALLED_SKILL" >&2
  exit 1
fi
if ! grep -q '^name:' "$INSTALLED_SKILL" || ! grep -q '^description:' "$INSTALLED_SKILL"; then
  printf '[gauntlet] ERROR: %s lacks the name:/description: frontmatter Claude Code needs to load it.\n' "$INSTALLED_SKILL" >&2
  exit 1
fi
printf '[gauntlet] Verified: SKILL.md is present with name/description frontmatter.\n'

printf '\n'
printf '  Done! Now run /gauntlet in Claude Code to start the harness.\n'
printf '  Skill location: %s/SKILL.md\n' "$DEST_DIR"
printf '\n'
