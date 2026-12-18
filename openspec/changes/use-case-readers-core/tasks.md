# Tasks

## 1. HandleKey (sprint task 1)

- [x] 1.1 NormalCommandHandler holds the input state itself and no longer reads it from HandleKey [sprint 1] (test: make test-one T=test/adapters_assembly.rb)
- [x] 1.2 HandleKey has no reader and the guard reads what it holds with held [sprint 1] (test: make test-one T=test/lint.rb)

## 2. The top-level use cases and the rule (sprint task 2)

- [ ] 2.1 The command-line use cases have no reader and the guard reads what they hold with held [sprint 2] (test: make test-one T=test/adapters_assembly.rb)
- [ ] 2.2 The editing use cases have no reader and the guard reads what they hold with held [sprint 2] (test: make test-one T=test/lint.rb)
- [ ] 2.3 Lint refuses any attr_reader or attr_accessor under carat/use_cases/ and the docs say a use case has none [sprint 2] (test: make test-one T=test/lint.rb)
