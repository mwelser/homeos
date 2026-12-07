# Working with AI (Claude)

Two maintainers develop HomeOS with Claude as a team member that drafts, implements and reviews. Humans decide.

## Shared context lives in the repo

Claude has no memory shared between the maintainers' sessions. Everything Claude must know is written down here:

- `CLAUDE.md` — rules Claude follows in this repo
- `docs/project-context.md` — project memory: people, agreements, status, decision log, open items
- `docs/` — vision, architecture, ADRs, guidelines

If a decision is made in a chat, it is not made until it is in the repo (usually as an ADR).

## Where to use what

| Task | Tool |
|---|---|
| Concepts, architecture discussions, drafts | Claude chat → result committed as Markdown/ADR |
| Implementation | Claude Code in the repo (local or web) |
| Review, questions on issues/PRs | `@claude` via the Claude GitHub App |
| Planning | GitHub Issues + Project board |

## Workflow per feature

1. Issue with goal and acceptance criteria.
2. Claude drafts a plan in the issue → owner approves.
3. ADR first if architecture/security is affected.
4. Claude Code implements on a branch, with tests.
5. PR: `@claude` review **and** review by the other maintainer.
6. Merge when CI is green.

## Rules for AI-generated code

- The maintainer who merges AI-generated code must understand it. "Claude wrote it" is not a review.
- Security-critical code (see `security.md`) gets line-by-line human review.
- Claude must not add dependencies, `unsafe`/cgo, network calls or crypto choices without saying so explicitly in the PR description.
- Prompts that produced significant designs are summarized in the PR or ADR, not lost in chat history.

## Weekly rhythm

- 30 min sync between maintainers: board, open ADRs, next week.
- End of phase: retro, update `roadmap.md`.
