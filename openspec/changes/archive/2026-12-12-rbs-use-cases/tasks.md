# Tasks

## 1. The scope of the guard and the test of the layer

- [x] 1.1 The widening scope of the guard names carat/use_cases/ and carat/ports/, so every compile fails on a slot widened that starts there [sprint 1] (test: sh tools/rbs_use_cases_test.sh scope-widen)
- [x] 1.2 Every group of the layer's test that needs no compile has a case in tools/tools_test.sh, which make tools-test and CI run [sprint 1] (test: sh tools/rbs_use_cases_test.sh wired)

## 2. The plugin host

- [x] 2.1 No widened slot starts in the plugin event queue, the router's answers, and the methods that flush it: they end in nil, and the queue's round is read through a typed reader that takes no list [sprint 1] (test: sh tools/rbs_use_cases_test.sh events)
- [x] 2.2 No widened slot starts in the program reads and jobs: the output and the text the ports answer are read through pinned instance variables, and a job reaches the async port as its base type [sprint 1] (test: sh tools/rbs_use_cases_test.sh jobs)
- [x] 2.3 No widened slot starts in the buffer edits and the syntax tokens: the edit list is read through a typed reader that takes no list, and a plugin's returned state is read in place [sprint 1] (test: sh tools/rbs_use_cases_test.sh edits)

## 3. Keys, ex commands, and completion

- [x] 3.1 No widened slot starts in the key handler, the dispatcher, the ex commands, the handler bases, and the completion popup: their methods end in nil, and the bases of the handlers answer an Outcome [sprint 1] (test: sh tools/rbs_use_cases_test.sh handlers)

## 4. The file port's answers

- [x] 4.1 No widened slot starts where the file port's answers (a text, a path, a list of names) cross into the use cases [sprint 1] (test: sh tools/rbs_use_cases_test.sh files)

## 5. The strict checks

- [x] 5.1 The strict scope of the guard names carat/use_cases/ and carat/ports/, so every compile fails on a strict-rbs error located there [sprint 2] (test: sh tools/rbs_use_cases_test.sh scope-strict)
- [x] 5.2 No strict-rbs error is located in the layer: the list a plugin's request hands is copied typed [sprint 2] (test: sh tools/rbs_use_cases_test.sh strict)
- [x] 5.3 Every untyped left in the layer's signatures carries its reason, the count of them went down, and so did the count the lint holds [sprint 2] (test: sh tools/rbs_use_cases_test.sh reasons)

## 6. What is left, the figures, and the notes

- [x] 6.1 One entry of docs/sprints/deferred.md records the slots Spinel makes and the ones an untyped caller in another sprint's paths starts, with their counts per root and pin [sprint 1] (test: sh tools/rbs_use_cases_test.sh deferred)
- [x] 6.2 The design records the layer's counts, the reasoned untyped, the baseline rows before and after, and the figures taken while the other sprints were open [sprint 1] (test: sh tools/rbs_use_cases_test.sh figures)
- [x] 6.3 The notes say what typing the use cases and ports taught, the map lists the test of the layer, and the conventions name the layer among the clean ones [sprint 2] (test: sh tools/rbs_use_cases_test.sh docs)
- [x] 6.4 The docs group of the reasons test holds the held count to the figure the sweep recorded, not equal to it, so the typing can lower it [sprint 2] (test: sh tools/untyped_reasons_test.sh docs)
- [x] 6.5 The docs group's new check hard-codes 143 and ties nothing to the design's recorded figure (finding: The docs group's new check hard-codes 143 and ties nothing to the design's recorded figure) [review] (test: sh tools/untyped_reasons_test.sh figure)
- [x] 6.6 The new figure group of untyped_reasons_test.sh is not run by make tools-test or CI (finding: The new figure group of untyped_reasons_test.sh is not run by make tools-test or CI) [review] (test: sh tools/untyped_reasons_test.sh wired)
- [x] 6.7 The figures groups fail in CI's shallow checkout, where the commit of main the design names is not in the object store, though HEAD holds it (finding: CI make tools-test failed rbs helpers figures with exit 128) [review] (test: sh tools/rbs_use_cases_test.sh shallow)
- [x] 6.8 pr.md Testing section is stale after task 6.7 (finding: pr.md Testing section is stale after task 6.7) [review] (test: sh tools/rbs_use_cases_test.sh pr-text)
