# Design

## Context

The sprint file gives four tasks in the user's order. The process port already runs a program as a job (begin_job, job_status, end_job) and the async port reads its output without blocking, and `ProgramJob` streams a job's lines to a `JobListener`; the container work stands on both and adds no thread.

## Decisions

- Four themes, one per sprint task, each task's test in its own file so that no command is shared.
- The answers are plain values, delivered to a `Domain::ContainerListener` (a `JobListener` that also hears `found(container)` for each container and `done(failure)` for a list or an action), because Spinel pins arrays only of builtin element types, so the port never answers an array of `Container`. A method answers its task's id, 0 when it refused before submitting (a bad id, no tool), the listener having heard `done` with the reason at once.
- The adapter builds every argv alone: `ps --all --no-trunc --format` with a template of ID, Names, Image, and State separated by tabs, and `start`, `stop`, `restart`, and `logs` (`logs --follow` for the panel) with `--` before the id; an id that is not 12 to 64 hexadecimal digits is refused before an argv exists.
- The command is the words of `container.command`, read once from the configuration port, else docker, else podman, the first one `ProcessPort#installed?` finds on an absolute PATH entry (the driver's `program_path`, so a project's own `docker` is never run). The setting is a program to run, so `Config` refuses it from a project file as it does a language command.
- A list is read by `ContainerListing`, which starts the command with begin_job, reads the merged output raw with read_within, and parses the rows in `apply`, so a name holding an escape, U+202E, or bytes that are not UTF-8 is kept as data and cleaned only where it is shown. An action and logs run as `ProgramJob`, an action's output heard by `ContainerOutcome`.
- No use case, plugin, or value names docker, podman, or nerdctl: the lint test refuses the three names outside the adapters and the config's own prose.
- The adapter is built in bin/carat.rb over the process runner and the fiber runner; the assembly takes it as `containers:` and keeps a reader; the harness gives it a `FakeContainers` over the manual async port, whose requests run at a tick and which can hold a request until a test releases it, as a slow tool.
- The plugin reaches containers through two host requests of API 2.25, `list_containers` and `control_container(verb, id)`, held by `ContainerRequests`, which takes a verb and an id from the plugin and calls the port; the port refuses a bad id, so no argv or option is the plugin's. A request answers the port's task id, its result arrives through `on_task` as any task's does, a list as one tab-separated line a container with each field's tab or line break made a space, and `cancel_task` cancels it on the async port. A plugin holds at most 16 requests in flight, as it holds 16 tasks.
- The containers plugin keeps its own copy of the safe text, as the git plugin does, since a plugin requires only its own directory; its panel is a scratch buffer in the bottom slot, one row a container, its keys `s`, `x`, and `r` acting on the row's container and reading the list again when the task ends.

## Risks

- `ProcessPort` gains `installed?`: every double and driver of the port answers it (FakeProcesses by its installed commands).
- A listing past 1 MiB is cut and its child killed, with a failure the panel shows.
