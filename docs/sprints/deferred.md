# Deferred

Sprint tasks a delivery did not finish, each with its whole entry.

## Rename and delete still follow a directory swapped for a link

- From: the review of security-guards 2026-12-04, round 1.6 (severity advisory)
- Source: the review of the security-guards change, no sprint task
- Heading: Rename and delete still follow a directory swapped for a link
- Where: `carat/use_cases/files/delete_path.rb` and `carat/use_cases/files/rename_path.rb`, which check the directory by path and then act by path, against `create_within` of `carat/drivers/disk_files.rb`, which holds the parent by its descriptor
- Accepted when: a rename and a delete act inside a parent held by its descriptor, so a directory swapped for a link between the check and the act is never followed, each with a test row that swaps the directory, or the entry records the Spinel limit that stops it
- Entry: only the create is safe against a swap between the caller's check and the act; rename and delete act by path, so an attacker with write access to the tree could swap a checked directory for a link and have the act land outside the root; the fix is rename and delete by descriptor on the port (a `renameat` and an `unlinkat` form beside `create_within`), and whether Spinel can reach those calls is not yet known.

## The sidebar head drops the branch (L11)

- From: the plan of 2026-12-05 (plan-glass-warm), the design refinement council's alignment report: a code bug outside Glass warm round 2's look sprints, set aside by the user's decisions of 2026-12-05
- Source: the design refinement council's alignment entry L11 (confirmed, code), no sprint task
- Heading: The sidebar head drops the branch (L11)
- Where: carat/adapters/frame_presenter.rb:730 (paint_headers) and :766 (paint_header), which read slots.branch, empty for the sidebar head; carat/domain/status_slots.rb (the branch the status bar shows)
- Accepted when: an adapters_frame_presenter row at 120x36 with the explorer open in a git work tree on branch main reads `proj · main` from col 1 of row 0, the branch the status bar shows as `± main`, and fails before the fix
- Entry: "explorer 120x36, row 0, col 1, width 30, rows 1. Issue: The sidebar head reads "proj" with no "· main" while the status bar shows the branch (± main). Should: design.md 5: the sidebar head reads project · branch. Fix: Feed the head the branch the status bar shows (frame_presenter paint_head reads slots.branch, which stays empty here)." Re-measure: "Head reads `proj`." The queue's Pool item 1 (`sidebar-head-tidy`) names the same head code (`frame_presenter.rb:765` repeats `slot.rb:78`, `:715` reads the branch through the status bar); whichever is planned first takes both.

## Diff lines run into the last column with no mark (L15)

- From: the plan of 2026-12-05 (plan-glass-warm), the design refinement council's alignment report: a code bug outside Glass warm round 2's look sprints, set aside by the user's decisions of 2026-12-05
- Source: the design refinement council's alignment entry L15 (refined, code), no sprint task
- Heading: Diff lines run into the last column with no mark (L15)
- Where: carat/plugins/git/file_view.rb:293 (diff_rows) and the git panel's row cut, carat/plugins/git/plugin.rb:758
- Accepted when: once the diff is a window (the next entry), an editor_git_diff row at 120x36 shows a long diff line running to the window's last column and cut clean, with no `…`, as the editor cuts code; while it is still a panel, the line is cut at cols - 3 with a dim `…` at cols - 2; either row fails before the fix
- Entry: "git-diff 120x36, row 15, col 119, width 1, rows 29. Issue: Diff lines run into col 119 (the screen edge) and are cut with no …: "cut to GREETING_LI" ends in col 119. Should: design.md 1: text never touches the screen edge; a long name ends in a dim …. Fix: Once the diff is a window (L16) it follows the code rule: lines run to the window's last column and are cut clean, no ellipsis, like the editor. While it is still a panel: cut at cols-3 with a dim ellipsis at cols-2." Re-measure: "Once the diff is a window it follows the code rule: clean cut, no `…`."

## The diff opens as a 61-cell panel instead of a split (L16)

- From: the plan of 2026-12-05 (plan-glass-warm), the design refinement council's alignment report: the code part of L16, set aside by the user's decisions of 2026-12-05; its width rule for the status panel is task 1 of docs/sprints/sprint.20261205T113103Z.md
- Source: the design refinement council's alignment entry L16 (confirmed; the diff as a split is code), no sprint task
- Heading: The diff opens as a 61-cell panel instead of a split (L16)
- Where: carat/plugins/git/plugin.rb:168 (`plugin.git.diff_width 60`) and :775 (panel_width); carat/domain/layout.rb:202 (place_slot); test/editor_git_diff.rb
- Accepted when: an editor_git_diff row at 80x24 and 120x36 opens the diff as a vertical split of the code area, not a 61-cell panel, leaving the code window its share (today at 80x24 the diff panel takes cols 19-79 and leaves 14 code columns), and fails before the fix
- Entry: "git-diff 120x36, row 1, col 59, width 61, rows 33. Issue: The git panel is 41 cells for status (cols 79-119) and 61 for the diff (cols 59-119): the diff leaves the code window 59 cells, 54 code columns. Should: One width per slot; at least 80 code columns where the terminal allows. Fix: Two parts. Look round: the status panel takes the sidebar width rule (25 at 80, 34 at 120, 37 at 160; today 41 at every size, 51 percent of an 80-column screen). Code: the diff opens as a vertical split of the code area, not a 61-cell panel (at 80x24 it leaves the code window 19 cells, 14 code columns)." Re-measure: "Worse at 80: status panel 39-79 (51%), diff panel 19-79, leaving 14 code columns. Width rule in the look round; diff as a split is code."

## Two side panels leave a code window of 3 columns (N3)

- From: the plan of 2026-12-05 (plan-glass-warm), the design refinement council's alignment report: a code bug outside Glass warm round 2's look sprints, set aside by the user's decisions of 2026-12-05
- Source: the design refinement council's alignment entry N3 (new, code), no sprint task
- Heading: Two side panels leave a code window of 3 columns (N3)
- Where: carat/domain/layout.rb:202 (place_slot); carat/plugins/explorer/plugin.rb:715 (width); carat/plugins/git/plugin.rb:775 (panel_width)
- Accepted when: an editor row at 80x24 with the explorer open that opens the git panel keeps the code window at least 46 cells (40 code columns plus the 6-cell gutter), the second panel taking the open one's slot, and fails before the fix (today explorer cols 0-30 and git panel cols 39-79 leave 8 cells, 3 code columns); at 120 both panels fit (34 + 34 leave 52 cells)
- Entry: "side-git 80x24, row 1, col 31, width 8, rows 21. Issue: Explorer (cols 0-30) and git panel (cols 39-79) open together at 80 columns leave the code window 8 cells: 3 code columns. Should: At least 80 code columns where possible, and never a code window too narrow to read. Fix: The code window keeps at least 46 cells (40 code columns plus the 6-cell gutter); a second side panel that would break that takes the open one's slot. With L12 and L16 widths: 25 + 46 at 80 leaves room for one panel only; 34 + 34 at 120 leaves 52 cells." The council's options: G19 "Code window of at least 46 cells; one panel yields: 8. The code always stays readable." over G18 "Both side panels at any width (today): 2. 3 code columns at 80."

## The diff heading draws its marker as ^A (N8)

- From: the plan of 2026-12-05 (plan-glass-warm), the design refinement council's alignment report and the Glass warm council's old item git_diff_title_control_char: a code bug outside Glass warm round 2's look sprints, set aside by the user's decisions of 2026-12-05
- Source: the design refinement council's alignment entry N8 (new, code); the Glass warm council's old item git_diff_title_control_char, no sprint task
- Heading: The diff heading draws its marker as ^A (N8)
- Where: carat/plugins/git/file_view.rb:296 (`rows << "#{DiffTokens::MARK}#{HEADING}"`); carat/plugins/git/diff_tokens.rb:25 (MARK = "\x01"); carat/adapters/float_painter.rb:481 (paint_title) and the panel titles
- Accepted when: an editor_git_diff row at 80, 120, and 160 columns draws no `^A` and no control character in the diff's rows or title, the heading on the panel's text column (col 60 at 120, not 62), the title reading `Diff <path>`, and a row that shows every float and panel title with its control characters stripped; each fails before the fix
- Entry: N8: "git-diff 120x36, row 2, cols 60-61. Issue: `^A` drawn (file_view.rb:296 prefixes `\x01`), heading pushed to col 62 (102 at 160, 20 at 80). Fix: Strip control characters from drawn rows and titles." The re-measure: "The diff marker row draws its control character as "^A" (carat/plugins/git/file_view.rb:296 prefixes DiffTokens::MARK "\x01"), pushing "diff against HEAD" two cells right to col 62 (col 102 at 160, col 20 at 80). Should: No control character on screen; text on the panel's text column. Fix: Strip control characters from every drawn row and title; keep the marker out of the drawn text (old item git_diff_title_control_char)." The Glass warm council: "git_diff_title_control_char: keep. A bug: strip control characters from every float and panel title; title it Diff <path>." and its typography fix: "title `Diff <path>`; strip control characters from titles."

## Search shows no [n/m] count (N9)

- From: the plan of 2026-12-05 (plan-glass-warm), the design refinement council's alignment report and the Glass warm council's old item search_count_missing: a code bug outside Glass warm round 2's look sprints, set aside by the user's decisions of 2026-12-05
- Source: the design refinement council's alignment entry N9 (new, code); the Glass warm council's old item search_count_missing, no sprint task
- Heading: Search shows no [n/m] count (N9)
- Where: carat/use_cases/search/find_match.rb and jump_to_match.rb (the match found, its index unknown); carat/adapters/frame_presenter.rb:1216 (paint_message, the command line's right edge); docs/design.md section 2, R4
- Accepted when: an editor row at 120x36 after `/greet` and `n` shows a dim `[3/12]` right-aligned to cols - 2 (col 118), the same edge as the pending keys, and the count follows `n` and `N`; it fails before the fix
- Entry: N9: "search 120x36, row 35, cols 108-118. Issue: No `[n/m]` at the right of the command line (R4). Fix: Dim count right-aligned to 118, the same edge as pending keys." The re-measure: "No [n/m] match count at the right of the command line after /greet and n; the right edge of the command line holds nothing. Should: design.md R4: the count at the right of the command line, dim, on the same right edge as pending keys. Fix: Dim "[3/12]" right-aligned to cols-2 (col 118), the same edge as pending keys after L7 (old item search_count_missing)." The Glass warm council: "search_count_missing: keep. A dim [n/m] at the right of the command line, as R4 promises." design.md R4: "the count `[3/12]` at the right of the command line." The queue's Pool item 6 `search-count` names the same count; whichever is planned first takes both. reading-nav's task 6 shows the count in a reading view.

## The diff keeps its plus or minus visible when a long line scrolls sideways

- From: the delivery of glass-warm-palette, task 6.2 (an idea, no finding)
- Source: the refinement council's colour-blindness F7, no sprint task
- Heading: The diff keeps its plus or minus visible when a long line scrolls sideways
- Where: carat/plugins/git/file_view.rb (diff_rows), the diff buffer's window when `nowrap` scrolls it past column 1
- Accepted when: an editor row over a diff whose added line is longer than the window, scrolled sideways, still shows its `+` or `-` in the first text column, and fails before the fix
- Entry: the prefix is the only cue of a diff row that is not a colour, and it is held in column 1 of the text (test/plugins_git_diff_prefix.rb); when a long line scrolls sideways the prefix leaves the screen with column 1, so the cue is lost until the line scrolls back.

## Task 11: Hover and completion docs draw frameless tables at the float's measure (R8, low priority)

- Source: the user's decisions of 2026-12-05; the refinement council's R8, placed in Glass warm round 2's palette sprint at low priority (no backlog entry or queue line holds it)
- Heading: `float-tables`
- Where: carat/use_cases/docs/show_hover.rb:28 (WIDTH = 80); carat/use_cases/completion/show_completion_docs.rb:33 (WIDTH = 60); carat/domain/markdown_text.rb (the float surface of reading-look's task 1, and reading-nav task 7's fit: column_widths, cell_lines, draw_plain, draw_records); test/domain_markdown_text.rb, test/adapters_hover.rb
- Accepted when: rows that fail before the fix, written first: in a hover or completion-docs float, prose wraps at min(72, inner width); a table draws frameless with the fit of reading-nav task 7 at the float's measure, all on FLOAT (header DIM 5.75:1, the rule `─` FAINT 3.13:1, `-` in ascii), records when the fit fails, no row ruler and no blank rows (floats keep "no padding rows"); code spans on RAISE_FLOAT; code blocks keep their 2-cell indent with no band; today's FG frame inside a BORDER frame and the ascii `+-|` nested in a `+-|` float are gone; this task starts once reading-nav (docs/sprints/sprint.20261204T152749Z.md) merged, and the delivery defers it otherwise; `make test-one T=test/adapters_hover.rb` passes
- Entry: the refinement council's R8: "Hover and completion docs (show_hover.rb WIDTH 80, show_completion_docs.rb WIDTH 60). Wrong: Hover prose wraps at the float's inner width (up to 76), past the reading measure. A bordered table inside a framed float draws a box inside a box: two frames in BORDER and FG around 3 rows. Fix, low priority (Glass warm round 2): Float prose at min(72, inner width). Float tables use the same frameless drawing, all on FLOAT: header DIM (5.75:1), rule FAINT (3.13:1), the same fit and records at the float's measure. Floats get no ruler and no blank rows in tables, since floats keep "no padding rows". Code spans RAISE_FLOAT. Code blocks keep their 2-cell indent with no band." Its section 4: "Popups (hover, completion docs): frameless too, with the same fit at the float's measure, all on FLOAT (header DIM 5.75:1, rule FAINT 3.13:1), code spans on RAISE_FLOAT, no ruler and no blank rows (floats keep "no padding rows"). Prose wraps at min(72, inner width). This ends today's FG frame at 11.47:1 inside a BORDER frame and the ascii `+-|` nested in a `+-|` float. Low priority."
- From: docs/sprints/sprint.20261205T113100Z.md

## The finder's preview stacked under the list below 100 columns (candidate D)

- From: the plan of 2026-12-07 (plan-preview-thirds), the user's decision on the preview council ("Go on preview B and keep the planner choice"): set aside as its own proposal, not planned now
- Source: the preview council's candidate D, its stacked layout under 100 columns, no sprint task
- Heading: The finder's preview stacked under the list below 100 columns (candidate D)
- Where: carat/plugins/finder/plugin.rb:54 (`PREVIEW_COLUMNS = 100`), :546 (`preview = cols >= PREVIEW_COLUMNS`), :573 (the preview box beside the list); carat/adapters/float_painter.rb:524-546 (paint_steps, which joins only side-by-side panes into one step block); docs/design.md:159 (Finder, "joined by ┬ and ┴"), :172 (Float inset), :173 (Placement); openspec/specs/file-finder/spec.md:121-130 (a narrower screen shows no preview) and :603-616 (one frame, keys in the list's bottom border)
- Accepted when: rows written first that fail before the fix: at 80x24 the finder's preview sits under the list in the same frame (columns 1-77, the depth step under the whole frame at 24 bits and 256 colours): the query row, ceil((h - 2)/3) list rows (rows 4-8), a `├ title ┤` rule on row 9 with the preview title at b+2 (col 3), code rows 10-18 at cols 5-75 (71 code cells over 9 rows, text at b+4), the keys in the bottom border; `+` for the joins under `option.icons ascii`; at 100 columns and wider the side-by-side frame of the preview-thirds sprint is unchanged; the joints move only on a resize, never per key; the finder's allocation budget (384) and grep's (1100) hold
- Entry: candidate D's stacked part: "Below 100 columns the preview sits under the list in the same frame. At 80x24: list rows 4-8, a ├ title ┤ rule on row 9, code rows 10-18 at cols 5-75." Its rule texts: Finder: "joined by ┬ and ┴ beside the list, or by ├ and ┤ under it below 100 columns"; Placement: "below 100 columns the finder's preview sits under the list: query row, ceil((h - 2)/3) list rows, the rule, then the preview (80x24: list rows 4-8, rule 9, code rows 10-18, cols 5-75)"; Float inset: "below 100 columns the preview title sits on the rule at b+2 and its text at b+4". It bends the Finder note and the depth-step painter, which today only joins side-by-side panes. Measured on the mock: 71 code cells over 9 rows at 80x24, 3 of 9 matcher.rb rows cut, where today and after preview-thirds there is no preview at 80. Both judges deferred it: "It works, but it is a new frame shape"; nine rows is a peek and the list drops to 5 rows, and 80 had no preview before or after look two, so there is no regression to fix; a reasonable later change on its own.

## An image-viewer plugin is under discussion

- From: the backlog-sweep delivery, task 3 of docs/sprints/sprint.20261204T002453Z.md: an entry that records an open question, not a defect
- Source: the general backlog of docs/sprints/sprint.20261204T002453Z.md, task 3, the entry "An image-viewer plugin is under discussion" (added 2026-11-09)
- Heading: An image-viewer plugin is under discussion
- Where: none yet; a proposal under discussion with the user, so no file
- Question: whether the image-viewer plugin is built at all, and if so with which formats and which terminal protocols
- Accepted when: the user approves or drops the plugin; once approved it is a sprint task of its own, sized from the plugin deliveries, with rows that fail before it
- Entry: "Where: none yet; a proposal under discussion with the user, moved out of the old queue when the queue reached its budget, and parked, not scheduled, at queue-handoff. Why it matters: five formats, block characters from its own decoder, kitty and iTerm2 where available, bounded parsing, a size cap, only base64 or cells sent. GNOME Terminal shows neither protocol, so it needs the plugin's own PNG decoder. Fix outline: queue it as a T5 item when the user approves, sized from the plugin rows of the old per-run metrics. Category: pipeline. Added: 2026-11-09."

## The OpenSpec pin leaves its transitive dependencies unpinned (`pr-trust-lows` security Low (5), three passes, and quality advisory)

- From: the backlog-sweep delivery, task 4 of docs/sprints/sprint.20261204T002453Z.md: a security entry whose fix the rules of CLAUDE.md and the guard bear on
- Source: the Makefile backlog of docs/sprints/sprint.20261204T002453Z.md, task 4, the entry "The OpenSpec pin leaves its transitive dependencies unpinned (`pr-trust-lows` security Low (5), three passes, and quality advisory)" (added 2026-11-20)
- Heading: The OpenSpec pin leaves its transitive dependencies unpinned (`pr-trust-lows` security Low (5), three passes, and quality advisory)
- Where: Makefile:179 and :180 (OPENSPEC_PACKAGE, OPENSPEC), tools/spec_validate.sh, tools/agent_guard.sh:902, CLAUDE.md:31
- Question: how the OpenSpec dependencies are pinned: the entry's fix commits a package.json and a package-lock.json under tools/ and runs the installed binary, but a lockfile with integrity hashes holds the registry address of each package, which the no-URL rule of CLAUDE.md forbids everywhere but the Makefile, and the change edits the npx allowlist of tools/agent_guard.sh, a file whose edits the user decides; the user decides whether the lockfile is allowed an exception, or another pin (a vendored copy, a checksum of the installed tree) is wanted
- Accepted when: the user answers; the answer becomes a sprint task with rows that fail before it, security first, and the tools test that keeps the Makefile, the guard, and CLAUDE.md on one pin is kept over the new form
- Entry: "- Location: Makefile:139 and :140 (`OPENSPEC_PACKAGE`), tools/spec_validate.sh:18, tools/agent_guard.sh:902; the design's residual-risk sentence (archived design.md:11, tasks.md:22). - Why: pinning `@fission-ai/openspec@2.1.1` fixes only the top-level package; with no lockfile, npx resolves the package's dependency ranges afresh on a cold cache, so a hijacked dependency of OpenSpec could still run code in the contributor or checker session that holds the push credentials. Reported at d388c4a, again at ee4ce6c (which added CLAUDE.md as a fourth place the pin must match, no lockfile), and at d005798 (which only reworded the design to say the risk is recorded for a later change); this entry is that record. - Fix: commit a package.json and a package-lock.json with integrity hashes for OpenSpec under tools/, install it with `npm ci --ignore-scripts`, and run the installed binary instead of npx in the Makefile, tools/spec_validate.sh, the guard's allowlist, and CLAUDE.md's OpenSpec line, keeping the tools-test pin comparison over the new form. - Also: tools/spec_validate.sh, tools/agent_guard.sh, CLAUDE.md - Category: security - Added: 2026-11-20"

## Accept a settled title that carries its finding

- From: finder-wide's delivery, 2026-12-11 (approved for this list by the user on 2026-12-11, recorded by the plan plan-compile-bottlenecks)
- Source: finder-wide's delivery, the settled check of review round 2.1, no sprint task
- Heading: Accept a settled title that carries its finding
- Where: .claude/workflows/deliver.js:309 to :322 (SETTLED_AWK and its comment), :369 (the runner's settled call); tools/workflow_test.sh:458 to :466 (the settled scenarios and their titles)
- Accepted when: a workflow test scenario in which the reviewer reports a settled finding under the whole task text, "<task title> (finding: <finding title>)", and tasks.md holds the ticked [review] task with that title and that finding, passes the settled check (no `missing` line) and fails before the fix; the existing settled scenarios (generic, one, part, case, mid, gh, long, bare, decided, args, gone) keep their verdicts, so a title matching neither half, a part of a title, or a gone proof still reads as missing
- Entry: the settled check (SETTLED_AWK in .claude/workflows/deliver.js) stopped finder-wide's run when review 2.1 settled a finding under the whole task text, "<task title> (finding: <finding title>)"; it should also accept that form by matching either half, test first, and stay as strict as now otherwise.

## Let --strict-rbs report its errors and finish the compile

- From: the delivery of rbs-foundations, task 3 (rbs-scoped-guard) of `docs/sprints/sprint.20261211T110410Z.md`
- Source: the sprint file's rule that what needs Spinel itself to change goes with its figures to this file, no sprint task
- Heading: Let --strict-rbs report its errors and finish the compile
- Where: Spinel's `--strict-rbs` (`src/analyze_rbs.c`, the checks that set `seed_bad`, which refuses the compile after the analysis) at d6d4a5f0 and at 5d4a2888; carat's `tools/spinel_warnings.sh` (the second compile of `run` mode and of the wrapper) and `RBS_FLAGS` in the Makefile
- Accepted when: Spinel has a mode of `--strict-rbs` that prints each error with its `FILE:LINE:` and still writes the compile's output, with a status carat can tell from a failed compile (or a flag that does not refuse), so the guard compiles once while errors remain outside its scope; `tools/spinel_warnings.sh` then drops its second compile, and a row of `tools/rbs_guard_test.sh` shows one compile for errors outside the scope
- Entry: at both pins one `--strict-rbs` error anywhere refuses the whole compile, so the guard of carat, which fails only on the errors located in its scope, compiles again without the flag; measured with `-c -O 0` on 2026-12-11, a guarded compile takes the refused compile and the second: 73 s for one test (34 s and 39 s) and 247 s for the runner (115 s and 132 s) at d6d4a5f0, 190 s (88 s and 102 s) and 1,166 s (550 s and 616 s) at 5d4a2888, about twice the plain compile, while 5 to 20 errors remain (7 for `bin/carat.rb` and 20 for the runner at d6d4a5f0); the figures are in the section "The scoped guard" of the design of the change rbs-foundations

## The slots Spinel makes and the callers that start the rest in the test helpers

- From: the delivery of rbs-foundations, task 5 (rbs-test-helpers) of `docs/sprints/sprint.20261211T110410Z.md`, the user's answer of 2026-12-11 (exclude the slots Spinel makes; a slot an untyped caller elsewhere starts belongs to the sprint that owns the caller)
- Source: the sprint file's rule that what needs Spinel itself to change goes with its figures to this file, and the user's answer above, no sprint task
- Heading: The slots Spinel makes and the callers that start the rest in the test helpers
- Where: `carat/testing.rb`, `carat/test_support.rb`, and `carat/doubles/`, whose slots the guard (`tools/spinel_warnings.sh`, `classify`) leaves out of its count by the rule that names them; the callers `carat/use_cases/plugins/program_read.rb`, `carat/use_cases/plugins/program_job.rb`, `carat/use_cases/plugins/git_requests.rb`, `carat/adapters/editor_assembly.rb`, and `carat/adapters/input_controller.rb`
- Accepted when: compile-root-cause finds out which of the slots Spinel makes (the splat parameters `__condr` and `__condk` it adds to a method, and the returns of the methods it versions, a synthesized node with no source) a change of Spinel or of the shape of a carat method removes, and rbs-tests, rbs-use-cases, and rbs-adapters, each for the callers it owns, type the values that start the rest, so the helpers' own slots of a signature that says untyped can be lowered with `UNTYPED_REASONS`
- Entry: after the typing no widened slot that carat's code controls starts in the test helpers, for the runner and for every program measured (the table's last column of the design, 0), and no `--strict-rbs` error is located there. What is left is of three kinds, counted at d6d4a5f0 on 2026-12-11 for each root below. Made by Spinel, left out of the guard's count by its rule: the splat parameters `__condr` and `__condk` (88 in the runner, 84 or 86 in a test program, one pair per method of a double or of the harness), the parameters of a versioned entry that no call binds, the returns Spinel synthesizes for the methods it versions (the override returns of the doubles, `now`, `read`, `write`, `tick`, `cancel`, among them), and `ManualAsync#running`, whose array of `RunningTask` objects has no typed form. The return pin of an override is applied only when every definition of its family declares it, so a double's return can be pinned only in the commit that pins its port and its driver (rbs-use-cases for `carat/ports/`, rbs-adapters for `carat/drivers/`); the doubles end every void method in nil so their returns agree already. Declared untyped, counted apart by the guard and held by lint with their reasons: `assert_equal` (expected, actual), `assert_true` (value), the rows of `Testing#table` and `cases` and the returns of their readers, the `plugins` of `EditorHarness#initialize` and `with_plugins` (an array of plugin objects), and the mixed rows `EditorHarness#windows` returns; every test hands them mixed values, so rbs-tests converts the values its tables hold before the call, as docs/spinel-notes.md says, and lowers the count. Started by a caller elsewhere, a `__cond0` parameter of a double that a layer's call hands an untyped value: `read_within` and `end_capture` (caller `carat/use_cases/plugins/program_read.rb`), `job_status` and `end_job` (`carat/use_cases/plugins/program_job.rb`, the `begin_job` of the process port, whose return is untyped until its family declares it), `submit` (`carat/use_cases/plugins/git_requests.rb`), `cancel` (`carat/adapters/editor_assembly.rb`, with the `--strict-rbs` error at its line 685 that names the declaration at `carat/doubles/manual_async.rb` line 57 and `test/editor_finder_grep_cancel.rb` line 58, 2 lines of the runner's 20), and `read_key` (`carat/adapters/input_controller.rb`, the untyped timeout of `@tasks.tick`): 7 in the runner and 6 in a test program, each counted where it starts, which is a file of rbs-use-cases or rbs-adapters. At 5d4a2888 the same counts before the typing are in the design of rbs-foundations (the bump is held until every RBS sprint has merged, so they were not taken again after it).

| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |
| --- | --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 0 (0, 0) | 0 | 0 |
| d6d4a5f0 | test/runner/run_all.rb | 150 (88, 62) | 11 | 7 |
| d6d4a5f0 | test/domain_buffer.rb | 2 (0, 2) | 7 | 0 |
| d6d4a5f0 | test/editor_motions.rb | 145 (84, 61) | 10 | 6 |
| d6d4a5f0 | test/ports_async.rb | 145 (84, 61) | 10 | 6 |
| d6d4a5f0 | test/use_cases_actions.rb | 145 (84, 61) | 10 | 6 |
| d6d4a5f0 | test/adapters_hover.rb | 145 (84, 61) | 10 | 6 |
| d6d4a5f0 | test/drivers_disk_files.rb | 147 (86, 61) | 10 | 6 |
| d6d4a5f0 | test/plugins_explorer.rb | 145 (84, 61) | 10 | 6 |

## The slots Spinel makes and the callers that start the rest in the adapters and the drivers

- From: the delivery of rbs-adapters, task 1 (rbs-adapters-unwidened) of `docs/sprints/sprint.20261211T110414Z.md`, the user's answer of 2026-12-11 (exclude the slots Spinel makes; a slot an untyped caller elsewhere starts belongs to the sprint that owns the caller)
- Source: the sprint file's rule that what needs Spinel itself to change goes with its figures to this file, and the user's answer above, no sprint task
- Heading: The slots Spinel makes and the callers that start the rest in the adapters and the drivers
- Where: `carat/adapters/` and `carat/drivers/`, whose slots the guard (`tools/spinel_warnings.sh`, `classify`) leaves out of its count by the rule that names them; the callers `carat/use_cases/plugins/program_read.rb`, `carat/use_cases/plugins/program_job.rb`, `carat/use_cases/plugins/git_requests.rb`, and `carat/domain/completion_docs.rb`, which start the slots counted last, and `carat/ports/async_port.rb`, `carat/ports/file_port.rb`, and `carat/ports/terminal_port.rb`, whose families declare no return for `tick`, `running`, `home`, and `read_key`
- Accepted when: compile-root-cause finds out which of the slots Spinel makes (the splat parameters `__condr` and `__condk` it adds to a method, and the returns it synthesizes for the methods it versions) a change of Spinel or of the shape of a carat method removes; rbs-use-cases and rbs-plugins, each for the callers it owns, type the values that start the rest (the `output` that `begin_capture` and `begin_job` answer, and the `ProgramJob` that `submit` meets beside an `AsyncTask`); and rbs-strict lowers `UNTYPED_REASONS` with the signatures that say `untyped` in the two directories (55 of them, each with its reason)
- Entry: after the typing no widened slot that carat's code controls starts in `carat/adapters/` or `carat/drivers/`, for the runner, `bin/carat.rb`, and every program measured (the design's column "starting in the layer", 0), and the strict scope is task 2's. What is left is of three kinds, counted at d6d4a5f0 on 2026-12-12 for each root below, located in the two directories. Made by Spinel, left out of the guard's count by its rule: the splat parameters `__condr` and `__condk` (116 of the 194 of the runner, the pairs Spinel adds to a method for a rest and a keyword-rest parameter) and the returns Spinel synthesizes for the methods it versions (the override returns of the ports' families), and the arrays of objects that have no typed form. Declared untyped: the signatures of the language gateway, session, and clients that say `untyped` for a language server's JSON value, which Spinel reports as untraced. Started by a caller elsewhere: the `output` of `@processes.begin_capture` and `@processes.begin_job` that `ProgramRead` and `ProgramJob` pass to `end_capture`, `job_status`, `end_job`, and `read_within` (4), the `ProgramJob` of `GitRequests` that meets the `AsyncTask` of `InputController` in `FiberRunner#submit` (1), and the `resolve_text` of `CompletionDocs` that `CompletionClient#resolved` returns (1); they are counted where they start, in the use-case and domain layers. The counts of the table were taken before the merge of rbs-use-cases, which typed `ProgramRead`, `ProgramJob`, and `GitRequests` (`@output: IO?`, `submit_job` signed with the base type) and so settled the callers named here in the use-case layer; they are not taken again, and the compile of every root after that merge starts no slot in the two directories

| pin | root | made by Spinel | declared untyped | started by a caller elsewhere |
| --- | --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 187 | 53 | 6 |
| d6d4a5f0 | test/runner/run_all.rb | 194 | 53 | 6 |
| d6d4a5f0 | test/domain_buffer.rb | 136 | 52 | 6 |
| d6d4a5f0 | test/editor_motions.rb | 188 | 53 | 6 |
| d6d4a5f0 | test/ports_async.rb | 188 | 53 | 6 |
| d6d4a5f0 | test/use_cases_actions.rb | 188 | 53 | 6 |
| d6d4a5f0 | test/adapters_hover.rb | 188 | 53 | 6 |
| d6d4a5f0 | test/drivers_disk_files.rb | 188 | 53 | 6 |
| d6d4a5f0 | test/plugins_explorer.rb | 188 | 53 | 6 |

## The slots Spinel makes and the callers that start the rest in the use cases and ports

- From: the delivery of rbs-use-cases, tasks 1 and 2 of `docs/sprints/sprint.20261211T110413Z.md`, the user's answer of 2026-12-11 (exclude the slots Spinel makes; a slot an untyped caller elsewhere starts belongs to the sprint that owns the caller)
- Source: the sprint file's rule that what needs Spinel itself to change goes with its figures to this file, and the user's answer above, no sprint task
- Heading: The slots Spinel makes and the callers that start the rest in the use cases and ports
- Where: `carat/use_cases/` and `carat/ports/`, whose slots the guard (`tools/spinel_warnings.sh`, `classify`) leaves out of its count by the rule that names them; the callers `carat/domain/last_change.rb` (the returns of `measure` and `add_text`), `carat/domain/buffer.rb` (`begin_history`), and `carat/adapters/editor_assembly.rb` (the `id` of a running task it hands `cancel`), which the use cases and the port of `carat/ports/async_port.rb` only forward
- Accepted when: compile-root-cause finds out which of the slots Spinel makes (the splat parameters `__condr` and `__condk` it adds to a method, and the returns of the methods it versions, a synthesized node with no source) a change of Spinel or of the shape of a carat method removes, and rbs-domain and rbs-adapters, each for the callers it owns, type the values that start the rest, so the slots of a signature that says untyped can be lowered with `UNTYPED_REASONS`
- Entry: after the typing no widened slot that carat's code controls starts in the layer, for the release binary, the runner, and every program measured (the table of the design, 0), and no `--strict-rbs` error is located there. What is left is of three kinds, counted at d6d4a5f0 on 2026-12-12 for each root below. Made by Spinel, left out of the guard's count by its rule: the splat parameters `__condr` and `__condk` (430 in the release binary, 446 in the runner, 440 in a test program, one pair per method of the layer that takes a block or a splat), and the returns Spinel synthesizes for the methods it versions or whose notes end at a value with no typed form (98 in the release binary, 104 in the runner, 101 in a test program, 24 in `test/domain_buffer.rb`; 149 in a test program before the typing, so the typing of the layer removed 48 of them). Declared untyped, counted apart by the guard and held by lint with their reasons: the pinned lists of program objects behind a typed reader, the JSON values a plugin sends, and the edit list, which Spinel reports as untraced (41 in the release binary, 57 in the runner and in a test program, 39 in `test/domain_buffer.rb`). Started by a caller elsewhere, a slot located in a file of the layer whose chain was born in another sprint's files: the return of `start` of `carat/use_cases/history/walk_history.rb` (the `begin_history` of `carat/domain/buffer.rb`), of `measure` of `carat/use_cases/dispatcher.rb`, and of `note` of `carat/use_cases/completion/accept_completion.rb` (`measure` and `add_text` of `carat/domain/last_change.rb`), each born where a method of the domain returns a mix of kinds ("no untyped input"), and the `id` that `carat/adapters/editor_assembly.rb` hands the `cancel` of `carat/ports/async_port.rb` from `@tasks.running`, an array of `RunningTask` objects with no typed form (seen only in `test/domain_buffer.rb`): 6 in every root, 7 in `test/domain_buffer.rb`, each counted where it starts, which is a file of rbs-domain or rbs-adapters (rbs-plugins owns none of them). The figures at 5d4a2888 are not taken: the bump is held until every RBS sprint has merged, so every figure names d6d4a5f0.

| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |
| --- | --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 528 (430, 98) | 41 | 6 |
| d6d4a5f0 | test/runner/run_all.rb | 550 (446, 104) | 57 | 6 |
| d6d4a5f0 | test/domain_buffer.rb | 218 (194, 24) | 39 | 7 |
| d6d4a5f0 | test/editor_motions.rb | 541 (440, 101) | 57 | 6 |
| d6d4a5f0 | test/ports_async.rb | 541 (440, 101) | 57 | 6 |
| d6d4a5f0 | test/use_cases_actions.rb | 541 (440, 101) | 57 | 6 |
| d6d4a5f0 | test/adapters_hover.rb | 541 (440, 101) | 57 | 6 |
| d6d4a5f0 | test/drivers_disk_files.rb | 541 (440, 101) | 57 | 6 |
| d6d4a5f0 | test/plugins_explorer.rb | 541 (440, 101) | 57 | 6 |

## The slots Spinel makes and the callers that start the rest in the plugin layer

- From: the delivery of rbs-plugins, task 4 of `docs/sprints/sprint.20261211T110415Z.md`, the user's answer of 2026-12-11 (exclude the slots Spinel makes; a slot an untyped caller elsewhere starts belongs to the sprint that owns the caller)
- Source: the sprint file's rule that what needs Spinel itself to change goes with its figures to this file, and the user's answer above, no sprint task
- Heading: The slots Spinel makes and the callers that start the rest in the plugin layer
- Where: `carat/plugins/`, `carat/plugin_api.rb`, `carat.rb`, and `carat/version.rb`, whose slots the guard (`tools/spinel_warnings.sh`, `classify`) leaves out of its count by the rule that names them; the host the plugins call, `PluginApi::Host` of `carat/plugin_api.rb` and its override `carat/use_cases/plugins/plugin_link.rb`, whose untyped returns the plugins never read
- Accepted when: compile-root-cause finds out which of the slots Spinel makes (the splat parameters `__condr` and `__condk` it adds to a method, and the returns of the methods it versions, a synthesized node with no source) a change of Spinel or of the shape of a carat method removes, and rbs-use-cases (the host family, `PluginLink`, and its port) and rbs-adapters (the drivers and the gateways the host reaches) type the returns the family declares untyped, so the plugins can read an answer of the host instead of ending each void method in nil, and the layer's slots of a signature that says untyped can be lowered with `UNTYPED_REASONS`
- Entry: after the typing no widened slot that carat's code controls starts in the layer, for bin/carat.rb, the runner, and every program measured (the table's last column of the design, 0), and no slot located in the layer is started by a caller elsewhere (the column before it, 0 in every row). What is left is of two kinds, counted at d6d4a5f0 on 2026-12-12 for each root below. Made by Spinel, left out of the guard's count by its rule: the splat parameters `__condr` and `__condk` (62 to 148 in a root), and the returns Spinel synthesizes for the methods it versions (the `manifest` of every plugin, the `parse` of the explorer's git state), which no signature can name; ending every void method of a plugin in nil, which removed the widened slots that started in the layer, left a few more of these versioned returns (68 against 54 in bin/carat.rb), counted in the table. Declared untyped, counted apart by the guard and held by lint with their reasons: the lists of program objects behind a typed reader (`carat/plugins/explorer/tree.rb`, `carat/plugins/explorer/node_list.rb`), the generated registry's plugin list (`carat/plugins/registry.rb`, typed through its generator), and the plugin's own tables and edit lists in `carat/plugin_api.rb` (a plugin's table whose empty literal a pinned type refuses, the edit list, the keymap lines a plugin gives). The host's own returns (`PluginApi::Host`, whose base raises, and `PluginLink`, whose override returns a synthesized node) are untyped and a pin on the base alone is refused as not applied while one definition of the family lacks it, so the plugins end each void method in nil and never read the host's answer; typing them belongs to rbs-use-cases for `carat/use_cases/plugins/plugin_link.rb` and `carat/ports/`, and to rbs-adapters for the drivers they reach. At 5d4a2888 the counts before the typing were not taken again (the bump is held until every RBS sprint has merged).

| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |
| --- | --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 208 (140, 68) | 19 | 0 |
| d6d4a5f0 | test/runner/run_all.rb | 226 (148, 78) | 36 | 0 |
| d6d4a5f0 | test/plugins_explorer.rb | 189 (118, 71) | 20 | 0 |
| d6d4a5f0 | test/editor_git_panel.rb | 189 (118, 71) | 19 | 0 |
| d6d4a5f0 | test/editor_containers_panel.rb | 189 (118, 71) | 19 | 0 |
| d6d4a5f0 | test/editor_finder.rb | 189 (118, 71) | 19 | 0 |
| d6d4a5f0 | test/plugins_ruby.rb | 112 (62, 50) | 19 | 0 |

## The slots Spinel makes and the callers that start the rest in the domain layer

- From: the delivery of rbs-domain, task 5 of `docs/sprints/sprint.20261211T110412Z.md`, the user's answers of 2026-12-11 (exclude the slots Spinel makes; a slot an untyped caller elsewhere starts belongs to the sprint that owns the caller) and of 2026-12-13 (option a: a chain from a parameter whose signature says untyped with a reason is declared untyped)
- Source: the sprint file's rule that what needs Spinel itself to change goes with its figures to this file, and the user's answers above, no sprint task
- Heading: The slots Spinel makes and the callers that start the rest in the domain layer
- Where: `carat/domain/`, whose slots the guard (`tools/spinel_warnings.sh`, `classify`) leaves out of its count by the rules that name them; the callers `carat/adapters/json_rpc_language_gateway.rb` (an untyped `server.texts[uri]` handed to `LineDelta.change` of `carat/domain/line_delta.rb`), and the override families (rbs-use-cases for `carat/ports/` and `carat/use_cases/`) whose other definitions sit in `carat/ports/`, `carat/drivers/`, `carat/doubles/`, and `carat/use_cases/` (the listeners of `carat/domain/async_task.rb`, `carat/domain/container_listener.rb`, and `carat/domain/job_listener.rb`, and `Pacer#lap` of `carat/domain/pacer.rb`)
- Accepted when: compile-root-cause finds out which of the slots Spinel makes (the splat parameters `__condr` and `__condk` it adds to a method, the parameters `__cond0` of a method no call binds, and the returns of the methods it versions, a synthesized node with no source) a change of Spinel or of the shape of a carat method removes; rbs-adapters types the list `server.texts[uri]` the gateway hands to `LineDelta.change` and the use cases and drivers that complete the override families, so the layer's slots of a signature that says untyped and the untraced ones whose signature does not can be told apart by the guard and lowered with `UNTYPED_REASONS`
- Entry: after the typing no widened slot that carat's code controls starts in the layer, for bin/carat.rb, the runner, and every program measured (the table's last column of the design of rbs-domain, 0). What is left is of three kinds, counted at d6d4a5f0 on 2026-12-13 for each root below. Made by Spinel, left out of the guard's count by its rule: the splat parameters `__condr` and `__condk` (52 to 56 in a root, one pair per method of a family of overrides or per entry that no call binds), the parameters `__cond0` of the methods `CompletionList#add` and `at`, `FloatLayer#add` and `at`, `JobListener#line`, and `RegisterEntry#block`, which no call site binds, and the returns Spinel synthesizes for the methods it versions (the parse readers of `carat/domain/json.rb`, `Keymap.no_actions`, `LineDelta.replacing`, `JobListener#line`), which no signature names. Declared untyped, counted apart by the guard and held by lint with their reasons: the parsed value and its readers (`Json.parse`, `Json.field`, `Json.element`, `Json.reach`, and `Json.generate` and `Json.pretty_generate`, signed `untyped # JSON values are genuinely mixed`), the four `__cond0` slots of the JSON writer (`write`, `write_array`, `write_object`, `write_string`), which the rule of task 7.1 counts as declared because the one note of their chain passes the reasoned untyped `value`, and the lists of binding lines a plugin gives (`Keymap.from_lines` and `Keymap#add_lines`, signed `untyped # a plugin's binding lines are any value until checked`). Among the slots the guard counts as declared, 14 or 15 in a root (14 in bin/carat.rb, 15 in the runner, 14 in test/domain_buffer.rb, 15 in test/editor_motions.rb) are untraced and have no `untyped` in their signature: the returns of the listener families (`AsyncTask#apply`, `abandon`, and `crashed`, `ContainerListener#found` and `done`, `JobListener#line` and `ended`, `Pacer#lap`), whose other definitions in `carat/ports/`, `carat/drivers/`, `carat/doubles/`, and `carat/use_cases/` return other kinds, so a family of overrides widens its return as the notes of docs/spinel-notes.md say, `Mode.from_name` (a `Symbol?`), `Json.parse_number`, `Keymap.no_actions`, and the `known` parameter of `Keymap#add_scoped`, `add_checked`, and `apply`, a `Hash[String, bool]` that an untyped caller elsewhere widens with no chain recorded; the guard reads "untraced" as the mark of a declared untyped, so it cannot tell these from one, and they stay counted there until the families are completed and the callers typed. Started by a caller elsewhere, a slot of the layer whose chain starts in another layer: the `sent` parameter of `LineDelta.change`, handed an untyped `server.texts[uri]` by `carat/adapters/json_rpc_language_gateway.rb` line 750 (the one `--strict-rbs` error of the adapters that names the layer), one in each root that reaches the gateway, which is a file of rbs-adapters. At 5d4a2888 the counts before the typing were not taken again (the bump is held until every RBS sprint has merged).

| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |
| --- | --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 69 (54, 15) | 38 | 1 |
| d6d4a5f0 | test/runner/run_all.rb | 71 (56, 15) | 39 | 1 |
| d6d4a5f0 | test/domain_buffer.rb | 65 (52, 13) | 34 | 1 |
| d6d4a5f0 | test/editor_motions.rb | 69 (54, 15) | 39 | 1 |

## The slots Spinel makes and the callers that start the rest in the test programs

- From: the delivery of rbs-tests, task 6 of `docs/sprints/sprint.20261211T110411Z.md`, the user's answers of 2026-12-11 (exclude the slots Spinel makes; a slot an untyped caller elsewhere starts belongs to the sprint that owns the caller) and of 2026-12-13 (option b: the strict scope names `test/`, `bench/`, and `bin/` once the adapters have merged)
- Source: the sprint file's rule that what needs Spinel itself to change goes with its figures to this file, and the user's answers above, no sprint task
- Heading: The slots Spinel makes and the callers that start the rest in the test programs
- Where: `test/`, `bench/`, and `bin/`, whose slots the guard (`tools/spinel_warnings.sh`, `classify`) leaves out of its count by the rules that name them; the families of overrides that a test double and a port share (the listeners and the `submit` of `carat/doubles/fake_containers.rb` and `carat/use_cases/plugins/git_requests.rb`), which the tests' void methods end in `nil` to match
- Accepted when: compile-root-cause finds out which of the slots Spinel makes (the splat parameters `__condr` and `__condk` it adds to a method, and the returns of the methods it versions, a synthesized node with no source) a change of Spinel or of the shape of a method of a test removes; the strict sprint (rbs-strict) tells apart the untraced chains of a signature that says untyped from the ones of a signature that does not, so the guard counts the returns of the void methods of the tests' families as what they are and `PROGRAM_UNTYPED_REASONS` of `test/lint.rb` can be lowered
- Entry: after the signing and the fixes no widened slot that carat's code controls starts in `test/`, `bench/`, or `bin/`, for `bin/carat.rb`, the key benchmark, the runner, and a named test of each group (the table's last column, 0 in every row, and the guard of the Makefile passes with both scopes naming them). What is left is of three kinds, counted at d6d4a5f0 on 2026-12-13 for each root below, for the slots located in the three directories. Made by Spinel, left out of the guard's count by its rule: the splat parameters `__condr` and `__condk` (one pair per method of a test double that a family of overrides shares, 204 in the runner), and the returns Spinel synthesizes for the methods it versions (the `write`, `enter`, and `leave` of the key benchmark's terminal, the `message` and `list_files` of the finder tests' doubles), which no signature names. Declared untyped, counted apart by the guard: the parameters a test signs `untyped` with a reason (a table value, a published list, a scenario row) held by lint with `PROGRAM_UNTYPED_REASONS`, and the returns and parameters whose chain says only "untraced"; the guard reads "untraced" as the mark of a declared untyped, so it counts there the returns of void methods of the tests' families whose signature does not say untyped (137 returns and 427 parameters of the runner's 564, 2 returns and 1 parameter of the key benchmark's 3), and they stay counted there until the strict sprint tells them apart. Started by a caller elsewhere: none, 0 in every row (a slot located in the three directories whose chain starts in another layer), after rbs-use-cases (`carat/use_cases/plugins/git_requests.rb`, which hands the port a `ProgramJob` through `submit_job`) and the adapters merged. Outside every scope: 1 slot in a root (9 in the runner) starts in the toolchain's own package and is counted apart by the guard, not failed. At 5d4a2888 the counts were not taken again (the bump is held until every RBS sprint has merged).

| pin | root | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere |
| --- | --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 0 (0, 0) | 0 | 0 |
| d6d4a5f0 | bench/keys.rb | 11 (6, 5) | 3 | 0 |
| d6d4a5f0 | test/runner/run_all.rb | 446 (204, 242) | 564 | 0 |
| d6d4a5f0 | test/domain_buffer.rb | 0 (0, 0) | 2 | 0 |
| d6d4a5f0 | test/adapters_container_listing_deadline.rb | 11 (4, 7) | 0 | 0 |
| d6d4a5f0 | test/plugins_tasks.rb | 6 (2, 4) | 0 | 0 |
| d6d4a5f0 | test/editor_finder_groups.rb | 35 (26, 9) | 0 | 0 |
| d6d4a5f0 | test/lint.rb | 0 (0, 0) | 22 | 0 |

## The slots born in the toolchain's bundled files

- From: the delivery of rbs-strict, task 1 of `docs/sprints/sprint.20261211T110416Z.md`, whose guard has no scope any more
- Source: the sprint file's rule that a widening Spinel forces is recorded in this file, never left out of the check, no sprint task
- Heading: The slots born in the toolchain's bundled files
- Where: the files bundled with the installed Spinel, the paths under `lib/spinel/` of its toolchain (`builtins/process_detach.rb`, `builtins/enumerable.rb`, and `packages/pty/pty.rb`), whose slots the guard (`tools/spinel_warnings.sh`, `classify`) counts apart with the ones Spinel makes and does not fail, since carat's code controls none of them; a slot located in one of them whose chain starts in carat's code fails, and a slot located in carat's code whose chain starts in one of them is among the counted ones
- Accepted when: a change of Spinel gives the three slots a typed form (the `pid` that `Process.detach` answers, the `ifnone` default of `find` and the `__self` of the generated `all?` of `Enumerable`, and the `args`, `chdir`, and the return of `PTY.spawn` with the splat parameters of `PTY.open`), or carat stops reaching them, so the counts below are 0 at the pin that carries it and the guard can drop the rule that names `lib/spinel/`; until then the rule stays, and a slot of another file of the toolchain is a new entry
- Entry: at d6d4a5f0 every program compiles with both flags and the guard fails on nothing but what these files and the slots Spinel makes itself leave, counted on 2026-12-13 for each root below (`make widen-origins T=ROOT`, whose "toolchain" count is the origin in these files, the slots counted once each by their chain). `builtins/process_detach.rb` is the `pid` of `Process.detach`'s waiter (`self[:__process_waiter_pid] || Process.__no_waiter_pid` is untyped, a hash read of the builtin itself); `builtins/enumerable.rb` holds the `find` that takes `ifnone = nil` and the `all?` with a `__self` Spinel synthesizes; `packages/pty/pty.rb` is `PTY.spawn` and `PTY.open`, which only the runner of the roots counted reaches (twelve slots, the splat parameters of the package among them). No signature of carat can name them: the slot is in a file carat does not own, and its chain is born there

| pin | root | slots born in a bundled file | files |
| --- | --- | --- | --- |
| d6d4a5f0 | bin/carat.rb | 2 | builtins/enumerable.rb 1, builtins/process_detach.rb 1 |
| d6d4a5f0 | bin/carat-gen-config.rb | 0 | none |
| d6d4a5f0 | bench/keys.rb | 2 | builtins/enumerable.rb 1, builtins/process_detach.rb 1 |
| d6d4a5f0 | tools/spinel/gen_respond_to_tables.rb | 0 | none |
| d6d4a5f0 | test/runner/run_all.rb | 16 | builtins/enumerable.rb 3, builtins/process_detach.rb 1, packages/pty/pty.rb 12 |
| d6d4a5f0 | test/domain_buffer.rb | 1 | builtins/process_detach.rb 1 |
| d6d4a5f0 | test/adapters_container_listing_deadline.rb | 2 | builtins/enumerable.rb 1, builtins/process_detach.rb 1 |
| d6d4a5f0 | test/plugins_tasks.rb | 2 | builtins/enumerable.rb 1, builtins/process_detach.rb 1 |
| d6d4a5f0 | test/editor_finder_groups.rb | 2 | builtins/enumerable.rb 1, builtins/process_detach.rb 1 |
| d6d4a5f0 | test/lint.rb | 0 | none |

## Pin Manifest#bindings and drop the seeds of its readers

- From: the delivery of compile-root-cause, task 3 (compile-seed-reruns) of `docs/sprints/sprint.20261211T110417Z.md`
- Source: the sprint file's rule that a figure the pin does not show is recorded with its reason, no sprint task
- Heading: Pin Manifest#bindings and drop the seeds of its readers
- Where: `carat/plugin_api.rb` (`Manifest`, `@bindings: untyped`), `carat/domain/manifest_check.rb` (`strings_ok?`, `check_bindings`, which read a member of any shape), and the rows of `test/domain_plugin_manifest.rb` that build a manifest whose bindings are not a list or hold a non-string
- Accepted when: `Manifest#bindings` is pinned `Array[String]` while a reader of it still drops a seed (an `an_settle_seed_boxes` that changes a slot on a root, which `tools/analysis_budget.sh` now fails), with the two rows of `ManifestCheck` kept through a check that takes the value untyped and not through a manifest, so no assertion is lost
- Entry: at d6d4a5f0 and at 3f2edb3f the runner shows `an_settle_seed_boxes calls=1 changed=0` and 9 sweeps with the member untyped, and a scratch copy with it pinned (the two rows commented out) compiled in the same 9 sweeps with 2 slots fewer and no second less (69.8 s of analysis against 70.5 and 76.6 s), so the pin gains nothing there and costs the two rows that keep `ManifestCheck` honest about a manifest of the wrong shape; the sprint's premise, a boxed `manifest.bindings` handed to `key_of`, ended with the typed `keys` list of `test/plugins_git_docs.rb` and `test/plugins_containers_table.rb`. The figures are in the design of compile-root-cause, the section "The runner's dropped seeds, before and after".

## Spinel keeps no analysis between runs (U1)

- From: the delivery of compile-root-cause, task 7 (compile-upstream-requests) of `docs/sprints/sprint.20261211T110417Z.md`
- Source: the user's request of 2026-12-11 (no queue line holds it): "Anything that needs Spinel itself to change is recorded with its figures in docs/sprints/deferred.md, not worked around by weakening a check"
- Heading: Spinel keeps no analysis between runs (U1)
- Where: Spinel's driver and its analysis (`analyze_program`, the phases `an_cls_facts` and `analysis_fixpoint` of its report), not a file of carat's; `--incremental` and `SPINEL_CACHE_DIR` cache only the units of C (`--unit-bytes` changes their size)
- Accepted when: Spinel can keep its analysis of a program between two runs (a cache keyed on the sources and the flags, or a server), so that a compile of an unchanged program, or of a program one file of which changed, does not type and solve the whole of it again; at the pin that carries it the group `upstream-cache` of `tools/spinel_pin_test.sh` fails on its band, and the entry moves to the bump's own task
- Entry: a compile of carat's programs spends 81 to 84 percent of a warm compile in the analysis, and every run pays it whole: the library root takes 29.0 s of analysis cold and 30.3 s on the second run with the same cache directory (ratio 1.04), the figures the root-cause note of `docs/spinel-notes.md` gives for `bin/carat.rb` (23.0, 25.5, and 25.3 s cold, warm, and after an edit) say the same, so the make targets that compile (`build`, `test-one`, `test-build`, `diagnose`) pay the analysis once each. Nothing in carat can cache it: the analysis is whole-program and its result is not a file Spinel reads back. What carat would gain is the analysis of every compile after the first of a tree, about 25 of the 30 s of a `make test-one` of the sampled programs and the runner's 70 to 100 s of every `make test-build` after a one-file edit
- Reproducer: a program of 451 classes of five methods, 450 of which nothing instantiates, compiled twice with `--incremental` and one `SPINEL_CACHE_DIR` (the generator `unreached_probe` of `tools/compile_root_cause_test.sh`, 450 for its argument): the second compile's analysis takes as long as the first's, though no source changed and the units of C come from the cache
- Probe: group upstream-cache of tools/spinel_pin_test.sh, ratio 1.2 at d6d4a5f0 (band 0.5 to 2.0)
- Figures at d6d4a5f0: the library root (`require "carat"`, 397 files) with `--incremental`: 29.0 s of analysis cold, 30.3 s second run; the probe above: 1.0 to 1.1 s cold, 1.1 to 1.5 s second run, in three pairs (ratios 1.02, 1.36, 1.35); the machine's noise is some 20 percent of a run, with other compiles on its four cores
- Gain: the whole analysis of a repeated compile (the probe's second run would take the cache's lookup, and the analysis of the library root 29 s would be paid once per tree and flag set)

## Spinel's analysis passes cost several times more at 5d4a2888 than at the pin (U2)

- From: the delivery of compile-root-cause, task 7 (compile-upstream-requests) of `docs/sprints/sprint.20261211T110417Z.md`
- Source: the user's request of 2026-12-11 and the bump's own baseline (the runner 643 s of compile at 5d4a2888 against 179 s at d6d4a5f0), no queue line
- Heading: Spinel's analysis passes cost several times more at 5d4a2888 than at the pin (U2)
- Where: `src/analyze_infer.c` and `src/call_plan.c` of Spinel, the passes `infer_param_types_settle` and `infer_write_types` of the fixpoint (`an_phase_infer_fixpoint`), the cost the first commit of Spinel's PR #14597 added and that PR #14704 undid most of
- Accepted when: a bump to a Spinel after 5d4a2888 shows the passes within the band of the probe below (the fixpoint costs about as much as `an_cls_facts` for the library root), or the entries S1 and S2 (the remainder at 3f2edb3f) are fixed upstream; the bump's own task then drops the gate
- Entry: the bump of the Spinel pin to 5d4a2888 (`docs/sprints/sprint.20261210T134632Z.md`) is gated on it: the bisect of d6d4a5f0..5d4a2888 in a scratch clone (diagnosis only, never a pin) names the first bad commit and the six passes below. Two steps made the bump's cost, carat's dropped seed (won back by the typing of this change) and Spinel's PR #14597, which multiplies the cost of each pass for the same calls (`infer_write_types` 2.2 to 20.0 s, `infer_param_types_settle` 1.1 to 11.8 s, `analysis_fixpoint` 7.1 to 48.6 s, with `an_cls_facts` unchanged at 7.1 and 7.2 s); the newest measured Spinel, 3f2edb3f, undid most of it (32.4 and 32.1 s of analysis against 21.4 to 24.0 s at the pin and 76.4 and 77.5 s at 5d4a2888) and left the remainder to S1 and S2. What carat would gain is the bump itself: the newer Spinel's fixes without a compile three times slower
- Reproducer: the library root (`require "carat"`, 397 files, the program of the bisect before the narrow loads): the ratio of the pass `analysis_fixpoint` to the pass `an_cls_facts` in Spinel's report (`SP_TIMING=1`), which stays near 1 at the pin and rises with the cost of the passes, 6.9 times at 5d4a2888
- Probe: group upstream-regression of tools/spinel_pin_test.sh, ratio 1.0 at d6d4a5f0 (band 0.5 to 2.0)
- Figures at d6d4a5f0: the library root takes 33.1 s of analysis with the fixpoint at 9.8 s against `an_cls_facts` 10.1 s (ratio 0.97) under the load of four compiles; at 3f2edb3f the same root shows the fixpoint 14.3 s against `an_cls_facts` 10.8 s (ratio 1.33, `infer_write_types` 4.4 s against 2.8 s, `infer_param_types_settle` 2.8 s against 1.3 s); the bisect's table for `test/domain_buffer.rb` before it was narrowed is below
- First bad commit: 6e15c4cfa02ffa28c77515213c99264bd09c5648 Dispatch singleton accessors on boxed Class values in poly calls, the first commit of PR #14597 (its parent analyzes in 27.6 s, it in 49.0 s, the branch's tip in 81.5 s, the bumped commit in 76.4 and 77.5 s)
- Gain: the pin can move to a Spinel after 5d4a2888 without the analysis growing three times; the remainder at 3f2edb3f (about 10 s over the pin for the library root) is the entries S1 and S2

| pass | d6d4a5f0 ms | 5d4a2888 ms | times |
| --- | --- | --- | --- |
| an_cls_facts | 7122.4 | 7175.4 | 1.0 |
| analysis_fixpoint | 7081.3 | 48602.9 | 6.9 |
| infer_write_types | 2161.6 | 20037.5 | 9.3 |
| infer_param_types_settle | 1076.5 | 11758.3 | 10.9 |
| an_method_backstops | 1059.8 | 5001.9 | 4.7 |
| an_late_widen | 1156.6 | 6684.0 | 5.8 |
