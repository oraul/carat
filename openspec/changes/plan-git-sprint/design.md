# Design

## Context

The three tasks are names on Pool items 9 and 10 of `docs/queue-feature.md` with no backlog entry folded into them; their scope comes from the user's request of 2026-12-02 and from the code they touch: the `git_signs` plugin's safety words and its `run_program` calls, the host's `open_scratch`, `open_float`, and `prompt` requests, and `PROGRAM_ENVIRONMENT`, whose empty `GIT_ALLOW_PROTOCOL` allows no transport.

## Decisions

- One sprint, no split, three tasks in the user's order, as the request says; the queue's estimates stay (git-panel large, the other two medium).
- Every git process runs through the async port of the async sprint: short commands as tasks (its task 5, task-programs), a commit, a push, and a pull as jobs (its task 8, program-jobs); none goes through the blocking `run_program`. Each task's Accepted when has a slow stub git leaving keys handled and frames drawn.
- git-panel lists `git status --porcelain -z` in a slot with the design's `M A ? D` letters, opens, stages, unstages, and commits; no further magit-style design.
- git-push-pull is the one task that loosens the transport policy: only its two commands get the transports a push or a pull needs, `ext::` still refused, no terminal prompt, every other program keeping the empty `GIT_ALLOW_PROTOCOL`; the security review reads it.
- git-diff-blame runs `git diff` with `--no-ext-diff --no-textconv` and `git blame --porcelain`, so no configured driver runs; blame shows in a buffer or float, since range highlights and virtual text are a separate backlog entry.
- Names, authors, and output from git are untrusted text, shown through the safe text the finder uses.
- The hold is recorded as lifted in the queue's Decisions, and the "Held:" line goes; the earlier sprint files keep their "planning only" Decisions lines, since the request forbids editing them.

## Risks

- The sprint depends on the async sprint's port, plugin task request, program task, and jobs; it must not start before that sprint merges.
- The transport change of git-push-pull widens what a git child may reach under a trusted root; its rows must prove every other program unchanged.
