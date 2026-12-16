chore(sprints): plan grep-speed for the grep picker and paste

## Summary

Plans the grep-speed sprint, which makes the finder's grep picker faster per key and makes a paste into a search run one search instead of one per character. The user asked for both on 2026-12-14, saying the grep could be faster and that pasting a string into the search lags, and decided to deliver them in one sprint. No editor behavior changes here: the sprint measures first and the delivery that follows makes the changes test first.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261214T043844Z.md with two tasks in the order the user asked, the grep picker measured and then made faster per key, and a bracketed paste into the command line run as one edit, one search, and one prompt update.
- Record the user's decisions in the sprint: both tasks in one sprint, nothing sent to Spinel, every allocation budget only tightened, and the sprint placed last on track A, delivered only when the user asks.
- Add the OpenSpec change plan-grep-speed, archived with its proposal, design, and one task for writing the sprint, with no delta spec since no editor behavior changes.

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, it passes.
- Run the tools/gates.sh pr-body check on this body, it passes.
- Run the security review of the diff, which ended a round with no finding.
- Run the code review of the diff, which ended a round with no finding.

---

## Notes

The other planned sprint files are unchanged, and the compile-root-cause sprint, delivered at the same time, is not touched. The queue file docs/queue-feature.md is at its size budget, so the order is recorded in the sprint and in the change design only. The sprint measures before it changes anything, so the memo of earlier grep results named in task 1 is a hypothesis from reading the code, not a decision.
