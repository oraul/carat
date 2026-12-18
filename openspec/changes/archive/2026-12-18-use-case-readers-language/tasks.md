# Tasks

## 1. Reads by another class (sprint tasks 1 to 3)

- [x] 1.1 ShowDefinition has no reader and IdleTask holds the definition request itself [sprint 1] (test: make test-one T=test/adapters_assembly.rb)
- [x] 1.2 ShowCompletion has no reader and HandleKey closes the completion itself [sprint 2] (test: make test-one T=test/lint.rb)
- [x] 1.3 HighlightView has no reader and the tokenized rows are counted in a record of the assembly [sprint 3] (test: make test-one T=test/editor_syntax.rb)

## 2. The directories (sprint task 4)

- [x] 2.1 carat/use_cases/completion/ has no reader and every holder it keeps is checked with held [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 2.2 carat/use_cases/definitions/ has no reader and every holder it keeps is checked with held [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
- [x] 2.3 carat/use_cases/docs/ and syntax/ have no reader and every holder they keep is checked with held [sprint 4] (test: make test-one T=test/adapters_assembly.rb)
