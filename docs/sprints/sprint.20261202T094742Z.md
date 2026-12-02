# Sprint 20261202T094742Z

Decisions: the user's request of 2026-12-02 plans a Spinel bump to land before the async sprint, one sprint, no split, four tasks in the user's order (spinel-bump, spinel-notes-recheck, concurrency-facts, spinel-workarounds); every failure the new Spinel brings is fixed in carat's code, never by pinning an older Spinel; carat's concurrency stays threads and queues, the base for the async sprint; planning only, the feature hold of 2026-11-23 still stops any delivery from starting until the user lifts it; the spinel-workarounds item leaves Pool item 10 of docs/queue-feature.md, and the six backlog entries the queue folded into it (each marked "Queue item `spinel-workarounds`") move with it.

## Task 1: Pin Spinel at the head of its master branch

- Source: the user's request of 2026-12-02 (no queue line holds it)
- Heading: `spinel-bump`
- Where: Makefile:20 (SPINEL_REF at 2f6c24864127a5609533a786a6af120b7438de08), Makefile:15 to :19 (the bump procedure in its comment), Makefile:202 (spinel-header, which regenerates the vendored header); tools/spinel/spinel_rt_responds_generated.h:1 (the header generated from Spinel's src/builtin_ops.c at the pin); tools/spinel/gen_respond_to_tables.rb:5; docs/spinel-notes.md:51 (a bump past 2440954d1 is checked for compile time, not only for rounds)
- Accepted when: `make spinel-rev` prints 13ec4862e649cb93f58a39ba544812982b5f367f, which fails before the fix (it prints 2f6c24864127a5609533a786a6af120b7438de08); `make spinel-header` run at the new pin leaves tools/spinel/spinel_rt_responds_generated.h with no diff against the committed one; after `make toolchain` at the new pin, `make check` passes, every stage (build, dev-build, test-build, test-run, diagnose clean, bench-budget within its budgets, metrics, tools-test, gates), each failure the new Spinel brought fixed in carat's code with a row that failed at the new pin before its fix; test-build and diagnose seconds at the new pin are recorded beside the old pin's, as the compile-time check asks
- Entry: the user's request of 2026-12-02, task (1): "spinel-bump: move SPINEL_REF in the Makefile from 2f6c24864127a5609533a786a6af120b7438de08 to the current head of Spinel's master branch (13ec4862e649cb93f58a39ba544812982b5f367f when planned, about 2876 commits later), regenerate whatever the Makefile generates from Spinel at the pinned commit, and fix every build, test, diagnose, and bench failure the new Spinel brings by changing carat's code, not by pinning an older Spinel." The sprint is "a Spinel bump before the async sprint, one sprint, no split".

## Task 2: Recheck the Spinel notes at the new pin

- Source: the user's request of 2026-12-02 (no queue line holds it)
- Heading: `spinel-notes-recheck`
- Where: docs/spinel-notes.md:3 (each note holds at SPINEL_REF; an open note is rechecked when the pin is bumped); the dated facts at :12 (Symbol#to_s), :13 (String#inspect), :14 (Process.wait in a Fiber), :15 (private_constant, probed at 2f6c2486), :23 (File.file?, FIFO opens, Spinel 2f6c2486's lib/sp_cold.c), :24 (byteindex from a continuation byte); the open notes at :26 (line[i, 1], rechecked at 2f6c2486), :52 (destructured values), :59 to :61, :63, :64 (Known miscompilations), :71 (make types); :22 (threads, no global lock, Ractor)
- Accepted when: each note that names a Spinel commit or a measurement is rerun at 13ec4862 with a reduced probe or the row that enforces it; a note whose fact changed is rewritten with the commit that changed it and what the probe printed at 2f6c2486 and at 13ec4862, a note that still holds says it was rechecked at 13ec4862, and a note whose pitfall is gone says so with its workaround named for spinel-workarounds (task 4); no note still cites 2f6c2486 as the pin after the fix, and `make check-stage S=docs-lint` passes
- Entry: the user's request of 2026-12-02, task (2): "spinel-notes-recheck: re-run the facts docs/spinel-notes.md records against the new commit and update each note that changed."

## Task 3: Record the concurrency facts checked at the new pin

- Source: the user's request of 2026-12-02 (no queue line holds it)
- Heading: `concurrency-facts`
- Where: docs/architecture.md:23 (the Ractor non-goal: "Spinel never mentions" it beside its threads, fibers, mutexes, queues, and condition variables), :46 (section 2.1: threads with no global lock, shared state through Mutex or Queue, the editor core starts none), :278 and :279 (section 8.4: MainLoop, the single editor thread, and the service threads), :433 (section 13, the Concurrency decision: "Spinel documents threads and queues, not Ractor; fibers have no scheduler on Spinel")
- Accepted when: docs/architecture.md's concurrency sections (1, 2.1, 8.4, 13) name 13ec4862 as the commit they were checked at and record, against Spinel's sources and its docs/limitations.md at that commit: Ractor still has no runtime in Spinel (only builtin method-table names, no Ractor.new, no test); the fiber scheduler is not supported (Fiber.scheduler always nil; blocking IO and sleep park the green thread on Spinel's own M:N scheduler); Spinel threads run with true parallelism, no global lock, an M:N scheduler with work stealing and preemption, and scheduler-aware sleep and blocking IO; carat's concurrency stays threads and queues, the base for the async sprint. The text no longer says Spinel never mentions Ractor, each fact is confirmed at 13ec4862 before it is written (a fact that does not hold stops the task with what was found), and `make check-stage S=docs-lint` passes
- Entry: the user's request of 2026-12-02, task (3): "concurrency-facts: update docs/architecture.md's concurrency sections to record what was checked at the new commit: Ractor still has no runtime in Spinel (only builtin method-table names, no Ractor.new, no test), the fiber scheduler is not supported (Spinel's docs/limitations.md: Fiber.scheduler always nil, blocking IO and sleep park the green thread on Spinel's own M:N scheduler), and Spinel threads run with true parallelism, no global lock, an M:N scheduler with work stealing and preemption, and scheduler-aware sleep and blocking IO; carat's concurrency stays threads and queues, the base for the async sprint."

## Task 4: Remove the Spinel workarounds the new pin no longer needs

- Source: docs/queue-feature.md, Pool item 10; docs/backlog/carat/use_cases/handle_key.rb.md; docs/backlog/carat/domain/ex_range.rb.md; docs/backlog/carat/domain/key_notation.rb.md; docs/backlog/carat/domain/json.rb.md; docs/backlog/carat/domain/utf8.rb.md; docs/backlog/test/lint.rb.md
- Heading: `spinel-workarounds`; "## HandleKey#step discards the queue dispatch returns"; "## The Spinel boundary guards in ExRange and MarkdownText have no test"; "## KeyNotation branches on a Symbol constant the notes call miscompiled"; "### The language gateway's and SymbolOutline's untyped reads have no item"; "## Nothing enforces Utf8.boundary on an offset byteindex"; "### test/lint.rb helpers return arrays to destructure"
- Where: carat/use_cases/handle_key.rb:298 (step drops the queue dispatch returns), :323 (complete), :329 (dispatch's contract, for the empty array note at docs/spinel-notes.md:60); carat/domain/ex_range.rb:52, carat/domain/markdown_text.rb:88, :418 (the Utf8.boundary guards, for docs/spinel-notes.md:24); carat/domain/key_notation.rb:161, :168 (`when Key::DELETE`, `when Key::INSERT`, for docs/spinel-notes.md:64); carat/domain/json.rb:37, :45, :53 (Json.field, element, reach) read 78 times in carat/adapters/json_rpc_language_gateway.rb and 9 in carat/adapters/symbol_outline.rb; carat/domain/utf8.rb:54, carat/plugin_api.rb:350 (the inlined copy); test/lint.rb:266 (expected_declaration), :895 (typed_readers), read back through Carat::Json.element in 17 lines of test/lint.rb, from :294 to :1470
- Accepted when: each workaround a note of docs/spinel-notes.md names is judged at 13ec4862 by task 2's recheck, and one the new Spinel no longer needs is removed with the row that keeps its behavior passing; an editor row that a key queued by a dispatch from step and from complete is run, kept or replayed as dispatch's contract says, fails before the fix (or the contract is dropped with the empty array note when that note is gone at 13ec4862); domain_ex_range rows for `1,` then a continuation byte and domain_markdown_text rows for a continuation byte after a newline and inside a link target fail with a guard removed; domain_keys rows formatting `<Insert>` and an unknown code fail before the fix if the folding still holds, else they pass and the case form stays; a lint row refusing a byteindex or byterindex with an offset outside Utf8.boundary, the plugin_api.rb copy allowed, fails on a reduced offending line before the fix; lint's two helpers return typed records with no Carat::Json.element read left on them; the gateway's and SymbolOutline's reads move onto typed readers with a lower SP_TIMING rebuild count at the pin
- Entry: the whole queue line, Pool item 10 of docs/queue-feature.md: "10. `vim-increment` (T2, estimated small); `git-push-pull`, `git-diff-blame`, `language-any`, `vim-macros-marks`, `spinel-workarounds` (T2, estimated medium each)." This item: `spinel-workarounds` (T2, estimated medium). The user's request of 2026-12-02, task (4): "spinel-workarounds: the spinel-workarounds item of docs/queue-feature.md's Pool line 10 (moved out of that line in the same commit), removing workarounds the new Spinel no longer needs."
  The backlog entry, whole, from docs/backlog/carat/use_cases/handle_key.rb.md:
  ## HandleKey#step discards the queue dispatch returns
  - Where: `step` in `carat/use_cases/handle_key.rb` (line 172 at `leader-layout`) ignores the queue `dispatch` returns, though `dispatch`'s comment says the caller assigns it; it works only because `call`'s queue starts as the one key. Quality advisory of `leader-layout`.
  - Why it matters: the two call sites follow different rules, so a later change to the queue in `step` can silently drop or replay keys.
  - Fix outline: assign the result in `step` too, or narrow the comment to the timeout path.
  - Raised again as "HandleKey drops the queue dispatch returns": Where: `carat/use_cases/handle_key.rb:247` (`step`) and :272 (`complete`), against dispatch's contract at :278-280. Periodic quality at bd86828. Why it matters: the contract exists because the pinned Spinel can lose appends to the caller's array; `step` relies on in-place mutation anyway. Fix outline: honor the contract or drop it, with a test that fails without the fix. Queue item `spinel-workarounds`.
  - Category: editor
  - Added: 2026-11-05
  The backlog entry, whole, from docs/backlog/carat/domain/ex_range.rb.md:
  ## The Spinel boundary guards in ExRange and MarkdownText have no test
  - Where: `carat/domain/ex_range.rb:46`, `carat/domain/markdown_text.rb:53` and `:277`. Sprint-3 quality review of `spinel-rebump`.
  - Why it matters: under the pinned Spinel a `byteindex` from a continuation byte raises `IndexError` without the `Utf8.boundary` guard; `RpcFramer`, `TextLines`, `VimPattern`, `Paths`, and `read_file` each got a regression row, these three did not, so removing a guard passes the suite.
  - Fix outline: rows in `test/domain_ex_range.rb` (a range such as `1,` then a continuation byte) and `test/domain_markdown_text.rb` (a continuation byte after a newline and inside a link target). Queue item `spinel-workarounds`.
  - Also: carat/domain/markdown_text.rb, test/domain_ex_range.rb, test/domain_markdown_text.rb
  - Category: editor
  - Added: 2026-11-14
  The backlog entry, whole, from docs/backlog/carat/domain/key_notation.rb.md:
  ## KeyNotation branches on a Symbol constant the notes call miscompiled
  - Where: `carat/domain/key_notation.rb:150`; `test/domain_keys.rb`. Periodic quality.
  - Why it matters: `when Key::INSERT` has the shape `docs/spinel-notes.md` says folds to false, and no row formats `<Insert>` or `<Unknown>`.
  - Fix outline: format rows for both; if they fail, guard returns as `Mode.visual_kind`. Queue item `spinel-workarounds`.
  - Also: test/domain_keys.rb, docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-10
  The backlog entry, whole, from docs/backlog/carat/domain/json.rb.md:
  ### The language gateway's and SymbolOutline's untyped reads have no item
  - Location: `carat/domain/json.rb:53` (`Json.field`, `element`, `reach`), `carat/adapters/json_rpc_language_gateway.rb`, `carat/adapters/symbol_outline.rb`, `docs/spinel-notes.md:47` (sprint-5 quality review).
  - Why it matters: the typed readers serve the language-server tests (about 68 calls, 1,181 to 779 rebuilds), but the gateway's 210 untyped reads and SymbolOutline's 18 stay, as the Spinel notes list them.
  - Fix outline: move the gateway's and SymbolOutline's reads onto the readers, accepted with a lower `SP_TIMING` rebuild count at the pin. Queue item `spinel-workarounds`.
  - Also: carat/adapters/json_rpc_language_gateway.rb, carat/adapters/symbol_outline.rb, docs/spinel-notes.md
  - Category: editor
  - Added: 2026-11-15
  The backlog entry, whole, from docs/backlog/carat/domain/utf8.rb.md:
  ## Nothing enforces Utf8.boundary on an offset byteindex
  - Where: `carat/domain/utf8.rb:54`; `carat/plugin_api.rb:347` repeats the loop inline. Sprint-3 quality review of `spinel-rebump`.
  - Why it matters: a new `byteindex(needle, offset)` call that skips `Utf8.boundary` raises under the pinned Spinel on a continuation byte, and only memory keeps the rule.
  - Fix outline: a `test/lint.rb` rule refusing a `byteindex` with an offset argument outside `Utf8.boundary`, the `plugin_api.rb` copy allowed. Queue item `spinel-workarounds`.
  - Also: carat/plugin_api.rb, test/lint.rb
  - Category: editor
  - Added: 2026-11-14
  The backlog entry, whole, from docs/backlog/test/lint.rb.md:
  ### test/lint.rb helpers return arrays to destructure
  - Location: test/lint.rb:255 (`expected_declaration` returns namespaces and base) and :862 (`typed_readers` returns name and type pairs), read back through `Carat::Json.element` at 283, 874, 892, 893, 1290, 1298 to 1300. Sprint-6 review, quality advisory. Queue item `spinel-workarounds`.
  - Why: the tests rule asks a helper returning several values to return an object with typed readers.
  - Fix outline: small typed records (a declaration with namespaces and base, a reader with name and type) and drop those element reads.
  - Category: code-quality
  - Added: 2026-11-15
