# Coding Guidelines

## Repository layout

```
crates/
  homeos-init/      homeos-keyd/     homeos-policyd/
  homeos-storaged/  homeos-appd/     homeos-netd/
  homeos-agentd/    homeos-api/
  homeos-proto/     # shared IPC types / schemas
  homeos-core/      # shared client core (UniFFI) — later
ui/                 # web UI (TypeScript)
image/              # OS image build
docs/
```

One Cargo workspace. Each service is a binary crate with a thin `main.rs` and a library crate for testable logic.

## Rust

- Stable toolchain, pinned in `rust-toolchain.toml`.
- `cargo fmt` and `cargo clippy -- -D warnings` must pass.
- `#![forbid(unsafe_code)]` by default in every crate; exceptions need an ADR or issue reference.
- Errors: `thiserror` in libraries, `anyhow` only in binaries. No `unwrap()`/`expect()` outside tests.
- Async: `tokio`. No blocking calls in async context.
- Logging: `tracing`. Never log secrets, file contents or personal data; log identifiers only.
- Dependencies: justify every new crate in the PR; prefer well-maintained, audited crates. `cargo-deny` checks licenses and advisories.
- Public APIs documented with `///` doc comments.

## Tests

- Unit tests next to the code; integration tests in `tests/`.
- Security-relevant code: negative tests (wrong key, expired token, tampered ciphertext, unauthorized caller).
- Parsers of untrusted input: `cargo-fuzz` target.
- Test data is synthetic. Never commit real photos, documents or keys.

## Naming

- Crates: `homeos-<service>` (rename with the project).
- Branches: `feat/…`, `fix/…`, `docs/…`, `refactor/…`, `adr/…`.
- Commits: `<component>: <imperative summary>`.
