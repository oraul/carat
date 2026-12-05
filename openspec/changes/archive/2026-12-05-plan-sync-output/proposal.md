# Proposal: plan synchronized output into Glass warm look one

## Why

plan-glass-warm (#372) left synchronized output (`CSI ? 2026`) out of the plan, because the Glass warm council listed it with the eased scroll the user declined. On 2026-12-05 the user decided to plan it: "Yes, add the synchronized output to the plan". The deliver workflow delivers sprint files, so this plan adds it as one task to a sprint that already exists.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add task 8 to `docs/sprints/sprint.20261205T113101Z.md` (look one: the gutter, status bar, and chrome), written first in the file and delivered first:
  - every frame's one write opens with `CSI ? 2026 h` and closes with `CSI ? 2026 l`, around the existing cursor hide and show;
  - the leave sequence ends with `CSI ? 2026 l`;
  - never a DECRQM or any other mode query, no option, no configuration;
  - one line in `docs/architecture.md` beside the screen presenter's output rule.
- Extend that sprint's Decisions line with the user's decision, the delivery order (8, 1, 2, 3, 4, 5, 6, 7), and a note for the user: check once on a real Terminal.app that the private mode is ignored silently.
- Record the user's decision, in the user's words, in the Decisions of `docs/queue-feature.md`.

## Out of scope

- Any delivery.
- The other Glass warm sprints, the palette, look two, look three, and motion: unchanged.
- The numbers of look one's tasks 1 to 7, which other sprint files cite.
- The eased scroll, still declined.

## Impact

- `docs/sprints/sprint.20261205T113101Z.md` and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.
