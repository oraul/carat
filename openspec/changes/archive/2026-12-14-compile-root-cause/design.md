# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110417Z.md` has nine tasks: the root cause (1), narrower loads (2), the dropped seeds (3 and 4), the constructs that balloon the analysis (5), the build parts left (6), what only Spinel can change (7), and two measured decisions, the runner's shards (8) and the plugins out of `carat.rb` (9). The change has seven themes in the order of the sprint's tasks, except that the dropped seeds (tasks 3 and 4) come before the narrower loads: the check of task 3 is what measures the others. A start applies one theme.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on Spinel d6d4a5f0, the toolchain this worktree has. Every figure names its pin; the council's figures at 3f2edb3f are the reference and are not relied on until measured again here. What only Spinel can change goes to `docs/sprints/deferred.md` with its figures, never as a fork pin or an older Spinel.
- Every RBS sprint has merged (rbs-strict, `2d472b65`, last: every compile runs `--strict-rbs` and fails on a widened slot), and so have build-repeats (#404: its analysis-regression guard and the memoized tdd) and the root-cause plan (#405); no other delivery runs.
- Tasks 8 and 9 land only when the measured gain beats the noise band (about 15 s); otherwise the figures and the reason go here and to `docs/sprints/deferred.md`.
- Measures are taken through `make analysis-budget` (which compiles a root to C with `--warn-widen --strict-rbs`, through the guard), in a scratch copy of the tree under the session's scratchpad, never in the worktree, interleaved in one session, three repeats each, with peak memory read from `/proc` (VmHWM of the Spinel process) as `tools/build_baseline.sh` reads it. The machine has four cores and 15 GB; its noise floor is recorded with the figures.
- The probes are programs written into a temporary directory by the test script itself, compiled through `tools/spinel_warnings.sh run` with the flags `spin flags` gives and `-I` at the worktree, so no probe file lives in the repository. A probe asserts a ratio of two measures of one session, never an absolute second, because the time depends on the machine.

## Measures at d6d4a5f0

The measures of the amendment of 2026-12-13, taken at the pin d6d4a5f0 through `make analysis-budget` in a scratch copy of the tree (the runner variants are the runner with lines removed, kept outside the worktree), interleaved in one session, three repeats each, with the peak memory of the Spinel process read from /proc. Seconds are the compile to C with `--warn-widen --strict-rbs` (no C compiler), the analysis column Spinel's `analysis` phase, the fixpoint column its `analysis_fixpoint` phase with the sweeps it ran in `rounds`.

- main merged in: 2d472b65a44113d934dd8df4dff7fe1a7b12f437

| variant | repeat | wall s | analysis s | an_cls_facts s | fixpoint s | rounds | peak MB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| runner | 1 | 81.5 | 69.8 | 15.7 | 29.6 | 9 | 1440 |
| runner | 2 | 81.2 | 69.0 | 15.4 | 29.5 | 9 | 1440 |
| runner | 3 | 85.6 | 72.9 | 16.0 | 30.4 | 9 | 1450 |
| runner-noplug | 1 | 81.1 | 69.4 | 15.6 | 29.2 | 9 | 1352 |
| runner-noplug | 2 | 77.4 | 66.0 | 14.6 | 27.1 | 9 | 1349 |
| runner-noplug | 3 | 78.0 | 66.2 | 14.8 | 27.6 | 9 | 1349 |
| runner-domadp | 1 | 46.3 | 39.0 | 9.6 | 15.3 | 9 | 921 |
| runner-domadp | 2 | 47.4 | 40.3 | 9.4 | 16.6 | 9 | 927 |
| runner-domadp | 3 | 48.9 | 41.3 | 9.5 | 16.5 | 9 | 921 |
| json | 1 | 0.5 | 0.1 | 0.0 | 0.0 | 4 | 0 |
| json | 2 | 0.5 | 0.1 | 0.0 | 0.0 | 4 | 0 |
| json | 3 | 0.5 | 0.1 | 0.0 | 0.0 | 4 | 0 |
| domain-buffer | 1 | 23.4 | 21.8 | 6.4 | 7.4 | 7 | 525 |
| domain-buffer | 2 | 24.5 | 22.8 | 6.8 | 7.7 | 7 | 528 |
| domain-buffer | 3 | 26.5 | 24.6 | 7.3 | 8.0 | 7 | 534 |
| editor-motions | 1 | 28.1 | 23.9 | 6.5 | 9.2 | 7 | 647 |
| editor-motions | 2 | 31.6 | 27.0 | 6.6 | 10.6 | 7 | 680 |
| editor-motions | 3 | 33.7 | 29.4 | 7.7 | 11.5 | 7 | 647 |
| editor-motions-imemo-tree | 1 | 35.7 | 31.6 | 6.4 | 10.4 | 7 | 646 |
| editor-motions-imemo-tree | 2 | 38.2 | 33.9 | 6.8 | 11.8 | 7 | 659 |
| editor-motions-imemo-tree | 3 | 37.7 | 33.5 | 7.0 | 11.5 | 7 | 646 |

- Machine and noise: four cores and 15 GB shared with the session's own short compiles; the three repeats of a root differ by 5 percent for the runner (69.0 to 72.9 s of analysis) and 5 to 6 percent for its two variants, 12 percent for test/domain_buffer.rb (21.8 to 24.6 s) and test/editor_motions.rb (23.9 to 29.4 s, the rows of the memo's tree mode 31.6 to 33.9 s), so a gain under about 4 s of the runner is noise, and the sprint's band of about 15 s is far above it. test/json.rb is under the poll of the memory reading (0.5 s), which shows 0 MB; its compile took 0.5 s.
- Reading runner: the analysis is 70.5 s on average (wall 82.8 s), 15.7 s of it an_cls_facts and 29.8 s the fixpoint in 9 sweeps, with a peak of 1.44 GB; `an_settle_seed_boxes` ran once and changed nothing (calls=1 changed=0), so the runner re-runs no pass at the pin; it writes 63 MB of C for 9,322 methods and `an_elab_points` rebuilt 20 times.
- Reading runner-noplug: without the 30 tests that define a Plugin subclass (test/use_cases_plugins.rb and the 29 others that `grep` finds) the analysis is 67.2 s on average, 3.3 s (4.7 percent) less than the runner's 70.5 s, 476 methods fewer in the C: the test-only subclasses are not a lever, the gain is inside the noise.
- Reading runner-domadp: the runner of the 153 tests of domain and adapters only (no use case, plugin, or editor test) analyzes in 40.2 s on average, 57 percent of the runner's, so the other 263 tests add 30.3 s, 0.115 s a test, and the library and the doubles, with 153 tests, are the floor of about 40 s.
- Reading json: test/json.rb requires only carat/domain/json and analyzes in 0.06 s; test/domain_buffer.rb, which requires the whole library as 401 of the 416 tests do, analyzes in 23.1 s on average (1,194 methods and 5.1 MB of C, `an_elab_points` 17 builds): the 23 s is the load, not the test.
- Reading domain-buffer: 23.1 s on average over 21.8, 22.8, and 24.6 s, 7 sweeps, 7.3 s of an_cls_facts, 535 MB at the peak; the council's 38.9 s at 3f2edb3f is not this pin's figure, and its 9.0 s with domain-only requires is measured as the load probe of the root-cause note (4.8 s of analysis for the 150 requires of version, plugin_api, and the domain layer against 19 s for the library, `Probe load`).
- Reading editor-motions: 26.8 s of analysis on average, 7 sweeps, 18 builds of `an_elab_points`, 18.8 MB of C for 5,623 methods; `bin/carat.rb`, the editor, analyzes in 22.7, 23.5, and 23.0 s with 7 sweeps and `an_settle_seed_boxes` calls=1 changed=0 (three repeats made after the others, in the same session).
- Reading editor-motions-imemo-tree: `SPINEL_IMEMO=tree` (diagnosis only, never a build setting) keeps an answer for its own tree only instead of the memo's: the analysis is 33.0 s on average against 26.8 s, slower in each of the three pairs (+7.7, +6.9, +4.1 s), so at the pin the memo wins and the memo is not the cost; the same run at 5d4a2888 is in the bisect section.

## Candidates measured at d6d4a5f0

Each candidate cause of the sprint, measured once before and after removing it where it can be removed, through `make analysis-budget` in the scratch copy.

- The whole-program load, removed on a throwaway copy of the real file: `test/domain_buffer.rb` with the 150 requires of `carat/version`, `carat/plugin_api`, and the 148 files of the domain layer (the lines of `carat.rb` that name them, in its order) in place of `require_relative "../carat"`, three pairs interleaved: 25.0, 23.4, and 25.7 s of analysis with the whole library, 5.6, 5.4, and 6.1 s with the domain layer only (4.3 times), the fixpoint 8.0, 7.3, and 8.5 s against 1.7, 1.7, and 2.0 s, 743 methods in the C against 1,194. The council measured 38.9 s against 9.0 s at 3f2edb3f. The same shape in the probe `load` (version, plugin API, domain layer: 4.8 s; `require "carat"`: 19.1 s, a program that calls nothing), and in the runners: the 153 tests of domain and adapters alone analyze in 40.2 s against the runner's 70.5 s.
- The widened slots and the strict-rbs errors the RBS sprints left: every compile now fails on a slot whose chain starts in carat's code, so none is left to remove; the 2,514 slots of the runner are Spinel's own, declared untyped, or born in the toolchain's bundled files. What the typing won, from the rows of `docs/spinel-notes.md` (one machine, before rbs-foundations and after the seven RBS sprints): the runner's cold analysis 93.6 s to 76.0 s and one test's 28.6 s to 23.0 s, and 3,311 slots to 2,514 and 2,006 to 1,359: a fifth of the analysis, won, and not a lever any more.
- The receivers typed untyped and `builds=N` of `an_elab_points`: 17 builds for test/domain_buffer.rb, 18 for `bin/carat.rb` and test/editor_motions.rb, 20 for the runner (`extends=5`), against 39 and 4,501 at the two older pins whose rebuilds made the compile slow: not a cause at this pin.
- The method families whose overrides disagree: they widen slots, which are inside the widened count above; none that carat's code controls is left.
- The size of the class and method graph: the probe `required` (450 classes nothing instantiates analyze 4 times as long as 150, with the same six methods in the C); the runner adds 263 tests to the 153 of domain and adapters and 30.3 s, 0.115 s a test.
- The flags `-O 0` and `--incremental`: they act after the analysis (the analysis runs the same whatever they say), so they cannot be the cause; the baseline rows give one test's analysis as 23.0, 25.5, and 25.3 s cold, warm, and after an edit, and the runner's as 76.0, 76.7, and 73.6 s, while the C compile is 6.5 and 21.4 s cold and 0 s warm.

## Bisect of d6d4a5f0..5d4a2888

A bisect of Spinel's first-parent history between the pin and the bumped commit, in a scratch clone of the Makefile's clone address under the session's scratchpad (diagnosis only, never a pin; the worktree's `tmp/.spinel` was not touched). Each commit was built there (`make deps`, `make`, `make install` into its own prefix, with the vendored `tools/spinel/spinel_rt_responds_generated.h` copied in and the refusing `ruby` stub first on the path) and compiled `test/domain_buffer.rb` of the scratch tree (the program of the measures above) with `--strict-require -c -O 0` and `SP_TIMING=1`, no RBS flag. The rule: good under 45 s of analysis, bad over (the pin takes 21.4 and 24.0 s, the bumped commit 76.4 and 77.5 s). The range holds 212 first-parent commits; 17 builds found the first bad commit. The four cores were shared with another session's compiles, which moves a run by some seconds and never changes a good or a bad.

- First bad commit: 6e15c4cfa02ffa28c77515213c99264bd09c5648 Dispatch singleton accessors on boxed Class values in poly calls, the first of the eight commits of the merge a7f861ea9f1bf6e8cdc94c5a43c2c002ee69e0d2 (PR #14597). Its parent dc623ec71523a83fcec97adc2a1963c9f7294f89 (PR #14631) analyzes in 27.6 s and it analyzes in 49.0 s.

| commit | analysis s | verdict |
| --- | --- | --- |
| d6d4a5f0 (pin, two runs) | 21.4, 24.0 | good |
| 342867cc8 (PR #14564) | 32.1 | good |
| 3f643952f (PR #14640) | 75.6 | bad |
| c430506e9 (PR #14633) | 28.5 | good |
| 3281807f2 (PR #14307) | 26.0 | good |
| 78a87d9d3 (PR #14645) | 76.9 | bad |
| a83e5fc5e (PR #14485) | 27.8 | good |
| a7f861ea9 (PR #14597, the merge) | 76.2 | bad |
| dc623ec71 (parent of the branch) | 27.6 | good |
| 6e15c4cfa (first commit of the branch) | 49.0 | bad |
| 55134b288 (honor block-pass and visibility) | 49.8 | bad |
| 40a31d171 (fix the Regexp fallback and the arity) | 73.8 | bad |
| 61e4a2862 (point-sensitive undef and remove) | 77.2 | bad |
| d62d0dba4 (the branch's tip) | 81.5 | bad |
| 5d4a28885 (the bumped commit, two runs) | 76.4, 77.5 | bad |
| 3f2edb3f1 (the newest, two runs) | 32.4, 32.1 | good |

The passes of the pin and of the bumped commit (the mean of two runs of the same program through the same probe), and the same passes at the first bad commit and its parent:

| pass | d6d4a5f0 ms | 5d4a2888 ms | times |
| --- | --- | --- | --- |
| an_cls_facts | 7122.4 | 7175.4 | 1.0 |
| analysis_fixpoint | 7081.3 | 48602.9 | 6.9 |
| infer_write_types | 2161.6 | 20037.5 | 9.3 |
| infer_param_types_settle | 1076.5 | 11758.3 | 10.9 |
| an_method_backstops | 1059.8 | 5001.9 | 4.7 |
| an_late_widen | 1156.6 | 6684.0 | 5.8 |

- Reading the bisect: two steps make the bump's cost. The first is carat's: from the first commit measured after the pin (342867cc8, not narrowed further) `an_settle_seed_boxes` shows calls=7 changed=3 for this program where the pin shows calls=1 changed=0, so `infer_write_types` is called 29 times against 14 and the analysis takes 26.0 to 32.1 s against 21.4 to 24.0 s: the three re-runs of the fixpoint of a dropped seed (the raising `Host#read_buffer` without a return signature, task 4). The second is Spinel's: the first commit of PR #14597 multiplies the cost of each pass for the same calls, `infer_write_types` 3.6 s to 10.8 s of 29 calls, `infer_param_types_settle` 2.9 s to 7.8 s, `analysis_fixpoint` 13.4 s to 30.3 s, and the later commits of the branch double it again (40a31d171: 19.4, 11.5, and 47.6 s; the tip 81.5 s of analysis). `an_cls_facts` does not move (5.7 to 7.2 s at every commit). The merge a7f861ea9 is the first first-parent commit that shows it.
- Reading 3f2edb3f: the newest Spinel analyzes the same program in 32.4 and 32.1 s, so upstream undid most of the bumped commit's cost (PR #14704 as the council read it) and left about 10 s over the pin, of which the dropped seed's re-runs are the part carat can remove.
- The memo's tree mode at 5d4a28885, `SPINEL_IMEMO=tree` on `test/editor_motions.rb`, three pairs interleaved through the same probe (diagnosis only, never a build setting): the analysis takes 60.9, 58.7, and 61.3 s with the memo and 159.4, 160.1, and 162.2 s with the tree mode, the fixpoint 28.5, 28.3, and 28.9 s against 53.8, 52.9, and 54.7 s. At the pin the memo wins by 6 s; at the bumped commit it wins by 100 s: the memo is not a cost, it is what keeps the bumped commit's analysis from being worse.

## Open questions of the sprint, what was tried

The four questions of task 1, each tried in the scratch clone of the bisect (builds of 3f2edb3f1, f6793ef33, and 7ec9aa79e beside the others) and in a scratch copy of the tree; the note of `docs/spinel-notes.md` holds each as an open bullet with what was tried.

- PluginLink unreferenced: the C of `test/domain_buffer.rb` has the same 6 lines of PluginLink (struct, pool, scanner) and no method at d6d4a5f0, f6793ef33 (7ec9aa79^1), 7ec9aa79e, and 3f2edb3f1: PR #14613 is not what drops it. A program that constructs it (`test/use_cases_plugins.rb`) was compiled at the pin and did not end in 40 minutes with other compiles on the machine; it was stopped and not repeated, so the reduced probe is not made and the question stays open.
- comparable.rb:134: line 134 is `v.class.name` in `__cmp_repr`, the same at d6d4a5f0 and 3f2edb3f; a Comparable class with `<=>`, `<`, `clamp`, and `min` compiles without a refusal at d6d4a5f0, 5d4a2888, and 3f2edb3f with `-c`, `--warn-widen`, `--strict-rbs`, and `SPINEL_WARN_UNRESOLVED=1`: not reproduced.
- Buffer's desugar with the domain only: `an_desugar_register` of the program of the domain layer alone (`test/domain_buffer_narrow.rb`, the 150 requires) is 0.30 s at d6d4a5f0, 3.3 s at 5d4a2888, and 3.5 s at 3f2edb3f1, and 3.2 to 3.9 s at ten commits of the range, so the step precedes 342867cc8 and is not the first bad commit; the whole library takes 0.8 to 1.1 s at the same pins and `test/json.rb` 8 ms, so it does not follow the load; the construct is not found, the question stays open.
- The runner at 3f2edb3f: a scratch copy with `Host#read_buffer` answering `BufferView.missing` under `#: (Integer) -> BufferView` (C2) and `D::MessageHistory` written for the alias `H` (C4), without the typing of the manifest's bindings (C3), compiled `test/runner/run_all.rb` with `-O 0 --incremental --warn-widen --strict-rbs` in 114 s: analysis 79.1 s, `an_cls_facts` 15.0 s, fixpoint 34.6 s in 9 sweeps, `an_settle_seed_boxes` calls=1 changed=0 (the pin: 70.5 s, 15.7 s, 29.8 s, 9 sweeps), the compiler warning that the return type of `Host#read_buffer` is not applied because the overriding definitions disagree (task 2.5). The 33.6 MB binary linked and 411 of the 417 tests passed; of the six failures, `domain_buffer_narrow` has no snapshot, three lint tests read the scratch variants of the runner, `smoke_editor` needs the built editor, and `drivers_fiber_runner_git` reads `git log`, which the scratch copy lacks and which passes in the worktree. The question stays open for C3, the editor's build, and the full check at 3f2edb3f.

## The runner's dropped seeds, before and after

The runner (`test/runner/run_all.rb`) compiled to C with `--warn-widen --strict-rbs` (`-O 0`, the flags of every compile) before and after tasks 2.1 and 2.2 (the check, and every `def manifest` signed), at d6d4a5f0 twice each, base and head interleaved in one session, and at 3f2edb3f once each in a scratch copy (diagnosis only, never a pin). The seconds are Spinel's phases of `SP_TIMING=1`; the slot columns are the guard's summary; the four cores were shared with the session's own short work.

| variant | pin | repeat | analysis s | an_cls_facts s | fixpoint s | sweeps | settle calls | settle changed | made by Spinel | declared untyped |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| runner-before | d6d4a5f0 | 1 | 70.5 | 15.2 | 29.3 | 9 | 1 | 0 | 1650 | 750 |
| runner-before | d6d4a5f0 | 2 | 76.6 | 15.4 | 33.4 | 9 | 1 | 0 | 1650 | 750 |
| runner-after | d6d4a5f0 | 1 | 76.0 | 16.5 | 32.5 | 9 | 1 | 0 | 1606 | 749 |
| runner-after | d6d4a5f0 | 2 | 77.2 | 16.3 | 32.5 | 9 | 1 | 0 | 1606 | 749 |
| runner-before | 3f2edb3f | 1 | 82.6 | 14.9 | 37.3 | 9 | 1 | 0 | 1666 | 750 |
| runner-after | 3f2edb3f | 1 | 90.8 | 16.6 | 41.0 | 9 | 1 | 0 | 1622 | 749 |

- Premise: the sprint's premise is stale on main after rbs-strict. The runner's report prints `an_settle_seed_boxes calls=1 changed=0` at d6d4a5f0 and at 3f2edb3f, so the check of task 2.1 cannot be red on today's real runner: it is red on the report of a root that settled a slot (`tools/seed_reruns_test.sh guard`, a failing and a passing report through the check and through the compiles of `make analysis-budget`), and it passes the runner, `bin/carat.rb`, and the library probe at the pin. The inputs of `key_of` are typed already: `test/plugins_git_docs.rb` and `test/plugins_containers_table.rb` read the manifest's lines one by one into `keys = Array.new(0, "")` and hand that list on, so the boxed `manifest.bindings` of the council's 353f48ad is gone (the council's 20 to 15 sweeps and 60.0 to 45.7 s of fixpoint were before those typings).
- Refusal: the runner is not refused at either pin, the count of `--strict-rbs` errors is 0 before and after (it was 0 before this change), and `tools/spinel_warnings.sh` holds one compile in its `run` branch: the second compile after a refusal went with rbs-strict, so there is none to remove.
- Bindings: `Manifest#bindings` stays `untyped`, which the sprint asked to pin. A scratch copy with it pinned `Array[String]`, every `def manifest` signed, and the two rows of `test/domain_plugin_manifest.rb` that build a manifest of the wrong shape (bindings that are not a list, a binding that is not a string) commented out compiled with 69.8 s of analysis, 9 sweeps, `changed=0`, 1606 slots made by Spinel and 747 declared untyped: two slots fewer than the head, no seconds, and the cost of those two rows, which `ManifestCheck` exists to keep (a manifest member is any value until checked); a pin that loses assertions for no second is not taken, and `docs/sprints/deferred.md` keeps the entry for a Spinel whose re-runs the pin would remove.
- Reading: signing the 45 `def manifest` of carat, its generator, and the test doubles (the sprint's `@rbs skip`, which left the return synthesized and widened; a family of signed and skipped overrides is refused as "not applied") removes 44 slots made by Spinel (1650 to 1606, 1666 to 1622) and the one declared untyped of the base, and wins no second: 70.5 and 76.6 s of analysis before against 76.0 and 77.2 s after, inside the noise of about 6 s the pairs show, the sweeps 9 and the fixpoint 29 to 33 s the same; at 3f2edb3f the after run is slower (90.8 against 82.6 s), the before run having shared the machine with another compile and the figures not telling a difference of this size from the load. The typing is kept for the slots and for the family that agrees, not for seconds; the seconds are the load (task 3).

## The library root's dropped seeds, before and after

The library root is a program that requires the whole library and calls nothing (`require "carat"`, the probe `load` of the note), compiled to C with `--warn-widen --strict-rbs` at `-O 0` from the tree before task 2.4 (the base of this theme) and from the tree after tasks 2.4 and 2.5 (the base `Host#read_buffer` answers `BufferView.missing` under `#: (Integer) -> BufferView`, and so does `PluginLink`). The pin is d6d4a5f0, and 3f2edb3f in a scratch tree (diagnosis only, never a pin); the 3f2edb3f compiles are refused at the end by one `--strict-rbs` error of that Spinel (`@doing` of `carat/plugins/containers/plugin.rb:47`), after the analysis, so the report has no `analysis` total there and the figures are the passes'.

| variant | pin | fixpoint s | renarrow s | renarrow rounds | infer_write_types calls | settle calls | settle changed |
| --- | --- | --- | --- | --- | --- | --- | --- |
| library-before | d6d4a5f0 | 7.3 | 0.7 | 1 | 14 | 1 | 0 |
| library-after | d6d4a5f0 | 7.7 | 0.7 | 1 | 14 | 1 | 0 |
| library-before | 3f2edb3f | 16.0 | 2.9 | 4 | 29 | 7 | 3 |
| library-after | 3f2edb3f | 9.1 | 0.8 | 1 | 14 | 1 | 0 |

- Roots: after the answer of `Host#read_buffer` no root shows `an_settle_seed_boxes` changing a slot at either pin: `bin/carat.rb` (`calls=1 changed=0` at d6d4a5f0 with 23.9 s of analysis, at 3f2edb3f with 27.3 s), the runner (`changed=0` at both, task 2.3), and the library program; the search `sh tools/seed_reruns_test.sh named` compiles the three through the guard and exits 1, so no raiser without a return signature is named and task 2.6 is gone (the other `Host` methods raise with no signature too, and their widened returns are counted by the guard as made by Spinel, but none drops a seed at either pin). The search found the three re-runs at 3f2edb3f in the library before the answer (`calls=7 changed=3`), the council's 3.
- Reading: at d6d4a5f0 the answer wins nothing, as the base never dropped a seed there: 23.1 and 23.4 s of analysis, the same 7 sweeps and 14 calls of `infer_write_types`, the settle pass run once; at 3f2edb3f the three re-runs of the fixpoint go (29 calls of `infer_write_types` to 14, the fixpoint 16.0 s to 9.1 s, the re-narrowing 4 rounds to 1 and 2.9 s to 0.8 s), so the bump that moves to that Spinel takes this answer with it and no re-run to pay; the council's 19 sweeps and 10 are not read here (the report's rounds field is the last run's).

## The narrower loads, before and after

The sampled test programs, compiled to C with `--warn-widen --strict-rbs` at `-O 0` (the flags of every compile, no C compiler) and `SP_TIMING=1` at d6d4a5f0, from the tree after tasks 3.4 and 3.5, each beside a copy of it with the old require (`require_relative "../carat"` for `test/domain_buffer.rb`, `require_relative "../carat/test_support"` for the others, kept outside the worktree's history), interleaved in one session, two repeats each. The files column is `sh tools/load_budget.sh count`, the analysis column Spinel's `analysis` phase, the sweeps column the rounds of its fixpoint; `editor_motions` is the editor test the narrowing leaves as it was.

| program | variant | repeat | analysis s | an_cls_facts s | fixpoint s | sweeps | C bytes | files |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| domain_buffer | before | 1 | 22.1 | 7.1 | 6.8 | 7 | 5152646 | 466 |
| domain_buffer | after | 1 | 3.7 | 0.5 | 0.8 | 7 | 2224237 | 69 |
| domain_buffer | before | 2 | 21.1 | 6.4 | 7.0 | 7 | 5152646 | 466 |
| domain_buffer | after | 2 | 3.8 | 0.6 | 0.8 | 7 | 2224237 | 69 |
| plugins_git_docs | before | 1 | 21.3 | 5.5 | 7.9 | 7 | 17645281 | 480 |
| plugins_git_docs | after | 1 | 0.2 | 0.0 | 0.1 | 5 | 412742 | 13 |
| plugins_git_docs | before | 2 | 22.2 | 6.1 | 8.4 | 7 | 17645281 | 480 |
| plugins_git_docs | after | 2 | 0.2 | 0.0 | 0.1 | 5 | 412742 | 13 |
| use_cases_reading_kept | before | 1 | 22.9 | 5.8 | 9.1 | 7 | 18561802 | 480 |
| use_cases_reading_kept | after | 1 | 16.8 | 4.2 | 6.4 | 7 | 14421059 | 419 |
| use_cases_reading_kept | before | 2 | 20.6 | 5.1 | 8.0 | 7 | 18561802 | 480 |
| use_cases_reading_kept | after | 2 | 15.8 | 4.3 | 5.9 | 7 | 14421059 | 419 |
| editor_motions | same | 1 | 22.4 | 6.0 | 8.5 | 7 | 18697011 | 480 |
| editor_motions | same | 2 | 22.3 | 5.7 | 8.9 | 7 | 18697011 | 480 |

- Batches: the domain batch is all 96 tests of `test/domain_*.rb`, each requiring the files of the names it uses, loading 3 to 426 files (46.6 on average) where each loaded 466 through `carat.rb` (26 tests) or 480 through `carat/test_support.rb` (70), and 4 of them naming the editor harness at 419 to 426; the plugin and use case batch is all 53 tests of `test/plugins_*.rb` and `test/use_cases_*.rb`, 19 loading at most 22 files and 34 naming the editor harness and loading 419 to 429 where each loaded 480 through `carat/test_support.rb`; every test of the two batches has its row of `tools/load_budget.txt` at its figure (the group `rest` and the group `domain` of `tools/narrow_loads_test.sh` fail a test over 100 files that does not name the harness, over 450 that does, or without a row).
- Unchanged: the 253 tests that still require `carat/test_support.rb` or `carat.rb` are the editor tests (149), the adapter tests (57), the driver tests (32), and the docs, config, ports, doubles, and testing tests (15), which drive the editor through its harness or the adapters and drivers that require it; the sprint counted about 191 tests that can take the narrow form (domain, plugin, and use case tests: 149 here), and the editor row stays at 480 files and 22.4 and 22.3 s; the runner requires every test, so it loads the same 898 files as before, and one compile of it at d6d4a5f0 measured 72.1 s of analysis with 9 sweeps and 63 MB of C, within the noise of the 70.5 to 77.2 s of task 2.3.
- Reading: the analysis of a test follows the files it loads, not what it calls: `test/domain_buffer.rb` goes from 22.1 and 21.1 s to 3.7 and 3.8 s (466 to 69 files, 5.2 MB of C to 2.2 MB), the council's 38.9 s and 9.0 s at the newest upstream Spinel reading the same way; `test/plugins_git_docs.rb` from 21.3 and 22.2 s to 0.2 s (480 to 13 files, 17.6 MB of C to 0.4 MB), as it names one plugin and no editor; `test/use_cases_reading_kept.rb`, which names the editor harness, from 22.9 and 20.6 s to 16.8 and 15.8 s (480 to 419 files), a fifth to a quarter, the editor itself being what it loads; no sweep count moves, so the narrowing removes work and changes no pass, and the gain is the one the amendment predicted for the tests that need no editor, and a smaller one for those that do.
- Generator: `make new-test` writes `require_relative "../carat/testing"` and nothing of the library, with its row of `tools/load_budget.txt` at the 2 files it loads, so a test that names more requires those files and tightens its row to the figure `sh tools/load_budget.sh check` prints; `docs/conventions.md` says the form, and the group `generator` of `tools/narrow_loads_test.sh` asserts the template, the row, the sentence, and this section.

## The budgets, tightened

The budgets of the analysis against the figures at d6d4a5f0 after tasks 2 and 3, two repeats of each root interleaved in one session through the flags of `make analysis-budget` (`--warn-widen --strict-rbs`, compile to C), with `make analysis-budget` itself run once beside them; the four cores were shared only with this session's short work. Every bound is only ever tightened, never raised.

- Measures: bin/carat.rb analyzes in 24.2 s (ratio 3.5 over an_cls_facts 6.9 s), 24.5 s, and 24.5 s, 7 sweeps, 1 re-narrowing round; the runner in 74.7 s (ratio 4.75), 77.5 s (4.6), and 69.6 s (4.6), 9 sweeps, 1 round; test/editor_key_hints.rb 24.7 and 25.7 s, test/editor_hint_columns.rb 25.1 and 24.0 s, test/editor_motions.rb 24.9 and 24.8 s, each 7 sweeps. The table of the section below (the constructs left) holds the rows.
- ANALYSIS_MS: 45000 is now 30000, the figure of the warning that only prints: the root the editor needs, bin/carat.rb, and the editor tests analyze in 22.7 to 25.7 s, so 30 s leaves a fifth over the slowest and a root that grows by a quarter warns; the runner's 70 to 77 s were over 45 s before and stay over, so its warning is the one it always printed (a per-root figure would raise the runner's, which the rule forbids, so the single figure stays). The row `sh tools/balloon_fixes_test.sh tighten` fails at 45000 (the Makefile's figure is read, and a report of 35 s of analysis must warn at it).
- ANALYSIS_ROUNDS: stays 1: the report of every root shows 1 re-narrowing round and the pass runs at least once, so 0 would fail every root; the row holds it at 1.
- ANALYSIS_RATIO: stays 4.4: bin/carat.rb measures 3.5 to 4.1 here and in the build-repeats design (3.9 to 4.2 under load), and the ratio moves by a fifth with the load of the machine, so 3.5 plus a fifth is 4.2 and any lower bound would fail a busy machine's first compile (the second compile of the guard holds only against a slow one); the row holds it at or under 4.4.
- ANALYSIS_RATIO_RUNNER: stays 6.2: the runner measures 4.5 to 4.8 here (4.8 to 6.1 under load in the design of build-repeats), and 6.2 is already within a fifth of the loaded figure; the row holds it at or under 6.2.
- The memo: the bisect did not implicate the memo (the analysis is faster with it at both pins), so the Array[untyped] ivars and constants read with [i] are not typed for it; no row is added.

## The constructs left, before and after

The roots of the compile at d6d4a5f0 after tasks 2 and 3, compiled to C with `--warn-widen --strict-rbs` and `SP_TIMING=1` (no C compiler), two repeats interleaved in one session; the ratio is analysis over an_cls_facts, the figure the guard of the Makefile bounds.

| root | repeat | analysis s | an_cls_facts s | fixpoint s | sweeps | ratio |
| --- | --- | --- | --- | --- | --- | --- |
| bin/carat.rb | 1 | 24.5 | 6.1 | 10.1 | 7 | 4.03 |
| test/editor_key_hints.rb | 1 | 24.7 | 6.6 | 9.3 | 7 | 3.74 |
| test/editor_hint_columns.rb | 1 | 25.1 | 6.6 | 9.7 | 7 | 3.80 |
| test/editor_motions.rb | 1 | 24.9 | 6.8 | 9.6 | 7 | 3.65 |
| test/runner/run_all.rb | 1 | 77.5 | 16.9 | 33.3 | 9 | 4.60 |
| bin/carat.rb | 2 | 24.5 | 6.7 | 9.2 | 7 | 3.66 |
| test/editor_key_hints.rb | 2 | 25.7 | 6.7 | 9.9 | 7 | 3.87 |
| test/editor_hint_columns.rb | 2 | 24.0 | 6.1 | 9.3 | 7 | 3.95 |
| test/editor_motions.rb | 2 | 24.8 | 6.7 | 9.7 | 7 | 3.70 |
| test/runner/run_all.rb | 2 | 69.6 | 15.3 | 29.0 | 9 | 4.56 |

- Premise: the construct hunt of task 1 named no construct of carat's code beyond the three the earlier themes removed (the whole-library load by the narrower loads of task 3, the dropped seeds and the raisers without a return signature by tasks 2 and 4), so there is no fix left to rewrite and the rows before and after a fix are the one set above, which the narrower loads did not touch (the roots here are the editor, its tests, and the runner, which all load what they loaded). The use case ShowKeyHints, whose four-line public method ran the analysis past 280 s at an older pin, analyzes no longer than the editor test it resembles most: 24.7 and 25.7 s against 24.9 and 24.8 s, and its column-layout sibling 25.1 and 24.0 s.
- Reading: the hint tests and test/editor_motions.rb differ by 1 s, inside the noise of the repeats (24.0 to 25.7 s); the editor, its tests, and the runner carry the same 7 and 9 sweeps as in the measures of the sprint, and no ratio moved by more than the noise; what costs is the size of the program that remains (an_cls_facts 6 to 7 s for the editor, 15 to 17 s for the runner) and Spinel's own passes, which no rewrite of carat's code changes at this pin.
- Totals: the editor 24.0 to 25.7 s (bin/carat.rb 24.5 s), the runner 69.6 and 77.5 s against 69.0 to 72.9 s in the measures at the start of the change and 70.5 to 77.2 s after tasks 2 and 3, the same within about 5 percent and a fifth under the machine's other work; the group `constructs` of `tools/balloon_fixes_test.sh` fails when the hint test takes more than 1.5 times the motions test.


## The build parts as main leaves them

The four parts build-repeats (#404) left, each measured as main leaves it, at Spinel d6d4a5f0, in a copy of this change's tree after the themes of the narrower loads and the budgets (its Makefile, `tools/workflow.sh`, and the rows of `tools/tools_test.sh` for these parts are main's, so the figures are main's), compiled with the flags every compile carries, in one session, one run each (the noise of the compiles is about 10 s, the figures of the sections above). A part main gives already is recorded as given and not changed.

- Pin and load: d6d4a5f0, four cores and 15 GB, load average 0.8 to 1.8 over the session, other work of the session short and between the runs; the tools-test run of the copy fails 17 rows that read the repository's history (the copy has no `.git`), so its seconds are those of a run with about 1 percent of its rows failing early.
- make build (left): 79 s and 78 s for two runs one after the other with nothing changed in between, so the second analyzes and compiles the editor and `carat-gen-config` again; a verify runs it twice, the `build` stage and the smoke test's `make test-one`, which runs `make build` first (`test/smoke_*`), so the repeat costs 78 s of every verify and of every proof of a smoke test; `spin build -- FLAGS` never takes a binary for up to date (`extra == ""` in spin's source), so the Makefile has to know.
- The tdd proof (given): the memo of build-repeats keys each verdict by the commit, so a task whose commits are unchanged runs no command and costs 0 s; the proof of a new task is the red, the fix, and for a shared command the parent, each in a throwaway worktree, 4 s for a `make test-one` of a domain test (test/domain_buffer.rb) and 38 s for an editor test (test/editor_motions.rb), so up to about 115 s for a shared editor command, and the memo's rows of `tools/workflow_test.sh` (hit, key, parallel, docs, worktree retry) pass in 9 s; main gives the part, so none is changed (the section below says how it keys).
- make diagnose (left): 400 s for its three roots (`bin/carat.rb`, `bin/carat-gen-config.rb`, the runner) after a `make test-build` of 118 s in the same tree, run by hand and in no stage of verify; the doctor compiles each root three times (C only for the unsupported, unresolved, and requires legs, `--emit-rbs` for inference and advice, and a build with `--line-map`), so the runner, 70 s of analysis a time, is analyzed three times beside test-build's own, though test-build's report carries the same legs.
- tools-test (left): 580 s in the copy, of which `tools/workflow_test.sh` runs 76 s in its every-group row and 21 s again in the five subset rows (2 s, 0 s, 8 s, 0 s, 2 s, and 9 s: the runner's answers, the agent starts, and the ship steps 8 s, the memo's groups 9 s, the shared tdd groups 2 s), which name groups of its default list the every-group row runs, so about 19 s of the subsets are repeated.

## The tdd proof, as the memo gives it

The memo of `tools/workflow.sh` tdd is the part that runs the proof only for the tasks whose commits changed, so the task asks for no code: this section records how it keys and how it is read, and the group `tdd` of `tools/build_wiring_test.sh` fails if the record or the memo's rows go.

- Key: the kind of run (parent of the red, red, fix), the commit, the normalized command (`./` dropped and spaces squeezed), the sha256 of `tmp/.toolchain/bin/spinel` (`none` without it), and the pin, one file a verdict under `build/workflow/memo/`; a refusal is never stored, so a flaky run is tried again.
- Hit: a task whose commit and command are the ones of an earlier run of the same compiler and pin reads its verdict and runs nothing, in the proof after a review round (which adds only the commits of the review tasks) and after a retried start (a rebase rewrites the commits, so it is new keys, as it must be); the groups `tdd-memo-hit` and `tdd-memo-key` of `tools/workflow_test.sh` show a hit skipping the run and a new commit, command, compiler, or pin missing it.
- Seconds: a hit costs the sha256 of the compiler and a file read, under 1 s; a miss is the red, the fix, and for a shared command the parent, 4 s to about 115 s a task as measured above (the council's 885 s median of a proof before #404 was every task's every run); the commands of this theme take 0.04 to 2.7 s in the throwaway worktree, since they read files and stub toolchains.
- Change: none, since main already gives it; a second memo, a key on the files a task's test reads, or a proof skipped by the diff would weaken what the proof shows (that the red fails and the fix passes at those commits), so none is added.

## The build parts left, before and after

The three parts main leaves, changed in this change, each with the row that fails before its change (`tools/build_wiring_test.sh`), and measured in a copy of the tree at the head of this theme, at Spinel d6d4a5f0, in the same session and the same order as the measures above.

- make build: a stamp, `build/build.stamp`, written after a build that passed and removed before one starts, holds the flags and the binaries; `make build` compiles nothing while the stamp is older than no file of `bin/`, `carat/`, and `spin.toml` and than the installed `spinel`, every binary is there, and the stamp holds the same flags and binaries. Before 79 s and 78 s; after 86 s for the first (cold, the copy's first build in its tree: the same compile within the noise) and 0 s for the second, which prints `spin build: up to date`; every verify and every smoke-test proof loses its repeat, 78 s. The group `fresh` shows a second build with unchanged sources running no spinel and a changed library file, program, flag, spinel, a missing binary, and a build that warned each building again.
- make diagnose: the doctor keeps its inference and advice legs on the runner and skips the four `make test-build` carries (`DIAGNOSE_RUNNER_SKIP`: build, unsupported, unresolved, requires, with the same flags and `SPINEL_WARN_UNRESOLVED`), so it compiles the runner twice and not three times, and reads the report test-build wrote (`build/test/run_all.timing`) through the guard, running `make test-build` first when the report is missing or older than a file of `carat.rb`, `carat/`, and `test/`. Before 400 s after a test-build of 118 s; after 280 s after a test-build of 126 s (the runner's third analysis and its `-O 0` build gone, 120 s); when the report is stale it costs the test-build of about 126 s on top, 406 s, which is the stage list's own compile and is no loss against the 400 s plus 118 s that had to run before. The stub rows of the guard tests (`tools/rbs_guard_test.sh`, `tools/rbs_strict_test.sh`, `tools/tools_test.sh`) start a diagnose with no report, since a report left by an earlier row holds that row's warning. The group `diagnose` shows the doctor's skip list on each root, the report reused, made again when stale, and failing diagnose on a warning it holds.
- tools-test: the four subset rows of `tools/workflow_test.sh` groups that its default list names leave `tools/tools_test.sh`, and the two groups the default run leaves out, run only by name (`tidy3`, `v1-records`, `v1-design`), stay in the rows that name them; each group of the default list runs once, in the every-group row, and `tdd-registry` reads that row and the list. Before 580 s in the copy (workflow_test.sh 76 s every-group and 21 s in the subset rows); after 503 s in the copy (every-group 72 s, the by-name rows under 1 s), the 19 s the subsets repeated gone from it, the rest of the 77 s within the noise of a whole tools-test (the machine's load differed between the two runs), 23 rows failing in the copy against 17: five of the six new ones were rows of the changes above that this theme then corrected (the conventions row of `make build`, which the README's pins read, and the diagnose rows of the guard tests), and the sixth, `tools-test-wrapper-status`, passes in the worktree.
- The whole of tools-test, run in the worktree after the three changes: 1252 of 1252 rows pass. Four rows that failed there before this theme (the generator kits of `tools/tools_backlog_test.sh` twice, `tools/rbs_tests_test.sh`, and `tools/architecture_map_test.sh`, whose copies lacked `carat/testing.rb` and `tools/load_budget.txt`, which `tools/new.sh` reads since the narrow require of task 3.6, and `TOOLS_RE` of `tools/rules.sh`, which did not match `carat/testing.rb`, a file `tools/tools_test.sh` reads) were corrected with the kits and one pattern; a real `make build` in the worktree took 87 s and the next one 0 s.

## What only Spinel can change

Seven entries of `docs/sprints/deferred.md`, each with its reduced reproducer, its figures at d6d4a5f0 and at 3f2edb3f (a scratch tree under the session's scratchpad, diagnosis only, never a pin), the file and line at both, and a group of `tools/spinel_pin_test.sh` that runs the reproducer through the toolchain of PATH and fails when the entry is missing, when a Site line of the entry no longer holds its text at the pin, and when the ratio it measures leaves the band the entry records: that is how a Spinel that fixed a cost, or made it worse, shows at a bump.

- U1 the cache (`upstream-cache`): ratio 1.2 of the second `--incremental` analysis over the first, the library root 29.0 s then 30.3 s.
- U2 the regression of 5d4a2888 (`upstream-regression`): `analysis_fixpoint` over `an_cls_facts` for the library root, 0.97 at the pin, 1.33 at 3f2edb3f, 6.9 at 5d4a2888 (the bisect's table above, copied into the entry).
- S1 (`upstream-sga`): 1.32 at the pin, 2.52 at 3f2edb3f; moving the poly-receiver test above the ask in a scratch tree gave a runner analysis of 81.6 and 78.0 s against 95.2 and 79.8 s at 3f2edb3f, the same toolchain's two runs differing by 15 s.
- S2 (`upstream-handed`): the reduced shape shows 1.34 and 1.12, small because the runner's cost is in `class_value_escapes` called for each boxed record `[]`, which only the newest Spinel does; the entry says so and gives the council's figure as the council's.
- S3 (`upstream-miscompile`): the reduced shape builds at both pins; the miscompile is seen only in the runner, and the entry names what the reduction lacks.
- S4 (`upstream-seeds`): an unreached writer drops a seed, 7 calls of `infer_write_types` against 3 at both pins.
- S5 (`upstream-reachable`): 3.91 at the pin, 4.45 at 3f2edb3f; its gain is inferred, since no patch exists.

The runner at the two pins (two compiles at a time on four cores): 82.3 s of analysis at d6d4a5f0 and 98.1 s at 3f2edb3f, the fixpoint 34.5 and 46.1 s, `infer_param_types_settle` 5.6 and 10.7 s, `an_settle_seed_boxes` calls=1 changed=0 at both. Under callgrind, `test/domain_buffer.rb` spends 33.5 and 34.6 billion instructions, 10.8 and 10.6 percent of them in `cf_solve`.

## The runner's shards, measured

The compile `make test-build` does of the runner (`-O 0 --incremental --warn-widen --strict-rbs`, to a binary, so the analysis, the C generation, and the C compiler) against the compile of four shards of it side by side, each shard holding about a quarter of the 417 tests (dealt round-robin by the files each loads, so each shard holds about 75 tests that load the whole library and about 27 that do not), in a copy of this tree under the session's scratchpad, never in the worktree. Cold is an empty cache directory for each variant; warm is the same directory again with the sources unchanged, which is what a one-line edit costs for the C (the analysis runs again, the units are served) and what a developer's tree and CI's restored `build/spinel-cache` give. The four shards share one cache directory, as `make test-build` shares `build/spinel-cache`. Three repeats of each, interleaved in one session (single cold, single warm, shards cold, shards warm, then the next repeat); the analysis column is the runner's `analysis` phase for the single compile and the slowest shard's for the four; the peak is the sum of the resident sizes of the Spinel processes, sampled every second.

- Pin and machine: Spinel d6d4a5f0, four cores and 15 GB, load average 0.2 to 4.4 over the session (the four shards fill the four cores while they run, the rest of the session was idle), one compile at a time of each variant.

| variant | cache | repeat | wall s | analysis s | peak MB |
| --- | --- | --- | --- | --- | --- |
| single | cold | 1 | 123.7 | 71.3 | 1892 |
| single | cold | 2 | 109.7 | 68.1 | 1391 |
| single | cold | 3 | 111.6 | 71.0 | 1395 |
| single | warm | 1 | 91.2 | 72.5 | 2481 |
| single | warm | 2 | 90.0 | 71.8 | 1395 |
| single | warm | 3 | 87.0 | 68.3 | 1419 |
| shards4 | cold | 1 | 126.3 | 63.9 | 4024 |
| shards4 | cold | 2 | 103.5 | 45.2 | 3282 |
| shards4 | cold | 3 | 104.5 | 43.7 | 3417 |
| shards4 | warm | 1 | 65.9 | 55.1 | 3338 |
| shards4 | warm | 2 | 57.8 | 47.6 | 3252 |
| shards4 | warm | 3 | 59.0 | 47.7 | 3301 |

- Noise: the three repeats of one variant differ by 14 s cold (109.7 to 123.7 s, the first repeat of each variant being the slowest, as the first compile of a session is) and by 4 s warm (87.0 to 91.2 s), so the sprint's band of about 15 s is the cold spread and four times the warm one.
- Cold: 115.0 s on average for the runner against 111.4 s for the four shards, a gain of 3.6 s, inside the band (the repeats overlap: 103.5 to 126.3 s against 109.7 to 123.7 s). The four shards compile the library's C units at the same time, each missing the cache for the units the others miss, so the C compiler's seconds are paid four times in the same wall seconds, and what the analysis wins (68 to 71 s against 44 to 64 s on the slowest shard) is spent there.
- Warm: 89.4 s on average for the runner against 60.9 s for the four shards, a gain of 28.5 s, almost twice the band, with no overlap between the variants (87.0 to 91.2 s against 57.8 to 65.9 s): the units are served, so what is left of the wall is the analysis, which four shards run side by side on four cores (44 to 55 s on the slowest, against 68 to 72 s for the runner alone: each shard pays the library's floor of about 40 s and a quarter of the tests' 30 s, and four processes on four cores slow each other by a fifth).
- Cost: the four Spinel processes peak at 3.3 to 4.0 GB together against 1.4 to 2.5 GB for the one, and keep the four cores busy for the compile, so another stage that runs at the same time (the tests, four at a time) waits; and a runner of a part of the tests is a program of its own for `--strict-rbs`, which the whole runner had hidden: the shards compiled at first refused 9 to 13 errors each ("parameter environment of begin_capture is declared Hash[String, String] but this call passes untyped"), from the four tests that hand `ProgramRead#read` an empty hash literal (`test/drivers_program_task.rb` and `test/drivers_program_task_cancel.rb` refuse alone, `make test-one` of them fails at the pin and at main; the other two refuse beside them), which task 7.5 types.
- Verdict: split into four shards compiled side by side by `make test-build`: the gain of the compile that the stages, CI, and a developer's tree repeat, warm, is 28.5 s, beyond the noise band; the cold gain is inside the noise, and no run is slower than the runner's within it (the cold means are 115.0 and 111.4 s). The whole runner stays as `test/runner/run_all.rb`, which requires every shard, for `make analysis-budget`, `make diagnose`, and `make build-baseline`, which measure the whole.

## The plugins in or out of carat.rb, measured

`carat.rb` ends with the require of `carat/plugins/registry.rb`, which pulls the seven plugins (40 files, with the plugin API) into every program that requires the library. The move would leave that require to `bin/carat.rb` and to each program that names a plugin. Of the 291 test programs that still load the whole library (after the narrower loads of task 3), 139 name a plugin (a plugin constant, the registry, `plugin_list`, or `with_plugins`) and 152 do not; the runner holds both kinds. The measure is `spinel -c -O 0 --warn-widen --strict-rbs` with `SP_TIMING=1` of each program, the `analysis` phase, in two copies of this tree under the session's scratchpad, never in the worktree: "in" is this tree, "out" is the same tree with the registry require removed from `carat.rb` and added after the library require of `bin/carat.rb` and of the 123 tests that name a plugin and require the whole library (the other 16 that name one require it narrowly already). Seven programs: the whole runner (`test/runner/run_all.rb`, which `make analysis-budget` compiles), `bin/carat.rb`, and a sampled test that names no plugin of each of five layers (adapters, drivers, editor, use cases, domain). Three repeats, interleaved in one session (the order of the two variants alternates with the repeat); the peak is the largest resident size of the Spinel process, sampled every half second.

- Pin and machine: Spinel d6d4a5f0, four cores and 15 GB, load average 1.0 to 2.1 over the session (a job of the session's machine ran beside the first quarter of it), one compile at a time.

| variant | program | repeat | analysis s | peak MB |
| --- | --- | --- | --- | --- |
| in | test/runner/run_all.rb | 1 | 75.0 | 1437 |
| in | test/runner/run_all.rb | 2 | 72.0 | 1437 |
| in | test/runner/run_all.rb | 3 | 73.2 | 1437 |
| out | test/runner/run_all.rb | 1 | 78.8 | 1426 |
| out | test/runner/run_all.rb | 2 | 74.6 | 1460 |
| out | test/runner/run_all.rb | 3 | 71.8 | 1418 |
| in | bin/carat.rb | 1 | 25.1 | 619 |
| in | bin/carat.rb | 2 | 22.7 | 632 |
| in | bin/carat.rb | 3 | 23.6 | 619 |
| out | bin/carat.rb | 1 | 25.4 | 660 |
| out | bin/carat.rb | 2 | 25.6 | 671 |
| out | bin/carat.rb | 3 | 26.0 | 647 |
| in | test/adapters_key_decoder_split.rb | 1 | 22.7 | 518 |
| in | test/adapters_key_decoder_split.rb | 2 | 23.1 | 501 |
| in | test/adapters_key_decoder_split.rb | 3 | 21.5 | 503 |
| out | test/adapters_key_decoder_split.rb | 1 | 16.8 | 429 |
| out | test/adapters_key_decoder_split.rb | 2 | 17.1 | 408 |
| out | test/adapters_key_decoder_split.rb | 3 | 18.8 | 404 |
| in | test/drivers_ansi_terminal_reply_grows.rb | 1 | 25.9 | 657 |
| in | test/drivers_ansi_terminal_reply_grows.rb | 2 | 25.0 | 645 |
| in | test/drivers_ansi_terminal_reply_grows.rb | 3 | 27.4 | 643 |
| out | test/drivers_ansi_terminal_reply_grows.rb | 1 | 20.0 | 538 |
| out | test/drivers_ansi_terminal_reply_grows.rb | 2 | 17.6 | 563 |
| out | test/drivers_ansi_terminal_reply_grows.rb | 3 | 19.5 | 538 |
| in | test/editor_cmdline.rb | 1 | 26.1 | 654 |
| in | test/editor_cmdline.rb | 2 | 26.1 | 682 |
| in | test/editor_cmdline.rb | 3 | 26.3 | 682 |
| out | test/editor_cmdline.rb | 1 | 19.7 | 544 |
| out | test/editor_cmdline.rb | 2 | 18.6 | 544 |
| out | test/editor_cmdline.rb | 3 | 20.4 | 562 |
| in | test/use_cases_docs_surface.rb | 1 | 18.8 | 493 |
| in | test/use_cases_docs_surface.rb | 2 | 18.3 | 493 |
| in | test/use_cases_docs_surface.rb | 3 | 19.4 | 483 |
| out | test/use_cases_docs_surface.rb | 1 | 18.5 | 484 |
| out | test/use_cases_docs_surface.rb | 2 | 17.1 | 503 |
| out | test/use_cases_docs_surface.rb | 3 | 19.1 | 493 |
| in | test/domain_theme_groups.rb | 1 | 21.4 | 544 |
| in | test/domain_theme_groups.rb | 2 | 18.7 | 560 |
| in | test/domain_theme_groups.rb | 3 | 21.5 | 563 |
| out | test/domain_theme_groups.rb | 1 | 22.2 | 544 |
| out | test/domain_theme_groups.rb | 2 | 19.5 | 544 |
| out | test/domain_theme_groups.rb | 3 | 23.5 | 553 |

- Noise: the same program differs from itself by 2 to 4 s at 25 s (`bin/carat.rb` requires the registry in both variants, the same 464 files, and reads 23.8 s "in" against 25.7 s "out", a 1.9 s difference of nothing), and the runner's three repeats of one variant span 3 to 7 s (71.8 to 78.8 s), so the sprint's band of about 15 s is two to four times what the machine adds by itself; the gain the move must show is that band.
- Runner: 73.4 s "in" (72.0 to 75.0) against 75.1 s "out" (71.8 to 78.8), no gain (1.7 s the other way, inside the spread), peak 1437 MB against 1460 MB: the runner holds the tests that name a plugin (158 of its 417 tests name one, 38 to 42 in each of the four shards), so it loads the seven plugins whichever file requires them.
- Entry point: `bin/carat.rb` loads the plugins in both variants, 23.8 s against 25.7 s, the control of the table: it gains nothing by construction.
- Tests: the three layers that load the library and need no plugin gain 4.8 s (adapters, 22.4 to 17.6 s), 7.1 s (drivers, 26.1 to 19.0 s) and 6.6 s (editor, 26.2 to 19.6 s), a quarter of the compile, with 90 to 120 MB less memory, and their repeats do not overlap; a use case test gains 0.6 s (18.8 to 18.2 s) and a domain one loses 1.2 s (20.5 to 21.7 s), both inside the noise. The best gain, 7.1 s, is half of the band and reaches only `make test-one` of the 152 programs that name no plugin, not the runner that `make test-build`, the stages, verify, and CI compile.
- Cost: the move edits `carat.rb`, `bin/carat.rb`, the 123 tests that name a plugin and require the whole library (and the 16 that require it narrowly are left as they are), adds a rule to `test/lint.rb` that fails a program naming a plugin it does not require, changes the binding Plugins section of `docs/architecture.md` and the wiring of `tools/new.sh` (`make new-plugin`), and leaves every new test that names a plugin one more line to remember; for no second off the runner or the entry point.
- Verdict: stay in carat.rb. The runner and `bin/carat.rb` gain nothing and the tests gain at most 7.1 s of the 15 s band, in one command a developer runs on one file, so `carat.rb` keeps the require of the registry, the design of the architecture stays as it is, and no task of this change edits a test or the lint for it; the entry `(plugins-out)` of `docs/sprints/deferred.md` records the figures and what would make the move worth its cost (a runner of shards of the tests that name no plugin, or `make test-one` as the compile a stage pays), and task 7.4, whose row fails when a program names a plugin it does not require, closes as gone since `bin/carat.rb` holds no registry require.

## The pull request title

The review found three commit subjects of the branch that begin with a capital word after the colon: `fix(t10-1)` and `test(t10-1)`, both reading "TOOLS_RE matches the shard files of test/runner", and `test(t15-1)`, reading "CI fetches the Spinel source before tools-test" (its `fix(t15-1)` begins in lowercase). The squash title is the pull request title, which `tools/workflow.sh` (TITLE_RE) requires to start with a lowercase letter, so the merge is not blocked, and the history is not rewritten, since a rewrite is not worth it for a capital in a name. The title of the pull request is a conventional commit subject of at most 72 characters that starts in lowercase, and never repeats the capital word of those three subjects.

- Title: `chore(compile-root-cause): find why a compile is slow and cut the load`
