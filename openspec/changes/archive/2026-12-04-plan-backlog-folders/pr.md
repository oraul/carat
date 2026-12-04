docs(sprints): plan three folder sweeps for the rest of the backlog

## Summary

Plans three more cleanup sprints that sweep the rest of the backlog folder by folder, 37 tasks over more than ten folders per sprint. The backlog still held 235 files outside the earlier sweeps, written against older code, so each entry now moves whole into a task where it is triaged against main at delivery.

---

## Changes

- Add sweep five, the use cases, as a sprint file with 15 tasks, one per folder of carat/use_cases, holding 142 entries of 74 backlog files
- Add sweep six, the core and its edges, with 14 tasks over carat/domain, doubles, adapters, ports, drivers, plugins, config, bin, bench, carat.rb, and README.md, holding 163 entries of 85 backlog files
- Add sweep seven, the tests, docs, specs, and CI, with 8 tasks over 30 folders, holding 134 entries of 76 backlog files
- Remove the 235 backlog files whose entries moved whole into the sweeps
- Update docs/queue-backlog.md and docs/queue-feature.md: drop the items whose last parts moved, narrow the tidy items, renumber the Pool, record the plan, the hold of 33 files until Glass warm round 2 merges, and the overlap rule
- Narrow the first task of the deferred sprint file to the backlog files outside the folder sweeps
- Point the backlog-moved and review-backlog groups of tools/readme_rewrite_test.sh at the sweep sprints that now hold the README and conventions entries, and rename their two cases in tools/tools_test.sh
- Archive the plan-backlog-folders OpenSpec change, which has no delta spec

---

## Testing

- Run sprint-check on the three new sprint files and the narrowed deferred one, all report ok with 15, 14, 8, and 7 tasks
- Run tools/readme_rewrite_test.sh, all groups pass including backlog-moved and review-backlog
- Run the security review of the worktree diff against origin/main, no finding
- Run the code review of the worktree diff against origin/main, no finding

---

## Notes

No editor behavior changes, so there is no delta spec. Nothing is triaged here: each sweep checks its entries against main when it is delivered. The 33 held backlog files stay until Glass warm round 2 merges, since it re-skins them, and the 30 files of the file sweeps planned beside this run are untouched.
