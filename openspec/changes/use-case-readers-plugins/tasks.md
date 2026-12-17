# Tasks

## 1. The host and its parts (sprint tasks 1 and 2)

- [x] 1.1 EditorAssembly builds the parts of PluginHost and hands PluginSyntax to HighlightView and FormatDocs itself [sprint 1] (test: make test-one T=test/adapters_assembly.rb)
- [ ] 1.2 PluginHost has no reader and the guard reads what it holds with held [sprint 1] (test: make test-one T=test/lint.rb)
- [ ] 1.3 PluginSyntax answers the Guarded registry from a private method and has no reader [sprint 2] (test: make test-one T=test/use_cases_plugin_syntax.rb)

## 2. Reads by the request families (sprint tasks 3 to 5)

- [ ] 2.1 FileRequests has no reader and its readers hold the files port themselves [sprint 3] (test: make test-one T=test/use_cases_plugin_files.rb)
- [ ] 2.2 PluginEvents has no reader and GitRequests holds the buffer list itself [sprint 4] (test: make test-one T=test/plugins_git_status.rb)
- [ ] 2.3 ProgramRead has no reader and PluginTask learns the failure without one [sprint 5] (test: make test-one T=test/plugins_program_task.rb)

## 3. Reads by the job holders (sprint tasks 6 to 9)

- [ ] 3.1 PluginTask has no reader or accessor and the task list asks it [sprint 6] (test: make test-one T=test/plugins_tasks.rb)
- [ ] 3.2 CommitListener has no accessor and GitRequests asks it [sprint 7] (test: make test-one T=test/editor_git_transport_busy.rb)
- [ ] 3.3 ContainerAnswer has no reader and ContainerRequests asks it [sprint 8] (test: make test-one T=test/plugins_container_requests.rb)
- [ ] 3.4 ContainerLogView has no reader and ContainerRequests asks it [sprint 9] (test: make test-one T=test/editor_containers_logs.rb)

## 4. The directory (sprint task 10)

- [ ] 4.1 The plugins directory has no reader and every holder it keeps is checked with held [sprint 10] (test: make test-one T=test/editor_containers_port.rb)
