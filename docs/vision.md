# Vision

## Mission

> **Bring cloud services back into your own four walls. Privacy & security first. My data — my identity.**

- **Back home:** photos, documents, backups, sharing and AI run on hardware you own, at home — not rented from a platform.
- **Privacy & security first:** encrypted by default, your key, no company in between, honest about limits.
- **My data:** you decide who sees what — person, group, app or agent — and you can see what happened.
- **My identity:** your digital identity is yours, not an account at a platform. You are known to your people by your own keys; you sign in to your apps with your HomeOS, not with "Sign in with Google/Apple". This is about ownership, not anonymity — your people know who you are.

## Problem

Photos, documents and private records live on platforms owned by others. They are scanned, indexed, used to train models and tied to accounts that can be locked, priced up or shut down. Self-hosting fixes ownership but today it is either too technical (TrueNAS, Proxmox) or too closed and shallow (consumer NAS, appliance home servers).

## What HomeOS is

A home cloud operating system that:

1. **Keeps the most personal data at home** — photos and documents first — encrypted with keys only the owner holds.
2. **Connects trusted people directly** — friends' HomeOS nodes form a private, distributed cloud for sharing, mutual backup and pooled compute, without a company in between.
3. **Lets AI work for the owner, not on the owner** — agents can be plugged in, but only with explicit, scoped, revocable and logged access. HomeOS is the gatekeeper, not the assistant: no own agents or models.
4. **Runs as an appliance** — boots on ordinary x86 hardware, updates atomically, needs no Linux knowledge for daily use.

## Who it is for

| Persona | Needs |
|---|---|
| **Privacy-aware household** | Replace iCloud/Google Photos and a document drawer; simple; nothing leaks |
| **Technical owner** | Full control, standard containers, Compose access, auditable |
| **Circle of friends/family** | Share albums and back each other up without accounts at a third party |

## Principles (ranked — earlier wins on conflict)

1. **Security and privacy** over convenience.
2. **User control** over automation. Default deny; opt-in for everything that leaves the node.
3. **Honesty** about limits. We document what we cannot protect against.
4. **Simplicity** for the everyday user, **openness** for the expert. Usability decides adoption: HomeOS must be as easy as the cloud it replaces — secure by default without the user having to do anything, nothing to install on computers (browser + phone app).
5. **No lock-in.** Standard formats, standard containers, exportable data.

## Non-goals

- Not a SaaS. No hosted HomeOS cloud that holds user data.
- Not a general-purpose hypervisor or homelab toolkit (Proxmox exists).
- Not an open, public P2P network. Friend-to-friend only.
- Not a custom kernel.

## Success looks like

- A non-technical person sets up HomeOS, moves their photo library off a big cloud, and shares an album with a friend's HomeOS — without creating an account anywhere.
- An external security audit finds no critical issues in key handling.
- A user can explain, from the UI alone, which agent or friend can see which data.
