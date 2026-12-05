docs(plan): plan the contributor return to the middle tier

## Summary

Plans one small sprint file that moves the contributor agent back from the top tier to the middle tier, the reviewer's tier, and updates the docs with the reason. The user measured the contributor delivering in about the same time on the top tier at a much higher cost, and the deliver workflow delivers only sprint files, so the request needs a sprint before it can land. No editor behavior changes in this pull request.

---

## Changes

- Add docs/sprints/sprint.20261205T125125Z.md with two tasks: the contributor model line moves to the middle short tier alias, keeping effort high, its contributor-tier row of tools/workflow_test.sh changed first; then every doc or comment saying the contributor runs on the top tier is found by a grep and updated with the reason
- Record the user decision, with each tier written as its place in TIERS, in the Decisions of docs/queue-feature.md, the new sprint first in line before the Glass warm round 2 palette sprint
- Trim merged work from the feature queue Decisions to keep it within its budget: tools (#368) and workflow hardening (#371) are marked merged, and the sweeps line names its three sprint files as a range
- Add the archived OpenSpec change plan-contributor-tier, with no delta specs

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, ok with 2 tasks
- Run make check-stage S=docs-lint, all checks pass, the feature queue at 6,949 of its 6,976 bytes
- Run BASE=origin/main sh tools/gates.sh static, every gate passes
- Run the security review on the branch diff, no finding
- Run the code review on the branch diff, no finding

---

## Notes

The sprint is planned only, nothing is delivered here. It reverses task 12 of the workflow hardening sprint, which moved the contributor to the top tier. The sprint edits .claude/agents/contributor.md, which the contributor rules card names, so its Decisions line records that the user decided this edit and the contributor applies it without stopping. No tier name is written outside an agent model line, as the scanner requires. reading-look, in delivery now, is not touched.
