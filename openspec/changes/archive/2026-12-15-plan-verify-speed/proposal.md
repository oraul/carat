# Proposal: plan verify-speed, the bottleneck council's later ranks

## Why

On 2026-12-14 the user asked: "Also invoke the council to check what's the next bottleneck in this compilation and test time. Taking almost a day to do a feature". The council (run wf_b02d181b-769, read-only, main 6ac9947b, Spinel d6d4a5f0) ranked ten changes. tools-test-speed (#419, merged as #422 at 888a1df0) took ranks 1 and 3 and left the rest out, as asked.

The session asked the user where the rest goes. No answer came within 10 minutes, so the session settled it by its recommendation, under the user's standing rule of 2026-12-14: "for anything that I take more than 10min from your question, follow your recommendation". The rest is planned now as verify-speed. It is delivered after make-test-workflow and rbs-escapes ("After make test put rbs escape"), and before the gated Spinel bump, which needs every step under 600 s.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `openspec/changes/verify-speed/plan.md`, one plan of 6 tasks (change verify-speed, branch chore/verify-speed), with its `.openspec.yaml` (`skip_specs: true`) and a short proposal.md. It holds ranks 2, 4, 5, 7, 9, and 10 in the request's order.
- Add to `docs/deferred.md` the content-keyed stamps for dev-build, test-build, and bench-budget. This is the second part of the request's item 1. The request plans it only if it is small, and it is not.

## Out of scope

- Any delivery, measurement, or code change. The plan does those.
- Rank 6, scoping the timed upstream-* pin probes by path. It narrows when a check runs, so it waits for the user's decision.
- Rank 8, plugins-out and a narrower editor harness. It stays in `docs/deferred.md`, as do the Spinel-only levers. Nothing is sent to Spinel or its maintainers.
- The frozen plans of make-test-workflow, rbs-escapes, and spinel-bump-three, which stay as written.
- The queues. The order is recorded in the plan's Decisions line and in the design, as for the plans written since plans-into-changes.

## Impact

- One new planned change under `openspec/changes/verify-speed/`.
- One new entry in `docs/deferred.md`.
- No delta specs (`skip_specs: true`).
