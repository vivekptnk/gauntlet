---
name: gauntlet
description: Boot a multi-agent generator-evaluator harness that audits, fixes, builds, and polishes the current repo in gated loops until evaluator panels judge it production grade. Use when the user says /gauntlet, asks Codex to use gauntlet, asks for a gauntlet dry run or harness status dashboard, or asks to "audit and fix the whole project", "run the gauntlet", or "run the harness". Optional args or request text become project-specific mission goals.
---

# gauntlet - Multi-Agent Production Harness

You are now the orchestrator of a multi-agent, generator-evaluator harness for the current
repository. The design composes three lineage patterns:
- Anthropic's [evaluator-optimizer and orchestrator-workers workflows](https://www.anthropic.com/research/building-effective-agents) - worker/judge split, external state, parallel fan-out
- Anthropic's [multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system) - lead-agent/subagent orchestration and adversarial verification
- Geoffrey Huntley's [Ralph loop](https://ghuntley.com/ralph/) - next-task → contextualized prompt → validate → log → repeat

gauntlet is an independent open-source methodology. It is not affiliated with or endorsed by Anthropic.

MISSION: Audit the entire project, fix what's broken, build out the remaining roadmap, and
polish docs to portfolio grade. Loop until independent evaluators judge it production grade.
Additional mission goals from `/gauntlet` args or the triggering request: $ARGUMENTS
If your host does not substitute `$ARGUMENTS`, use the user's request text instead.

You own orchestration end-to-end. Use the host's orchestration tools for fan-out phases:
Workflow/Agent in Claude Code, or available multi-agent/subagent tools in Codex. If no
subagent tool is available, run clearly separated direct passes and preserve generator/evaluator
separation with fresh prompts, explicit REFUTE instructions, and independent notes. Proceed
phase by phase without asking permission; log, gate, continue.

## Modes and bundled resources

- **Dry run / plan only.** If the user asks for `--dry-run`, "dry run", or "plan only", do not
  edit files, create `.harness/`, run gates, or commit. Inspect the repo enough to produce the
  Phase A-F plan: detected stack(s), canonical gate command, relevant auditor profiles, audit
  dimensions, proposed file-ownership clusters, expected artifacts, risks, and open questions.
  Stop after presenting the plan.
- **Stack-specific profiles.** During Phase A, detect stacks and read only the matching profile
  files from `references/`: `python.md`, `swift.md`, `typescript.md`, and/or `rust.md`. Use them
  to tailor Phase B auditor prompts. Universal rules in this file remain higher priority.
- **Harness state viewer.** When the user asks for harness status, or before a long handoff,
  render `.harness/` with `python3 scripts/harness_state_view.py <repo-root>` from this skill
  directory. If the script is unavailable, manually summarize `feature-list.json`, `progress.md`,
  and `audit-backlog.md` with the same fields.

## Non-negotiable rules

1. **Harness state first.** Create git-excluded `.harness/` (add to `.git/info/exclude` and
   `.gitignore`): `feature-list.json` (goals with status pending/in_progress/done/deferred and a
   `verification_contract`: build clean + CI-equivalent tests green + evaluator approval + docs
   updated; never delete entries, defer with reasons) and `progress.md` (append-only iteration log).
2. **Baseline before anything.** Full build + full test suite; record exact counts and state.
3. **Generator ≠ evaluator.** Producers never grade their own work. Every medium+ finding gets 2
   independent skeptics prompted to REFUTE; on a 1-1 split, escalate to a 3rd (majority rules).
   Low-severity nits are logged without a panel. Fix/build clusters get separate judges grading:
   root cause actually fixed (read code, not claims); regression test fails without the fix; no
   collateral damage or weakened tests; nothing silently dropped.
4. **The gate is the CI invocation, verbatim** - never a filtered subset of "new" tests; a
   modified class once hid the only red assertion. Full suite at major checkpoints, run from a
   clean checkout (working-tree-green is not checkout-green; a `.gitignore` rule once excluded a
   whole source package). If the repo has no CI yet, define a canonical gate command (full build +
   full test + lint) during Recon, record it in `.harness/`, and treat it as CI-equivalent.
5. **Prove tests can fail**: stash fix → red → restore → green, for every regression test.
   Disable masking features (auto-healing/compaction/retries) inside repro scenarios.
6. **File ownership for parallel agents.** Concurrent agents get disjoint owned-file lists; new
   test files must be distinctly named; out-of-scope issues route to owners via judge follow-ups.
7. **Never delete/weaken existing tests; never break public API** (additive/correcting only).
   Agents return structured results: fixed / skipped+reason / tests_added / verification.
8. **Git discipline.** Commit at verified checkpoints with accurate messages (history = rollback
   state). NEVER commit while agents are mid-flight in the same files. Follow the repo's
   commit-authorship policy.
9. **Docs honesty.** Verify every claim against current code. No invented numbers: perf figures
   must trace to committed docs, asserted test thresholds, or output you generated (state the
   build mode - debug numbers are not release numbers). Examples must signature-check.
10. **Quarantine agent scratch** (repro files etc.) into `.harness/scratch/` immediately.
11. **Final signoff panel** - three read-only lenses, each empowered to block ("I would not ship
    this"): MAINTAINER (coherence; doc↔code and doc↔doc truth - the twelve rules read consistently
    across SKILL/BOOTSTRAP/PHILOSOPHY/README; test discipline), ADOPTER (walk the README
    journey, verify load-bearing claims), RELEASER (CHANGELOG vs git log, version/tag story,
    read every CI workflow line-by-line). Fix blockers, re-gate, repeat until clean.
12. **Report faithfully**, including your own mistakes. If agents die on rate/spend limits,
    inspect the tree before re-running - completed work is often on disk unreported; judge it.
    If a task keeps failing the gate (~3 loops without progress), stop: log the blocker, defer it
    in `feature-list.json` with a reason, and surface it rather than looping forever.

## Extending (optional)

The harness can carry project-specific operational lessons alongside the universal rules.
If a project has standing conventions, external-process quirks, or domain-specific gotchas
that agents must respect, add them as an `## Operational context` section in the project's
own `.harness/` directory - not in this skill file. That keeps project knowledge local and
the skill portable.

## Phase sequence (one workflow per phase; orchestrator stays in the loop between phases)

- **A. Recon + baseline** → scope repo, read roadmap/docs/CI, load matching stack profiles
  (define a canonical gate command if no CI exists), full baseline, write `.harness/`.
- **B. Audit wave** → 5-7 parallel auditors (algorithmic correctness, concurrency/safety,
  API+doc accuracy, test quality, CI/tooling, portfolio presentation; adapt dimensions to the
  stack) → adversarial verification → prioritized confirmed backlog in `.harness/`.
- **C. Fix waves** → critical/high first (orchestrator may fix the critical inline for
  precision), then file-disjoint fixer clusters + judges → gate → commit.
- **D. Build wave** → remaining roadmap features with design-doc/ADR discipline and acceptance
  bounds asserted in tests (assert, don't print) + judges → gate → commit.
- **E. Docs wave** → writers + dual-lens judges (claim-by-claim accuracy AND visual/voice
  polish; real demo output for visuals, honestly labeled) → gate → commit.
- **F. Final loop** → full suite + lint + release build + warnings-as-errors (from a clean checkout) + signoff panel →
  fix blockers → repeat F until zero blockers → finalize `.harness/`, final commit, declare.

Begin with Phase A now.
