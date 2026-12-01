# Deferred

Sprint tasks a delivery did not finish, each with its whole entry.

## Close the backlog entries left on removed v1 code

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Close the backlog entries left on removed v1 code
- Where: the kept files under `docs/backlog/`, such as `docs/backlog/tools/gates.sh.md`, whose entries name only code the v1 removal deleted, and the entries that name the v1 agent files `.claude/agents/contributor.md`, `planner.md`, `merger.md`, or `runner.md` by line, now the four agent files the rename reused, whose lines they no longer match, and the entries about the read, close, merger, and runner profiles of `tools/agent_guard.sh` and the `write`, `message`, and `wait` steps of `tools/open_pr.sh`, which the trim-guard-rename-workflow change removed
- Accepted when: no kept backlog entry's only location is removed v1 code, each one closed as gone with the removal named
- Entry: the v1 removal deleted the backlog files of removed files but left entries in kept backlog files whose only location is removed v1 code (backlog entries whose only location is removed v1 code), such as the duplicate INSTRUCTION_RECORDS_RE; the planner closes them as gone when it next plans from the backlog.

## Keep the runner's git off global configuration

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Keep the runner's git off global configuration
- Where: the fetch, merge, commit, and push commands of `.claude/workflows/deliver.js`, the outcome commit after verify, which no origin gate precedes, and the runner profile of `tools/workflow_guard.sh`
- Accepted when: a hooks path or an insteadOf in the global or system configuration acts on none of the runner's git commands, and the push still authenticates
- Entry: the gates read no global or system configuration, but the runner's own git commands do, so branch code run by the checks that writes a hooks path there could act on the fetch or the commit; every runner git command had this before the v1 removal, and the fix must keep the push's credentials and pass the runner's guard, which refuses a hooks path on the command line.

## Stop when the merger reports a conflict on a main already merged

- From: the review of the v1 removal, 2026-11-30
- Source: the code review of chore/remove-workflow-v1
- Heading: Stop when the merger reports a conflict on a main already merged
- Where: the merge of main in `.claude/workflows/deliver.js`, after the merge gates
- Accepted when: a conflict reported while origin/main is already an ancestor of HEAD stops the run with that reason, asking no contributor and pushing nothing again, with a flow2 scenario for it
- Entry: the merge of main then has nothing to commit, so its commit fails and the contributor is asked to resolve a conflict that does not exist; treating it as success instead pushes the same head into the same conflict until the ship limit.
