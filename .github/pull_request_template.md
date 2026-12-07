## What and why

Closes #

## Changes

- 

## Checklist

- [ ] Tests added/updated (incl. negative cases for security-relevant code)
- [ ] `gofmt`, `go vet`, `golangci-lint`, `go test -race ./...` pass
- [ ] Docs / ADR updated if behaviour or architecture changed
- [ ] No secrets, real personal data or keys committed

## Disclose explicitly

- New dependencies: none / list + reason
- `unsafe` / cgo: none / where + justification (needs ADR)
- New network calls or external services: none / list
- Crypto changes: none / describe

## AI assistance

- [ ] Parts of this PR were generated with Claude. I have read and understood all changes.

## Reviewers

Security-critical (keyd, policyd, agentd, netd, crypto)? → both maintainers must approve.
