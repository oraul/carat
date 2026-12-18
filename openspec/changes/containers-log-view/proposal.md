# Proposal: containers-log-view, the logs are whole

## Why

The user, on the containers panel, 2026-12-09: "My issue here it's that I need to see the logs, and they can't be cut", "the log, it stays in the right but it's not easy to read, it cuts many thing there", "the navigation on it, it's not so clarified, maybe something like the helper of shortcuts like the file finder", and "I want the ctrl d and u to page up and page down the list please". The council's candidate C, the pager tab, with the judges' grafts, was accepted ("Going with your recommendation"). Today the logs open in the right slot, 24 to 36 columns wide, with an empty keymap, so `q` does nothing, every line is cut at the slot's edge, the view never follows the tail, a level has no tone, and the panel names no key.

## What Changes

The plan `openspec/changes/containers-log-view/plan.md` has six tasks, delivered on branch feature/containers-log-view in its order, each a theme of `tasks.md`:

- The logs open in a buffer tab named after the container, focused, with a head row of its own (the name, the state, following or paused, the keys), and the host's log keys; `plugin.containers.logs` is `tab` (the default) or `split`, a full-height right edge slot; the plugin API goes to 2.27 and `follow_container_logs(id, place)` takes the place.
- Every log line wraps at the last text cell with the faint `↪`, as a page the host builds, so no character is ever cut.
- The view follows the tail anchored to the bottom, pauses on any motion up (`paused · N new`), and `G` resumes; `<C-d>` and `<C-u>` page half the rows.
- A line's level (ERROR, WARN, INFO, DEBUG) gets its mark and tone, and `/` and `n` draw the `[n/N]` count in the log view.
- The panel's head row names `containers N` and its keys, the states come before the image, toned, and the actions show `restarting…`, `starting…`, and `stopping…`; `<C-d>` and `<C-u>` page it.
- `?` opens the key hints dock over a buffer's own keys (a core action `hints.window`), in the panel and the log tab.

## Out of scope

The sprint's own list stands: K on a JSON line in a float, `:Logs since`, an error count in the status bar while the log tab is hidden, K on an exited container, two containers side by side, sending an error to a future AI panel, a name-first or stacked finder list (the Pool of `docs/queue-feature.md`), a shell inside a container, Compose, remote hosts, and image building. The log grep and the wide finder are the next two sprints.

## Docs left unchanged

- docs/compatibility.md: unchanged, it lists Neovim's behavior and the shipped configuration, and no key or option of those changes: the new key and option belong to the containers plugin, documented in docs/actions.md and docs/plugins.md.
- docs/architecture.md: unchanged, no layer, port, or rule changes: the log page is a use-case value built in the plugin layer's host side, the wrap a domain function.
- CLAUDE.md: unchanged, no hard rule, workflow step, or command changes.
- docs/conventions.md: unchanged, no make target is added or removed.
- docs/workflow.md: unchanged, the workflow's steps are not touched.

## Impact

- `carat/plugin_api.rb` (2.27), `carat/use_cases/plugins/` (container requests, the log view, window requests), `carat/plugins/containers/plugin.rb`, `carat/domain/` (buffer, buffer list, tab list, layout), `carat/adapters/` (tab bar, frame presenter, status bar), `config`, `docs/plugins.md`, `docs/actions.md`, `docs/design.md`, `docs/codebase-map.md`, `bench/keys.rb`, the `Makefile` budgets, and `test/`.
- Delta specs: containers, plugin-host, buffer-tabs, search, key-hints.
