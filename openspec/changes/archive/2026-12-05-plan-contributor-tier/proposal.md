# Proposal: plan the contributor's return to the middle tier

## Why

On 2026-12-05 the user asked to run the contributor agent on the middle tier again, not the top tier. The user saw it deliver in about the same time on the top tier, at a much higher cost. The user's words, each tier name written as its place in TIERS of `tools/rules.sh`: "And let's decrease the contributor again as [the middle tier] please, I'm seeing it's developing almost the same time as [the top tier] and [the top tier] is expensive". The deliver workflow delivers only sprint files, so this plan writes one small sprint file, first in line for the next delivery.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261205T125125Z.md`, 2 tasks:
  - the contributor's model: line moves to the middle short tier alias, the reviewer's, keeping effort high, its row in group contributor-tier of `tools/workflow_test.sh` changed first;
  - every doc or comment that says the contributor runs on the top tier is updated, with the reason, found by a grep first.
- Record the user's decision with the user's words in the Decisions of `docs/queue-feature.md`, the sprint first in line, before the Glass warm round 2 palette sprint.
- Trim merged work from that queue's Decisions to keep it within its budget: workflow hardening (#371) and tools (#368) are marked merged, and the sweeps line names its three sprint files as a range.

## Out of scope

- Any delivery, and any change to an agent file, test, or doc other than the queue and the new sprint file.
- reading-look (`docs/sprints/sprint.20261204T152748Z.md`), which is in delivery.
- Anything under `carat/`.

## Impact

- One new sprint file and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged.
