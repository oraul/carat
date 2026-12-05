chore(agents): run the contributor on the middle tier again

## Summary

Runs the contributor agent of the deliver workflow on the middle short tier alias again, the same tier as the reviewer, and keeps its effort high. The user measured the top tier delivering in about the same time at a much higher cost, so the top tier spent more for no gain.

---

## Changes

- Change the model line of the contributor agent file to the middle short tier alias, the one the reviewer reads, keeping effort high
- Change the contributor-tier row of tools/workflow_test.sh to expect place 2 of 3 of TIERS, written first and failing before the fix
- Document in step 2 of docs/workflow.md that the contributor runs on the same short tier alias as the reviewer, with the user's reason
- Add the workflow_test.sh group contributor-tier-docs, which checks that sentence and that no doc, agent file, spec, README, or tools comment puts the contributor on the top tier
- Add a tools_test.sh row running both groups, and archive the OpenSpec change contributor-tier with no delta spec

---

## Testing

- Run sh tools/workflow_test.sh contributor-tier contributor-tier-docs, 8 of 8 pass
- Run sh tools/workflow.sh tdd contributor-tier, which confirmed tasks 1.1 and 2.1, each red before its fix and green after, run exit 0
- Run the security review of the branch diff, no findings
- Run the code review of the branch diff, no findings

---

## Notes

This reverses task 12 of the workflow hardening sprint, merged as pull request 371, which moved the contributor to the top tier. The user decided that this sprint edits the model line of the contributor agent file; the reviewer, runner, and merger keep their model lines, and nothing under carat/ changes.
