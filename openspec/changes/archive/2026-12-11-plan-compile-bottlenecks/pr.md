docs(plan): plan full rbs coverage, compile root cause, make flow

## Summary

Plans the full-RBS and compile-time work as nine sprint files, queues them on track A, and records one deferred workflow entry. The user asked why a build takes so long, asked for the root cause rather than symptoms, and asked for full and strict RBS in every compile, with the typing running beside the Spinel bump and merging main with it before it finishes. No code and no editor behavior change here: the sprints do the work.

---

## Changes

- Add the rbs-foundations sprint: a make target printing the bump's baseline rows, a count of where widened slots start, a guard failing a compile on a widening, a reason required on every untyped, and the test harness and doubles typed.
- Add the rbs-tests sprint, then one sprint each for the domain, the use cases with the ports, the adapters with the drivers, and the plugins with the plugin API, every widened slot typed and each layer added to the guard once clean.
- Add the rbs-strict sprint turning strict signatures and the widening failure on for the whole program in every compile, and recording the figures won back.
- Add the compile-root-cause sprint: the cause measured with Spinel's reports, narrower loads per test program, the constructs that make the analysis balloon, and the requests only Spinel can answer.
- Add the make-test-workflow sprint: the suite measured part by part, test-one skipping an unchanged compile, a review of every build and test rule, and a faster suite with every assertion kept.
- Queue the nine sprints on track A of the feature queue, after Spinel bump three and before the deferred sprint.
- Add the entry "Accept a settled title that carries its finding" to the deferred list, as the user approved.
- Archive the plan-compile-bottlenecks OpenSpec change, with no delta spec.

---

## Testing

- Run the sprint check on each of the nine new sprint files, all pass.
- Run the origin gate of the gates script against origin main, passes.
- Run the security review of the diff, no finding, so no review task was added.
- Run the code review of the diff, no finding, so no review task was added.

---

## Notes

The user merges the Spinel bump knowingly although its own baseline records an analysis regression (the runner at 643 s against 179 s), and puts the typing first; the first sprint runs beside the bump and merges it at its end. The nine sprints are delivered later, one by one, in the queue order.
