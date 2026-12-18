chore(spinel): bump the pin to 26bc71e3, the fourth Spinel bump

## Summary

Bump the pinned Spinel from 22c7b3d3 to 26bc71e3, the newest commit of Spinel's default branch at delivery, and drop the workarounds the new pin no longer needs. The pin had stood since the last bump and the user's own build with a newer Spinel stopped on a slot where a ProgramJob and an AsyncTask meet, so the pin is gated on the analysis and metrics budgets before it moves. The recipe is the one of the last bump: the gate first, then the pin, the notes rechecked, the workarounds removed, and the new support judged.

---

## Changes

- Bump SPINEL_REF in the Makefile to 26bc71e3 only after the gate held, and confirm that Spinel's header generator is unchanged so the vendored header stays as it is
- Fix the compile of the tests at the new pin: keep the readers of the two Spill doubles typed and give the time setter of ManualAsync a name no other class holds
- Lower four rows of tools/escape_budget.txt to the figures measured at the new pin, none raised
- Remove four private submit methods (CommandContainers, FakeContainers, InputController, ReadingRebuild) that handed a task to the port as its base, a pitfall gone at the new pin
- Take Mode.visual_kind back to a case on the constants and write the link of a plugin entry through link= without attach, both pitfalls gone at the new pin
- Recheck the dated facts, the open notes, and the concurrency facts of docs/spinel-notes.md and docs/architecture.md at 26bc71e3, and move every note that cited 22c7b3d3 as the pin
- Measure the upstream probes of docs/deferred.md again at 26bc71e3 and record the figures beside the old ones, with the build-time baseline of both pins in the design
- Judge each new Spinel support against carat's code and record that none changes a place, and fix the note that listed const_get with a runtime name as unsupported
- Move the pin tests of tools/spinel_pin_test.sh and tools/tools_test.sh to the new and old pins, and archive the change with its design

---

## Testing

- Run the gate at 26bc71e3 on four cores: make analysis-budget passes (ratio 4.16 against its bound 4.4 for bin/carat.rb, 5.47 against 6.2 for the runner) and make metrics-compare passes with every allocation figure equal to main's
- Run every verify step at the new pin, each within the 600 s guard: build 101 s, test-build 130 s, test-run 60 s (442 of 442 tests pass), tools-test 474 s, generators-check 163 s
- Run make widen-origins and make build at the new pin: no two kinds meet line for a ProgramJob and an AsyncTask and no failed slot
- Run the tdd proof of the workflow, which confirms all 27 tasks, each red test failing before its fix and passing after it
- Run the security review of the diff, no finding
- Run the code review of the diff, one finding (the queue pin comments and test names named only one of the two dropped bullets), closed test first by task 7.1 and then settled

---

## Notes

The user asked for this bump on 2026-12-17, to follow the plugin use cases change and the deferred change, both merged. At the pin make widen-origins prints no slot where a ProgramJob and an AsyncTask meet, so no code change was due for the slot the user saw, and the widen guard is as it was; Spinel's head moved on to a later commit after the pin was measured, which is a later bump. The analysis time of the runner grew (65993 ms against 49271 ms in the metrics, 34 percent) and stays inside the ratio over an_cls_facts, so the gate holds with no bound raised; the figures at both pins are in the design. No budget, ratio, cap, or guard was raised, nothing was sent to Spinel, and the shared toolchain of the main checkout is rebuilt at the new pin after the merge.
