# Proposal: plan the shared tdd command rule

## Why

On 2026-12-06 the user decided (option A, then "Recommendation" for how to land it) that several tasks may share one test file and its command, each task with its own red and fix commits. Today `tools/workflow.sh`'s tdd refuses any task whose normalized command another task already names, and the Glass warm round 2 palette delivery is stopped on exactly this: its tasks 4.2 and 7.1 both name one test file. The workflow judges a branch with main's tools, copied at Prepare, so the rule must reach main first in its own delivery; then the palette resumes with a fresh copy. The deliver workflow delivers only sprint files, so this plan writes one small sprint file, first in line.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261206T085212Z.md`, 2 tasks:
  - tdd stops refusing a command another task also names, and requires such a shared command to pass at the parent of each task's red commit, a lone command checked as before; ported from the palette branch's reviewed commits, the test first;
  - the tdd sentence of `docs/workflow.md` and the tdd entry of the header of `tools/workflow.sh` say the new rule, behind doc rows written first.
- Record the decision in the Decisions of `docs/queue-feature.md`, the sprint first in line, before the palette sprint; to stay within the queue's budget, the merged contributor tier line is marked merged (#376) and the merged range runs to #376.

## Out of scope

- Any delivery, and any change to a tool, test, or doc other than the queue and the new sprint file.
- Anything under `carat/`, and any other guard.

## Impact

- One new sprint file and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged.
