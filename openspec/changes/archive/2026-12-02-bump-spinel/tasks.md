# Tasks

## 1. The pin (sprint task 1, spinel-bump)

- [x] 1.1 Pin SPINEL_REF at 13ec4862 [sprint 1] (test: sh tools/spinel_pin_test.sh pin)
- [x] 1.2 Port Spinel's new respond-to generator (it reads lib/sp_poly_cold.c and src/core_class_methods.inc and writes twelve more arrays) into tools/spinel/gen_respond_to_tables.rb and regenerate the vendored header with make spinel-header, which the old header fails to build with [sprint 1] (test: sh tools/spinel_pin_test.sh header)
- [x] 1.3 Record the test-build and diagnose seconds at the new pin beside the old pin's in docs/spinel-notes.md [sprint 1] (test: sh tools/spinel_pin_test.sh timing)

- [x] 1.4 Stop test/adapters_screen_presenter.rb reusing the local painted for a theme and for a harness, which the new Spinel types poly and warns of (unresolved call open) in make diagnose [sprint 1] (test: make diagnose-one T=test/runner/run_all.rb DIAGNOSE_SKIP=behavior,build,inference,advice)

## 2. The notes (sprint task 2, spinel-notes-recheck)

- [x] 2.1 Recheck the dated facts of docs/spinel-notes.md (Symbol#to_s, String#inspect, Process.wait in a Fiber, private_constant, File.file? and FIFO opens, byteindex from a continuation byte) at 13ec4862 [sprint 2] (test: sh tools/spinel_pin_test.sh facts)
- [x] 2.2 Recheck the open notes (line[i, 1], destructured values, string returns, the empty array literal, slab release, versioned entries, when CONST folding, make types) at 13ec4862, and name each pitfall that is gone with its workaround for the workarounds theme [sprint 2] (test: sh tools/spinel_pin_test.sh open-notes)
- [x] 2.3 Leave no note citing 2f6c2486 as the pin [sprint 2] (test: sh tools/spinel_pin_test.sh pin-cites)

## 3. The concurrency facts (sprint task 3, concurrency-facts)

- [x] 3.1 Record in sections 1, 2.1, 8.4, and 13 of docs/architecture.md the concurrency facts confirmed at 13ec4862: Ractor has no runtime, the fiber scheduler is not supported, threads run in parallel on an M:N scheduler [sprint 3] (test: sh tools/spinel_pin_test.sh concurrency)

## 4. The workarounds (sprint task 4, spinel-workarounds)

- [x] 4.1 Run, keep, or replay the keys queued by a dispatch from step and from complete as dispatch's contract says, or drop the contract with its note [sprint 4] (test: make test-one T=test/editor_key_queue.rb)
- [x] 4.2 Guard ExRange against a continuation byte after a comma with a row that fails when the guard is removed [sprint 4] (test: make test-one T=test/domain_ex_range.rb)
- [x] 4.3 Guard MarkdownText against a continuation byte after a newline and inside a link target with rows that fail when a guard is removed [sprint 4] (test: make test-one T=test/domain_markdown_text.rb)
- [x] 4.4 Format Key::INSERT and an unknown code with rows, and fold KeyNotation's case when the pitfall still holds [sprint 4] (test: make test-one T=test/domain_keys.rb)
- [x] 4.5 Refuse a byteindex or byterindex offset outside Utf8.boundary in lint, the plugin_api.rb copy allowed [sprint 4] (test: make test-one T=test/lint_boundary.rb)
- [x] 4.6 Return typed records from lint's expected_declaration and typed_readers helpers, with no Carat::Json.element read left on them [sprint 4] (test: make test-one T=test/lint_records.rb)
- [x] 4.7 Close the entry of the language gateway's and SymbolOutline's untyped reads: at 13ec4862 both read every parsed value through Json.field, element, and reach, and no string-keyed read on a parsed value is left [sprint 4] (gone: grep -nE '[a-z_)]\["[^"]+"\]' carat/adapters/symbol_outline.rb carat/adapters/json_rpc_language_gateway.rb | grep -v -E '\["[^"]+"\] = |^[^:]*:[0-9]+: *#')

## 5. Review (round 1)

- [x] 5.1 Tag each task of sections 2 to 4 with the number of the sprint task it serves, not the first, which made the outcome step defer sprint tasks 2, 3, and 4 though their tasks are done, and drop the three deferred entries it wrote [review] (test: sh tools/spinel_pin_test.sh sprint-tags)
