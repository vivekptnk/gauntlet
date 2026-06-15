# gauntlet - Worked Example

A concrete walkthrough of invoking gauntlet on a real project and what the
harness does at each phase.

---

## Invocation

```
/gauntlet make the README slick and fix any failing tests
```

The phrase after `/gauntlet` becomes the `$ARGUMENTS` - extra mission goals
layered on top of the default audit-fix-build-polish loop.

In Codex, ask for the skill by name instead:

```
Use gauntlet to make the README slick and fix any failing tests
```

Codex uses the triggering request text as the extra mission goals.

For a plan without mutations:

```
/gauntlet --dry-run make the README slick and fix any failing tests
```

Dry run returns the phase plan and stops before creating `.harness/`, running gates, editing
files, or committing.

---

## What happens, phase by phase

### Phase A - Recon + Baseline

The orchestrator reads the repo: project layout, language/toolchain, existing
CI configuration, roadmap files, open issues. It runs the full build and the
full test suite and records the exact pass/fail count and state - before
touching anything. This baseline is the reference point for every gate that
follows. It also creates `.harness/feature-list.json` (every goal, each with a
`verification_contract`) and `.harness/progress.md` (append-only log).

If the repo is Python, Swift, TypeScript, or Rust, the orchestrator loads the
matching bundled auditor profile before Phase B.

### Phase B - Audit Wave

Five to seven parallel auditor agents fan out across distinct dimensions
(adapted to the stack):

- Algorithmic correctness
- Concurrency and safety
- API and doc accuracy
- Test quality
- CI / tooling
- Portfolio presentation

Each finding at medium severity or above goes through two independent skeptical
verifiers prompted to **refute** it; a 1-1 split escalates to a third. Only confirmed findings enter the backlog.
The orchestrator saves a prioritized confirmed backlog to `.harness/`.

### Phase C - Fix Waves

Critical and high-severity findings are addressed first - the orchestrator may
handle the most precise critical fixes inline. Remaining fixes run as
file-disjoint fixer clusters: each agent gets a non-overlapping owned-file list
so concurrent edits can never conflict. A separate judge agent reads every fix
and grades it on four criteria: root cause actually fixed (code, not claim);
regression test fails without the fix; no collateral damage; nothing dropped.
Once judges pass, the full CI suite runs - verbatim, not filtered - and the
orchestrator commits at the verified checkpoint.

### Phase D - Build Wave

Remaining roadmap features are built with the same discipline: a design note or
ADR for significant decisions, acceptance bounds **asserted** in tests (never
just printed), and judge sign-off before committing.

### Phase E - Docs Wave

Writers produce or update documentation. Judges run both lenses simultaneously:
claim-by-claim accuracy (every number traces to current code or CI output) and
visual/voice polish. Real demo output is used for any code or terminal
excerpts, labeled with build mode.

### Phase F - Final Loop

Full suite + lint + release-mode build + warnings-as-errors. The signoff panel
- MAINTAINER, ADOPTER, RELEASER - reads the repo as an independent reviewer.
Any "I would not ship this" blocker sends the harness back into fix mode. The
loop repeats until all three panels pass clean, then the orchestrator finalizes
`.harness/`, commits, and declares done.

---

## Real defects the gate has caught in practice

The following defects were found during the harness's ongoing use on a
torch-free MLX port of a PyTorch imitation-learning policy for Apple Silicon
(private, in progress). All four passed every ordinary local check. The gate
caught them.

### 1. A .gitignore rule that silently excluded an entire source package

A `data/` rule in `.gitignore` matched a `data/` directory nested under the
package source tree - an actual source package, not a data directory. The
working tree was green; every test passed.
But a clean checkout broke CI immediately because the package simply wasn't
there. Caught by the gate's **clean-clone discipline**: working-tree-green
does not equal checkout-green.

### 2. A hidden transitive dependency

The code called `pyarrow.Table.to_pandas()`, which pulled in `pandas`
transiently. It passed locally only because a dev-only extra had already
installed pandas. In a clean CI environment the import failed. Caught by CI
plus a new subprocess test that blocks the `pandas` import explicitly.

### 3. A YAML 1.1 float trap

The configuration used `'1e-05'` for the learning rate. PyYAML's 1.1 parser
reads this as a **string**, not a float, which would have silently poisoned the
trainer. Caught by a **truthfulness judge** diffing the generated config
against the installed reference - the judge noticed the type mismatch where
every other check had only checked the value.

### 4. A train-time-only model bug

The ported attention module had no dropout. Every numerical-parity test
passed - because they all run in `eval()` mode where dropout is a no-op. But
the missing dropout would corrupt training dynamics in actual use. Caught by an
**architecture-fidelity judge** reading the ported code against the reference
source side-by-side, a comparison no automated test was making.

---

The gate also produced genuine positives: numerical parity between the MLX
port and the PyTorch reference was verified to approximately 1e-6 end-to-end
(~430× inside the tolerance bound). The harness reported both outcomes faithfully.

---

The methodology has also been used on [ProximaKit](https://github.com/vivekptnk/ProximaKit),
a pure-Swift vector search library for Apple platforms.

---

## Harness status dashboard

During or after a run, ask for harness status. The bundled viewer renders
`.harness/feature-list.json`, `.harness/progress.md`, and `.harness/audit-backlog.md`
as a compact dashboard so a handoff starts from disk state instead of memory.

---

## Key takeaway

The four bugs above share a pattern: they were invisible to the local "all
green" signal. Two required clean-environment discipline (rules 2 and 4 of the
gate). Two required a judge that reads code and config against a reference
rather than just running tests (rules 3 and 11). The harness enforces both.
