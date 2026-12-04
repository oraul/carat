docs(sprints): add ruby-guard and scan-scheme-host to tools sprint

## Summary

Adds the two tools queue items `ruby-guard` and `scan-scheme-host` to the tools sprint, so every tools file is planned in one sprint. The user asked for all tools files in the same sprint, the two items had only a queue line and no backlog entry, and with no answer within 5 minutes the user's standing rule applied the recommendation to add both.

---

## Changes

- Add `ruby-guard` to task 1 of the tools sprint file (the guard), in its Source, Heading, Where, Accepted when, and Entry, with its queue line as its Entry
- Add `scan-scheme-host` to task 5 of the tools sprint file (the rules and the two scanners), in the same five fields, with its queue line as its Entry
- Record the amendment in the Decisions of the tools sprint file
- Remove both items from Pool item 8 of the queue backlog, which keeps `main-docs-lint`, and record the move in its Decisions
- Archive the plan-tools-additions OpenSpec change, which has no delta spec

---

## Testing

- Run the sprint check on the amended tools sprint file, which reports ok with 10 tasks
- Run the security review of the diff, which reports no open finding
- Run the code review of the diff, which reports no open finding

---

## Notes

The change is documentation only and changes no editor behavior, so it carries no delta spec. The fixes themselves happen when the tools sprint is delivered, and the delivery order of the sprints is unchanged.
