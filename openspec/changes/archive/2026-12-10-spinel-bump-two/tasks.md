# Tasks

## 1. The pin

- [x] 1.1 Pin SPINEL_REF at d6d4a5f06dde0e9d452227096c5278f04d82596a, the newest commit of Spinel's default branch, and move the pin test and its tools_test rows to the new and old pins [sprint 1] (test: sh tools/spinel_pin_test.sh pin)
- [x] 1.2 Regenerate the vendored respond-to header at the new pin with make spinel-header, porting tools/spinel/gen_respond_to_tables.rb when Spinel's script changed [sprint 1] (test: sh tools/spinel_pin_test.sh header)
- [x] 1.3 Record the test-build and diagnose seconds at the new pin beside 13ec4862's in the compile-time note of docs/spinel-notes.md [sprint 1] (test: sh tools/spinel_pin_test.sh timing)
- [x] 1.4 End the void methods that keep a list on nil (StatusList#add and #cut, GitSigns deactivate and forget), which hand their array to the caller and make the new Spinel warn that the pinned Array[Class] stays boxed [sprint 1] (test: make test-one T=test/plugins_void_answers.rb)
- [x] 1.5 Stop the Ruby and Dockerfile plugins handing a list to the tokenizer's ids writer, which the new Spinel refuses in the whole program [sprint 1] (test: make test-one T=test/plugins_syntax_activate.rb)
- [x] 1.6 Stop the smoke test requiring open3, whose bundled tmpdir package makes spinel-doctor warn that delete is called on an int receiver, and refuse the three requires in lint [sprint 1] (test: make test-one T=test/lint.rb)
- [x] 1.7 Bring the test runner's analysis back to two re-narrowing rounds at the new pin: hand no untyped value to a signed parameter, and give every override of a method the one return signature its base has [sprint 1] (test: sh tools/spinel_pin_test.sh rounds)
- [x] 1.8 Recase a name that holds an illegal byte over its ASCII letters, since the new Spinel's downcase raises ArgumentError on it and the explorer lost its tree [sprint 1] (test: make test-one T=test/editor_explorer.rb)
- [x] 1.9 Sign the benchmark terminal's overrides as the port does, since make bench-budget fails on twelve Spinel warnings of overrides that do not all declare one return [sprint 1] (test: sh tools/spinel_pin_test.sh bench-signatures)
- [x] 1.10 Move the gen-one-lookup rows of the tools backlog test to the ported generator, whose hash of arrays grows with the core families and whose loop dedups its own names, so make tools-test passes again [sprint 1] (test: sh tools/tools_backlog_test.sh gen-one-lookup)
- [x] 1.11 GitSigns forget and BufferFeed clear end on nil with no row that fails first (finding: GitSigns forget and BufferFeed clear end on nil with no row that fails first) [review] (test: make test-one T=test/domain_buffer_feed_void.rb)
- [x] 1.12 utf8-comment-wrap group comment names a public_class_method comment this diff deleted (finding: utf8-comment-wrap group comment names a public_class_method comment this diff deleted) [review] (test: sh tools/backlog_sweep_test.sh utf8-comment-stale)
- [x] 1.13 Name the benchmark's file builder apart from the buffer's text_of, since Spinel emits a pointer type mismatch in the call of the buffer's that a newer C compiler refuses and make bench-budget fails in CI [sprint 1] (test: sh tools/spinel_pin_test.sh bench-cc)
- [x] 1.14 pull request text counts 19 tasks and omits task 1.13 and the bench groups (finding: pull request text counts 19 tasks and omits task 1.13 and the bench groups) [review] (test: sh tools/spinel_pin_test.sh pr-text)
- [x] 1.15 new pitfall found by task 1.13 is recorded in no note (finding: new pitfall found by task 1.13 is recorded in no note) [review] (test: sh tools/spinel_pin_test.sh notes-clash)
- [x] 1.16 pr-text group matches the group pin inside pin-cites (finding: pr-text group matches the group pin inside pin-cites) [review] (test: sh tools/spinel_pin_test.sh pr-text-whole)

## 2. The notes and the concurrency facts

- [x] 2.1 Recheck the dated facts of docs/spinel-notes.md at the new pin [sprint 2] (test: sh tools/spinel_pin_test.sh facts)
- [x] 2.2 Recheck the open notes of docs/spinel-notes.md at the new pin, and name each pitfall that is gone with its workaround for theme 3 [sprint 2] (test: sh tools/spinel_pin_test.sh open-notes)
- [x] 2.3 Leave no note citing 13ec4862 as the pin [sprint 2] (test: sh tools/spinel_pin_test.sh pin-cites)
- [x] 2.4 Confirm the concurrency facts of docs/architecture.md at the new pin and move the commit its lines name [sprint 2] (test: sh tools/spinel_pin_test.sh concurrency)

## 3. The workarounds

- [x] 3.1 Judge every workaround the notes name at the new pin with a probe and list each removal and each kept workaround in this change's design [sprint 3] (test: sh tools/spinel_pin_test.sh workarounds)
- [x] 3.2 Drop the public_class_method lines of Utf8 and TerminalBackground, whose pitfall is gone at the new pin, and refuse the call in lint [sprint 3] (test: make test-one T=test/lint_class_methods.rb)
- [x] 3.3 Fill the array of Config#merge_runs in place, whose empty-literal pitfall is gone for it at the new pin [sprint 3] (test: make test-one T=test/domain_rc_parser.rb)
