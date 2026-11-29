# Proposal

## Why

The delivery workflow stops a plan that splits a brief the user decided as one delivery. Its line test read the word split anywhere, so a decision listing the backlog entry "One-use alias of split.raised" as gone stopped the user-decided workflow-sweep delivery in its plan step although the planner split nothing. Headings such as "A run_state.sh paragraph splits its Usage list" would stop the next two user-decided deliveries the same way.

## What Changes

- Delivery workflow: `splitAgainstUser` removes backticked spans, double-quoted spans, and code names (`name.split`, `split.name`, `split(`) from each decision or note before testing for the words split, splits, splitting, queue the rest, or deliver the first. A second test reads the line with only its quote marks removed for a directive (split into, split the brief, split up, in two), so a split worded inside quotes still counts. The override and no-split exemptions are unchanged, and a real split of a one-delivery brief still stops the run.
- `README.md`: the pipeline's planner step notes the guard ignores the word inside backticks, a quoted heading, or a code name.
- tools-test: a case where a decision naming `split.raised` as gone, a decision quoting the heading "A run_state.sh paragraph splits its Usage list", and a decision with `text.split(` and a backticked word are not read as a split, and a note quoting a heading and then splitting the change still is, as is a quoted "split into two changes" and a backticked split before the brief. It fails at the base commit and passes after.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

- Code: `.claude/workflows/deliver-change.js` (`splitAgainstUser`).
- Tests: `tools/tools_test.sh`.
- Out of scope: the plan step's stop call, the planner agent file, and every other guard.
- Assumptions: a code name is a word run joined to split by a dot or followed by an opening parenthesis; a quoted span that is not worded as a directive (split into, split the brief, split up, and the like) quotes something else; a split worded as a directive inside quotes or backticks is still the planner's own split and stops the run.
- README.md: changed, the pipeline's planner step says the word split inside backticks, a quoted heading, or a code name is not a split.
- docs/architecture.md: unchanged, no layer, port, or rule moves.
- docs/codebase-map.md: unchanged, no file is added, moved, or removed.
- docs/compatibility.md: unchanged, no Neovim command is touched.
- docs/actions.md: unchanged, no action is bound or changed.
- CLAUDE.md: unchanged, the planner bullet's rule (follow the user's decision) is the same; only the guard's matching is narrowed.
