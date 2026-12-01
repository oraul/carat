# Design: trim the guard and rename workflow v2

## Decisions

- One OpenSpec change with one task per theme: the guard trim with open_pr's steps, the pin (later restored), and the rename with its docs. The rename goes last, so the earlier tasks' test commands still name `tools/v2_test.sh` at their commits.
- The guard keeps the contributor profile's behavior exactly; only the paths no live agent reaches go. The contributor's cases stay as they are.
- The pin stays. The change first replaced it with a check of origin's scheme, then of https with a host; round 1's reviews showed the first let a bare https, https:PATH, and https::X through, and that any https origin branch code points at would serve the guard. The user decided on 2026-12-01 to keep the pin, which already refuses all of these.
- Where dropping the prefix leaves no name (`v2.sh`, `v2_guard.sh`, `v2_test.sh`), the file takes the word workflow; the state, copy, and worktree paths become `build/workflow/`, `.git/workflow/`, and `tmp/.deliver-NAME`.
- The archived changes keep their old names, as records of what was written then.

## How this change is pushed

This change is pushed from the main session, like remove-workflow-v1: it renames the workflow and its agents and edits the guard every hook fetches from main, so a delivery through the workflow would run the names it is removing.

## Merging it

A delivery in progress when this merges keeps its worktree at `tmp/.v2-CHANGE` and its state at `build/v2/CHANGE`, which the renamed workflow no longer finds, and its old agents' hooks fetch a guard main no longer holds: finish or drop every delivery before the merge.
