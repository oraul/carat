# Brief

CHANGE: split-guard-names   LANE: backlog   BRANCH: bugfix/split-guard-names   BASE: 43959231acac
WHERE: `.claude/workflows/deliver-change.js:1802` splitAgainstUser (the line test `\b(split|splits|splitting)\b|queue the rest|deliver the first` matches the word inside a code name or a quoted backlog heading), `.claude/workflows/deliver-change.js:1838` (the plan step stops the run on it); `tools/tools_test.sh:6622` (its cases).
WHY: workflow-sweep, decided by the user as one delivery, stopped in its plan step although the planner split nothing: a decision listing the backlog entry "One-use alias of split.raised" as gone matched `\bsplit\b` in `split.raised`; headings such as "A run_state.sh paragraph splits its Usage list" would stop the next two user-decided deliveries the same way.
OUTCOME: the guard stops a run only when the planner itself splits the work (a decision or note that splits the change, queues the rest, or delivers the first part); the word inside a code name (`split.raised`, `text.split(`), inside a quoted backlog heading, or inside backticks no longer counts; a real split of a one-delivery brief still stops the run.
ACCEPTED WHEN: tools-test cases that fail before and pass after: a decision naming `split.raised` as gone, and a decision quoting the heading "A run_state.sh paragraph splits its Usage list", are not read as a split; the existing cases (split into five changes, queue the rest, an override decision, no user decision) keep their results. `make check` passes.
CONSTRAINTS: only the repository rules that apply; none added
OUT OF SCOPE: anything not named in OUTCOME
USER DECISIONS: the user (2026-11-29): "finish this split first and after do this two big tasks".
RULES: no agent reads, greps, or opens docs/backlog/ or docs/findings/*.md; a finding this change does not fix is appended to docs/findings/split-guard-names.md, none dropped; the pull request is opened by the branch-push Action from pr.md; no URL, address, or model name anywhere; keep to exactly this and name anything extra.
