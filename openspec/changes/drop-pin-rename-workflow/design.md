# Design: drop the origin pin, trim the guard, and rename workflow v2

## Decisions

- One OpenSpec change with one task per theme: the guard trim with open_pr's steps, the pin, and the rename with its docs. The rename goes last, so the earlier tasks' test commands still name `tools/v2_test.sh` at their commits.
- The guard keeps the contributor profile's behavior exactly; only the paths no live agent reaches go. The contributor's cases stay as they are.
- The pin gives way to a scheme check, `${u%%:*}` equal to https, which names no address: a local path, file:, ssh, or a remote helper still cannot serve the guard, and no URL enters the repository. The check no longer tells origin's hosted repository from another https one: branch code run by the checks that rewrites remote.origin.url to another hosted repository would have the next hook fetch that repository's guard. The user accepted this when deciding to drop the pin; the guards keep an agent itself from repointing origin (no git remote set-url, no write under .git).
- Where dropping the prefix leaves no name (`v2.sh`, `v2_guard.sh`, `v2_test.sh`), the file takes the word workflow; the state, copy, and worktree paths become `build/workflow/`, `.git/workflow/`, and `tmp/.deliver-NAME`.
- The archived changes keep their old names, as records of what was written then.

## How this change is pushed

This change is pushed from the main session, like remove-workflow-v1: it renames the workflow and its agents and edits the guard every hook fetches from main, so a delivery through the workflow would run the names it is removing.
