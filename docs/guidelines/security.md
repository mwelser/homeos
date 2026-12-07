# Security Guidelines

These rules apply to every contribution, human or AI-generated.

## Must

- Use only the Go standard library crypto and audited modules listed in `docs/architecture/crypto.md`. Adding a new one requires an ADR.
- Route every access decision through `policyd`.
- Keep long-term keys inside `keyd`; keep secrets in dedicated byte slices, clear them explicitly after use, never convert them to `string` (immutable, cannot be cleared); `mlock` where feasible.
- Treat all external input as hostile: network data, files, OCR text, EXIF, agent tool arguments, app manifests.
- Validate and bound sizes of all inputs (no unbounded allocations).
- Use constant-time comparison for secrets and tokens (`crypto/subtle`).
- Default deny for new endpoints, tools and permissions.

## Must not

- Implement cryptographic primitives or protocols yourself.
- Log secrets, tokens, file contents or personal data.
- Add network calls to third parties without explicit opt-in and documentation.
- Use the `unsafe` package or cgo without an ADR.
- Disable TLS verification, even in tests against real hosts.

## Review requirements

| Area | Reviewers |
|---|---|
| `keyd`, crypto, `policyd`, `agentd`, `netd`, update signing | **Both** maintainers |
| Everything else | One maintainer |

AI review (`@claude`) is an additional check, never a replacement for human review.

## Dependencies

- `govulncheck` runs in CI; reachable vulnerabilities block merges.
- `go.sum` committed. Updates via dedicated PRs.

## Before 1.0

External security audit of `keyd`, crypto design, `netd` pairing and `agentd` token model.
