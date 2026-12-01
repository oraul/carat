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
- Where: `tools/agent_guard.sh` (its refusal message naming the removed run state's push, and the forms of the removed run state, lane facts, CI wait, and the open_pr wait step, the merger profile and its merge_tool check, whose cases the v1 removal dropped with the v1 merger, and the CHANGE and RECORDS assignments before tools/gates.sh and the forms of its removed gates), the v1 steps of `tools/open_pr.sh`, `write`, which reads the removed run state's body file, and `message`, which the guard's merge cases use, and their cases in `tools/tools_test.sh`
- Accepted when: no guard message or form names a removed v1 tool, and the guard's cases pass
- Entry: agent_guard.sh's v1 forms outlived the v1 removal, which kept the guard unchanged; the change that removes the origin fingerprint pin edits the guard's hooks and tests and takes these with it.

## Close the backlog entries left on removed v1 code

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Close the backlog entries left on removed v1 code
- Where: the kept files under `docs/backlog/`, such as `docs/backlog/tools/gates.sh.md`, whose entries name only code the v1 removal deleted
- Accepted when: no kept backlog entry's only location is removed v1 code, each one closed as gone with the removal named
- Entry: the v1 removal deleted the backlog files of removed files but left entries in kept backlog files whose only location is removed v1 code (backlog entries whose only location is removed v1 code), such as the duplicate INSTRUCTION_RECORDS_RE; the planner closes them as gone when it next plans from the backlog.

## Keep the runner's git off global configuration

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Keep the runner's git off global configuration
- Where: the fetch, merge, commit, and push commands of `.claude/workflows/deliver-v2.js`, the outcome commit after verify, which no origin gate precedes, and the runner profile of `tools/v2_guard.sh`
- Accepted when: a hooks path or an insteadOf in the global or system configuration acts on none of the runner's git commands, and the push still authenticates
- Entry: the gates read no global or system configuration, but the runner's own git commands do, so branch code run by the checks that writes a hooks path there could act on the fetch or the commit; every runner git command had this before the v1 removal, and the fix must keep the push's credentials and pass the runner's guard, which refuses a hooks path on the command line.

## Stop when the merger reports a conflict on a main already merged

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Stop when the merger reports a conflict on a main already merged
- Where: the merge of main in `.claude/workflows/deliver-v2.js`, after the merge gates
- Accepted when: a conflict reported while origin/main is already an ancestor of HEAD stops the run with that reason, asking no contributor and pushing nothing again, with a flow2 scenario for it
- Entry: the merge of main then has nothing to commit, so its commit fails and the contributor is asked to resolve a conflict that does not exist; treating it as success instead pushes the same head into the same conflict until the ship limit.
