# Design

## Context

The sprint file `docs/sprints/sprint.20261211T110417Z.md` has nine tasks: the root cause (1), narrower loads (2), the dropped seeds (3 and 4), the constructs that balloon the analysis (5), the build parts left (6), what only Spinel can change (7), and two measured decisions, the runner's shards (8) and the plugins out of `carat.rb` (9). The change has seven themes in the order of the sprint's tasks, except that the dropped seeds (tasks 3 and 4) come before the narrower loads: the check of task 3 is what measures the others. A start applies one theme.

## Decisions

- The toolchain (the user's decision, not asked again): the change is developed and measured on Spinel d6d4a5f0, the toolchain this worktree has. Every figure names its pin; the council's figures at 3f2edb3f are the reference and are not relied on until measured again here. What only Spinel can change goes to `docs/sprints/deferred.md` with its figures, never as a fork pin or an older Spinel.
- Every RBS sprint has merged (rbs-strict, `2d472b65`, last: every compile runs `--strict-rbs` and fails on a widened slot), and so have build-repeats (#404: its analysis-regression guard and the memoized tdd) and the root-cause plan (#405); no other delivery runs.
- Tasks 8 and 9 land only when the measured gain beats the noise band (about 15 s); otherwise the figures and the reason go here and to `docs/sprints/deferred.md`.
- Measures are taken through `make analysis-budget` (which compiles a root to C with `--warn-widen --strict-rbs`, through the guard), in a scratch copy of the tree under the session's scratchpad, never in the worktree, interleaved in one session, three repeats each, with peak memory read from `/proc` (VmHWM of the Spinel process) as `tools/build_baseline.sh` reads it. The machine has four cores and 15 GB; its noise floor is recorded with the figures.
- The probes are programs written into a temporary directory by the test script itself, compiled through `tools/spinel_warnings.sh run` with the flags `spin flags` gives and `-I` at the worktree, so no probe file lives in the repository. A probe asserts a ratio of two measures of one session, never an absolute second, because the time depends on the machine.

## Evidence

(filled in by the tasks of theme 1)
