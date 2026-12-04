# Design

## Context

The request names thirty backlog files in three lists of ten, chosen on main (2e10ebe) by entry count, every ## and ### heading counted, leaving out sixteen files Glass warm round 2 will touch. Several waiting sprints touch the same code first (tools, facet, the first sweep, features, deferred, containers, the reading-view and Mermaid sprints), and round 2 is not yet planned, so the triage happens at delivery.

## Decisions

- Three sprint files, one second apart, ten tasks each, one per backlog file, in the order given, no split. Within each task the security entries come first in its Accepted when (the process runner 4, the configuration 6, the plugin file requests 2, the plugin host 1, the CI workflow 6, the :normal handler 1).
- Each Where line gives the file's length at planning (2e10ebe), its classes and the methods the entries name, the range of lines the entries cite, and the sprints and held files the task meets.
- Every entry moves whole into its task's Entry, so the thirty backlog files are left empty and are removed. A script checked that every non-blank line of every file below its title is in its sprint file, indented, before the removal.
- The user's hold reads, for an entry of a swept file, as: a live entry that changes the look, or whose fix needs a held file before round 2 merges, goes to docs/sprints/deferred.md for after round 2. The tasks name the cases seen at planning: the plugin host move (window_requests.rb), the git_signs part of the PATH entry (its runner fix in carat/drivers/process_runner.rb is made in sweep two), the git_signs and plugin_api.rb parts of the capture-deadline entries (file_requests.rb's message is made from the runner's deadline in sweep two), the finder preview highlight, the read-only marker (status_bar.rb), and the message levels, pager, and match count (frame_presenter.rb).
- Queue items were matched by their sprint-32 sweep note numbers and by the headings their earlier lines quoted: `paste-tidy` (sweep 10, 11, the paste that never ends, here; sweep 6, 7, 8 and the normal-mode paste in the first sweep) and `plugin-host-move` (its one heading in test/lint.rb.md) leave the queue, each queue line in its task's Entry; the others are narrowed. `editing-tidy` names only topics (tab width, clamp, shift width), no heading or note, so it stays as written; `search-count` keeps its line, the entry it shares going to deferred.md as a look change.
- The feature queue was 8 bytes under its budget; the Hold decision now names the five sprints merged since it was written (#359, #360, #361, #364, #365) by pull request and lists only the waiting files, so the new decision fits; the full held list lives at the top of the backlog queue.
- The deferred sprint delivers before these sweeps; its task 1 is narrowed to leave out the thirty files, which their sweeps close.
- tools/workflow_test.sh's v1-records row checked that the process runner's backlog file stays; it is now in sweep two, so the row checks two held files, frame_presenter.rb.md and docs/compatibility.md.md; the tools/tools_test.sh case running the group is renamed, as the cases gate asks of a changed tool script.

## Risks

- The sprint files are large (about 124, 87, and 76 KB). The contributor reads them task by task, and a deferred task's whole entry goes to docs/sprints/deferred.md, so nothing is lost if a task is left.
- Round 2 may land before or after a sweep; each task says which held files it meets, so the delivery can tell at its base.
