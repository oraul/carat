# Sprint 20261204T152749Z

Decisions: the user's requests of 2026-12-04 plan three sprints, one sprint file each, on a new track D, delivered in this order in the next free delivery slot: (1) reading view, the look (docs/sprints/sprint.20261204T152748Z.md), (2) reading view, navigation (docs/sprints/sprint.20261204T152749Z.md), (3) Mermaid diagrams (docs/sprints/sprint.20261204T152750Z.md); track B becomes facet (docs/sprints/sprint.20261202T093540Z.md), features (docs/sprints/sprint.20261203T220601Z.md), Glass warm round 2 (planned on 2026-12-05 as docs/sprints/sprint.20261205T113100Z.md to docs/sprints/sprint.20261205T113104Z.md), the reading-view sprint leaving track B for track D, all recorded in the Decisions of docs/queue-feature.md; why, in the user's words when asked how to order them ("Both on D now (Recommended)"): "Plan the reading-view sprint and the Mermaid sprint together now, both on track D: reading view first, then Mermaid, in the next free slot. Track B becomes facet, features, Glass warm round 2. The reading view uses palette tokens, so round 2's palette applies to it afterwards."; the content comes from two design councils (the reading view, and the Mermaid engine) the user read and decided on 2026-12-04, and what each task needs of them (rules, caps, drawings) is copied into these files; on the reading council the user answered "Yes to all five recommendations": links underlined on reading surfaces only, recorded in docs/design.md; strong text bold, recorded in docs/design.md as content emphasis, not chrome; faint rounded flowchart nodes; the keyword colour muted one step, a palette move that belongs to Glass warm round 2, which will retune the palette, and to none of these three sprints; the fourth answer (Mermaid as a plugin behind a hook) is superseded by the user's later decisions; on the reader seam the user answered "Please!": the engine takes a format-neutral model and Mermaid is its first reader (FlowGraph renamed from MermaidGraph, SequenceModel, a reader table keyed by fence language in the domain, the engine files naming no Mermaid constant, a later plugin hook attaching at this seam); on the engine council's five questions the user answered "All recommended": (1) the engine lives in core now, shaped as step(units) so a plugin hook can wrap it later at the reader seam, (2) the caps are 140 sequence messages, a canvas of figure width by 420 rows, 250k work units per diagram and 1M per file, (3) a one-time shift of the text below a visible diagram when the height estimate misses is accepted, (4) a setting reading.diagram_ascii, off by default and part of the cache key, draws diagrams in ASCII glyphs, (5) diagrams fit the figure width (window width minus 4); async, which the user asked to keep in mind ("Remember the async"): every piece of work that can run longer than a frame goes through the existing async port (docs/architecture.md, Concurrency; Domain::AsyncTask, carat/drivers/fiber_runner.rb in the app, carat/doubles/manual_async.rb in tests, with submit, cancel, pass, tick, take_applied, and overrun), never a thread or a timer of its own, and the editor reads keys between slices; sprint 1's formatting stays synchronous within the existing READING_RAW_LIMIT, sprint 2 schedules its rebuilds through the port, sprint 3 draws its diagrams through it; this sprint is (2), navigation: the reading council's sprint 1 tasks 12 to 16, as tasks 1 to 5 here in that order, plus the search of the drawn text with /, ?, n, and N as the council's UX says, task 6; `za` (the diagram flip) is not in this sprint, sprint 3 ships it; async: the debounced rebuild on resize and the rebuild on :w are scheduled through the async port (a task parked at the port's sleep or pass and stopped by cancel, never a timer or a thread of its own), a newer rebuild cancelling an older one, and a rebuild of a large file that exceeds a frame runs as a task in slices with pass between them, the way sprint 3's DiagramTask does, so typing and scrolling never wait on it, task 3 holding the rows that prove it (a key read between slices, a cancel on leave, overrun at 0.0); the backlog entry "ToggleReading's call takes a Command it never reads" (docs/backlog/carat/use_cases/docs/toggle_reading.rb.md) moves whole into task 1, which rewrites that call, and leaves its backlog file; the other entries of the backlog files of carat/domain/markdown_text.rb, carat/domain/docs_text.rb, and carat/use_cases/docs/format_docs.rb that sprint 1 does not take stay where they are; no queue line moves for this sprint; it builds on sprint 1's rows (the surface value, the measure and margin, the heading and link spans), so it starts once sprint 1 merged and triages its Where lines, given at main at planning (0fea9ab), against main as it then stands; every task is accepted beside its named test with `lh` 26.0, `j` 27.0, and `insert` 26.0 held (make bench-budget), as the queue's header asks; change name for delivery: reading-nav, branch feature/reading-view-navigation; the user's decisions of 2026-12-05 on two design councils (the Glass warm council and the design refinement council), recorded in the Decisions of docs/queue-feature.md, add follow-up tasks to this sprint on track D, reading-look (docs/sprints/sprint.20261204T152748Z.md, in delivery) untouched: reading-view tables are adaptive-ruler with the fit fixes (the user: "Go with your recommendation"); headings H1 to H3 bold in the reading view, set apart by space, overturning the reading council's bold-free headings (the user: "approve the first 3 please", with dark text #ded6ca and the quiet NORMAL pill, which are Glass warm round 2's); motion is the refinement council's list except scrolling, so nothing eases scrolling here (the user: "About the scrolling, I don't know... it seems buggy sometimes, this is the only exception that I don't want (at least for now)"), and this sprint held no eased scroll, so none is removed; the new tasks, as the council placed them: at the head, before task 1, task 7 `reading-table-rhythm` (the fit, the rhythm, MARKUP_TABLE_HEAD, tests at 60, 80, and 100 from the three samples copied into it, ascii identical except `-`) and task 8 `reading-blocks` (R1 bold headings, R5 callouts, R3 code band, R2 one right edge, R10 one rhythm, N10 ordered lists); right after task 1, task 9 `reading-table-ruler` (the row ruler; at 16 colours the cursor row only); task 4 gains R7 (jumps land the heading on the window's third row) and task 5's `#anchor` follow lands by it; tasks 1 to 6 keep their numbers, since reading-look's and mermaid-diagrams' sprint files cite them, so the new tasks are numbered 7 to 9 and the delivery order is the file's order: 7, 8, 1, 9, 2, 3, 4, 5, 6; the code band's ground (BAND) and the palette are Glass warm round 2's (docs/sprints/sprint.20261205T113100Z.md on track B), and its motion sprint (docs/sprints/sprint.20261205T113104Z.md) follows this sprint; the floats' frameless tables (R8) reuse task 7's fit from the palette sprint's task 11 once this sprint merged; every value, rule, sample, and drawing these tasks need is copied here, and their Where lines cite main at planning (ca6d2e7) and reading-look's worktree as the council read it, triaged against main when this sprint starts.

## Task 7: Tables fit the measure, keep identifiers whole, and breathe by rows

- Source: the user's decisions of 2026-12-05 (reading-view tables are adaptive-ruler with the fit fixes: "Go with your recommendation"); the refinement council's section 4 and its placement, reading-nav's head task `reading-table-rhythm`, before task 1, since task 6 (search) needs whole identifiers (no backlog entry or queue line holds it)
- Heading: `reading-table-rhythm`
- Where: carat/domain/markdown_text.rb (reading-look task 9's table drawing: column_widths, cell_lines, draw_plain, draw_records, figure_start; its records fallback `room < CELL_MIN * cols`, markdown_text.rb:595 to :606 in the reading-look worktree when the council read it); carat/domain/highlight.rb (the markup ids, MARKUP_MINOR on the header today) and carat/domain/themes.rb (GROUPS); docs/design.md (the reading view's table rule); test/domain_markdown_text.rb, test/domain_theme.rb
- Accepted when: test/domain_markdown_text.rb rows written first that fail before the fix, from the three samples below at widths 60, 80, and 100 (measure min(72, W - 4), margin max(2, floor((W - 72)/2)), figure W - 4: 56 from 2 at 60, 72 from 4 at 80, 72 from 14 at 100): the short table is drawn at the margin, columns 4, 17, and 17 cells (44 cells: the council's text says 39, its own fit and drawing give 44) at every width; the reference table is records at 60 and, at 80 and 100, a table at col 4 and col 14, columns 20, 11, and 35, with one blank row between body rows (87 rows from header to last body row at 80); the endpoints table is records at all three widths, at the measure from the margin; `db.statement_timeout` is drawn whole at every width; the 30-row error-codes table (no row wraps) has 5 blank rows, one after every fifth body row and none after the last (37 rows from the table's header to its last body row at 80, 32 without them); the header draws in MARKUP_TABLE_HEAD (DIM, bold only at 16 colours) and the rule `─` in FAINT, exactly as wide as the table; the ascii set draws the same rows with `-` for `─` and nothing else changed; one blank row before and after every table; the rows of the drawings below match cell for cell from each table's header row to its last body row (the headings and lead lines are context); `make test-one T=test/domain_markdown_text.rb` passes
- Entry: the refinement council's section 4, the pick adaptive-ruler (all three judges and the terminal specialist agree, 9 of 10); the ruler itself is task 9:
  What is drawn. Header: MARKUP_TABLE_HEAD, a new highlight id: DIM, NONE, 0, BOLD (bold only at 16 colours, where the header and the rule are both index 8); under NO_COLOR carat draws no spans (frame_presenter.rb:603), so there the `-` rule marks the header and the label column marks a record. One rule under the header: `─` FAINT (3.54 / 3.75:1 dark, 3.53 / 3.95 light), exactly as wide as the table; `-` in the ascii set. Cells: FG; code spans RAW_FG on RAISE. Columns 3 cells apart, aligned as the separator row says. No other line, no `│`, `|`, `+` or box corner (each already has a meaning: split and indent block, selected-row bar, git added, float frame).
  Fit (replaces task 9's `room < CELL_MIN * cols` test). A column whose body cells hold no space and are at most WORD_MAX = 24 cells is fixed: width = max(widest body cell, longest header word, 2), never wrapped (the header may wrap at its spaces). Every other column is flexible. For w in [measure, figure] (measure = min(72, W-4) from margin max(2, floor((W-72)/2)); figure = W-4): room = w - 3·(cols-1); skip w when room - Σfixed < 2·flex; otherwise the flexible columns get column_widths(flex naturals, room - Σfixed). Accept w when every flexible column that wraps has at least WRAP_MIN = 20 cells. A table no wider than the measure starts at the margin, on the prose's left edge; one that needs the figure width is centred at (W - width)/2, at least col 2. When neither width is accepted: records at the measure, from the margin. Label = the widest header, capped at measure - 4, padded by 2; value width = measure - label - 2; one blank row between records. Results at 80: the 30-row reference table 72 cells at col 4 (key 20, default 11, description 35); the 8-column endpoints table as records at col 4. `db.statement_timeout` stays whole at every width, which task 6 (search finds the drawn text) needs.
  Rhythm. When some body row is taller than one line: one blank row between body rows. Otherwise, with more than 10 body rows: one blank row after every fifth body row, never after the last. One blank row before and after every table. A blank row inside a table takes the next row's source line (task 1's map, whose rows assert it) and never takes the cursor-line tint. Cost: a table whose rows wrap is 50% taller (87 rows against 58 at 80); a table whose rows never wrap gains only its fives (37 rows against 32 for 30 rows).
  The faults of task 9 as delivered that this fixes, the reading specialist's words: "Records almost never happen. The fallback triggers only when `room < CELL_MIN * cols` (2 cells a column; markdown_text.rb:595). The 8-column endpoints table is drawn as a squeezed table at every width. At 80 that means columns of 7 cells, rows up to 11 lines tall, and words broken mid-word." "Identifiers are cut. cell_lines breaks a word with no space at any character, so `db.statement_timeo|ut`. This also breaks reading-nav task 6, since `/db.statement_timeout` cannot match a drawn row that is cut in two." "Tables jut out of the page. A table that wraps at the measure grows to W - 4 and is centred: at 100 it spans cols 2 to 97 while prose sits at 14 to 85." "Records wrap at the figure width. Values wrap at the figure (96 at 100), but a record is prose." "The header vanishes without colour. It is MARKUP_MINOR (DIM, NONE, 0, 0), plain at 16 colours and NO_COLOR, so only the rule tells it from the body." The user's "dim on table lines", answered: "the one dim line worth drawing is the header rule. Between rows that wrap, a blank row does the same job at the same height with no ink, and it holds at 16 colours (where every faint tone becomes index 8, 2.75 to 6.58:1 on the terminals' own palettes), under NO_COLOR (where any line becomes a full-strength `-----`) and in light at 24-bit (where GUIDE is 1.23:1, gone on a glossy panel)." Rejected, with scores: full grid 3, faint grid 3, box (main) 3, faint box 4, faint rows 4, bands 4, frameless as delivered 4, faint cols 5, faint-rows-wrap 6, hairline-wrap 6, adaptive-wide 7, frameless-fit 7; runner-up turnover-ruler 8. docs/design.md's reading-view rule records the table drawing and its rhythm in this task.
  The three samples, as Markdown source (drawn as one page, an H2 and a lead line before each):

```markdown
## Status codes

The client retries only the codes marked below.

| Code | Meaning | Retry |
|---:|---|---|
| 200 | OK | no |
| 404 | Not found | no |
| 429 | Too many requests | after `Retry-After` |
| 503 | Unavailable | with backoff |

## Configuration reference

Every key can also be set from the environment as CARAT_ plus the key in capitals.

| Key | Default | Description |
|---|---|---|
| `server.host` | `0.0.0.0` | Address the HTTP listener binds to. |
| `server.port` | `8080` | Port of the HTTP listener. |
| `server.read_timeout` | `30s` | Longest time to read a whole request, body included, before the connection is closed. |
| `server.write_timeout` | `30s` | Longest time to write a response. |
| `server.idle_timeout` | `120s` | How long a keep-alive connection may stay idle. |
| `server.max_body` | `10MB` | Requests with a larger body are refused with 413 before the handler runs. |
| `db.url` | none | Connection string of the primary database. Required. |
| `db.pool_size` | `10` | Open connections kept per process. |
| `db.pool_timeout` | `5s` | How long a request waits for a free connection before it fails with 503. |
| `db.statement_timeout` | `15s` | Sent to the database on every new connection; queries running longer are cancelled by the server. |
| `db.replica_url` | none | Read-only replica. When set, queries marked read-only go there. |
| `cache.backend` | `memory` | One of memory, redis or none. |
| `cache.ttl` | `300s` | Default lifetime of a cached entry. |
| `cache.max_entries` | `50000` | Memory backend only: the oldest entries are dropped past this count. |
| `queue.workers` | `4` | Worker threads per process. |
| `queue.retry_limit` | `5` | Attempts before a job moves to the dead queue. |
| `queue.backoff` | `exponential` | exponential or fixed; exponential doubles the wait after each failure, up to 10 minutes. |
| `log.level` | `info` | debug, info, warn or error. |
| `log.format` | `json` | json for collectors, text for a terminal. |
| `log.sample_rate` | `1.0` | Share of debug lines kept, from 0 to 1. |
| `auth.issuer` | none | Expected iss claim of incoming tokens. |
| `auth.audience` | none | Expected aud claim. |
| `auth.leeway` | `60s` | Clock skew allowed when checking exp and nbf. |
| `auth.jwks_refresh` | `1h` | How often the signing keys are fetched again. |
| `metrics.enabled` | `true` | Serve counters on the metrics port. |
| `metrics.port` | `9090` | Port of the metrics listener, never exposed outside the cluster. |
| `tracing.sample` | `0.05` | Share of requests traced end to end. |
| `shutdown.grace` | `20s` | Time given to in-flight requests after SIGTERM before the process exits. |
| `feature.flags` | `[]` | Names of features turned on for this deployment. |
| `tz` | `UTC` | Time zone of log timestamps. |

## Endpoints

Rate limits are per token and per minute.

| Method | Path | Auth | Scope | Rate limit | Timeout | Idempotent | Notes |
|---|---|---|---|---:|---:|---|---|
| GET | `/v1/projects` | token | projects:read | 600 | 5s | yes | Paged, 50 a page; follow the next cursor. |
| POST | `/v1/projects` | token | projects:write | 60 | 10s | with key | Send an Idempotency-Key header to retry safely. |
| DELETE | `/v1/projects/{id}` | session | projects:admin | 10 | 30s | yes | Soft delete; restorable for 30 days. |
| GET | `/v1/projects/{id}/builds` | token | builds:read | 600 | 5s | yes | Newest first. |
| POST | `/v1/projects/{id}/builds` | token | builds:write | 30 | 60s | no | Starts a build and answers 202 with its id. |
```

  The 30-row table whose rows never wrap, for the fives:

```markdown
## Error codes

Every error body carries one of these codes.

| Code | Name | HTTP | Retry |
|---:|---|---:|---|
| 1001 | `bad_request` | 400 | no |
| 1002 | `unauthorized` | 401 | no |
| 1003 | `forbidden` | 403 | no |
| 1004 | `not_found` | 404 | no |
| 1005 | `conflict` | 409 | no |
| 1006 | `gone` | 410 | no |
| 1007 | `too_large` | 413 | no |
| 1008 | `unsupported` | 415 | no |
| 1009 | `unprocessable` | 422 | no |
| 1010 | `locked` | 423 | no |
| 1011 | `rate_limited` | 429 | yes |
| 1012 | `timeout` | 504 | yes |
| 1013 | `unavailable` | 503 | yes |
| 1014 | `bad_gateway` | 502 | yes |
| 1015 | `internal` | 500 | no |
| 1016 | `quota_exceeded` | 429 | yes |
| 1017 | `token_expired` | 401 | no |
| 1018 | `token_revoked` | 401 | no |
| 1019 | `scope_missing` | 403 | no |
| 1020 | `project_frozen` | 423 | no |
| 1021 | `build_failed` | 422 | no |
| 1022 | `build_cancelled` | 409 | no |
| 1023 | `artifact_missing` | 404 | no |
| 1024 | `checksum_mismatch` | 422 | no |
| 1025 | `region_closed` | 503 | yes |
| 1026 | `maintenance` | 503 | yes |
| 1027 | `read_only` | 503 | yes |
| 1028 | `replica_lag` | 503 | yes |
| 1029 | `schema_outdated` | 409 | no |
| 1030 | `shutdown` | 503 | yes |
```

  The drawing at 80 (unicode set, no cursor; the ascii set is identical with `-` for `─`):

```text
    Status codes

    The client retries only the codes marked below.

    Code   Meaning             Retry
    ────────────────────────────────────────────
     200   OK                  no
     404   Not found           no
     429   Too many requests   after Retry-After
     503   Unavailable         with backoff


    Configuration reference

    Every key can also be set from the environment as CARAT_ plus the key in
    capitals.

    Key                    Default       Description
    ────────────────────────────────────────────────────────────────────────
    server.host            0.0.0.0       Address the HTTP listener binds to.

    server.port            8080          Port of the HTTP listener.

    server.read_timeout    30s           Longest time to read a whole
                                         request, body included, before the
                                         connection is closed.

    server.write_timeout   30s           Longest time to write a response.

    server.idle_timeout    120s          How long a keep-alive connection
                                         may stay idle.

    server.max_body        10MB          Requests with a larger body are
                                         refused with 413 before the
                                         handler runs.

    db.url                 none          Connection string of the primary
                                         database. Required.

    db.pool_size           10            Open connections kept per process.

    db.pool_timeout        5s            How long a request waits for a
                                         free connection before it fails
                                         with 503.

    db.statement_timeout   15s           Sent to the database on every new
                                         connection; queries running longer
                                         are cancelled by the server.

    db.replica_url         none          Read-only replica. When set,
                                         queries marked read-only go there.

    cache.backend          memory        One of memory, redis or none.

    cache.ttl              300s          Default lifetime of a cached entry.

    cache.max_entries      50000         Memory backend only: the oldest
                                         entries are dropped past this
                                         count.

    queue.workers          4             Worker threads per process.

    queue.retry_limit      5             Attempts before a job moves to the
                                         dead queue.

    queue.backoff          exponential   exponential or fixed; exponential
                                         doubles the wait after each
                                         failure, up to 10 minutes.

    log.level              info          debug, info, warn or error.

    log.format             json          json for collectors, text for a
                                         terminal.

    log.sample_rate        1.0           Share of debug lines kept, from 0
                                         to 1.

    auth.issuer            none          Expected iss claim of incoming
                                         tokens.

    auth.audience          none          Expected aud claim.

    auth.leeway            60s           Clock skew allowed when checking
                                         exp and nbf.

    auth.jwks_refresh      1h            How often the signing keys are
                                         fetched again.

    metrics.enabled        true          Serve counters on the metrics port.

    metrics.port           9090          Port of the metrics listener,
                                         never exposed outside the cluster.

    tracing.sample         0.05          Share of requests traced end to
                                         end.

    shutdown.grace         20s           Time given to in-flight requests
                                         after SIGTERM before the process
                                         exits.

    feature.flags          []            Names of features turned on for
                                         this deployment.

    tz                     UTC           Time zone of log timestamps.


    Endpoints

    Rate limits are per token and per minute.

    Method      GET
    Path        /v1/projects
    Auth        token
    Scope       projects:read
    Rate limit  600
    Timeout     5s
    Idempotent  yes
    Notes       Paged, 50 a page; follow the next cursor.

    Method      POST
    Path        /v1/projects
    Auth        token
    Scope       projects:write
    Rate limit  60
    Timeout     10s
    Idempotent  with key
    Notes       Send an Idempotency-Key header to retry safely.

    Method      DELETE
    Path        /v1/projects/{id}
    Auth        session
    Scope       projects:admin
    Rate limit  10
    Timeout     30s
    Idempotent  yes
    Notes       Soft delete; restorable for 30 days.

    Method      GET
    Path        /v1/projects/{id}/builds
    Auth        token
    Scope       builds:read
    Rate limit  600
    Timeout     5s
    Idempotent  yes
    Notes       Newest first.

    Method      POST
    Path        /v1/projects/{id}/builds
    Auth        token
    Scope       builds:write
    Rate limit  30
    Timeout     60s
    Idempotent  no
    Notes       Starts a build and answers 202 with its id.
```

  At 60, the start (the short table at col 2; the reference table as records, label 11 + 2, values 43 cells):

```text
  Status codes

  The client retries only the codes marked below.

  Code   Meaning             Retry
  ────────────────────────────────────────────
   200   OK                  no
   404   Not found           no
   429   Too many requests   after Retry-After
   503   Unavailable         with backoff


  Configuration reference

  Every key can also be set from the environment as CARAT_
  plus the key in capitals.

  Key          server.host
  Default      0.0.0.0
  Description  Address the HTTP listener binds to.

  Key          server.port
  Default      8080
  Description  Port of the HTTP listener.

  Key          server.read_timeout
  Default      30s
  Description  Longest time to read a whole request, body
               included, before the connection is closed.

  Key          server.write_timeout
  Default      30s
  Description  Longest time to write a response.

  Key          server.idle_timeout
  Default      120s
  Description  How long a keep-alive connection may stay
               idle.

  Key          server.max_body
  Default      10MB
  Description  Requests with a larger body are refused
               with 413 before the handler runs.

  Key          db.url
  Default      none
```

  At 100, the start (the tables at col 14):

```text
              Status codes

              The client retries only the codes marked below.

              Code   Meaning             Retry
              ────────────────────────────────────────────
               200   OK                  no
               404   Not found           no
               429   Too many requests   after Retry-After
               503   Unavailable         with backoff


              Configuration reference

              Every key can also be set from the environment as CARAT_ plus the key in
              capitals.

              Key                    Default       Description
              ────────────────────────────────────────────────────────────────────────
              server.host            0.0.0.0       Address the HTTP listener binds to.

              server.port            8080          Port of the HTTP listener.

              server.read_timeout    30s           Longest time to read a whole
                                                   request, body included, before the
                                                   connection is closed.

              server.write_timeout   30s           Longest time to write a response.

              server.idle_timeout    120s          How long a keep-alive connection
                                                   may stay idle.
```

  The error-codes table at 80:

```text
    Error codes

    Every error body carries one of these codes.

    Code   Name                HTTP   Retry
    ───────────────────────────────────────
    1001   bad_request          400   no
    1002   unauthorized         401   no
    1003   forbidden            403   no
    1004   not_found            404   no
    1005   conflict             409   no

    1006   gone                 410   no
    1007   too_large            413   no
    1008   unsupported          415   no
    1009   unprocessable        422   no
    1010   locked               423   no

    1011   rate_limited         429   yes
    1012   timeout              504   yes
    1013   unavailable          503   yes
    1014   bad_gateway          502   yes
    1015   internal             500   no

    1016   quota_exceeded       429   yes
    1017   token_expired        401   no
    1018   token_revoked        401   no
    1019   scope_missing        403   no
    1020   project_frozen       423   no

    1021   build_failed         422   no
    1022   build_cancelled      409   no
    1023   artifact_missing     404   no
    1024   checksum_mismatch    422   no
    1025   region_closed        503   yes

    1026   maintenance          503   yes
    1027   read_only            503   yes
    1028   replica_lag          503   yes
    1029   schema_outdated      409   no
    1030   shutdown             503   yes
```

## Task 8: Reading blocks: bold headings, callouts in text, one band, one right edge, one rhythm, ordered lists

- Source: the user's decisions of 2026-12-05 (headings H1 to H3 bold in the reading view, set apart by space, overturning the reading council's bold-free headings: "approve the first 3 please"); the refinement council's reading fixes R1, R5, R3, R2, R10, and its alignment entry N10, placed as reading-nav's head task `reading-blocks` (no backlog entry or queue line holds it)
- Heading: `reading-blocks`
- Where: carat/domain/themes.rb (GROUPS: MARKUP_HEADING, MARKUP_TITLE, MARKUP_MINOR, MARKUP_QUOTE); carat/domain/markdown_text.rb (reading-look's tasks 5, 7, 8, and 10: the heading ladder, the lists, the quote span over callout rows at markdown_text.rb:1042 and :1130 in the reading-look worktree when the council read it, the code band from 2 to W - 3); docs/design.md (the reading view's heading rule); test/domain_markdown_text.rb, test/domain_theme.rb
- Accepted when: test/domain_markdown_text.rb and test/domain_theme.rb rows written first that fail before the fix, at widths 60, 80, 100, and 160: later H1, H2, and H3 draw `MARKUP_HEADING, FG, NONE, BOLD, BOLD`, the title (MARKUP_TITLE) FG bold, H4 to H6 MARKUP_MINOR (DIM regular), no BLUE and no per-level heading id (R1); a callout's rows take no MARKUP_QUOTE span: the body FG regular at 3 cells in, the kind word DIM (MARKUP_MINOR), and `▲` in YELLOW then a space before Warning and Caution (`!` in ascii), plain quotes staying DIM italic (R5); the code band runs from max(2, margin - 2) to min(W - 3, margin + max(measure, widest code row) + 1) with the code at the margin: cols 2-77 at 80 (as delivered), 12-87 at 100, 2-57 at 60, and 12-97 at 100 for a 90-cell code row (R3); no drawn character of prose, a list, a quote, a callout, or a record sits past margin + measure - 1, col 75 at 80 and col 85 at 100 (R2); blank rows follow one rule: 2 before H1 and H2, 1 before H3 and before every other block, 0 after H3, 1 after the title, H1, and H2, 1 before and after a table or a band, no padding rows inside a band, runs collapsing to at most 2 (R10); an ordered list's text column is margin + digits(largest number) + 2 with the numbers right-aligned before their dot, so a list of 12 has one text column, bullets staying at margin + 3 (N10); docs/design.md says heading bold is content emphasis, as strong text is, overturning the bold-free headings; `make test-one T=test/domain_markdown_text.rb` passes
- Entry: the user's decision: "Headings H1 to H3 in FG bold in the reading view, set apart by space (2 rows above H1 and H2, 1 above H3); this overturns the reading council's bold-free headings, and docs/design.md is updated to say so." The refinement council's reading fixes, whole: "R1: Later H1 to H3: `MARKUP_HEADING, FG, NONE, BOLD, BOLD`; title FG bold; H4 to H6 MARKUP_MINOR; space ladder: title 1 below, H1/H2 2 above 1 below, H3 1 above 0 below; design.md: heading bold is content emphasis. Glass warm round 2 never adds MARKUP_HEADING_2/_3 or a BLUE h1." Its reason: "GROUPS has `MARKUP_HEADING, FG, NONE, 0, BOLD`: no bold at 24-bit or 256. Later H1, H2 and H3 are drawn exactly like body text and differ only by blank rows. A real document has blank rows around every table, code band and list, so a heading is invisible when you scroll with ^d." "R5: Callout rows take no MARKUP_QUOTE span: body FG regular at 3 cells in, kind word DIM, `▲` YELLOW before Warning and Caution (`!` in ascii); plain quotes stay DIM italic." Its reason: "The quote span (markdown_text.rb:1042, :1130) covers callout rows. A Warning's or Important's text is drawn DIM italic: the content the author most wants read is drawn quietest." Plain quotes: 6.49:1 dark, 5.52 light. "R3: Code band from max(2, margin-2) to min(W-3, margin + max(measure, widest code row) + 1), code at the margin: 80 cols 2-77 (unchanged), 100 cols 12-87." Its reason: "The band always spans cols 2 to W - 3. At 100 that is a 96-cell slab with the code at col 14 and 12 empty band cells to its left; at 160, 156 cells of fill." "R2: One right edge: no drawn character of prose, list, quote, callout or record past margin + measure - 1 (col 75 at 80, col 85 at 100)." "R10: One rhythm: 2 blank rows before H1/H2, 1 before H3 and every other block, 0 after H3, 1 after title, H1, H2; 1 before and after a table or band; runs collapse to 2." The reading specialist's R10: "Blank rows: 2 before H1/H2, 1 before H3 and before every other block, 0 after H3, 1 after the title, H1 and H2. A table or band: 1 blank row before and after. Code bands: no padding rows. Blank runs collapse to at most 2 (task 5 keeps the 2 above a heading). Inside a table: section 7's rhythm only." (task 7 here). N10, whole: "markdown 120x36, rows 13-14. Issue: Ordered lists: "1." with text at +3, the same as bullets; a list that reaches 10 puts its text at +4 for those rows only, so a list of 12 has two text columns. Should: One text column per list; numbers right-aligned. Fix: A list's text column = margin + digits(largest number) + 2, numbers right-aligned before their dot; bullets stay at margin + 3. A follow-up row for reading-nav, not a change to reading-look." The band's ground (BAND, no cursor-line tint inside it) is Glass warm round 2's palette sprint (docs/sprints/sprint.20261205T113100Z.md), which this task triages against when it starts.

## Task 1: A row-to-source map keeps the place both ways

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 12; docs/backlog/carat/use_cases/docs/toggle_reading.rb.md, "ToggleReading's call takes a Command it never reads"
- Heading: `reading-position`; ToggleReading's call takes a Command it never reads
- Where: carat/use_cases/docs/toggle_reading.rb:39 and :40 (call(state, command), the Command never read), :49 (gather), :57 (the view loaded at row 1), :66 (back, which loads the file with the cursor it had); carat/use_cases/actions/docs_handler.rb:35 (passes the Command); carat/domain/docs_text.rb:13 (DocsText, its per-row lists texts, spans, syntaxes, blocks), :53 (add_row); carat/domain/markdown_text.rb:72 (parse, one source line read per pass), :261 (wrap), :1039 (wrapped); test/use_cases_toggle_reading.rb
- Accepted when: test/use_cases_toggle_reading.rb rows that fail before the fix: DocsText carries the source line of each row through parse and wrap (a flowed paragraph's rows take the line each piece came from, a table's rows their source lines, a record its row's line, a code row its line, a blank row the line after it, an inserted row such as the front matter row or a footnote its own line); toggling from the source with the cursor on line L opens the view with the cursor on the first row drawn from L, or the nearest line before it that draws a row; toggling back puts the source's cursor on the cursor row's source line, its column 0 when the row is not that line's first; the view's scroll keeps the cursor row at the same screen row where it fits; a gathered file cut at READING_RAW_LIMIT maps its last rows to the last line read; ToggleReading's call takes only the state and DocsHandler passes only the state (the backlog entry); `make test-one T=test/use_cases_toggle_reading.rb` passes
- Entry: the reading council's sprint 1 task 12: "Row-to-source map built in wrap; position kept both ways. Large." Its UX: "`<leader>dr` toggles both ways and keeps your place both ways. A row-to-source-line map does the work." The council's first ranked problem: "Every toggle loses your place. The view opens at 1:1, leaving it returns the old source cursor, and the view never reflows on resize." The backlog entry, whole, as docs/backlog/carat/use_cases/docs/toggle_reading.rb.md held it:
  ### ToggleReading's call takes a Command it never reads
  - Location: carat/use_cases/docs/toggle_reading.rb:39
  - Why: a use case's call takes the state and its operation's inputs, but call(state, command) never reads the Command (quality advisory, markdown-reading-a)
  - Fix: make it call(state), as PinHover, and have DocsHandler pass only the state
  - Category: editor
  - Added: 2026-11-16

## Task 9: The row ruler: the cursor line covers the cursor's whole table row

- Source: the user's decisions of 2026-12-05 (adaptive-ruler); the refinement council's section 4, "Row ruler", placed right after task 1, which gives it the row-to-source map (no backlog entry or queue line holds it)
- Heading: `reading-table-ruler`
- Where: carat/adapters/line_painter.rb (the cursor-line layer, one row today); carat/adapters/frame_presenter.rb (the reading window's rows); carat/domain/docs_text.rb:13 (DocsText's per-row lists, task 1's source lines, and the figure runs of reading-look task 9); bench/keys.rb (the reading scenario); test/use_cases_toggle_reading.rb, test/adapters_frame_presenter.rb
- Accepted when: rows written first that fail before the fix: in a reading view the window paints CURSOR_LINE on every non-blank row of the cursor's figure run whose source line equals the cursor row's, so with the cursor on the reference table's body row 10 (`db.statement_timeout`, three rows at 80) all three rows take the tint across the same width as the prose cursor line, and on a record every row of the record does; blank rows inside a table never take the tint; prose rows keep the one-row cursor line; `j` and `k` walk the ruler down and up the table; code spans on those rows keep RAISE; at 16 colours the ruler shrinks to the cursor row alone (CursorLine is an underline there); the check compares integers over the visible rows only, with no allocation per key (make bench-budget: `lh`, `j`, and the reading scenario held); `make test-one T=test/adapters_frame_presenter.rb` passes
- Entry: the refinement council's section 4, whole: "Row ruler: The window paints CURSOR_LINE on every non-blank row of the cursor's figure run whose source line equals the cursor row's (a table row, or a whole record). Prose rows keep the one-row cursor line. The ruler spans the same width as the prose cursor line. Integer comparisons over the visible rows only; no allocation per key. Code spans on those rows keep RAISE. CURSOR_LINE is 1.09 / 1.13:1 dark, 1.08 / 1.16 light, so the block cursor stays the main mark. At 16 colours the ruler shrinks to the cursor row alone (CursorLine is an underline there)." The reading specialist: "The reading view already draws a cursor line. Letting it cover every row of the cursor's table row, or the whole record, gives an on-demand row guide that is not drawn at rest. j/k walk it down the table. Under the recommended rhythm, reading-nav task 1's row-to-source map already ties all rows of one table row to one source line." The placement: "right after task 1, `reading-table-ruler` (the row ruler; at 16 colours the cursor row only)".

## Task 2: The keymap.reading scope, a real edit guard, q, and i, a, o to the source

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 13 (no backlog entry or queue line holds it)
- Heading: `reading-keys`
- Where: carat/domain/keymap.rb:52 (PICK, the keymap.pick scope bound in normal mode of a pick list's buffer) and :64 (pick_from), the model for the reading scope; config/default.caratrc:262 (`<leader>dr`), :264 to :266 (keymap.pick); carat/domain/config.rb:20 (SCOPES), :63 to :76 (PROMPT_MODES, TEXT_MODES, and what a project file may bind); carat/adapters/editor_assembly.rb:493 (pick_keymap built) and :483 (ToggleReading built); carat/use_cases/definitions/show_definition.rb:89 (buffer.keymap = the pick keymap); carat/use_cases/definitions/visit_target.rb:109 and carat/use_cases/files/save_file.rb:39 (readonly, which only refuses a write); carat/use_cases/operate.rb, insert_text.rb, put_register.rb, and the other editing use cases the guard sits in front of; docs/actions.md; test/use_cases_toggle_reading.rb, test/editor_leader.rb, test/domain_options_config.rb
- Accepted when: rows that fail before the fix, table-driven per key as the queue's header asks: keymap.reading lines bind in normal mode of a reading view's buffer and in no editor mode, as keymap.pick does, with defaults in config/default.caratrc and a docs row each; `q` leaves the view as `<leader>dr` does (the place kept, task 1); `i`, `a`, and `o` leave the view and open the source at the cursor row's mapped line in insert mode (`o` on a new line below it); every edit key (`x`, `d`, `c`, `s`, `r`, `p`, `P`, `J`, `u`, `<C-r>`, `.`, `>`, `<`, `~`, the visual edits, and an insert-mode entry other than `i`, `a`, `o`) leaves the view's text unchanged and shows one dim message, `reading view · ␣dr to edit` (the leader key as the key hints show it), the guard holding in the editing path itself rather than in key bindings, so a plugin edit request or an ex command (`:s`, `:d`, `:normal`) on the view is refused the same way; `j`, `k`, `<C-d>`, `<C-u>`, `gg`, and `G` move as everywhere else; a project file binds keymap.reading lines under the same rules as the prompt modes; `make test-one T=test/use_cases_toggle_reading.rb` and `make test-one T=test/domain_options_config.rb` pass
- Entry: the reading council's sprint 1 task 13: "The `keymap.reading` scope, a real edit guard, `q`, and `i`/`a`/`o` to the source. Medium." Its UX: "`q` leaves the view. The view is read-only. An edit key shows one dim line: "reading view · ␣dr to edit". `i`, `a` and `o` leave the view and open the source at the mapped line in insert mode. `j`, `k`, `<C-d>`, `<C-u>`, `gg` and `G` work as everywhere else."

## Task 3: The view rebuilds on :w and on resize through the async port, anchored on the cursor's line

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 14 and the user's async request ("Remember the async") (no backlog entry or queue line holds it)
- Heading: `reading-rebuild`
- Where: carat/adapters/editor_assembly.rb:660 to :662 (render, the size put into the state each frame), :306 (tasks, the async port), :483 (ToggleReading built); carat/use_cases/files/save_file.rb:37 (call, the write of the source); carat/use_cases/docs/toggle_reading.rb:40; carat/ports/async_port.rb:20 (submit), :29 (cancel), :44 (pass), :74 (sleep), :84 (tick), :91 (take_applied), :99 (overrun); carat/domain/async_task.rb:121; carat/drivers/fiber_runner.rb:19 (OVERRUN_SECONDS, 0.05), :212 (tick), :290 (key_waiting?), :299 (step, a task not yet started held while a key waits); carat/doubles/manual_async.rb:42 (submit), :53 (cancel), :142 (overrun, always 0.0); bench/keys.rb (a reading scenario); test/use_cases_toggle_reading.rb, a new test/use_cases_reading_rebuild.rb
- Accepted when: rows that fail before the fix: a :w of a Markdown file whose reading view is shown (in another window, or the file written from the view's source split) rebuilds the view; a change of the window's width rebuilds it after a debounce (READING_RESIZE_SECONDS, about 0.15, waited in a task at the port's sleep), a second resize within the debounce cancelling the first task through the port so only one rebuild runs (the port's running list holding one reading task); each rebuild keeps the cursor on the row drawn from the source line it was on (task 1's map), the screen row of the cursor kept where it fits; nothing rebuilds per keystroke, an edit of the source rebuilding nothing until :w; a rebuild whose text is over REBUILD_INLINE_BYTES (set from the bench at no more than one frame of work) runs as a reading task that formats in slices with the port's pass between them, the old rows shown until apply swaps them on the editor thread, anchored on the cursor's line; leaving the view (`q`, `<leader>dr`, `:bd`, a buffer switch) cancels the live rebuild task and its result is never applied; the async rows on the real FiberRunner (ManualAsync cannot stop a run partway): a key handled between two slices of one rebuild, a cancel on leave, and the port's overrun at 0.0 for a rebuild of a READING_RAW_LIMIT file; bench/keys.rb's reading scenario holds the frame budget with a rebuild in flight; `make test-one T=test/use_cases_reading_rebuild.rb` and `make test-one T=test/use_cases_toggle_reading.rb` pass, and `make bench` reports overrun 0.0
- Entry: the reading council's sprint 1 task 14: "Rebuild on `:w` and on resize, anchored on the cursor's line. Medium." Its UX: "Rebuild: on toggle, on `:w` of the source, and on resize (debounced), with the cursor's source line kept each time. Never per keystroke." Its rule: "Measure: 72 columns, centred, left margin max(2, (W−72)/2). It re-wraps on resize." Dropped by the council: "A per-keystroke live rebuild, and the split preview. The first is useless in the same window. The second belongs to the later markdown-preview item." The user's request: "Sprint 2: the debounced rebuild on resize and the rebuild on :w are scheduled through the same port (tick and cancel), a newer rebuild cancelling an older one, and a rebuild of a large file that exceeds a frame runs as a task the way sprint 3's does, so typing and scrolling never wait on it."

## Task 4: Heading jumps and the gO outline

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 15 (no backlog entry or queue line holds it)
- Heading: `reading-outline`
- Where: carat/use_cases/definitions/show_definition.rb:80 to :90 (the pick list: rows in a scratch buffer with the pick keymap, opened as a float), carat/use_cases/definitions/choose_definition.rb (`<CR>` on a pick row); carat/domain/keymap.rb:52 (PICK); config/default.caratrc:266; carat/domain/docs_text.rb:13 (the rows' spans, where sprint 1's heading ids mark the headings); carat/use_cases/arrange_view.rb (where a jump leaves the window's top); carat/adapters/winbar.rb:33 (paint, the reading winbar's section); test/use_cases_toggle_reading.rb, a new test/use_cases_reading_outline.rb
- Accepted when: rows that fail before the fix, table-driven per key: `]]` moves the cursor to the next heading row of level H3 or above and `[[` to the previous one, a count repeating it, at the last or first heading nothing moving and no error; `gO` opens the outline through the existing pick list, one row per heading in order, H1 and H2 at the edge and H3 and below indented in dim, the cursor on the section it was in, and `<CR>` closes it and puts the cursor on that heading's row, `q` or `<Esc>` closing it with the cursor kept; each key bound in keymap.reading with a docs row; R7: a `]]` or `[[` jump and a `gO` choice put the heading on the window's third row (top = heading row - 2, clamped at the first row of the text), so the two blank rows above it and the section below it are in view, never where scrolloff leaves it (task 5's `#anchor` follow lands the same way); the winbar's section (reading-look task 12, `file › section`) shows the title before the first heading, and a section longer than its room is cut from the left with a dim `…`, as the winbar cuts paths; `make test-one T=test/use_cases_reading_outline.rb` passes
- Entry: the reading council's sprint 1 task 15: "`]]`, `[[` and the `gO` outline. Medium." Its UX: "`]]` and `[[` jump to the next and previous heading (H3 and above). `gO` opens the outline through the existing pick list. H3 and below are indented in dim, and `<CR>` jumps." Dropped by the council: "An outline sidebar, sticky headers, word counts, line numbers, encoding and column. `gO` and the winbar section cover them." The council's ranked problem: "There is no way to find a section or follow a link: no heading jumps, no outline, and link targets are thrown away." The refinement council's R7, added by the user's decisions of 2026-12-05 ("task 4 gains R7 (jumps land the heading on the window's third row)"), whole: "`]]`, `[[`, `gO` and `#anchor` jumps put the heading on the window's third row (top = heading row - 2); the winbar shows the title before the first heading and cuts a long section from the left with a dim `…`". The reading specialist: "Missing. Where a jump lands. `]]`, `[[`, `gO` and the link jumps to `#anchor` should put the heading on the window's third row (top = heading row - 2), so the two blank rows above it and the whole section below are in view. Today it lands wherever scrolloff leaves it, often on the last row." "Missing. In the winbar, before the first heading, the title stands as the section. A heading longer than the room is cut from the left with a dim `…`, as the winbar does for paths." Not recommended: "A scroll thumb in the right margin (4/10): NN% and the section already answer 'where am I', and a thumb is one more moving mark. A word or time count: noise."

## Task 5: Links: step, follow, come back, see the target, and footnote jumps

- Source: the user's request of 2026-12-04, the reading council's sprint 1 task 16 (no backlog entry or queue line holds it)
- Heading: `reading-links`
- Where: carat/domain/markdown_text.rb:883 to :903 (a link's target skipped, `i = found.to_i + 1`, so it is thrown away); carat/domain/docs_text.rb:13 (where the targets join the rows); carat/domain/jump_list.rb:37 (push) and :58 (step), carat/use_cases/definitions/walk_jumps.rb (`<C-o>`); carat/use_cases/files/open_file.rb and carat/use_cases/files/resolve_inside.rb:24 (a path resolved inside a root); carat/domain/control_text.rb (untrusted text cleaned); carat/adapters/status_bar.rb:160 (collect); a new test/use_cases_reading_links.rb
- Accepted when: rows that fail before the fix, table-driven per key: DocsText keeps each link's target and its row and columns; `]l` and `[l` move the cursor to the next and previous link; with the cursor on a link the status bar shows its target in dim, cleaned as untrusted text (escapes and controls dropped, bidirectional controls shown as markers) and cut with `…`; `<CR>` or `gd` follows it: a relative `.md` target opens in its own reading view, a `#anchor` (in the same file or after a `.md` target) puts the cursor on the heading whose GitHub-style slug matches, the heading landing on the window's third row by task 4's R7 rule, any other relative file opens as source, a target resolved against the Markdown file's directory and outside the project root (resolve_inside's rule) is shown and not opened, a target with a scheme (letters then `:` before any `/`) is external and only shown in the status bar, never opened, and a missing file shows a dim `No such file: …` naming the cleaned target; each follow pushes the jump list so `<C-o>` comes back to the link's row in the view it left; `gd` on a footnote's `¹` puts the cursor on its note at the end, and `<C-o>` comes back; each key bound in keymap.reading with a docs row; `make test-one T=test/use_cases_reading_links.rb` passes
- Entry: the reading council's sprint 1 task 16: "Links: `]l`, `[l`, `<CR>`/`gd`, `<C-o>`, the target in the status bar, footnote jumps. Large." Its UX: "`]l` and `[l` step between links. `<CR>` or `gd` follows a link. A relative .md opens in its own reading view, `#anchor` goes to its heading, and other files open as source. `<C-o>` comes back. External targets are shown in the status bar, never opened. A missing file shows a dim "No such file: …". `gd` on `¹` jumps to its note." Its rule: "Link: fg with a plain underline. With the cursor on it, the target shows in dim in the status bar. The target never shows inline." Dropped by the council: "Inline link targets, opening URLs, and `gx`. They are noise and a security surface." The root check and the cleaning of the shown target are the planner's reading of that security surface: a link target is untrusted file text.

## Task 6: Search finds the drawn text

- Source: the user's request of 2026-12-04, the reading council's UX (its section on keys: "/, ?, n and N search the drawn text, not the markup") (no backlog entry or queue line holds it)
- Heading: `reading-search`
- Where: carat/use_cases/search/open_search_prompt.rb, find_match.rb, jump_to_match.rb, and preview_search.rb (search over the window's buffer lines); carat/use_cases/docs/toggle_reading.rb:51 to :56 (the view's lines are the drawn rows); a new test/use_cases_reading_search.rb
- Accepted when: rows that fail before the fix or that pin the behavior: in a reading view `/` and `?` search the drawn rows, so a word inside `**strong**` or a link's text matches at its drawn column, the markup (`**`, `](`, a link's target, a fence line) never matches, and a word in a table cell, a record, a list item, or a callout matches where it is drawn; `n` and `N` step through the matches with the count shown at the right of the command line, wrapping as everywhere; a match on a wrapped row's `↪` or a margin is never reported; the matches keep sprint 1's tones under the search tint; a rebuild (task 3) keeps the last search so `n` goes on from the cursor; `make test-one T=test/use_cases_reading_search.rb` passes
- Entry: the user's request: "plus search of the drawn text with /, ?, n, N as section 4 says." The reading council's UX: "`/`, `?`, `n` and `N` search the drawn text, not the markup."
