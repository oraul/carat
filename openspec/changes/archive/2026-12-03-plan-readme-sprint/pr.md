docs(sprints): plan the readme rewrite sprint

## Summary

Plans the README sprint as one sprint file of one task, readme-rewrite, and records where it falls in the delivery order. The user asked for README.md, written for agents at 47,506 bytes, to be rewritten for people with its details moved to the docs that own them and a Mermaid flowchart of the delivery pipeline, so the deliver workflow needs a sprint file to deliver.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261203T223853Z.md with the task readme-rewrite, its scope as the user confirmed it, the diagram included
- Record the delivery order in the Decisions of docs/queue-feature.md: architecture and map, README, facet, git, then security, features, deferred, containers
- Add and archive the OpenSpec change plan-readme-sprint, with no delta spec since no editor behavior changes

---

## Testing

- Run sh tools/workflow.sh sprint-check on the new sprint file, ok with 1 task
- Run the red and green test of the one task of the change, the sprint check above, which passes
- Run the gates for this pull request body, BASE=origin/main sh tools/gates.sh pr-body, which passes
- Run the security review of the diff, the security review found no finding
- Run the code review of the diff, the code review found no finding

---

## Notes

This change plans only and delivers nothing, so README.md itself is not touched here. The entries of docs/backlog/README.md.md are cited by the sprint, not moved, because the task closes the obsolete ones and moves the others with their text when it is delivered.
