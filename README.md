# HomeOS

**A private, distributed home cloud. You are in control.**

HomeOS turns a small computer at home into your personal cloud for what matters most: your photos and your documents. Your data stays inside your four walls, encrypted with keys only you hold. You connect directly with friends to share, back up and pool computing power. You can bring in AI agents to work for you, on your terms. No company sits in between.

## Why HomeOS

Today your photos, documents and private life live on servers owned by others. They are scanned, indexed, used to train AI and tied to accounts you can lose. HomeOS reverses that: your data stays at home, and you decide every access, whether by a person, an app or an agent.

## Security first

- **Encrypted at rest.** All storage is encrypted with your key. A stolen drive or device reveals nothing.
- **Your keys, only yours.** Keys are generated and held on your devices. We never see them and cannot recover them.
- **Your key in your hand, if you want.** By default HomeOS restarts on its own after a power outage, and drives taken out of the box stay unreadable. Prefer to unlock yourself? Use a passphrase or add a hardware security key. Any standard FIDO2 key works.
- **Paranoid mode.** Make your hardware key mandatory: no unlock without the key plus PIN, two keys enrolled, no automatic unlock after reboot, new friends only paired in person.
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
- **Key-in at a friend's place.** If you have a hardware key, plug it into a friend's HomeOS and choose on your phone what to connect: pair your nodes, show an album, set up a backup partnership. Your vault never unlocks on their device.
- **Share with anyone, securely.** Send a file to someone without HomeOS via an end-to-end encrypted link with expiry, download limit and optional password, or let them upload files to you the same way.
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

- Connections between homes are direct whenever possible. When networks block that, traffic goes through a relay that you or a friend operate. The relay only sees encrypted data.
- Data processed on a friend's hardware is visible to that hardware while it is being processed. Use `home only` for anything you would not hand to that person.
- When you plug your hardware key into a friend's HomeOS, it only identifies you; your vault stays locked. But what you choose to show there is visible to that device.
- A share link works for whoever holds it until it expires or you revoke it. Recipients decrypt in their browser, which is weaker than sharing between two HomeOS nodes. Files they downloaded cannot be recalled.
- An agent can only be as trustworthy as the model and code behind it. Data an agent can read, it can misuse. Grant narrowly and review the audit log.
- Data you send to an external AI service is subject to that provider's terms. HomeOS can show and limit what is sent, but not what happens afterwards.
- With automatic unlock after reboot (the default), a box stolen as a whole starts up again and is then protected by your HomeOS login, not by encryption. If that matters to you, switch automatic unlock off or use Paranoid mode.
- If you lose all your hardware keys and your recovery key, your data is gone. That is the price of nobody else being able to read it.

## What it is not

HomeOS is not a SaaS product and does not phone home. If our servers disappeared tomorrow, your HomeOS would keep running, and your data would stay readable only by you.

## Status

Early concept. Architecture and roadmap: see [`/docs`](./docs).

## Contributing

Contributions are welcome. Before your first pull request is merged, you will be asked to sign our [Contributor License Agreement](./CLA.md). See [`CONTRIBUTING.md`](./CONTRIBUTING.md) for details.

## License

HomeOS is licensed under the [GNU Affero General Public License v3.0](./LICENSE).

If you run a modified version of HomeOS as a network service, you must make your source code available to its users under the same license.

Commercial licenses are available for vendors who want to ship or embed HomeOS without the obligations of the AGPL. Contact: `<your-email>`

"HomeOS" is a working title. The final name and logo will be trademarks and are not covered by the code license.
