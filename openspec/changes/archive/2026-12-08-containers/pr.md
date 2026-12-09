feat(containers): add a containers panel, logs, and Dockerfile type

## Summary

Adds a container port with one adapter for any Docker-compatible command line, a bottom panel that lists containers and starts, stops, and restarts them, a container's logs in a read-only buffer that keeps filling, and Dockerfile and Containerfile as their own highlighted file type. Users of Docker or Podman can then manage containers and read their logs without leaving the editor, and Dockerfiles get colored instructions, strings, and variables.

---

## Changes

- Add the ContainerPort with list, start, stop, restart, and logs tasks, the one CommandContainers adapter that builds the argv itself and runs it through the process port, and a FakeContainers double
- Add the container.command setting, read from the shipped and user files only, with a project file's line refused and a fallback to docker or podman found on an absolute PATH entry
- Add the containers plugin whose panel opens in the bottom slot with name, image, and state as safe text, and keys on a row to start, stop, and restart, with rows for an empty list, a failure, a slow port, and no tool
- Add the host's container requests, which take an id and never an argv, and raise the plugin API's minor version
- Add a key on a row that opens the container's logs in a read-only buffer, each line shown as untrusted text, the job's end as a last line, a second open reusing the buffer, and a closed buffer cancelling the job
- Add the dockerfile file type for Dockerfile, Containerfile, their suffixed names, and .dockerfile, with a tokenizer plugin for instructions, comments, strings, variables, a continuation, and a here-document carried in the line state, plus the # comment marker
- Fix a hung container tool that left a list unfinished by ending the list at a deadline
- Fix the panel's columns, which were cut and padded by characters, to cut and pad by display cells
- Fix a followed logs job that outlived its plugin, which is now cancelled when the plugin is disabled
- Document the plugin's options and keys, the port table and configuration scope in the architecture doc, the codebase map, and the syntax-highlighting and containers specs, and add a lint row refusing the tool names outside the adapter

---

## Testing

- Run the tdd check over every test and fix pair of the change in a throwaway worktree, every pair confirmed and the run exits 0
- Run the two tests touched by the last fixes with make test-one, adapters_container_listing_deadline and plugins_container_requests_disable, both pass
- Run the security review of the worktree diff, its findings were applied as tasks and closed
- Run the code review of the worktree diff in rounds, its findings 5.1, 5.2, and 6.1 were applied test first and closed, and the last two commits tidy two tests after it

---

## Notes

The change is outside the numbered roadmap, as every feature item of the queue is. A shell inside a container, Compose, remote hosts, and image building are out of scope by the user's decision. The container command is a program to run, so a project file can never name it. No Neovim command, key, or option is added, so the compatibility doc is unchanged.
