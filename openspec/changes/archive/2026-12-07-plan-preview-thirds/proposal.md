# Proposal: plan the preview sprint, candidate B, thirds and an honest cut

## Why

Look two narrowed the finder's and grep's preview. At 120 columns it shows 53 code cells, down from 56, and cuts 21 of 28 matcher.rb rows with no mark. At 160 it shows 64 cells, down from 76. The fixed half split leaves the list mostly empty while the preview beside it cuts code, and a cut row reads like a finished one. A council of specialists and judges compared four candidates. On 2026-12-07 the user saw its page and decided: "Go on preview B and keep the planner choice". That means candidate B with its four grafts, grep at thirds like the finder. It also means the code band sprint keeps the planner's 256-colour cursor-line index. The deliver workflow delivers sprint files, so this plan writes one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261207T185512Z.md` on track B, with five tasks in the council's order:
  - the dim `…` on a preview line cut at the last text cell;
  - the grep preview hides the indent its shown rows share;
  - the list takes a third of the frame for the finder and grep, and grep's path column gives way before its code column;
  - finder paths are cut from the left, at a "/" when the tail fits;
  - where the depth step is not drawn, the float takes its cells back.
- Note the user's acceptance in task 4 of the code band sprint (`docs/sprints/sprint.20261207T171431Z.md`). Nothing else in that file changes.
- Record the decision, in the user's words, in the Decisions of `docs/queue-feature.md`. Two older lines are shortened to stay within the lane budget, and their sprint files keep the user's words.
- Add candidate D's stacked preview under 100 columns to `docs/sprints/deferred.md` as its own entry.

## Out of scope

- Any delivery.
- Look three (`docs/sprints/sprint.20261205T113103Z.md`), which is in delivery and is not touched.
- Candidates A and C, D's side-by-side split, and grep at half the frame. None was chosen.

## Impact

- `docs/sprints/sprint.20261207T185512Z.md` (new), `docs/sprints/sprint.20261207T171431Z.md` (task 4's text), `docs/queue-feature.md`, and `docs/sprints/deferred.md`.
- No delta specs (`skip_specs: true`). The delivery, preview-thirds, writes them for file-finder and command-palette.
