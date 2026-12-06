# HomeOS

**A private, distributed home cloud. You are in control.**

HomeOS turns a small computer at home into your personal cloud for what matters most: your photos and your documents. Your data stays inside your four walls, encrypted with keys only you hold. You connect directly with friends to share, back up and pool computing power. You can bring in AI agents to work for you, on your terms. No company sits in between.

## Why HomeOS

Today your photos, documents and private life live on servers owned by others. They are scanned, indexed, used to train AI and tied to accounts you can lose. HomeOS reverses that: your data stays at home, and you decide every access, whether by a person, an app or an agent.

## Security first

- **Encrypted at rest.** All storage is encrypted with your key. A stolen drive or device reveals nothing.
- **Your keys, only yours.** Keys are generated and held on your devices. We never see them and cannot recover them.
- **End-to-end encrypted sync.** Photos and documents are encrypted on your phone or laptop before they leave it.
- **No AI access by default.** No AI assistant, agent, indexing service or third-party app can read your data until you grant access. Every grant is scoped, revocable and logged (see [Agents](#agents-on-your-terms)).
- **Isolated apps.** Every app runs in its own sandbox with only the permissions you approve.
- **Proven cryptography only.** Built on established, audited primitives (age, libsodium, LUKS/ZFS encryption). No custom crypto.

## Photos & documents

- **Photo library** with albums, faces and search, all processed locally on your hardware.
- **Document vault** for contracts, IDs, invoices and records, with local OCR and full-text search.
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

## A cloud made of friends

HomeOS servers connect directly to each other. You and the people you trust form your own distributed cloud, owned by no one but yourselves.

- **Direct sharing.** Share an album, a folder or a single document with a friend's HomeOS. Transfers are peer-to-peer and end-to-end encrypted.
- **Explicit trust.** You connect only with people you choose, by exchanging keys. No public directory, no discovery, no strangers.
- **Pooled computing power.** Friends can lend you spare CPU, GPU or storage, and you can lend yours. Heavy jobs like transcoding, AI inference or large backups can run across your network.
- **Mutual backup.** Host a friend's encrypted backup while they host yours. Neither side can read the other's data.
- **Workload policies.** Every job, dataset and agent is tagged `home only`, `trusted friends` or `my network`. Nothing runs or travels beyond what you allow.
- **Visible and fair.** See who uses your resources and how much, and revoke access at any time.

## You are in control

- **No account, no subscription, no lock-in.** HomeOS works without registration. Apps are standard containers you can inspect, export and move.
- **Opt-in for everything.** Remote access, cloud backups, external AI services, telemetry and updates are visible and reversible.
- **Simple on the surface, open underneath.** A clean UI for everyday use, plus full Docker Compose access for those who want it.
- **Open source.** Reproducible builds and a public security policy.

## Honest limits

- Connections between homes are direct
