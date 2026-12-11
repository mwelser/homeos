# CLAUDE.md

Instructions for Claude (and other AI assistants) working in this repository.
Read this file and `docs/` before proposing or writing anything.

**Start every session with `docs/project-context.md`** — people, working agreements, status, decision log, open items. Update its decision log and open items whenever something is decided.

## Project in one paragraph

HomeOS (working title) is a privacy-first, distributed home cloud: an immutable
Linux-based appliance OS that keeps photos and documents encrypted at home,
connects directly to trusted friends' nodes for sharing, backup and pooled
compute, and lets users plug in AI agents under strict, scoped permissions.
See `README.md` and `docs/vision.md`.

## Sources of truth

| Topic | File |
|---|---|
| Project memory: status, decisions, open items | `docs/project-context.md` |
| What we build and why | `docs/vision.md` |
| Phases and milestones | `docs/roadmap.md` |
| Feature scope (Must/Should/Later/No) | `docs/features.md` |
| Feature ideas under discussion | `docs/feature-ideas.md` |
| USP, target groups, messaging | `docs/positioning.md` |
| Competitors (overview + detailed analyses) | `docs/market/competitors.md` |
| Competitor feature matrix, scoring, ranking | `docs/market/competitor-feature-matrix.md` |
| Components and data flows | `docs/architecture/overview.md` |
| Threats and trust boundaries | `docs/architecture/threat-model.md` |
| Keys and cryptography | `docs/architecture/crypto.md` |
| Friend network | `docs/architecture/p2p.md` |
| Agent model | `docs/architecture/agents.md` |
| Decisions | `docs/adr/` |
| How we write code | `docs/guidelines/` |

If code and docs disagree, stop and ask. Do not silently follow either.

## Stack (see ADRs for status)

- Core services: **Go** (latest stable, pinned in `go.mod`), one binary per service under `cmd/`, logic in `internal/` (ADR 0001)
- HTTP: `net/http`; logging: `log/slog`; no cgo, no `unsafe` (`CGO_ENABLED=0`)
- Crypto: Go standard library (`crypto/mlkem`, `crypto/mldsa`, `crypto/ed25519`, `crypto/tls`, …), `filippo.io/age` (hybrid PQ recipients), `golang.org/x/crypto` — audited only
- Transport between nodes: kernel WireGuard via `wgctrl` + Rosenpass (separate process) for PQ (ADR 0006)
- Containers: containerd
- Web UI: TypeScript
- Terminal UI / SSH console (candidate, ADR 0011): Charm libraries — Wish (SSH server), Bubble Tea (TUI), Lip Gloss (styling), Bubbles/Huh (components, forms)
- Base: upstream Linux LTS kernel, immutable root, A/B updates

## Hard rules

1. **No custom cryptography.** Never implement primitives, protocols or key derivation yourself. Use the Go standard library or audited modules and document the choice in `docs/architecture/crypto.md`.
2. **No `unsafe` package and no cgo.** Exceptions need an ADR or must run as a separate helper process.
3. **Secrets never leave `keyd`.** No other component may hold raw key material in memory longer than a single operation, log it, or write it to disk.
4. **Default deny.** Every new capability (app, agent, peer, API endpoint) starts with no access.
5. **No telemetry, no phone-home,** no network call to a third party unless the user opted in.
6. **Errors:** check every error, wrap with context (`%w`); no `panic` outside `main` startup; every blocking function takes `context.Context`.
7. **Every change has tests.** Parsers of keys, tokens or network input also get a fuzz target.
8. **Architecture changes need an ADR first.** Propose the ADR, wait for approval, then write code.

## How to work

- Before coding: restate the goal, list affected components, propose a plan. Wait for approval on anything touching `keyd`, `policyd`, `agentd`, `netd` or crypto.
- Keep PRs small and focused on one issue.
- Run `gofmt`, `go vet ./...`, `golangci-lint run`, `go test -race ./...` before proposing a commit.
- Update the relevant `docs/` file in the same PR when behaviour changes.
- Write commit messages in English, imperative mood: `keyd: add sealed key storage`.
- Never commit secrets, real keys, personal photos or documents. Test data is synthetic.

## Humans decide

Two maintainers own this project. Claude proposes, drafts, implements and reviews.
Maintainers approve plans, ADRs and merges. When in doubt, ask.
