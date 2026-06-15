# Changelog

All notable changes to gauntlet are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

---

## [Unreleased]

### Added

- **Stack-specific auditor profiles** for Python, Swift, TypeScript, and Rust under `skills/gauntlet/references/`.
- **Dry-run mode**. Requests with `--dry-run`, "dry run", or "plan only" now produce the Phase A-F plan without editing files, creating `.harness/`, running gates, or committing.
- **Harness state viewer** (`skills/gauntlet/scripts/harness_state_view.py`) renders `.harness/` state as Markdown or JSON.

### Changed

- `install.sh` now installs the full skill bundle, including references and scripts, for both local clone installs and remote one-liners.

---

## [0.2.0] - 2026-06-15

### Added

- **Codex skill support**. `install.sh --codex` installs gauntlet to `${CODEX_HOME:-$HOME/.codex}/skills/gauntlet/`, and `uninstall.sh --codex` removes that target. `make install-codex` and `make uninstall-codex` wrap the same paths.
- **Codex invocation docs**. README, CONTRIBUTING, the worked example, and the zero-install bootstrap prompt now describe using gauntlet from Codex as well as Claude Code.
- **Release workflow** (`.github/workflows/release.yml`). Pushing a `v*` tag extracts that version's `CHANGELOG.md` section and publishes a GitHub Release (built-in `gh` CLI, no third-party actions).

### Changed

- The skill now uses host-neutral orchestration language: Claude Code can use Workflow/Agent, while Codex can use available multi-agent/subagent tools or separated direct passes when subagents are unavailable.
- Tightened the twelve rules from a self-audit: Rule 3 now specifies 2 skeptics for medium+ findings with a 3rd on a split (low-severity nits logged without a panel); Rule 4 gates from a clean checkout and defines a fallback gate when a repo has no CI; Rule 11 MAINTAINER lens checks doc-to-doc consistency; Rule 12 bounds the loop with an escalate-or-defer path. `BOOTSTRAP-PROMPT.md` is named the canonical rule source.
- `install.sh` now verifies the installed `SKILL.md` exists with `name:`/`description:` frontmatter.
- CI: renamed the markdown job to "Markdown files present" (it checks presence, not links); a missing required file now fails the build; `release.yml` extracts CHANGELOG sections with a literal match and omits changelog separators from release notes.

### Fixed

- Documentation accuracy across README, CHANGELOG, CASE-STUDY, EXAMPLE, PHILOSOPHY, CONTRIBUTING: Roadmap install-script status, hero logo alt-text, bootstrap placeholder reference, consistent and unambiguous numerical-parity phrasing, accurate CI description, reconciled "Extending" guidance, complete repo inventory, and the phases diagram label.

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
