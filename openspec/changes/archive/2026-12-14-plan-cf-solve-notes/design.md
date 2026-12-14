# Design

## Context

- main is at c8c64e2f and Spinel is pinned at d6d4a5f0.
- Track A holds compile-root-cause (`docs/sprints/sprint.20261211T110417Z.md`), the gated Spinel bump (`docs/sprints/sprint.20261210T134632Z.md`), make-test-workflow (`docs/sprints/sprint.20261211T110418Z.md`), and grep-speed (`docs/sprints/sprint.20261214T043844Z.md`).
- Compile-root-cause task 1 writes a root-cause note in the section "Analysis, tests, and the runner" of `docs/spinel-notes.md`. Its task 7 adds the Spinel patches S1 to S5 to `docs/sprints/deferred.md`. S5 is the root fix that gates cf_solve and the fixpoint's id loops on reachability.
- At d6d4a5f0, an_cls_facts (src/analyze_cls.c:7257) runs cf_solve (:6695) three times: closed directed, open, and unified. It then meets the results. Each solve's round loop (:7025 to :7032, CF_ROUNDS 64 at :59) calls cf_node on every node each round. It skips only the scopes of dead protocols (f->dead, :1542), not the scopes compute_reachable (src/analyze.c:1582) left unreached, though that runs first.
- The figures come from a local scratch experiment outside the repository, on carat main 2d472b65, compiling with -c -O 0 --warn-widen --strict-rbs. For `test/domain_buffer.rb` the three walks take 2.9 s, 3.2 s, and 1.3 s. cf_solve is about 29 percent of the analysis inclusive, and cf_call about 21 percent. A local patch for idea 1 took an_cls_facts from 7.9 and 6.4 s to 1.7 and 1.8 s for that test, with the same generated code. It gave no gain for `test/runner/run_all.rb`.

## Decisions

- One sprint with one docs task, by the user's request. No security item is in the request, so none comes first.
- The note is local only. Nothing is sent to Spinel or its maintainers, and carat never pins a patched or forked Spinel (the user's decision of 2026-12-14).
- Idea 1 names S5 of `docs/sprints/deferred.md` instead of repeating it, since it is the same root fix.
- Ideas 2, 3, and 4 are written as not measured, each with what is unknown. Every figure names its pin and says it came from a local scratch experiment.
- The note says what each idea would win for carat only if Spinel itself made the change. It names compile-root-cause task 2's narrow loading as carat's own lever for the same cost.
- The sprint is delivered after compile-root-cause merges, because that delivery writes the root-cause note in the same section and S5 in the deferred list. It shares no file with make-test-workflow and may run beside it.
- No item moves: no backlog entry, queue line, or deferred entry holds this work. `docs/sprints/deferred.md` is not touched by this plan.

## Risks

- The line numbers of Spinel's sources hold only at d6d4a5f0. The note names the pin with every figure and every line.
- Compile-root-cause may reword or move its root-cause note. The task places the note next to whatever that delivery merged, and its test reads the whole section.
- Idea 1's soundness is open: Spinel sets reachable at 14 later sites. The note says so and draws no conclusion from it.
