# Architecture Decision Records

Every significant decision — architecture, security, crypto, protocols, public interfaces, licensing — is recorded here **before** implementation.

## Process

1. Copy `0000-template.md` to `NNNN-short-title.md` (next free number).
2. Status `Proposed`. Open a PR containing only the ADR.
3. Both maintainers review. Decide → status `Accepted` or `Rejected`.
4. ADRs are never deleted. To change a decision, write a new ADR and set the old one to `Superseded by NNNN`.

## Index

| # | Title | Status |
|---|---|---|
| 0001 | [Rust as core language](./0001-rust-as-core-language.md) | Proposed |
| 0002 | [Immutable Linux base instead of own kernel](./0002-immutable-linux-base.md) | Proposed |
| 0003 | [AGPL-3.0 plus CLA](./0003-agpl-plus-cla.md) | Proposed |
