fix(workflow): harden the deliver resume and recovery

## Summary

Hardens the deliver workflow so a delivery survives the runner, agent, and resume failures that stopped or undid runs on 2026-12-04. Twelve defects of the workflow met in those runs each stopped a run, re-ran an hour of work on a resume, or undid committed work, and they had only been patched in a temporary session copy of the script. The general fixes are ported into the script, the agent files, and the guard, each test first, and the one-off lines of the session copy are left out.

---

## Changes

- Read the run-exit line of a runner answer before a trailing exited-with-code line, run a command once more when its answer holds no run-exit line, in a subshell form that the runner also gets to run itself in the same start so a resume stays positional, and fail closed on a second miss
- Run tdd detached into a log named after the head under proof, with up to 14 waits of at most 540 seconds, a wait ending in still running counting as still running, and a wait that fails at once when the run ended without its run-exit line
- Start an agent that ended without StructuredOutput once more, count a second contributor miss as a partial start, stop the run naming the agent on any other second miss, and stop at once on any other thrown error with its text
- Give verify after a merge of main up to 2 contributor fixes, and hand the FAIL lines of a failed push to the contributor, then review, verify, and push again up to 2 times, reading the reviewed head when the push runs
- Refresh the gates copy from origin main before every gate group, and copy the committed pr.md back into body.md and the title file before the push writes pr.md, so a resume never undoes a pr.md fix
- Make a failed tdd proof with no output and a runner start that missed twice stop the run with a reason, instead of reading as a passed verify or being handed to a contributor
- Refuse workflow.sh tdd for the contributor profile of tools/agent_guard.sh, say so in contributor.md, and end an earlier detached tdd run of the same change before a new one starts
- Add an optional reviews argument, an integer from 10 to 30, that raises the review limit for one run and is recorded in the report
- Document in contributor.md the one line shape of a review task that the settled check reads, and run the contributor on the top short tier alias
- Document the runner, agent start, ship step, and tdd behavior in docs/workflow.md and the runner fallback in runner.md, with new rows in tools/workflow_test.sh

---

## Testing

- Run sh tools/workflow.sh tdd on the change, which proves every done task by its own test failing before its fix and passing after, all pass
- Run the tools test groups of tools/workflow_test.sh for each task and each review finding, all pass
- Run the gates for the diff: tools/gates.sh pr-body on this body passes, and the stages the diff needs ran clean in verify
- Run the security review, a reviewer agent reading the diff from origin main, and it ended with no open finding
- Run the code review, a reviewer agent reading the same diff over three rounds that found six findings, all closed by test-first review tasks, and the last round ended with no open finding

---

## Notes

The tasks of the change are tools and workflow tasks only, so there is no delta spec and no editor behavior changes. Nothing under carat is touched. The one-off lines of the session copy, such as a review limit raised for one change by name, are not ported on purpose, and args.reviews is the general form of that grant. The contributor now runs on the top short tier alias of the agent files, so its starts cost more than before.
