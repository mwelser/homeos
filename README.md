# HomeOS

**Bring your cloud back home. Privacy & security first — my data, my identity.**

A private, distributed home cloud: your data, your key, your people. You are in control.

HomeOS brings the cloud services you rely on back into your own four walls. A small computer at home becomes your personal cloud for what matters most: your photos and your documents. Your data stays at home, encrypted with keys only you hold. You connect directly with family, friends and the groups you belong to — to share, back up and pool computing power. You can bring in AI agents to work for you, on your terms. No company sits in between.

## Why HomeOS

Today your photos, documents and private life live on servers owned by others. They are scanned, indexed, used to train AI and tied to accounts you can lose — and your digital identity is an account at a platform. HomeOS reverses that: your data stays at home, your identity belongs to you, and you decide every access, whether by a person, a group, an app or an agent.

## Security & privacy first

- **Encrypted at rest.** All storage is encrypted with your key. A stolen drive or device reveals nothing.
- **Your keys, only yours.** Keys are generated and held on your devices. We never see them and cannot recover them.
- **Your key in your hand, if you want.** By default HomeOS restarts on its own after a power outage, and drives taken out of the box stay unreadable. Prefer to unlock yourself? Use a passphrase or add a hardware security key. Any standard FIDO2 key works.
- **Paranoid mode.** Make your hardware key mandatory: no unlock without the key plus PIN, two keys enrolled, no automatic unlock after reboot, new friends only paired in person.
- **End-to-end encrypted sync.** Photos and documents are encrypted on your phone or laptop before they leave it.
- **No AI access by default.** No AI assistant, agent, indexing service or third-party app can read your data until you grant access. Every grant is scoped, revocable and logged (see [Agents](#agents-on-your-terms)).
- **Isolated apps.** Every app runs in its own sandbox and only sees the folders you approved — enforced by the Linux kernel, not just by the app's good behaviour. Your originals are mounted read-only.
- **Fast despite strong encryption.** Modern processors encrypt faster than any home network or disk can move data — security costs you practically no speed.
- **Post-quantum by default.** Wherever public-key cryptography is used (sharing, backups, connections between homes, update signatures), HomeOS combines classical and post-quantum algorithms (X25519 + ML-KEM, Ed25519 + ML-DSA). Your photos stay private not just today, but in 20 years.
- **Proven cryptography only.** Go's audited standard library, age and Linux disk encryption. No custom crypto.

## Photos & documents

- **Automatic photo import** from your iPhone, iPad or Mac (Apple Photos) and Android, configurable per device and album. Works with iCloud Advanced Data Protection, because the import runs on your own devices, not through an iCloud login on the box.
- **Originals stay untouched.** Photos and documents are stored read-only, byte for byte, verified by checksum. Sort, search, tag and organize them — but the original is never altered.
- **Photo library** with albums, people, places and search, all processed locally on your hardware.
- **Document archive** for invoices, contracts, IDs, insurance, tax and home papers: scan with your phone, forward by e-mail or drop from your scanner; local OCR and automatic sorting into categories.
- **Deadlines that remind you.** Passport expiry, warranty end, contract notice periods, vehicle inspection — HomeOS finds the dates and reminds you. Retention periods per category; nothing is deleted without your confirmation.
- **Vault for the sensitive part.** IDs, health and estate documents live in a separate area with stricter access; no agent can read it by default.
- **Emergency folder.** Decide which documents trusted people may access if something happens to you, with a waiting period during which you can object.
- **Encrypted, versioned backups** to a second disk, a friend's HomeOS or any storage provider. Remote storage only ever sees ciphertext.

## Agents, on your terms

HomeOS lets you plug in one or more AI agents to organize photos, file documents, answer questions about your records or automate routine tasks. They work for you, inside boundaries you set.

- **Local first.** Agents and models can run entirely on your own hardware, or on a trusted friend's node. Nothing leaves the house.
- **Bring your own agent.** Connect agents through an open, documented interface based on the Model Context Protocol (MCP). Use HomeOS agents, community agents or your own.
- **Scoped permissions.** Each agent gets an explicit grant: which folders, albums or apps it may see, read-only or read-write, and for how long. Grants are capability tokens, not your keys.
- **Human in the loop.** Agents can read and propose. Actions that change, share, delete or send anything require your confirmation, unless you explicitly allow an agent to act on its own for a defined task.
- **External models only when you choose.** If you connect a cloud AI service, HomeOS marks it clearly as leaving your home. It shows exactly what will be sent and sends only what you approved.
- **Sandboxed and observable.** Every agent runs isolated. A full audit log shows what each agent accessed, when and why. One click revokes everything.
- **Multiple agents, clear roles.** Run several agents side by side, each with its own identity, permissions and log. One agent's access never extends to another.

## A cloud made of your people

Family, friends, neighbours, clubs, interest groups and colleagues — people you know and trust. HomeOS servers connect directly to each other, and together you form your own distributed cloud, owned by no one but yourselves.

- **Many circles, one HomeOS.** Be connected to individual friends and, at the same time, be a member of as many groups as you like: your family, your circle of friends, the photo club, the hiking group, your owners' association. Each circle is separate — one group never sees another group's data or members.
- **Shared spaces per group.** A family album, the club archive with minutes and photos, the owners' association documents — stored across the members' boxes, not in a free cloud.
- **Roles and clean exits.** Admins invite and manage members. When someone leaves, the group's keys are renewed, so they cannot read anything new.
- **Direct sharing.** Share an album, a folder or a single document with a friend's HomeOS or with a whole group. Transfers are peer-to-peer and end-to-end encrypted.
- **Explicit trust.** You connect only with people you choose, by exchanging keys. No public directory, no discovery, no strangers.
- **Key-in at a friend's place.** If you have a hardware key, plug it into a friend's HomeOS and choose on your phone what to connect: pair your nodes, show an album, set up a backup partnership. Your vault never unlocks on their device.
- **Share with anyone, securely.** Send a file to someone without HomeOS via an end-to-end encrypted link with expiry, download limit and optional password, or let them upload files to you the same way.
- **Pooled computing power.** Friends can lend you spare CPU, GPU or storage, and you can lend yours. Heavy jobs like transcoding, AI inference or large backups can run across your network.
- **Mutual backup.** Host a friend's encrypted backup while they host yours — or let a whole group back each other up, spread across all members. Nobody can read anyone else's data.
- **Workload policies.** Every job, dataset and agent is tagged `home only`, `trusted friends` or `my network`. Nothing runs or travels beyond what you allow.
- **Visible and fair.** See who uses your resources and how much, and revoke access at any time.
- **Fast because it's direct.** At home, your devices talk straight to your HomeOS at full network speed. Between homes, data goes directly from box to box, with no detour through a cloud. A backup spread across several friends comes back from all of them at once, and only changed parts of files are transferred.

## You are in control

- **Your identity is yours.** No platform account stands between you and your data. Your family, friends and groups know you by your own keys — not by an Apple, Google or HomeOS account. This is about ownership, not anonymity.
- **No account, no subscription, no lock-in.** HomeOS works without registration. Apps are standard containers you can inspect, export and move.
- **Opt-in for everything.** Remote access, cloud backups, external AI services, telemetry and updates are visible and reversible.
- **Nothing to install.** Use HomeOS in your browser and with the phone app. That's it.
- **Simple on the surface, open underneath.** A clean UI for everyday use; for experts an optional SSH console that opens the HomeOS command line directly (no Linux shell), plus Compose-based apps within the same sandbox rules.
- **Open source.** Reproducible builds and a public security policy.

## Honest limits

- HomeOS encrypts the content of everything you store and share. It does not hide that your box connects to your friends' boxes — your internet provider can see that connections exist and how much data flows, but not what it is.
- Connections between homes are direct whenever possible. When networks block that, traffic goes through a relay that you or a friend operate. The relay only sees encrypted data.
- Data processed on a friend's hardware is visible to that hardware while it is being processed. Use `home only` for anything you would not hand to that person.
- In a group, members can see who else is a member. Content you shared with a group before someone left stays with them; only new content is protected.
- When you plug your hardware key into a friend's HomeOS, it only identifies you; your vault stays locked. But what you choose to show there is visible to that device.
- A share link works for whoever holds it until it expires or you revoke it. Recipients decrypt in their browser, which is weaker than sharing between two HomeOS nodes. Files they downloaded cannot be recalled.
- An agent can only be as trustworthy as the model and code behind it. Data an agent can read, it can misuse. Grant narrowly and review the audit log.
- Data you send to an external AI service is subject to that provider's terms. HomeOS can show and limit what is sent, but not what happens afterwards.
- Apps see only the folders you approved, but HomeOS does not log every single file an app reads inside an approved folder by default.
- With automatic unlock after reboot (the default), a box stolen as a whole starts up again and is then protected by your HomeOS login, not by encryption. If that matters to you, switch automatic unlock off or use Paranoid mode.
- Automatic photo import from iPhone and iPad runs in the background as far as iOS allows; occasionally opening the app may be needed. A Mac with Photos imports continuously while it is on.
- If you lose all your hardware keys and your recovery key, your data is gone. That is the price of nobody else being able to read it.

## Under the hood

- **Linux kernel, and above it only Go — for the HomeOS system itself.** No general-purpose distribution, no shell, no package manager. The kernel starts HomeOS directly; every HomeOS service is a small, static Go binary. A few established components run as separate, pinned helper programs (for example Rosenpass for post-quantum connections), and apps bring their own runtimes inside their containers.
- **Immutable system with signed A/B updates.** The system partition is read-only and verified at boot; a failed update rolls back automatically.
- **Reproducible builds.** Two builds of the same source produce byte-identical binaries, so anyone can verify that what runs on your box is what is published here.
- **Standard hardware.** Runs on ordinary x86 mini PCs and NAS boxes, and in virtual machines.

## What it is not

HomeOS is not a SaaS product and does not phone home. It is also not an anonymity tool: you connect with people you know, and HomeOS protects what you share, not who you are. If our servers disappeared tomorrow, your HomeOS would keep running, and your data would stay readable only by you.

## Status

**Early development — not usable yet.** Phase 0 (foundation) is **in progress**: drafts of vision, architecture, threat model and crypto design, twelve architecture decision records (one accepted, the rest proposed) and a Go code skeleton with CI and reproducible builds are done. Reviews, ADR acceptance and the development VM are still open — see the exit criteria in [`docs/roadmap.md`](./docs/roadmap.md). Next: Phase 1, the encrypted vault on a single node.

| Start here | |
|---|---|
| Project memory: status, decisions, open items | [`docs/project-context.md`](./docs/project-context.md) |
| Vision and positioning | [`docs/vision.md`](./docs/vision.md), [`docs/positioning.md`](./docs/positioning.md) |
| Roadmap and feature scope | [`docs/roadmap.md`](./docs/roadmap.md), [`docs/features.md`](./docs/features.md), [`docs/feature-ideas.md`](./docs/feature-ideas.md) |
| Architecture, threat model, crypto | [`docs/architecture/`](./docs/architecture) |
| Architecture decisions (ADRs) | [`docs/adr/`](./docs/adr) |

## Development

Requires the latest stable Go (the exact version is pinned in `go.mod` and downloaded automatically) and, for linting, golangci-lint v2.

```bash
make build   # static binaries in ./bin (no cgo)
make test    # tests with race detector
make lint    # gofmt, go vet, golangci-lint
make vuln    # govulncheck
make repro   # two builds must be byte-identical
```

Layout: `cmd/<service>` (`init`, `keyd`, `policyd`, `storaged`, `appd`, `netd`, `agentd`, `api`) and the `homeos` CLI; shared code in `internal/`. Rules for contributors and AI assistants: [`CONTRIBUTING.md`](./CONTRIBUTING.md), [`CLAUDE.md`](./CLAUDE.md), [`docs/guidelines/`](./docs/guidelines).

## Contributing

Contributions are welcome. Before your first pull request is merged, you will be asked to sign our [Contributor License Agreement](./CLA.md). See [`CONTRIBUTING.md`](./CONTRIBUTING.md) for details.

## License

HomeOS is licensed under the [GNU Affero General Public License v3.0](./LICENSE).

If you run a modified version of HomeOS as a network service, you must make your source code available to its users under the same license.

Commercial licenses are available for vendors who want to ship or embed HomeOS without the obligations of the AGPL. Contact: `<your-email>`

"HomeOS" is a working title. The final name and logo will be trademarks and are not covered by the code license.
