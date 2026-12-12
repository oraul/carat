# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110415Z.md` has two tasks: type every slot Spinel widens in the layer (`rbs-plugins-unwidened`) and fix every signature the code contradicts there (`rbs-plugins-strict`). The layer is `carat/plugins/` (39 files), `carat/plugin_api.rb`, `carat.rb`, and `carat/version.rb`. Five themes, in order: the scope and the git plugins (1), the explorer, containers, and finder plugins (2), the tokenizers and the plugin API (3), the whole layer with its deferred entry and figures (4), the strict scope (5); a start applies one theme.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on Spinel d6d4a5f0, the toolchain this worktree has; the bump to 5d4a2888 is held until every RBS sprint has merged, so every figure names its pin.
- Parallel sprints (the user's decisions of 2026-12-11 and 2026-12-12): rbs-use-cases (`carat/use_cases/`, `carat/ports/`), rbs-adapters (`carat/adapters/`, `carat/drivers/`), and rbs-domain (`carat/domain/`) run beside this one, all from `50b97154`. This change keeps to its layer, merges `origin/main` before the archive and before the push whenever main moved, and resolves a conflict test first (the guard's path lists, `docs/queue-feature.md`, the figures of `docs/spinel-notes.md`); the design names below which figures were taken while the other sprints were open.
- What the zero covers (the user's decision of 2026-12-11, "Exclude Spinel's slots"): the widened slots and the `--strict-rbs` errors that carat's code controls and that start in the layer. The slots Spinel generates itself (the splat parameters `__condr` and `__condk`, a chain of unlocated notes, a value with no typed form) are left out by the rule of `classify` in `tools/spinel_warnings.sh`, never by a raised number; a slot an untyped caller in another sprint's paths starts is counted where it starts. What is left, with counts, is one entry of `docs/sprints/deferred.md`.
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
