# Design

## Context

The request names two docs/queue-backlog.md items of Pool item 8, `ruby-guard` and `scan-scheme-host`, and the tasks of the tools sprint they join, 1 and 5. Neither has a backlog entry, so each queue item is its whole text; its earlier queue wordings (b70f456, #292, and 01e20fe, #310) carry the evidence and the test each first asked for.

## Decisions

- `ruby-guard` joins task 1, the guard's task, since its fix is in tools/agent_guard.sh. At planning (36fc261) the guard already refuses `ruby` and `python3`, but only through its catch-all at :689, "is not a command of this profile", which names neither CLAUDE.md's Ruby-through-Spinel rule nor make. Its Accepted when is a tools/tools_test.sh row expecting a reason naming Spinel and make for `ruby -e 1` and its tools (`irb`, `gem`, `bundle`, `rake`) and for `python3 -c 1`, which fails before the fix.
- `scan-scheme-host` joins task 5, the task of tools/rules.sh and the scanners, since the fix is in URL_RE (tools/rules.sh:12), which tools/scan_text.sh reads. A sed substitution with colon delimiters and an empty pattern is reported as a url at planning, checked by running the scanner. Its Accepted when is a tools/tools_test.sh row passing that token, built from split parts, with a row still refusing a scheme form with a host; the first fails before the fix.
- The sprint text describes the hostless token in words and never writes it, since the content gate runs the same scanner on the sprint file.
- Each Entry is Pool item 8's line as it read before the move, whole, with its earlier wordings; the line stays in the queue with `main-docs-lint` alone.
- The sprint's earlier Decisions clause that left the two items in the queue is kept, marked as superseded by the amendment, so the history reads in order; docs/queue-backlog.md's Decisions do the same.

## Risks

- Task 1's guard edit and task 5's URL_RE edit are both critical b files; the sprint already orders its guard edits before the security sprint's, one guard edit at a time, and the two additions change nothing there.
