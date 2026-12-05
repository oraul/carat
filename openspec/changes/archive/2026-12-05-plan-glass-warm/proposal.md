# Proposal: plan Glass warm round 2 and the reading-nav follow-up tasks

## Why

On 2026-12-05 the user decided two design councils: the Glass warm council, on the warm palette, and the design refinement council, on tables, alignment, comfort, colour blindness, and motion. The user took both recommendations, with two changes:

- No eased scrolling.
- The first three refinement choices approved: dark text #ded6ca, a quiet NORMAL pill, and bold headings.

The user also named who carat is for: a backend developer who reads documentation, markdown, logs, diffs, and long code in a terminal for long hours. The deliver workflow delivers sprint files, so this plan does three things. It writes Glass warm round 2 as new sprint files on track B. It adds follow-up tasks to the reading-nav sprint on track D. It sets the code bugs outside the look round aside in the deferred list.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261205T113100Z.md`, the palette, 11 tasks:
  - R1 background detection first;
  - carat-blue;
  - the final values dark and light with seven new roles;
  - the groups;
  - the icons;
  - the git diff groups;
  - the language server state;
  - no cursor line in a selection;
  - indent guides for the cursor's block;
  - docs/design.md renamed Glass warm and opening with who carat is for;
  - the floats' frameless tables.
- Add `docs/sprints/sprint.20261205T113101Z.md`, look one, 7 tasks: the grid into docs/design.md, the gutter, the chrome edge, the status bar, the split joints, the message edge, and the start hints.
- Add `docs/sprints/sprint.20261205T113102Z.md`, look two, 7 tasks: the float inset, modal placement, the depth step, cursor popups, the completion frame, the notice frame, and the key hint columns.
- Add `docs/sprints/sprint.20261205T113103Z.md`, look three, 7 tasks: the panel width, row fills, the git panel rows, the explorer row, the palette rows, grep columns, and the cut mark.
- Add `docs/sprints/sprint.20261205T113104Z.md`, motion, 7 tasks: the step tables, option.motion, the notice fade, the change flash, the gem and the spinner, the bench scenario, and the Motion section.
- Add three tasks and R7 to `docs/sprints/sprint.20261204T152749Z.md` (reading-nav): the table rhythm, the reading blocks, and the row ruler. Tasks 1 to 6 keep their numbers.
- Append six entries to `docs/sprints/deferred.md`: L11, L15, L16 (the diff as a split), N3, N8, and N9.
- Record the user's decisions, the new track B, and the reading-nav change in the Decisions of `docs/queue-feature.md`.

## Out of scope

- Any delivery.
- reading-look (`docs/sprints/sprint.20261204T152748Z.md`), which is in delivery.
- The other sprint files. The features sprint triages its explorer task against look three when it starts.
- The backlog files held for round 2 in `docs/queue-backlog.md`. They stay held until round 2's last sprint merges.
- The reading view's eased glide and the landing cue, which the user and the council left out. Synchronized output (`CSI ? 2026`) is also left out, since it is not a motion.

## Impact

- Five new sprint files, the reading-nav sprint file, `docs/sprints/deferred.md`, and `docs/queue-feature.md`.
- The review's wording test, `tools/glass_warm_plan_test.sh`, its refusal cases in `tools/tools_test.sh`, and its line in `docs/codebase-map.md`.
- No delta specs (`skip_specs: true`).
- CLAUDE.md: unchanged, no process file changes.
