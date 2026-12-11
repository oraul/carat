# Design

## Context

What carat had when this plan was written:

- The pin is d6d4a5f0, on main 656bb0ec. The bump to 5d4a2888 (`docs/sprints/sprint.20261210T134632Z.md`, branch chore/spinel-bump-three) is being delivered.
- The bump adds a baseline table of the build time to `docs/spinel-notes.md`. It shows the analysis about 4 to 5 times slower for the runner and 2 to 3 times for one test, mostly in the fixpoint (infer_param_types_settle, infer_write_types), late widening, and method backstops.
- Every test program requires `carat.rb`, which has 402 requires (466 files for `test/domain_buffer.rb`). Every test is also compiled into one runner.
- `--warn-widen` printed 1,169 widened slots for one test program.
- 1,775 of the 2,473 defs under test/, bench/, and bin/ carry no signature. The lint rule of inline RBS reads carat/ only.
- `--incremental` caches only the C units. The analysis, about 86 to 94 percent of a compile, runs in full on every call, and make test-one recompiles every time.

## Decisions

- Nine sprints in three groups, in the order of the user's last decisions, which win over the earlier ones:
  1. full RBS coverage, back to back;
  2. the compile root cause of whatever the typing leaves;
  3. the Makefile and test workflow.
- The request asked for three sprints. The RBS group is split into seven, as the request allows when one sprint would be too large, cut by layer. A single RBS sprint would have to sign about 1,800 test methods and type five layers. Each layer sprint gets one area of code, so its review and its figures stay readable.
  - rbs-foundations comes first. It builds what every later sprint uses: the baseline target the user asked for in the first sprint, the origin count, the scoped guard, and the untyped reason count. It also types the harness and doubles every test goes through.
  - rbs-tests comes next or after the layers, as rbs-foundations' measurement decides. The user said to start with whichever side the numbers name.
  - The layer sprints follow in the order of their counts: domain, use cases with the ports, adapters with the drivers, plugins with the plugin API. This list is the order at planning.
  - rbs-strict is always last, since it turns the checks on for the whole program.
- Strictness by scope. Every test program loads all of carat, so no program belongs to one layer. "Turn them on for its layer's programs" becomes a guard that fails any compile on a widening or a strict-rbs error located in a path of a scope. The guard has two scopes, one for widenings and one for strict-rbs errors, so each layer adds itself to each in its own red commit. rbs-foundations finds out whether --strict-rbs refuses the compile or reports located lines at each pin, and builds the guard to fit.
- Timing. rbs-foundations runs beside the bump on d6d4a5f0 and merges main with the bump before it finishes, so its before figures are at both pins and its after figures at 5d4a2888. A later sprint that starts before the bump merges does the same.
- Measuring. Every RBS sprint records the bump's baseline rows (one test and the runner, cold and warm, plus a one-line edit) and the --warn-widen count before and after, through rbs-foundations' target. This shows how much of the 5d4a2888 regression the typing wins back.
- The root-cause sprint puts the cause before the fixes. Each candidate is measured before and after it is removed. Each cause the note names is reproduced by a probe kept as a pin test group. Each fix is tied to a cause. What only Spinel can change goes to the deferred list with a probe and its figures, at least the missing analysis cache and the regression if it is not won back.
- The Makefile sprint is plain about its limit: it can skip unchanged work, but it cannot make a changed compile's analysis faster. It keeps the guarantee of `rm -f $(ONE_BIN)` (#392) that no stale binary runs after a failed or warning compile. Changes to the workflow's own steps are proposed with numbers and applied only once the user approves; one the user does not approve goes to the deferred list.
- Standing rules in every sprint:
  - never an older Spinel;
  - a budget only ever tightened, never raised;
  - no check weakened, no test skipped, disabled, or quarantined, no assertion or snapshot comparison lost;
  - builds and tests only through make and Spinel.
- No item moves. The work comes from the requests alone, so no queue line or backlog file changes. The one deferred entry the user approved, "Accept a settled title that carries its finding", is added to `docs/sprints/deferred.md` in this change.
- Queue. One bullet is added to `docs/queue-feature.md` and the track A order line is updated. The queue is held to its byte budget of 6976 by shortening two bullets on delivered work ("merged since" now reaches #395, which covers #376 and #393).
- Every Where line gives the lines at planning (656bb0ec). The baseline table is cited on the bump's branch until it merges.

## Risks

- rbs-foundations and the bump both edit `test/lint.rb`, `test/lint_class_methods.rb`, `docs/spinel-notes.md`, and a few tests. rbs-foundations resolves these when it merges main with the bump.
- The shared toolchain under tmp/.toolchain may move to 5d4a2888 while rbs-foundations works. Each figure therefore names the pin it was taken at.
- --strict-rbs may refuse whole compiles rather than report located lines. If so, the per-layer strict scope needs another form, which rbs-foundations designs and records.
- Spinel may force some widenings that no signature or conversion can hold. Each is recorded with its chain in the deferred list, never hidden.
- The queue keeps 28 bytes of headroom. Whoever writes the measured order of the RBS sprints there may have to shorten another delivered line.
