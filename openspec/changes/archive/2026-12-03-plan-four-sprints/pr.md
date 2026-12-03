docs(sprints): plan four sprints from security to containers

## Summary

Plans the next four deliveries as four sprint files, one each for security and guards, features, deferred work, and containers, in the order the user confirmed. Work waited in queues, backlog files, and the deferred list with nothing the deliver workflow could pick up, so each item now sits in exactly one sprint task.

---

## Changes

- Add the security and guards sprint with 5 tasks: skill-guard, risky-config-pager, ex-files-lows, key-input-lows, and the remaining parts of lane-guard-lows-c.
- Add the features sprint with 3 tasks: explorer-look, background-theme, and finder-path-safe.
- Add the deferred sprint with 7 tasks holding the 10 entries of the deferred list, grouped where they touch the same file.
- Add the containers sprint with 4 tasks: container-port, containers-panel, containers-logs, and dockerfile-support, leaving out a shell in a container, Compose, remote hosts, and image building.
- Move 48 entries into the sprint files: 38 backlog entries (four backlog files emptied and removed) and the 10 sections of the deferred list, which keeps only its title.
- Update the feature and backlog queues to drop the planned items and record the delivery order after the facet and git sprints.
- Change the workflow tests that looked for moved entries in the deferred list so they find them in the sprint files by name.
- Add the archived OpenSpec change plan-four-sprints, with no delta specs because no editor behavior changes.

---

## Testing

- Run the sprint check on each of the four sprint files, all pass with 5, 3, 7, and 4 tasks.
- Run the workflow test groups tidy3, v1_design, round3b, and round5b, 18 of 18 pass.
- Run the security review of the worktree diff, which raised no security finding.
- Run the code review of the worktree diff, which raised one finding that task 2 of the security sprint wrongly said the rules edit stands alone in its commit, fixed in review task 5.1 with its own red test and then settled in the following round.

---

## Notes

Nothing is delivered by this change, and the council items A, B, D to H and the debugger items stay in the backlog pool. The three container names also leave pool item 9 of the feature queue.
