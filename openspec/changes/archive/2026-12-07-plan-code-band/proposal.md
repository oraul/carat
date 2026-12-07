# Proposal: plan the code band sprint, candidate C, the padded band

## Why

The Markdown reading view's code bands look broken and unaligned. Highlighted tokens punch page-coloured holes in the band. A wide block makes the band's right edge ragged. A long line runs to the band's edge with no inset, and the code touches the band's top and bottom. A council of specialists and judges compared four candidates. On 2026-12-07 the user saw its page, asked about alignment and about blocks with more text, and decided: "Nice! So apply the recommendations". That is candidate C, the padded band, with every condition of the recommendation. The deliver workflow delivers sprint files, so this plan writes one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261207T171431Z.md` on track B, with five tasks in the user's order:
  - the band-ground fix first, on its own: a band layer, so tokens keep the band ground;
  - one band width, two-cell insets, the word wrap with a hanging indent, the label at the measure end, list-item code on the item's text column;
  - one fill-only band row above and below the code, at 24 bits and 256 colours only;
  - at 256 colours, a cursor-line index of its own;
  - candidate C's rule text in `docs/design.md`, with the delivery's delta specs for markdown-reading.
- Record the user's decision, in the user's words, in the Decisions of `docs/queue-feature.md`, and shorten two older lines whose words their sprint files keep.
- Add a note to the Decisions lines of the mermaid-diagrams sprint (`docs/sprints/sprint.20261204T152750Z.md`) and the motion sprint (`docs/sprints/sprint.20261205T113104Z.md`): they follow this sprint and take its band rule, and motion also takes its cursor-line index. Their scope does not change.

## Out of scope

- Any delivery.
- Look three (`docs/sprints/sprint.20261205T113103Z.md`), which is being delivered and is not touched.
- A per-block wrap toggle, and centring wide blocks like a figure (candidate D). Neither was chosen.
- The council's fallback, candidate B, which has no pad rows.

## Impact

- `docs/sprints/sprint.20261207T171431Z.md` (new), `docs/sprints/sprint.20261204T152750Z.md`, `docs/sprints/sprint.20261205T113104Z.md`, and `docs/queue-feature.md`.
- No delta specs (`skip_specs: true`). The delivery, code-band-padding, writes those for markdown-reading and color-themes.
- CLAUDE.md is unchanged, and no process file changes.
