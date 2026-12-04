docs(plan): plan the workflow hardening sprint first in line

## Summary

Plans the workflow hardening sprint, a sprint file of twelve deliver workflow defects, and puts it first in the delivery queue. The orchestrating session met these defects while running deliveries and patched each only in its own session copy of the workflow, so the fixes need to land in the repository through a delivery of their own.

---

## Changes

- Add a sprint file with twelve tasks, one per defect, each test first with a row in the workflow test script, in the order the user gave
- Add the OpenSpec change plan-workflow-hardening, archived, with a proposal, a design, and one task that checks the sprint file
- Record in the Decisions of the feature queue that this sprint takes the first free delivery slot, ahead of every waiting sprint on tracks A to D
- Record in the same Decisions the overlap rule of the user: sharing docs, openspec, the Makefile, and the tools test script is allowed

---

## Testing

- Run the sprint check on the new sprint file, it passes
- Run the pull request body gate on this body, it passes
- Run the security review on the diff, no finding, the diff holds only plan documents
- Run the code review on the diff, no finding

---

## Notes

This change plans work only and changes no editor or workflow behavior, so it has no delta specs. The delivery of the sprint itself, and the one-off lines of the session copy of the workflow, are left out of this change.
