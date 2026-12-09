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

## Sprint tasks 2 to 10

The gateway (3.1), the general backlog (4.1), the Makefile (5.1), the architecture (6.1), HandleKey (7.1), CLAUDE.md (8.1), the keymap (9.1), the buffer list (10.1), and the benchmark runner (11.1) are each one task now. Their triage reads each file's entries against main at the delivery (the sprint file's Where lines are the lines at planning, 522f852), and the sprint's other notes bind it: the general backlog's entries tied to one file may move to that file's backlog; the CLAUDE.md theme renames the v1-records row of tools/workflow_test.sh and its case in tools/tools_test.sh; the Makefile theme updates the open note of docs/spinel-notes.md on build/carat.rbs.
