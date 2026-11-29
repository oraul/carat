fix(workflow): ignore split inside code names and quoted headings in the plan guard

## Summary

Narrows the delivery workflow's plan-step guard so it stops a one-delivery run only when the planner itself splits the work. A decision that merely names a code name such as split.raised or quotes a backlog heading containing the word split stopped a user-decided run although nothing was split.

---

## Changes

- Fix splitAgainstUser in the delivery workflow to ignore the word split inside backticks, double-quoted spans, and code names such as text.split( or split.raised, while a split worded as a directive inside quotes still counts
- Add tools-test cases for a decision naming split.raised as gone, one quoting a heading with the word splits, one with a code call and a backticked word, and quoted real splits, keeping the existing cases unchanged
- Document the narrowed guard in the planner step of the README
- Record the plan, the queue, and one security finding in the findings file for this change

---

## Testing

- Run the security review of the committed diff, no blocking finding, one Low finding fixed in the change and recorded
- Run the quality review of the diff, no open finding
- Run the check stages at the head commit (docs-lint, dev-build, test-build, diagnose, bench-budget, tools-test, test-run, gates, metrics), all pass
- Run make spec-validate, all 56 items pass

---

## Notes

None
