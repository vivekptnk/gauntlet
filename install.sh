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
REPO="${GAUNTLET_REPO:-vivekptnk/gauntlet}"
BRANCH="${GAUNTLET_BRANCH:-main}"
SKILL_DIR="${GAUNTLET_SKILL_DIR:-skills/gauntlet}"
ARCHIVE_URL="${GAUNTLET_ARCHIVE_URL:-https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz}"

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
LOCAL_SKILL_DIR="${SCRIPT_DIR}/${SKILL_DIR}"

if [ -f "${LOCAL_SKILL_DIR}/SKILL.md" ]; then
  INSTALL_MODE="local"
else
  INSTALL_MODE="remote"
fi

# ---------------------------------------------------------------------------
# Create staging directory
# ---------------------------------------------------------------------------
TMP_DIR=""
STAGE_DIR="$(mktemp -d)"
cleanup() {
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
  fi
  if [ -n "$STAGE_DIR" ] && [ -d "$STAGE_DIR" ]; then
    rm -rf "$STAGE_DIR"
  fi
}
trap cleanup EXIT

# ---------------------------------------------------------------------------
# Install
# ---------------------------------------------------------------------------
if [ "$INSTALL_MODE" = "local" ]; then
  cp -R "${LOCAL_SKILL_DIR}/." "$STAGE_DIR/"
  INSTALL_SOURCE="local clone"
else
  TMP_DIR="$(mktemp -d)"
  ARCHIVE_PATH="${TMP_DIR}/gauntlet.tar.gz"
  ARCHIVE_ROOT="${REPO#*/}-${BRANCH}"
  REMOTE_SKILL_DIR="${TMP_DIR}/${ARCHIVE_ROOT}/${SKILL_DIR}"

  printf '[gauntlet] Fetching skill bundle from %s\n' "$ARCHIVE_URL"

  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$ARCHIVE_URL" -o "$ARCHIVE_PATH"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$ARCHIVE_PATH" "$ARCHIVE_URL"
  else
    printf 'Error: neither curl nor wget found. Install one and retry.\n' >&2
    exit 1
  fi

  if ! command -v tar >/dev/null 2>&1; then
    printf 'Error: tar not found. Install tar and retry.\n' >&2
    exit 1
  fi

  tar -xzf "$ARCHIVE_PATH" -C "$TMP_DIR"
  if [ ! -d "$REMOTE_SKILL_DIR" ]; then
    printf 'Error: expected skill directory not found in archive: %s\n' "$SKILL_DIR" >&2
    exit 1
  fi

  cp -R "${REMOTE_SKILL_DIR}/." "$STAGE_DIR/"
  INSTALL_SOURCE="remote"
fi

# ---------------------------------------------------------------------------
# Verify the skill is in place and discoverable by the host skill loader
# ---------------------------------------------------------------------------
STAGED_SKILL="${STAGE_DIR}/SKILL.md"
if [ ! -s "$STAGED_SKILL" ]; then
  printf '[gauntlet] ERROR: %s is missing or empty after install.\n' "$STAGED_SKILL" >&2
  exit 1
fi
if ! grep -q '^name:' "$STAGED_SKILL" || ! grep -q '^description:' "$STAGED_SKILL"; then
  printf '[gauntlet] ERROR: %s lacks the name:/description: frontmatter skill loaders need.\n' "$STAGED_SKILL" >&2
  exit 1
fi

mkdir -p "$(dirname "$DEST_DIR")"
rm -rf "$DEST_DIR"
mv "$STAGE_DIR" "$DEST_DIR"
STAGE_DIR=""

printf '[gauntlet] Installed from %s -> %s\n' "$INSTALL_SOURCE" "$DEST_DIR"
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
