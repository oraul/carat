# Deferred

Sprint tasks a delivery did not finish, each with its whole entry.

## Remove the origin fingerprint pin

- From: the user's decision of 2026-11-30
- Source: the user's decision of 2026-11-30
- Heading: Remove the origin fingerprint pin
- Where: the hook line of every agent under `.claude/agents/` and the guard cases of `tools/tools_test.sh` that check the pin
- Accepted when: no agent hook line or guard case holds the pinned digest, and no comment names the removed `ORIGIN_IDS`, and the hooks still fetch the guard from origin's main
- Entry: once workflow v2 is complete, remove the pinned digest of origin's address from the agent hooks, in its own small change with a security review; the guards already refuse the ways an agent could repoint origin, so the pin adds little.

## Trim agent_guard.sh's v1 forms

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Trim agent_guard.sh's v1 forms
- Where: `tools/agent_guard.sh` (its refusal message naming the removed run state's push, and the forms of the removed run state, lane facts, CI wait, and the open_pr wait step) and their cases in `tools/tools_test.sh`
- Accepted when: no guard message or form names a removed v1 tool, and the guard's cases pass
- Entry: agent_guard.sh's v1 forms outlived the v1 removal, which kept the guard unchanged; the change that removes the origin fingerprint pin edits the guard's hooks and tests and takes these with it.
