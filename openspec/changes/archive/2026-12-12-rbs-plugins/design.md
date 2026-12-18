# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110415Z.md` has two tasks: type every slot Spinel widens in the layer (`rbs-plugins-unwidened`) and fix every signature the code contradicts there (`rbs-plugins-strict`). The layer is `carat/plugins/` (39 files), `carat/plugin_api.rb`, `carat.rb`, and `carat/version.rb`. Five themes, in order: the scope and the git plugins (1), the explorer, containers, and finder plugins (2), the tokenizers and the plugin API (3), the whole layer with its deferred entry and figures (4), the strict scope (5); a start applies one theme.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on Spinel d6d4a5f0, the toolchain this worktree has; the bump to 5d4a2888 is held until every RBS sprint has merged, so every figure names its pin.
- Parallel sprints (the user's decisions of 2026-12-11 and 2026-12-12): rbs-use-cases (`carat/use_cases/`, `carat/ports/`), rbs-adapters (`carat/adapters/`, `carat/drivers/`), and rbs-domain (`carat/domain/`) run beside this one, all from `50b97154`. This change keeps to its layer, merges `origin/main` before the archive and before the push whenever main moved, and resolves a conflict test first (the guard's path lists, `docs/queue-feature.md`, the figures of `docs/spinel-notes.md`); the design names below which figures were taken while the other sprints were open.
- What the zero covers (the user's decision of 2026-12-11, "Exclude Spinel's slots"): the widened slots and the `--strict-rbs` errors that carat's code controls and that start in the layer. The slots Spinel generates itself (the splat parameters `__condr` and `__condk`, a chain of unlocated notes, a value with no typed form) are left out by the rule of `classify` in `tools/spinel_warnings.sh`, never by a raised number; a slot an untyped caller in another sprint's paths starts is counted where it starts. What is left, with counts, is one entry of `docs/sprints/deferred.md`.
- The CI checkout (the red check of pull request 398): CI checks out the merge commit with two commits of history, so the commit of main a design names (the figures groups of `tools/rbs_helpers_test.sh` and `tools/rbs_plugins_test.sh`) can be absent, and `git merge-base --is-ancestor` then exits 128, not 0. A repository marked shallow that lacks the commit cannot say whether HEAD holds it, so the groups no longer fail on it there; a checkout with the whole history, or one that has the commit, is checked as before. Each script gets a `shallow` group that runs its figures group in a temporary repository, marked shallow and not, and tasks 8.1 and 8.2 close it.
- How a slot is counted: where its chain starts, the file of its last located note (the guard of rbs-foundations). `tools/rbs_plugins_test.sh` reads a compile's log with the guard's own rule (`tools/spinel_warnings.sh check`) against the paths of a group, as `tools/rbs_helpers_test.sh` does, and for `--strict-rbs` also fails an error whose text names a path of the layer (Spinel locates a contradicted call at the root of the compile, line 0, so the guard's location rule alone would not see it).
- The red of a task is its group of `tools/rbs_plugins_test.sh`, added with its test commit; a group that compiles uses the toolchain of `PREFIX` and the programs named in the task, which all load the whole library through `carat/test_support.rb` or `carat.rb`.

## What typing the layer taught

Found by compiling `test/plugins_explorer.rb` and `bin/carat.rb` with `--warn-widen` after each change and reading the chains (170 slots started in the layer for the explorer test, 169 for bin/carat.rb, before any change):

- A `-> void` method whose last expression is an `if`, a `case`, a call on the host, or a bare `return` mixes kinds (an Integer assigned, a `Response` answered, nil) and widens its return though it is declared void, and so does every method that returns its call: the plugin methods now end in `nil`, which took the explorer test from 170 slots that start in the layer to 10 (the rest of the 170 were chains of these returns, most of them born at a `host.message(...)` call). The `Host` family's own returns are untyped (the base raises and the override's return is a synthesized node, Spinel's own), and a pin on the base alone is refused as not applied while any definition of the family, `PluginLink` or a test double, lacks it, so no plugin relies on a pin: the plugin ends the method, so the value is never returned.
- An empty `{}` or `Array.new(n, false)` passed on to a method whose parameter is pinned widens the parameter (`add_group`'s `marks` and `cuts`, `LineDiff`'s `kept`): the hashes are built from a typed literal and cleared, the flags are Integers, and the same change removes the two `--strict-rbs` errors of the panel's `@marks` and `@cuts`.
- A list of program objects handed to a reader that takes the list widens it for every caller (`Tree#child(list, i)`): `Explorer::NodeList` holds the pinned list and a typed reader, as `PluginEntries` does.
- An untyped value of a host answer (`host.list_dir(dir).lines`, `host.open_scratch(...)`) passed whole to a typed method widens its parameter: the plugin reads the fields it needs, converted with `to_s`, and never hands the answer on.

## Risks

- A fix that moves a value changes behavior: every existing row and snapshot must pass, and `make test-run` is run on the layer's tests after each theme.
- The `Host` family's untyped returns are the use-case layer's (`PluginLink`) and the test doubles' to type; a pin on the base alone is refused ("not applied"), so the plugin side never relies on one.

## The typed plugin layer

The layer after the typing of tasks 1.1 to 4.1, measured on 2026-12-12 at d6d4a5f0, the pin the Makefile names (the user's decision holds the bump to 5d4a2888 until every RBS sprint has merged, so every figure names its pin and none is taken at 5d4a2888), on four cores shared with the other deliveries of that day. The tree before the typing is main at `50b97154`, the base of this change; the tree after it is this branch.

- main merged in: 50b971542f84634751e7f2b156a6eeabfc8d25be
- Figures taken while the other sprints were open: all of them. rbs-use-cases, rbs-adapters, and rbs-domain were open beside this change and `origin/main` had not moved since `50b97154` when the figures were taken, so the "before" rows are main as it was and the "after" rows hold only this layer's typing; a count of a slot located in `carat/use_cases/`, `carat/adapters/`, `carat/drivers/`, or `carat/domain/` (the `widened` column) will move when those sprints merge, and the figures of this section are not retaken for it; the layer's own columns (`in the layer` to `starting in the layer`) count the slots located in the layer or starting there, which another sprint's typing changes only by the hosts it types.

What is counted: a slot is counted where its chain starts (the guard of rbs-foundations), and a slot located in the layer or starting there is one of four kinds, as the entry of `docs/sprints/deferred.md` names them: made by Spinel (the splat parameters `__condr` and `__condk`, and the other slots no signature can name), declared untyped (held by lint with a reason), started by a caller elsewhere (located in the layer, starting in another), and starting in the layer, which is what the guard fails and which the typing brought to 0 for every root. `widened` is the number `make widen-origins` prints for the root (`--warn-widen`, every warning once); the other columns count each distinct slot once, so a root's `in the layer` is the sum of the four kinds after it.

Rows before the typing:

| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | one test | cold | 55 | 276 | 16707 | 7328 | 15133 | 35792 | 16512 | 20275880 | 1971 |
| d6d4a5f0 | one test | warm | 39 | 381 | 18935 | 7755 | 14440 | 37048 | 0 | 20275880 | 1971 |
| d6d4a5f0 | one test | edit | 37 | 352 | 18242 | 7956 | 12936 | 34296 | 655 | 20275882 | 1971 |
| d6d4a5f0 | runner | cold | 192 | 604 | 57485 | 19210 | 56798 | 131802 | 49708 | 65694295 | 3261 |
| d6d4a5f0 | runner | warm | 130 | 689 | 52331 | 17348 | 54190 | 120610 | 0 | 65694295 | 3261 |
| d6d4a5f0 | runner | edit | 128 | 624 | 53740 | 19302 | 53790 | 119244 | 644 | 65694297 | 3261 |

Rows after the typing:

| pin | compile | cache | wall s | frontend | an_* | an_cls_facts | an_fixpoint | codegen_program | cc_compile | C bytes | widened |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | one test | cold | 44 | 295 | 17500 | 7460 | 12076 | 32826 | 9302 | 20256094 | 1800 |
| d6d4a5f0 | one test | warm | 38 | 288 | 17945 | 7164 | 13735 | 35014 | 0 | 20256094 | 1800 |
| d6d4a5f0 | one test | edit | 41 | 386 | 20048 | 8330 | 14694 | 37839 | 611 | 20256096 | 1800 |
| d6d4a5f0 | runner | cold | 179 | 633 | 51199 | 17174 | 54929 | 119688 | 49914 | 65453235 | 3073 |
| d6d4a5f0 | runner | warm | 130 | 621 | 55141 | 19433 | 54567 | 122201 | 0 | 65453235 | 3073 |
| d6d4a5f0 | runner | edit | 131 | 673 | 52541 | 17328 | 54719 | 120845 | 418 | 65453237 | 3073 |

One test is `test/editor_motions.rb` and the edit a comment line inserted after the first line of `carat/domain/buffer.rb` in a copy of the tree, as in the baseline of rbs-foundations.

The slots per root, before and after, from the logs of `make widen-origins` of each tree (the roots are the programs the groups of `tools/rbs_plugins_test.sh` compile):

| pin | typing | root | widened | in the layer | made by Spinel (splat, other) | declared untyped | started by a caller elsewhere | starting in the layer |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| d6d4a5f0 | before | bin/carat.rb | 1809 | 383 | 190 (136, 54) | 24 | 0 | 169 |
| d6d4a5f0 | after | bin/carat.rb | 1637 | 227 | 208 (140, 68) | 19 | 0 | 0 |
| d6d4a5f0 | before | test/runner/run_all.rb | 3261 | 433 | 208 (144, 64) | 41 | 0 | 184 |
| d6d4a5f0 | after | test/runner/run_all.rb | 3073 | 262 | 226 (148, 78) | 36 | 0 | 0 |
| d6d4a5f0 | before | test/plugins_explorer.rb | 1979 | 366 | 171 (114, 57) | 25 | 0 | 170 |
| d6d4a5f0 | after | test/plugins_explorer.rb | 1807 | 209 | 189 (118, 71) | 20 | 0 | 0 |
| d6d4a5f0 | before | test/editor_git_panel.rb | 1970 | 364 | 171 (114, 57) | 24 | 0 | 169 |
| d6d4a5f0 | after | test/editor_git_panel.rb | 1799 | 208 | 189 (118, 71) | 19 | 0 | 0 |
| d6d4a5f0 | before | test/editor_containers_panel.rb | 1969 | 364 | 171 (114, 57) | 24 | 0 | 169 |
| d6d4a5f0 | after | test/editor_containers_panel.rb | 1798 | 208 | 189 (118, 71) | 19 | 0 | 0 |
| d6d4a5f0 | before | test/editor_finder.rb | 1972 | 364 | 171 (114, 57) | 24 | 0 | 169 |
| d6d4a5f0 | after | test/editor_finder.rb | 1801 | 208 | 189 (118, 71) | 19 | 0 | 0 |
| d6d4a5f0 | before | test/plugins_ruby.rb | 1158 | 230 | 96 (60, 36) | 24 | 0 | 110 |
| d6d4a5f0 | after | test/plugins_ruby.rb | 1054 | 131 | 112 (62, 50) | 19 | 0 | 0 |

The layer's `--warn-widen` count in `bin/carat.rb` went from 383 slots to 227, the 169 that started in it gone; the made-by-Spinel kind grew by 18 (54 to 68 of the other kind) because a method that ends in nil and is versioned by Spinel gets a synthesized return, which no signature names and the guard leaves out; no slot located in the layer is started by a caller elsewhere, in any root.

- Reasoned untyped in the layer: 9 before, 8 after

- Reasoned untyped in the layer after rbs-escapes: 8 before, 10 after

The count of the whole tree held by `UNTYPED_REASONS` of `test/lint.rb` goes down with the typing of the layer and is lowered by task 5.3, with the layer's strict scope, so the budget moves once for both.

- Analysis won back: none that shows. Spinel's analysis of the root, `SP_TIMING=1` in the logs of `make widen-origins`, took 130.2 s before and 127.7 s after for the runner, 37.3 s and 36.4 s for `bin/carat.rb`, 41.7 s and 40.6 s for the explorer test, 41.5 s and 41.8 s for the git panel test, 38.5 s and 38.3 s for the containers panel test, 34.6 s and 35.6 s for the finder test, and 29.0 s and 30.8 s for the Ruby plugin test, and the rows of `make build-baseline` show the runner cold at 57,485 ms of `an_*` before and 51,199 ms after, and one test cold at 16,707 ms before and 17,500 ms after, within the noise of four cores shared with other work; the re-narrowing rounds of the runner are 2 before and 2 after (and 2 and 2 for `bin/carat.rb`), so the budget of `make analysis-budget` is unchanged. The slots that started in the layer were 169 to 184 of 1,809 to 3,261, a tenth of the total or less, and what is left in the root, the 1,400 to 2,800 slots of the other layers and the test side, is what the other sprints type.

## The strict scope

Measured on 2026-12-12 at d6d4a5f0, the pin the Makefile names, with `--strict-rbs` (`make widen-origins` with `WIDEN_FLAGS='-c -O 0 --strict-rbs'`) on the seven programs the groups of `tools/rbs_plugins_test.sh` compile, `main` at `50b97154` merged in (the figures were taken while rbs-use-cases, rbs-adapters, and rbs-domain were open, so the errors outside the layer, which are theirs, move when they merge):

- No error is left located in the layer or naming it, in any root, after the widening fixes (the two errors of the git panel's `@marks` and `@cuts` went with their typed literals): no signature of the layer is contradicted by its code now, and no call of another layer contradicts one of the layer, so task 5.2 has no fix of its own and no row, and is closed by a search that finds nothing (`(gone: ! sh tools/rbs_plugins_test.sh strict)`: the group of the same name fails on an error located in the layer, with no place, or naming a path of it, so the search finds nothing while the group passes). A red commit cannot exist for it, and the strict scope of task 5.1 keeps it so: a build fails from now on on an error located in the layer.
- The errors outside the layer, counted and not failed by the guard: three in `bin/carat.rb` and in each of the explorer, git panel, containers panel, and finder tests (`carat/adapters/json_rpc_language_gateway.rb:743` and `:750`, and `carat/use_cases/plugins/file_requests.rb:96`, an untyped caller of `Boundary.copied_lines`), none in the Ruby plugin test, and fifteen in the runner (those three, two in `test/plugins_containers_table.rb` and `test/plugins_git_docs.rb`, `carat/adapters/editor_assembly.rb:685`, and the calls of `cancel` located at the root of the compile); they are the sprints of those layers' and of rbs-tests.
- The guard locates a strict-rbs error where Spinel does, at the annotation or at the call, and a call is located at the root of the compile with the place of the signature in the message; the scope fails an error located in it, so `tools/rbs_plugins_test.sh strict` also reads the message for a path of the layer.
- Reasoned untyped: 9 before and 8 after in the layer (`carat/plugin_api.rb` 5, `carat/plugins/` 3), each with its reason, and `UNTYPED_REASONS` of `test/lint.rb` from 143 to 142, the tree's count; the plugin API's five stay, since a plugin holds a table whose empty literal a pinned type refuses and the host's lists are the plugin API's own.
