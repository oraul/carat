# Deferred

Sprint tasks a delivery did not finish, each with its whole entry.

## Remove the origin fingerprint pin

- From: the user's decision of 2026-11-30
- Source: the user's decision of 2026-11-30
- Heading: Remove the origin fingerprint pin
- Where: the hook line of every agent under `.claude/agents/`, `ORIGIN_IDS` in `.claude/workflows/deliver-change.js`, and the guard cases of `tools/tools_test.sh` that check the pin
- Accepted when: no agent hook line, `ORIGIN_IDS`, or guard case holds the pinned digest, and the hooks still fetch the guard from origin's main
- Entry: once workflow v2 is complete, remove the pinned digest of origin's address from the agent hooks, in its own small change with a security review; the guards already refuse the ways an agent could repoint origin, so the pin adds little.
