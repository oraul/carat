# Sprint 20261204T215000Z

Decisions: the user's requests of 2026-12-04 ("Create a new plan to sweep more backlog stuff what's the top 10 files with most stuff to fix?", then "So we can plan three times the same idea, each plan will get the others top 10", then "For the ones that will affect the glass warmer, set on hold and add other files") plan three sweep sprints, one sprint file each, written in one run: docs/sprints/sprint.20261204T215000Z.md (sweep two), docs/sprints/sprint.20261204T215001Z.md (sweep three), and docs/sprints/sprint.20261204T215002Z.md (sweep four), each holding ten backlog files, the files with the most entries on main (2e10ebe, counting every ## and ### entry) among those Glass warm round 2 will not touch, no split, on the recipe of the first sweep (docs/sprints/sprint.20261204T002453Z.md) and the tools sprint (docs/sprints/sprint.20261203T225535Z.md): one task per backlog file, in the order given; this file is sweep two (change backlog-sweep-two, branch chore/backlog-sweep-two): docs/backlog/carat/drivers/process_runner.rb.md (20; triaged against git-tools, merged as 2e10ebe, which may have fixed some), docs/backlog/carat/use_cases/operate.rb.md (16), docs/backlog/test/lint.rb.md (14), docs/backlog/carat/domain/motions.rb.md (14), docs/backlog/carat/testing.rb.md (13), docs/backlog/carat/domain/config.rb.md (13), docs/backlog/carat/domain/buffer.rb.md (13), docs/backlog/carat/use_cases/search/find_match.rb.md (11), docs/backlog/carat/use_cases/plugins/file_requests.rb.md (11), docs/backlog/carat/domain/text_objects.rb.md (11): 136 entries, each moved here whole and its backlog file removed; each task (1) closes as gone, with the removal or rewrite named, every entry whose code or text no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a row that fails before its fix, a task's security entries first; the triage happens at delivery, against main then, since facet-polish, tools-backlog, the first sweep, features, containers and Glass warm round 2 may land first, so each Where line gives the file's lines at planning and the lines the entries cite; a live entry that turns out to change the look (colours, glyphs, icons, motion, the design rules), or whose fix needs a file held for round 2 while round 2 has not merged (the planner's reading of the user's hold), is recorded in docs/sprints/deferred.md for after round 2 instead of fixed here; on hold until Glass warm round 2 merges (the user's decision, recorded in docs/queue-feature.md's Decisions and at the top of docs/queue-backlog.md), their backlog files left where they are: docs/backlog/carat/adapters/frame_presenter.rb.md (41), docs/backlog/docs/compatibility.md.md (16), docs/backlog/carat/use_cases/plugins/window_requests.rb.md (16), docs/backlog/carat/plugins/git_signs/plugin.rb.md (16), docs/backlog/carat/domain/command_grammar.rb.md (13), docs/backlog/carat/plugins/finder/plugin.rb.md (12), docs/backlog/carat/plugins/explorer/plugin.rb.md (12), docs/backlog/carat/use_cases/discovery/follow_palette.rb.md (10), docs/backlog/carat/adapters/tab_bar.rb.md (10), docs/backlog/carat/adapters/status_bar.rb.md (10), docs/backlog/carat/adapters/editor_assembly.rb.md (10), docs/backlog/carat/plugin_api.rb.md (9), docs/backlog/carat/plugins/explorer/tree.rb.md (7), docs/backlog/carat/adapters/input_controller.rb.md (7), docs/backlog/carat/domain/themes.rb.md (6), docs/backlog/carat/domain/status_slots.rb.md (6), the code facet-polish changes (round 2 re-skins the same surfaces) plus the theme, icon, colour, and explorer-row files, the next sweep's candidates after round 2 merges; ties broken by the orchestrating session, as the user allowed it to decide (core code before tests and workflows; at 6, test/adapters_hover.rb and .github/workflows/main.yml stay in the backlog); ordering: the three go on track A in order (two, three, four) after the first sweep (docs/sprints/sprint.20261204T002453Z.md) and deferred (docs/sprints/sprint.20261203T220602Z.md); workflow hardening (docs/sprints/sprint.20261204T180731Z.md) keeps its priority over every waiting sprint; recorded in docs/queue-feature.md's Decisions; delivered under the overlap rule the user set on 2026-12-04 (no code shared with a running delivery beyond docs/, openspec/, Makefile, carat/adapters/editor_assembly.rb, test/lint.rb, bench/keys.rb, tools/tools_test.sh and README.md); from docs/queue-backlog.md, `plugin-host-move`, whose one heading is task 3's first entry, leaves Pool item 11 (its queue line in task 3's Entry), and the items naming entries both here and elsewhere are narrowed to what is left: `domain-tidy` (74, task 1; 28 and 29, task 7), `sweep-bugs` (its operate.rb:212 part, sweep 29, task 2), `testing-tidy` (79, task 3; 77 and 80, task 5), `plugin-api-requests` (the host-move heading, task 3), `domain-names-tidy` (8, task 4; 7, task 10), `comment-wrap-tidy` (77, task 5), `config-trust-tidy` (its two config.rb headings, task 6), `config-guards-c` and `-f` (the Spinel empty-array heading, task 6), and `drivers-lsp-lows-b` (its four process_runner.rb headings, task 1); the deferred sprint's task 1 (docs/sprints/sprint.20261203T220602Z.md) is narrowed to leave out the thirty backlog files of the three sweeps, which close their own v1 entries; tools/workflow_test.sh's v1-records row, which named docs/backlog/carat/drivers/process_runner.rb.md as a kept backlog file, names two held backlog files instead, and the tools/tools_test.sh case running that group is renamed, as the cases gate asks of a changed tool script.

## Task 1: The process runner's backlog is triaged after the git tools and its live entries fixed

- Source: docs/backlog/carat/drivers/process_runner.rb.md (20 entries); docs/queue-backlog.md Pool item 10, `domain-tidy` (its sweep 74, whose entry is in this file; the line narrowed), Pool item 11, `drivers-lsp-lows-b` (its four headings in this file: the outbox bound, the reader's queue bound, relative PATH entries, the reused pid; the line narrowed)
- Heading: ## The language server outbox has no bound; ## The process runner's reader queues bodies without a bound; ### ProcessRunner#capture override lacks its return in prose; ### capture now times out on exactly 64 KiB with stdout held open; ### ProcessRunner class comment describes the old capture loop; ### cut_point carries a guard that cannot fail and belongs in Domain::Utf8; ### Relative PATH entries let git_signs run a project's ./git; ### capture leaves a child past the output limit running; ### The language server stop signals TERM before the writer sends the queued shutdown; ### ProcessRunner repeats its spawn and signal bodies (sprint-16 sweep quality); ### Misleading contract (sprint-20 sweep quality, process_runner.rb:71); ### The process runner's stop can signal a reused pid; ### carat/drivers/process_runner.rb:133: start_quiet repeats start (line 198): the same Process.spawn and (sprint-22 sweep quality); ### carat/drivers/process_runner.rb:217: names Domain::RpcFramer and Domain::ServiceMessage (line 225) without requiring them (sprint-22 sweep quality); ### capture starts a waiter thread per program at carat/drivers/process_runner.rb:121 (sprint-28 sweep quality, note 41); ### start_quiet and start (line 219) repeat the same program_path at carat/drivers/process_runner.rb:136 (sprint-30 sweep quality, note 38); ### the class comment and the map's area 17 entry at carat/drivers/process_runner.rb:10 (sprint-30 sweep quality, note 39); ### program_path uses a name holding a slash as given at carat/drivers/process_runner.rb:151 (sprint-30 sweep quality, note 44); ### the class comment has one overlong line and broken at carat/drivers/process_runner.rb:23 (sprint-30 sweep quality, note 75); ### duplication: start_quiet and start (219) are the same program lookup at carat/drivers/process_runner.rb:136 (sprint-32 sweep quality, note 74)
- Where: carat/drivers/process_runner.rb:1 to :460 (460 lines at planning, 2e10ebe), :6 (Carat), :7 (Drivers), :41 (ProcessRunner), :76 (spawn), :100 (write), :114 (stop), :126 (capture), :292 (start_quiet), :306 (program_path), :321 (collect), :341 (cut_point), :352 (kill), :361 (terminate), :375 (start), :439 (drain), :451 (write_bytes); the entries cite :10 to :217 as of their writing; git-tools (2e10ebe, #365) changed the runner and its tests and may have fixed some entries; the deferred sprint (docs/sprints/sprint.20261203T220602Z.md, task 3) names its clock reads and delivers first; the containers sprint (docs/sprints/sprint.20261203T220603Z.md) also changes it, so the overlap rule keeps the two deliveries apart; test/drivers_process_runner.rb, test/drivers_program_job.rb, test/drivers_program_task.rb; the relative PATH entry's runner part is carat/drivers/process_runner.rb's program_path, and its git_signs part names carat/plugins/git_signs/plugin.rb, held for Glass warm round 2
- Accepted when: each of the 20 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the four security entries first (the language server outbox and the reader's body queue each bounded, a program name resolved only through absolute PATH entries so a project's ./git never runs, stop never signalling a reaped pid), each with a test/drivers_process_runner.rb or test/drivers_program_job.rb row (make test-one T=test/drivers_process_runner.rb) that fails before its fix; an entry git-tools fixed closed citing its commit and test; the repeated entries (start_quiet and start, five times; the class comment, four times; the capture deadline) fixed once, the others closed as duplicates; the relative PATH entry's runner fix, program_path in carat/drivers/process_runner.rb, made here if it needs no held file, and only its git_signs part, a change to carat/plugins/git_signs/plugin.rb before Glass warm round 2 merges, recorded in docs/sprints/deferred.md; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/drivers/process_runner.rb.md (20):
  ## The language server outbox has no bound

  - Where: the per-child outbox queue in `carat/drivers/process_runner.rb` (line 58 at eb63fb4). Periodic security Low (5).
  - Why it matters: a server that stops reading its input makes every `didOpen` and `didChange` body accumulate in editor memory.
  - Fix outline: count the queued bytes per handle and treat the server as crashed past a cap, with a driver test over a child that never reads. Queued in `lsp-client-tidy`.
  - Category: security
  - Added: 2026-11-07

  ## The process runner's reader queues bodies without a bound

  - Where: the reader thread in `carat/drivers/process_runner.rb` (line 106 at fb09c6b). Periodic security Low (4) at fb09c6b.
  - Why it matters: it queues every framed body of up to `BODY_LIMIT` with no bound while the gateway drains 64 per idle tick, so a flooding language server can exhaust the editor's memory.
  - Fix outline: cap the queued bodies or bytes per handle and stop the server with an overflow message past the cap, with a driver row. Queued in `lsp-client-tidy`.
  - Category: security
  - Added: 2026-11-07

  ### ProcessRunner#capture override lacks its return in prose
  - Location: carat/drivers/process_runner.rb:76
  - Why: capture overrides the port with only a `# @rbs argv:` line and no return in prose, against the inline RBS rule for overrides.
  - Fix: add a comment stating it answers the output or nil.
  - Category: editor
  - Added: 2026-11-16

  ### capture now times out on exactly 64 KiB with stdout held open
  - Location: carat/drivers/process_runner.rb:110
  - Why: the loop waits for a byte past CAPTURE_LIMIT or the end, so a program printing exactly 65,536 bytes and holding stdout open (a background child) now times out to nil where it answered before.
  - Fix: keep the < loop and trim an incomplete trailing sequence of the kept 64 KiB with the Domain::Utf8 character-size logic instead of reading past the limit.
  - Category: editor
  - Added: 2026-11-16

  ### ProcessRunner class comment describes the old capture loop
  - Location: carat/drivers/process_runner.rb:15
  - Why: the class comment still says capture reads until CAPTURE_LIMIT bytes are kept, while collect now reads past the limit and cuts before a character.
  - Fix: reword the class comment to match collect's.
  - Category: editor
  - Added: 2026-11-16

  ### cut_point carries a guard that cannot fail and belongs in Domain::Utf8
  - Location: carat/drivers/process_runner.rb:131
  - Why: the at > 0 guard can never fail (at starts at CAPTURE_LIMIT and drops at most 3), and a backward UTF-8 boundary belongs beside Domain::Utf8.boundary.
  - Fix: drop the guard and move cut_point to Domain::Utf8 as the backward counterpart of boundary.
  - Category: editor
  - Added: 2026-11-16

  ### Relative PATH entries let git_signs run a project's ./git

  - Location: carat/drivers/process_runner.rb:98, carat/use_cases/plugins/file_requests.rb:139 (sprint-9 review, security Low (5)); queued in `process-capture-hardening`.
  - Why it matters: run_program looks the program up on the PATH and the no-slash check does not stop a relative or empty PATH entry (".", "::", a trailing ":"); git_signs is on by default and runs git when it activates, so opening carat in a checkout shipping an executable ./git runs it with no user action.
  - Fix outline: resolve argv[0] against only the absolute PATH directories, spawn the absolute path found, refuse when none is found; a driver test with PATH=".:..." and a planted program in the working directory.
  - Also: carat/use_cases/plugins/file_requests.rb
  - Category: security
  - Added: 2026-11-16

  ### capture leaves a child past the output limit running

  - Location: carat/drivers/process_runner.rb:87 (sprint-9 review, quality); queued in `process-capture-hardening`.
  - Why it matters: capture kills the child only on timeout; when the output passes CAPTURE_LIMIT it closes the pipe and detaches, so a child ignoring SIGPIPE runs on with no deadline.
  - Fix outline: kill the child unless collect read the output to its end; a case with a SIGPIPE-ignoring child.
  - Category: editor
  - Added: 2026-11-16

  ### The language server stop signals TERM before the writer sends the queued shutdown
  - Location: carat/drivers/process_runner.rb:81
  - Why: `stop` sends TERM on the editor thread before the writer thread has written the shutdown and exit requests the gateway queues, so the graceful language server shutdown is usually skipped and the server ends without flushing its state.
  - Fix: have the writer drain signal and detach after it closes the child's input (the pid still unreaped), keeping the immediate TERM only where nothing may wait, or say in the `ProcessPort` comment that shutdown is best effort.
  - Category: editor
  - Added: 2026-11-17

  ### ProcessRunner repeats its spawn and signal bodies (sprint-16 sweep quality)

  - Location: carat/drivers/process_runner.rb:124 and :189 (start_quiet, start), :166 and :175 (kill, terminate).
  - Why: the same Process.spawn with different streams, and two signal bodies differing in the signal and guard.
  - Fix outline: one spawn helper taking the environment and streams, one signal(name, pid) with the guard. Pool item `lsp-tidy`.
  - Category: editor
  - Added: 2026-11-18

  ### Misleading contract (sprint-20 sweep quality, process_runner.rb:71)

  - Location: `carat/drivers/process_runner.rb:71`
  - Why: misleading contract: write answers true after the writer thread has already stopped on a broken pipe (drain breaks silently at 243), so the gateway's crash-on-failed-write in deliver (json_rpc_language_gateway.rb:1482) fires only for a stopped handle and the outbox keeps growing until the reader's exit message arrives
  - Fix: have drain mark the handle closed when write_bytes fails (or document that a broken input is reported only through the exit message and drop the gateway comment)
  - Category: editor
  - Added: 2026-11-19

  ### The process runner's stop can signal a reused pid
  - Location: carat/drivers/process_runner.rb:97 (security Low, confidence 2)
  - Why: stop sends KILL to a bare pid after checking waiter.alive?; if the child is reaped and its pid reused by another process between that check and the signal, the KILL could hit an unrelated process owned by the same user, a window the comment acknowledges and which is practically very narrow.
  - Fix: have the detach waiter itself send the KILL, or use a pidfd where Spinel supports it, so the signal can only reach a child that has not been reaped yet.
  - Category: security
  - Added: 2026-11-20

  ### carat/drivers/process_runner.rb:133: start_quiet repeats start (line 198): the same Process.spawn and (sprint-22 sweep quality)

  - Location: `carat/drivers/process_runner.rb:133`
  - Why: start_quiet repeats start (line 198): the same Process.spawn and rescue, with a different in: and an environment; and the header comment at lines 20-22 is wrapped unevenly
  - Fix: one start(argv, environment, input, output), with capture passing File::NULL and a server passing {}, and rewrap the comment
  - Also reported: sprint-22 sweep note 61 (the class comment wrap, process_runner.rb:17)
  - Category: editor
  - Added: 2026-11-20

  ### carat/drivers/process_runner.rb:217: names Domain::RpcFramer and Domain::ServiceMessage (line 225) without requiring them (sprint-22 sweep quality)

  - Location: `carat/drivers/process_runner.rb:217`
  - Why: names Domain::RpcFramer and Domain::ServiceMessage (line 225) without requiring them; it requires only ../ports/process_port, which requires nothing, so it compiles only after carat.rb loaded them
  - Fix: add require_relative ../domain/rpc_framer and ../domain/service_message
  - Also: carat.rb
  - Category: editor
  - Added: 2026-11-20

  ### capture starts a waiter thread per program at carat/drivers/process_runner.rb:121 (sprint-28 sweep quality, note 41)

  - Location: carat/drivers/process_runner.rb:121
  - Why: Process.detach starts a thread each git_signs refresh, while area 17 and CLAUDE.md Stack name the server reader and writer threads as the only ones.
  - Fix: reap with Process.wait once output ended or after the kill, or say so in the docs.
  - Also: CLAUDE.md
  - Category: editor
  - Added: 2026-11-22

  ### start_quiet and start (line 219) repeat the same program_path at carat/drivers/process_runner.rb:136 (sprint-30 sweep quality, note 38)

  - Location: carat/drivers/process_runner.rb:136
  - Why: start_quiet and start (line 219) repeat the same program_path lookup, empty check, Process.spawn of [program, program], and SystemCallError rescue, differing only in the environment and the in: stream
  - Fix: one private spawn_program(environment, argv, input, output) both call
  - Category: editor
  - Added: 2026-11-23
  - Merged: ### start_quiet and start (219) repeat the program_path lookup, the at carat/drivers/process_runner.rb:136 (sprint-30 sweep quality, note 74)
  - Location: carat/drivers/process_runner.rb:136
  - Why: start_quiet and start (219) repeat the program_path lookup, the empty check, the spawn, and the rescue, differing only in environment and streams
  - Fix: one private spawn helper taking the environment and the in/out streams

  ### the class comment and the map's area 17 entry at carat/drivers/process_runner.rb:10 (sprint-30 sweep quality, note 39)

  - Location: carat/drivers/process_runner.rb:10
  - Why: the class comment and the map's area 17 entry say the reader and writer threads per child are the only threads Carat starts, but stop (line 99) and capture (line 121) each start a waiter thread through Process.detach, a capture per git command
  - Fix: say the reader, the writer, and the detach waiters are the only threads, in the comment, the map, and CLAUDE.md Stack if it is meant to hold
  - Also: CLAUDE.md
  - Category: editor
  - Added: 2026-11-23

  ### program_path uses a name holding a slash as given at carat/drivers/process_runner.rb:151 (sprint-30 sweep quality, note 44)

  - Location: carat/drivers/process_runner.rb:151
  - Why: security, unexamined: program_path uses a name holding a slash as given, so a relative configured program such as bin/ruby-lsp resolves against the project's working directory; for the security reviewer
  - Fix: judge the point named in Why against the code; fix it with a test or record why it holds
  - Category: editor
  - Added: 2026-11-23
  - Merged: ### a program name with a slash is used as at carat/drivers/process_runner.rb:151 (sprint-30 sweep quality, note 82)
  - Location: carat/drivers/process_runner.rb:151
  - Why: possible security point, unexamined: a program name with a slash is used as given, so a relative one resolves against the project's working directory
  - Fix: for the security reviewer to judge

  ### the class comment has one overlong line and broken at carat/drivers/process_runner.rb:23 (sprint-30 sweep quality, note 75)

  - Location: carat/drivers/process_runner.rb:23
  - Why: the class comment has one overlong line and broken wrapping (A handler, unlike IGNORE, resets to the default in), and line 8 still says it starts language servers though capture runs git and other programs
  - Fix: rewrap and say child processes
  - Category: editor
  - Added: 2026-11-23


  ### duplication: start_quiet and start (219) are the same program lookup at carat/drivers/process_runner.rb:136 (sprint-32 sweep quality, note 74)
  - Location: carat/drivers/process_runner.rb:136
  - Why: duplication: start_quiet and start (219) are the same program lookup, spawn, and SystemCallError rescue, differing only in the environment and the stdin
  - Fix: one private start(argv, environment, input, output) that capture passes File::NULL and spawn passes an empty environment
  - Category: quality

## Task 2: Operate's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/operate.rb.md (16 entries); docs/queue-backlog.md Pool item 11, `sweep-bugs` (its operate.rb:212 part, sweep 29, whose entry is in this file; the line narrowed)
- Heading: ## Operate passes the search outcome through an instance variable; ## REGISTER_ONE_MOTIONS repeats the search action names; ## Operate and RepeatLast each copy EditorState#clamp_col; ## Small code findings of the b76b722 periodic review; ## Operate dispatches with case on constants the pinned Spinel may fold; ### Operate and RepeatLast copy EditorState#clamp_col; ### Editing helpers repeat existing ones; ### Operate and RepeatLast copy clamp_col; ### Three private clamps repeat EditorState#clamp_col (sprint-16 sweep quality); ### Use cases re-implement clamp_col and wanted_col (sprint-18 sweep quality); ### Operate keeps per-call state in @notice (sprint-20 sweep quality, operate.rb:46); ### carat/use_cases/operate.rb:247: private clamp(state, row, col) and its copy at carat/use_cases/repeat_last.rb:117 (sprint-22 sweep quality); ### Operate and RepeatLast restate EditorState#clamp_col (sprint-24 sweep quality); ### Operate#big? tests an operator every caller has (sprint-24 sweep quality); ### consistency: the linewise yank assigns cursor.row and cursor.col directly at carat/use_cases/operate.rb:212 (sprint-26 sweep quality, note 29); ### clamp duplicates EditorState#clamp_col at carat/use_cases/operate.rb:262 (sprint-28 sweep quality, note 22)
- Where: carat/use_cases/operate.rb:1 to :268 (268 lines at planning, 2e10ebe), :18 (Carat), :19 (UseCases), :37 (Operate), :62 (call), :91 (operand), :138 (motion_for), :155 (search_motion), :165 (fold), :175 (delete), :191 (change), :208 (yank), :223 (big?), :232 (shift), :253 (comment), :262 (clamp); the entries cite :46 to :262 as of their writing; carat/domain/editor_state.rb (clamp_col, which eight entries say Operate and RepeatLast copy; sweep four's task 9, docs/sprints/sprint.20261204T215002Z.md); carat/use_cases/repeat_last.rb (its copy of the clamp); the reading-view navigation sprint (docs/sprints/sprint.20261204T152749Z.md) also names operate.rb; test/editor_operators.rb, test/editor_repeat.rb
- Accepted when: each of the 16 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_operators.rb or test/editor_repeat.rb row (make test-one T=test/editor_operators.rb) that fails before its fix where the entry is a behavior (the linewise yank's cursor, the search outcome passed through @notice, the case on constants the pinned Spinel may fold), and for a duplicate or naming fix a test/lint.rb row or the code quoted before and after in the design; the clamp copies (eight headings) fixed once by calling EditorState#clamp_col, the others closed as duplicates; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/operate.rb.md (16):
  ## Operate passes the search outcome through an instance variable

  - Where: `Operate#search_motion` in `carat/use_cases/operate.rb` (line 131), which sets `@notice` deep in `motion_for` for `call` to read. Quality advisory of `buffer-search` at 2b54295641e0 and again at a36858a2bc88. Raised again at 9a92265 (#99): the same side channel in `walk_history.rb` line 32.
  - Why it matters: the outcome travels by a side channel in a use case instead of a return value, which is harder to follow and easy to leave stale when another path through `motion_for` is added.
  - Fix outline: return the hit's outcome with the operand as a small result value, or have the operator handler run `FindMatch` first and pass the hit in. Queued in `search-structure`.
  - Category: editor
  - Added: 2026-11-04

  ## REGISTER_ONE_MOTIONS repeats the search action names

  - Where: `REGISTER_ONE_MOTIONS` in `carat/use_cases/operate.rb` (line 47), which lists the eight search action names `Domain::Search` already lists. Quality advisory of `buffer-search` at 2b54295641e0 and again at a36858a2bc88.
  - Why it matters: a search action added to `Domain::Search` and not to the list would delete within a line without writing register 1, unlike Vim.
  - Fix outline: keep the four sentence and paragraph motions in the list and test `Domain::Search.action?(action)` beside it. Queued in `search-structure`.
  - Category: editor
  - Added: 2026-11-04

  ## Operate and RepeatLast each copy EditorState#clamp_col

  - Where: the private `clamp(state, row, col)` in `carat/use_cases/operate.rb` (line 202 at `theme-tokens`) and `carat/use_cases/repeat_last.rb` (line 117), each `EditorState#clamp_col` in `carat/domain/editor_state.rb` (line 97) line for line. Periodic quality at 4c65f4e. Raised again at ce6abdb (`operate.rb:202`, `repeat_last.rb:116`; periodic quality), queue item `editing-counts`.
  - Why it matters: three copies of one clamp must change together, and a fix to the domain's misses the two use cases.
  - Fix outline: call `state.clamp_col(row, col)` at the six call sites and delete both private methods. Listed in the queue's backlog item.
  - Raised again as "end_visual re-implements clamp_col": Where: `carat/domain/editor_state.rb` line 120 at c1b3a12 (periodic quality), beside the entry Operate and RepeatLast each copy EditorState#clamp_col. Queued in item 46. Why it matters: a third copy of the clamp. Fix outline: call clamp_col after the mode is set to normal.
  - Also: carat/use_cases/repeat_last.rb, carat/domain/editor_state.rb
  - Category: editor
  - Added: 2026-11-05

  ## Small code findings of the b76b722 periodic review

  - Where: `carat/use_cases/operate.rb` line 65 (dispatches on `command.operator` again; yank at lines 174 to 175 sets the cursor by hand); `carat.rb` line 288 (no `require_relative` of `carat/use_cases/actions/search_handler.rb`); `carat/use_cases/actions/motion_handler.rb` line 33 (the register loop over NAMES and DESCRIPTIONS copied 16 times under `carat/use_cases/actions/`); `carat/domain/control_text.rb` line 102 (calls `Utf8` but requires nothing); `carat/domain/filetype.rb` lines 29 and 45 (`from_name` and `from_shebang` answer strings, public helpers only `detect` calls); `carat/domain/syntax_table.rb` line 254 (`size` has no caller); `carat/plugins/ruby/tokenizer.rb` line 15 (says the terminator table only grows, but it stops at `LineState::MAX_TERMINATORS`). Queue item 42.
  - Why it matters: a repeated dispatch, a require graph that no longer names every file, a 16-fold copy, a compile that depends on require order, the `from_x` naming rule bent, dead code, and a wrong comment.
  - Fix outline: case on the bound operator and use `move_to`; add the require; one `ActionTable` method taking names, handler, and descriptions; `require_relative "utf8"`; rename the Filetype helpers and make them private; drop `size`; say the table grows up to its cap.
  - Also: carat.rb, carat/use_cases/actions/search_handler.rb, carat/use_cases/actions/motion_handler.rb, carat/domain/control_text.rb, carat/domain/filetype.rb, carat/domain/syntax_table.rb, carat/plugins/ruby/tokenizer.rb
  - Category: editor
  - Added: 2026-11-09

  ## Operate dispatches with case on constants the pinned Spinel may fold

  - Where: `carat/use_cases/operate.rb` line 65, `case`/`when` on `Domain::OperatorKind::DELETE` and `::INDENT`, String constants whose bare names are Integer constants elsewhere (`Key::DELETE`, `RcParser::DELETE`, `FormatDocs::INDENT`). Periodic quality blocking at e49f63d. Raised again at 9a92265 (#99 note 34).
  - Why it matters: `docs/spinel-notes.md` (Known miscompilations, f34005bf) says the pinned Spinel folds this shape to false; it passes only by how the name resolves today, so a rename elsewhere silently breaks delete or indent.
  - Fix outline: dispatch with `==` guards as `Mode.visual_kind` does, citing the note, with a row per operator kind. Queue item: `periodic-blockers-b`.
  - Also: docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-10

  ### Operate and RepeatLast copy EditorState#clamp_col

  - Location: carat/use_cases/operate.rb:204, carat/use_cases/repeat_last.rb:116, carat/domain/editor_state.rb:97 (sprint-4 sweep, quality).
  - Why: two private clamps duplicate clamp_col.
  - Fix: call state.clamp_col and delete both.
  - Also: carat/use_cases/repeat_last.rb, carat/domain/editor_state.rb
  - Category: editor
  - Added: 2026-11-14

  ### Editing helpers repeat existing ones

  - Location: carat/use_cases/operate.rb:204 and repeat_last.rb:117 (clamp repeats EditorState#clamp_col), carat/domain/operators.rb:271 (indent_width repeats DisplayWidth.column; the shift step written at :172 and :251), carat/use_cases/visual/put_over_selection.rb:126 (repeated duplicates Operators.put's loop at operators.rb:42) (sprint-8 sweep, quality); queued in `editing-dedup-a`.
  - Why: four private copies of logic the domain already holds.
  - Fix: call state.clamp_col, DisplayWidth.column, one shift-width helper, and one Operators function for repeated lines.
  - Also: carat/domain/operators.rb, carat/use_cases/visual/put_over_selection.rb
  - Category: editor
  - Added: 2026-11-16

  ### Operate and RepeatLast copy clamp_col

  - Location: carat/use_cases/operate.rb:204, repeat_last.rb:116 (sweep, quality).
  - Why: both private clamp methods copy EditorState#clamp_col line for line.
  - Fix outline: call state.clamp_col(row, col) and delete both.
  - Category: editor
  - Added: 2026-11-17

  ### Three private clamps repeat EditorState#clamp_col (sprint-16 sweep quality)

  - Location: carat/use_cases/operate.rb:233, carat/use_cases/repeat_last.rb:116 (private clamp), carat/domain/editor_state.rb:123 (end_visual); clamp_col at editor_state.rb:97.
  - Why: the clamp is copied line for line in 3 places beside the one EditorState method (LineCommandHandler#place_cursor goes in `vim-line-commands-c`).
  - Fix outline: call clamp_col at each site and delete the two private clamp methods.
  - Also: carat/use_cases/repeat_last.rb, carat/domain/editor_state.rb
  - Category: editor
  - Added: 2026-11-18

  ### Use cases re-implement clamp_col and wanted_col (sprint-18 sweep quality)
  - Location: `carat/use_cases/operate.rb:233`, `:70`, `:205`; `carat/use_cases/repeat_last.rb:116`; `carat/domain/editor_state.rb:126`; `carat/use_cases/ex/line_command_handler.rb:54`.
  - Why it matters: private `clamp` copies and `end_visual` repeat `EditorState#clamp_col` (`editor_state.rb:100`); `place_cursor` repeats `Motions.wanted_col` (`motions.rb:247`); `yank` writes the cursor directly where siblings use `move_to`.
  - Fix outline: call `state.clamp_col` and `Motions.wanted_col`, `case operator`, `cursor.move_to` in yank.
  - Also: carat/use_cases/repeat_last.rb, carat/domain/editor_state.rb, carat/use_cases/ex/line_command_handler.rb
  - Category: editor
  - Added: 2026-11-18

  ### Operate keeps per-call state in @notice (sprint-20 sweep quality, operate.rb:46)

  - Location: `carat/use_cases/operate.rb:46`
  - Why: Operate keeps per-call state in @notice: search_motion sets it and call resets it, so a use case built once in EditorAssembly carries a mutable result between private methods
  - Fix: return the search outcome with the motion (for example a small result value, or operand returning the failure Outcome) and drop the instance variable
  - Category: editor
  - Added: 2026-11-19

  ### carat/use_cases/operate.rb:247: private clamp(state, row, col) and its copy at carat/use_cases/repeat_last.rb:117 (sprint-22 sweep quality)

  - Location: `carat/use_cases/operate.rb:247`
  - Why: private clamp(state, row, col) and its copy at carat/use_cases/repeat_last.rb:117 duplicate EditorState#clamp_col (carat/domain/editor_state.rb:100), which ToggleCase and PutOverSelection already call
  - Fix: call state.clamp_col(row, col) and delete both private methods
  - Also: carat/use_cases/repeat_last.rb, carat/domain/editor_state.rb
  - Category: editor
  - Added: 2026-11-20

  ### Operate and RepeatLast restate EditorState#clamp_col (sprint-24 sweep quality)

  - Location: `carat/use_cases/operate.rb:247`, `carat/use_cases/repeat_last.rb:117`, `carat/domain/editor_state.rb:100`
  - Why: two private clamp methods copy `clamp_col`, which ChangeFolds already calls.
  - Fix: call `state.clamp_col(row, col)` at the eight call sites and delete both.
  - Also: carat/use_cases/repeat_last.rb, carat/domain/editor_state.rb
  - Category: editor
  - Added: 2026-11-21

  ### Operate#big? tests an operator every caller has (sprint-24 sweep quality)

  - Location: `carat/use_cases/operate.rb:225`, `:61`, `:71`
  - Why: every caller reaches Operate with an operator, and call switches on `command.operator` beside the local it read.
  - Fix: drop the `empty?` test and use the local operator in the case.
  - Category: editor
  - Added: 2026-11-21

  ### consistency: the linewise yank assigns cursor.row and cursor.col directly at carat/use_cases/operate.rb:212 (sprint-26 sweep quality, note 29)

  - Location: carat/use_cases/operate.rb:212
  - Why: consistency: the linewise yank assigns cursor.row and cursor.col directly while every other branch of Operate uses cursor.move_to, so the wanted column is left as it was
  - Fix: cursor.move_to(range.from.row, clamp_col(...)), or a comment saying the kept wanted column is intended
  - Category: editor
  - Added: 2026-11-22

  ### clamp duplicates EditorState#clamp_col at carat/use_cases/operate.rb:262 (sprint-28 sweep quality, note 22)

  - Location: carat/use_cases/operate.rb:262; carat/use_cases/repeat_last.rb:117
  - Why: two private copies of a method PutOverSelection and GlobalCommand already call.
  - Fix: call state.clamp_col and remove both.
  - Also: carat/use_cases/repeat_last.rb
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### duplication: the private clamp(state, row, col) here and in at carat/use_cases/operate.rb:262 (sprint-26 sweep quality, note 22)
  - Location: carat/use_cases/operate.rb:262
  - Why: duplication: the private clamp(state, row, col) here and in carat/use_cases/repeat_last.rb:117 are EditorState#clamp_col verbatim
  - Fix: call state.clamp_col(row, col) and delete both copies
  - Also: carat/use_cases/repeat_last.rb

## Task 3: The lint's backlog is triaged and its live entries fixed

- Source: docs/backlog/test/lint.rb.md (14 entries); docs/queue-backlog.md Pool item 10, `testing-tidy` (its sweep 79, whose entry is in this file; the line narrowed), Pool item 11, `plugin-host-move` (its one heading, the first entry here; it leaves the queue, its queue line below) and `plugin-api-requests` (the same heading among its three; the line narrowed)
- Heading: ## The plugin host keeps many-method classes in use_cases; ## Four float layer methods are exempt from the predicate rule by name; ## The holder check counts every assembly reader type as shared; ## The holder check matches a reader with no right boundary; ## Two lint checks parse constructor keywords with copied slicing; ## The lint rules of implement-contracts-b rescan and reread; ## The reader shadow check skips classes whose name ends in end; ## Two lint def readers parse the same prefixes separately; ## Backlog entries name queue items that are gone; ### Lint misreports a typed readerless keyword behind a parenthesized type; ### Lint passes a readerless holder whose initialize parameters span lines; ## Findings of use-case-surface-a after its package step; ### The lint reads the library in four passes (sprint-24 sweep quality); ### constructor_problem reads only a one-line def initialize( and the text at test/lint.rb:378 (sprint-32 sweep quality, note 79)
- Where: test/lint.rb:1 to :1980 (1980 lines at planning, 2e10ebe), :14 (LintTest), :326 (Declaration), :330 (none), :341 (NamedType), :460 (constructor_problem), :597 (reader_problems), :717 (map_problems), :1232 (holder_problems), :1258 (readerless_keyword_problems), :1284 (rbs_keyword_problems), :1317 (signature_keywords), :1338 (ledger_problem), :1348 (construction), :1359 (ledger_records), :1374 (passes?), :1468 (symbol_names), :1486 (def_name), :1501 (shadow_problems); the entries cite :212 to :1435 as of their writing; test/lint.rb is shared under the overlap rule, and the tools sprint (docs/sprints/sprint.20261203T225535Z.md), the first sweep, and the reading-view and Mermaid sprints also edit it, so its lines move before delivery; test/lint_*.rb (the split lint programs); the first entry moves carat/use_cases/plugins/ to carat/adapters/plugins/, which takes in carat/use_cases/plugins/window_requests.rb, held for Glass warm round 2
- Accepted when: each of the 14 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/lint.rb row (make test-one T=test/lint.rb) on a sample source that fails before its fix (the holder check's right boundary and its assembly reader types, the shadow check on a class whose name ends in end, a readerless keyword behind a parenthesized type, initialize parameters spanning lines, the float layer exemptions keyed by class, not bare name); the copied constructor slicing, the doubled def readers, and the four passes fixed once each, the others closed as duplicates; the entry on queue items that are gone checked against the queues and closed or fixed; the plugin host move, while Glass warm round 2 has not merged, recorded in docs/sprints/deferred.md with the `plugin-host-move` queue line, since it moves window_requests.rb; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/test/lint.rb.md (14), then the queue line of `plugin-host-move`:
  ## The plugin host keeps many-method classes in use_cases

  - Where: `carat/use_cases/plugins/`: `PluginHost` (18 public methods besides `call`), `PluginRegistry` (24), `PluginEntries` (5), `PluginEntry` (5), `PluginEvents` (4), `PluginRouter` (4), `PluginSyntax` (3), and `PendingEvent` (1), which the one-call rule of `test/lint.rb` skips by directory since the `use-case-boundaries` change; the request families (`BufferRequests`, `WindowRequests`, `FileRequests`, `UiRequests`) and `PluginLink` keep their request methods by design, as the adapter of `PluginApi::Host`.
  - Why it matters: the rule that a use case exposes only `call` holds for the core, but the host's parts are not use cases at all: they are the infrastructure between compiled plugins and the core, and while they sit in `use_cases` the layer reads as if a use case could have two dozen entry points. The `use-case-boundaries` change decided they move out with the whole host and left the move to this plugin-side part, because it reworks the host's construction, the assembly, and five test programs.
  - Fix outline: move `carat/use_cases/plugins/` with `concerns/guarded.rb` and `plugins/boundary.rb` to carat/adapters/plugins/ as `Carat::Adapters`, give the core a port in `carat/ports/` for the calls the use cases make into the host (`observe`, `saved`, `resized`, `answer`, `action`, `command?`, `command`, and the tokenizer calls of `HighlightView`), implemented by the host and handed to `SaveFile`, `HandleKey`, `CancelCommandLine`, `ExecuteCommandLine`, `PluginActionHandler`, `PluginCommandHandler`, and `HighlightView` by the assembly, keep the request families' request methods, update the layer ranks and `docs/architecture.md` sections 3, 5, and 9, and drop the `use_cases/plugins/` exemption from the one-call rule.
  - Also: docs/architecture.md
  - Category: code-quality
  - Added: 2026-11-03

  ## Four float layer methods are exempt from the predicate rule by name

  - Where: `BOOL_COMMANDS` in `test/lint.rb` line 212, and `FloatLayer#add`, `#enter`, `#move`, and `#close_top` in `carat/domain/float_layer.rb` at `floating-windows`. Quality advisory of `floating-windows`.
  - Why it matters: the table is keyed by bare method name, so `add`, `close`, `enter`, and `move` are now exempt from the predicate rule in every file, while the bool results of those four methods are read only by tests (`OpenFloat` checks `full?` first, `WindowRequests` checks the float's tab first).
  - Fix outline: make the four return void, update the tests to check the layer's state instead, and drop their entries, keeping `close` and `close_focused`.
  - Also: carat/domain/float_layer.rb
  - Category: code-quality
  - Added: 2026-11-07

  ## The holder check counts every assembly reader type as shared

  - Where: the `shared` list in `test/lint.rb` line 946 at 4f653d2, which takes the type of every `EditorAssembly` reader. Two quality advisories in `implement-contracts`.
  - Why it matters: generics count too (`config_errors` is `Array[String]`), and a namespaced generic such as `Array[Domain::X]` is cut to `X]`, so a holder reader typed `Array[String]` would be demanded a row in `test/adapters_assembly.rb` as if it were a shared object.
  - Fix outline: keep only types with a home class under `carat/` (the `homes` the check already builds), or skip types containing a bracket, with a lint case.
  - Also: test/adapters_assembly.rb
  - Category: code-quality
  - Added: 2026-11-07

  ## The holder check matches a reader with no right boundary

  - Where: the `.holder.reader` substring match in `test/lint.rb` line 735 at 4f653d2. Quality advisory in `implement-contracts`.
  - Why it matters: a reader counts as checked when the assembly test names a longer reader with the same prefix (`.handle_key.command_line` inside `.handle_key.command_line_x`), so a missing holder row can pass.
  - Fix outline: require a non-word character (or the end of the line) after the match, with a lint case for the prefix.
  - Category: code-quality
  - Added: 2026-11-07

  ## Two lint checks parse constructor keywords with copied slicing

  - Where: `holder_problems` in `test/lint.rb` line 719 and `constructor_problem` at line 365 at 4f653d2, both slicing `stripped[15, ...]` after `def initialize(`. Quality advisory in `implement-contracts`.
  - Why it matters: the parser is copied with a bare 15, and both read only one-line constructors, so a fix to one misses the other and a wrapped signature is skipped silently.
  - Fix outline: one `keyword_names(stripped)` helper both call, the 15 spelled as the prefix's length.
  - Category: code-quality
  - Added: 2026-11-07

  ## The lint rules of implement-contracts-b rescan and reread

  - Where: `test/lint.rb` at the `implement-contracts-b` change: line 1120 reads `File.read(MAP)` again right after `map_problems` read it; line 1139 skips `carat/domain/default_config.rb` in the untyped parameter and shared list rules with no stated reason; line 1145 dedupes the shared list names with `pinned_names.index(name) == j` and rescans every owner per match over parallel arrays; line 1150 rescans `pinned_names` and `pinned_owners` for every assigning line and name. Quality advisories of `implement-contracts-b`.
  - Why it matters: the scans are quadratic in names per line and harder to read than the rule they enforce, the map is parsed twice per run, and an unexplained skip invites a wrong copy.
  - Fix outline: read the map once into a local passed to both checks; comment that `default_config.rb` is generated, or drop the skip if it holds neither shape; after the pin scan build one Hash from name to its owner paths (or a unique name list and `path + name` owner keys) and test membership in it in both the shared and the owned loops.
  - Also: carat/domain/default_config.rb
  - Category: code-quality
  - Added: 2026-11-09

  ## The reader shadow check skips classes whose name ends in end

  - Where: `shadow_problems` in `test/lint.rb` line 1019 at e0bca07, which skips any `class` or `module` line ending in `end`. Quality advisory in `implement-contracts-c`.
  - Why it matters: the skip is meant for one-line bodies, but a class named `Backend`, `Append`, or `Legend` also ends in `end` and is silently never checked; no such class exists today.
  - Fix outline: skip only a one-line body (the head holds `;`, as in `; end`), and add a `class Backend` case to the reader shadow self-check.
  - Category: code-quality
  - Added: 2026-11-10

  ## Two lint def readers parse the same prefixes separately

  - Where: `def_name` in `test/lint.rb` line 998 beside `def_named?` at line 661, and `symbol_names` at line 980 beside `symbol_named?` at line 674, at e0bca07. Quality advisory in `implement-contracts-c`.
  - Why it matters: `def_name` repeats the `private`, `protected`, `def`, and `self.` prefix parsing of `def_named?`, and `symbol_names` has its own boundary rules, so a fix to one reader can miss the other and the checks drift.
  - Fix outline: build `def_named?` on `def_name` (or one shared prefix helper), and `symbol_named?` on `symbol_names`, so each pair shares one parser.
  - Category: code-quality
  - Added: 2026-11-10

  ## Backlog entries name queue items that are gone

  - Where: `docs/backlog.md:2273` and 33 others (architecture-drift 8, global-tidy 8, search-structure 8, substitute-structure 5, diagnostics-tidy 4, pipeline-hardening 1); 15 under the archived implement-contracts items (`test/lint.rb:1287`). Periodic quality.
  - Why it matters: those findings have no live owner.
  - Fix outline: requeue each under a live item or drop the reference, and have `tools/docs_lint.sh` check every named owner is queued. Queue item `backlog-compaction`.
  - Also: tools/docs_lint.sh
  - Category: code-quality
  - Added: 2026-11-10

  ### Lint misreports a typed readerless keyword behind a parenthesized type
  - Location: test/lint.rb:941
  - Why: a keyword the signature does type, but behind a type holding a parenthesis before `) ->` (the self-test's `^(Integer) -> void` row), is reported as one the signature does not type, sending the reader to fix a signature that is correct.
  - Fix: word the message as a keyword lint cannot read from the one-line `#:` signature directly above `def initialize`, and say how to make the signature readable.
  - Category: code-quality
  - Added: 2026-11-20

  ### Lint passes a readerless holder whose initialize parameters span lines
  - Location: test/lint.rb:932
  - Why: a `def initialize` whose parameters span lines yields no keywords, so a readerless holder with such a def and a signature that `signature_keywords` cannot read still passes unchecked; none exists in `READERLESS_DIRS` today, so the check is silently vacuous for that shape.
  - Fix: report a readerless holder whose `def initialize(` line does not close its parameter list on that line, with a self-test row.
  - Category: code-quality
  - Added: 2026-11-20

  ## Findings of use-case-surface-a after its package step

  - quality advisory test/lint.rb:916 simplicity: holder_problems now takes six positional parameters, runs two mutually exclusive branches (readerless by signature, others by # @rbs line) and carries a 12-line comment; fix: split the branches into readerless_keyword_problems and rbs_keyword_problems called from holder_problems
  - quality advisory test/lint.rb:999 duplication: ledger_problem and ledger_slots each parse @wiring.record lines with their own marker, and the passed-keyword text check is written twice (holder_problems' slot check and ledger_problem's before/after loop); fix: one ledger_records(holder, assembly) returning slot and object pairs and one passes?(built, keyword, value) helper used by both
  - quality advisory test/lint.rb:1435 naming: the local wiring holds the assembly's source text, not the ledger, beside assembly holding its readers; fix: rename it assembly_text
  - quality advisory carat/adapters/wiring_ledger.rb:262 speculative generality: record's replace-on-second-record branch serves no caller, since the assembly records each pair once, and the probe self-check in test/adapters_assembly.rb:38 exists only to cover it; fix: drop the branch and the probe row, or have lint refuse a second record of a pair
  - quality advisory test/editor_key_hints.rb:27 duplication: empty_session repeats session but for the file's text, as does empty_session in test/editor_palette.rb:33; fix: give session the file text as a parameter, or one builder both helpers call
  - quality advisory test/lint.rb:514 rule gap: reader_problems refuses only attr_reader, so a public attr_accessor in a readerless directory, also a reader, passes; fix: match attr_accessor too, with a self-test row
  - quality advisory docs/architecture.md:278 docs accuracy: section 8 says the assembly keeps a reader or a WiringLedger record for each shared object, but it keeps a reader for every shared object and the ledger records what each readerless holder was handed; fix: keeping a reader for each, and recording in its WiringLedger what each readerless holder was handed
  - Also: carat/adapters/wiring_ledger.rb, test/adapters_assembly.rb, test/editor_key_hints.rb, test/editor_palette.rb, docs/architecture.md
  - Category: code-quality
  - Added: 2026-11-20

  ### The lint reads the library in four passes (sprint-24 sweep quality)

  - Location: `test/lint.rb:1343`, `:1487`, `:1496`, `:1525`
  - Why: each pass globs and reads every library file and repeats the default_config skip.
  - Fix: read the library once into a path-to-text table.
  - Category: code-quality
  - Added: 2026-11-21

  ### constructor_problem reads only a one-line def initialize( and the text at test/lint.rb:378 (sprint-32 sweep quality, note 79)
  - Location: test/lint.rb:378
  - Why: constructor_problem reads only a one-line def initialize( and the text before its first ), so a parameter list over several lines, or a positional parameter after a default with parentheses (b: Foo.new(1), c), passes unchecked
  - Fix: join the def's lines up to the closing paren at depth zero and split the parameters at top-level commas, with a self-check row for each case
  - Category: quality

  The queue item, whole, from docs/queue-backlog.md Pool item 11, which leaves the queue (the rest of the line kept):
  "`plugin-host-move` (T6, estimated large)."

## Task 4: The motions' backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/motions.rb.md (14 entries); docs/queue-backlog.md Pool item 10, `domain-names-tidy` (its sweep 8, whose entry is in this file; the line narrowed)
- Heading: ## Motions take the whole editor state and write the last find; ## Sentence motions rescan the whole buffer on every use; ## Some per-command character loops still slice one-character strings; ## Motions repeats its row clamp and paragraph walk; ## Sentence motions rescan the starts linearly; ## Vertical motions clamp the row twice; ## The % motion repeats the text objects' bracket walk (sprint-2 sweep); ### Sentence motions loop once per count past the last sentence; ### Paragraph motions never answer nil; ### wanted_col repeats the clamp of EditorState#clamp_col at carat/domain/motions.rb:254 (sprint-26 sweep quality, note 12); ### code_class returns bare 0, 1, 2 at carat/domain/motions.rb:156 (sprint-28 sweep quality, note 7); ### vertical clamps row to 0..last and then to_row clamps at carat/domain/motions.rb:238 (sprint-30 sweep quality, note 50); ### paragraph_forward and paragraph_backward never return nil, though the module at carat/domain/motions.rb:557 (sprint-30 sweep quality, note 51); ### the character classes are bare 0, 1, and 2, compared at carat/domain/motions.rb:156 (sprint-32 sweep quality, note 8)
- Where: carat/domain/motions.rb:1 to :721 (721 lines at planning, 2e10ebe), :10 (Carat), :11 (Domain), :17 (Motions), :80 (for_command), :156 (code_class), :167 (left), :225 (vertical), :245 (to_row), :254 (wanted_col), :263 (line_down), :277 (walker), :433 (sentence_starts), :499 (sentence_forward), :532 (sentence_backward), :557 (paragraph_forward), :579 (paragraph_backward), :666 (match_pair), :711 (pair_kind); the entries cite :156 to :630 as of their writing; carat/domain/walker.rb and carat/domain/text_objects.rb (the require cycle and the bracket walk; their entries are in sweep three's task 6, docs/sprints/sprint.20261204T215001Z.md, and this file's task 10); carat/use_cases/search/find_match.rb (task 8, which restates the classes); test/editor_motions.rb
- Accepted when: each of the 14 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_motions.rb row (make test-one T=test/editor_motions.rb) that fails before its fix for a behavior (a counted sentence motion past the last sentence, the paragraph motions at the buffer's end, the vertical clamp), and for the sentence rescans a benchmark row (make bench with a sentence-motion scenario, fewer allocations or rounds per key after the fix) or the reason in the design; the bare character classes of code_class (named in this task, task 8, and sweep three's walker task) given names once, the others closed as duplicates; the last-find write and the whole-state parameter re-pointed and fixed or closed; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/motions.rb.md (14):
  ## Motions take the whole editor state and write the last find

  - Where: `Carat::Domain::Motions` in `carat/domain/motions.rb`, which receives `EditorState` in every motion and records f, F, t, and T in the `LastFind` record `for_command` receives (since `state-and-ports`), and `TextObjects`, which receives the state too.
  - Why it matters: a motion is meant to be a pure function of the text and the cursor (section 4 of `docs/architecture.md`), but with the whole state it can reach windows, registers, and modes, and the side effect on `last_find` makes it impossible to evaluate a motion speculatively, for a preview, a plugin, or a language service, without changing what `;` and `,` repeat.
  - Fix outline: pass the buffer, the cursor, and the viewport (top row and height for `H`, `M`, `L`) as values, return the find to record alongside the `Motion`, and have `Move` and `Operate` store it in the `LastFind` record they already receive.
  - Also: docs/architecture.md
  - Category: editor
  - Added: 2026-10-31

  ## Sentence motions rescan the whole buffer on every use

  - Where: `Carat::Domain::Motions.sentence_starts` in `carat/domain/motions.rb` (line 416 at 7711421), called by `(` and `)` and by the `is` and `as` text objects in `carat/domain/text_objects.rb` (line 150 at 7711421). Raised again at ce6abdb (`motions.rb:398`, `sentence_starts`, on every `(`, `)`, `is`, or `as`; periodic quality), queue item `editing-counts`: scan from the paragraph before the cursor to the one after, or cache the starts by the buffer's change count.
  - Why it matters: every use builds the list of sentence starts for the whole buffer, so one `)` takes about 96 ms on 100,000 lines, and a count or a repeated key multiplies it.
  - Fix outline: scan outward from the cursor, backward to the start of the current sentence and forward to the start of the next, stopping at a paragraph boundary, and reuse that walker for the text objects.
  - Also: carat/domain/text_objects.rb
  - Category: editor
  - Added: 2026-10-31

  ## Some per-command character loops still slice one-character strings

  - Where: the find motions `f`, `F`, `t`, and `T` and the sentence scan in `carat/domain/motions.rb` (`line[col, 1]`), `Block#span` in `carat/domain/block.rb`, `Selection.cells` in `carat/domain/selection.rb`, the quote objects and the trailing blanks of `as` in `carat/domain/text_objects.rb`, the join and the indent helpers in `carat/domain/operators.rb`, the indent loops of `carat/use_cases/actions/insert_mode_handler.rb` and `carat/use_cases/move.rb`, the blank test in `carat/use_cases/operate.rb`, and the name scan of `carat/domain/ex_grammar.rb`.
  - Why it matters: Spinel resolves `line[i, 1]` on a line that is not ASCII from the start of the line, so these loops are quadratic on a long UTF-8 line; `render-core` moved the paint path, `DisplayWidth.column` and `col_at`, the word motions' `Walker`, the word runs of the text objects, `first_nonblank`, and `indent_of` to code points or bytes, but these run once per command, not per frame, and were left as they were.
  - Fix outline: walk them with `Utf8.size_at` and `code_at`, or decode the line once with `Utf8.codes`, and compare code points instead of one-character strings; blanks and ASCII punctuation can compare bytes directly, as `Buffer#blanks` does.
  - Also: carat/domain/block.rb, carat/domain/selection.rb, carat/domain/text_objects.rb, carat/domain/operators.rb, carat/use_cases/actions/insert_mode_handler.rb, carat/use_cases/move.rb, carat/use_cases/operate.rb, carat/domain/ex_grammar.rb
  - Category: editor
  - Added: 2026-11-01

  ## Motions repeats its row clamp and paragraph walk

  - Where: `carat/domain/motions.rb` line 246 (`line_down` repeats `vertical`'s checks at lines 215 to 222, `to_row` clamps again), lines 540 and 562 (`paragraph_forward` and `paragraph_backward` share one loop), at 7711421. Periodic quality. Queue item `editing-counts`. Raised again at ce6abdb (`motions.rb:228`, `line_down`, and 544, the paragraph loops; periodic quality): a `step_row` helper.
  - Why it matters: three clamps and two walks to keep in step.
  - Fix outline: one private row clamp and one paragraph walker taking the step.
  - Category: editor
  - Added: 2026-11-09

  ## Sentence motions rescan the starts linearly

  - Where: `carat/domain/motions.rb:468` and `:500`. Periodic quality. Raised again at be4b63a (owner `editing-counts`).
  - Why it matters: they duplicate `SentenceStarts#index_at` and rebuild a Position.
  - Fix outline: `next_after` and `last_before` on `SentenceStarts`. Queue item `editing-counts`.
  - Category: editor
  - Added: 2026-11-10

  ## Vertical motions clamp the row twice

  - Where: `carat/domain/motions.rb:197`, `:210`, `:228`. Periodic quality.
  - Why it matters: the same edge check and clamp in two methods and again in `to_row`.
  - Fix outline: one clamped-row helper. Queue item `editing-counts`.
  - Category: editor
  - Added: 2026-11-10

  ## The % motion repeats the text objects' bracket walk (sprint-2 sweep)

  - Where: `match_pair` and `pair_kind` in `carat/domain/motions.rb:630` against `find_opener` and `find_closer` in `carat/domain/text_objects.rb:251` and `:268`. Periodic quality at 8b9bf6a, raised twice.
  - Why it matters: two nested bracket walks in two forms (bytes against Walker) can drift apart.
  - Fix outline: one bracket matcher in Motions, which TextObjects already requires, used by `%` and the pair objects, with the existing rows held.
  - Also: carat/domain/text_objects.rb
  - Category: editor
  - Added: 2026-11-14

  ### Sentence motions loop once per count past the last sentence

  - Location: carat/domain/motions.rb:488 and :520 (sprint-4 sweep, quality blocking).
  - Why: sentence_forward and sentence_backward rescan every start once per remaining count, O(count x starts), so `999999999)` freezes the editor where word motions stop at the buffer edge.
  - Fix: stop when no start is found and resume from the last one; a large-count row in test/editor_motions.rb.
  - Also: test/editor_motions.rb
  - Category: editor
  - Added: 2026-11-14

  ### Paragraph motions never answer nil
  - Location: carat/domain/motions.rb:542
  - Why: paragraph_forward and paragraph_backward return a position even when the cursor already stands there, against the module contract sentence_forward keeps. Folded into core-correctness-b.
  - Fix: return nil when the target equals the cursor.
  - Category: editor
  - Added: 2026-11-17

  ### wanted_col repeats the clamp of EditorState#clamp_col at carat/domain/motions.rb:254 (sprint-26 sweep quality, note 12)

  - Location: carat/domain/motions.rb:254
  - Why: wanted_col repeats the clamp of EditorState#clamp_col
  - Fix: return state.clamp_col(row, want < 0 ? state.max_col(row) : want)
  - Category: editor
  - Added: 2026-11-22

  ### code_class returns bare 0, 1, 2 at carat/domain/motions.rb:156 (sprint-28 sweep quality, note 7)

  - Location: carat/domain/motions.rb:156; carat/use_cases/search/find_match.rb:136; carat/domain/command_line_text.rb:69
  - Why: callers compare `== 2` with no name.
  - Fix: named class constants or a Motions.keyword_code? predicate.
  - Also: carat/use_cases/search/find_match.rb, carat/domain/command_line_text.rb
  - Category: editor
  - Added: 2026-11-22

  ### vertical clamps row to 0..last and then to_row clamps at carat/domain/motions.rb:238 (sprint-30 sweep quality, note 50)

  - Location: carat/domain/motions.rb:238
  - Why: duplication: vertical clamps row to 0..last and then to_row clamps it again, and line_down (:269) repeats the same edge and clamp lines
  - Fix: drop the clamp in vertical and share one edge-and-clamp helper with line_down
  - Category: editor
  - Added: 2026-11-23

  ### paragraph_forward and paragraph_backward never return nil, though the module at carat/domain/motions.rb:557 (sprint-30 sweep quality, note 51)

  - Location: carat/domain/motions.rb:557
  - Why: contract drift: paragraph_forward and paragraph_backward never return nil, though the module says nil when a motion cannot move, so { at 0,0 or } on an empty last line yields a Motion onto the cursor and Move records a jump (JUMP_NAMES) for a motion that did not move
  - Fix: return nil when the target equals the cursor position, with a row in test/editor_motions.rb
  - Also: test/editor_motions.rb
  - Category: editor
  - Added: 2026-11-23

  ### the character classes are bare 0, 1, and 2, compared at carat/domain/motions.rb:156 (sprint-32 sweep quality, note 8)
  - Location: carat/domain/motions.rb:156
  - Why: the character classes are bare 0, 1, and 2, compared as numbers in Motions, Walker, TextObjects, and Runs and explained in four comments
  - Fix: name them (BLANK, PUNCTUATION, KEYWORD) on Motions and use the names
  - Category: quality

## Task 5: The test rig's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/testing.rb.md (13 entries); docs/queue-backlog.md Pool item 10, `testing-tidy` (its sweep 77 and 80, whose entries are in this file; the line narrowed), Pool item 5, `comment-wrap-tidy` (its sweep 77; the line narrowed)
- Heading: ## The test rig's fail shadows Kernel#fail; ## Carat::Testing takes a positional constructor with no stated exemption; ## The docs still name spin test as the snapshot judge; ### Rename the private element reader list in carat/testing.rb:83; ### Testing#cases accepts a row whose input is no array literal; ### Testing's comment names spin test as the snapshot runner; ### Doc comments and map entries drift (sprint-18 sweep quality); ### assert_true passes any truthy value (sprint-18 sweep quality); ### Testing.new takes a positional name (sprint-24 sweep quality); ### assert_true passes any truthy value at carat/testing.rb:30 (sprint-28 sweep quality, note 40); ### the header says spin diffs the output against the at carat/testing.rb:4 (sprint-30 sweep quality, note 71); ### stale comment: output is said to be deterministic so spin at carat/testing.rb:4 (sprint-32 sweep quality, note 77); ### the private fail shadows Kernel#fail inside Testing, so a raise at carat/testing.rb:99 (sprint-32 sweep quality, note 80)
- Where: carat/testing.rb:1 to :104 (104 lines at planning, 2e10ebe), :1 (Carat), :6 (Testing), :13 (initialize), :30 (assert_true), :35 (assert_raises), :67 (cases), :83 (list), :88 (cell), :93 (pass), :99 (fail); the entries cite :4 to :99 as of their writing; every test program under test/ calls Carat::Testing, so a rename reaches all of them; test/lint.rb (the positional constructor exemption); docs/conventions.md (the snapshot runner the docs name); the first sweep's CLAUDE.md task (sprint.20261204T002453Z.md task 7) holds testing-tidy's entry 78
- Accepted when: each of the 13 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a row that fails before its fix: a test program calling fail inside Testing that gets Kernel's raise, assert_true given a truthy value that is not true failing, cases refusing a row whose input is no array literal (a test/lint.rb row, or a tools/tools_test.sh case running a sample program through make test-one); the positional constructor given a keyword or a stated exemption with a test/lint.rb row; the comments and docs naming spin test as the snapshot judge corrected, quoted before and after in the design; the repeated entries (fail shadowing, assert_true, the header comment, each two or three times) fixed once, the others closed as duplicates; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/testing.rb.md (13):
  ## The test rig's fail shadows Kernel#fail

  - Where: the private `fail` of `carat/testing.rb` line 74 and `assert_raises` line 38 at 847851d. Periodic quality. Queue item: backlog items.
  - Why it matters: `assert_raises` rescues only `StandardError`, so `assert_raises(NotImplementedError)`, the error every port method raises, ends the test program instead of passing.
  - Fix outline: rename the helper `record_failure` and rescue `StandardError` and `ScriptError`, with a rig case.
  - Category: editor
  - Added: 2026-11-09

  ## Carat::Testing takes a positional constructor with no stated exemption

  - Where: `Testing#initialize(name)` in `carat/testing.rb` line 13; `test/lint.rb` line 1000 applies the keyword rule only to layer files, at 3895e21. Periodic quality. Queue item `docs-index`.
  - Why it matters: CLAUDE.md names `Carat::Testing` among the classes whose constructors take required keywords, so files outside a layer, plugins included, escape the rule unstated.
  - Fix outline: state the exemption beside the keyword rule in CLAUDE.md, or move to `initialize(name:)` across the tests.
  - Also: test/lint.rb, CLAUDE.md
  - Category: editor
  - Added: 2026-11-09

  ## The docs still name spin test as the snapshot judge

  - Where: the harness comment in `carat/testing.rb` line 4 and `docs/architecture.md` lines 396 and 421 at 2f54bb5. Periodic quality at 2f54bb5. Queued in `docs-index`.
  - Why it matters: the hard rules forbid running `spin test`; `tools/run_tests.sh` compares the snapshots, so the docs point at the wrong tool.
  - Fix outline: name `tools/run_tests.sh` and `make test` in the three places.
  - Also: docs/architecture.md, tools/run_tests.sh
  - Category: editor
  - Added: 2026-11-10

  ### Rename the private element reader list in carat/testing.rb:83

  - Location: carat/testing.rb:83 (quality advisory, naming).
  - Why: the private element reader `list` reads as a collection constructor and shares its name with `FilePort#list`, which `DiskFiles` and `MemoryFiles` implement, the shared-name shape `docs/spinel-notes.md` warns can leave calls unresolved.
  - Fix: rename it after what it returns, for example `array_cell`, beside `cell`.
  - Also: docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-14

  ### Testing#cases accepts a row whose input is no array literal

  - Location: carat/testing.rb:66 (sprint-4 review, quality).
  - Why: such a row compiles with the wrong typing and no warning.
  - Fix: test/lint.rb flags a `t.cases` row whose second element is not an array literal.
  - Also: test/lint.rb
  - Category: editor
  - Added: 2026-11-14

  ### Testing's comment names spin test as the snapshot runner

  - Location: carat/testing.rb:4, docs/architecture.md:425 (sprint-8 sweep, quality); queued in `architecture-docs`.
  - Why: both say spin test diffs the output against the snapshot, while tools/run_tests.sh compares it and spin test is never run.
  - Fix: name tools/run_tests.sh in both places.
  - Also: docs/architecture.md, tools/run_tests.sh
  - Category: editor
  - Added: 2026-11-16

  ### Doc comments and map entries drift (sprint-18 sweep quality)
  - Location: `carat/testing.rb:4`; `bin/carat-gen-config.rb:32`; `carat/domain/range.rb:4`; `carat/adapters/editor_assembly.rb:190`; `docs/codebase-map.md:128`, `:478`, `:543`, `:474`; `tools/docs_lint.sh:22`, `docs/codebase-map.md:55`; `tools/gates.sh:39`.
  - Why it matters: testing.rb credits spin with the diff; the generated header says `spin run`; range.rb names only charwise ranges; a broken comment and a repeated loop in EditorAssembly; the map omits Messages E16, E444, E477, E490, REPORT, StatusSlots `set_lsp`, Paths `absolute`, and still names FramePresenter `diagnostic_group`; docs_lint says 0 to 2 backlog items where the sprint holds 3; the gates usage names CHECK_STAGES where FAST_STAGES is read first.
  - Fix outline: correct each text, `make gen-config` after the header fix.
  - Also: bin/carat-gen-config.rb, carat/domain/range.rb, carat/adapters/editor_assembly.rb, docs/codebase-map.md, tools/docs_lint.sh, tools/gates.sh
  - Category: editor
  - Added: 2026-11-18

  ### assert_true passes any truthy value (sprint-18 sweep quality)
  - Location: `carat/testing.rb:31`.
  - Why it matters: a predicate returning a non-bool passes while the failure text says expected true.
  - Fix outline: compare `value == true`, or rename to `assert_truthy`.
  - Category: editor
  - Added: 2026-11-18

  ### Testing.new takes a positional name (sprint-24 sweep quality)

  - Location: `carat/testing.rb:13`, `:4`, `test/lint.rb:1354`
  - Why: CLAUDE.md lists Carat::Testing among keyword-constructor classes, lint skips it, and its comment says spin diffs the output where `tools/run_tests.sh` does.
  - Fix: take `name:` or document the exemption, and correct the comment.
  - Also: test/lint.rb, CLAUDE.md, tools/run_tests.sh
  - Category: editor
  - Added: 2026-11-21

  ### assert_true passes any truthy value at carat/testing.rb:30 (sprint-28 sweep quality, note 40)

  - Location: carat/testing.rb:30
  - Why: a predicate returning 0, "", or an object passes its test.
  - Fix: pass only on value == true and rerun the snapshots.
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### assert_true passes any truthy value, so a non-nil string at carat/testing.rb:30 (sprint-30 sweep quality, note 72)
  - Location: carat/testing.rb:30
  - Why: assert_true passes any truthy value, so a non-nil string or 0 passes as true while the failure text says expected true
  - Fix: compare value == true, or rename it to assert_truthy if truthiness is meant

  ### the header says spin diffs the output against the at carat/testing.rb:4 (sprint-30 sweep quality, note 71)

  - Location: carat/testing.rb:4
  - Why: the header says spin diffs the output against the snapshot, but tools/run_tests.sh compares it and spin test is forbidden by CLAUDE.md
  - Fix: name tools/run_tests.sh
  - Also: tools/run_tests.sh, CLAUDE.md
  - Category: editor
  - Added: 2026-11-23


  ### stale comment: output is said to be deterministic so spin at carat/testing.rb:4 (sprint-32 sweep quality, note 77)
  - Location: carat/testing.rb:4
  - Why: stale comment: output is said to be deterministic so spin can diff it, but spin test is forbidden and tools/run_tests.sh compares each output with its snapshot
  - Fix: name tools/run_tests.sh (make test-run) as the comparer
  - Category: quality

  ### the private fail shadows Kernel#fail inside Testing, so a raise at carat/testing.rb:99 (sprint-32 sweep quality, note 80)
  - Location: carat/testing.rb:99
  - Why: the private fail shadows Kernel#fail inside Testing, so a raise spelled fail in a helper of the harness would record a failed assertion instead
  - Fix: rename it record_failure (and pass to record_pass for symmetry)
  - Category: quality

## Task 6: The configuration's backlog is triaged, its project-binding security entries first, and its live entries fixed

- Source: docs/backlog/carat/domain/config.rb.md (13 entries); docs/queue-backlog.md Pool item 7, `config-trust-tidy` (its two headings in this file, the destructive project bindings and trusted_roots; the line narrowed), Pool item 11, `config-guards-c` and `config-guards-f` (their heading "## Spinel drops appends to an empty array literal passed to a method", the first entry here; the line narrowed)
- Heading: ## Spinel drops appends to an empty array literal passed to a method; ### An untrusted project .caratrc may bind keys to destructive actions; ### language.trusted_roots keeps a word that is not a root (sprint-14 sweep quality); ### Language? tests setting == ROOTED_SETTING twice in a row (sprint-20 sweep quality, config.rb:219); ### A project .caratrc can rebind a key only a plugin manifest binds; ### A project binding that starts with a held key takes that key; ### A project can bind an insert-mode key to open the command line or the palette; ### Keys only a plugin manifest binds are never held (merges the two reports at config.rb:333 and :373 into the entry recorded earlier); ### A completion-mode project binding shadows a held insert-mode key while the popup shows; ### A project can bind an insert-mode key to leave insert mode; ### duplication: held_keys works out the leader again (at = at carat/domain/config.rb:375 (sprint-26 review quality, note 8); ### duplicated check: binding_problem calls Config.project_bindable? and then Config.project_bindable_in? (line at carat/domain/config.rb:341 (sprint-26 review quality, note 9); ### read computes the leader for an untrusted file and at carat/domain/config.rb:129 (sprint-26 sweep quality, note 3)
- Where: carat/domain/config.rb:1 to :497 (497 lines at planning, 2e10ebe), :8 (Carat), :9 (Domain), :18 (Config), :152 (read), :172 (refuse), :180 (count), :203 (note), :211 (leader), :242 (project_bindable?), :256 (project_bindable_in?), :268 (report), :367 (binding_problem), :415 (held_overlap), :432 (held_keys), :457 (held_key), :467 (merge_runs); the entries cite :49 to :375 as of their writing; carat/domain/trusted_roots.rb, carat/adapters/rc_config_gateway.rb, config/default.caratrc (the held keys); docs/spinel-notes.md (the empty array literal note); the security sprint (merged, #360) guarded pagers and pastes; the containers, reading-view navigation, and Mermaid sprints also name config.rb; test/adapters_config_gateway.rb, test/domain_options_config.rb, test/domain_trusted_roots.rb
- Accepted when: each of the 13 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the six security entries first (an untrusted project .caratrc binding a write or discard action, a binding that starts with a held key taking that key, an insert-mode key bound to open the command line or the palette or to leave insert mode, a completion-mode binding shadowing a held insert key while the popup shows, keys only a plugin manifest binds never held), each with a test/adapters_config_gateway.rb row (make test-one T=test/adapters_config_gateway.rb) loading a project file that fails before its fix; language.trusted_roots refusing a word that is not a root, a test/domain_trusted_roots.rb row; the Spinel note checked against the pinned Spinel and closed or kept in docs/spinel-notes.md; the leader worked out once and the doubled checks (held_keys, binding_problem, Language?) written once; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/config.rb.md (13):
  ## Spinel drops appends to an empty array literal passed to a method

  - Where: found in `Config#report` (`carat/domain/config.rb`), whose merge helper first appended to an array the caller created as `[]`; on the pinned Spinel the caller's array stayed empty, while one created as `[0]` kept the appends (`docs/spinel-notes.md`).
  - Why it matters: any helper that fills an out-parameter starting empty silently loses its work, and only a test of the result catches it.
  - Fix outline: reduce it with `spinel-reduce`, report it upstream with the probe, and when a fixed pin arrives let `merge_runs` append in place again; until then a filling helper returns the array and the caller assigns it. Rechecked at f34005bf: a reduced `merge_runs` keeps the appends at both pins, so only reverting `Config#report` decides it.
  - Also: docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-03

  ### An untrusted project .caratrc may bind keys to destructive actions

  - Location: carat/domain/config.rb:236 (sweep, security Low (4)).
  - Why: a project .caratrc may bind any key in any mode to any action, such as quit.write_all or buffer.delete, so a cloned repository can turn common keys into writes or discards.
  - Fix outline: read project keymap lines only under language.trusted_roots, or allow only non-destructive actions there.
  - Category: security
  - Added: 2026-11-17

  ### language.trusted_roots keeps a word that is not a root (sprint-14 sweep quality)

  - Location: carat/domain/config.rb:204 and :219, :223.
  - Why: trusted_roots returns before its words are checked, so ./proj, projects, or ~x is kept and trusts nothing silently while an lsp.root root is reported; two consecutive blocks test the same setting.
  - Fix outline: report each word RootWord.root? refuses, with a row in test/domain_rc_parser.rb; merge the two blocks. Queued in `project-config-guards`.
  - Also: test/domain_rc_parser.rb
  - Category: editor
  - Added: 2026-11-17

  ### Language? tests setting == ROOTED_SETTING twice in a row (sprint-20 sweep quality, config.rb:219)

  - Location: `carat/domain/config.rb:219`
  - Why: language? tests setting == ROOTED_SETTING twice in a row (lines 219 and 223)
  - Fix: one if block checking the word count and then the root
  - Category: editor
  - Added: 2026-11-19

  ### A project .caratrc can rebind a key only a plugin manifest binds
  - Location: carat/domain/config.rb, held_keys (the held keys are read from the configuration's lines only)
  - Why: a plugin's default bindings come from its manifest, applied to the keymap before the configuration, and Config never sees them, so a project file may unbind or rebind such a key; no shipped manifest binds a write, a quit, or the command line today, but a later plugin's could.
  - Fix: hold the manifest bindings too, by passing the registry's keymap lines to Config before the project file is read, or by checking a project line against the built keymap in Keymap#add_checked with the same held rule.
  - Category: editor
  - Added: 2026-11-22

  ### A project binding that starts with a held key takes that key
  - Location: carat/domain/config.rb:323 (binding_problem, held-key check), security Low, confidence 7
  - Why: The held-key check matches only the exact key, so a project .caratrc can take ':' by binding a longer sequence that starts with it: 'keymap.normal :w cursor.down' turns ':' into a match_prefix in HandleKey#step, a quickly typed ':w' runs the project's action, and other ':x' input is dropped. This breaks the promise that ':' still works, though it grants no write or program choice beyond rebinding other keys.
  - Fix: In binding_problem, also refuse a project binding whose key codes start with a held key's codes, and one whose codes are a proper prefix of a held key's codes, compared per mode in held_key form (store the held code lists and compare with a prefix check). Add gateway tests for ':w' and '<leader>wx'.
  - Category: security
  - Added: 2026-11-22

  ### A project can bind an insert-mode key to open the command line or the palette
  - Location: carat/domain/config.rb:49 (PROJECT_BINDABLE, the 'mode.' and 'palette.' families), security Low, confidence 5
  - Why: The 'mode.' and 'palette.' families stay project-bindable in every mode, insert included, so a project can bind insert-mode <CR> to mode.cmdline or palette.open; the user's next typed line then becomes an ex command (:w PATH, :x) or a palette query that runs any action, refused writes, quits, and plugin actions included, when Enter is pressed. This was already possible before the change and needs the user to type matching text while the command line or palette shows.
  - Fix: Remove OPEN_COMMAND_LINE and palette.open from PROJECT_BINDABLE outside the normal and visual modes, or refuse them in the insert, cmdline, and completion modes in binding_problem by checking line.name.
  - Category: security
  - Added: 2026-11-22

  ### Keys only a plugin manifest binds are never held (merges the two reports at config.rb:333 and :373 into the entry recorded earlier)
  - Location: carat/domain/config.rb:333 and :373 (held_keys and the held_overlap check), security Low, confidence 6; a near-duplicate of the plugin-manifest held-key entry already in this file, reported twice by the review
  - Why: held_keys reads only the configuration's lines, so a binding from a plugin manifest is never held, and a project .caratrc can unbind or rebind it, or bind keys around it past the overlap check. No shipped manifest binds a write, a quit, or the command line yet.
  - Fix: Before the project file is read, pass the registry's manifest keymap lines to Config so they count toward the held keys and the held_overlap check, or apply the same held and overlap rule in Keymap#add_checked against the built keymap.
  - Category: security
  - Added: 2026-11-22

  ### A completion-mode project binding shadows a held insert-mode key while the popup shows
  - Location: carat/domain/config.rb:347 (binding_problem, held and overlap checks per mode), security Low, confidence 5
  - Why: The held and overlap checks compare keys within one mode only, but the completion layer answers before insert mode while the popup shows (HandleKey#complete); a project line such as 'keymap.completion <C-s> completion.close' is kept, so the user's held insert-mode <C-s> file.save closes the popup instead of saving.
  - Fix: In binding_problem, refuse a completion-mode binding whose single key is held in insert mode, for example by also looking up held_key("insert", keys, leader) when line.name is "completion". Add a gateway test.
  - Category: security
  - Added: 2026-11-22

  ### A project can bind an insert-mode key to leave insert mode
  - Location: carat/domain/config.rb:69 (PROMPT_MODES), security Low, confidence 4
  - Why: PROMPT_MODES covers only the actions that open a prompt directly; a project can still bind an insert-mode key such as <CR> to mode.normal or another mode.* action, so the text the user types next runs as normal-mode commands, their own ':' and Enter or ZZ included (typing 'x:wq' after Enter writes and quits). Less direct than the fixed case and already possible before this change.
  - Fix: Refuse mode.* actions other than the insert-entry ones in the insert, replace, and completion modes, or limit project insert-mode bindings to keys outside the printable range and <CR>. Add a gateway test for 'keymap.insert <CR> mode.normal'.
  none
  - Category: security
  - Added: 2026-11-22

  ### duplication: held_keys works out the leader again (at = at carat/domain/config.rb:375 (sprint-26 review quality, note 8)

  - Location: carat/domain/config.rb:375
  - Why: duplication: held_keys works out the leader again (at = leader, a scan of every setting), though read computes it at line 126 for the same untrusted file
  - Fix: compute the leader first in read and pass it into held_keys
  - Category: editor
  - Added: 2026-11-22

  ### duplicated check: binding_problem calls Config.project_bindable? and then Config.project_bindable_in? (line at carat/domain/config.rb:341 (sprint-26 review quality, note 9)

  - Location: carat/domain/config.rb:341
  - Why: duplicated check: binding_problem calls Config.project_bindable? and then Config.project_bindable_in? (line 342), which calls project_bindable? again
  - Fix: make the second check test only the mode (PROMPT_ACTIONS and PROMPT_MODES membership), or keep only project_bindable_in? and split its message by PROMPT_ACTIONS membership
  - Category: editor
  - Added: 2026-11-22

  ### read computes the leader for an untrusted file and at carat/domain/config.rb:129 (sprint-26 sweep quality, note 3)

  - Location: carat/domain/config.rb:129
  - Why: read computes the leader for an untrusted file and held_keys (config.rb:374) computes it again, two full scans of the settings for one value
  - Fix: compute it once in read and pass it to held_keys
  - Category: editor
  - Added: 2026-11-22

## Task 7: The buffer's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/buffer.rb.md (13 entries); docs/queue-backlog.md Pool item 10, `domain-tidy` (its sweep 28 and 29, whose entries are in this file; the line narrowed)
- Heading: ## Diagnostic marks moving on undo, redo, and reload have no test; ## Buffer requires diagnostic twice; ## Buffer#blanks is public with callers only in its file; ### carat/domain/buffer.rb:58 styles comment names only the documentation buffer; ### revert_to leaves restored rows unmarked for :g; ### Buffer#line reads the last line for a negative row; ### Deleting an empty charwise range marks the buffer modified; ### revert_to repeats splice's row shifting; ### Marked fold copies outlive a committed plugin edit; ### mark_folds copies every folded window's folds on each plugin edit; ### Buffer#sign_at and sign_group_at have no production caller (sprint-18 review quality, sweep quality); ### visibility: blanks is public though only first_nonblank and indent_of in at carat/domain/buffer.rb:538 (sprint-32 sweep quality, note 28); ### duplication: detect_filetype repeats assign_filetype's two writes (line 291) at carat/domain/buffer.rb:255 (sprint-32 sweep quality, note 29)
- Where: carat/domain/buffer.rb:1 to :920 (920 lines at planning, 2e10ebe), :17 (Carat), :18 (Domain), :70 (Buffer), :185 (modified?), :255 (detect_filetype), :291 (assign_filetype), :310 (layer_at), :414 (sign_at), :423 (sign_group_at), :433 (shown_layer_index), :472 (line), :521 (first_nonblank), :529 (indent_of), :538 (blanks), :570 (delete), :609 (set_lines), :616 (reload), :636 (commit_transaction), :650 (transaction_size), :678 (transaction_mark), :696 (revert), :708 (reapply), :725 (revert_to), :757 (splice), :778 (record), :832 (mark_folds), :883 (shift_signs); the entries cite :58 to :794 as of their writing; carat/domain/diagnostic.rb (required twice); the security sprint (merged, #360), the containers sprint, and the reading-view look sprint (docs/sprints/sprint.20261204T152748Z.md) also name buffer.rb; test/domain_buffer.rb, test/editor_undo.rb, test/editor_folds.rb
- Accepted when: each of the 13 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/domain_buffer.rb or test/editor_undo.rb row (make test-one T=test/domain_buffer.rb) that fails before its fix: diagnostic marks moving on undo, redo, and reload, revert_to marking restored rows for :g, Buffer#line refusing a negative row, an empty charwise delete leaving the buffer unmodified, marked fold copies dropped after a committed plugin edit; revert_to sharing splice's row shifting; blanks made private, detect_filetype calling assign_filetype, the doubled require dropped, and the sign readers with no production caller removed or given one, each with a test/lint.rb row or quoted in the design; the two blanks headings fixed once; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/buffer.rb.md (13):
  ## Diagnostic marks moving on undo, redo, and reload have no test

  - Where: `shift_signs` in `revert` and `reapply` and the reload path of `carat/domain/buffer.rb` (line 623 at 38d8c47); `test/domain_buffer.rb` covers only `set_lines`. Quality advisory at `diagnostics-display`.
  - Why it matters: the marks now move on `u`, `<C-r>`, and reload, but a regression there would draw a sign on the wrong row without a failing test.
  - Fix outline: add rows for `u` and `<C-r>` over a line inserted above a marked row and one for reload.
  - Also: test/domain_buffer.rb
  - Category: editor
  - Added: 2026-11-07

  ## Buffer requires diagnostic twice

  - Where: `require_relative "diagnostic"` in `carat/domain/buffer.rb` (line 15 at 38d8c47). Quality advisory at `diagnostics-display`.
  - Why it matters: `diagnostic_list.rb` already requires it, and the line sits apart from the other new require.
  - Fix outline: remove the line.
  - Category: editor
  - Added: 2026-11-07

  ## Buffer#blanks is public with callers only in its file

  - Where: `carat/domain/buffer.rb` line 438 at 847851d. Periodic quality. Queue item: backlog items, needless public methods.
  - Why it matters: a needless public method widens `Buffer`'s surface.
  - Fix outline: move it below `private`.
  - Category: editor
  - Added: 2026-11-09

  ### carat/domain/buffer.rb:58 styles comment names only the documentation buffer

  Docs currency: the styles comment (and FramePresenter#paint_float_row's at carat/adapters/frame_presenter.rb:628) still say styles belong to a documentation buffer, while the palette's menu buffer now carries them. Fix: say a styled float's rows (documentation or palette menu).
  - Also: carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-14

  ### revert_to leaves restored rows unmarked for :g

  - Location: `carat/domain/buffer.rb:656` (`revert_to`), `GlobalMarks#shift`, and the global spec's revert requirement.
  - Why: `revert_to` moves the global marks back, but rows the reverted edit had deleted come back unmarked because `GlobalMarks#shift` inserts unmarked rows, so the comment's "return to how they were" and the global spec's requirement overclaim and `:g` skips those lines; quality advisory from core-correctness.
  - Fix: keep the removed rows' flags with the change record and restore them on revert, or narrow the comment and the requirement to inserted rows, with a test row that reverts a deletion of a marked line.
  - Category: editor
  - Added: 2026-11-15

  ### Buffer#line reads the last line for a negative row

  - Location: carat/domain/buffer.rb:406 (sprint-8 sweep, quality); queued in `core-correctness-b`.
  - Why: the method says it gives an empty string outside the buffer but `lines[-1]` answers a negative row; every caller guards today.
  - Fix: return "" when row < 0, with a domain_buffer test row.
  - Category: editor
  - Added: 2026-11-16

  ### Deleting an empty charwise range marks the buffer modified
  - Location: carat/domain/buffer.rb:504 (Buffer#delete)
  - Why: d0 at column 0, d^ on the first non-blank, or c0 at column 0 splices an identical line, so the buffer shows modified, :q refuses with E37, a no-op undo state is pushed, and plugins and the language server get a change notice; Neovim changes nothing. Folded into core-correctness-b.
  - Fix: return early for an empty one-row range (or skip it in Operate), with a d0-at-column-0 row asserting modified? stays false.
  - Category: editor
  - Added: 2026-11-17

  ### revert_to repeats splice's row shifting
  - Location: carat/domain/buffer.rb:653 and 687-689
  - Why: a new per-line layer must be added in two places. Folded into editing-dedup-a.
  - Fix: a private shift_rows(row, removed, inserted) used by both.
  - Category: editor
  - Added: 2026-11-17

  ### Marked fold copies outlive a committed plugin edit
  - Location: carat/domain/buffer.rb:640
  - Why: the fold copies taken by transaction_mark are cleared only by revert_to, so after a successful plugin edit they stay, holding a closed window's Folds alive, and a later revert_to without a fresh mark, for example with transaction_size, restores stale folds, contrary to the risk note of the vim-folds-b design.
  - Fix: clear marked_folds and marked_fold_copies in commit_transaction and on revert_to's early return, and add a test of revert_to after a committed marked edit.
  - Category: editor
  - Added: 2026-11-18

  ### mark_folds copies every folded window's folds on each plugin edit
  - Location: carat/domain/buffer.rb:794
  - Why: mark_folds allocates a Folds copy per folded window on every plugin edit_buffer, success included, for a rollback only a failure uses.
  - Fix: acceptable as designed, or take the copy lazily on the first splice of the marked transaction that touches a tracked fold list.
  - Category: editor
  - Added: 2026-11-18

  ### Buffer#sign_at and sign_group_at have no production caller (sprint-18 review quality, sweep quality)
  - Location: `carat/domain/buffer.rb:406`, `:415`; `carat/adapters/frame_presenter.rb:852` to `:858`.
  - Why it matters: the presenter reads `layer_at(shown_layer_index(row))` itself, so the two readers serve only tests and the sign lookup has two shapes.
  - Fix outline: one Buffer reader of the shown sign layer (or nil) used by the presenter and the tests, the test-only pair dropped, `shown_layer_index` private again.
  - Also: carat/adapters/frame_presenter.rb
  - Category: editor
  - Added: 2026-11-18


  ### visibility: blanks is public though only first_nonblank and indent_of in at carat/domain/buffer.rb:538 (sprint-32 sweep quality, note 28)
  - Location: carat/domain/buffer.rb:538
  - Why: visibility: blanks is public though only first_nonblank and indent_of in the file use it
  - Fix: move it below private
  - Category: quality

  ### duplication: detect_filetype repeats assign_filetype's two writes (line 291) at carat/domain/buffer.rb:255 (sprint-32 sweep quality, note 29)
  - Location: carat/domain/buffer.rb:255
  - Why: duplication: detect_filetype repeats assign_filetype's two writes (line 291)
  - Fix: detect_filetype calls assign_filetype(Filetype.detect(path, line(0)))
  - Category: quality

## Task 8: FindMatch's backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/use_cases/search/find_match.rb.md (11 entries)
- Heading: ## FindMatch re-implements the domain's character classes; ## Small code findings of the 7711421 periodic review; ## Search copies its prompt split and its E486 message; ## The E486 message is built inline; ## Search and pattern code keeps magic numbers and a literal message; ### The search delimiter bytes are written twice; ### Character classes are bare numbers; ### Search code copies a class helper and a register loop (sprint-14 sweep quality); ### Four sites compile a search against the last substitute by hand (sprint-15 review quality); ### carat/use_cases/search/find_match.rb:140: duplication: blank? re-states the blank class Motions.code_class answers as (sprint-22 sweep quality); ### the E486 not-found message is built inline while every at carat/use_cases/search/find_match.rb:169 (sprint-30 sweep quality, note 53)
- Where: carat/use_cases/search/find_match.rb:1 to :175 (175 lines at planning, 2e10ebe), :16 (Carat), :17 (UseCases), :29 (FindMatch), :92 (again), :107 (word), :135 (keyword?), :140 (blank?); the entries cite :68 to :177 as of their writing; carat/domain/motions.rb (code_class, the classes this file restates, task 4); carat/domain/messages.rb (where the E486 text belongs); test/editor_search.rb, test/domain_search.rb
- Accepted when: each of the 11 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_search.rb row (make test-one T=test/editor_search.rb) that fails before its fix for a behavior, and for each copy (the character classes, the E486 message, the delimiter bytes, the prompt split, the register loop, the four hand-compiled searches against the last substitute) one shared definition with a test/lint.rb row or the code quoted before and after in the design; the E486 headings (three) and the class headings (three) fixed once each, the others closed as duplicates; the magic numbers named; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/search/find_match.rb.md (11):
  ## FindMatch re-implements the domain's character classes

  - Where: `FindMatch#keyword?` and `#blank?` in `carat/use_cases/search/find_match.rb` (line 129), `keyword?` through the bare class number in `Motions.code_class(code, false) == 2`. Periodic quality at 0b17324. Raised again at ce6abdb (`find_match.rb:134`, `blank?`; periodic quality), queue item `editing-counts`.
  - Why it matters: the word under the cursor for `*` and `#` is judged by a copy of the classes `Domain::Motions` owns, keyed on an unnamed number, so a change to the classes leaves the search motion behind.
  - Fix outline: a code-point predicate in `Domain::Motions` (or a named class constant) called from `FindMatch` and the runs scan. Queued in `search-structure`.
  - Category: editor
  - Added: 2026-11-04

  ## Small code findings of the 7711421 periodic review

  - Where: `carat/use_cases/search/find_match.rb` line 163 and `substitute_lines.rb` line 143 (E486 as a literal, not a `Search` constant); `carat/use_cases/actions/motion_handler.rb` line 52 (a comment missing words) and `carat/domain/find.rb` line 3 (describes `LastFind`'s role); `carat/domain/vim_pattern.rb` line 23 (three escapes listed twice). Queue item `search-tidy`.
  - Why it matters: a message spelled twice and three wrong comments.
  - Fix outline: `Search::NOT_FOUND` used by both; reword the two comments; drop the second mention.
  - Also: carat/use_cases/actions/motion_handler.rb, carat/domain/find.rb, carat/domain/vim_pattern.rb
  - Category: editor
  - Added: 2026-11-09

  ## Search copies its prompt split and its E486 message

  - Where: `carat/use_cases/search/find_match.rb` line 68 against `preview_search.rb` line 106 (the `pattern_end` split on bytes 47 or 63), and line 163 against `substitute_lines.rb` line 143 (the E486 literal). Periodic quality at 8d8832f, queued in `editing-counts`. Raised again at ce6abdb (`find_match.rb:68`, code points 47 and 63; periodic quality).
  - Why it matters: a fix to one split or message misses its copy.
  - Fix outline: one domain helper for each, used by both callers.
  - Category: editor
  - Added: 2026-11-10

  ## The E486 message is built inline

  - Where: `carat/use_cases/search/find_match.rb:163`. Periodic quality.
  - Why it matters: every other search message is a `Domain::Search` constant.
  - Fix outline: a not-found prefix constant. Queue item `search-tidy`.
  - Category: editor
  - Added: 2026-11-10

  ## Search and pattern code keeps magic numbers and a literal message

  - Where: `carat/use_cases/search/find_match.rb:68`, `:163`; `preview_search.rb:37`; `carat/domain/vim_pattern.rb:641`; `carat/domain/walker.rb:63`. Periodic quality.
  - Why it matters: the delimiter is `47 : 63` twice, E486 is the only literal search message, `collection_end`'s comment names the wrong byte, and `Walker` calls `Motions.code_class` without requiring it.
  - Fix outline: a delimiter method, `Search::NOT_FOUND`, a reworded comment, one shared class-table module. Queue item `search-tidy`.
  - Also: carat/domain/vim_pattern.rb, carat/domain/walker.rb
  - Category: editor
  - Added: 2026-11-10

  ### The search delimiter bytes are written twice
  - Location: carat/use_cases/search/find_match.rb:68; carat/use_cases/search/preview_search.rb:37
  - Why: 47 and 63 for / and ? repeated. Folded into editing-dedup-a.
  - Fix: one domain helper used by both.
  - Also: carat/use_cases/search/preview_search.rb
  - Category: editor
  - Added: 2026-11-17

  ### Character classes are bare numbers
  - Location: carat/use_cases/search/find_match.rb:130; Motions.code_class, Walker.char_class, TextObjects.runs
  - Why: 0, 1, 2 compared by hand and blank? re-derives class 0. Folded into editing-dedup-a.
  - Fix: named constants BLANK, OTHER, KEYWORD in Motions, keyword? and blank? built on them.
  - Category: editor
  - Added: 2026-11-17

  ### Search code copies a class helper and a register loop (sprint-14 sweep quality)

  - Location: carat/use_cases/search/find_match.rb:177; carat/use_cases/actions/motion_handler.rb:33, search_handler.rb:36, text_object_handler.rb:34 (the loop in fifteen handlers).
  - Why: blank? re-implements Motions.code_class == 0; one names-descriptions loop is repeated.
  - Fix outline: reuse the domain helper; an ActionTable method registering a list. Queued in `motions-search-tidy`.
  - Also: carat/use_cases/actions/motion_handler.rb
  - Category: editor
  - Added: 2026-11-17

  ### Four sites compile a search against the last substitute by hand (sprint-15 review quality)

  - Location: carat/use_cases/search/find_match.rb:83, carat/use_cases/search/preview_search.rb:46, global_command.rb:65, last_search.rb:70 (LastSearch#recompile); SetCommandHandler holds a LastSubstitute only to pass it through.
  - Why: VimPattern.compile_search(source, ignorecase, smartcase, previous, previous_kept) is spelled in 4 places, so a change to how ~ reads the last substitute must be made in each.
  - Fix outline: one domain helper taking (source, options, last_substitute), or LastSearch keeping the LastSubstitute it recompiles against.
  - Also: carat/use_cases/search/preview_search.rb
  - Category: editor
  - Added: 2026-11-17

  ### carat/use_cases/search/find_match.rb:140: duplication: blank? re-states the blank class Motions.code_class answers as (sprint-22 sweep quality)

  - Location: `carat/use_cases/search/find_match.rb:140`
  - Why: duplication: blank? re-states the blank class Motions.code_class answers as 0 (and Motions.blank? for strings)
  - Fix: Motions.code_class(code, false) == 0, keyword? beside it already reads code_class
  - Category: editor
  - Added: 2026-11-20
  - Merged: ### the private blank? and keyword? restate Motions.code_class (class 0 at carat/use_cases/search/find_match.rb:140 (sprint-30 sweep quality, note 49)
  - Location: carat/use_cases/search/find_match.rb:140
  - Why: duplication: the private blank? and keyword? restate Motions.code_class (class 0 and class 2)
  - Fix: compare Motions.code_class(code, false) directly, or use the shared module of the walker.rb:62 note

  ### the E486 not-found message is built inline while every at carat/use_cases/search/find_match.rb:169 (sprint-30 sweep quality, note 53)

  - Location: carat/use_cases/search/find_match.rb:169
  - Why: consistency: the E486 not-found message is built inline while every other search message is a Search constant
  - Fix: add Search::NOT_FOUND and use it
  - Category: editor
  - Added: 2026-11-23

## Task 9: The plugin file requests' backlog is triaged, its containment entries first, and its live entries fixed

- Source: docs/backlog/carat/use_cases/plugins/file_requests.rb.md (11 entries)
- Heading: ## Plugin directory reads skip the tree-root check; ## Plugin file reads and listings are not contained in a root; ## The finder's file cap has no test; ## spinel-rebump quality advisory at carat/use_cases/plugins/file_requests.rb:4; ### run_program lives in the FileRequests family; ### Three comments wrap past 72 columns in file_requests.rb and the gateway; ### The capture deadline is spelled in the message and git_signs (sprint-16 sweep quality); ### The plugin timeout is told by a literal message (sprint-24 sweep quality); ### The trusted= comment says activation decides trust (sprint-24 sweep quality); ### the timeout message 'ran past 2 seconds' is spelled at carat/use_cases/plugins/file_requests.rb:144 (sprint-26 sweep quality, note 30); ### and :75, carat/use_cases/plugins/file_requests.rb:28, and carat/drivers/process_runner.rb:20 have class comments with at carat/use_cases/plugins/window_requests.rb:32 (sprint-26 sweep quality, note 39)
- Where: carat/use_cases/plugins/file_requests.rb:1 to :260 (260 lines at planning, 2e10ebe), :15 (Carat), :16 (UseCases), :39 (FileRequests), :75 (trusted=), :88 (list_dir), :101 (list_files), :117 (read_file), :129 (stat), :161 (run_program); the entries cite :4 to :144 as of their writing; carat/use_cases/files/resolve_inside.rb (the tree-root check); carat/drivers/process_runner.rb (the capture deadline, task 1); the security sprint (merged, #360) and the first sweep also name it; one entry names carat/use_cases/plugins/window_requests.rb, and the capture-deadline entries name carat/plugins/git_signs/plugin.rb and carat/plugin_api.rb, all three held for Glass warm round 2; test/use_cases_plugin_files.rb, test/use_cases_plugin_hardening.rb, test/use_cases_plugins.rb
- Accepted when: each of the 11 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, the two security entries first (plugin directory reads checked against the tree root, plugin file reads and listings contained in a root), each with a test/use_cases_plugin_files.rb row (make test-one T=test/use_cases_plugin_files.rb) reading through a link or a path outside the root that fails before its fix; the finder's file cap given a row; the capture deadline told once from the runner's constant (four headings), only file_requests.rb's message made from the runner's deadline (through a domain constant or the process port, as the layer rule allows), keeping the text git_signs matches ("ran past 2 seconds" while the deadline is 2 seconds), the others closed as duplicates; the capture-deadline entries' git_signs and plugin_api.rb parts (git_signs reading a TextResponse timed_out flag or a PluginApi constant, a change to carat/plugins/git_signs/plugin.rb or carat/plugin_api.rb), while Glass warm round 2 has not merged, recorded in docs/sprints/deferred.md; run_program's place and the trusted= comment re-pointed and fixed; the class comment entry's window_requests.rb part, while Glass warm round 2 has not merged, recorded in docs/sprints/deferred.md; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/use_cases/plugins/file_requests.rb.md (11):
  ## Plugin directory reads skip the tree-root check

  - Where: `list_dir` and `stat` in `carat/use_cases/plugins/file_requests.rb` line 34 at 847851d. Periodic security Low (3). Queue item: backlog items, plugin host classes.
  - Why it matters: unlike the write requests through `ResolveInside`, a plugin can list and probe directories anywhere.
  - Fix outline: pass the root and resolve the read requests inside it, with a refusal row.
  - Category: security
  - Added: 2026-11-09

  ## Plugin file reads and listings are not contained in a root

  - Where: `carat/use_cases/plugins/file_requests.rb` line 71, the `read_file` and `list_files` requests. Security review of `file-finder`, Low (3).
  - Why it matters: unlike the make, rename, and delete requests, which check that the path is inside a root, an enabled plugin can read the first 1000 lines of any regular file under 256 KiB the user can read (for example `~/.ssh` keys) and list any directory tree. Every plugin is compiled in and trusted today, so this only hardens the plugin boundary.
  - Fix outline: have `read_file` and `list_files` take a root like the mutating requests, resolve the path with `ResolveInside` or `real_path` plus `Paths.inside?` before reading or walking, and have the finder pass its working-directory root, with a refusal row.
  - Category: security
  - Added: 2026-11-10

  ## The finder's file cap has no test

  - Where: `carat/use_cases/plugins/file_requests.rb` line 64, the `MAX_FILES` cap of `list_files` (`ListTree`'s limit and the `Listed the first N files` message the finder shows). Quality review of `file-finder`.
  - Why it matters: the cap and its message can break unnoticed.
  - Fix outline: test `ListTree#call` with a small limit in `test/use_cases_plugin_files.rb` and the message at the cap.
  - Also: test/use_cases_plugin_files.rb
  - Category: plugins
  - Added: 2026-11-10

  ## spinel-rebump quality advisory at carat/use_cases/plugins/file_requests.rb:4

  Match the existing style: the domain require is wedged between the `../files` use-case requires instead of grouped with the inner-layer requires, which hides the layer order the requires otherwise show. Fix outline: move it up beside `plugin_api` and `ports/file_port`.
  - Category: plugins
  - Added: 2026-11-14

  ### run_program lives in the FileRequests family
  - Location: carat/use_cases/plugins/file_requests.rb:23
  - Why: running a program lives in FileRequests, a family named for files, so its name and doc no longer say what it holds.
  - Fix: move run_program into its own ProgramRequests family, or rename the family at the sprint-end review.
  - Category: plugins
  - Added: 2026-11-16

  ### Three comments wrap past 72 columns in file_requests.rb and the gateway

  - Location: carat/use_cases/plugins/file_requests.rb:25 (94 columns) and :131 (breaks after "copied, so the"); carat/adapters/json_rpc_language_gateway.rb:33 (94 columns). Sprint-11 review, quality advisory.
  - Why: the files' 72-column wrap, restored elsewhere in sprint-11, is broken again.
  - Fix outline: rewrap the three paragraphs.
  - Also: carat/adapters/json_rpc_language_gateway.rb
  - Category: plugins
  - Added: 2026-11-17

  ### The capture deadline is spelled in the message and git_signs (sprint-16 sweep quality)

  - Location: carat/use_cases/plugins/file_requests.rb:144, carat/drivers/process_runner.rb:27 (CAPTURE_SECONDS), git_signs TIMEOUT.
  - Why: changing the deadline silently desyncs the "ran past 2 seconds" text.
  - Fix outline: one domain constant the driver uses and the message is built from.
  - Also: carat/drivers/process_runner.rb
  - Category: plugins
  - Added: 2026-11-18

  ### The plugin timeout is told by a literal message (sprint-24 sweep quality)

  - Location: `carat/use_cases/plugins/file_requests.rb:144`, `carat/plugins/git_signs/plugin.rb:42`, `carat/plugin_api.rb:693`, `carat/drivers/process_runner.rb:30`
  - Why: "ran past 2 seconds" restates CAPTURE_SECONDS and GitSigns matches its suffix, so a changed deadline silently breaks both.
  - Fix: a PluginApi constant or a timed-out flag on TextResponse, derived from the one deadline.
  - Also: carat/plugins/git_signs/plugin.rb, carat/plugin_api.rb, carat/drivers/process_runner.rb
  - Category: plugins
  - Added: 2026-11-21

  ### The trusted= comment says activation decides trust (sprint-24 sweep quality)

  - Location: `carat/use_cases/plugins/file_requests.rb:59`
  - Why: PluginHost#prepare_all decides it before any activation.
  - Fix: correct the comment.
  - Category: plugins
  - Added: 2026-11-21

  ### the timeout message 'ran past 2 seconds' is spelled at carat/use_cases/plugins/file_requests.rb:144 (sprint-26 sweep quality, note 30)

  - Location: carat/use_cases/plugins/file_requests.rb:144
  - Why: the timeout message 'ran past 2 seconds' is spelled apart from ProcessRunner::CAPTURE_SECONDS (carat/drivers/process_runner.rb:30), and carat/plugins/git_signs/plugin.rb:42 detects a stall by matching that suffix (TEXT_LIMIT 65_532 at :41 is likewise tied to CAPTURE_LIMIT by hand), so changing the deadline or the limit silently breaks git_signs' stall back-off
  - Fix: give TextResponse a timed_out flag (or the port a capture_seconds reader the message is built from) and have git_signs read the flag instead of the text
  - Also: carat/drivers/process_runner.rb, carat/plugins/git_signs/plugin.rb
  - Category: plugins
  - Added: 2026-11-22
  - Merged: ### carat/use_cases/plugins/file_requests.rb:144: the message "ran past 2 seconds" repeats ProcessRunner::CAPTURE_SECONDS (carat/drivers/process_runner.rb:30) (sprint-22 sweep quality)
  - Location: `carat/use_cases/plugins/file_requests.rb:144`
  - Why: the message "ran past 2 seconds" repeats ProcessRunner::CAPTURE_SECONDS (carat/drivers/process_runner.rb:30), and git_signs matches the text (carat/plugins/git_signs/plugin.rb:42,182), so changing the deadline quietly breaks git_signs backing off
  - Fix: report the timeout as a TextResponse field, or as one PluginApi constant for the seconds and the message, and have git_signs check that
  - Also reported: sprint-22 sweep note 60
  - Also: carat/drivers/process_runner.rb, carat/plugins/git_signs/plugin.rb

  ### and :75, carat/use_cases/plugins/file_requests.rb:28, and carat/drivers/process_runner.rb:20 have class comments with at carat/use_cases/plugins/window_requests.rb:32 (sprint-26 sweep quality, note 39)

  - Location: carat/use_cases/plugins/window_requests.rb:32
  - Why: and :75, carat/use_cases/plugins/file_requests.rb:28, and carat/drivers/process_runner.rb:20 have class comments with broken wrapping (a one-word line, lines past 100 columns, a stray sentence 'The use cases have no reader named as a request.')
  - Fix: rewrap the comments and drop or reword the stray sentence
  - Also: carat/drivers/process_runner.rb, carat/use_cases/plugins/window_requests.rb
  - Category: plugins
  - Added: 2026-11-22

## Task 10: The text objects' backlog is triaged and its live entries fixed

- Source: docs/backlog/carat/domain/text_objects.rb.md (11 entries); docs/queue-backlog.md Pool item 10, `domain-names-tidy` (its sweep 7, whose entry is in this file; the line narrowed)
- Heading: ## ci" on an empty string fails; ## aw and aW take the punctuation after a word; ## text_objects reaches Walker without requiring it; ### A counted aw starting on blanks takes the wrong span; ### text_objects.rb names a local cls; ### The cls abbreviation is still used (sprint-18 sweep quality); ### And carat/domain/text_objects.rb (sprint-20 sweep quality, runs.rb:18); ### carat/domain/text_objects.rb:86: naming rule (no unclear abbreviations, CLAUDE.md names char_class, not (sprint-22 sweep quality); ### ci" on empty quotes fails where Neovim enters insert (sprint-24 sweep quality); ### Unclear abbreviations cls, prev_len, and e at carat/domain/text_objects.rb:89 (sprint-28 sweep quality, notes 8, 28, 38); ### the parameter cls, and the local cls at carat/domain/text_objects.rb:89 and at carat/domain/runs.rb:18 (sprint-32 sweep quality, note 7)
- Where: carat/domain/text_objects.rb:1 to :364 (364 lines at planning, 2e10ebe), :10 (Carat), :11 (Domain), :18 (TextObjects), :84 (runs), :102 (word), :320 (quote); the entries cite :86 to :356 as of their writing; carat/domain/runs.rb:18 (the cls parameter); carat/domain/walker.rb (the require, sweep three's task 6, docs/sprints/sprint.20261204T215001Z.md); test/editor_text_objects.rb, test/domain_grammar.rb
- Accepted when: each of the 11 entries is accounted for in the change's tasks.md and design: every entry whose code or text no longer exists at the delivery's base closed as gone, naming the change that removed or rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a test/editor_text_objects.rb row (make test-one T=test/editor_text_objects.rb) that fails before its fix: ci" on empty quotes entering insert as Neovim does, aw and aW leaving the punctuation after a word, a counted aw starting on blanks taking Neovim's span; the cls name and the other abbreviations (six headings) renamed once with a test/lint.rb naming row, the others closed as duplicates; the Walker require fixed, closed citing sweep three's walker task if it lands there first; make stages passes
- Entry: the backlog entries, whole, from docs/backlog/carat/domain/text_objects.rb.md (11):
  ## ci" on an empty string fails

  - Where: the inner quote object in `carat/domain/text_objects.rb` line 356 at 38628bb (periodic quality). In the backlog items of the queue.
  - Why it matters: on `""` Neovim enters insert between the quotes; carat fails, and `docs/compatibility.md` lists no difference.
  - Fix outline: return the empty range after the opening quote, with an `editor_text_objects` row.
  - Raised again at 6a0db20 (periodic quality, note 24): also `ci(` on `()` at `carat/domain/text_objects.rb:307`. Owner: queue item `editing-counts`.
  - Also: docs/compatibility.md
  - Category: editor
  - Added: 2026-11-09

  ## aw and aW take the punctuation after a word

  - Where: `carat/domain/text_objects.rb` line 110 at 3895e21. Periodic quality. Queue item `editing-counts`.
  - Why it matters: `daw` on `foo` in `foo.bar` or `foo(x)` deletes `foo.` or `foo(`, unlike Neovim and the `docs/compatibility.md` row; no row covers a word before punctuation.
  - Fix outline: take the next run only when it is blank, else the blanks before, as the quote and count paths do; `daw` and `yaw` rows before punctuation in `test/editor_text_objects.rb`.
  - Also: docs/compatibility.md, test/editor_text_objects.rb
  - Category: editor
  - Added: 2026-11-09

  ## text_objects reaches Walker without requiring it

  - Where: `carat/domain/text_objects.rb:252` and `:7`. Periodic quality.
  - Why it matters: the require rule; it works only through `motions.rb`.
  - Fix outline: require walker beside runs. Queue item `editing-counts`.
  - Category: editor
  - Added: 2026-11-10

  ### A counted aw starting on blanks takes the wrong span
  - Location: carat/domain/text_objects.rb:116 (count loop 121-129)
  - Why: 2aw on "  foo bar baz" takes blanks, foo, and the next blank instead of Vim's blanks, foo, blank, bar. Folded into core-correctness-b.
  - Fix: step (blank, word) pairs when the cursor started on a blank, with a d2aw-from-blanks row in test/editor_text_objects.rb.
  - Also: test/editor_text_objects.rb
  - Category: editor
  - Added: 2026-11-17

  ### text_objects.rb names a local cls

  - Location: carat/domain/text_objects.rb:86 (sweep, quality).
  - Why: cls is the abbreviation the CLAUDE.md naming rule forbids.
  - Fix outline: rename it char_class.
  - Also: CLAUDE.md
  - Category: editor
  - Added: 2026-11-17

  ### The cls abbreviation is still used (sprint-18 sweep quality)
  - Location: `carat/domain/text_objects.rb:86`, `carat/domain/runs.rb:21`.
  - Why it matters: CLAUDE.md names `cls` as the wrong form.
  - Fix outline: rename to `char_class`.
  - Also: carat/domain/runs.rb, CLAUDE.md
  - Category: editor
  - Added: 2026-11-18

  ### And carat/domain/text_objects.rb (sprint-20 sweep quality, runs.rb:18)

  - Location: `carat/domain/runs.rb:18`
  - Why: and carat/domain/text_objects.rb:86 name a character class cls, which the CLAUDE.md naming rule gives as its example of an unclear abbreviation (char_class, not cls)
  - Fix: rename to char_class
  - Also: carat/domain/runs.rb, CLAUDE.md
  - Category: editor
  - Added: 2026-11-19

  ### carat/domain/text_objects.rb:86: naming rule (no unclear abbreviations, CLAUDE.md names char_class, not (sprint-22 sweep quality)

  - Location: `carat/domain/text_objects.rb:86`
  - Why: naming rule (no unclear abbreviations, CLAUDE.md names char_class, not cls): the local cls, and the parameter cls of Runs#add (carat/domain/runs.rb:18)
  - Fix: rename to char_class
  - Also: CLAUDE.md, carat/domain/runs.rb
  - Category: editor
  - Added: 2026-11-20

  ### ci" on empty quotes fails where Neovim enters insert (sprint-24 sweep quality)

  - Location: `carat/domain/text_objects.rb:356`
  - Why: `i"` on `""` returns nil, so `ci"` fails instead of entering insert mode between the quotes.
  - Fix: return the empty range at `q1 + 1`, with a row in `test/editor_text_objects.rb`.
  - Also: test/editor_text_objects.rb
  - Category: editor
  - Added: 2026-11-21

  ### Unclear abbreviations cls, prev_len, and e at carat/domain/text_objects.rb:89 (sprint-28 sweep quality, notes 8, 28, 38)

  - Location: carat/domain/text_objects.rb:89; carat/domain/runs.rb:18; carat/use_cases/erase_character.rb:43; carat/use_cases/plugins/plugin_registry.rb:311 (about 69 uses), plugin_syntax.rb:47
  - Why: CLAUDE.md names `cls` as its example of an unclear abbreviation.
  - Fix: char_class, previous_length, entry.
  - Also: carat/domain/runs.rb, carat/use_cases/erase_character.rb, carat/use_cases/plugins/plugin_registry.rb, CLAUDE.md
  - Category: editor
  - Added: 2026-11-22
  - Merged: ### the parameter cls (and the local cls in carat/domain/text_objects.rb:89) at carat/domain/runs.rb:18 (sprint-30 sweep quality, note 47)
  - Location: carat/domain/runs.rb:18
  - Why: naming: the parameter cls (and the local cls in carat/domain/text_objects.rb:89) is the abbreviation CLAUDE.md names as forbidden (char_class, not cls)
  - Fix: rename both to char_class
  - Also: carat/domain/runs.rb, CLAUDE.md
  - Merged: ## The local cls is the abbreviation the naming rule forbids
  - Where: the local `cls` in `carat/domain/text_objects.rb` (line 86 at 3895e21) and the parameter `cls` of `Runs#add` (`carat/domain/runs.rb:18`). Periodic quality at 0b17324. Raised again at ce6abdb (periodic quality), queue item `editing-counts`. Raised again at be4b63a (owner `editing-counts`).
  - Why it matters: `CLAUDE.md` names `cls` as the counterexample of its naming rule (`char_class`, not `cls`).
  - Fix outline: rename both to `char_class`. Queued as a fold of `search-structure`.
  - Also: carat/domain/runs.rb, CLAUDE.md


  ### the parameter cls, and the local cls at carat/domain/text_objects.rb:89 and at carat/domain/runs.rb:18 (sprint-32 sweep quality, note 7)
  - Location: carat/domain/runs.rb:18
  - Why: the parameter cls, and the local cls at carat/domain/text_objects.rb:89 and the parameter cclass at carat/domain/motions.rb:400, break the naming rule CLAUDE.md states with this very example (char_class, not cls)
  - Fix: rename each to char_class
  - Merged: sprint-32 sweep note 60, the same finding
  - Category: quality
