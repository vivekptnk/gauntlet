# Changelog

All notable changes to gauntlet are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

---

## [Unreleased]

---

## [0.1.0] — 2026-06-13

Initial public release.

### Added

- **Core harness skill** (`skills/gauntlet/SKILL.md`). Invoke with `/gauntlet` (optionally `/gauntlet <project goals>`) in any Claude Code session. The orchestrator self-organizes from there: writes `.harness/`, runs the six-phase sequence, gates between phases, and does not ask permission between them.
- **Twelve non-negotiable harness rules**, addressing the specific failure modes in automated agentic work: generator/evaluator separation, CI-verbatim gating, prove-tests-can-fail discipline, file ownership for parallel agents, git checkpoint discipline, docs honesty, and the final signoff panel.
- **Six-phase sequence** (A Recon+Baseline → B Audit Wave → C Fix Waves → D Build Wave → E Docs Wave → F Final Loop), each phase gated before the next begins.
- **Bootstrap prompt** (`BOOTSTRAP-PROMPT.md`). Zero-install path: paste into a fresh Claude Code session, fill the project-goals slot, and the harness runs without any skill infrastructure.
- **Install script** (`install.sh`). One-liner: `curl -fsSL https://raw.githubusercontent.com/vivekptnk/gauntlet/main/install.sh | bash`.
- **Documentation**: `docs/PHILOSOPHY.md` (the twelve rules expanded with reasoning), `docs/CASE-STUDY.md` (the mlx-kata run with four concrete caught-bug classes).
- **CI workflow** (`.github/workflows/ci.yml`). Validates skill Markdown structure and bootstrap prompt on every push.
