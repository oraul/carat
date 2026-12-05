# Design

## Context

The user's request gives every value the task needs: the bytes, the no-query rule and its reason, the honest effect on the target terminals, the tests, the doc line, and the allocation budgets. The council files it came from are temporary, so the task copies those values in, and no file names a council report. No backlog entry or queue line holds the item. The user's request is its Source, and its Entry is the request's text.

## Decisions

- One task, in look one (`docs/sprints/sprint.20261205T113101Z.md`), as the user asked. Its code is `carat/adapters/screen_presenter.rb`, which no other look one task touches, so it cannot meet the other tasks.
- Task 8, not task 1. Tasks 1 to 7 keep their numbers, because other sprint files cite them. The task is written first in the file, and the Decisions line says the delivery order is the file's order: 8, 1, 2, 3, 4, 5, 6, 7. reading-nav did the same.
- The doc line goes to `docs/architecture.md`, whose review line for presenters states the terminal output rule ("one write per frame"). `docs/design.md` states no byte-level output rule.
- The leave test today asserts that `\e[?1049l` comes last. The task's Where line names it, since leave will now end with `\e[?2026l`.
- The Terminal.app check is a note for the user in look one's Decisions line, not a task. It sits beside the palette sprint's Mac glyph check by reference. The palette sprint is not edited, since nothing else in the Glass warm sprints changes.
- The feature queue's lane budget (6976 bytes) left 27 bytes free, so the new Decisions bullet is short and points to look one. To make room, two older lines are shortened, and nothing is lost:
  - the Track D bullet names its three sprint files as a range, as the Glass warm bullet does;
  - the sweeps bullet's widened overlap list points to the sweep sprint files, whose Decisions lines each list it.

## Risks

- Look one starts after the palette sprint merged and triages its Where lines against main as it then stands. The screen presenter's line numbers may move by then.
