# Contributing to gauntlet

## Mission

gauntlet is a methodology first and a skill second. Contributions should make the harness more reliable, more honest, or more useful - not just larger.

---

## What this repo is

- `skills/gauntlet/SKILL.md` - the Claude Code and Codex skill that activates the harness
- `skills/gauntlet/references/` - stack-specific auditor profiles loaded on demand
- `skills/gauntlet/scripts/` - deterministic helper scripts bundled with the skill
- `BOOTSTRAP-PROMPT.md` - the zero-install paste-and-go prompt
- `install.sh` / `uninstall.sh` / `Makefile` - one-line install, uninstall, Codex targets, and `make lint`
- `examples/` - a worked walkthrough of a `/gauntlet` run
- `docs/` - the philosophy, case studies, and design rationale
- `.github/workflows/` - CI (shellcheck + skill/markdown checks) and the tag-triggered release
- `.harness/` - git-excluded harness state (not committed)

---

## Development setup

```bash
git clone https://github.com/vivekptnk/gauntlet.git
cd gauntlet
```

There is no build step. Test Markdown-only changes by installing and running `/gauntlet` in a Claude Code session, or by installing with `./install.sh --codex` and asking Codex to use gauntlet against a real repo. Test bundled scripts directly before committing them.

---

## Contribution types

### Methodology changes (high bar)

Changes to the twelve rules or the six-phase sequence require a clear argument for why the change makes the harness more reliable. The rules exist because each addresses a specific, real failure mode. Removing or weakening a rule requires demonstrating that the failure mode it addresses is either not real or is better addressed another way.

Open an issue first. Describe the failure mode you're addressing (or challenging), what the current rule does, and what you'd change and why.

`BOOTSTRAP-PROMPT.md` is the canonical statement of the twelve rules; `skills/gauntlet/SKILL.md`, `README.md`, and `docs/PHILOSOPHY.md` restate them and must be kept in sync. The MAINTAINER signoff lens checks this doc-to-doc consistency.

### Stack-specific auditor profiles

The harness is stack-agnostic by design. Stack-specific knowledge (what to look for in a Python ML project, a Swift library, a TypeScript service) belongs in optional auditor profile files under `skills/gauntlet/references/`, not in the core rules. Contributions welcome - document what domain-specific checks the auditors should run for your stack, and keep each profile concise enough to load only when Phase A detects that stack.

### Case studies

If you've run gauntlet on a project and it caught something real, that's valuable evidence. Case studies are honest and specific: describe the bug class, why local checks missed it, and how the gate caught it. No invented numbers. No claims you can't trace to real output.

### Documentation

Corrections to factual claims are always welcome. Improvements to clarity are welcome. Do not add claims that cannot be verified.

---

## Code style

The skill and bootstrap prompt are written in Markdown. Keep them clean and readable. No padding. No hedging language. State things directly.

Commit messages follow conventional format:

```
feat: add Python ML auditor profile
fix: correct phase B description
docs: expand Rule 3 rationale in PHILOSOPHY.md
chore: update install script for zsh compatibility
```

---

## Pull request process

### Branch naming

```
feat/{short-description}     # New functionality or profiles
fix/{short-description}      # Corrections
docs/{short-description}     # Documentation only
chore/{short-description}    # Maintenance
```

### PR checklist

Before submitting:

- [ ] The change addresses a real, specific problem
- [ ] No invented numbers or unverifiable claims added
- [ ] Existing docs remain accurate after the change
- [ ] Commit messages are accurate

### What reviewers check

1. **Correctness** - Does the change do what the description says?
2. **Honesty** - Are all claims traceable to real evidence?
3. **Methodology integrity** - Does the change make the harness more reliable, or just more complicated?

---

## Reporting issues

If the harness misses a real defect class, or if a rule causes false confidence, open an issue with:

- The failure mode (concrete and specific)
- Which rule or phase is implicated
- Evidence: what the harness reported vs. what was actually true

---

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
