chore(plans): plan rbs-escapes, a check for escaped rbs typing

## Summary

Adds the plan of rbs-escapes, a check that nothing escaped when the RBS typing was added. A read-only audit found that record members need no pin and that the carat-side slots the guard counts apart have no ratchet, so nothing stops either from growing. The plan holds five tasks in the order of the request and changes no editor behavior.

---

## Changes

- Add the plan of rbs-escapes with five tasks: classify the counted-apart slots, pin every Data and Struct member with a lint rule, close what a signature can close, ratchet the rest per root, and defer what only Spinel can change
- Add the proposal and design of the plan with the audit figures, the decisions, and the risks
- Add the change with skip_specs set, since it plans work and holds no delta spec
- Archive the planning change that wrote the plan, so the plan waits under openspec/changes/rbs-escapes for its own delivery

---

## Testing

- Run the plan check on rbs-escapes, it reports ok with 5 tasks
- Run the security review, it finds nothing to fix, since the diff holds only planning documents
- Run the code review, it finds nothing to fix, since the diff holds only planning documents

---

## Notes

The plan runs after use-case-readers because both touch signatures in carat/use_cases, and it never runs beside another delivery that changes the Makefile. The budgets are never raised: a member that can only be pinned untyped is offset in the same commit, or the contributor stops and asks. No backlog, queue, or deferred entry moves.
