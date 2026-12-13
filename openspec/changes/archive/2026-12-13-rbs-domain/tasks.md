# Tasks

## 1. The readers and the boundary: json, manifest check, keymap

- [x] 1.1 The design records the baseline rows and the layer's slot counts at d6d4a5f0 before the typing [sprint 1] (test: sh tools/rbs_domain_test.sh before)
- [x] 1.2 carat/domain/json.rb starts no widened slot: the parsed value is read by Json.field and Json.element in place, and two void methods of the parser end in nil [sprint 1] (test: make test-one T=test/json.rb)
- [x] 1.3 carat/domain/manifest_check.rb starts no widened slot: the rules take the manifest and read each untyped member in a local [sprint 1] (test: make test-one T=test/domain_plugin_manifest.rb)
- [x] 1.4 carat/domain/keymap.rb starts no widened slot: Keymap#add_lines ends in nil [sprint 1] (test: make test-one T=test/domain_keymap.rb)
- [x] 1.5 The sweep's test reads the count the foundations design recorded, 143, and holds the tree's count to it or below, since the layers' typing lowers the held count [sprint 1] (test: sh tools/untyped_reasons_test.sh docs)

## 2. The patterns and the options

- [x] 2.1 carat/domain/vim_pattern.rb starts no widened slot: every void method of the translation returns nil the same way [sprint 1] (test: make test-one T=test/domain_vim_pattern.rb)
- [x] 2.2 carat/domain/search.rb, replacement.rb, and substitution.rb start no widened slot: Search.match_at answers a typed SearchMatch or nil, not a MatchData [sprint 1] (test: make test-one T=test/domain_substitute.rb)
- [x] 2.3 carat/domain/options.rb and config.rb start no widened slot [sprint 1] (test: make test-one T=test/domain_options_config.rb)

## 3. The buffers, the windows, and the tables

- [x] 3.1 carat/domain/buffer.rb and window.rb start no widened slot: the fold lists are typed and the void methods end in nil [sprint 1] (test: make test-one T=test/domain_folds.rb)
- [x] 3.2 carat/domain/slot.rb, buffer_list.rb, and history.rb start no widened slot [sprint 1] (test: make test-one T=test/domain_slot.rb)
- [x] 3.3 carat/domain/identity_table.rb, syntax_table.rb, syntax_cache.rb, and completion_list.rb start no widened slot [sprint 1] (test: make test-one T=test/domain_syntax_cache.rb)
- [x] 3.4 carat/domain/last_change.rb, motions.rb, and sentence_starts.rb start no widened slot [sprint 1] (test: make test-one T=test/editor_motions.rb)

## 4. The reading text and the requests

- [x] 4.1 carat/domain/markdown_text.rb, docs_text.rb, and reading_links.rb start no widened slot [sprint 1] (test: make test-one T=test/domain_reading_links.rb)
- [x] 4.2 carat/domain/completion_docs.rb, definition_request.rb, fuzzy_match.rb, buffer_words.rb, and plugin_ui.rb start no widened slot [sprint 1] (test: make test-one T=test/domain_fuzzy_match.rb)

## 5. The layer in the scope, and the figures

- [x] 5.1 The widening scope of the guard names carat/domain/ whole, each file of the groups before it having been added by its own task, and a compile of bin/carat.rb, the runner, and a test program starts no widened slot there [sprint 1] (test: sh tools/rbs_domain_test.sh scope)
- [x] 5.2 The design records the baseline rows and the layer's slot counts at d6d4a5f0 after the typing, with the analysis seconds and the runner's re-narrowing rounds won back [sprint 1] (test: sh tools/rbs_domain_test.sh after)
- [x] 5.3 docs/sprints/deferred.md records what the guard leaves out of the layer, with counts per root and pin, and the callers that start the rest [sprint 1] (test: sh tools/rbs_domain_test.sh deferred)
- [x] 5.4 docs/spinel-notes.md, docs/conventions.md, docs/codebase-map.md, and docs/queue-feature.md say what the layer's typing taught and which scope names it [sprint 1] (test: sh tools/rbs_domain_test.sh docs)

## 6. The strict scope

- [x] 6.1 The strict scope of the guard names carat/domain/, so a compile fails on a strict-rbs error located there, and none is located there at d6d4a5f0 or after the typing [sprint 2] (test: sh tools/rbs_domain_test.sh strict)
- [x] 6.2 The design records the strict-rbs errors located in the layer at every root measured, before and after, and the errors the layer's signatures draw from callers in other layers [sprint 2] (test: sh tools/rbs_domain_test.sh strict-design)

## 7. The guard's rule for a parameter that a signature declares untyped

- [x] 7.1 The guard counts a located widened-slot chain whose only note passes an untyped parameter on untraced as declared untyped, when that parameter's signature says untyped with a reason; one with no reasoned untyped still fails [sprint 1] (test: sh tools/rbs_guard_test.sh reasoned)
- [x] 7.2 The design records the rule and the four __cond0 slots of carat/domain/json.rb with their counts per root at d6d4a5f0 [sprint 1] (test: sh tools/rbs_domain_test.sh guard-rule)

## 8. Review findings

- [x] 8.1 reasoned() splits a def's parameters on every comma, not at depth 1 (finding: reasoned() splits a def's parameters on every comma, not at depth 1) [review] (test: sh tools/rbs_guard_test.sh reasoned-defaults)

## 9. The verify failure after the merge of origin/main

- [x] 9.1 The queue file stays within the feature lane's budget with the line that says the sprint typed the layer [sprint 1] (test: sh tools/rbs_domain_test.sh queue-budget)
- [x] 9.2 The backlog sweep's buffer-list-slots group reads keep_views(page, out), the helper the typing of the layer renamed [sprint 1] (test: sh tools/rbs_domain_test.sh sweep-slots)
- [x] 9.3 The use cases test holds the tree's reasoned untyped to the count its design recorded or below, since the typing of the other layers lowers it [sprint 1] (test: sh tools/rbs_domain_test.sh use-cases-figures)
- [x] 9.4 LastChange#unmeasure ends in nil, so the dispatcher's measure answers nothing from both branches of its if and starts no widened slot [sprint 1] (test: make test-one T=test/domain_last_change_void.rb)
