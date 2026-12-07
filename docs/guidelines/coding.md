# Coding Guidelines

## Repository layout

One Go module: `github.com/mwelser/homeos` (rename with the project).

```
cmd/
  init/  keyd/  policyd/  storaged/
  appd/  netd/  agentd/   api/
  homeos/                    # CLI — the only binary carrying the project name
internal/
  keyd/  policy/  storage/  apps/  net/  agents/  api/
  proto/           # shared IPC types / schemas
  crypto/          # thin wrappers around stdlib/age — no own primitives
mobile/            # gomobile bindings — later
ui/                # web UI (TypeScript)
image/             # OS image build
docs/
```

Every service uses the common frame in `internal/service` (flags, `slog`, SIGINT/SIGTERM, exit codes) and only implements a `RunFunc`. `cmd/<service>/main.go` stays thin; all logic lives in `internal/` and is unit-testable. No `pkg/` until an external API is deliberately published.

## Architecture rules for code

- **Business logic only in services** (`internal/…` behind `api`). Clients (web UI, phone app, CLI) contain presentation and input handling only.
- **Never hand-write API client code.** Change the API contract, regenerate clients for TypeScript, Go, Swift and Kotlin.
- Code that must run on devices (E2E encryption, share-link decryption) lives in a shared Go package and is reused via `gomobile` / WebAssembly where possible — not re-implemented per platform.

## Go

- **Always the latest stable Go release.** `go.mod` pins it with the `toolchain` directive (currently `go1.27.4`); with the default `GOTOOLCHAIN=auto` the `go` command downloads exactly this version on every developer machine. The `go` directive is the minimum language version.
- When a new Go release appears, bump `toolchain` (and `go` for a new minor version) in a dedicated PR. CI always builds with the latest stable release and warns if `go.mod` is behind.
- `gofmt`, `go vet`, `staticcheck` and `golangci-lint` (config in `.golangci.yml`, incl. `errcheck`, `gosec`, `govet`, `ineffassign`, `unused`) must pass.
- **No `unsafe` package, no cgo** (`CGO_ENABLED=0`). Exceptions need an ADR or must run as a separate helper process.
- **Errors:** every error is checked. Wrap with context: `fmt.Errorf("unseal volume %s: %w", id, err)`. Sentinel/typed errors for callers that branch on them (`errors.Is/As`). No `panic` outside `main` startup and truly impossible states.
- **Context:** every blocking or I/O function takes `context.Context` as first parameter and respects cancellation and deadlines.
- **Concurrency:** prefer clear ownership over shared state; guard shared state with `sync.Mutex`; no goroutine without a way to stop it.
- **Logging:** `log/slog`, structured. Never log secrets, tokens, file contents or personal data; log identifiers only.
- **HTTP:** `net/http` from the standard library; TLS via `crypto/tls` with `X25519MLKEM768` preferred.
- **Dependencies:** standard library first. Justify every new module in the PR; prefer well-maintained, audited modules. `go.sum` committed; `govulncheck` in CI.
- Exported identifiers documented with doc comments.

## Make targets

`make build` · `make test` · `make lint` · `make vuln` · `make fuzz` · `make repro` (two builds must be byte-identical).

## Tests

- Table-driven unit tests next to the code (`_test.go`); integration tests behind a build tag `integration`.
- `go test -race ./...` must pass.
- Security-relevant code: negative tests (wrong key, expired token, tampered ciphertext, unauthorized caller).
- Parsers of untrusted input: native fuzz test (`func FuzzXxx(f *testing.F)`), run in CI for a bounded time.
- Test data is synthetic. Never commit real photos, documents or keys.

## Naming

- Services: short names without project prefix (`keyd`, `netd`, …) — directory = binary = log `service` field. Only the user-facing CLI is called `homeos`, so a project rename touches only the CLI and the module path. Packages: short, lowercase, no underscores.
- Branches: `feat/…`, `fix/…`, `docs/…`, `refactor/…`, `adr/…`.
- Commits: `<component>: <imperative summary>`.
