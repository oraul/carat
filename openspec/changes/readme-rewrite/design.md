# Design

## Context

The sprint file `docs/sprints/sprint.20261203T223853Z.md` has one task, `readme-rewrite`, from the user's request alone. The README grew by appending: every change that touched a command, key, or option added to it, so it holds the make target table, the leader keys, the configuration lines, and the search, substitute, global, highlighting, file tree, and icon details that `docs/compatibility.md`, `docs/conventions.md`, and `docs/workflow.md` are the homes of.

## Decisions

- Two themes, one applied per start: (1) the details land in their documents (tasks 1.1 to 1.7), each text moved word for word under a heading of its own, so nothing is lost and the README is still whole until theme 2; (2) the README is rewritten and its checks added (2.1 to 2.5); (3) the backlog entries (3.1, 3.2).
- A moved text keeps its words. The only edits are those a move forces: a relative word ("below", "this README") that no longer points anywhere, and "fuzzy file finder", which the backlog entry of `README.md:5` says is wrong (the plugin matches by substring or initials).
- Where each text lands: the make target table and the build steps under Commands in `docs/conventions.md`; the gates and document budget paragraphs in a new section of `docs/workflow.md`; the configuration in `docs/examples.md`; the rest under the matching section of `docs/compatibility.md` (Search, Substitute, Global, Syntax highlighting, File explorer, Options read so far, Start screen, Cursor line and cursor shape, Key hints and command palette, Completion popup, Command-line mode, and a new section for the summary).
- The test script `tools/readme_rewrite_test.sh` has one group per task. A moving task's group holds the heading it lands under and the head and the tail of each moved line as phrases, found inside that section, so a truncated or misplaced move fails; the groups read the documents the text lands in and never the README, since the README stops holding it. It is run by named rows of `tools/tools_test.sh`.
- The tests that read README text are repointed in the fix commit of the README task (2.1), where their text leaves the README: `readme-ranges` of `tools/guard_lows_test.sh` reads `docs/compatibility.md`, the generator-text check of `tools/architecture_map_test.sh` reads `docs/conventions.md`, and the README row of the `tidy3` group of `tools/workflow_test.sh` is dropped because `docs/workflow.md` holds the same phrase and has its own row. The README keeps the phrase `at most 10 rounds`, so `max-reviews-readme` stays.
- The README's paragraph limit is 600 bytes and its byte budget 6144, set after the rewrite fits with the diagram and headroom; `tools/docs_lint.sh` reads them as a `BUDGETS` line and a `paragraphs` check, and a `mermaid` check reads the block.
- The gates: a default configuration change needs `docs/compatibility.md` or `docs/examples.md` (the configuration lines live in both), and a spec change needs `docs/compatibility.md` and `docs/architecture.md` in place of README.md and `docs/architecture.md`, or a proposal line "- docs/compatibility.md: unchanged, REASON". An agent, command, or workflow change needs no README.md: the process rule already asks CLAUDE.md, `docs/conventions.md`, or `docs/workflow.md`. This replaces a requirement; it does not drop one.
- Backlog entries: those whose only place was README text the rewrite removed are closed as such; the others move with their text to the backlog file of the document that now holds it, their location line naming that document.

## Risks

- Moving text word for word leaves long paragraphs in `docs/compatibility.md`; they are the user's text and the budget lint reads no document but those it names.
- `tools/gates.sh` is edited by the sprint's own task; the edit swaps a document, it removes no check.
- Found while applying theme 1: the `commit-scopes` group of `tools/guard_lows_test.sh` reads the archived tasks of `security-guards` and fails on any branch whose commits name a task scope that change lacks (t1-4 and up), so `make check-stage S=tools-test` cannot pass here; task 2.6 reads the tasks of the branch's own change instead, nothing being judged when the branch names none (a detached head).
