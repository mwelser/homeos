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
| 0001 | [Go as core language](./0001-go-as-core-language.md) | Accepted |
| 0002 | [Immutable Linux base instead of own kernel](./0002-immutable-linux-base.md) | Proposed |
| 0003 | [AGPL-3.0 plus CLA](./0003-agpl-plus-cla.md) | Proposed |
| 0004 | [Unlock methods: passphrase by default, hardware key optional, required in Paranoid mode](./0004-fido2-hardware-key-unlock.md) | Proposed |
| 0005 | [Key-in at a friend's node](./0005-key-in-at-friends-node.md) | Proposed |
| 0006 | [Hybrid post-quantum cryptography by default](./0006-hybrid-post-quantum-by-default.md) | Proposed |
| 0007 | [Encrypted share links for people without HomeOS](./0007-encrypted-share-links.md) | Proposed |
| 0008 | [Read-only photo library with automatic Apple Photos import](./0008-read-only-photo-library-apple-import.md) | Proposed |
| 0009 | [Document archive: build vs. packaged app](./0009-document-archive.md) | Proposed |
| 0010 | [Groups ("circles") and membership in many groups](./0010-groups-circles.md) | Proposed |
| 0011 | [Clients: browser and phone app; optional SSH console into the HomeOS CLI; no desktop software](./0011-ssh-console-no-desktop-cli.md) | Proposed |
| 0012 | [Enforcement boundaries for apps, file mounts and SMB](./0012-enforcement-boundaries-apps-files.md) | Proposed |
| 0013 | [Storage layout: LUKS2 per drive + btrfs RAID1](./0013-storage-layout-luks2-btrfs-raid1.md) | Proposed |
| 0014 | [Reference hardware: tiers, minimum requirements, certification checklist](./0014-reference-hardware-tiers.md) | Proposed |
