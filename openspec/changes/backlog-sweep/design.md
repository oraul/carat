# Design: sweep ten backlog files

## Approach

One test script, `tools/backlog_sweep_test.sh`, holds a group per task that has a test, run as `sh tools/backlog_sweep_test.sh GROUP` and wired as one case each into `tools/tools_test.sh`, the way the tools-backlog change did with `tools/tools_backlog_test.sh`. A task closing an entry whose text is gone names a search that finds nothing (`gone:`); a duplicate names the task whose search covers it (`dup-of:`). Each of the ten sprint tasks is a theme: theme 1 (sections 1 and 2 of tasks.md) is the codebase map; each later theme starts with one task whose test, the group `accounted-N`, fails until the tasks.md of the change names every entry heading of the sprint file's task N, and passes when the triage is written; the live fixes of that theme are added as tasks beside it, each with its own group, when the theme is applied.

## Sprint task 1: the codebase map

The architecture-and-map change (2026-12-04) rewrote docs/codebase-map.md as a table of contents: a `##` layer, a `###` group with Belongs, Stays out, Uses, and Rules lines, and a bullet per file holding the path and its class names; the section Delivered changes (docs/codebase-map.md:1702) closes it. So the entries of the map's backlog whose text was a method list, a Designs, Flow, What, Bench, or Tests line, a plugin API number, a lane share, or a v1 tool name name text that no longer exists.

The live entries, re-pointed at today's lines:

- The Delivered changes list (docs/codebase-map.md:1702 to :1746): its last numbered line is #46; the three lines after it (`pipeline-speed`, `pipeline-speed-b`, `pipeline-speed-c`) carry no number, and #47, #50, and #52 to #388 are missing, 382 merged pull requests in all, which the archive under openspec/changes/archive/ and `git log` hold. The line 7 sentence and the section's intro (:1704) say the list holds every merged change. Fix, test first (1.1): number the three lines #48, #49, and #51, and say in both places that the list ends with `definitions` and where the rest is.
- carat/domain/editor_state.rb:13 and :15: two comment lines of 201 and 198 columns inside the class comment, written when a member was added. Fix (1.2): rewrap the comment at the file's width.
- carat.rb:2 to :3 says `bin/*.rb` require only carat.rb, while bin/carat-gen-config.rb:11 and :12 require the config and the registry source directly, to build without the editor. Fix (1.3): name that exception in the comment.
- carat/domain/buffer.rb:709, `Buffer#blanks`: public (the `private` is at :914), called only at :694 and :702. Fix (1.4): move it below `private`.
- README.md:7, "You need a C compiler, make, git, and curl": `make doctor` (Makefile:239, docs/conventions.md:49) also needs `node`, which runs OpenSpec. Fix (1.5): name `node` there.

Closed without a fix: the icons entry (carat/domain/icons.rb is in Plugin records and test/domain_icons.rb with the plugin tests, by the architecture sprint's decision, docs/codebase-map.md:267 and :275); the lane share entries (tools/docs_lint.sh:35 says 0 to 3 in each lane, fixed by the tools-backlog change's header task, and tools/tools_test.sh:1146 is the docs-lint case of the bound); the entry on capture (docs/architecture.md:106 names `capture` of the process port); the entries on the findings gate, groom, and run_state (tools/gates.sh has no findings gate and tools/run_state.sh is gone, the v1 removal, 2573b13, #343).

The 73 entries and their tasks:

- The delivered-changes list stops at pull request 46: 1.1
- The map's Designs lines omit the last features: 2.1
- Icons sit in the explorer's map area: 2.2
- Map method lists lag the code: 2.3
- The map's area 8 omits the completion popup: 2.4
- The map's palette lines drift from the code: 2.5
- The map's bullets lag Messages, Options, the plugin API, and two tools: 2.6
- The map's agent_guard.sh bullet omits two helpers: 2.7
- The map's area 10 Flow names the wrong handlers: 2.8
- The map misses SymbolRequest methods and the breadcrumbs test: 2.9
- The map omits Layout and search methods other files call: 2.10
- The map names EditorState's show twice and lacks Tree readers: 2.11
- The map and architecture lag plugin API 2.4, FormatDocs, and Config: 2.12
- Map entries miss the definitions change's names: 2.13
- Docs drift found by the periodic review at 8d8832f: 2.14
- Map entries miss names of indent-guides and older changes: 2.15
- The code map is behind the code: 2.16
- The map misses the definition follow-ups, Paths names, and PluginEntry#attach: 2.17
- Docs drift found at 9a92265: 2.18
- delivery-speed quality advisory at docs/codebase-map.md:46: 2.19
- tab-keys quality advisory at docs/codebase-map.md:125: 2.20
- Docs drift found at 8b9bf6a: 2.21
- docs/codebase-map.md:170 editor_palette test description is stale: 2.22
- The map's areas 8, 13, and 15 drift from the code: 2.23
- docs/codebase-map.md:599 the corrected environment sentence reads ambiguously: 2.24
- docs/codebase-map.md:51 the tools_test.sh entry omits the Spinel warning cases: 2.25
- The BufferRequest map entry omits two targets: 2.26
- The CommandGrammar and ActionTable map bullets omit public methods: 2.27
- The map omits public methods in several areas: 2.28
- Code map entries lack the git-signs-status-a methods: 2.29
- The map and architecture lag the plugin API, ProcessPort, StatusSlots, and DisplayWidth: 2.30
- The Messages map entry lists half its messages: 2.31
- The BufferRequest and SwitchBuffer map entries drift: 2.32
- The docs give PluginApi 2.6 against the code's 2.7: 2.33
- Area 13 map entries omit LineCache#size and two StatusSlots methods: 2.34
- The map and architecture give PluginApi 2.6 against 2.8 (sprint-14 sweep quality): 2.35
- The map says check_queue allows 0 to 2 backlog sprint items (sprint-16 sweep quality): 2.36
- The map omits docs.toggle_reading (sprint-16 sweep quality): 2.37
- The code map gives the backlog lane's sprint share as 0 to 2: 2.38
- The code map's explorer flow names open_in_tab (sprint-17 review quality): 2.39
- The code map says the backlog lane's sprint holds 0 to 2 items: 2.40
- groom description overstates the refusal of a later removal of a merged heading: 2.41
- Codebase map omits the bracket pair for a folded window: 2.42
- Code map Grep line omits public class methods: 2.43
- Map drift (sprint-20 sweep quality, codebase-map.md:362): 2.44
- The matcher.rb entry lists score, span_score, key, and index_of, but (sprint-20 sweep quality, codebase-map.md:569): 2.45
- Map drift (sprint-20 sweep quality, codebase-map.md:306): 2.46
- Map drift (sprint-20 sweep quality, codebase-map.md:331): 2.47
- Map drift (sprint-20 sweep quality, codebase-map.md:336): 2.48
- Map drift (sprint-20 sweep quality, codebase-map.md:543): 2.49
- docs/codebase-map.md:232: method lists of areas 7-11 drift from the code (sprint-22 sweep quality): 2.50
- docs/codebase-map.md:509: says 65 UI groups and then the popup match (sprint-22 sweep quality): 2.51
- docs/codebase-map.md:645: the FakeProcesses method list leaves out script (carat/doubles/fake_processes.rb:54), which (sprint-22 sweep quality): 2.52
- docs/codebase-map.md:483: area 13 lists Frame's methods but omits the public (sprint-22 sweep quality): 2.53
- The area 11 map lines omit the zR and zM names (sprint-24 sweep quality): 2.54
- The area 13 flow omits the guides and whitespace marks (sprint-24 sweep quality): 2.55
- The map's gates entry omits the findings gate (sprint-24 sweep quality): 2.56
- The map's run_state entry is one 10,700-character line (sprint-24 sweep quality): 2.57
- The code map and the docs-lint header lag the code at docs/codebase-map.md:126 (sprint-28 sweep quality, notes 15, 25, 44, 45): 2.58
- the KeyDecoder entry says a CSI modifier is read at docs/codebase-map.md:148 (sprint-30 sweep quality, note 13): 2.59
- the Options entry omits slot_size, guide_code, scope_guide_code, and guide_char? at docs/codebase-map.md:102 (sprint-30 sweep quality, note 15): 2.60
- says ProbePath is the one call of FilePort#stat, but at docs/codebase-map.md:449 (sprint-30 sweep quality, note 28): 2.61
- area 13's flow says the presenter paints the buffer at docs/codebase-map.md:485 (sprint-30 sweep quality, note 37): 2.62
- the header (and docs/codebase-map.md:56) says a sprint holds 0 at tools/docs_lint.sh:23 (sprint-30 sweep quality, note 54): 2.63
- the MemoryFiles line omits its public directory? and unwritable at docs/codebase-map.md:708 (sprint-30 sweep quality, note 68): 2.64
- the AnsiTerminal line says the environment reads but HOME at docs/codebase-map.md:636 (sprint-30 sweep quality, note 76): 2.65
- the Options entry omits the public guide_code, scope_guide_code, guide_char?, and at docs/codebase-map.md:103 (sprint-32 sweep quality, note 18): 2.66
- map drift: the Buffer entry omits its public tabless?, display_name at docs/codebase-map.md:265 (sprint-32 sweep quality, note 30): 2.67
- map drift: the BufferRequest entry lists targets without :tab and at docs/codebase-map.md:392 (sprint-32 sweep quality, note 31): 2.68
- map drift: public methods other areas call are missing from at docs/codebase-map.md:367 (sprint-32 sweep quality, note 32): 2.69
- map drift: area 15 gives PluginApi VERSION 2.16, the code at docs/codebase-map.md:562 (sprint-32 sweep quality, note 63): 2.70
- duplication in the map: the Finder::Grep entry restates SafeText's whole at docs/codebase-map.md:588 (sprint-32 sweep quality, note 83): 2.71
- map drift: the EditorHarness method list omits redraw, state, buffer at docs/codebase-map.md:712 (sprint-32 sweep quality, note 85): 2.72

The entries of 14, 18, and 58 (Docs drift found by the periodic review at 8d8832f, Docs drift found at 9a92265, and The code map and the docs-lint header lag the code at docs/codebase-map.md:126) are closed in section 2 for their gone parts and fixed by 1.4 and 1.5, 1.3, and 1.2 for their live parts.

## Wording before and after

Delivered changes, line 7. Before: "The last section, Delivered changes, lists every change merged so far in order with what it left for later." After: "The last section, Delivered changes, lists the changes merged through `definitions` in order with what each left for later; the later ones are the directories of openspec/changes/archive/ and the log of main."


## Sprint task 2: the language gateway

carat/adapters/json_rpc_language_gateway.rb is 1,538 lines at this base (the entries cite 1,373 to 1,539 as of their writing), so most of the 63 entries are live, at lines that moved. Parts of entries are gone: the `result.is_a?(Hash)` guards of `initialized`, the no-op `until_sent` of test/adapters_server_completions.rb, and the missing `start` of the LanguageServicePort row of docs/architecture.md (:104) are fixed already, and `listed` sits below `private` (:309), so its entry closes in 3.20. The security guards change (#360) made `path_of` (:818) refuse a decoded byte below 0x20 or DEL, with rows in test/adapters_language_gateway.rb (:558, :559), so the entry on decoded control bytes closes in 3.19; `docs/backlog.md` is gone, so the File.basename entry closes in 3.21 (the calls at :402, :416, and :433 read a configured command and the working directory and stay).

The live entries, re-pointed at today's lines, each with the task that fixes it, test first:

- Security first. Completion resolve state (3.2): `complete` (:600) sets `ask.language` (:629) but leaves `@items` and the completion docs; `resolve` (:681), `cancel_resolve` (:707), and the answer match (:509, :511) read `@completion.language`; `forget_completion` (:585) leaves the held items after a crash; `resolve` times the request from `docs.due` (:691), which a new pick moves (:685 to :688). The root check (3.3): `inside_root?` (:1362) is lexical, `sync` resets `@root` each call (:1316), `uri_of` (:1489) joins a relative path to `cwd` without `PluginApi::Paths.absolute`, and the senders (`complete` :600, `send_hover` :883, `send_definition` :733, `send_signature` :1010, `send_symbols` :969) name a buffer the server was never sent.
- Completion (3.4, 3.5): `candidate_of` (:1164) takes `newText` without its range; `completed` (:648) ignores `isIncomplete`; the typed part is computed at :619 to :621, in carat/use_cases/completion/show_completion.rb (:74 to :77), and in carat/use_cases/completion/complete_word.rb (:47 to :49).
- Hover, signature, symbols, progress, definitions (3.6 to 3.10): `markdown_of` (:951) reads a plaintext value as markdown; the string label of `signed` (:1104 to :1109) is searched from the start of the label text; `forget_server` (:569) keeps the symbol request's asked text, and `send_symbols` (:976) reads `TabPage#winbar?` where ArrangeView sets `Window#winbar`; `progress` (:1218) clamps the percent twice and relabels the bar for any server; `defined` (:773) reads only the first LIMIT entries of an answer.
- Sync and the pure code (3.11 to 3.15): `send_change` (:1394) and `remember` (:1413) store no line ending; `utf16_offset` (:1134) and `column_of` (carat/use_cases/definitions/visit_target.rb:204) walk by lead byte, where `Domain::Utf8.utf16_length` (carat/domain/utf8.rb) already walks by character; `path_of` (:818), `escaped` (:860), `hex_value` (:871), `uri_of` (:1489), and `unreserved?` (:1507) are the file URI codec; `ranged_change` (:1428), `shared_head`, `shared_tail`, and `continuation?` are the line diff; `resolved` (:717) and `resolve` (:700) write `docs.known` and `docs.texts` from outside.
- Style (3.16, 3.17): the comment lines at :41 and :597 run past 80 columns; the comments of `waiting?` (:226), `cancel_request` (:1049), and `stop` (:255) say less or more than the code; two blank lines at :1176; `receive` (:492) reads `Json.field(value, "id")` in seven branches; `signed` (:1110 to :1112) reads each bound twice; `markdown_of` (:955, :956) reads the value twice; DOCUMENT_LIMIT (:109) repeats MarkdownText::RAW_LIMIT; the six cancel wrappers (:636, :707, :761, :910, :990, :1043) are one body; `cancel` is the bare name of the completion canceller; `position_params` (:1069) slices the line `complete` holds (:619); the hover poll's `return if ask.sent == ask.want` (:893) is dead after the in-flight block.
- The structure (3.18): one class with 13 collaborators holding five request kinds. The entries on the send, cancel, and timeout paths (the hover and definition sends are the same 23 lines, :733 and :883) are fixed by the split, each kind a collaborator over one shared session, since Spinel types a parameter once for the whole program (docs/spinel-notes.md, Signatures and inference), so one private send over the two request records cannot be written.

The 63 entries and their tasks:

- Completion text edits ignore their range: 3.4
- An incomplete completion answer is never asked again: 3.27
- The typed part before the cursor is computed twice: 3.5
- Completion-request style and docs advisories: 3.16
- The completion resolve timeout restarts with every pick: 3.22
- The gateway repeats the markdown size limit as a literal: 3.48
- Completion resolve state outlives a switch of completion language: 3.2
- A server crash during a resolve has no test: 3.23
- Plaintext hover text is read as markdown: 3.6
- The hover poll keeps a return that never fires: 3.49
- The signature gateway's forget and activeSignature paths are untested: 3.29
- K shows an older request's hover answer at the new anchor: 3.28
- A signature parameter label is marked inside the method name: 3.7
- The gateway times out requests two ways: 3.56
- A restarted server is never asked again for the same text's symbols: 3.8
- The progress segment bounds its percent twice and follows any server: 3.9
- Definition target paths keep decoded control bytes: 3.19
- File URI decoding is hand-rolled inside the language gateway: 3.13
- The definition ask copies the hover ask in the gateway: 3.57
- The definition answer loop stops before LIMIT targets are kept: 3.10
- The completion send slices the cursor-prefix line twice: 3.50
- cancel_request's comment names the running server: 3.43
- The language gateway is one 1373-line class: 3.18
- The language gateway's copies and relative URIs: 3.51
- The language gateway is one class of 1,373 lines (architecture-review M1): 3.58
- carat/adapters/json_rpc_language_gateway.rb:469 receive reads the same fields in many branches: 3.17
- carat/adapters/json_rpc_language_gateway.rb:1065 signed reads each bound twice: 3.52
- A crash then :LspStart never asks the new server for the outline: 3.30
- send_symbols decides the winbar apart from ArrangeView: 3.31
- markdown_of reads the value field twice: 3.53
- The language gateway holds a URI codec, UTF-16 walkers, and missing requires: 3.39
- The gateway repeats its request send, cancel, and start paths: 3.59
- Incremental sync misses a reload that only changes the line ending: 3.11
- UTF-16 counts by lead byte desynchronize incremental sync on invalid UTF-8: 3.12
- send_change repeats remember and the didChange envelope per sync kind: 3.32
- The incremental-sync text diff lives in the 1438-line gateway: 3.14
- The gateway repeats the UTF-8 continuation-byte test: 3.33
- The gateway's six cancel wrappers share one body: 3.54
- The gateway holds three UTF-16 walks and a URI codec (sprint-14 sweep quality): 3.34
- path_of validates UTF-8 by hand (sprint-16 sweep quality): 3.40
- The language gateway repeats send, cancel, receive, and start bodies (sprint-16 sweep quality): 3.60
- UTF-16 conversions live in three places (sprint-16 sweep quality): 3.35
- Untrusted text is cut at a byte limit without a character boundary (sprint-16 sweep quality): 3.36
- The language server gateway holds every request kind in one class (sprint-18 sweep quality): 3.61
- Duplication (sprint-20 sweep quality, json_rpc_language_gateway.rb:1116): 3.37
- Public method used only inside the class (sprint-20 sweep quality, json_rpc_language_gateway.rb:281): 3.20
- The language gateway's root check does not resolve symlinks: 3.3
- Requests for a buffer outside the working directory are sent though it was never opened: 3.24
- carat/adapters/json_rpc_language_gateway.rb:1320: sync resets @root on every call, so FilePort#cwd is (sprint-22 sweep quality): 3.25
- carat/adapters/json_rpc_language_gateway.rb:228: the waiting? comment lists completion, documentation, hover, signature, and (sprint-22 sweep quality): 3.44
- carat/adapters/json_rpc_language_gateway.rb:270: stop queues shutdown and exit, then ProcessRunner#stop sends TERM (sprint-22 sweep quality): 3.45
- Removal of the byte basename heading dropped the gateway File.basename calls: 3.21
- one adapter of 1539 lines and about 110 methods at carat/adapters/json_rpc_language_gateway.rb:1 (sprint-26 sweep quality, note 34): 3.62
- Two blank lines in a row after the completion item method at carat/adapters/json_rpc_language_gateway.rb:1175 (sprint-27 review quality, note 7): 3.46
- utf16_offset repeats VisitTarget#column_of at carat/adapters/json_rpc_language_gateway.rb:1132 (sprint-28 sweep quality, note 35): 3.38
- The gateway holds a URI codec and a line diff at carat/adapters/json_rpc_language_gateway.rb:817 (sprint-28 sweep quality, note 36): 3.42
- uri_of joins a relative buffer path to cwd without at carat/adapters/json_rpc_language_gateway.rb:1488 (sprint-30 sweep quality, note 62): 3.26
- the waiting? comment lists completion, docs, hover, signature, and at carat/adapters/json_rpc_language_gateway.rb:226 (sprint-30 sweep quality, note 65): 3.47
- path_of decodes percent-escaped UTF-8 by hand (lead size, continuation, overlong at carat/adapters/json_rpc_language_gateway.rb:838 (sprint-32 sweep quality, note 45): 3.41
- duplication: send_definition and send_hover (881) are the same 23 lines at carat/adapters/json_rpc_language_gateway.rb:733 (sprint-32 sweep quality, note 70): 3.63
- a 1536-line adapter with 13 collaborators serving the lifecycle, sync at carat/adapters/json_rpc_language_gateway.rb:142 (sprint-32 sweep quality, note 71): 3.64
- naming: the completion canceller is the bare cancel beside cancel_hover at carat/adapters/json_rpc_language_gateway.rb:636 (sprint-32 sweep quality, note 72): 3.55
- record internals written from outside: resolve and resolved (723-724) assign at carat/adapters/json_rpc_language_gateway.rb:700 (sprint-32 sweep quality, note 73): 3.15

## Sprint task 3: the general backlog

The 61 entries of docs/backlog/_general.md are the entries that name no single file. The planner moved them whole into the sprint file and removed the file, so the sprint file is the source of this triage.

Closed as gone, 54 of them: the entries on the groom, the findings files, the folded headings, the one docs/backlog.md, the run state and its records, the package, merge, and check steps, the benchmark agent, and the retros are about workflow v1 and the one backlog file, which the v1 removal (2573b13, #343) and the split of docs/backlog.md into one file per path (fa889a34, #278) removed. Each closing task names a search for the removed file that finds nothing: docs/backlog.md, tools/run_state.sh, docs/metrics.tsv, tools/pr_tag.sh, .claude/agents/benchmark.md, or .claude/agents/checker.md. The replay benchmark entry (4.10) read the per-run rows of docs/metrics.tsv; the pin bump entry names the benchmark agent's base build, and `make toolchain` builds a pin into its own PREFIX from its own SPINEL_SRC (Makefile:201); the entry on the squash body reads the last recorded review, which the run state held.

Fixed already: "Diagnostic columns are UTF-16 units": FramePresenter#utf16_index (carat/adapters/frame_presenter.rb:1383) turns the server's column into the code point it names where the underline is drawn, the one place a column is read. The finder's path entry (the security-tagged "Duplicate file finder path sanitizing entries after the fold") stands once, as the security Low line of docs/backlog/carat/plugins/finder/plugin.rb.md (:88), so its duplicates close with docs/backlog.md; the rows and the title now go through SafeText.of (carat/plugins/finder/plugin.rb:592 and :746), which that file's own backlog tracks.

Moved whole, each by a task with a test that holds the heading in its new file:

- "Spinel's slab release stalls keys on transparent huge pages" (4.2): to docs/backlog/docs/spinel-notes.md.md, the file whose open note (docs/spinel-notes.md:62) cites it; the pin is not bumped here, so the entry stays open as rechecked.
- "The diagnostics display leaves out navigation, the full text, and colors" (4.3): to docs/backlog/carat/domain/diagnostic.rb.md; the group per sign is done (docs/compatibility.md says each sign takes the group of its icon), and `]d` and `[d` and the float with the full message stand.
- "The state file is written through a link and without a lock" (4.4): to docs/backlog/carat/adapters/editor_assembly.rb.md; save_recent_files (carat/adapters/editor_assembly.rb) writes a temporary file and renames it over the state file, so the link half is fixed, and the merge with the file's current paths stands.
- "An image-viewer plugin is under discussion" (4.5): to docs/sprints/deferred.md, a proposal under discussion with the user and no defect; its question is whether the plugin is built at all.

Fixed here, test first, as the parts of "Copies in editing, substitute, and buffer-list code" that name no single file: the tabstop fallback of dispatcher.rb, repeat_last.rb, leave_insert.rb, insert_tab.rb, arrange_view.rb, and the frame presenter is Options#tab_width (4.6); the private clamp of operate.rb and repeat_last.rb is EditorState#clamp_col (4.7); the digit test of the three ex handlers has one owner, ExHandler.digits? (4.8); UndoTree#redo_seq, read only by test/domain_undo_tree.rb, goes (4.9). The other parts of that entry: `tabstop_of` of extend_visual.rb, the group append of replacement.rb, the two `shown?` asks of list_buffers.rb, and the second `beside_side_windows?` are gone from the code (one copy, one ask, no tabstop_of); `any_modified?` is the buffer list's own entry, fixed by task 10.1; the `remember` pair of global_command.rb and substitute_lines.rb and the linewise change of change_selection.rb differ in what they keep (the substitute recompiles for its case flag; the selection holds a Selection, not a Range), and stay for the sprint files that hold them (docs/sprints/sprint.20261204T215001Z.md, "Handlers repeat small helpers (sprint-18 sweep quality)", and docs/sprints/sprint.20261204T221834Z.md, "The linewise change and its cursor are written in four places").

The 61 entries and their tasks:

- Spinel's slab release stalls keys on transparent huge pages: 4.2
- The pipeline has no replay benchmark: 4.10
- Diagnostic columns are UTF-16 units: 4.64
- The diagnostics display leaves out navigation, the full text, and colors: 4.3
- An image-viewer plugin is under discussion: 4.5
- The package step adds a backlog entry that already exists: 4.11
- The blocking quality finding of the periodic review at 2f54bb5 is unmarked: 4.12
- Backlog entries are duplicated: 4.13
- Copies in editing, substitute, and buffer-list code: 4.6
- A pin bump has no way to build and bench its base at its own pin: 4.14
- Backlog duplicates found at #96: 4.15
- Three backlog findings are entered twice: 4.16
- The squash body keeps a superseded security line: 4.17
- Small tidy-ups at bd86828 still holds two duplicate clauses: 4.18
- pr-by-tag quality advisory at tools/pr_tag.sh:131: 4.19
- Findings of float-edges at its package step: 4.20
- Findings of palette-rows (quality advisories): 4.21
- Findings of top-rows: 4.22
- Findings of spinel-compile-time: 4.23
- Findings of untyped-elephant, non-blocking: 4.24
- Findings of the sprint-4 review and sweep: 4.25
- Findings of architecture-review at review: 4.26
- Findings of the sprint-5 review: 4.27
- Findings of architecture-tidy's review: 4.28
- Non-blocking findings of spinel-untyped-bump: 4.29
- Findings of spinel-warnings: 4.30
- Findings of the sprint-6 review and sweep: 4.31
- Findings of the sprint-7 review: 4.32
- Findings of the sprint-8 review and sweep: 4.33
- FloatSpec offset bound test finding is folded but unqueued: 4.34
- Backlog holds the already fixed stale insert acceptance figure entry: 4.35
- Findings append can duplicate a heading on a retried delivery: 4.36
- Three folded headings appear twice from the markdown-reading-c double append: 4.37
- Quality advisory on the markdown-reading-c double append is folded twice: 4.38
- The groom appends the benchmark-phase and groom-output entries three times: 4.39
- The groomed.md entries repeat the folded retro notes: 4.40
- Folded headings follow the previous entry with no blank line: 4.41
- Three sprint-12-records findings use level-two headings: 4.42
- A folded entry is already resolved and its Location lines are stale: 4.43
- One blocking quality round costs a third of a medium budget (merge-record-check retro 8, overrun 6): 4.44
- The folded heading after the merger entry lacks a blank line: 4.45
- A base defect a contributor names is not recorded: 4.46
- The tab-close-d findings entries drop the file's backticks and periods: 4.47
- The tab-close-d findings entries break the file's format (tab-close-d late finding): 4.48
- A tab-close-d findings entry is folded twice into the backlog: 4.49
- Two fold format entries are covered by a third: 4.50
- The guide-colors retro entries are folded twice into the backlog: 4.51
- Folded backlog entries lack the blank lines around their headings: 4.52
- Findings file holds a fixed entry and a stale duplicate: 4.53
- Closing-loop retro entries folded twice verbatim: 4.54
- Quality first-pass entries removed as fixed before their acceptance was met: 4.55
- Folded headings follow the previous entry's Fix line with no blank line: 4.56
- Folded Correction entry points at a removed findings file: 4.57
- Duplicate file finder path sanitizing entries after the fold: 4.65
- The second groom-stale-prune finding lacks a blank line and names an absolute path: 4.58
- backlog.md repeats of earlier review-trust-lows-b headings: 4.59
- sprint-24-records repeats entry names no headings: 4.60
- Backlog entries resolved by tabs-only-dot: 4.61
- Backlog entries resolved by tabs-only-dot remain listed: 4.62
- Findings file for tabs-only-dot repeats the scenario-title entry: 4.63
- The state file is written through a link and without a lock: 4.4

## Sprint task 4: the Makefile

The 43 entries of docs/backlog/Makefile.md were planned whole into the sprint file, which is the source of this triage. The Makefile on main is 539 lines (522 at planning, 522f852); the lines the entries cite are from :87 to :445 as of their writing, and today's lines are the ones below.

Gone or already fixed, four: "The OpenSpec version is spelled out in four" is three, since tools/spec_validate.sh reads OPENSPEC_PACKAGE from the Makefile and spells no version (5.41); ALLOC_BUDGET is 24, not 100 (5.42), and grep has its maximum, grep:1100, in PICKER_BUDGETS (5.43); the benchmark agent and tools/lane_facts.sh went with the v1 removal (2573b13, #343) (5.44). The parts of the multi-part entries that name v1 or a rewritten document are gone too: tools/run_state.sh, `.claude/commands/review.md`, and the guard case on `tmp/.review-quality` went with the v1 removal; the map lists a path and its class names per file, no forms and no methods (so no `sort_form`, no `Selection` methods, no public `HistoryCommandHandler.digits?`); the README has no target rows; CLAUDE.md names the Makefile for the one allowed address; carat.rb pulls `indent_guides` in through carat/adapters/frame_presenter.rb, once; the buffer bullet of CLAUDE.md is gone with its rewrite; docs/architecture.md holds no section of toolchain-clean or the analysis figure.

Fixed here, test first, each live entry by one task:

- The types signatures (5.2): TYPES_RBS is tmp/.types/carat.rbs, a hidden directory spin skips, as tmp/.spinel is; the open note of docs/spinel-notes.md says it is fixed. The entry was rechecked at 13ec4862 in the spinel-notes note (test-one failed after make types), which the move shows.
- toolchain-clean (5.4), recorded eight times: it removes SPINEL_SRC and PREFIX, the two directories the help and docs/spinel-notes.md name, and no worktree of tmp/; the seven other records close as its duplicates.
- .PHONY (5.5), recorded twice: a test reads every `## target:` help line of the Makefile and asks .PHONY for it; metrics and metrics-compare are the ones missing.
- BUILD_BINS (5.6): the patsubst of bin/*.rb, so a new bin/*.rb has its binary removed on a warning.
- The compile recipes (5.7, 5.8): one `run` mode of tools/spinel_warnings.sh (`run LABEL LOG WHAT -- COMMAND...`) streams the standard error to the terminal while it keeps the log, keeps the command's status, and checks the warnings by their summary line alone, since the lines were streamed: it closes "make build no longer streams" and "print twice" with the repeated recipe. dev_compile is the one define of the timed development compile.
- spinel-rev (5.9) prints a commit and fails on anything else; the branch path was speculative, as the entry says.
- snapshots (5.10) fails after the loop on a nonzero exit, naming the tests.
- doctor (5.11) checks make, git, and curl, the three tools CLAUDE.md's Stack names beside the compiler; node stays checked, as the README now names it for OpenSpec.
- The help and comments (5.12 to 5.15): the tools-test help names the four scripts, the docs-lint help the secrets and the queues, the header says what the targets call, the SPINEL_REF comment names spinel-header, the CI stage comment says build runs on a push to main, ONE_BIN holds the compiled test of test-one once, SCENARIO_BUDGETS is the honest name of PICKER_BUDGETS (the Makefile, its help, and the CI comment), the Variables line names every variable a target reads, and the check help says every stage.
- The checkout (5.16), the security entry: tools/spinel_checkout.sh runs the fetch and checkout with no global or system git configuration and refuses a risky key (tools/rules.sh's RISKY_CONFIG) in the checkout's own configuration, which a stage can write because the workflow shares its tmp/.spinel with the worktree of a delivery (tools/workflow.sh sets SPINEL_SRC to it). The address stays in the Makefile, the one place the no-URL rule allows it, and is passed in.
- bench-budget (5.17, 5.18): the printing-only grep line goes, since make metrics measures grep and its allocations are gated; cmdline-tab gets cmdline-tab:128, 1.6 times its recorded 79.5.

Moved whole, each by a task with a test that holds the heading in its new file:

- The three Spinel entries (5.3: f34005bf miscompiles, the destructured array, a method's argument answered) go to docs/backlog/docs/spinel-notes.md.md, where docs/spinel-notes.md cites them; a Rechecked line each names the recheck at 13ec4862 that the notes of docs/spinel-notes.md record, since the toolchain is not installed where this change is delivered.
- The analysis budget entry and the finder budget entry (5.20) go to docs/backlog/Makefile.md: the rounds test of tools/analysis_budget.sh refuses a non-number now, so that half is fixed, but the figure of ANALYSIS_MS and the file count of the finder scenario each need a measured run of the toolchain at the pin, which this delivery has not.
- The OpenSpec pin entry (5.19) goes to docs/sprints/deferred.md with its question named. Installing OpenSpec from a lockfile under tools/ puts the registry addresses of its integrity-hashed packages in a committed file, which the no-URL rule of CLAUDE.md forbids everywhere but the Makefile, and edits the contributor guard's npx allowlist, a file whose edits the user decides; the user decides whether the lockfile is allowed an exception.

The 43 entries and their tasks:

- make types leaves build/carat.rbs that a later spin build warns about: 5.2
- Spinel f34005bf miscompiles versioned entries and case constants: 5.3
- Spinel loses the types of an array destructured inside a method: 5.24
- Spinel answers a method's argument for some string returns: 5.23
- The docs of tools-test and /review lag the workflows: 5.21
- The Makefile's header, compile recipes, and docs-lint help drift: 5.13
- The .PHONY list leaves out metrics: 5.5
- toolchain-clean deletes all of tmp/ and ignores its overrides: 5.4
- Tooling copies and help gaps found by the periodic review at 2f54bb5: 5.25
- Stale places in the Makefile, CLAUDE.md, the rules script, and carat.rb: 5.26
- The analysis budget warns on every build and passes a non-numeric rounds value: 5.20
- Docs drift found at bd86828: 5.27
- The toolchain checkout's git config is unchecked: 5.16
- delivery-speed quality advisory at Makefile:398: 5.28
- The development compile is copied in three targets: 5.8
- toolchain-clean removes all of tmp: 5.29
- make help and tool headers drift from the code: 5.15
- Makefile:317 the Spinel warning recipe is repeated in every compile target: 5.7
- Makefile:248 make build no longer streams the standard error of spin build: 5.30
- Makefile:87 BUILD_BINS lists the binaries by hand: 5.6
- make snapshots ignores a crashing test: 5.10
- make types leaves build/carat.rbs that breaks every later compile: 5.22
- Spinel warnings print twice in each guarded compile target: 5.31
- The Makefile comment on the CI stages reads unclearly: 5.32
- toolchain-clean deletes every lane worktree under tmp: 5.33
- The tools-test help line omits four scripts: 5.12
- .PHONY leaves out metrics and metrics-compare (sprint-16 sweep quality): 5.34
- The grep scenario runs twice in the fast stages: 5.17
- The OpenSpec pin leaves its transitive dependencies unpinned (`pr-trust-lows` security Low (5), three passes, and quality advisory): 5.19
- Makefile:212: spinel-rev resolves a branch or tag name though SPINEL_REF (sprint-22 sweep quality): 5.9
- Makefile:440: the tools-test help lists the scripts it tests but (sprint-22 sweep quality): 5.35
- Makefile:140: the OpenSpec version 2.1.1 is spelled out in four (sprint-22 review quality): 5.41
- toolchain-clean deletes every lane worktree under tmp (sprint-24 sweep quality): 5.36
- The command-line popup's allocation budget is measured, not gated: 5.18
- toolchain-clean runs rm -rf tmp, which also deletes every at Makefile:209 (sprint-26 sweep quality, note 1): 5.37
- The lh maximum of 100 is four times its figure of 25.0: 5.42
- grep is printed by bench-budget without a maximum: 5.43
- The finder budget adds about 25 seconds to bench-budget: 5.38
- make toolchain-clean removes every kept lane worktree at Makefile:213 (sprint-28 sweep quality, note 1): 5.39
- Makefile help and names lag the targets at Makefile:445 (sprint-28 sweep quality, notes 48, 49, 50): 5.14
- A Spinel bump or Makefile build flag change skips the benchmark agent: 5.44
- toolchain-clean runs rm -rf tmp, which removes every lane worktree at Makefile:213 (sprint-32 sweep quality, note 4): 5.40
- make doctor fails without node and checks neither git nor at Makefile:228 (sprint-32 sweep quality, note 16): 5.11

## Sprint task 5: the architecture

The 30 entries of the architecture's backlog were planned whole into the sprint file, which is the source of this triage. The architecture-and-map change rewrote docs/architecture.md as 199 lines of concepts by feature, `lint-checked` and `review` rules, and no class description; the lines the entries cite (:29 to :431 of the old file) and its numbered sections no longer exist. The file is 29,831 bytes against its docs-lint budget of 30,000 in tools/docs_lint.sh, so every fix below fits in 169 bytes or pays for itself by trimming a repeat.

Gone, 25: the entries about text the rewrite removed (the OpenFile responses, the splice and the global marks, section 11's document list, the plugin API numbers, the InputController and FramePresenter bullets, the option lists, the CRuby sample plugin, the completion entities, the RequestDefinition and RequestHover sentences, the group example, the section 10 lint and diagnose lines, the (planned) markers, the one-shot runner sentence, the ex command list, the Makefile statement, and the doubled map entry and parentheticals of the docs drift entry) and the entries the rewrite fixed (the language service `start(state)`, `language.trusted_roots`, the writer thread, `capture(argv, environment)`, roadmap item 10 among the delivered items). Each closes with one search of the file that fails now (6.6 to 6.30). The UI group count of the docs drift entry reads 77 in docs/compatibility.md, the count of the ids below `SYNTAX_FIRST` in carat/domain/highlight.rb, so no document says 41, 49, or 52 any more. The budget entry (6.30) was fixed by the rewrite, and the second half of its fix, that the merge gate runs docs-lint on the pull request's head, is the step of .github/workflows/ci.yml that runs on every pull request.

Duplicates, 1: "The architecture names no float" is the same defect as the floats entry (6.31 of 6.2).

Fixed here, test first, in docs/architecture.md, each by one group of tools/backlog_sweep_test.sh that reads the file:

- Floats (6.2), recorded twice: the Entities sentence lists floats beside windows and layouts, and one rule says what a float is (a window with a placing spec, kept in its tab page's drawing order, never in the layout tree), that the frame presenter paints it last in the `FLOAT_LAYER` group layer, and that a new overlay is a float, not a new painting path. The records, group layers, and requests stay in the code map and the class headers. To fit the budget the same change drops two repeats: the Spinel rules line keeps only the `SIGINT` and `SIGTERM` trap (the Drivers section holds `STDIN.raw` and the flag-only handlers) and the shared-logic rule of Use cases keeps only the case that needs a port (Entities holds the rest).
- The one-shot path (6.3): nothing in carat/ or bin/ uses `Open3`, and `ProcessRunner#capture` runs a short command with `Process.spawn` and no shell, so the Child processes decision names the process port's `capture` for one-shot tools and `Open3` leaves the row. The lint-checked rule of Spinel rules keeps `Open3` allowed. The row's Why drops its last clause, that a thread or Ractor adapter is allowed later behind the same port, which the Concurrency section and the row's Alternatives column already say, to pay for the 20 bytes.
- The TerminalPort row (6.4): the Driver cell adds that `AnsiTerminal` asks OSC 11 at its first read for `background`, and the Test double cell that `FakeTerminal` answers unknown until a test answers, both as clauses appended to the cells the rewrite kept. The port table rule of test/lint.rb reads method names only, so it still holds. The Principles' non-goals drop their closing clause, that a Ractor adapter may come behind the async port, which the Concurrency section says, to pay for the bytes.

Moved whole, by a task whose test holds the heading in its new file:

- "Vim messages are spelled in several files" (6.5) goes to docs/backlog/carat/domain/messages.rb.md, where `Domain::Messages` lives. It is live: `KNOWN_REPEATED_MESSAGES` in test/lint.rb lists seven messages, each spelled in two to six files (E32 in 2, E33 in 2, E474 in 3, E484 in 3, E486 in 3, E488 in 6, E939 in 2; E477 has its home in `Domain::Messages` already). The fix is one constant or builder per message called from eighteen files and seven lines removed from the list, and it can be shown only by compiling and running test/lint.rb and the tests of those files, which the toolchain this change is delivered without cannot do. The entry moves with its second record and a Rechecked line that names the base, 480a6a3d. Nothing about it is architecture text: the architecture's rule that a shared constant lives in the domain stands.

The 30 entries and their tasks:

- The architecture lists only some of OpenFile's responses: 6.6
- The architecture omits the global marks from the splice: 6.7
- Section 11 names only some of the documents and no agent or CI directory: 6.8
- The architecture gives the plugin API as 2.0: 6.9
- The architecture's InputController and FramePresenter bullets omit the start screen: 6.10
- Section 7 of the architecture omits startscreen and reducedmotion: 6.11
- The roadmap asks for a CRuby sample plugin: 6.12
- The architecture names no float: 6.31
- The architecture omits the language service start, trusted roots, and the writer thread: 6.13
- Architecture section 4 names no completion domain object: 6.14
- The architecture's RequestDefinition line was reworded out of scope: 6.15
- The architecture's hover sentence reads as a wait for idle: 6.16
- Roadmap item 10 lost the changes that delivered it: 6.17
- Vim messages are spelled in several files: 6.5
- The architecture's group example names a bound prefix: 6.18
- The architecture's Options and :set lines drift: 6.19
- Architecture section 10 omits the map method-list lint rule: 6.20
- Docs drift: option list, UI group count, a doubled map entry, run-together parentheticals: 6.21
- Floats have no place in the architecture (architecture-review M4): 6.2
- docs/architecture.md:29 the Makefile statement is still contradicted by the Makefile: 6.22
- docs/architecture.md:174 the ex command list still omits registered commands: 6.23
- docs/architecture.md:180 the (planned) markers do not cite their roadmap item: 6.24
- docs/architecture.md:271 the one-shot runner is marked as future twice: 6.25
- The architecture's section 10 omits the Spinel warning gate: 6.26
- The ProcessPort row still names capture(argv): 6.27
- The architecture names no one-shot ProcessRunner path (sprint-13 quality): 6.3
- The architecture's Options entry and scope list drift from the code (sprint-18 sweep quality): 6.28
- The TerminalPort row rewords main's Driver and Test double cells: 6.4
- docs/architecture.md:331: says the plugin API is 2.9 in PluginApi::VERSION, but (sprint-22 sweep quality): 6.29
- docs/architecture.md stood over its docs-lint budget on main: 6.30

## Sprint task 6: HandleKey

The 30 entries of carat/use_cases/handle_key.rb's backlog were planned whole into the sprint file (their lines are those of 522f852, when the file had 438 lines; it has 461 at the delivery's base, 480a6a3d). The security-guards change (#360, key-input-lows) fixed the paste and queue entries it planned, the pin bump of 13ec4862 settled the queue's contract, and the hover, signature, and definition requests are all passed from EditorAssembly since 4.7 of that change.

Gone or settled, 6: the three entries of the queue dispatch returns ("HandleKey's step and complete drop the queue dispatch returns", the two sweep records of :259 and :275) because dispatch, replay, step, complete, and timeout queue in place and say so, test/editor_key_queue.rb holding it (7.21, 7.27, 7.31); the two entries of the signature request and the definition record passed beside their holders, because EditorAssembly now passes the hover, signature, definition, and completion requests alike and test/adapters_assembly.rb holds each as one instance (7.15, 7.17); and "paste drops the Outcome of InsertText", because InsertText answers only Outcome.none (7.32). Duplicates, 14: the records of the bare codes 40 and 44 (one fix, 7.7), those of the double clear_message (one fix, 7.8), the timeout row (7.10), and the queue-rule record (7.24). Fixed, 10 entries in 14 tasks, the repeated ones once each. The lines of the fixes at the delivery: carat/domain/keymap.rb:187 (bind_text), carat/use_cases/handle_key.rb:212 (paste), :241 (follow), :260 (timeout), :316 (step), :363 (resolve_broken), :404 (complete), and :500 (insert_literal, where the signature trigger is :512).

Fixed here, test first, each by its own test:

- 7.2, "A multi-key keymap.completion line loads and never fires" (carat/domain/keymap.rb:187, bind_text): a completion binding of more than one key is reported as `file:line: a completion binding takes one key` and not bound, since HandleKey asks the layer for one key; row in test/domain_keymap.rb.
- 7.3 and 7.4, "The completion layer is looked up twice per key and ShowCompletion runs twice per typed character" (carat/use_cases/handle_key.rb, step and follow): step asks the layer once and hands the match to complete; a typed character in insert mode ends in one ShowCompletion call (`@refreshed` says insert_literal already made it, so follow skips its own), which asks the documentation once; a row in test/editor_completion_docs.rb counts the asks through FixedCompletions#documented.
- 7.5, "HandleKey reaches the plugin UI through the plugins": HandleKey takes `plugin_ui:` from EditorAssembly and has a reader; test/adapters_assembly.rb holds the one instance.
- 7.6, "menu-hints quality advisory at carat/use_cases/handle_key.rb:145": HandleKey calls HideKeyHints for every key (a method call and a comparison, no allocation), so the check lives in HideKeyHints alone and HandleKey holds no key hints record.
- 7.7 and 7.8: Domain::Key names OPEN_PAREN, COMMA, and COLON, which HandleKey's signature trigger and the three listchars scans of Options use; step clears the message once.
- 7.9 and 7.10, "A broken key sequence drops a bound shorter prefix" (step's :none branch and timeout): `resolve_broken` fires the longest bound proper prefix and puts the keys after it at the front of the queue, as Vim does; rows in test/editor_leader.rb and test/editor_key_queue.rb, the second a timeout whose binding closes the completion menu, which also answers "Timeout follow-ups beyond hover have no test".
- 7.11 to 7.13, the paste entries: PasteText (carat/use_cases/paste_text.rb) puts the text of the pasted characters one read held, which HandleKey gathers and ends at the key code PASTE_END the input controller sends after the read: after the cursor as a charwise put in normal mode, one undo step per read, the cursor on the last character put; replacing the selection through ReplaceSelection (the body of PutOverSelection, split out) in a visual mode, with every register left alone; and the keys waiting are resolved first, as timeoutlen would. This changes the key-input requirement "Pasted text is inserted, never run" (the delta spec of this change).
- 7.14, "paste does nothing in replace mode, where Neovim overwrites": no key enters Mode::REPLACE (`R` is not implemented), so there is no replace mode to paste into, and the entry's second way is taken: docs/compatibility.md records it. The sprint's row for replace mode would test a state no key reaches.

The 30 entries and their tasks:

- A multi-key keymap.completion line loads and never fires: 7.2
- The completion layer is looked up twice per key and ShowCompletion runs twice per typed character: 7.3, 7.4
- The signature request is passed beside the use case that holds it: 7.15
- The signature trigger tests bare key codes: 7.16
- HandleKey takes the definition record beside its follower: 7.17
- Signature help compares bare key codes: 7.18
- HandleKey reaches the plugin UI through the plugins: 7.5
- menu-hints quality advisory at carat/use_cases/handle_key.rb:145: 7.6
- The timeout path's magic numbers and dead clear: 7.19
- A broken key sequence drops a bound shorter prefix: 7.9, 7.10
- Timeout follow-ups beyond hover have no test: 7.20
- HandleKey's step and complete drop the queue dispatch returns: 7.21
- HandleKey clears a message twice and uses bare codes: 7.22
- The signature trigger compares bare key codes (sprint-16 sweep quality): 7.23
- HandleKey's queue rule and signature triggers (sprint-18 sweep quality): 7.24
- The clear_message inside the list_message? branch is redundant (sprint-20 sweep quality, handle_key.rb:237): 7.25
- The signature trigger compares code with the bare numbers 40 and 44 (sprint-20 sweep quality, handle_key.rb:391): 7.26
- carat/use_cases/handle_key.rb:259: step (and complete at :284) drops the queue dispatch (sprint-22 sweep quality): 7.27
- carat/use_cases/handle_key.rb:237: dead code: the clear_message inside the list_message? branch is (sprint-22 sweep quality): 7.28
- carat/use_cases/handle_key.rb:391: magic numbers 40 and 44 for the signature triggers (sprint-22 sweep quality): 7.29
- HandleKey clears the message twice and compares bare key codes (sprint-24 sweep quality): 7.30
- step clears the message inside the list_message? branch and at carat/use_cases/handle_key.rb:253 (sprint-26 sweep quality, note 5): 7.8
- step and complete drop the queue dispatch returns at carat/use_cases/handle_key.rb:275 (sprint-28 sweep quality, note 3): 7.31
- Bare byte literals 40 and 44 at carat/use_cases/handle_key.rb:407 (sprint-28 sweep quality, note 4): 7.7
- Pasted text in normal and the other modes does nothing: 7.11, 7.12
- paste drops the Outcome of InsertText, which insert_literal reports at carat/use_cases/handle_key.rb:187 (sprint-30 sweep quality, note 6): 7.32
- a pasted code skips the pending keys: a typed at carat/use_cases/handle_key.rb:160 (sprint-30 sweep quality, note 7): 7.13
- paste does nothing in replace mode, where Neovim overwrites at carat/use_cases/handle_key.rb:182 (sprint-30 sweep quality, note 8): 7.14
- step clears the message twice (inside the list_message? branch at carat/use_cases/handle_key.rb:276 (sprint-30 sweep quality, note 9): 7.33
- the signature trigger compares key codes with the bare numbers at carat/use_cases/handle_key.rb:430 (sprint-32 sweep quality, note 11): 7.34

## Sprint task 7: CLAUDE.md

The 22 entries of CLAUDE.md's backlog were planned whole into the sprint file, which is the source of this triage. CLAUDE.md was rewritten in #342 (10934e9b) as 36 lines and 2,757 bytes, 1,339 bytes under its 4,096-byte docs-lint budget: Hard rules, Git, Workflow, and Commands. The file the entries cite (its lines :1 to :319, 30,534 bytes) held the stack, the coding conventions, the sprints, the planner bullets, the status line, and the start inputs, which are now in docs/conventions.md, docs/workflow.md, and docs/architecture.md, or went with the v1 removal (2573b13, #343: docs/goals.md, the closing loop, the periodic review, the run state, build/plan/CHANGE/).

Gone, 16 entries, each by one search that finds nothing at the delivery's base (480a6a3d):

- Text that left CLAUDE.md in #342: the Status line and section 12 (8.8), the concerns citation of section 5.4 (8.9), the start inputs and the rule on tasks of one domain (8.12), the Sprints bullet and its mark (8.14), the planner bullet (8.17), and the CI sentence (8.13).
- The v1 removal (#343): the periodic review (8.10), docs/backlog.md (8.11), the closing loop (8.18), the push rule and tools/run_state.sh (8.19), and the main session's rules with docs/goals.md (8.22).
- The size entries (8.7, 8.15, 8.16, 8.21): CLAUDE.md is 2,757 bytes of 4,096, so it holds 1,339 bytes of room against the 9 and 16 the entries cite, and .claude/agents/planner.md is 3,142 of 8,192. The searches test the sizes against 4,096 and 4,000 bytes, and 8,100 for the planner.

Duplicates, 3: the second record of the gate_docs check (8.20, the entry of 8.2) and the two records of the positional constructors (8.23 for the explorer tree, 8.24 for the second record of Carat::Testing, both the entry of 8.4).

Live, 5 entries in 5 tasks, each by one group of tools/backlog_sweep_test.sh that fails before its fix:

- 8.2, "The docs gate keeps two overlapping CLAUDE.md checks" (tools/gates.sh, gate_docs): the code already keeps one cause to one line (`refused` skips the process check after the stricter one), so the entry's second way is taken: the header says a make target or an agent, command, or workflow file added or removed takes no proposal escape and only a changed process file takes the stays escape. It is a comment, no code line, so tools/tools_test.sh needs no new gate case.
- 8.3, "CLAUDE.md:247: the coding conventions still say shared objects are kept (sprint-22 review quality)": the constructor rule of docs/conventions.md says a shared object is kept in a reader or, for a holder under READERLESS_DIRS (test/lint.rb), recorded in the wiring ledger, which docs/examples.md describes.
- 8.4, "Carat::Testing.new(name) takes a positional argument although CLAUDE.md lists Carat::Testing at carat/testing.rb:13 (sprint-26 sweep quality, note 54)", which holds a second record merged into it, and the two sweep records of 8.23 and 8.24: test/lint.rb checks the keyword constructor rule for the layer files and records only (carat/testing.rb is in no layer, and carat/plugins/ and carat/plugin_api.rb are skipped), so the entries' second way is taken and the rule states its exemption. Testing.new(name) has 386 call sites in the tests, and the explorer's Tree.new(root, show_hidden, ignore) is built by carat/plugins/explorer/plugin.rb and three tests; keywords there would add a rule where the plugin classes are exempt by lint's own layer test, and the entries name the document as one way.
- 8.5 and 8.6, "doctor fails without node, while CLAUDE.md Stack (line 213) at Makefile:228 (sprint-30 sweep quality, note 16)": make doctor checks make, git, curl, and node since 5.11, and the README names node since 1.5. What is left is the Stack line of docs/conventions.md, which names the C compiler, make, git, and curl, and the spinel-doctor tool that make toolchain installs and make diagnose runs: the Stack names node, the doctor loop checks spinel-doctor, and its help line and the make table name it.

The 22 entries and their tasks:

- Every agent start receives all of CLAUDE.md: 8.7
- The roadmap's progress is readable nowhere in one place: 8.8
- CLAUDE.md cites the wrong architecture section for concerns: 8.9
- The docs gate keeps two overlapping CLAUDE.md checks: 8.2
- The docs credit the periodic review with backlog edits it never makes: 8.10
- Backlog entry for the stale build/carat.rbs drifts from the entry format (docs/backlog.md:5701): 8.11
- CLAUDE.md lost a rule and misstates the start inputs to fit its budget: 8.12
- The README and CLAUDE.md still say CI runs every other stage on the pull request: 8.13
- CLAUDE.md's Sprints bullet omits the beyond-the-sprint mark: 8.14
- CLAUDE.md sits 9 bytes under its docs budget: 8.15
- CLAUDE.md and planner.md have no bytes left for review fixes: 8.16
- The CLAUDE.md planner bullet names only build/plan/CHANGE/: 8.17
- Process text of the closing loop is absent from CLAUDE.md and docs/goals.md: 8.18
- Docs drift (sprint-20 review quality, CLAUDE.md:41): 8.19
- CLAUDE.md:247: the coding conventions still say shared objects are kept (sprint-22 review quality): 8.3
- gate_docs checks CLAUDE.md twice: at :292 for a target at tools/gates.sh:292 (sprint-26 sweep quality, note 47): 8.20
- Carat::Testing.new(name) takes a positional argument although CLAUDE.md lists Carat::Testing at carat/testing.rb:13 (sprint-26 sweep quality, note 54): 8.4
- CLAUDE.md has 16 bytes of room under its docs-lint budget: 8.21
- The main session's standing rules are prose with no enforcement: 8.22
- doctor fails without node, while CLAUDE.md Stack (line 213) at Makefile:228 (sprint-30 sweep quality, note 16): 8.5, 8.6
- positional constructor initialize(root, show_hidden, ignore) though CLAUDE.md requires keyword constructors at carat/plugins/explorer/tree.rb:23 (sprint-32 sweep quality, note 37): 8.23
- drift between CLAUDE.md and lint: CLAUDE.md lists Carat::Testing among the at carat/testing.rb:13 (sprint-32 sweep quality, note 78): 8.24

## Sprint task 8: the keymap

The 21 entries of the keymap's backlog were planned whole into the sprint file, which is the source of this triage. Their Where lines cite carat/domain/keymap.rb at 522f852 (366 lines); at the delivery's base (480a6a3d) it has 392. The map was rewritten by group since, so it names `Keymap`, `CommandGrammar`, and the plugin API's `Paths` as classes with no method, and the map parts of the first entry (`leader_problem`, `no_actions`, the `CommandGrammar` methods, `absolute`) have no text left to fix. No entry is gone whole: each is live in code or a duplicate of one that is.

Live, 11 entries in 12 tasks, each test first, by a new test file of its own or one group of tools/backlog_sweep_test.sh that fails before its fix:

- 9.2, "A disabled plugin's group names stay in the keymap": the keymap records the owner with each group name (`group_owners`, beside `groups`) and `remove_owner` drops the names its owner gave, so the first of the entry's ways is taken; the row is in test/editor_key_hints.rb as the entry says. A name the configuration gave stays, and a plugin loaded before the configuration never holds a prefix the configuration named.
- 9.3, "A plugin's keymap.pick line is silently ignored": `apply` refuses a plugin's keymap.pick or keymap.reading line as "a plugin cannot set keymap.pick" (or reading), as keymap.leader is refused. The reading scope has the same defect and the same line, so it is refused too. test/domain_keymap_scopes.rb holds the rows (test/domain_keymap.rb is the command of 7.2).
- 9.4, "The pick keymap binds a line refused as an unknown action": `Keymap#add_scoped(config, scope, known)` replaces `pick_from`, `reading_from`, and `scoped_from`, and binds a scoped line only when add_checked would accept its action. The known table exists only after the action table is registered, which is after the use cases that hold the two scoped keymaps are built, so EditorAssembly builds both empty and fills them from the one `known_actions` table it passes to add_checked. test/domain_keymap_known.rb holds the rows; the existing rows of test/domain_keymap.rb and test/domain_options_config.rb build their scoped keymaps through add_scoped.
- 9.5, "A key-sequence mapping value loads unchecked", with the second record of 9.16: `bind_text` parses a value that is no action name (and not none) with the leader, returns its error as the line's problem, and stores the sequence spelled by `KeyNotation.format` with `<leader>` expanded, so HandleKey's replay, which parses with no leader, needs no change. The checks cover the plugin and the scoped lines too. test/domain_keymap_values.rb holds the rows; test/editor_leader.rb is the command of 7.9.
- 9.6, "carat/domain/keymap.rb:90: leader_problem refuses only an empty parse, so keymap.leader ab (sprint-22 sweep quality)": `Config.leader_problem` (in carat/domain/config.rb, where the entry's Config.leader_problem lives) refuses a parse of other than one key, its own message being the entry's first way; test/domain_keymap_leader.rb.
- 9.7, "Keymap#bind has no caller" (9.17 is its second record): `bind` goes, with its signature; group keymap-bind.
- 9.8, "Keymap exposes helpers and the map misses methods" (9.18 is its second record): `apply`, `bind_text`, and `holder_of` move below `private`. `bind_text` had one outside caller, the scoped lines, which 9.4 moved into the class, and `apply` checked a scoped line on a throwaway keymap by calling `bind_text` on it, which a private method refuses; `apply` now checks a scoped line with a private `scoped_problem` and nothing is bound. The one test row that read `holder_of` drops it, its conflicts and lookup assertions staying. Group keymap-private.
- 9.9, "Keymap repeats its key checks and trie walk", the parse half (9.15, 9.21, and 9.23 are records of it): one private `parse_keys(keys, leader)` returns the codes or the problem and is used by `bind_text`, `name_group`, and `scoped_problem`, and `sequence_of` is the one other place notation is parsed; group keymap-one-parse.
- 9.10, the walk half (9.14, 9.19, 9.20, and 9.22 are records of it): one private `find_node(mode, codes)` walks from the mode's root and answers the node or nil without making a root for a mode nothing is bound in, and `node_at`, `lookup`, `holder_of`, and `unbind` read the trie through it. The entry's "lookup inserts an empty root for an unbound mode" is the observable part, so test/domain_keymap_walk.rb checks the roots after a lookup, a node, and a none line.
- 9.11, "Keymap unbind descends the trie twice": unbind keeps the nodes of its descent in a trail and prunes from it, so the second walk from the root for each depth goes; it cannot be told from outside, so group keymap-unbind-once reads the method.
- 9.12, "Keymap and ControlText rely on another file's require (sprint-16 sweep quality)": keymap.rb requires key_notation and mode and control_text.rb requires utf8; group keymap-requires.
- 9.13, "Small surface and wording tidy of the sweep (sprint-14 sweep quality)": the keymap part is 9.8. display_col (public, one internal caller) moves to the frame presenter's backlog and the mis-wrapped class comment of the process runner to a file of its own (docs/backlog/carat/drivers/process_runner.rb.md, new), both as the sprint says. The entry names two more files with live parts: the class comments of window_requests.rb and file_requests.rb and the capture deadline spelled beside ProcessRunner::CAPTURE_SECONDS, which move to the backlogs of those files (file_requests.rb.md is new). Each carries a Rechecked line naming 480a6a3d; group tidy-moved. The part on format_docs.rb and markdown_text.rb is gone (9.24: FormatDocs#call takes a DocsSurface in place of a bare framed flag).

The 21 entries and their tasks:

- Keymap exposes helpers and the map misses methods: 9.8
- A disabled plugin's group names stay in the keymap: 9.2
- A plugin's keymap.pick line is silently ignored: 9.3
- The pick keymap binds a line refused as an unknown action: 9.4
- Keymap repeats its key checks and trie walk: 9.9, 9.10
- A key-sequence mapping value loads unchecked: 9.5
- Keymap#bind has no caller: 9.7
- Keymap unbind descends the trie twice: 9.11
- Keymap#holder_of repeats node_at's walk: 9.14
- Small surface and wording tidy of the sweep (sprint-14 sweep quality): 9.13, 9.24
- Keymap and ControlText rely on another file's require (sprint-16 sweep quality): 9.12
- Keymap#name_group repeats bind_text's parse (sprint-16 sweep quality): 9.15
- Bind_text accepts a key-sequence value without parsing it (sprint-20 sweep quality, keymap.rb:199): 9.16
- Keymap#bind has no caller in carat/, bin/, test/, or bench/ yet is (sprint-20 sweep quality, keymap.rb:223): 9.17
- Apply is public but only add_lines and add_checked call it, and the (sprint-20 sweep quality, keymap.rb:173): 9.18
- The walk from root (sprint-20 sweep quality, keymap.rb:246): 9.19
- carat/domain/keymap.rb:90: leader_problem refuses only an empty parse, so keymap.leader ab (sprint-22 sweep quality): 9.6
- carat/domain/keymap.rb:246: duplication: the walk of the trie by codes is (sprint-22 sweep quality): 9.20
- carat/domain/keymap.rb:318: duplication: name_group repeats bind_text (:199) parse, empty-key, and MAX_KEYS (sprint-22 sweep quality): 9.21
- holder_of repeats node_at's walk at carat/domain/keymap.rb:211 (sprint-28 sweep quality, note 5): 9.22
- name_group repeats bind_text's notation parse, empty-key, and MAX_KEYS checks (keymap.rb:165-168) at carat/domain/keymap.rb:283 (sprint-32 sweep quality, note 9): 9.23

## Sprint task 9: the buffer list

The 17 entries of the buffer list's backlog were planned whole into the sprint file, which is the source of this triage. Their Where lines cite carat/domain/buffer_list.rb at 522f852 (598 lines); at the delivery's base (480a6a3d) it has 627. No entry is gone whole: each is live in code or a duplicate of one that is; the architecture and map lines the first entries name are gone with the rewrite by group (docs/architecture.md holds no BufferList text and the map names no method), so no text of theirs is left to fix.

Live, 14 entries in 15 tasks, each test first, by a new test file of its own or one group of tools/backlog_sweep_test.sh that fails before its fix:

- 10.2, "BufferList keeps any_modified? and number_of with no production caller": both go with their signatures; the rows ask `modified_buffer.nil?` and `index_of`. Group buffer-list-dead.
- 10.3, "BufferList#first_unsaved takes a boolean flag argument": `first_unsaved` takes no argument and is QuitAll's walk. Every way Quit reaches it with has the current buffer checked or lost already (`:q` refused it, `:q!` and the written ways skip it), and the other windows of its tab page show side windows, so what the flag chose is `hidden_modified` and Quit asks that. Group buffer-list-flag.
- 10.4, "BufferList#step_from is hard to verify and exposes file_count for it": a private `file_indices` gathers the places of the file buffers once and `step_from` indexes them modulo their count from the target's place, with no sentinel walk; a target with no tab counts as standing before the next file buffer. `file_count` stays public, which the entry's own outline allows, since `tab_row?` and the tab bar count file buffers with it. Three rows added to the stepping table (from a scratch buffer, back, and wrapping). Group buffer-list-step.
- 10.5, "Closing a tab page's last window keeps its hidden slots' views" (10.17 is its second record): `close_window` releases the buffers the hidden slots of the tab page keep when it removes the page, after the shown buffer as `close_tab` does, so `:q` or `:close` on the only window of a page with a hidden sidebar leaves no scratch buffer listed and unshown. test/editor_slots_close.rb holds the rows; its `:tabclose` row is the control that passed already.
- 10.6, "BufferList's comments and hand_tab's guards predate unlisted buffers", with the comment half of "BufferList's comments call its unlisted buffers listed, and the unsaved rule has ten copies": the class comment and those of `for_path`, `with_id`, `scratch_for`, and OpenFile say buffers listed or not. The modified guard of `hand_tab` goes: both callers refuse a modified left with E37 before they walk (WalkJumps through its saved jump list, VisitTarget directly), so it can never hold, and the comment states that. A domain table holds each remaining guard, the two orders of the reorder, and a target or a left out of the list. Group buffer-list-comments.
- 10.7, "first_file and last_file are one scan written twice": both go, SwitchBuffer asks `file_at(1)` and `file_at(file_count)` in a branch each, with no ternary re-testing the target. Group buffer-list-first-last.
- 10.8, the second half of the ten-copies entry: `Buffer#unsaved?` is modified and not a scratch buffer, and every site asks it: WalkJumps, VisitTarget, Quit (twice), SaveAll, SwitchBuffer, ListBuffers (twice), WindowRequests, TabList (twice), and BufferList (twice). Delete's E89 is left, since :bd of a scratch buffer is another rule. test/domain_buffer_unsaved.rb holds the rows.
- 10.9, "BufferList decides reuse twice, and :e and :x ignore the scratch rule", the second half: `:e` and `:x` ask `unsaved?`. `:e` was refused with E37 over an edited scratch buffer under `nohidden` and `:x` tried to write it; the default `option.hidden` hid the first. test/editor_cmdline_scratch.rb holds the rows.
- 10.10, the first half: `load` and `enter` decide the reuse of the empty buffer in one private `reuses?(old, target)`. Group buffer-list-reuse.
- 10.11, "BufferList#enter duplicates the jump guard of Window#record_jump": `enter` calls `current.record_jump unless reuses?(old, target)`, the guard on the buffer's number being record_jump's. test/editor_jumps.rb is the proof it stays green. Group buffer-list-jump.
- 10.12, "lone_file_window? reads only the tab page yet lives on BufferList (sprint-13 quality)" (10.18 is the entry of the per-window evaluation): `TabPage#lone_file_window?` answers the rule; `close_windows_of` asks it once per tab page, DeleteBuffer asks the current page, and Quit asks it with the current window not a scratch window, which is what `beside_side_windows?` restated, so that method goes with BufferList's. test/domain_tab_page_lone.rb holds the rows.
- 10.13, "BufferList#withdraw saves a cursor no one reads (sprint-13 quality)": the `remember` goes, `show` and `restore` stay. Group buffer-list-withdraw.
- 10.14, "close_tab walks the tab page's slots twice" (10.19 is the entry on `drop_slot_folds` being public and its loop repeating): a private `kept_views(page)` drops the folds of each kept slot's view window and answers their buffers, and `close_tab` and `close_window` both use it, so `drop_slot_folds` and the second walk go; `TabList#drop_kept` clears slots over every tab page for one buffer and keeps its loop. Group buffer-list-slots.
- 10.15, "Carat/domain/undo_tree.rb (sprint-20 sweep quality, buffer_list.rb:382,)": of the four helpers it names, `drop_slot_folds` is 10.14's; `head_of` of UndoTree, `handler_at` of ExTable, and `scroll_folded` of Window move below `private`, a private section added to the last two, and the three test rows that read `head_of` use `redo_path`, which answers the same through the public surface; the undo-redo-seq group of 4.9, which asked for the `head_of(current)` read, asks for `redo_path(1)` now. The map names no method of them. Group buffer-list-private.
- 10.16, "A buffer opened before a working directory change resolves against a later base": a buffer carries the directory it was opened in (`Buffer#opened_in`, "" when none), OpenFile sets it from the files port's working directory, and `note_recent` resolves against it before the list's base, so a buffer shown again after the change keeps the path it had. The editor still has no `:cd`, so the row moves the files double's directory, as the entry says. test/editor_recent_base.rb.

The 17 entries and their tasks:

- BufferList keeps any_modified? and number_of with no production caller: 10.2
- BufferList#first_unsaved takes a boolean flag argument: 10.3
- BufferList#step_from is hard to verify and exposes file_count for it: 10.4
- Closing a tab page's last window keeps its hidden slots' views: 10.5
- BufferList's comments and hand_tab's guards predate unlisted buffers: 10.6
- first_file and last_file are one scan written twice: 10.7
- BufferList's comments call its unlisted buffers listed, and the unsaved rule has ten copies: 10.6, 10.8
- BufferList decides reuse twice, and :e and :x ignore the scratch rule: 10.9, 10.10
- BufferList#enter duplicates the jump guard of Window#record_jump (`jump-motions` quality advisory): 10.11
- lone_file_window? is evaluated once per window instead of once per tab page: 10.18
- lone_file_window? reads only the tab page yet lives on BufferList (sprint-13 quality): 10.12
- BufferList#withdraw saves a cursor no one reads (sprint-13 quality): 10.13
- close_tab walks the tab page's slots twice: 10.14
- Carat/domain/undo_tree.rb (sprint-20 sweep quality, buffer_list.rb:382,): 10.15
- A buffer opened before a working directory change resolves against a later base: 10.16
- close_window, when it removes a tab page with its at carat/domain/buffer_list.rb:402 (sprint-30 sweep quality, note 21): 10.17
- drop_slot_folds is public but used only inside BufferList, and at carat/domain/buffer_list.rb:416 (sprint-30 sweep quality, note 23): 10.19

## Sprint task 10: the benchmark runner

The 17 entries of the benchmark runner's backlog were planned whole into the sprint file, which is the source of this triage. Their Where lines cite bench/run.sh at 522f852 (97 lines); at the delivery's base (afcf8686) it has 97 still, with `REPORT` made by `mktemp` at line 25, before the binary check and with no trap, the default scenario list at line 88, and `--budgets` at line 72. No entry is gone but one: each of the others is live in code or a duplicate of one that is.

Gone, one: "tools-test cannot exercise bench/run.sh" (11.7). tools/tools_test.sh holds a bench/run.sh section of rows over a fake program (the budget mode, the figures of make bench-budget, the default scenarios), so the search `! grep -q -F 'bench/run.sh: ' tools/tools_test.sh` finds the rows and exits 1.

Live, five entries in five tasks, each test first by one group of tools/backlog_sweep_test.sh that fails before its fix; every group runs bench/run.sh over a fake program in a scratch directory with its own temporary directory, which tools/tools_test.sh runs as a case:

- 11.2, "The benchmark reuses one temporary report path" (the security entry, first): the report is made after the binary check and after the `--budgets` walk, which makes none, in a directory `mktemp -d` makes in the temporary directory (mode 0700), and a trap on EXIT removes the directory; a trap on HUP, INT, and TERM exits so the first runs. No scenario reuses a name left free in the temporary directory any more, since the name is in a directory no one else can write. The `rm -f` of the report after each scenario stays, so a scenario that writes no report fails on a missing file rather than reading the last one's totals. Group bench-report: the fake program records the directory of the report and its mode, and the rows check that it is not the temporary directory, that it is `drwx------`, and that a run of scenarios, a failed budget, a run of budgets, and a missing program each leave the temporary directory empty (exit 2 for the last).
- 11.3, "The bench scenario list has drifted from the scenarios": bench/keys.rb prints the names of SCENARIOS on `--list`, one a line, before it reads a count, and bench/run.sh runs those names when none is named (refusing a program that lists none with exit 2), so the usage line "every scenario when none is named" is true and no second list is kept. The default run now holds lh-winbar, n, cmdline-tab, and grep, the four it left out. The fake program of tools/tools_test.sh answers `--list`, so its default-scenario rows (float, finder, palette) read the list. Group bench-scenarios: a fake list holding a scenario no old list names (zz-new) is run in order, an empty list exits 2, a named scenario runs alone, and the files say so. Compiling `--list` needs Spinel, which the delivery has not installed; the code is the while loop of the scenario run, over the same constant, and `make bench-budget` compiles keys.rb in CI.
- 11.4, "An empty PICKER_BUDGETS passes bench-budget without checking a picker": the variable is SCENARIO_BUDGETS now. `--budgets` refuses a missing, empty, or blank list with exit 2 and "needs NAME:MAX pairs", which also settles the half of the report entry (11.15) on a missing list that dies unbound. Group bench-budgets-empty.
- 11.5, "TOOLS_RE does not match bench/run.sh, which tools-test now reads": TOOLS_RE of tools/rules.sh gains `bench/run[.]sh$` and tools/tools_test.sh spells the runner `$here/../bench/run.sh`, which its coverage row scans. The two go in one fix commit, since the row reads the rules of the working tree, so it fails on neither alone; the sprint file's note that an edit of the rules goes first and alone concerned a delivery of its own, and this one has no other file the scoped check would skip. Group bench-tools-re.
- 11.6, "the default scenario list omits lh-float, lh-winbar, n, palette at bench/run.sh:69 (sprint-26 sweep quality, note 31)": its list half is 11.3's. Its budget half (a maximum for lh-winbar and n, with a doubled figure failing) needs their allocations per key from a compiled run, which the delivery has not, so it moves whole to docs/backlog/Makefile.md as "lh-winbar and n have no allocation budget in bench-budget", with a Rechecked line, as the Makefile theme did with the finder budget. Group bench-budget-moved.

Duplicates, eleven: 11.8, 11.9, 11.10, 11.11, 11.12, and 11.13 are the list entry of 11.3 (make bench skipping four, four, and five scenarios, the sprint-20 default list, the usage of the sprint-30 note, and the blocking sprint-32 entry); 11.14, 11.15, 11.16, 11.17, and 11.18 are the report entry of 11.2 (the early exit, the file left behind, the report removed only in per_key, the mktemp before the missing binary, and the mktemp before the BIN check).

The 17 entries and their tasks:

- The benchmark reuses one temporary report path: 11.2
- The bench scenario list has drifted from the scenarios: 11.3
- make bench skips four scenarios: 11.8
- make bench without SCENARIOS skips four scenarios: 11.9
- The default scenario list, documented as every scenario when none is (sprint-20 sweep quality, run.sh:69): 11.10
- tools-test cannot exercise bench/run.sh: 11.7
- make bench leaves five scenarios unrun (sprint-24 sweep quality): 11.11
- bench/run.sh leaves its report in TMPDIR on an early exit (sprint-24 sweep quality): 11.14
- the default scenario list omits lh-float, lh-winbar, n, palette at bench/run.sh:69 (sprint-26 sweep quality, note 31): 11.6
- TOOLS_RE does not match bench/run.sh, which tools-test now reads: 11.5
- An empty PICKER_BUDGETS passes bench-budget without checking a picker: 11.4
- The benchmark's report file is left behind at bench/run.sh:24 (sprint-28 review quality note 2, sweep notes 10, 34): 11.15
- REPORT is made by mktemp at start but removed at bench/run.sh:5 (sprint-30 sweep quality, note 46): 11.16
- the usage says every scenario runs when none is at bench/run.sh:13 (sprint-30 sweep quality, note 69): 11.12
- the mktemp report file is made before the missing-binary at bench/run.sh:25 (sprint-30 sweep quality, note 70): 11.17
- blocking: the default scenario list omits lh-winbar, n, and cmdline-tab at bench/run.sh:88 (sprint-32 sweep quality, note 34): 11.13
- mktemp runs before the BIN check with no trap, so at bench/run.sh:25 (sprint-32 sweep quality, note 47): 11.18

## Review findings

Round 1.1 of the review found one advisory: the split of the gateway left a blank line before the end of the class. Task 12.1 deletes it, behind the gateway-class-end group of tools/backlog_sweep_test.sh. No spec changes.

Round 1.2 found four more. Task 12.2 (medium) makes toolchain-clean refuse a SPINEL_SRC or PREFIX that is not under the repository's tmp/ (or holds `..`), exit non-zero, and remove nothing, behind the clean-refuse group; tasks 12.3 and 12.4 correct the command table row and the benchmark paragraph of docs/conventions.md; task 12.5 rewraps one comment of carat/domain/utf8.rb to 80 columns. No spec changes.

Round 1.3 found three. Task 12.6 (low) makes the root check of carat/adapters/language_session.rb fail closed: a path that exists but whose links cannot be resolved, or a working directory that cannot, is taken as outside and asked again; a path nothing is at yet is judged by its name and asked again. Only the outside verdict is kept, in a Hash[String, bool] that bounds each lookup. A document already sent is checked again by inside_root?, which keeps no inside verdict, before a didChange or a didSave goes out; one that is no more inside is not marked seen, so the idle sweep sends its didClose. The new test is test/adapters_language_links.rb, with a delta spec of language-server. Task 12.7 (high) names the 11 scenarios in a comment of the test that holds each, the form the gate reads (a comment counts), so no snapshot changes; its test is a group that runs the scenarios gate. Task 12.8 (high), behind the readme-pins group, moves the three phrases tools/readme_rewrite_test.sh pins to the new wording of docs/conventions.md and docs/compatibility.md; the readme group's list of old text README.md must not hold (the make doctor row among it) still holds.

Round 1.4 found one advisory: the paragraph of round 1.3 named a method and a forgotten inside verdict the code does not have. Task 12.9 words it as the code works, inside_root? asking the disk again and keeping only the outside verdict, behind the design-inside-root group of tools/backlog_sweep_test.sh. No code or spec changes.

Round 1.5 found two lows. Task 12.10 makes the guard of toolchain-clean strip trailing slashes before it checks the directory, so SPINEL_SRC or PREFIX spelled tmp// is refused as tmp/ is, and a . part is refused too, behind the clean-slashes group, which runs in a scratch directory. Task 12.11 adds the missing case for the design-inside-root group to tools/tools_test.sh, and the tools-test-cases group holds every group of tools/backlog_sweep_test.sh to a case there. No spec changes.

Round 1.6 found a medium and an advisory. Task 12.12 makes the accounted-N and design-inside-root groups of tools/backlog_sweep_test.sh read the tasks.md and design.md of the change at the open path first and at its archive path, openspec/changes/archive/DATE-backlog-sweep/, after it, so make tools-test and the tdd step still pass once the change is archived; its test, the archived-paths group, runs them over an archived copy in a scratch directory. Task 12.13 makes the last check of clean-refuse pass a PREFIX of its own under tmp/ instead of the tmp/.toolchain of the checkout, which a missing guard would remove; its test, the clean-refuse-scratch group, runs clean-refuse in a scratch directory whose Makefile has no guard for .. and sees the toolchain there stay. No spec changes.
