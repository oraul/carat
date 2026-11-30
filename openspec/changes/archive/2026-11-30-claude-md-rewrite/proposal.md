# Proposal: rewrite CLAUDE.md short

## Why

CLAUDE.md grew to 30,718 bytes against a 30,720-byte budget, most of it the machinery of the v1 delivery workflow (lanes, run state, sprint planning, groom, backlog rules) and restatements of rules held elsewhere. Every session reads it whole. With workflow v2 merged, the user asked for a simple CLAUDE.md that holds only what every session must obey and points to the rest.

## What Changes

- Rewrite CLAUDE.md to about 2 KB: what carat is and what to read first, the hard rules (checked before the pull request opens and before the merge), the git formats, workflow v2, and the commands.
- Move the Stack, Layout, Commands, and Coding conventions sections, word for word, to `docs/conventions.md`; the code map's Rules lines point there, and the v2 contributor's agent file gets a table of contents of the conventions.
- Move the Pull request description standard, with its example, to `docs/pull-requests.md`; the docs lint reads the example's line wraps there, and the v2 contributor and workflow point at it.
- Drop the security review from CLAUDE.md, since the contributor's review loop runs it, and drop the v1 workflow's rules, which the user agreed to drop entirely.
- Lower the docs lint budget of CLAUDE.md to 4096 bytes, so it stays short.
- Remove the tools test cases that checked v1's sentences inside CLAUDE.md.
- Record in `docs/sprints/deferred.md` the user's decision to remove the origin fingerprint pin from the agent hooks once v2 is complete.

## Impact

- README.md: the CLAUDE.md budget, and v2 named as the delivery workflow with its review loop.
- docs/architecture.md: unchanged, no behavior or layer changes.
