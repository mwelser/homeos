# HomeOS

**A private, distributed home cloud. You are in control.**

HomeOS turns a small computer at home into your personal cloud for what matters most: your photos and your documents. Your data stays inside your four walls, encrypted with keys only you hold. You connect directly with friends to share, back up and pool computing power. No company sits in between.

## Why HomeOS

Today your photos, documents and private life live on servers owned by others. They are scanned, indexed, used to train AI and tied to accounts you can lose. HomeOS reverses that: your data stays at home, and you decide every access.

## Security first

- **Encrypted at rest.** All storage is encrypted with your key. A stolen drive or device reveals nothing.
- **Your keys, only yours.** Keys are generated and held on your devices. We never see them and cannot recover them.
- **End-to-end encrypted sync.** Photos and documents are encrypted on your phone or laptop before they leave it.
- **No AI access by default.** No AI assistant, agent, indexing service or third-party app can read your data unless you explicitly grant access. Grants are per app and per folder, revocable at any time, and fully logged.
- **Isolated apps.** Every app runs in its own sandbox with only the permissions you approve.
- **Proven cryptography only.** Built on established, audited primitives (age, libsodium, LUKS/ZFS encryption). No custom crypto.

## Photos & documents

- **Photo library** with albums, faces and search, all processed locally on your hardware.
- **Document vault** for contracts, IDs, invoices and records, with local OCR and full-text search.
- **Encrypted, versioned backups** to a second disk, a friend's HomeOS or any storage provider. Remote storage only ever sees ciphertext.

## A cloud made of friends

HomeOS servers connect directly to each other. You and the people you trust form your own distributed cloud, owned by no one but yourselves.

- **Direct sharing.** Share an album, a folder or a single document with a friend's HomeOS. Transfers are peer-to-peer and end-to-end encrypted.
- **Explicit trust.** You connect only with people you choose, by exchanging keys. No public directory, no discovery, no strangers.
- **Pooled computing power.** Friends can lend you spare CPU, GPU or storage, and you can lend yours. Heavy jobs like transcoding, AI inference or large backups can run across your network.
- **Mutual backup.** Host a friend's encrypted backup while they host yours. Neither side can read the other's data.
- **Workload policies.** Every job and dataset is tagged `home only`, `trusted friends` or `my network`. Nothing runs or travels beyond what you allow.
- **Visible and fair.** See who uses your resources and how much, and revoke access at any time.

## You are in control

- **No account, no subscription, no lock-in.** HomeOS works without registration. Apps are standard containers you can inspect, export and move.
- **Opt-in for everything.** Remote access, cloud backups, telemetry and updates are visible and reversible.
- **Simple on the surface, open underneath.** A clean UI for everyday use, plus full Docker Compose access for those who want it.
- **Open source.** Reproducible builds and a public security policy.

## Honest limits

- Connections between homes are direct whenever possible. When networks block that, traffic goes through a relay that you or a friend operate. The relay only sees encrypted data.
- Data processed on a friend's hardware is visible to that hardware while it is being processed. Use `home only` for anything you would not hand to that person.
- If you lose all your keys and recovery shares, your data is gone. That is the price of nobody else being able to read it.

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
