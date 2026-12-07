# Contributing to HomeOS

Thanks for your interest. HomeOS is in an early concept phase; the workflow below applies to maintainers and contributors alike.

## Before you start

1. Sign the [Contributor License Agreement](./CLA.md). We cannot merge contributions without it.
2. Read `docs/vision.md`, `docs/architecture/overview.md` and `docs/guidelines/`.
3. For anything larger than a bug fix, open an issue first.

## Workflow

1. **Issue.** Describe the goal, acceptance criteria and affected component. Use the templates.
2. **Plan.** Write (or let Claude draft) a short implementation plan in the issue. A maintainer approves it.
3. **ADR if needed.** If the change affects architecture, security, crypto, protocols or public interfaces, write an ADR in `docs/adr/` first. No code until the ADR is accepted.
4. **Branch.** `<type>/<short-description>`, e.g. `feat/keyd-sealed-storage`, `fix/netd-handshake-timeout`, `docs/threat-model`.
5. **Implement** with tests. Run `gofmt`, `go vet ./...`, `golangci-lint run`, `go test -race ./...`.
6. **Pull request.** Fill in the template. Link the issue.
7. **Review.** At least one human maintainer approves. AI review (`@claude`) is welcome but never sufficient on its own.
8. **Merge.** Squash merge into `main`. CI must be green.

## Security-critical components

Changes to `keyd`, `policyd`, `agentd`, `netd` or anything in `docs/architecture/crypto.md` need:

- approval by **both** maintainers,
- tests including negative cases (wrong key, expired token, tampered data),
- a fuzz target for any parser of untrusted input.

## Commit messages

English, imperative mood, prefixed with the component:

```
keyd: add sealed key storage
docs: describe relay trust model
```

## Reporting security issues

Do **not** open a public issue. See [SECURITY.md](./SECURITY.md).
