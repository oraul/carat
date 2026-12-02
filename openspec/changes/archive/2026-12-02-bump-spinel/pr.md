chore(spinel): bump the pin to 13ec4862 and settle its workarounds

## Summary

Moves the Spinel pin from 2f6c2486 to 13ec4862, the head of its master branch, so the fixes and library support of about 2876 later commits reach carat. The notes, the concurrency facts, and the workarounds that rest on the old pin are judged again at the new one, and the bump lands before the async sprint, as the user asked on 2026-12-02. No editor behavior changes.

---

## Changes

- Bump SPINEL_REF in the Makefile to 13ec4862e649cb93f58a39ba544812982b5f367f.
- Port Spinel's new respond-to generator in tools/spinel/gen_respond_to_tables.rb, which now reads lib/sp_poly_cold.c and src/core_class_methods.inc, and regenerate the vendored header, which the old one failed to build with.
- Remove the workaround of HandleKey#dispatch returning its queue, because the new Spinel keeps appends to an empty array literal, and keep its behavior with the new test/editor_key_queue.rb.
- Trim an ExRange address or range by bytes with the new Utf8.trim, so a continuation byte reaches its guard instead of raising from String#strip.
- Add the rows that keep the Utf8.boundary guards of MarkdownText and the INSERT and unknown-code forms of KeyNotation, whose case form the new Spinel compiles right.
- Add a lint rule that refuses a byteindex or byterindex offset outside Utf8.boundary, and return typed records from lint's expected_declaration and typed_readers helpers.
- Stop test/adapters_screen_presenter.rb reusing one local for a theme and a harness, which the new Spinel types poly and warns of in make diagnose.
- Recheck every dated fact and open note of docs/spinel-notes.md at the new pin, rewrite those that changed, and record the test-build and diagnose seconds beside the old pin's.
- Record in docs/architecture.md the concurrency facts checked at the new pin: Ractor has no runtime, the fiber scheduler is not supported, and threads run in parallel on an M:N scheduler.
- Add tools/spinel_pin_test.sh with its cases in tools/tools_test.sh, list it in docs/codebase-map.md, and archive the bump-spinel change under openspec.

---

## Testing

- Run make test, 130 of 130 tests pass.
- Run sh tools/spinel_pin_test.sh, all of its cases pass: pin, header, timing, facts, open-notes, pin-cites, concurrency, sprint-tags.
- Run sh tools/gates.sh static, all gates pass: trailer on 55 commits, content, snapshots, docs, scenarios, cases, attribution.
- Run the compile-time check of the notes at the new pin: make test-build took 116 s against 234 s at the old pin and make diagnose 137 s against 287 s, so the bump brings no compile-time regression.
- Run the security review of the review loop on the diff, which added no task to the change.
- Run the code review of the review loop on the diff, which found one issue in round 1, that tasks 2 to 4 carried the tag of sprint task 1 so the outcome step deferred tasks that were done, fixed test first as task 5.1 of the change.

---

## Notes

The pin stays a single change: no older Spinel is pinned to avoid a failure, and the async sprint and the feature hold of 2026-11-23 are untouched. The language gateway's and SymbolOutline's untyped reads needed no change, since both already read every parsed value through Json.field, element, and reach, so that task closes as gone. The open notes about a Spinel defect, such as the slab release on huge pages, are rechecked and stay open at the new pin.
