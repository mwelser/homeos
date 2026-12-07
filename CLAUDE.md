# CLAUDE.md

Instructions for Claude (and other AI assistants) working in this repository.
Read this file and `docs/` before proposing or writing anything.

## Project in one paragraph

HomeOS (working title) is a privacy-first, distributed home cloud: an immutable
Linux-based appliance OS that keeps photos and documents encrypted at home,
connects directly to trusted friends' nodes for sharing, backup and pooled
compute, and lets users plug in AI agents under strict, scoped permissions.
See `README.md` and `docs/vision.md`.

## Sources of truth

| Topic | File |
|---|---|
| What we build and why | `docs/vision.md` |
| Phases and milestones | `docs/roadmap.md` |
| Feature scope (Must/Should/Later/No) | `docs/features.md` |
| USP, target groups, messaging | `docs/positioning.md` |
| Competitors | `docs/market/` |
| Components and data flows | `docs/architecture/overview.md` |
| Threats and trust boundaries | `docs/architecture/threat-model.md` |
| Keys and cryptography | `docs/architecture/crypto.md` |
| Friend network | `docs/architecture/p2p.md` |
| Agent model | `docs/architecture/agents.md` |
| Decisions | `docs/adr/` |
| How we write code | `docs/guidelines/` |

If code and docs disagree, stop and ask. Do not silently follow either.

## Stack (see ADRs for status)

- Core services: **Rust** (stable toolchain, edition 2021+), one crate per service under `crates/`
- Async runtime: `tokio`; HTTP API: `axum`; serialization: `serde`
- Crypto: `age`/`rage`, `rustls`, `ring` or RustCrypto crates — audited only
- Transport between nodes: WireGuard (`boringtun` or kernel WireGuard)
- Containers: containerd
- Web UI: TypeScript
- Base: upstream Linux LTS kernel, immutable root, A/B updates

## Hard rules

1. **No custom cryptography.** Never implement primitives, protocols or key derivation yourself. Use audited crates and document the choice in `docs/architecture/crypto.md`.
2. **No `unsafe`** without a `// SAFETY:` comment, an ADR or issue reference, and explicit human review.
3. **Secrets never leave `keyd`.** No other component may hold raw key material in memory longer than a single operation, log it, or write it to disk.
4. **Default deny.** Every new capability (app, agent, peer, API endpoint) starts with no access.
5. **No telemetry, no phone-home,** no network call to a third party unless the user opted in.
6. **Errors:** no `unwrap()`/`expect()` outside tests; use `thiserror` in libraries, `anyhow` only in binaries.
7. **Every change has tests.** Parsers of keys, tokens or network input also get a fuzz target.
8. **Architecture changes need an ADR first.** Propose the ADR, wait for approval, then write code.

## How to work

- Before coding: restate the goal, list affected components, propose a plan. Wait for approval on anything touching `keyd`, `policyd`, `agentd`, `netd` or crypto.
- Keep PRs small and focused on one issue.
- Run `cargo fmt`, `cargo clippy -- -D warnings`, `cargo test` before proposing a commit.
- Update the relevant `docs/` file in the same PR when behaviour changes.
- Write commit messages in English, imperative mood: `keyd: add sealed key storage`.
- Never commit secrets, real keys, personal photos or documents. Test data is synthetic.

## Humans decide

Two maintainers own this project. Claude proposes, drafts, implements and reviews.
Maintainers approve plans, ADRs and merges. When in doubt, ask.
