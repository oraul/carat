chore(plans): plan use-case-readers in four parts

## Summary

Plans the removal of every attr_reader and attr_accessor under carat/use_cases/ as four planned changes, delivered one at a time. The use cases expose their state as public readers, which makes them harder to maintain, and the user asked for the readers to become instance variables in the use cases only. The plan follows the model of use-case-surface parts a and b, where the WiringLedger records shared objects and the lint lists the readerless directories.

---

## Changes

- Add the plan of use-case-readers-commands, 4 tasks, covering actions, buffers, ex, files, history, search, and visual, 86 readers in 51 files
- Add the plan of use-case-readers-plugins, 10 tasks, covering plugins, 56 readers in 13 files, with PluginSyntax's registry made a private method
- Add the plan of use-case-readers-language, 4 tasks, covering completion, definitions, docs, and syntax, 85 readers in 29 files
- Add the plan of use-case-readers-core, 2 tasks, covering the top-level use cases, 87 readers in 23 files, after which lint refuses any attr_reader or attr_accessor under carat/use_cases/
- Add the archived OpenSpec change plan-use-case-readers with its proposal, design, and tasks
- Add the plan-readers-counts group to tools/workflow_test.sh, run from tools/tools_test.sh, which pins the test read counts of PluginHost's readers in the design

---

## Testing

- Run sh tools/workflow.sh plan-check on each of the four plans, all pass
- Run sh tools/workflow_test.sh plan-readers-counts, 7 of 7 pass
- Run the security review of the diff, no finding
- Run the code review of the diff, one finding, the test read counts of PluginHost's readers did not add up, fixed test first in task 5.1

---

## Notes

No editor behavior changes and no delta spec, so the change is skip_specs. The concerns under carat/use_cases/concerns/ and the readers of the adapters, plugins, drivers, and domain stay out of scope by the user's decision. The four plans are delivered in the order commands, plugins, language, core, after grep-speed and before containers-log-view.
