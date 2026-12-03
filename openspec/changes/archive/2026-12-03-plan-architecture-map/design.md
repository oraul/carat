# Design

## Context

The new sprint's four items come from the user's request alone; no queue line or backlog entry holds them. The facet and git sprints were planned on 2026-12-02 and are not yet delivered; the request names both and what changes in each, so they are edited in place, against the workflow's rule that a sprint file is not changed once written.

## Decisions

- The new sprint is one sprint, no split, four tasks in the user's order, delivered first. Its Decisions line records the architecture council's verdict: sound, with every lint-checked rule kept and tagged lint-checked or review, `Ports::` added to `PLUGIN_REFERENCES`, the rank table unchanged, ruby-lsp allowed as a reading tool while CRuby never builds or tests carat, and the user-approved require check of each map group's "Uses:" line.
- Each task's Accepted when names the rows that fail before the fix: the port table read by heading name, the section references resolved by docs-lint, the doc's own byte budget, `docs/architecture.md` in `tools/rules.sh`, `TOOLS_RE`, and the stages of `tools/workflow.sh`, the map's groups and boundaries, the class headers, and the thread and fiber rule.
- In the facet sprint, `explorer-git` leaves and the three new tasks follow `diagnostic-text` in the user's order; `one-accent` takes the two backlog entries that wait on it, and first rereads the section 7 rows at HEAD, since a merged change may already have closed the sidebar header row. Where lines were checked against main after the async merge: the finder's lines moved (float_at, list_lines, style_list, preview_lines, the group ids, the grep title and preview), as did `float_spec.rb` and the design's Surfaces rule; the rest still hold.
- In the git sprint, `explorer-git` is inserted as task 2, right after `git-panel`, and reads status through task 1's reader as a task on the async port. Tasks 1, 3, and 4 keep their wording, so `tools/git_sprint_test.sh` still passes.
- Light-theme contrast goes into the feature queue as its own small item, within the lane's byte budget.

## Risks

- The new sprint rewrites text that three tools tests pin (`tools/async_port_test.sh`, `tools/spinel_pin_test.sh`, and their `tools/tools_test.sh` cases); its first task rewrites them with the document.
- The facet sprint is now twelve medium tasks; whatever a delivery leaves open goes to `docs/sprints/deferred.md` with its whole entry.
