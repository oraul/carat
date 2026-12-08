# Tasks

## 1. The container port (sprint task 1)

- [x] 1.1 Hold a container's id, name, image, and state as one value and check an id is 12 to 64 hexadecimal digits [sprint 1] (test: make test-one T=test/domain_container.rb)
- [x] 1.2 Read container.command from the shipped and user files and refuse it in a project file [sprint 1] (test: make test-one T=test/domain_container_config.rb)
- [x] 1.3 Define the ContainerPort, its listener, and the FakeContainers double [sprint 1] (test: make test-one T=test/doubles_fake_containers.rb)
- [x] 1.4 List containers through the one adapter for a user's command, docker, or podman [sprint 1] (test: make test-one T=test/adapters_command_containers.rb)
- [x] 1.5 Answer that no container tool was found and run nothing [sprint 1] (test: make test-one T=test/adapters_command_containers_missing.rb)
- [x] 1.6 Start, stop, restart, and stream logs with the id after a double dash [sprint 1] (test: make test-one T=test/adapters_command_container_actions.rb)
- [x] 1.7 Keep a name, image, or state holding an escape or bad bytes as data, proved by a row of the list test [sprint 1] (dup-of: 1.4)
- [x] 1.8 Leave the loop turning while a slow tool answers [sprint 1] (test: make test-one T=test/drivers_command_containers.rb)
- [x] 1.9 Build the adapter in the composition root and share it through the assembly [sprint 1] (test: make test-one T=test/editor_containers_port.rb)
- [x] 1.10 Refuse a use case, plugin, or value naming docker, podman, or nerdctl [sprint 1] (test: make test-one T=test/lint.rb)

## 2. The containers panel (sprint task 2)

- [x] 2.1 Add the host's container requests, an id only, and raise the API's minor version [sprint 2] (test: make test-one T=test/plugins_container_requests.rb)
- [x] 2.2 List the containers in a bottom panel through safe text [sprint 2] (test: make test-one T=test/editor_containers_panel.rb)
- [x] 2.3 Start, stop, and restart the row's container and refresh at the task's end [sprint 2] (test: make test-one T=test/editor_containers_actions.rb)
- [x] 2.4 Answer an empty list and no tool with a row [sprint 2] (test: make test-one T=test/editor_containers_empty.rb)
- [x] 2.5 Leave keys handled and frames drawn while the port is slow [sprint 2] (test: make test-one T=test/editor_containers_slow.rb)
- [x] 2.6 Give each command, key, and option of the plugin a docs row and a table-driven test [sprint 2] (test: make test-one T=test/plugins_containers_table.rb)

## 3. The containers' logs (sprint task 3)

- [x] 3.1 Open a container's logs in a read-only buffer that gains each line as it comes [sprint 3] (test: make test-one T=test/editor_containers_logs.rb)
- [x] 3.2 Show each log line as untrusted text and refuse an edit, proved by rows of the logs test [sprint 3] (dup-of: 3.1)
- [x] 3.3 Show the job's end as a last line with its status, proved by rows of the logs test [sprint 3] (dup-of: 3.1)
- [x] 3.4 Cancel the job when the buffer closes and reuse the buffer of a second open, proved by rows of the logs test [sprint 3] (dup-of: 3.1)

## 4. The Dockerfile type (sprint task 4)

- [x] 4.1 Detect Dockerfile, Containerfile, their suffixed names, and .dockerfile, and set filetype=dockerfile [sprint 4] (test: make test-one T=test/domain_filetype_dockerfile.rb)
- [x] 4.2 Color instructions, comments, strings, and variables with a tokenizer walking bytes [sprint 4] (test: make test-one T=test/plugins_dockerfile_tokens.rb)
- [x] 4.3 Carry a continuation and a here-document in the line state [sprint 4] (test: make test-one T=test/plugins_dockerfile_state.rb)
- [x] 4.4 Register the plugin, the # comment marker, and the docs and spec rows [sprint 4] (test: make test-one T=test/editor_dockerfile.rb)

## 5. Review round 1.1 (findings)

- [x] 5.1 A hung container tool leaves a list unfinished with no deadline (finding: A hung container tool leaves a list unfinished with no deadline) [review] (test: make test-one T=test/adapters_container_listing_deadline.rb)
- [x] 5.2 Panel columns are cut and padded by characters, not display cells (finding: Panel columns are cut and padded by characters, not display cells) [review] (test: make test-one T=test/editor_containers_cells.rb)

## 6. Review round 1.2 (findings)

- [ ] 6.1 A followed logs job outlives its plugin when the plugin is disabled (finding: A followed logs job outlives its plugin when the plugin is disabled) [review] (test: make test-one T=test/plugins_container_requests_disable.rb)
