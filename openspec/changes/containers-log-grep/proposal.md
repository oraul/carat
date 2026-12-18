# Proposal: containers-log-grep, grep the logs

## Why

The user, on the containers panel, 2026-12-09: "Maybe the log can have a grep too" and "The potential of the logs to debug stuff". The council's candidate C, the pager tab, with the judges' grafts, was accepted ("Going with your recommendation"); `containers-log-view` (merged as #436, archived under `openspec/changes/archive/2026-12-18-containers-log-view/`) made the logs a tab, wrapped, followed, and levelled. Today a request id can only be found by eye or with `/`, an error's stack trace is scattered among other lines, and no key opens the code a frame names.

## What Changes

The plan `openspec/changes/containers-log-grep/plan.md` has five tasks, delivered on branch feature/containers-log-grep in its order, each a theme of `tasks.md`:

- `&` filters the log by record (a line with a level and the lines after it with none), the token under the cursor its placeholder, matches tinted, `n` `N` with `[3/11]`, the follow going on inside the filter, `Esc` clearing it; the host request `filter_container_logs(buffer, pattern)` takes the plugin API to 2.28.
- `]e` `[e` `]w` `[w` jump between errors and warnings.
- `⏎` and `gF` on a `path:line` open that file in a new tab.
- `*` and `#` search the whole token under the cursor.
- `r` restarts the container from its logs and `y` copies the record.

## Out of scope

The plan's list stands: K on a JSON line in a float, `:Logs since`, an error count in the status bar while the log tab is hidden, K on an exited container, two containers side by side, sending an error to a future AI panel, a shell inside a container, Compose, remote hosts, image building.

## Docs left unchanged

- docs/compatibility.md: unchanged, it lists Neovim's behavior and the shipped configuration, and no key or option of those changes: the keys belong to the containers log tab, documented in docs/actions.md, docs/plugins.md, and docs/design.md.
- docs/architecture.md: unchanged, no layer, port, scope, or rule changes: the new classes are nested in existing files of their layers and the `keymap.logs` scope already stands.
- CLAUDE.md: unchanged, no hard rule, workflow step, or command changes.
- docs/conventions.md: unchanged, no make target is added or removed.
- docs/workflow.md: unchanged, the workflow's steps are not touched.

## Impact

- `carat/plugin_api.rb` (2.28), `carat/use_cases/plugins/`, `carat/domain/container_listener.rb` (nested classes, no new file), `carat/adapters/reading_rebuild.rb`, `carat/adapters/frame_presenter.rb`, `carat/plugins/containers/plugin.rb`, `config/default.caratrc`, docs, `bench/keys.rb`, `tools/load_budget.txt` (new rows only, none raised), and `test/`.
- Delta specs: containers, plugin-host.
