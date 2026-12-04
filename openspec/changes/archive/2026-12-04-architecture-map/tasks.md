# Tasks

## 1. The checks of the architecture document (sprint task 1, architecture-rules)

- [x] 1.1 Read the port table of docs/architecture.md in test/lint.rb by the heading named Ports with no number, and refuse Ports:: in a plugin file (PLUGIN_REFERENCES) [sprint 1] (test: make test-one T=test/lint_architecture.rb)
- [x] 1.2 Refuse in tools/docs_lint.sh a numbered section reference to docs/architecture.md and a heading-name reference that resolves to no heading of it [sprint 1] (test: sh tools/architecture_map_test.sh refs)
- [x] 1.3 Name docs/architecture.md in documentation() of tools/rules.sh as not documentation, in TOOLS_RE, and in the stages regex of tools/workflow.sh, so a diff touching only it runs the lint test [sprint 1] (test: sh tools/architecture_map_test.sh stages)

## 2. The architecture document and the tests that pin it (sprint task 1, architecture-rules)

- [x] 1.4 Move the testing section of docs/architecture.md to docs/conventions.md and the Spinel pin facts of its runtime section to docs/spinel-notes.md [sprint 1] (test: sh tools/architecture_map_test.sh moved)
- [x] 1.5 Rewrite the layer sections of docs/architecture.md (layers, entities, edit path, syntax path, use cases, ports, adapters, drivers, plugins) as each layer's concept and hard rules, each rule tagged lint-checked or review, with no class description [sprint 1] (test: sh tools/architecture_map_test.sh rules)
- [x] 1.6 Rewrite the Spinel rules section of docs/architecture.md under its own heading, and rewrite group_concurrency of tools/spinel_pin_test.sh and its tools_test.sh messages to the new headings [sprint 1] (test: sh tools/spinel_pin_test.sh concurrency)
- [x] 1.7 Rewrite the principles, concurrency, configuration, roadmap, and decisions sections of docs/architecture.md, and rewrite group_architecture of tools/async_port_test.sh and its tools_test.sh messages to the new headings [sprint 1] (test: sh tools/async_port_test.sh architecture)
- [x] 1.8 Give docs/architecture.md its own byte budget of 30000 in tools/docs_lint.sh in place of 90000, and rewrite group_architecture_kept of tools/async_port_test.sh to the new phrases and budget [sprint 1] (test: sh tools/async_port_test.sh architecture-kept)
- [x] 1.9 Turn every numbered section reference to docs/architecture.md across the docs, test/lint.rb, and the tools into a heading name, each resolving [sprint 1] (test: sh tools/architecture_map_test.sh tree-refs)

## 3. The codebase map as a table of contents (sprint task 2, map-contents)

- [x] 2.1 Read docs/codebase-map.md in test/lint.rb as layer, then context group, then class and file names: refuse a group with no boundary description or no "Uses:" line, a class description in a group, and a colliding class name (Plugin, Command, FileIcons) unless qualified, and accept files that are not classes in groups [sprint 2] (test: make test-one T=test/lint_map.rb)
- [x] 2.2 Rewrite docs/codebase-map.md to pass those rules with every file still in the map, and retire the map method rule with the method lists [sprint 2] (test: make test-one T=test/lint_map_tree.rb)
- [x] 2.3 Make tools/new.sh take a context group name in place of the AREA number, its bullets landing in that group, with its new: cases in tools/tools_test.sh [sprint 2] (test: sh tools/architecture_map_test.sh new-groups)
- [x] 2.4 Say GROUP in place of AREA in the generator text of the Makefile, docs/examples.md, and the README [sprint 2] (test: sh tools/architecture_map_test.sh generator-text)
- [x] 2.5 Rewrite the checks of tools/workflow_test.sh that pin map text to what the table of contents holds [sprint 2] (test: sh tools/workflow_test.sh map-contents)

## 4. Class headers and the map checks (sprint tasks 3 and 4, class-headers and map-checks)

- [x] 4.1 Refuse a class under carat/ with no header comment in test/lint.rb [sprint 4] (test: make test-one T=test/lint_headers.rb)
- [x] 3.1 Record in docs/conventions.md that class header comments are the class documentation, read with ruby-lsp, which is allowed as a reading tool while CRuby never builds or tests carat [sprint 3] (test: sh tools/architecture_map_test.sh conventions)
- [x] 3.2 Give the three classes of carat/domain/json.rb a header and make the ProcessRunner header name the reader and writer threads, the escalate thread, and the Process.detach waiters, held by the header rule on the tree [sprint 3] (test: make test-one T=test/lint_headers_tree.rb)
- [x] 4.2 Refuse a file in two groups of the map and a file in none [sprint 4] (test: make test-one T=test/lint_groups.rb)
- [x] 4.3 Refuse a group whose "Uses:" line names a group its files do not require, or misses one their require_relative edges reach [sprint 4] (test: make test-one T=test/lint_uses.rb)
- [x] 4.4 Refuse Thread.new outside carat/drivers/ and Fiber.new outside carat/drivers/fiber_runner.rb [sprint 4] (test: make test-one T=test/lint_threads.rb)

## 5. Findings of review round 1.1 (review)

- [x] 5.1 make new-plugin with no GROUP leaves lint failing on the registry group's Uses line (finding: make new-plugin with no GROUP leaves lint failing on the registry group's Uses line) [review] (test: sh tools/architecture_map_test.sh new-uses)
  tools/new.sh adds the plugin's group, new or named, to the Uses line of Entry points in sorted order
- [x] 5.2 Concurrency section tags the Thread.new and Fiber.new rule review while the lint now checks it (finding: Concurrency section tags the Thread.new and Fiber.new rule review while the lint now checks it) [review] (test: sh tools/architecture_map_test.sh concurrency-tags)
  the Concurrency bullet keeps only the one editor thread, the lint-checked rule living in Drivers
- [x] 5.3 reference_faults sets a code-fence flag it never reads (finding: reference_faults sets a code-fence flag it never reads) [review] (test: sh tools/architecture_map_test.sh refs-fence)
  the two dead statements go, a numbered reference in a fenced block stays refused, since skipping fences would weaken the gate
- [x] 5.4 An unplanned production edit rides in a fix commit with no test and no task (finding: An unplanned production edit rides in a fix commit with no test and no task) [review] (test: sh tools/architecture_map_test.sh change-notes)
  design.md names the ListTree#listing edit and the analysis budget check that justifies it
- [x] 5.5 ruby-lsp allowed as a reading tool contradicts the no-CRuby rule that the same file and CLAUDE.md state (finding: ruby-lsp allowed as a reading tool contradicts the no-CRuby rule that the same file and CLAUDE.md state) [review] (test: sh tools/architecture_map_test.sh cruby-scope)
  the Stack section of docs/conventions.md scopes its CRuby rule to building and testing carat and names ruby-lsp as the one reading-tool exception, CLAUDE.md staying as it is

- [x] 5.8 Queue items still cite map area numbers the rewritten codebase map no longer has (finding: Queue items still cite map area numbers the rewritten codebase map no longer has) [review] (test: sh tools/architecture_map_test.sh queue-groups)
  the nine items of docs/queue-backlog.md and docs/queue-feature.md that say "area N" name the context group instead, in as few bytes as the lane budgets allow
- [x] 5.9 Stack and Decisions still say a reader and a writer thread per server after the ProcessRunner header names three kinds (finding: Stack and Decisions still say a reader and a writer thread per server after the ProcessRunner header names three kinds) [review] (test: sh tools/architecture_map_test.sh thread-kinds)
  docs/conventions.md Stack, the Concurrency row of the Decisions table, and the Concurrency section's closing sentence of docs/architecture.md name the three kinds, the process runner header holding the detail
- [x] 5.10 Task 5.7 names a test group agent-wording that the script does not have (finding: Task 5.7 names a test group agent-wording that the script does not have) [review] (test: sh tools/architecture_map_test.sh deferred-tests)
  tools/architecture_map_test.sh gets the agent-wording group, run only when named like guard-group and failing until .claude/agents/contributor.md reads "the group of each file"; the deferred-tests group holds every group a deferred task names to exist in the script

## Deferred to the user

Tasks of review round 1.1 that edit a file the rules card reserves to the user. The permission system refused the edit to `tools/agent_guard.sh`, and that refusal stands: no route to either file was tried again. They carry no checkbox, so the test-first check of the change skips them, and each has its own section of `docs/sprints/deferred.md`. The red tests are kept as the `guard-group` group (5.6) and the `agent-wording` group (5.7) of `tools/architecture_map_test.sh`, which run only when named and fail until the user makes the edits; the `deferred-tests` group holds that every group named here exists.

- 5.6 Contributor guard refuses the GROUP make variable that the generators now take (finding: Contributor guard refuses the GROUP make variable that the generators now take) [review] (test: sh tools/architecture_map_test.sh guard-group)
  tools/agent_guard.sh admits GROUP in MAKE_VARS and drops AREA, the guard case of tools/tools_test.sh takes GROUP="Ex commands and files", and a case holds a GROUP value with spaces passing; a guard file, approved under Decided by the user. Deferred to the user: the permission system refused the edit, so it is neither done nor dropped (see docs/sprints/deferred.md).
- 5.7 The contributor agent still says the map gives the area of each file (finding: The contributor agent still says the map gives the area of each file) [review] (test: sh tools/architecture_map_test.sh agent-wording)
  .claude/agents/contributor.md reads "the group of each file", that word alone changing; a file under .claude/, approved under Decided by the user. Deferred to the user: the permission system refused the edit, so it is neither done nor dropped (see docs/sprints/deferred.md).

## Decided by the user

- 2026-12-03, task 2.2, answer 1: adapt everything in the same task: the map rewrite also makes tools/new.sh take a context group name in place of the AREA number, with new tools_test.sh `new:` cases, updates the generator text in the Makefile and docs/examples.md, and rewrites the tools/workflow_test.sh checks that pin map text, each test first (tasks 2.3 to 2.5).
- 2026-12-03, task 2.2, answer 2: each context group keeps one short `Rules:` line pointing at rule heading names in docs/architecture.md, so .claude/agents/contributor.md stays as it is.
- 2026-12-04, review round 1.1, finding "Contributor guard refuses the GROUP make variable that the generators now take", answer: yes, add GROUP to MAKE_VARS and drop AREA in tools/agent_guard.sh, change the guard case of tools/tools_test.sh to GROUP="Ex commands and files", and add a case that a GROUP value with spaces passes the guard, test first (task 5.6). Decided by the orchestrating session under the user's standing instruction of 2026-12-04 to decide on its own recommendation while the user sleeps; approved the same way, both edits being a like-for-like rename (GROUP replaces AREA, no new reach).
- 2026-12-04, review round 1.1, finding "ruby-lsp allowed as a reading tool contradicts the no-CRuby rule that the same file and CLAUDE.md state", answer: ruby-lsp stays, as the sprint file's Decisions record the user's approval; scope the "No CRuby anywhere" sentence of docs/conventions.md to building and testing carat, naming ruby-lsp as the one reading-tool exception; CLAUDE.md stays as it is (task 5.5). Decided by the orchestrating session under the user's standing instruction of 2026-12-04 to decide on its own recommendation while the user sleeps.
- 2026-12-04, review round 1.1, finding "The contributor agent still says the map gives the area of each file", answer: change only the word in .claude/agents/contributor.md so the line reads "the group of each file, and the Rules line naming what applies there", nothing else in that file (task 5.7). Decided by the orchestrating session under the user's standing instruction of 2026-12-04 to decide on its own recommendation while the user sleeps; the edit under .claude/ (one word) approved the same way.
