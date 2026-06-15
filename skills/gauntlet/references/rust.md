# Rust Auditor Profile

Use this profile when Phase A finds `Cargo.toml`, `Cargo.lock`, `.rs` source, Rust toolchain files,
or Cargo CI jobs.

## Audit Focus

- Crate structure: verify workspace membership, feature flags, default features, optional deps,
  publish include/exclude rules, examples, benches, and documentation tests.
- Safety boundaries: inspect every `unsafe` block for documented invariants, aliasing, lifetime,
  FFI, alignment, panic, and drop-order assumptions. Prefer safe APIs around unsafe internals.
- Error handling: check `panic!`, `unwrap`, and `expect` in library paths; verify public errors are
  actionable and do not leak internals or silently discard context.
- Ownership and concurrency: audit `Send`/`Sync`, shared mutability, locks, async cancellation,
  channel closure, task lifetime, and blocking work inside async runtimes.
- Serialization and config: verify `serde` defaults, unknown fields, version migration, path/env
  precedence, and round-trip tests for stable formats.
- Performance claims: require release-mode benchmarks, explain hardware/input size, and distinguish
  allocation reductions from wall-clock wins.
- Cross-platform behavior: check path separators, filesystem assumptions, target-specific cfgs,
  endianness, locale/time handling, and Windows/Linux/macOS CI coverage.

## Gate Hints

Detect the repo's chosen gate before prescribing commands. Common full gates include `cargo test`,
`cargo test --all-features`, `cargo clippy -- -D warnings`, `cargo fmt --check`, `cargo doc`,
`cargo bench`, `cargo miri test`, `cargo audit`, and fuzz/property tests when configured.
