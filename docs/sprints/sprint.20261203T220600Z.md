# Sprint 20261203T220600Z

Decisions: the user's request of 2026-12-03 plans four sprints, one sprint file each, all four confirmed as written, no merge, no drop, delivered after the facet sprint (docs/sprints/sprint.20261202T093540Z.md) and the git sprint (docs/sprints/sprint.20261202T134859Z.md) in this order: security and guards (this file), features (docs/sprints/sprint.20261203T220601Z.md), deferred (docs/sprints/sprint.20261203T220602Z.md), containers (docs/sprints/sprint.20261203T220603Z.md); this sprint holds the five docs/queue-backlog.md Pool items the user picked, in the user's order, the Medium first: skill-guard (Medium (6)), risky-config-pager, ex-files-lows, key-input-lows, lane-guard-lows-c, one task each, their lines leaving the queue and their backlog entries moved here whole; lane-guard-lows-c keeps only its parts left after the v1 removal (tools/spec_validate.sh:20 and the gateway's path_of), its Notes phase part having gone with sprint-planning.js; `ex-range-tidy` (docs/queue-backlog.md Pool item 8), split from an earlier ex-files change at 8a3e96c, named only headings ex-files-lows also names, so it leaves the queue with them; skill-guard's own backlog entry, "## The Skill tool has no hook", left with docs/backlog/_claude/agents/security-reviewer.md.md in the v1 removal (2573b13), so its Entry is the queue line and that entry as it stood; risky-config-pager moves both entries of its heading, which docs/backlog/tools/agent_guard.sh.md holds twice; key-input-lows also moves "### InputController calls handle twice", the same finding as its "## InputController calls handle twice in pump and checks animating? twice in tick", and its heading "HandleKey#step discards the queue dispatch returns" stands in docs/backlog/carat/use_cases/handle_key.rb.md as "### HandleKey#step drops the queue dispatch returns (sprint-24 sweep quality)", moved under that heading; tasks 1 and 2 each edit tools/agent_guard.sh, which every agent's hook runs from origin's main, so they land one guard edit at a time in the order given; the user's council items A, B, D to H stay out and the debugger items stay in the feature Pool.

## Task 1: The agents' Skill tool goes through the guard

- Source: docs/queue-backlog.md, Pool item 15; the backlog entry "## The Skill tool has no hook" of docs/backlog/_claude/agents/security-reviewer.md.md, deleted with that file by the v1 removal (2573b13)
- Heading: `skill-guard`
- Where: .claude/agents/contributor.md:4 (tools, Skill among them) and :10 (the PreToolUse matcher `Bash|Edit|Write|NotebookEdit|mcp__.*`, no Skill); .claude/agents/planner.md:4 and :8 (the same); tools/agent_guard.sh:747 to :757 (the tool dispatch: Bash, the file tools, every other tool refused); .claude/skills/ (the six openspec-* skills the two agents use); tools/tools_test.sh (the guard cases); docs/workflow.md:51 (what each agent's hook runs)
- Accepted when: tools/tools_test.sh cases that fail before the fix: the contributor's and the planner's matchers hold Skill; the contributor profile of tools/agent_guard.sh admits a Skill call naming one of the openspec-* skills under .claude/skills/ and refuses any other skill name (update-config, a plugin skill), a Skill call with no skill name, and one whose name holds a path; the reviewer, runner, and merger, which hold no Skill tool, unchanged; docs/workflow.md:51 says the hook judges Skill calls; the guard's Skill case and the matchers land in one change, a Skill call refused rather than unjudged until it merges
- Entry: the whole queue line, Pool item 15 of docs/queue-backlog.md: "15. `skill-guard` (T1, Medium (6), estimated small, pushed back 11, reason: one guard edit at a time, critical a tools/agent_guard.sh)." First queued (d6b4cc6) as "`skill-guard` (T1 defect, Medium (6), estimated small): the agents' Skill tool is in no hook matcher (`tools/agent_guard.sh:1071`)."
  The backlog entry as it stood before the v1 removal deleted its file, docs/backlog/_claude/agents/security-reviewer.md.md:
  ## The Skill tool has no hook

  - Where: the tools of `.claude/agents/security-reviewer.md` (line 4), the other reviewers, and the contributor, whose hooks match only Bash, Edit, and Write. Periodic security Low (4) at 598cf1b.
  - Why it matters: an agent led astray can load any listed skill, including one that changes the configuration or runs in a subagent outside its guard.
  - Fix outline: a Skill matcher whose check admits only the skills each agent needs, with a `tools/tools_test.sh` case. Queued in `guard-lows`.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-04

## Task 2: The risky git keys include the pager keys

- Source: docs/queue-backlog.md, Pool item 10; docs/backlog/tools/agent_guard.sh.md
- Heading: "### RISKY_CONFIG omits pager keys (sprint-14 sweep security Low (3))" (both entries of that heading)
- Where: tools/rules.sh:60 (RISKY_CONFIG, `core.pager` only, no `pager.CMD`); tools/agent_guard.sh:712 (its copy) and :720 (the guard's read of .git/config); tools/gates.sh:97 (the origin gate's read); tools/tools_test.sh:944 (the case keeping the two lines equal); cited, not moved: "## RISKY_CONFIG omits command-bearing keys", once of docs/backlog/tools/rules.sh.md, moved with its submodule and trailer keys to the tools sprint (docs/sprints/sprint.20261203T225535Z.md, task 5), which leaves the pager keys to this task
- Accepted when: tools/tools_test.sh cases that fail before the fix: a .git/config setting `pager.log` and one setting `pager.diff` refused by the guard and by the origin gate of tools/gates.sh, `core.pager` still refused, and the two RISKY_CONFIG lines still equal; the change edits the two RISKY_CONFIG lines (tools/rules.sh and tools/agent_guard.sh) together, since the equality case fails when they differ, and edits no other guard line, first among the guard edits after task 1, as the queue line asks
- Entry: the whole queue line, Pool item 10 of docs/queue-backlog.md: "10. `risky-config-pager` (T1 security Low (3), estimated small, critical b tools/rules.sh): `tools/rules.sh:60`, alone, first." Earlier wording (6529678): ""### RISKY_CONFIG omits pager keys (sprint-14 sweep security Low (3))", `tools/rules.sh:60` and `agent_guard.sh` refuse `core.pager`, not `pager.CMD`; this rules.sh edit alone, first."
  The backlog entry, whole, from docs/backlog/tools/agent_guard.sh.md:
  ### RISKY_CONFIG omits pager keys (sprint-14 sweep security Low (3))

  - Location: tools/agent_guard.sh:884.
  - Why: a pager.CMD key runs a shell command whenever a git verb pages, and the guard does not refuse it.
  - Fix outline: add pager keys to RISKY_CONFIG and its copy, with a tools-test case. Queued in `lane-guards`.
  - Category: security
  - Added: 2026-11-17
  The backlog entry, whole, from docs/backlog/tools/agent_guard.sh.md:
  ### RISKY_CONFIG omits pager keys (sprint-14 sweep security Low (3))
  - Location: tools/agent_guard.sh RISKY_CONFIG, tools/rules.sh:60
  - Why: the line must change in tools/rules.sh with the guard's copy (tools/tools_test.sh requires them equal), and the brief stops a change that edits tools/rules.sh; moved to risky-config-pager (Pool 1), not fixed here.
  - Fix: add the pager keys to both lines in the one change that may edit tools/rules.sh.
  - Also: tools/rules.sh, tools/tools_test.sh
  - Category: security
  - Added: 2026-11-23

## Task 3: File operations and ex ranges, the ex-files lows

- Source: docs/queue-backlog.md, Pool item 1 (with Pool item 8, `ex-range-tidy`, which names the same ex headings); docs/backlog/carat/use_cases/files/make_path.rb.md, docs/backlog/carat/domain/ex_range.rb.md, docs/backlog/carat/domain/substitute_args.rb.md, docs/backlog/carat/domain/global_args.rb.md, docs/backlog/carat/domain/global_marks.rb.md, docs/backlog/carat/domain/register_count.rb.md, docs/backlog/carat/use_cases/ex/delete_command_handler.rb.md
- Heading: `ex-files-lows`; "### Exclusive create still follows a parent directory swapped for a link after ResolveInside (security Low (5)); merges "MakePath's create still follows a parent directory swapped for a link after ResolveInside" and "File operations check containment and act in separate calls""; "## Ex ranges resolve no arithmetic, pattern, or other mark"; "## ExRange keeps a given member no caller reads"; "## SubstituteArgs.parse tests for a leading blank it never receives"; "## SubstituteArgs repeats the ex range number reader and the letter test"; "## GlobalArgs restates the delimiter rules DelimitedPattern owns"; "## GlobalMarks#active? is used only by its test"; "## RegisterCount and SubstituteArgs each read a count"; "## RegisterCount re-encodes the writable register names"; "## :d and :s each compute a count's range"
- Where: carat/use_cases/files/make_path.rb:43 (the ResolveInside check), :47 (`@files.mkdir(target)`) and the create after it; carat/use_cases/files/resolve_inside.rb:28; carat/drivers/disk_files.rb:40 (`O_NOFOLLOW` on the last component only); carat/domain/ex_range.rb:16 (the `given` member), :45 (resolve: `%`, `.`, `$`, a number, the visual marks), :28 (MAX_NUMBER); carat/domain/substitute_args.rb:45 (the blank tests), :27 (MAX_COUNT), :83 (the count reader), :101 (digit?); carat/domain/global_args.rb:5 (the class comment); carat/domain/global_marks.rb:25 (active?); carat/domain/register_count.rb:28 (parse), :54 (parse_count), :79 (writable?); carat/use_cases/ex/delete_command_handler.rb and carat/use_cases/search/substitute_lines.rb (the two count ranges)
- Accepted when: editor_ex rows that fail before the fix: `:.,+3s/a/b/`, `:/foo/d`, `:'a,'bd`, `:.;+2d`, and a count before `:` resolved as Vim does, not answered `Not implemented: range x`; a test/drivers_disk_files.rb row planting a link at the checked parent between the check and the act (through a double, as PlantingDisk plants one at the target) refused, or, where the pinned Spinel offers no descriptor-relative call, the limit recorded in the make_path.rb class comment and the security Low left in the backlog with that reason; one capped count reader, one letter test, and one count range shared by `:d` and `:s`, the `given` member and the dead blank tests gone or read, RegisterCount.writable? built on Registers, GlobalMarks#active? used or dropped, GlobalArgs' comment pointing at DelimitedPattern; the existing ex, global, and substitute rows held
- Entry: the whole queue line, Pool item 1 of docs/queue-backlog.md: "1. `ex-files-lows` (T6 security Low (5), estimated medium, area 12, critical a carat/use_cases/files/make_path.rb): `make_path.rb:33` a parent swapped for a link after ResolveInside; `substitute_args.rb:42` dead branch and count reader; `register_count.rb:28`; 5 headings." Its full form (6529678): "Why: a raced parent link lands a create outside the tree; `:.,+3s` answers Not implemented; copies drift. Fix outline: act relative to a parent opened without following links (or record the Spinel limit); resolve the missing addresses; one count reader, letter test, and count range; dead code out. Accepted when rows for `:.,+3s`, `:/foo/d`, `:'a,'bd` fail before and the ex rows pass." The whole queue line of Pool item 8, which leaves with it: "8. `ex-range-tidy` (T6, estimated medium, area 12): `:.,+3s`, `:/foo/d`, `:'a,'bd`, ExRange's unread member, GlobalArgs, GlobalMarks#active?, :d and :s count ranges."
  The backlog entry, whole, from docs/backlog/carat/use_cases/files/make_path.rb.md:
  ### Exclusive create still follows a parent directory swapped for a link after ResolveInside (security Low (5)); merges "MakePath's create still follows a parent directory swapped for a link after ResolveInside" and "File operations check containment and act in separate calls"
  - Location: carat/use_cases/files/make_path.rb:47 and :49 (`@files.mkdir(target)`, `@files.create(target)` after `@resolve_inside.call(base, parent, target)` at :43); carat/use_cases/files/resolve_inside.rb:28 (`@files.real_path(root)` and `real_path(dir)`, a check by path); carat/use_cases/files/rename_path.rb and delete_path.rb act by path after the same check; carat/drivers/disk_files.rb:40 creates by path with `O_NOFOLLOW` on the final component only.
  - Why: in an untrusted tree a process racing the editor can swap the checked parent directory, or any directory above it inside the tree, for a link leading out between ResolveInside and the act, so the create, mkdir, rename, or delete lands outside the tree root. Not fixed in files-ex-lows: closing it needs a descriptor-relative open, which neither the pinned Spinel nor Ruby's core offers, and moving the process's working directory into the parent by path would change what every relative path of the editor names while it is away.
  - Fix: open the parent once with `O_DIRECTORY | O_NOFOLLOW` walking from the root's descriptor component by component, check it is the root or inside it from that descriptor, and act relative to it (`openat` with `O_CREAT | O_EXCL | O_NOFOLLOW`, `mkdirat`, `renameat`, `unlinkat`), behind new `FilePort` methods taking the root and the relative path; or, with `fchdir`, enter the checked parent and come back by descriptor. Needs the Spinel runtime to expose those calls; a test plants the link at the parent between the check and the act through a double, as test/drivers_disk_files.rb's PlantingDisk plants one at the target.
  - Also: carat/use_cases/files/resolve_inside.rb, carat/use_cases/files/rename_path.rb, carat/drivers/disk_files.rb, test/drivers_disk_files.rb
  - Category: security
  - Added: 2026-11-22
  The backlog entry, whole, from docs/backlog/carat/domain/ex_range.rb.md:
  ## Ex ranges resolve no arithmetic, pattern, or other mark

  - Where: `Carat::Domain::ExRange.resolve` in `carat/domain/ex_range.rb`, which reads `%`, `.`, `$`, a number, `'<`, and `'>`; `ExGrammar.range_end` already keeps `+`, `-`, `;`, and any `'x` in the range.
  - Why it matters: `:.,+3s`, `:/foo/s`, `:'a,'bs`, and a count before `:` (Vim's `.,.+N-1`) answer `Not implemented: range x`, and the visual marks are not moved by later edits, as Vim's marks are.
  - Fix outline: resolve `+N` and `-N` after an address or alone, `;` by moving the cursor line to the first address before the second, and `/pat/` and `?pat?` through `Search.find` under a budget; read `'a` to `'z` from the marks change, which also moves the visual marks with the splice.
  - Category: editor
  - Added: 2026-11-04
  The backlog entry, whole, from docs/backlog/carat/domain/ex_range.rb.md:
  ## ExRange keeps a given member no caller reads

  - Where: `ExRange` in `carat/domain/ex_range.rb:12`, whose `given` member is set on every path but read only by `test/domain_ex_range.rb`. Quality advisory at 76ad185.
  - Why it matters: a dead member costs a slot per range and suggests a behavior that does not exist.
  - Fix outline: drop `given` from `ExRange`, its map entry, and the test's columns, or use it where `buffer-global` needs to tell a default range from a given one. Queued in `substitute-structure`.
  - Also: test/domain_ex_range.rb
  - Category: editor
  - Added: 2026-11-04
  The backlog entry, whole, from docs/backlog/carat/domain/substitute_args.rb.md:
  ## SubstituteArgs.parse tests for a leading blank it never receives

  - Where: `SubstituteArgs.parse` in `carat/domain/substitute_args.rb:45`, the `first != 32 && first != 9` tests. Quality advisory at 127a14f.
  - Why it matters: `ExGrammar` strips the arguments before they reach `parse`, so the tests never decide and read as if a blank delimiter were handled.
  - Fix outline: drop the two tests, or say in the method's comment that `parse` accepts unstripped text and add a row that passes it. Queued in `substitute-structure`.
  - Category: editor
  - Added: 2026-11-04
  The backlog entry, whole, from docs/backlog/carat/domain/substitute_args.rb.md:
  ## SubstituteArgs repeats the ex range number reader and the letter test

  - Where: `carat/domain/substitute_args.rb` line 86 (`MAX_COUNT`), repeating `ExRange.line_number` (`carat/domain/ex_range.rb` line 73, `MAX_NUMBER`), and line 46, repeating `ExGrammar.letter?`. Periodic quality advisory at f31f4e8.
  - Why it matters: two copies of one limit and one test in one domain drift apart when either changes.
  - Fix outline: one capped number reader and one letter predicate in the domain, called from both. Queued in `substitute-structure`.
  - Also: carat/domain/ex_range.rb
  - Category: editor
  - Added: 2026-11-04
  The backlog entry, whole, from docs/backlog/carat/domain/global_args.rb.md:
  ## GlobalArgs restates the delimiter rules DelimitedPattern owns

  - Where: the class comment of `GlobalArgs` in `carat/domain/global_args.rb` (line 5 at 76fa78b). Quality advisory of `buffer-global`.
  - Why it matters: the comment restates the delimiter rules (any ASCII character but a letter, where the pattern ends) that `DelimitedPattern` now owns, so the prose can drift from the code as the two parsers could before.
  - Fix outline: say the pattern and the command are read by `DelimitedPattern` and drop the restated rules; `SubstituteArgs` keeps only the characters it excludes before the call. Queued in `global-tidy`.
  - Category: editor
  - Added: 2026-11-05
  The backlog entry, whole, from docs/backlog/carat/domain/global_marks.rb.md:
  ## GlobalMarks#active? is used only by its test

  - Where: `GlobalMarks#active?` in `carat/domain/global_marks.rb` (line 25 at 76fa78b), called only by `test/domain_global.rb`. Quality advisory of `buffer-global`.
  - Why it matters: dead code in the domain reads as behavior the editor relies on, and its test lines check nothing the editor does.
  - Fix outline: use it in `shift` (`return unless active?`), which also skips the work on every splice outside a global, or drop it and its test lines. Queued in `global-tidy`.
  - Also: test/domain_global.rb
  - Category: editor
  - Added: 2026-11-05
  The backlog entry, whole, from docs/backlog/carat/domain/register_count.rb.md:
  ## RegisterCount and SubstituteArgs each read a count

  - Where: `RegisterCount.parse` in `carat/domain/register_count.rb` (line 38 at 76fa78b: the digit loop, `MAX_COUNT`, `digit?`, and the blank skipping) and `SubstituteArgs.tail` and `SubstituteArgs.digit?` in `carat/domain/substitute_args.rb`. Quality advisory of `buffer-global`.
  - Why it matters: the two readers of an ex count, its cap, and the blanks around it can drift, so `:d 5` and `:s/a/b/ 5` could disagree on what Vim reads the same way.
  - Fix outline: share one domain count reader (the count, where it ended, and an error) between `RegisterCount` and `SubstituteArgs`. Queued in `global-tidy`.
  - Also: carat/domain/substitute_args.rb
  - Category: editor
  - Added: 2026-11-05
  The backlog entry, whole, from docs/backlog/carat/domain/register_count.rb.md:
  ## RegisterCount re-encodes the writable register names

  - Where: `RegisterCount.writable?` in `carat/domain/register_count.rb` (line 71 at 76fa78b). Quality advisory of `buffer-global`.
  - Why it matters: it lists again the names `Registers.valid_name?` and `Registers.read_only?` already define, so a register added there would be refused by `:d x` until this copy is updated.
  - Fix outline: return `Registers.valid_name?(c) && !Registers.read_only?(c)`; the digits are already excluded before the call. Queued in `global-tidy`.
  - Category: editor
  - Added: 2026-11-05
  The backlog entry, whole, from docs/backlog/carat/use_cases/ex/delete_command_handler.rb.md:
  ## :d and :s each compute a count's range

  - Where: `DeleteCommandHandler#call` in `carat/use_cases/ex/delete_command_handler.rb` (line 42 at 76fa78b) and `SubstituteLines#call` in `carat/use_cases/search/substitute_lines.rb` (lines 66 to 70). Quality advisory of `buffer-global`.
  - Why it matters: both turn a count into a range the same way (the first line becomes the last, the last moves count minus one lines down, clamped to the buffer's last line), so a fix to one, such as Vim's handling of a count past the end, can miss the other.
  - Fix outline: one domain helper, for example on `ExRange`'s result, that takes the range, the count, and the line count and returns the new first and last, called by both. Queued in `global-tidy`.
  - Also: carat/use_cases/search/substitute_lines.rb
  - Category: editor
  - Added: 2026-11-05

## Task 4: Pastes and the key path, the key-input lows

- Source: docs/queue-backlog.md, Pool item 7; docs/backlog/carat/adapters/key_decoder.rb.md, docs/backlog/carat/use_cases/handle_key.rb.md, docs/backlog/carat/adapters/input_controller.rb.md, docs/backlog/carat/use_cases/actions/file_handler.rb.md
- Heading: `key-input-lows`; "### A paste ended early by an end mark in its text is not defended in depth"; "### A paste can end itself early on a terminal that passes the end mark through (security Low (4))"; "### a pasted newline in insert mode goes through call(state at carat/use_cases/handle_key.rb:186 (sprint-30 sweep quality, blocking, note 5)"; "## Key handling allocates two dozen objects per key"; "## A lone prefix of a user binding waits with no time limit"; "## Resuming a pattern prompt resets the mode a second time"; "## InputController calls handle twice in pump and checks animating? twice in tick" (with "### InputController calls handle twice"); "## The leader's write-quit-all copies the ex command's"; "### HandleKey#step drops the queue dispatch returns (sprint-24 sweep quality)"; "## The input controller reaches through ShowCompletion for an arrival"; "## The hover request holders are reached through other use cases"
- Where: carat/adapters/key_decoder.rb:179 (decode_paste, an ESC [ 201 ~ inside clipboard text ends the paste); carat/use_cases/handle_key.rb:186 (a pasted newline sent through call(state, Key::CR), so the completion popup's binding takes it), :274 (step, the queue dispatch returns), :301 (a lone prefix answers :waiting in a grammar mode), :351 (resume, the mode set again); carat/adapters/input_controller.rb:100 (pump, handle called in two branches), :223 (tick), and its reads through show_completion and show_hover; carat/use_cases/actions/file_handler.rb:58 against carat/use_cases/ex/file_command_handler.rb:94 (write_quit_all twice); carat/adapters/editor_assembly.rb (the holders to inject); bench/run.sh (the allocations per key)
- Accepted when: rows that fail before the fix: an adapters_key_decoder row with an end mark mid-paste whose following bytes in the same read are flagged or dropped, not run as keys; an editor_insert row pasting x, a newline, and y with the completion popup shown breaking the line, the candidate not inserted and a user `keymap.insert <CR>` remap not applied; an editor_normal row where a lone prefix of a user binding times out after `option.timeoutlen`; then, with the editor_search, adapters_assembly, and leader rows held: one mode decision after a prompt, one handle call in pump, one WriteQuitAll use case shared by `:wqa` and leader `q w`, the completion request and the hover request injected by EditorAssembly, one contract for step's queue with its comment matching; `make bench` allocations per key lower than before, the number recorded
- Entry: the whole queue line, Pool item 7 of docs/queue-backlog.md: "7. `key-input-lows` (T6 security Low (4), estimated medium, area 5, critical a carat/adapters/key_decoder.rb): `key_decoder.rb:186`, `handle_key.rb:186`, 24 allocations per key; 11 headings." Its full form (6529678): "Fix outline: guard keys right after the end mark; a pasted newline breaks the line unmapped; fewer per-key objects; a user prefix times out; one mode decision; holders injected; one WriteQuitAll. Accepted when a decoder row with a mid-paste end mark, an editor_insert row pasting x, a newline, y with the popup shown, and an editor_normal timeout row fail before, and `make bench` allocations per key fall."
  The backlog entry, whole, from docs/backlog/carat/adapters/key_decoder.rb.md:
  ### A paste ended early by an end mark in its text is not defended in depth
  - Location: carat/adapters/key_decoder.rb decode_paste
  - Why: on a terminal that does not filter ESC [ 201 ~ out of the clipboard text, the paste ends there and the bytes after it decode as typed keys (security Low (4)); the decoder now documents the reliance and a decoder row shows it.
  - Fix: after a paste ends, flag or drop the keys read in the same feed straight after the mark, changing the "a key after the paste is a key again" and "keys before and after" rows and their scenarios.
  - Category: security
  - Added: 2026-11-23
  The backlog entry, whole, from docs/backlog/carat/adapters/key_decoder.rb.md:
  ### A paste can end itself early on a terminal that passes the end mark through (security Low (4))
  - Location: carat/adapters/key_decoder.rb:186 (decode_paste)
  - Why: If the clipboard text contains a literal ESC [ 201 ~ and the terminal does not strip it, decode_paste leaves paste mode there and decodes every byte after it as typed keys (for example Esc, then :w!, then Enter). Modern terminals filter this mark, so it only matters on terminals that do not. This change documents the reliance and adds a decoder test row showing it, which satisfies the fallback outline but does not remove the behavior.
  - Fix: As defense in depth, drop or flag keys that arrive in the same read straight after the end mark.

  none
  - Category: security
  - Added: 2026-11-23
  The backlog entry, whole, from docs/backlog/carat/use_cases/handle_key.rb.md:
  ### a pasted newline in insert mode goes through call(state at carat/use_cases/handle_key.rb:186 (sprint-30 sweep quality, blocking, note 5)

  - Location: carat/use_cases/handle_key.rb:186
  - Why: blocking quality finding of the sprint-30 whole-tree review: a pasted newline in insert mode goes through call(state, Key::CR), so it is looked up in the keymaps: with the completion popup showing, step (line 281) runs the completion layer binding (default keymap.completion <CR> completion.insert) and inserts the selected candidate instead of breaking the line, and a user keymap.insert <CR> remap applies too, against the key-input spec (a pasted code is never looked up in a keymap); no test pastes with the popup open
  - Fix: break the line through the insert.newline handler or BreakLine directly (closing the popup first) and add an editor_insert row pasting x, a newline, and y with the popup shown
  - Category: editor
  - Added: 2026-11-23
  The backlog entry, whole, from docs/backlog/carat/adapters/key_decoder.rb.md:
  ## Key handling allocates two dozen objects per key

  - Where: the key path outside rendering: the byte slices of `Carat::Adapters::KeyDecoder` in `carat/adapters/key_decoder.rb`, the `Command` the grammar builds, the `Motion` and `Position` values of `carat/domain/motions.rb`, the `Transaction` and `ChangeRecord` the dispatcher and the buffer open for every command in `carat/use_cases/dispatcher.rb` and `carat/domain/buffer.rb`, and the `KeymapMatch` of `Keymap#lookup` in `carat/domain/keymap.rb`.
  - Why it matters: after `render-core` a key takes about 14 us and rendering allocates about nine objects, so these allocations set how often Spinel collects; typing spends 3.43 percent of its time in the collector (about six collections per 10,000 typed keys, each marking a live set of 10 to 16 MB) against the 3 percent target.
  - Fix outline: decode from an offset into the pending bytes instead of slicing them, reuse one `KeymapMatch` and one `Command` per `HandleKey` (they are read before the next key), return motion targets as two integers instead of a `Position`, and open a transaction only when the command edits, creating it on the first change record; measure with `make bench` and lower the budget of `make bench-budget` to what the cursor and typing scenarios reach.
  - Also: carat/domain/motions.rb, carat/use_cases/dispatcher.rb, carat/domain/buffer.rb, carat/domain/keymap.rb
  - Category: editor
  - Added: 2026-11-01
  The backlog entry, whole, from docs/backlog/carat/use_cases/handle_key.rb.md:
  ## A lone prefix of a user binding waits with no time limit

  - Where: `HandleKey` in `carat/use_cases/handle_key.rb` (line 165 answers `:waiting` for every `:prefix` in a grammar mode), and `InputController#handle`, which sets no deadline then; `timeoutlen` (`config/default.caratrc` line 28) no longer applies there. Advisory of the periodic quality review at 66fd52b, left by `window-navigation-and-scroll`.
  - Why it matters: Neovim waits without a limit only on its built-in multi-key commands and times user mappings out, so a configuration binding such as `<leader>x` with `<leader>` alone bound to nothing never resolves on its own here.
  - Fix outline: mark the keymap trie nodes that only configuration-origin (user and project) bindings pass through, and have `HandleKey` answer `:pending` for such a prefix so `timeoutlen` applies, with a row in `test/editor_normal.rb`.
  - Also: config/default.caratrc, test/editor_normal.rb
  - Category: editor
  - Added: 2026-11-03
  The backlog entry, whole, from docs/backlog/carat/use_cases/handle_key.rb.md:
  ## Resuming a pattern prompt resets the mode a second time

  - Where: `HandleKey#resume` in `carat/use_cases/handle_key.rb` (line 215), which sets the mode to normal outside visual although `CancelCommandLine` and `ExecuteCommandLine` already restored the prompt's return mode. Quality advisory of `buffer-search` at 2b54295641e0 and again at a36858a2bc88.
  - Why it matters: two places decide the mode after the prompt, so a change to the return mode of the prompt has to be made in both or the second one overrides it.
  - Fix outline: drop the line and keep the return mode the command line restores, checked by the existing `editor_search` rows. Queued in `search-structure`.
  - Category: editor
  - Added: 2026-11-04
  The backlog entry, whole, from docs/backlog/carat/adapters/input_controller.rb.md:
  ## InputController calls handle twice in pump and checks animating? twice in tick

  - Where: `pump` in `carat/adapters/input_controller.rb` (line 62 at `start-screen`) calls `handle(state, @decoder.feed(bytes))` in two branches, and `tick` (line 96) checks `animating?`, which `due?` checks again. Quality review of `start-screen`.
  - Why it matters: the duplicated call and guard are more code to keep in step on the per-key path.
  - Fix outline: set `shown = @start_screen.showing`, dismiss, then `return handle(...) || shown`, and drop `tick`'s `animating?` guard.
  - Category: editor
  - Added: 2026-11-05
  The backlog entry, whole, from docs/backlog/carat/adapters/input_controller.rb.md:
  ### InputController calls handle twice

  - Location: carat/adapters/input_controller.rb:128 (sprint-4 sweep, quality advisory).
  - Why: the start-screen branch and the fall-through each call handle(state, @decoder.feed(bytes)).
  - Fix: dismiss the start screen if showing, then one handle call.
  - Category: editor
  - Added: 2026-11-14
  The backlog entry, whole, from docs/backlog/carat/use_cases/actions/file_handler.rb.md:
  ## The leader's write-quit-all copies the ex command's

  - Where: `write_quit_all` in `carat/use_cases/actions/file_handler.rb` (line 60 at `leader-layout`) repeats `FileCommandHandler#write_quit_all` in `carat/use_cases/ex/file_command_handler.rb` (line 85) line for line. Quality advisory of `leader-layout`.
  - Why it matters: `:wqa` and leader `q w` agree by copy rather than by construction, against `docs/architecture.md` section 5 (shared logic stays a use case the others call), so a fix to one can miss the other.
  - Fix outline: extract a `WriteQuitAll` use case over `SaveAll` and `QuitAll`, build it once in `EditorAssembly`, and inject it into both handlers.
  - Also: carat/use_cases/ex/file_command_handler.rb, docs/architecture.md
  - Category: editor
  - Added: 2026-11-05
  The backlog entry, whole, from docs/backlog/carat/use_cases/handle_key.rb.md:
  ### HandleKey#step drops the queue dispatch returns (sprint-24 sweep quality)

  - Location: `carat/use_cases/handle_key.rb:259`, `:290`
  - Why: dispatch's comment says the caller must assign the returned queue because appends on the pinned Spinel are lost, while step discards it and replay mutates in place.
  - Fix: settle one contract, timeout's path included, and make the comment match.
  - Category: editor
  - Added: 2026-11-21
  The backlog entry, whole, from docs/backlog/carat/adapters/input_controller.rb.md:
  ## The input controller reaches through ShowCompletion for an arrival

  - Where: `carat/adapters/input_controller.rb` (line 71 at 376d264), which reads `@show_completion.source.request.arrived`, three objects deep. Quality advisory in `completion-request`, reported twice.
  - Why it matters: the adapter depends on the use case's source and its request record, so a change to either breaks the controller.
  - Fix outline: inject the shared `Domain::CompletionRequest` (`completions.request` in `EditorAssembly`, checked in `test/adapters_assembly.rb`), or call the show-completion use case unconditionally, since it returns at once when nothing shows or arrived.
  - Also: test/adapters_assembly.rb
  - Category: editor
  - Added: 2026-11-07
  The backlog entry, whole, from docs/backlog/carat/adapters/input_controller.rb.md:
  ## The hover request holders are reached through other use cases

  - Where: `carat/adapters/input_controller.rb` line 81 reads the shared `HoverRequest` through `show_hover.hover`, and `carat/use_cases/handle_key.rb` line 93 through `follow_hover.hover`, at b0dd342. Periodic quality. Queued in `hover-tidy`.
  - Why it matters: the holder rule and `test/adapters_assembly.rb` never see these holders, so a second instance would pass.
  - Fix outline: pass the request from `EditorAssembly` to both, with readers checked in the assembly test.
  - Also: carat/use_cases/handle_key.rb, test/adapters_assembly.rb
  - Category: editor
  - Added: 2026-11-07

## Task 5: The OpenSpec command and the gateway's decoded paths, the lane-guard lows left

- Source: docs/queue-backlog.md, Pool item 5; docs/backlog/tools/spec_validate.sh.md
- Heading: `lane-guard-lows-c`; "## Security Lows of the periodic review at 186ddfb"; "### tools/spec_validate.sh runs the command of OPENSPEC_CMD, and path_of (security Lows of the periodic review at 186ddfb)"
- Where: tools/spec_validate.sh:20 (`openspec=${OPENSPEC_CMD:-npx -y @fission-ai/openspec@2.1.1}`, any command the environment names run as is); carat/adapters/json_rpc_language_gateway.rb:817 (path_of: NUL, bytes over 0x7F, dot segments, and bad escapes refused, a decoded control character below 0x20 kept); carat/use_cases/plugins/file_requests.rb (list_dir and read_file, the third Low of the 186ddfb entry); tools/tools_test.sh (the spec-validate cases, which set a stub OPENSPEC_CMD)
- Accepted when: the delivery first reads each Low of the 186ddfb entry at HEAD, one already fixed (the version pin at tools/spec_validate.sh:20, path_of's dot segments, a root on list_dir and read_file) closed with a row that shows it and the commit named; then rows that fail before the fix: a json_rpc_language_gateway row whose URI decodes to a path holding a control character (%01, %1B, %0A) answered as no path; a tools/tools_test.sh case where OPENSPEC_CMD is honoured only for the tools test's stub (or refused outside it), so a value set in the environment of a make run does not run in place of the pinned command, the stub cases held
- Entry: the whole queue line, Pool item 5 of docs/queue-backlog.md: "5. `lane-guard-lows-c` (T1 security Lows (3), estimated medium): `tools/spec_validate.sh:20`, gateway path_of." Its form before the v1 removal (77c4228): "`sprint-planning.js:293` recordNotes puts finding text in a Bash start's prompt; control characters pass `tools/spec_validate.sh:20` and gateway path_of (`:817`). Accepted when a tools-test case per part and a gateway row fail before." The recordNotes part went with sprint-planning.js (the user's request of 2026-11-30, "Remove all v1 things please").
  The backlog entry, whole, from docs/backlog/tools/spec_validate.sh.md:
  ## Security Lows of the periodic review at 186ddfb

  - Where: `tools/spec_validate.sh` line 17 runs the unpinned `npx -y @fission-ai/openspec@latest`, Low (5), queued in `ci-hardening`; `JsonRpcLanguageGateway#path_of` (`carat/adapters/json_rpc_language_gateway.rb` line 789) keeps `.` and `..` segments, so `VisitTarget`'s lexical inside check passes a path only `ResolveInside` refuses, Low (4), queued in `bidi-controls`; `list_dir` and `read_file` in `carat/use_cases/plugins/file_requests.rb` (lines 47 and 72) take any path with no root, Low (3), queued in `file-access-tidy`.
  - Why it matters: a compromised npm release runs with push credentials; one file gets different titles and keys; a plugin joining an unchecked name reads outside the project.
  - Fix outline: pin the version in one `OPENSPEC_VERSION` variable used by CLAUDE.md, the Makefile, and the script; return `PluginApi::Paths.normalize(out)` from `path_of` with a `..` row; take a root and require `Paths.inside?` and `ResolveInside`, with rows.
  - Merged: ### Security Lows of the periodic review at 186ddfb
  - Location: the locations listed under this heading in the backlog; the queue line of review-trust-lows names tools/run_state.sh:201 and the sprint and delivery workflows
  - Why: a security or review Low handed to review-trust-lows, whose first part fixed only the instruction-record settle; left open here.
  - Fix: queued by this heading in review-trust-lows-b (docs/queue-backlog.md Sprint 24) and now in lane-guard-lows-c (Pool), which holds `tools/spec_validate.sh:20` and the gateway's path_of since review-trust-lows-c went with workflow v1's Pool items; each part adds a tools-test case that fails before its fix.
  - Also: carat/adapters/json_rpc_language_gateway.rb, carat/use_cases/plugins/file_requests.rb, CLAUDE.md, Makefile, tools/run_state.sh, docs/queue-backlog.md
  - Category: security
  - Added: 2026-11-10
  The backlog entry, whole, from docs/backlog/tools/spec_validate.sh.md:
  ### tools/spec_validate.sh runs the command of OPENSPEC_CMD, and path_of (security Lows of the periodic review at 186ddfb)
  - Location: tools/spec_validate.sh:20, carat/adapters/json_rpc_language_gateway.rb path_of
  - Why: not fixed here; the queue entry names the two locations only, and the delivery cannot open the backlog heading that states each Low. path_of already refuses NUL, dot segments, overlong and surrogate escapes, and a path over its limit; control characters below 0x20 in a decoded path are the one open case seen.
  - Fix: read the heading's text, then refuse the case with a test per heading (a carat/ edit also runs the benchmark phase).
  - Also: carat/adapters/json_rpc_language_gateway.rb
  - Category: security
  - Added: 2026-11-23
