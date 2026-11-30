# Design

## Context

CLAUDE.md is read by every session and every agent. The user's direction (2026-11-30): keep it simple, not 30 KB; the security review belongs to the contributor; the conventions go to the contributor as a table of contents; v1's machinery is dropped entirely; the hard rules are checked before any pull request opens and before the merge.

## Decisions

- CLAUDE.md keeps five sections: the project in three lines with what to read first, Hard rules, Git, Workflow, Commands. Nothing else.
- The hard rules section says where they are checked: before the push that opens the pull request (`tools/gates.sh static`, `tools/v2.sh pr`, `tools/v2.sh preflight push`) and before the merge (CI's text check with main's scanner, and the v2 merger's guard on the squash message). A merge by hand on GitHub skips the merger's guard; no check can read the message typed there before it lands.
- The moved text is moved word for word, so no rule changes in the move: `docs/conventions.md` (Stack, Layout, Commands, Coding conventions) and `docs/pull-requests.md` (the Pull request description standard).
- The OpenSpec pin stays as one CLAUDE.md line, since the tools test keeps the four copies of the pin equal.
- v1's files stay until they are removed; their rules no longer live in CLAUDE.md, and the tools test cases that read them there go.
- The CLAUDE.md budget becomes 4096 bytes, a reviewed line of the docs lint.

## Risks

- An agent of v1 that cites a CLAUDE.md section now finds it in `docs/conventions.md` or `docs/pull-requests.md`; v1 is on its way out.
