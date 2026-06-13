# Case Study - an MLX numerical-parity port

*How the gauntlet harness held the bar on a numerical-parity port.*

---

## The project

A PyTorch-free MLX port of a PyTorch imitation-learning policy for Apple Silicon - an attention-based sequence model. The goal: produce a clean MLX implementation that matches the PyTorch reference to numerical parity - verified, not assumed - while running entirely on Apple's ML framework without PyTorch as a dependency. (The specific project is in active development and not yet public, so it is described here generically.)

The work is technically demanding. The model is a sequence model with attention, action chunking, cross-attention between the policy and goal representations, and a specific training regime. Porting it correctly requires understanding both the PyTorch source and the MLX API, then verifying the output behavior matches at the numerical level. A port that "looks right" and passes obvious tests but has subtle numerical differences would produce a model that trains to the wrong policy - silently, with no clear failure signal until training diverges.

This is exactly the kind of project where the gauntlet discipline matters most: the failure modes are subtle, the tests can look green while hiding real problems, and "works locally" is a weak signal.

---

## What happened

The local development environment showed all tests passing. The implementation appeared correct. Numerical parity checks against the PyTorch reference were running and returning results within tolerance. The obvious indicators were good.

The harness ran anyway. The gate caught four defect classes that ordinary local runs missed entirely.

---

## The four caught-bug classes

### Bug 1: The silent `.gitignore` trap

**What happened:** A `.gitignore` rule (`data/`) silently excluded an entire source package - a `data/` directory nested under the package source tree - from commits. The working tree was green in every sense: all files present, all tests passing, all imports resolving.

A clean checkout was broken. CI was broken. The entire `data/` package was missing from any clone that didn't already have the files on disk.

**Why ordinary checks missed it:** Local development never does a clean checkout. The files are always present. Tests run against the working tree, not a clean clone. There is no local signal that a whole package is missing from version control.

**How the gate caught it:** The harness enforces clean-clone discipline as part of its gate. It verifies that what passes locally also passes from a fresh checkout - because "working-tree-green" and "checkout-green" are different conditions. The clean-clone run failed immediately on the missing package.

**The lesson it encodes:** `.gitignore` rules are invisible by design. A rule added for one purpose (excluding large data files) can silently exclude source that was never meant to be excluded. The only way to catch this is to actually clone and run - something CI does and local development almost never does.

---

### Bug 2: The hidden transitive dependency

**What happened:** A dependency on `pandas` was hidden behind a transitive import chain: `pyarrow.Table.to_pandas()` triggered a pandas import that was not declared anywhere in the project's direct dependencies.

Locally, this passed. A developer extra (`[dev]`) had pulled pandas into the environment, and the import resolved cleanly.

In a clean CI environment - no dev extras, minimal dependencies - the import failed.

**Why ordinary checks missed it:** The local environment was contaminated with additional packages from other projects and dev tooling. There was no mechanism to detect that a passing import was succeeding for reasons unrelated to the declared dependencies.

**How the gate caught it:** CI ran in a clean environment. Additionally, the harness introduced a subprocess test that explicitly blocks the import at the boundary - confirming that the production dependency graph, and only that graph, is sufficient to run the code.

**The lesson it encodes:** Local environments accumulate packages. A clean CI environment is the only reliable test of what the code actually requires. Transitive dependencies that slip through because of accidental environment contamination are a common failure class in Python projects and are nearly invisible without explicit isolation.

---

### Bug 3: The YAML 1.1 float trap

**What happened:** A configuration file written by the harness contained `1e-05` as a value for the trainer's learning rate. PyYAML, which follows the YAML 1.1 specification, does not parse `1e-05` as a float. It parses it as a **string**.

The configuration looked correct in the file. The value was semantically correct. The string `'1e-05'` would have been passed as a string to the trainer, which would either have crashed (best case) or silently accepted a string where it expected a float and computed a nonsense learning rate (worst case).

**Why ordinary checks missed it:** The config file was written and read without any type validation at the point of generation. Tests that verified the file existed and contained the right key did not check the type of the value. There was no test that verified a float came back as a float.

**How the gate caught it:** A truthfulness judge - a read-only evaluator checking doc and config claims against reality - diffed the generated configuration against the reference configuration from the installed library. The judge detected that the learning rate value was a string in the generated output and a float in the reference. The discrepancy was flagged.

**The lesson it encodes:** YAML 1.1 has surprising parsing behavior for scientific notation. `1e-05` is a string. `1.0e-05` parses as a float. This is a known YAML gotcha that is genuinely non-obvious and easy to miss if you don't have a type-aware check. The truthfulness judge catches it because it compares types, not just values.

---

### Bug 4: The train-time-only model bug

**What happened:** The ported attention mechanism was missing dropout. In the PyTorch reference, attention dropout is applied during training. In eval mode, dropout is disabled (as it should be), and the model behaves identically with or without the dropout layer present.

Every numerical-parity test in the suite ran the model in eval mode. Every test passed. The parity numbers looked correct.

During training, the missing dropout would corrupt training dynamics. The trained model would converge differently from the reference - subtly, in a way that might not be apparent until evaluating the trained policy against a reference.

**Why ordinary checks missed it:** All numerical-parity tests run in eval mode. That is the correct way to test parity - you disable stochastic elements so comparisons are deterministic. But running exclusively in eval mode means you never exercise the training-time code path. The absence of a training-time behavior is invisible to an eval-mode test suite.

**How the gate caught it:** An architecture-fidelity judge - a read-only evaluator whose task was to read the ported code against the reference source side-by-side, not to run it - identified the missing dropout by comparing the two implementations structurally. The judge was not running the code. It was reading it. Code review caught what test execution could not.

**The lesson it encodes:** Eval mode and training mode are not the same execution path. A parity test suite that only runs in eval mode has no coverage of training-time behavior. Some bugs are only visible to a reader, not a runner.

---

## What the harness confirmed

Beyond the four caught bugs, the harness also confirmed the work that was correct:

Numerical parity to the PyTorch reference was verified to approximately 1e-6. End-to-end results across the full policy were ~430× inside the tolerance bound - comfortably within spec. The parity was real and measured, not assumed.

The gate held the bar: it caught the failures and confirmed the successes. Both halves matter.

---

## Why this matters

None of the four bugs were caught by the local "all green" signal. All four were caught by the gate discipline the harness enforces.

- The `.gitignore` bug required clean-clone discipline.
- The transitive dependency required a clean CI environment.
- The YAML float trap required a type-aware truthfulness judge.
- The missing dropout required a code-reading architecture-fidelity judge.

These are different kinds of checks. No single test type catches all of them. The harness runs all of them because it is designed to be harder to fool than any individual check.

The deeper point: "all tests pass locally" is a weak signal. It tells you the tests pass in your environment, on your working tree, in your current execution mode, against your current dependency set. Each of those qualifications can hide a real failure. The harness is designed to remove the qualifications.

---

## ProximaKit

[ProximaKit](https://github.com/vivekptnk/ProximaKit) is another project where this methodology was applied. It is public. The harness discipline was used during its development; the resulting codebase has CI-asserted quality gates and a published test suite. No internal development numbers for ProximaKit are reproduced here - they are available in the public repository directly.
