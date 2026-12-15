# Proposal: plan tools-test-speed

## Why

On 2026-12-14 the tools tests passed the runner's 600 s command limit twice in compile-root-cause's verify, which counted the stage as failed with no exit code. The user allowed 800 s ("If it fails, increase for 800") and asked for the improvement in its own pull request ("And let's improve it in another PRs :)"). Later the same day the user added items 4 to 8: the tdd proof's PATH, a local check shaped like CI, the merger's lookup by the full branch, and the bottleneck council's first and third ranks. The user then ordered it ("Please"): right after plans-into-changes, before make-test-workflow and the gated Spinel bump.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `openspec/changes/tools-test-speed/plan.md`, one plan of 8 tasks (change tools-test-speed, branch chore/tools-test-speed), with its `.openspec.yaml` (`skip_specs: true`) and a short proposal.md.
- Record the order in the Decisions of `docs/queue-feature.md`: tools-test-speed first after plans-into-changes, before make-test-workflow and spinel-bump-three, with cf-solve-notes allowed beside it.

## Out of scope

- Any delivery or code change. The plan does those.
- The council's later ranks (2, 4 to 10), which are for a follow-up request.
- The frozen plans of make-test-workflow and spinel-bump-three, which stay as written.
- Backlog, queue, and deferred entries: none holds this work, so none moves.

## Impact

- One new planned change under `openspec/changes/tools-test-speed/`.
- One Decisions bullet in `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
