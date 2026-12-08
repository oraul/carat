# Proposal: Containers, a port, a panel, logs, and a Dockerfile type

## Why

The user's request of 2026-12-03, planned into docs/sprints/sprint.20261203T220603Z.md, asks for four tasks from `dockerfile-support`, `containers-panel`, and `containers-logs` of Pool item 9 of docs/queue-feature.md: a ContainerPort with one adapter for any Docker-compatible command line, a panel listing the containers with start, stop, and restart, a container's logs in a read-only buffer that keeps filling, and Dockerfile and Containerfile as their own highlighted file type. It is outside the numbered roadmap of docs/architecture.md, as every feature item of the queue is: the roadmap lists the foundations, and the queue holds what the user adds.

## What Changes

- Theme 1, sprint task 1 (`container-port`): a `Container` value (id, name, image, state) and the rule for an id (12 to 64 hexadecimal digits); a `ContainerPort` under carat/ports with list, start, stop, restart, and logs, each a task on the async port; one adapter, `CommandContainers`, that builds the Docker-compatible argv itself and runs it through the process port's begin_job (and so the async port's reads); a `FakeContainers` double; the setting `container.command`, read from the shipped and user files only, a project file's line refused with a note, else the first of docker or podman found on an absolute PATH entry, else a message and nothing run; the wiring in bin/carat.rb, the assembly, and the harness; a lint row refusing the three tool names outside the adapter; the port table of docs/architecture.md gaining the ContainerPort row.
- Theme 2, sprint task 2 (`containers-panel`): the host's container requests (an id from the plugin, never an argv), a compiled `containers` plugin whose panel opens in the bottom slot with the rows through safe text, keys on a row to start, stop, and restart, the empty and no-tool rows, the docs rows and the table-driven test, the plugin API's next minor version.
- Theme 3, sprint task 3 (`containers-logs`): a key on a row opens the container's logs, `logs --follow` as a ProgramJob through the port, in a read-only buffer that gains each line as it comes, each line shown as untrusted text, the job's end as a last line with its status, closing the buffer cancelling the job, a second open reusing the buffer.
- Theme 4, sprint task 4 (`dockerfile-support`): the `dockerfile` filetype for `Dockerfile`, `Containerfile`, `Dockerfile.*`, `Containerfile.*`, and `*.dockerfile`, a tokenizer plugin (instructions in any case, comments, strings, variables, a backslash continuation, a here-document carried in the line state), the `#` comment marker, the docs and the syntax-highlighting spec.

## Impact

- carat/domain: `container.rb`, `container_listener.rb`, `config.rb` (the `container` scope), `filetype.rb`, `comments.rb`.
- carat/ports: `container_port.rb`, and `ProcessPort#installed?` so the adapter finds docker or podman through the driver's absolute PATH lookup.
- carat/adapters: `command_containers.rb`, `container_listing.rb`, `container_outcome.rb`, `editor_assembly.rb`; carat/drivers: `process_runner.rb` (`installed?`); carat/doubles: `fake_containers.rb`, `fake_processes.rb`, `editor_harness.rb`; bin/carat.rb.
- carat/plugin_api.rb, carat/use_cases/plugins, carat/plugins/containers, carat/plugins/dockerfile (themes 2 to 4).
- config/default.caratrc, config/plugins.caratrc, and the generated mirrors.
- docs: architecture.md (the ContainerPort row, `installed?`, the `container` scope), codebase-map.md, plugins.md, actions.md, design.md, compatibility.md where a command is added.
- Delta specs: containers (new), plugin-host, syntax-highlighting.
- docs/compatibility.md: unchanged, no Neovim command, key, or option is added: the filetype name is a value of the existing `filetype` option and the setting is Carat's own, in docs/examples.md.
- README.md: unchanged, the README names no port, plugin, or file type of the editor.
- docs/architecture.md: changed, the Ports table and the Configuration scopes.

## Out of scope

- A shell inside a container, Compose, remote hosts, and image building (the user's decision).
- The user's council items A, B, D to H and the debugger items, which stay in the feature Pool.
- Any container command read from a project file: the command is a program to run, so only the shipped and user files name it.
