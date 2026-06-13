# gauntlet - Philosophy

*Why each of the twelve rules exists.*

---

## The core insight

An AI agent that generates code and then grades its own work is not a quality gate - it is a rubber stamp. The agent's prior is that the work is correct (it just wrote it), its evaluation lens is contaminated by the same reasoning that produced the artifact, and its incentive is to confirm, not to find. gauntlet's entire structure is built around one refusal: the producer must never be the judge.

This is not a novel idea. It mirrors how serious human engineering works: authors don't sign off on their own PRs, test suites are written before or alongside code rather than after to validate a known outcome, and final audits are conducted by people with a mandate to find problems, not to pronounce things clean.

What gauntlet adds is a structured, repeatable way to enforce that separation across a multi-agent AI workflow.

---

## The twelve rules, expanded

### Rule 1 - Harness state first

*Create `.harness/feature-list.json` and `progress.md` before any work.*

The loop is only reliable if its state is external. An agent that tracks goals in its context window loses them when the context window fills, when the session restarts, or when a subagent finishes and reports back. Writing state to disk immediately - before touching any source file - means the harness can be inspected, resumed, and audited independently of any running agent.

`feature-list.json` entries carry a `verification_contract`: the exact conditions under which a goal counts as done. "Build clean + CI-equivalent tests green + evaluator approval + docs updated" is not the same as "I think it's fixed." The contract forces specificity. Entries are never deleted - only deferred with reasons - so the history of what was tried and why it was abandoned is preserved.

`progress.md` is append-only. Every iteration adds a record: what ran, what the verifier said, what changed, what was learned. This is the audit trail that lets you trust the final result.

### Rule 2 - Baseline before anything

*Run the full build and test suite. Record the exact green/red state and test count before any change.*

You cannot know whether a fix regressed something if you don't know what was passing before you started. "The tests pass" is only meaningful if you know which tests were passing before, and how many. A baseline is the reference point against which every subsequent gate is compared.

This rule also surfaces hidden pre-existing failures that, if left unrecorded, look like regressions caused by later work. Baseline first means you know the starting state.

### Rule 3 - Generator ≠ evaluator

*Producers never grade their own work. Every medium+ finding gets 2 independent skeptics prompted to REFUTE (a 3rd breaks a split); low-severity nits are logged without a panel. Every fix gets a separate judge.*

This is the central rule. The generator and the evaluator must be separate agents with separate prompts, separate context, and no shared reasoning state. The evaluator is explicitly prompted to REFUTE - to look for why the finding is wrong, why the fix is insufficient, why the test is not actually testing what it claims to test.

Majority rules across the skeptics. Two verifiers is the floor, but two cannot produce a majority on a 1-1 split, so a split escalates to a third whose vote decides. A finding that survives independent REFUTE attempts is far more reliable than one a single agent assessed while already primed to confirm it. Low-severity nits - pure polish, no risk if wrong - are logged without a panel; the verifier cost is not worth it.

The judge for a fix has concrete grading criteria:
- Root cause actually fixed (read the code, not the claim)
- Regression test exists and fails without the fix
- No collateral damage or weakened tests
- Nothing silently dropped

Each criterion is independently checkable. "Root cause fixed" requires the judge to read the code and trace the fix to the original failure mode - not accept a summary. "Regression test fails without the fix" requires the stash-red-restore-green discipline of Rule 5.

### Rule 4 - The gate is CI, verbatim

*Never gate on a filtered subset. Run exactly what CI runs, from a clean checkout, plus the full suite at major checkpoints. If there is no CI, define a canonical gate command first.*

A filtered subset gate is a lie. It gives you confidence about the subset you ran and no information about everything else. This rule exists because of a real failure: a modified test class once hid the only red assertion from a filtered gate. The gate looked green. The code was broken. The filter was wrong.

"Verbatim" means: the same invocation, the same flags, the same test targets that CI runs. No skipping slow tests to save time at a checkpoint. No running only the test files you touched. The gate is only reliable if it is the same gate everywhere.

The gate also runs from a clean checkout, not the working tree. Working-tree-green is not the same as checkout-green: a `.gitignore` rule once excluded an entire source package, so every local test passed while a fresh clone was broken. Only a clean clone exercises what is actually committed.

If the repo has no CI yet, the first deliverable is the gate itself: define a canonical command (full build + full test + lint) during Recon, record it in `.harness/`, and treat it as CI-equivalent thereafter. The methodology applies to any project, but only if the gate is made concrete before any change.

### Rule 5 - Prove tests can fail

*For every regression test: stash the fix, run red, restore, run green.*

A test that passes on broken code is not coverage. It is a false sense of security that is, in some ways, worse than having no test - because it reports green and you believe it.

The only way to know a test actually catches the bug it claims to catch is to run it on code that has the bug. Stash the fix. Confirm red. Restore. Confirm green. This is not optional for regression tests. A test that you cannot make fail is either testing the wrong thing or testing nothing.

An additional complexity: some features mask repros. Auto-healing, auto-compaction, and retry logic can cause a test to pass on broken code by recovering from the failure at a higher layer. These must be disabled explicitly inside repro scenarios.

### Rule 6 - File ownership for parallel agents

*Concurrent agents get disjoint file lists with zero overlap. New test files must be distinctly named.*

Parallel agents writing to overlapping files produce incoherent results. The last writer wins, partial edits from one agent get swept into commits intended for another, and the resulting code cannot be debugged because no single agent wrote it. File ownership eliminates the class of failure.

"Disjoint" means zero overlap - not "probably not the same file" but explicitly enumerated, non-overlapping lists. Agents may create new files, but those files must be distinctly named so they don't collide with files another agent might create in the same namespace.

The orchestrator never commits while agents are mid-flight in the same files. Commits happen at verified checkpoints, after all in-flight work is complete and judged.

### Rule 7 - Never delete or weaken existing tests; never break public API

*Agents return structured results: fixed / skipped+reason / tests_added / verification.*

An agent that fixes a failing test by weakening the assertion, or that makes a refactoring cleaner by removing the test for the behavior it refactored, is making the codebase worse while appearing to improve it. This is the subtlest failure mode in automated repair and the hardest to catch without an explicit rule against it.

Public API stability is the same principle applied to interfaces. Breaking a public API to simplify an implementation trades pain for users of the library against convenience for the agent. The trade is not the agent's to make.

Structured agent return values make these violations detectable. If an agent returns `skipped+reason` for a test file rather than `fixed+tests_added`, the judge can ask why. If it reports no tests added for a fix that warrants one, that is a gap.

### Rule 8 - Git discipline

*Commit at verified checkpoints with accurate messages. Never commit while agents are mid-flight.*

Git history is harness state. It is the rollback mechanism. A commit with an inaccurate message makes that history unreliable; a commit made while agents are still editing files makes the checkpoint incoherent.

Commits happen after work is complete and judged - not speculatively, not optimistically, not "mostly done." The message accurately describes what changed and why. The history is the record that lets you understand what the harness did and undo it if necessary.

Respecting the repo's commit-authorship policy is not optional. Different projects have different conventions; the harness follows them.

### Rule 9 - Docs honesty

*Every claim verified against current code before writing. No invented numbers.*

Documentation that makes claims the code does not support is not documentation - it is misinformation that erodes trust in the whole project. The harness applies the same standards to docs that it applies to code: every claim must be verifiable.

"No invented numbers" means performance figures must trace to committed benchmark docs, CI-asserted test thresholds, or output you personally generated (with build mode stated - debug numbers are not release numbers). A number that cannot be traced is not honest and must not be published.

Code examples must signature-check against current source. An example that calls a function with the wrong signature teaches users to write broken code.

### Rule 10 - Quarantine agent scratch

*Auditors leave repro files in the tree; sweep them into `.harness/scratch/` immediately.*

Audit agents produce artifacts: repro scripts, sample data, temporary test cases used to confirm a bug. These are necessary during the audit and useless (or harmful) afterward. If they stay in the working tree, they confuse later agents, pollute the build, and end up in commits where they don't belong.

`.harness/scratch/` is the designated quarantine zone. It is git-excluded. Anything an agent produces as scratch goes there immediately. The working tree stays clean.

### Rule 11 - Final signoff panel

*Three read-only reviewers - MAINTAINER, ADOPTER, RELEASER - each empowered to block with "I would not ship this."*

No automated gate catches everything. The signoff panel applies three distinct human-quality lenses to the finished product:

**MAINTAINER** asks: Is the codebase internally coherent? Do docs match code - and do the docs match each other (the twelve rules must read consistently across SKILL, BOOTSTRAP-PROMPT, PHILOSOPHY, and the README)? Is test discipline intact? Would someone inheriting this project understand what they're looking at?

**ADOPTER** asks: Does the README journey actually work? Can I follow the instructions and get to a working state? Do the load-bearing claims hold up when I check them? Are the code examples correct?

**RELEASER** asks: Does the CHANGELOG match what git log actually shows? Is the version/tag story coherent? Have I read every CI workflow line-by-line - because this is the only automated gate real users get?

A blocker is not "this could be better." It is "I would not ship this." Fix all blockers. Re-gate. Loop until zero blockers.

### Rule 12 - Report faithfully

*Failures get reported with output, including your own mistakes. When an agent run fails on limits, inspect the tree before re-running.*

An agent that hides its failures - that reports success when it partially succeeded, or that re-runs completed work because a report didn't come back - degrades the reliability of the whole harness. The append-only log exists specifically so that failures are visible.

When an agent run terminates on rate or spend limits, the work often finished before the report could be filed. Inspect the tree first. Judge what's there. Don't re-run blindly and overwrite completed work with a second attempt.

Faithful reporting also means knowing when to stop. If a task keeps failing the gate - roughly three loops with no progress - the harness does not loop forever: it logs the blocker, defers the entry in `feature-list.json` with a reason, and surfaces it to the user. An unbounded retry loop is its own kind of dishonesty - it reports "in progress" when the honest status is "stuck."

---

## The deeper principle

Each rule addresses a specific failure mode in automated agentic work. Together, they form a system that is harder to fool than any individual check.

The harness is not a tool for generating more code faster. It is a tool for producing work that can actually be trusted - where "green" means green, where docs mean what they say, where the gate is the gate.

That discipline is what makes the output worth shipping.

---

## Extending the harness

gauntlet ships as a general-purpose harness. The twelve rules and the six-phase sequence apply to any software project.

For project-specific operational lessons - things the harness should know that are specific to your stack, your CI environment, your external integrations - add an **`## Operational context`** section in the project's own `.harness/` directory (git-excluded) - not in this file or the skill/bootstrap prompt itself. Document what you learned: what paths caused failures, what integration behaviors surprised you, what environmental assumptions the harness needs to carry. Keeping them in `.harness/` means they travel with the harness state rather than being lost between sessions.

The harness carries these lessons forward. The methodology improves with use.
