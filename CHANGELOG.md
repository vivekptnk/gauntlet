# Changelog

All notable changes to gauntlet are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

---

## [Unreleased]

### Added

- **Release workflow** (`.github/workflows/release.yml`). Pushing a `v*` tag extracts that version's `CHANGELOG.md` section and publishes a GitHub Release (built-in `gh` CLI, no third-party actions).

---

## [0.1.0] - 2026-06-13

Initial public release.

### Added

- **Core harness skill** (`skills/gauntlet/SKILL.md`). Invoke with `/gauntlet` (optionally `/gauntlet <project goals>`) in any Claude Code session. The orchestrator self-organizes from there: writes `.harness/`, runs the six-phase sequence, gates between phases, and does not ask permission between them.
- **Twelve non-negotiable harness rules**, addressing the specific failure modes in automated agentic work: generator/evaluator separation, CI-verbatim gating, prove-tests-can-fail discipline, file ownership for parallel agents, git checkpoint discipline, docs honesty, and the final signoff panel.
- **Six-phase sequence** (A Recon+Baseline → B Audit Wave → C Fix Waves → D Build Wave → E Docs Wave → F Final Loop), each phase gated before the next begins.
- **Bootstrap prompt** (`BOOTSTRAP-PROMPT.md`). Zero-install path: paste into a fresh Claude Code session, fill the project-goals slot, and the harness runs without any skill infrastructure.
- **Install script** (`install.sh`). One-liner: `curl -fsSL https://raw.githubusercontent.com/vivekptnk/gauntlet/main/install.sh | bash`.
- **Uninstall script** (`uninstall.sh`) and **Makefile** (`make install` / `make uninstall` / `make lint`).
- **Documentation**: `docs/PHILOSOPHY.md` (the twelve rules expanded with reasoning), `docs/CASE-STUDY.md` (the MLX numerical-parity port run with four concrete caught-bug classes).
- **CI workflow** (`.github/workflows/ci.yml`). On every push and pull request to `main`: shellchecks `install.sh`/`uninstall.sh`, verifies the skill frontmatter has `name:`/`description:`, and checks that the key Markdown files exist and are non-empty.
