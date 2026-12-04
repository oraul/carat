# Deferred

Sprint tasks a delivery did not finish, each with its whole entry.

## Contributor guard refuses the GROUP make variable that the generators now take

- From: the review of architecture-map 2026-12-04, round 1.1 (severity medium)
- Source: task 5.6 of the architecture-map change
- Heading: Contributor guard refuses the GROUP make variable that the generators now take
- Where: `MAKE_VARS` and `make_var()` of `tools/agent_guard.sh` (line 84), the guard case at line 606 of `tools/tools_test.sh`, and the `guard-group` group of `tools/architecture_map_test.sh`
- Accepted when: `MAKE_VARS` admits GROUP and no longer AREA, the guard case of `tools/tools_test.sh` takes `GROUP="Ex commands and files"`, a case holds a GROUP value with spaces passing the guard, and `sh tools/architecture_map_test.sh guard-group` passes, after which `guard-group` joins the default groups of that script and its `expect` row joins `tools/tools_test.sh`
- Entry: the architecture-map change renamed the generator variable from AREA to GROUP in the Makefile, `tools/new.sh`, `docs/examples.md`, and the README, but the contributor profile admits only the variables of MAKE_VARS, so `make new-use-case NAME=x GROUP='Windows tabs and buffers'` is refused with "refuse the make variable GROUP" while the AREA form no longer works either, and nothing notices because `tools/tools_test.sh` still runs the guard case with AREA=12; the like-for-like fix is to put GROUP in MAKE_VARS in place of AREA and update those cases, no new reach. The orchestrating session decided and approved it on 2026-12-04, but the permission system refused the edit to `tools/agent_guard.sh` and that refusal stands, so the user decides in the morning. The red test is already committed as the `guard-group` group, run only when named.

## The contributor agent still says the map gives the area of each file

- From: the review of architecture-map 2026-12-04, round 1.1 (severity advisory)
- Source: task 5.7 of the architecture-map change
- Heading: The contributor agent still says the map gives the area of each file
- Where: line 32 of `.claude/agents/contributor.md`
- Accepted when: the line reads "`docs/codebase-map.md`: the group of each file, and the Rules line naming what applies there", that one word alone changing and nothing else in the file
- Entry: the map is now layers and context groups with no areas, so the word "area" in the contributor agent's reading list is stale; the like-for-like fix is one word, "area" to "group". The orchestrating session decided and approved it on 2026-12-04, but the edit lies under `.claude/` and the permission system refused the guard edit of the same round, so the user decides in the morning. The red test is the `agent-wording` group of `tools/architecture_map_test.sh`, run only when named; once the word changes it joins the default groups.

## Rename and delete still follow a directory swapped for a link

- From: the review of security-guards 2026-12-04, round 1.6 (severity advisory)
- Source: the review of the security-guards change, no sprint task
- Heading: Rename and delete still follow a directory swapped for a link
- Where: `carat/use_cases/files/delete_path.rb` and `carat/use_cases/files/rename_path.rb`, which check the directory by path and then act by path, against `create_within` of `carat/drivers/disk_files.rb`, which holds the parent by its descriptor
- Accepted when: a rename and a delete act inside a parent held by its descriptor, so a directory swapped for a link between the check and the act is never followed, each with a test row that swaps the directory, or the entry records the Spinel limit that stops it
- Entry: only the create is safe against a swap between the caller's check and the act; rename and delete act by path, so an attacker with write access to the tree could swap a checked directory for a link and have the act land outside the root; the fix is rename and delete by descriptor on the port (a `renameat` and an `unlinkat` form beside `create_within`), and whether Spinel can reach those calls is not yet known.
