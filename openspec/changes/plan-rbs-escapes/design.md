# Design

## Context

- main is at ab20f4ee, after D2 (#417), and Spinel is pinned at d6d4a5f0. Plans live in `openspec/changes/NAME/plan.md`.
- The session audited main 6ac9947b, read-only. Between 6ac9947b and ab20f4ee, carat/, test/, bench/, bin/, the Makefile, and the two guard scripts changed in one line each of `delete_path.rb` and `rename_path.rb`, and nowhere else.
- `inline_rbs_problems` (`test/lint.rb:1427-1455`) checks three things: a signature on every def, a type on every attr, and a reason on every untyped. It does not check a record member.
- The planner's own read at ab20f4ee found the same fifteen records as the session: 35 members in carat/ and 14 in test/. Two more `Data.define` and `Struct.new` lines sit inside string fixtures of `test/lint_map.rb` and `test/lint_headers.rb`.
- The guard's `classify` (`tools/spinel_warnings.sh:83`) counts every slot apart that has no located note and only says "untraced". It counts these as declared untyped. So an untraced slot at a signed method is counted as if lint held its reason.
- The runner is compiled as four shards (`test/runner/shard_1.rb` to `shard_4.rb`). The session measured only bin/carat.rb.

## Decisions

- One plan with five tasks: items 1 to 5 of the request, in its order. It is not split.
- No security item is in the request, so none comes first.
- Task 1 builds a classifier over the guard's log, tested on fixture logs. The classifier does not change the guard's verdict. Tasks 3 and 4 then count by the same classes.
- The budgets are never raised. A member that can only be pinned untyped with a reason is offset by typing another reasoned untyped of the same budget, in the same commit. If no offset is found, the contributor stops and asks the user.
- An override's return pin applies only when every definition of its family declares it (`docs/spinel-notes.md:44`). So task 3 signs a base, its override, its drivers, and its doubles in one commit.
- Task 4's held counts are defined once each, as UNTYPED_REASONS is. They are set at the figures measured after task 3, and only lowered. The Spinel-made and toolchain classes are not ratcheted.
- The deferred entries for the slots Spinel makes (`docs/deferred.md:133-271`) and the Manifest#bindings entry (`:273`) stay where they are. When one of them already holds a class, task 5 adds its new figures there as a row, not a second entry.
- Order: the delivery runs after use-case-readers, since both touch signatures in carat/use_cases. If it changes the Makefile, it never runs beside another delivery that changes the Makefile. The queues are not touched, as for the plans written since D1: the order is in the plan's Decisions line and here.
- No item moves: no backlog entry, queue line, or deferred entry holds this work.

## Risks

- A pinned record member could refuse a construction that passes today, such as the empty literals a plugin passes in a Manifest. Task 2 types what Spinel accepts. A member that cannot be typed is pinned untyped with a reason, inside the budget.
- Signing a `# @rbs skip` method or an abstract base could drop a pin or add a `--strict-rbs` error. Task 3 keeps the old form wherever Spinel refuses the new one, and task 5 records it.
- The ratchet could fail on counts that differ between pins. Its counts name their pin, and a Spinel bump re-measures them. Only a fall in a count lowers it.
