# Tasks

## 1. The agents' Skill tool goes through the guard (sprint task 1, skill-guard)

- [x] 1.1 Judge a Skill call in the contributor profile of tools/agent_guard.sh: admit one naming an openspec-* skill under .claude/skills/, refuse any other name, no name, and a name holding a path [sprint 1] (test: sh tools/guard_lows_test.sh skill-guard)
- [x] 1.2 Add Skill to the PreToolUse matchers of contributor.md and planner.md, and to the two cases that read the matcher [sprint 1] (test: sh tools/guard_lows_test.sh skill-matchers)
- [x] 1.3 Say in docs/workflow.md and the code map that each agent's hook judges Skill calls [sprint 1] (test: sh tools/guard_lows_test.sh skill-docs)

## 2. The risky git keys include the pager keys (sprint task 2, risky-config-pager)

- [x] 2.1 Add the pager keys to the two RISKY_CONFIG lines of tools/rules.sh and tools/agent_guard.sh together, refused by the guard and the origin gate, core.pager still refused [sprint 2] (test: sh tools/guard_lows_test.sh pager)

## 3. File operations and ex ranges (sprint task 3, ex-files-lows)

- [x] 3.1 Resolve +N, -N, and ; in an ex range, and a count before the colon, as Vim does [sprint 3] (test: make test-one T=test/editor_ex_offsets.rb)
- [x] 3.2 Resolve /pat/ and ?pat? in an ex range under a budget [sprint 3] (test: make test-one T=test/editor_ex_patterns.rb)
- [x] 3.3 Resolve the marks 'a to 'z in an ex range [sprint 3] (test: make test-one T=test/editor_ex_marks.rb)
- [x] 3.4 Share one capped number reader, one letter test, and one count reader between ExRange, SubstituteArgs, and RegisterCount [sprint 3] (test: make test-one T=test/domain_substitute.rb)
- [x] 3.5 Share one count range between :d and :s [sprint 3] (test: make test-one T=test/use_cases_ex.rb)
- [x] 3.6 Drop the unread given member of ExRange [sprint 3] (test: make test-one T=test/domain_ex_range.rb)
- [x] 3.7 Use GlobalMarks#active? in shift and point GlobalArgs' comment at DelimitedPattern [sprint 3] (test: make test-one T=test/domain_global.rb)
- [x] 3.8 Build RegisterCount.writable? on Registers [sprint 3] (test: make test-one T=test/domain_registers.rb)
- [x] 3.9 Drop the blank tests SubstituteArgs.parse never decides, and the dead GlobalArgs prose [sprint 3] (test: make test-one T=test/domain_ex_grammar.rb)
- [x] 3.10 Create under a parent swapped for a link after ResolveInside refused, or record the Spinel limit [sprint 3] (test: make test-one T=test/drivers_disk_files.rb)

## 4. Pastes and the key path (sprint task 4, key-input-lows)

- [x] 4.1 Drop the keys read in the same feed straight after a paste's end mark [sprint 4] (test: make test-one T=test/adapters_key_decoder.rb)
- [x] 4.2 Break the line of a pasted newline in insert mode without the keymaps, the popup shown [sprint 4] (test: make test-one T=test/editor_insert.rb)
- [x] 4.3 Time out a lone prefix of a user binding after timeoutlen [sprint 4] (test: make test-one T=test/editor_normal.rb)
- [x] 4.4 Decide the mode once after a pattern prompt [sprint 4] (test: make test-one T=test/editor_search.rb)
- [x] 4.5 Call handle once in pump and drop tick's second animating? check [sprint 4] (test: make test-one T=test/editor_start_screen.rb)
- [x] 4.6 Share one WriteQuitAll use case between :wqa and leader q w [sprint 4] (test: make test-one T=test/editor_leader.rb)
- [x] 4.7 Inject the completion request and the hover request from EditorAssembly [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 4.8 Settle one contract for the queue step gets from dispatch: at 13ec4862 dispatch, replay, step, complete, and timeout already queue in place and say so, test/editor_key_queue.rb holding it [sprint 4] (gone: grep -n "must assign the returned queue" carat/use_cases/handle_key.rb)
- [x] 4.9 Lower the allocations per key and record the number [sprint 4] (test: make bench-budget)

## 5. The OpenSpec command and the gateway's decoded paths (sprint task 5, lane-guard-lows-c)

- [x] 5.1 Answer no path for a URI that decodes to a control character in the gateway's path_of [sprint 5] (test: make test-one T=test/adapters_language_gateway.rb)
- [x] 5.2 Honour OPENSPEC_CMD in tools/spec_validate.sh only for the tools test's stub [sprint 5] (test: sh tools/guard_lows_test.sh openspec-cmd)

## 6. Review round 1.1 findings

- [x] 6.1 The MODIFIED range-refusal requirement contradicts the ADDED one (finding: The MODIFIED range-refusal requirement contradicts the ADDED one) [review] (test: sh tools/guard_lows_test.sh spec-range)
  Reword the modified clause to refuse only a mark other than `'<`, `'>`, and `'a` to `'z`
- [x] 6.2 create_within leaks the cwd descriptor when opening the parent raises (finding: create_within leaks the cwd descriptor when opening the parent raises) [review] (test: make test-one T=test/drivers_disk_files_leak.rb)
  Open the parent inside the begin block and close what was opened

## 7. Review round 1.2 findings

- [x] 7.1 Prefix wait docs omit that a prefix of only configured bindings now times out (finding: Prefix wait docs omit that a prefix of only configured bindings now times out) [review] (test: sh tools/guard_lows_test.sh prefix-docs)
  Say it in the prefix wait row and the Key hints paragraph of docs/compatibility.md, with the key hints exception
- [x] 7.2 test/drivers_disk_files_leak.rb is listed out of order (finding: test/drivers_disk_files_leak.rb is listed out of order) [review] (test: sh tools/guard_lows_test.sh map-order)
  Move its entry in docs/codebase-map.md to follow test/drivers_disk_files.rb

## 8. Review round 1.3 findings

- [x] 8.1 Key grammar differences row still says a count before : is ignored (finding: Key grammar differences row still says a count before : is ignored) [review] (test: sh tools/guard_lows_test.sh count-docs)
  Drop `:` from the list of ignored counts so it reads `i a I A o O`
- [x] 8.2 Paste differences still say the bytes after a passed-through end mark are keys (finding: Paste differences still say the bytes after a passed-through end mark are keys) [review] (test: sh tools/guard_lows_test.sh paste-docs)
  Say the keys of the same read after the end mark are dropped, and name the cost of a key typed right after a real end mark

## 9. Review round 1.4 findings

- [x] 9.1 create_within checks the directory but trusts the name (finding: create_within checks the directory but trusts the name) [review] (test: make test-one T=test/drivers_disk_files_names.rb)
  Refuse an empty name, `.`, `..`, and any name holding `/` at the top of create_within in DiskFiles and in MemoryFiles, with a test row for each
- [x] 9.2 OPENSPEC_STUB=tools-test is a fixed string in the same environment as OPENSPEC_CMD (finding: OPENSPEC_STUB=tools-test is a fixed string in the same environment as OPENSPEC_CMD) [review] (test: sh tools/guard_lows_test.sh openspec-words)
  Word the header of tools/spec_validate.sh and the design as protection against a leftover value only, not against one planted with its marker

## 10. Review round 1.5 findings

- [x] 10.1 A truncated key after a paste end mark leaves @dropping set past the read (finding: A truncated key after a paste end mark leaves @dropping set past the read) [review] (test: make test-one T=test/adapters_key_decoder_split.rb)
  Clear @dropping at the end of every decode, so a key cut short at the end of the feed and finished by a later read is a key again
- [x] 10.2 Design says the create parent is opened without following links, the code follows them and checks after (finding: Design says the create parent is opened without following links, the code follows them and checks after) [review] (test: sh tools/guard_lows_test.sh design-parent)
  Reword the Ex files paragraph of the design: the parent is held by its descriptor, entered, and its physical path checked against the root

## 11. Review round 1.6 findings

- [x] 11.1 A pass-through end mark still lets keys of later reads run (finding: A pass-through end mark still lets keys of later reads run) [review] (test: sh tools/guard_lows_test.sh paste-reads)
  Reword the paste sentence of docs/compatibility.md and the key-input delta spec to the bytes of the same read, and say a later read decodes as usual
- [x] 11.2 DeletePath and RenamePath promise a later change that no backlog or deferred entry records (finding: DeletePath and RenamePath promise a later change that no backlog or deferred entry records) [review] (test: sh tools/guard_lows_test.sh deferred-links)
  Add the entry to docs/sprints/deferred.md (rename and delete by descriptor, the Spinel limit unknown) and make the two comments point at it
- [x] 11.3 Name the substitute test runs apart from the count reader, so make diagnose finds no poly receiver (gone: grep -n -E ' r = D::Substitution.line\(compiled, ("aaaa"|long),' test/domain_substitute.rb)
  Done in 5d1b5eb, a test-only rename of locals, recorded here since its scope named no task

## 12. Verify failures of the static gates

- [x] 12.1 Name the seven scenarios no test named, as "# Scenario:" comments in the tests that hold them [verify] (test: sh tools/guard_lows_test.sh scenario-names)
- [x] 12.2 Say in README.md the ex range forms the change added, as its spec changed [verify] (test: sh tools/guard_lows_test.sh readme-ranges)

## 13. Review round 2.1 findings

- [x] 13.1 Verify section reuses the numbers 9.1 and 9.2 of review round 1.4 (finding: Verify section reuses the numbers 9.1 and 9.2 of review round 1.4) [review] (test: sh tools/guard_lows_test.sh task-ids)
  Number the verify section 12 and its tasks 12.1 and 12.2, each with its own test first commit, and let no task number or section number repeat in this file
- [x] 13.2 Commit 5d1b5eb is a test-only rename typed fix and names a task that does not exist (finding: Commit 5d1b5eb is a test-only rename typed fix and names a task that does not exist) [review] (test: sh tools/guard_lows_test.sh commit-scopes)
  Record the rename as task 11.3, a gone task since its reused locals are gone, and let every task scope of a commit of the branch name a task of this file
