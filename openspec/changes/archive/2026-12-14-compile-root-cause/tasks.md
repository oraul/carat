# Tasks

## 1. The root cause, measured and reproduced

- [x] 1.1 A program that requires the whole library and calls nothing analyzes several times longer than one that requires only the domain layer [sprint 1] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/compile_root_cause_test.sh load)
- [x] 1.2 The analysis follows what a program requires, not what it calls: unreached methods cost as much as reached ones [sprint 1] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/compile_root_cause_test.sh required)
- [x] 1.3 A dropped seed re-runs the whole fixpoint: a raising base with no return signature makes an_settle_seed_boxes change slots and the sweeps grow, a signature brings both back [sprint 1] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/compile_root_cause_test.sh rerun)
- [x] 1.4 The design holds the measures of the amendment at d6d4a5f0: the runner without the Plugin subclasses of tests, domain plus adapters only, json against domain_buffer, the memo's tree mode [sprint 1] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/compile_root_cause_test.sh figures)
- [x] 1.5 The design and the note name the first bad commit of d6d4a5f0..5d4a2888 and the per-pass table, or say why the bisect could not run [sprint 1] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/compile_root_cause_test.sh bisect)
- [x] 1.6 docs/spinel-notes.md holds the root-cause note: each cause with its figures and its probe group, and the open questions with what was tried [sprint 1] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/compile_root_cause_test.sh note)
- [x] 1.7 Every group of the probe script has a row of tools/tools_test.sh and the script is in the code map [sprint 1] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/compile_root_cause_test.sh wired)

## 2. The dropped seeds of the fixpoint

- [x] 2.1 A check run by make fails a root whose report prints an_settle_seed_boxes changed above 0, red on today's runner first [sprint 3] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/seed_reruns_test.sh guard)
- [x] 2.2 The key_of inputs, Manifest's bindings, and the manifest defs are typed and the runner's check passes [sprint 3] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/seed_reruns_test.sh typed)
- [x] 2.3 The design records the runner's sweeps, seconds, and refusal before and after the typing [sprint 3] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/seed_reruns_test.sh figures)
- [x] 2.4 The base Host answers a missing BufferView from read_buffer instead of raising [sprint 4] (test: make test-one T=test/plugins_host_read_buffer.rb)
- [x] 2.5 PluginLink and every Host double carry Host#read_buffer's signature [sprint 4] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/seed_reruns_test.sh host)
- [x] 2.6 The next raisers without a return signature that the guard names answer a failure, until no root shows changed above 0 [sprint 4] (gone: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/seed_reruns_test.sh named)
- [x] 2.7 The design records the library root's sweeps, re-runs, and seconds before and after [sprint 4] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/seed_reruns_test.sh library)

## 3. Narrower loads

- [x] 3.1 A lint rule fails a carat file that names a constant of a file it does not require, with a known good and a known bad case [sprint 2] (test: make test-one T=test/lint.rb)
- [x] 3.2 The library files that relied on carat.rb's order require what they name [sprint 2] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/narrow_loads_test.sh library)
- [x] 3.3 A budget of loaded files per sampled test program fails a program with the old require [sprint 2] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/narrow_loads_test.sh budget)
- [x] 3.4 The domain tests require only what they name, each under its budget [sprint 2] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/narrow_loads_test.sh domain)
- [x] 3.5 The plugin and use case tests require only what they name, each under its budget [sprint 2] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/narrow_loads_test.sh rest)
- [x] 3.6 tools/new.sh writes the narrow require, docs/conventions.md says it, and the design records each batch's figures [sprint 2] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/narrow_loads_test.sh generator)

## 4. The constructs that balloon the analysis

- [x] 4.1 Each remaining carat construct the root-cause note names is rewritten with a row that fails while it stands [sprint 5] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/balloon_fixes_test.sh constructs)
- [x] 4.2 ANALYSIS_MS and ANALYSIS_ROUNDS are tightened to the new figures where they allow, each by a row that fails at the old value [sprint 5] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/balloon_fixes_test.sh tighten)
- [x] 4.3 The design and the notes record the rows before and after each fix [sprint 5] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/balloon_fixes_test.sh figures)

## 5. The build parts left

- [x] 5.1 The design records each of the four parts as main leaves it, in verify seconds [sprint 6] (test: sh tools/build_wiring_test.sh measured)
- [x] 5.2 A second make build with unchanged sources does not invoke spinel, a changed source or flag builds again [sprint 6] (test: sh tools/build_wiring_test.sh fresh)
- [x] 5.3 The tdd proof runs only for the tasks whose commits changed, unless the memo already gives that [sprint 6] (test: sh tools/build_wiring_test.sh tdd)
- [x] 5.4 make diagnose reuses the report of test-build's runner, unless it no longer analyzes it again [sprint 6] (test: sh tools/build_wiring_test.sh diagnose)
- [x] 5.5 The subsets of tools/workflow_test.sh that the every-group row repeats leave tools-test, each group still run once [sprint 6] (test: sh tools/build_wiring_test.sh subsets)

## 6. What only Spinel can change

- [x] 6.1 Each cause only Spinel can remove has an entry of docs/sprints/deferred.md with its reduced probe and its figures at d6d4a5f0 [sprint 7] (test: sh tools/upstream_requests_test.sh entries)
- [x] 6.2 Each probe runs as a group of tools/spinel_pin_test.sh and fails while its entry is missing [sprint 7] (test: sh tools/upstream_requests_test.sh probes)
- [x] 6.3 The entries S1 to S5 carry their reproducer, figures, file and line, and gain [sprint 7] (test: sh tools/upstream_requests_test.sh patches)

## 7. The measured decisions

- [x] 7.1 The runner is split into shards only if the measured gain beats the noise band, and the design records the figures either way [sprint 8] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/runner_shards_test.sh decision)
- [x] 7.2 When split, a row fails when a test is in no shard or in two [sprint 8] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/runner_shards_test.sh coverage)
- [x] 7.3 The plugins leave carat.rb only if the measured gain beats the noise band, and the design records the figures either way [sprint 9] (test: sh tools/plugins_out_test.sh decision)
- [x] 7.4 The plugins stay in carat.rb, so bin/carat.rb holds no registry require and no row for a moved plugin is needed [sprint 9] (gone: grep -n 'plugins/registry' bin/carat.rb)
- [x] 7.5 The four tests that hand ProgramRead#read an empty literal give it a typed environment, so a shard that holds them compiles under --strict-rbs [sprint 8] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/runner_shards_test.sh typed)
- [x] 7.6 make test-build compiles the shards side by side, checks each one's analysis, and writes the runner that runs a test from its shard and the report the metrics read [sprint 8] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/runner_shards_test.sh build)
- [x] 7.7 make new-test adds a test to the shard with the fewest tests [sprint 8] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/runner_shards_test.sh generator)
- [x] 7.8 docs/conventions.md, docs/examples.md, and the code map say the shape of the runner [sprint 8] (test: PATH="${PREFIX:-$PWD/tmp/.toolchain}/bin:$PATH" sh tools/runner_shards_test.sh docs)

## 8. Review round 1

- [x] 8.1 Header comment still says run_all.rb runs the test with every other test in one program (finding: Header comment still says run_all.rb runs the test with every other test in one program) [review] (test: sh tools/compile_review_test.sh header)
- [x] 8.2 Host#move_cursor and Host#set_segment now answer a failure and no test covers either (finding: Host#move_cursor and Host#set_segment now answer a failure and no test covers either) [review] (test: sh tools/compile_review_test.sh stubs)

## 9. Review round 2

- [x] 9.1 make build freshness stamp ignores carat.rb, so an edit to the require graph leaves a stale binary (finding: make build freshness stamp ignores carat.rb, so an edit to the require graph leaves a stale binary) [review] (test: sh tools/build_wiring_test.sh inputs)
- [x] 9.2 Test-writing rule still says a test gets its require and when lines in test/runner/run_all.rb (finding: Test-writing rule still says a test gets its require and when lines in test/runner/run_all.rb) [review] (test: sh tools/compile_review_test.sh conventions)
- [x] 9.3 run_tests.sh header still describes the runner as compiled from run_all.rb, which holds every test (finding: run_tests.sh header still describes the runner as compiled from run_all.rb, which holds every test) [review] (test: sh tools/compile_review_test.sh run-tests)

## 10. Review round 3

- [x] 10.1 TOOLS_RE watches test/runner/run_all.rb but not the shard files the coverage check reads (finding: TOOLS_RE watches test/runner/run_all.rb but not the shard files the coverage check reads) [review] (test: sh tools/compile_review_test.sh tools-re)
- [x] 10.2 Backlog entry still says ANALYSIS_MS is 45000 after task 4.2 tightened it to 30000 (finding: Backlog entry still says ANALYSIS_MS is 45000 after task 4.2 tightened it to 30000) [review] (test: sh tools/compile_review_test.sh backlog)

## 11. Review round 4

- [x] 11.1 make test row still says every test is compiled into the one test runner (finding: make test row still says every test is compiled into the one test runner) [review] (test: sh tools/compile_review_test.sh make-test-row)

## 12. Review round 5

- [x] 12.1 Two commit subjects start with an uppercase word (finding: Two commit subjects start with an uppercase word) [review] (test: sh tools/compile_review_test.sh pr-title)

## 13. Verify: the toolchain on the PATH of each test script

- [x] 13.1 compile_root_cause_test.sh puts PREFIX/bin on its own PATH, so it passes run alone (test: sh tools/toolchain_path_test.sh compile-root-cause)
- [x] 13.2 narrow_loads_test.sh puts PREFIX/bin on its own PATH, so it passes run alone (test: sh tools/toolchain_path_test.sh narrow-loads)
- [x] 13.3 balloon_fixes_test.sh puts PREFIX/bin on its own PATH, so it passes run alone (test: sh tools/toolchain_path_test.sh balloon-fixes)
- [x] 13.4 runner_shards_test.sh puts PREFIX/bin on its own PATH, so it passes run alone (test: sh tools/toolchain_path_test.sh runner-shards)
- [x] 13.5 seed_reruns_test.sh puts PREFIX/bin on its own PATH, so it passes run alone (test: sh tools/toolchain_path_test.sh seed-reruns)
- [x] 13.6 Each task of this change that runs one of those scripts begins its command with the PATH of the toolchain, since the proof runs it as it stands (test: sh tools/toolchain_path_test.sh commands)
- [x] 13.7 The pin probes judged by a measured time run alone, after the pool drains, so load cannot move their ratio out of its band (test: sh tools/job_pool_test.sh timed)

## 14. Review round 2.1

- [x] 14.1 quiet_expect stub leaves pool_quiet undefined, so each case prints a not-found error (finding: quiet_expect stub leaves pool_quiet undefined, so each case prints a not-found error) [review] (test: sh tools/compile_review_test.sh quiet-stub)

## 15. CI holds the Spinel source at the pin

- [x] 15.1 CI runs tools-test with no Spinel source checkout, since the toolchain cache holds tmp/.toolchain alone, so the five upstream probes cannot read the sites they cite [sprint 1] (test: sh tools/compile_review_test.sh ci-spinel-source)

## 16. Review round 1.1

- [x] 16.1 A third commit subject starts with a capital word, and the design and its test name only two (finding: A third commit subject starts with a capital word, and the design and its test name only two) [review] (test: sh tools/compile_review_test.sh pr-title-third)
- [ ] 16.2 pr.md is stale after task 15.1 and its title differs from the one the design records (finding: pr.md is stale after task 15.1 and its title differs from the one the design records) [review] (test: sh tools/compile_review_test.sh pr-body)
