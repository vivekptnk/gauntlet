# Swift Auditor Profile

Use this profile when Phase A finds `Package.swift`, `.xcodeproj`, `.xcworkspace`, `.swift` source,
SwiftPM CI jobs, or Xcode build workflows.

## Audit Focus

- Package and platform story: verify products, targets, resources, minimum platforms, conditional
  compilation, Linux/macOS availability, and whether examples match public APIs.
- Build modes: check both debug and release-sensitive behavior where performance, optimization, or
  warning claims are published. Treat release numbers and debug numbers as different evidence.
- Concurrency: inspect `async` cancellation, actor isolation, `Sendable`, `@MainActor`, task
  lifetime, detached tasks, and shared mutable state.
- Memory and value semantics: check retain cycles, escaping closures, copy-on-write assumptions,
  reference vs value semantics, and unsafe pointer or buffer lifetimes.
- Error surfaces: verify thrown errors, `Result` handling, precondition/fatal-error paths, and user
  recoverability. Public APIs should not trap for ordinary invalid input.
- Tests: review XCTest coverage, async tests, deterministic seeds, platform-specific skips, resource
  lookup, and examples that should compile as clients of the package.
- Apple integration: audit availability annotations, Foundation/UIKit/AppKit imports, bundle access,
  sandbox assumptions, and simulator vs device differences when applicable.

## Gate Hints

Detect the repo's chosen gate before prescribing commands. Common full gates include `swift test`,
`swift build -c release`, `swift package diagnose-api-breaking-changes`, `xcodebuild test`, DocC
builds, SwiftLint, and SwiftFormat checks.
