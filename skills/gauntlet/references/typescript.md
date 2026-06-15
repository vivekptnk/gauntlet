# TypeScript Auditor Profile

Use this profile when Phase A finds `package.json`, `tsconfig*.json`, `pnpm-lock.yaml`,
`package-lock.json`, `yarn.lock`, `.ts`/`.tsx` source, or JavaScript/TypeScript CI jobs.

## Audit Focus

- Package manager and scripts: identify the authoritative lockfile and script names; avoid mixing
  npm, pnpm, yarn, and bun unless the repo explicitly supports that.
- Type system: inspect `strict`, `noUncheckedIndexedAccess`, path aliases, generated types, ambient
  declarations, `any` escape hatches, and type-only tests where public contracts matter.
- Module boundaries: audit ESM/CJS interop, export maps, browser vs Node entry points, tree-shaking
  assumptions, side effects, and package `files`/publish contents.
- Runtime validation: check that untrusted inputs are validated at runtime, not only typed at compile
  time. Inspect API clients, form parsing, JSON boundaries, and schema migrations.
- Frontend behavior: verify state ownership, stale closures, effect dependencies, accessibility,
  loading/error/empty states, layout responsiveness, and hydration/server component boundaries.
- Async and reliability: inspect cancellation, retries, race conditions, timeouts, idempotency, and
  deterministic tests around timers and network mocks.
- Security: audit secrets exposure, XSS sinks, dependency scripts, auth/session handling, and unsafe
  HTML or command execution.

## Gate Hints

Detect scripts before choosing commands. Common full gates include `npm test`, `npm run test`,
`npm run build`, `npm run lint`, `tsc --noEmit`, `vitest`, `jest`, `playwright test`, `eslint`, and
framework-specific build commands such as Next.js, Vite, Remix, Astro, or SvelteKit.
