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

## Sprint tasks 3 to 10

The general backlog (4.1), the Makefile (5.1), the architecture (6.1), HandleKey (7.1), CLAUDE.md (8.1), the keymap (9.1), the buffer list (10.1), and the benchmark runner (11.1) are each one task now. Their triage reads each file's entries against main at the delivery (the sprint file's Where lines are the lines at planning, 522f852), and the sprint's other notes bind it: the general backlog's entries tied to one file may move to that file's backlog; the CLAUDE.md theme renames the v1-records row of tools/workflow_test.sh and its case in tools/tools_test.sh; the Makefile theme updates the open note of docs/spinel-notes.md on build/carat.rbs.
