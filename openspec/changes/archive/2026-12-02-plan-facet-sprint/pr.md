docs(plan): plan the facet design items into one sprint

## Summary

Plans every Facet design item into one sprint file, so the deliver workflow can pick the whole set up as one delivery. The user asked on 2026-12-02 for all ten items in one sprint with no split, and they waited as a single line of the feature queue.

---

## Changes

- Add docs/sprints/sprint.20261202T093540Z.md, ten tasks in the user's order: dim-backdrop, float-polish, separator-styles, glyph-audit, plugin-ui-tokens, finder-refined, key-hints-dock, start-gem, diagnostic-text, explorer-git
- Name the disputed security Low (3) in the plugin-ui-tokens task, which keeps its fifth place because the user's order wins over security-first ordering
- Remove the Facet waves line from docs/queue-feature.md and renumber the later Pool items
- Move eight backlog headings out of five files under docs/backlog/ and copy each whole into the task of the item that closes it: float-polish, plugin-ui-tokens, finder-refined
- Point each task's Where and Accepted when at the code at HEAD, such as the float titles now painted by carat/adapters/float_painter.rb
- Archive the plan-facet-sprint OpenSpec change, with no delta spec because no editor behavior changes

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, which reports ok with 10 tasks
- Run sh tools/gates.sh origin, which reports ok
- Not run in this step: the security review and the code review, since the diff holds only planning documents, the sprint file, the queue and backlog edits, and an archived change, with no code

---

## Notes

Planning only: the feature hold of 2026-11-23 still stops any delivery of this sprint until the user lifts it. Ten medium items are a large delivery, so whatever a contributor start leaves open goes to docs/sprints/deferred.md with its whole entry. The one-accent item of docs/design.md section 7 and the other Pool items stay out of scope.
