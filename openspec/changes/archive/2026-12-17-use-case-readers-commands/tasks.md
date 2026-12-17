# Tasks

## 1. Reads by another class (sprint tasks 1 to 3)

- [x] 1.1 FindMatch has no reader and JumpToMatch holds the last search itself [sprint 1] (test: make test-one T=test/adapters_assembly.rb)
- [x] 1.2 ActionHandler has no reader and Dispatcher and ActionTable ask it [sprint 2] (test: make test-one T=test/use_cases_actions.rb)
- [x] 1.3 ExHandler has no reader and ExTable and CompleteCommandLine ask it [sprint 3] (test: make test-one T=test/use_cases_ex.rb)

## 2. The rule (sprint task 4)

- [x] 2.1 reader_problems refuses an attr_reader or attr_accessor after private too [sprint 4] (test: make test-one T=test/lint.rb)

## 3. The directories (sprint task 4)

- [x] 3.1 carat/use_cases/actions/ has no reader and its 5 handlers a register function builds are recorded [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 3.2 carat/use_cases/buffers/ has no reader [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 3.3 carat/use_cases/ex/ has no reader and its handlers a register function builds are recorded [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 3.4 carat/use_cases/files/ has no reader [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 3.5 carat/use_cases/history/ has no reader [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 3.6 carat/use_cases/search/ has no reader [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 3.7 carat/use_cases/visual/ has no reader [sprint 4] (test: make test-one T=test/adapters_assembly.rb)

## 4. Review findings

- [x] 4.1 design lists six grammar kinds where ActionTable::GRAMMAR_KINDS holds seven, :search missing (finding: design lists six grammar kinds where ActionTable::GRAMMAR_KINDS holds seven, :search missing) [review] (test: make test-one T=test/docs_action_kinds_review.rb)
- [x] 4.2 Handler ledger records are the assembly's own variable, so the :s, &, :g, :v, :d and similar guard rows always pass (finding: Handler ledger records are the assembly's own variable, so the :s, &, :g, :v, :d and similar guard rows always pass) [review] (test: make test-one T=test/lint.rb)
- [x] 4.3 The review test reads the design at a path that archiving moves (finding: The review test reads the design at a path that archiving moves) [review] (dup-of: 4.1)
- [x] 4.4 The review test names the archive path with a fixed date, so archiving on another day breaks it (finding: The review test names the archive path with a fixed date, so archiving on another day breaks it) [review] (test: make test-one T=test/docs_action_kinds_path_review.rb)

## 5. Verify fixes

- [x] 5.1 The cache prune is refused by a compile that has ended and is not yet reaped [sprint 4] (test: sh tools/verify_speed_test.sh prune-zombie)
- [x] 5.2 Header still says a compile whose environment cannot be read always refuses the prune (finding: Header still says a compile whose environment cannot be read always refuses the prune) [review] (test: sh tools/verify_speed_test.sh prune-header)
