require_relative "../carat/domain/markdown_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The rhythm of a table of the reading view (markdown-reading,
# requirement "The reading view breathes a table by rows"): one blank row
# before and after it, a blank row between body rows that wrap, one after
# every fifth row of a long body that never wraps. The three sample
# pages of the sprint are held cell for cell, with the sample drawings
# copied from it.
module DomainReadingTableRhythmTest
  D = Carat::Domain

  # The three samples of the sprint and the drawings it gives of them, but
  # for one word of a lead line, CARAT where the sprint says CARAT_: a lone
  # closing underscore is read as emphasis and dropped, a fault of inline
  # that is no part of the tables, whose rows are all that is held cell
  # for cell.
  SAMPLES = [
    "## Status codes",
    "",
    "The client retries only the codes marked below.",
    "",
    "| Code | Meaning | Retry |",
    "|---:|---|---|",
    "| 200 | OK | no |",
    "| 404 | Not found | no |",
    "| 429 | Too many requests | after `Retry-After` |",
    "| 503 | Unavailable | with backoff |",
    "",
    "## Configuration reference",
    "",
    "Every key can also be set from the environment as CARAT plus the key in capitals.",
    "",
    "| Key | Default | Description |",
    "|---|---|---|",
    "| `server.host` | `0.0.0.0` | Address the HTTP listener binds to. |",
    "| `server.port` | `8080` | Port of the HTTP listener. |",
    "| `server.read_timeout` | `30s` | Longest time to read a whole request, body included, before the connection is closed. |",
    "| `server.write_timeout` | `30s` | Longest time to write a response. |",
    "| `server.idle_timeout` | `120s` | How long a keep-alive connection may stay idle. |",
    "| `server.max_body` | `10MB` | Requests with a larger body are refused with 413 before the handler runs. |",
    "| `db.url` | none | Connection string of the primary database. Required. |",
    "| `db.pool_size` | `10` | Open connections kept per process. |",
    "| `db.pool_timeout` | `5s` | How long a request waits for a free connection before it fails with 503. |",
    "| `db.statement_timeout` | `15s` | Sent to the database on every new connection; queries running longer are cancelled by the server. |",
    "| `db.replica_url` | none | Read-only replica. When set, queries marked read-only go there. |",
    "| `cache.backend` | `memory` | One of memory, redis or none. |",
    "| `cache.ttl` | `300s` | Default lifetime of a cached entry. |",
    "| `cache.max_entries` | `50000` | Memory backend only: the oldest entries are dropped past this count. |",
    "| `queue.workers` | `4` | Worker threads per process. |",
    "| `queue.retry_limit` | `5` | Attempts before a job moves to the dead queue. |",
    "| `queue.backoff` | `exponential` | exponential or fixed; exponential doubles the wait after each failure, up to 10 minutes. |",
    "| `log.level` | `info` | debug, info, warn or error. |",
    "| `log.format` | `json` | json for collectors, text for a terminal. |",
    "| `log.sample_rate` | `1.0` | Share of debug lines kept, from 0 to 1. |",
    "| `auth.issuer` | none | Expected iss claim of incoming tokens. |",
    "| `auth.audience` | none | Expected aud claim. |",
    "| `auth.leeway` | `60s` | Clock skew allowed when checking exp and nbf. |",
    "| `auth.jwks_refresh` | `1h` | How often the signing keys are fetched again. |",
    "| `metrics.enabled` | `true` | Serve counters on the metrics port. |",
    "| `metrics.port` | `9090` | Port of the metrics listener, never exposed outside the cluster. |",
    "| `tracing.sample` | `0.05` | Share of requests traced end to end. |",
    "| `shutdown.grace` | `20s` | Time given to in-flight requests after SIGTERM before the process exits. |",
    "| `feature.flags` | `[]` | Names of features turned on for this deployment. |",
    "| `tz` | `UTC` | Time zone of log timestamps. |",
    "",
    "## Endpoints",
    "",
    "Rate limits are per token and per minute.",
    "",
    "| Method | Path | Auth | Scope | Rate limit | Timeout | Idempotent | Notes |",
    "|---|---|---|---|---:|---:|---|---|",
    "| GET | `/v1/projects` | token | projects:read | 600 | 5s | yes | Paged, 50 a page; follow the next cursor. |",
    "| POST | `/v1/projects` | token | projects:write | 60 | 10s | with key | Send an Idempotency-Key header to retry safely. |",
    "| DELETE | `/v1/projects/{id}` | session | projects:admin | 10 | 30s | yes | Soft delete; restorable for 30 days. |",
    "| GET | `/v1/projects/{id}/builds` | token | builds:read | 600 | 5s | yes | Newest first. |",
    "| POST | `/v1/projects/{id}/builds` | token | builds:write | 30 | 60s | no | Starts a build and answers 202 with its id. |"
  ]
  CODES = [
    "## Error codes",
    "",
    "Every error body carries one of these codes.",
    "",
    "| Code | Name | HTTP | Retry |",
    "|---:|---|---:|---|",
    "| 1001 | `bad_request` | 400 | no |",
    "| 1002 | `unauthorized` | 401 | no |",
    "| 1003 | `forbidden` | 403 | no |",
    "| 1004 | `not_found` | 404 | no |",
    "| 1005 | `conflict` | 409 | no |",
    "| 1006 | `gone` | 410 | no |",
    "| 1007 | `too_large` | 413 | no |",
    "| 1008 | `unsupported` | 415 | no |",
    "| 1009 | `unprocessable` | 422 | no |",
    "| 1010 | `locked` | 423 | no |",
    "| 1011 | `rate_limited` | 429 | yes |",
    "| 1012 | `timeout` | 504 | yes |",
    "| 1013 | `unavailable` | 503 | yes |",
    "| 1014 | `bad_gateway` | 502 | yes |",
    "| 1015 | `internal` | 500 | no |",
    "| 1016 | `quota_exceeded` | 429 | yes |",
    "| 1017 | `token_expired` | 401 | no |",
    "| 1018 | `token_revoked` | 401 | no |",
    "| 1019 | `scope_missing` | 403 | no |",
    "| 1020 | `project_frozen` | 423 | no |",
    "| 1021 | `build_failed` | 422 | no |",
    "| 1022 | `build_cancelled` | 409 | no |",
    "| 1023 | `artifact_missing` | 404 | no |",
    "| 1024 | `checksum_mismatch` | 422 | no |",
    "| 1025 | `region_closed` | 503 | yes |",
    "| 1026 | `maintenance` | 503 | yes |",
    "| 1027 | `read_only` | 503 | yes |",
    "| 1028 | `replica_lag` | 503 | yes |",
    "| 1029 | `schema_outdated` | 409 | no |",
    "| 1030 | `shutdown` | 503 | yes |"
  ]
  DRAW_80 = [
    "    Status codes",
    "",
    "    The client retries only the codes marked below.",
    "",
    "    Code   Meaning             Retry",
    "    ────────────────────────────────────────────",
    "     200   OK                  no",
    "     404   Not found           no",
    "     429   Too many requests   after Retry-After",
    "     503   Unavailable         with backoff",
    "",
    "",
    "    Configuration reference",
    "",
    "    Every key can also be set from the environment as CARAT plus the key in",
    "    capitals.",
    "",
    "    Key                    Default       Description",
    "    ────────────────────────────────────────────────────────────────────────",
    "    server.host            0.0.0.0       Address the HTTP listener binds to.",
    "",
    "    server.port            8080          Port of the HTTP listener.",
    "",
    "    server.read_timeout    30s           Longest time to read a whole",
    "                                         request, body included, before the",
    "                                         connection is closed.",
    "",
    "    server.write_timeout   30s           Longest time to write a response.",
    "",
    "    server.idle_timeout    120s          How long a keep-alive connection",
    "                                         may stay idle.",
    "",
    "    server.max_body        10MB          Requests with a larger body are",
    "                                         refused with 413 before the",
    "                                         handler runs.",
    "",
    "    db.url                 none          Connection string of the primary",
    "                                         database. Required.",
    "",
    "    db.pool_size           10            Open connections kept per process.",
    "",
    "    db.pool_timeout        5s            How long a request waits for a",
    "                                         free connection before it fails",
    "                                         with 503.",
    "",
    "    db.statement_timeout   15s           Sent to the database on every new",
    "                                         connection; queries running longer",
    "                                         are cancelled by the server.",
    "",
    "    db.replica_url         none          Read-only replica. When set,",
    "                                         queries marked read-only go there.",
    "",
    "    cache.backend          memory        One of memory, redis or none.",
    "",
    "    cache.ttl              300s          Default lifetime of a cached entry.",
    "",
    "    cache.max_entries      50000         Memory backend only: the oldest",
    "                                         entries are dropped past this",
    "                                         count.",
    "",
    "    queue.workers          4             Worker threads per process.",
    "",
    "    queue.retry_limit      5             Attempts before a job moves to the",
    "                                         dead queue.",
    "",
    "    queue.backoff          exponential   exponential or fixed; exponential",
    "                                         doubles the wait after each",
    "                                         failure, up to 10 minutes.",
    "",
    "    log.level              info          debug, info, warn or error.",
    "",
    "    log.format             json          json for collectors, text for a",
    "                                         terminal.",
    "",
    "    log.sample_rate        1.0           Share of debug lines kept, from 0",
    "                                         to 1.",
    "",
    "    auth.issuer            none          Expected iss claim of incoming",
    "                                         tokens.",
    "",
    "    auth.audience          none          Expected aud claim.",
    "",
    "    auth.leeway            60s           Clock skew allowed when checking",
    "                                         exp and nbf.",
    "",
    "    auth.jwks_refresh      1h            How often the signing keys are",
    "                                         fetched again.",
    "",
    "    metrics.enabled        true          Serve counters on the metrics port.",
    "",
    "    metrics.port           9090          Port of the metrics listener,",
    "                                         never exposed outside the cluster.",
    "",
    "    tracing.sample         0.05          Share of requests traced end to",
    "                                         end.",
    "",
    "    shutdown.grace         20s           Time given to in-flight requests",
    "                                         after SIGTERM before the process",
    "                                         exits.",
    "",
    "    feature.flags          []            Names of features turned on for",
    "                                         this deployment.",
    "",
    "    tz                     UTC           Time zone of log timestamps.",
    "",
    "",
    "    Endpoints",
    "",
    "    Rate limits are per token and per minute.",
    "",
    "    Method      GET",
    "    Path        /v1/projects",
    "    Auth        token",
    "    Scope       projects:read",
    "    Rate limit  600",
    "    Timeout     5s",
    "    Idempotent  yes",
    "    Notes       Paged, 50 a page; follow the next cursor.",
    "",
    "    Method      POST",
    "    Path        /v1/projects",
    "    Auth        token",
    "    Scope       projects:write",
    "    Rate limit  60",
    "    Timeout     10s",
    "    Idempotent  with key",
    "    Notes       Send an Idempotency-Key header to retry safely.",
    "",
    "    Method      DELETE",
    "    Path        /v1/projects/{id}",
    "    Auth        session",
    "    Scope       projects:admin",
    "    Rate limit  10",
    "    Timeout     30s",
    "    Idempotent  yes",
    "    Notes       Soft delete; restorable for 30 days.",
    "",
    "    Method      GET",
    "    Path        /v1/projects/{id}/builds",
    "    Auth        token",
    "    Scope       builds:read",
    "    Rate limit  600",
    "    Timeout     5s",
    "    Idempotent  yes",
    "    Notes       Newest first.",
    "",
    "    Method      POST",
    "    Path        /v1/projects/{id}/builds",
    "    Auth        token",
    "    Scope       builds:write",
    "    Rate limit  30",
    "    Timeout     60s",
    "    Idempotent  no",
    "    Notes       Starts a build and answers 202 with its id."
  ]
  DRAW_60 = [
    "  Status codes",
    "",
    "  The client retries only the codes marked below.",
    "",
    "  Code   Meaning             Retry",
    "  ────────────────────────────────────────────",
    "   200   OK                  no",
    "   404   Not found           no",
    "   429   Too many requests   after Retry-After",
    "   503   Unavailable         with backoff",
    "",
    "",
    "  Configuration reference",
    "",
    "  Every key can also be set from the environment as CARAT",
    "  plus the key in capitals.",
    "",
    "  Key          server.host",
    "  Default      0.0.0.0",
    "  Description  Address the HTTP listener binds to.",
    "",
    "  Key          server.port",
    "  Default      8080",
    "  Description  Port of the HTTP listener.",
    "",
    "  Key          server.read_timeout",
    "  Default      30s",
    "  Description  Longest time to read a whole request, body",
    "               included, before the connection is closed.",
    "",
    "  Key          server.write_timeout",
    "  Default      30s",
    "  Description  Longest time to write a response.",
    "",
    "  Key          server.idle_timeout",
    "  Default      120s",
    "  Description  How long a keep-alive connection may stay",
    "               idle.",
    "",
    "  Key          server.max_body",
    "  Default      10MB",
    "  Description  Requests with a larger body are refused",
    "               with 413 before the handler runs.",
    "",
    "  Key          db.url",
    "  Default      none"
  ]
  DRAW_100 = [
    "              Status codes",
    "",
    "              The client retries only the codes marked below.",
    "",
    "              Code   Meaning             Retry",
    "              ────────────────────────────────────────────",
    "               200   OK                  no",
    "               404   Not found           no",
    "               429   Too many requests   after Retry-After",
    "               503   Unavailable         with backoff",
    "",
    "",
    "              Configuration reference",
    "",
    "              Every key can also be set from the environment as CARAT plus the key in",
    "              capitals.",
    "",
    "              Key                    Default       Description",
    "              ────────────────────────────────────────────────────────────────────────",
    "              server.host            0.0.0.0       Address the HTTP listener binds to.",
    "",
    "              server.port            8080          Port of the HTTP listener.",
    "",
    "              server.read_timeout    30s           Longest time to read a whole",
    "                                                   request, body included, before the",
    "                                                   connection is closed.",
    "",
    "              server.write_timeout   30s           Longest time to write a response.",
    "",
    "              server.idle_timeout    120s          How long a keep-alive connection",
    "                                                   may stay idle."
  ]
  DRAW_CODES = [
    "    Error codes",
    "",
    "    Every error body carries one of these codes.",
    "",
    "    Code   Name                HTTP   Retry",
    "    ───────────────────────────────────────",
    "    1001   bad_request          400   no",
    "    1002   unauthorized         401   no",
    "    1003   forbidden            403   no",
    "    1004   not_found            404   no",
    "    1005   conflict             409   no",
    "",
    "    1006   gone                 410   no",
    "    1007   too_large            413   no",
    "    1008   unsupported          415   no",
    "    1009   unprocessable        422   no",
    "    1010   locked               423   no",
    "",
    "    1011   rate_limited         429   yes",
    "    1012   timeout              504   yes",
    "    1013   unavailable          503   yes",
    "    1014   bad_gateway          502   yes",
    "    1015   internal             500   no",
    "",
    "    1016   quota_exceeded       429   yes",
    "    1017   token_expired        401   no",
    "    1018   token_revoked        401   no",
    "    1019   scope_missing        403   no",
    "    1020   project_frozen       423   no",
    "",
    "    1021   build_failed         422   no",
    "    1022   build_cancelled      409   no",
    "    1023   artifact_missing     404   no",
    "    1024   checksum_mismatch    422   no",
    "    1025   region_closed        503   yes",
    "",
    "    1026   maintenance          503   yes",
    "    1027   read_only            503   yes",
    "    1028   replica_lag          503   yes",
    "    1029   schema_outdated      409   no",
    "    1030   shutdown             503   yes"
  ]


  # The rows of a text read in an icon set in a reading window of width
  # cells, the surface DocsSurface.reading gives. A typed helper: a table
  # value is untyped, and an untyped argument widens the library method it
  # reaches for every test (docs/spinel-notes.md).
  #: (String, String, Integer) -> Array[String]
  def self.page(text, set, width)
    surface = D::DocsSurface.reading(width.to_i, true)
    raw = D::MarkdownText::READING_RAW_LIMIT
    limit = D::MarkdownText::READING_ROW_LIMIT
    D::MarkdownText.wrap(D::MarkdownText.parse(text.to_s, set.to_s, raw, limit, surface), set.to_s, limit, surface).texts
  end

  # The rows of a text, joined with newlines.
  #: (String, String, Integer) -> String
  def self.drawn(text, set, width)
    page(text, set, width).join("\n")
  end

  # The first count rows of a text, joined with newlines.
  #: (String, Integer, Integer) -> String
  def self.top(text, width, count)
    rows = page(text, "unicode", width)
    out = Array.new(0, "")
    i = 0
    while i < rows.length && i < count.to_i
      out << rows[i]
      i += 1
    end
    out.join("\n")
  end

  # The rows of a text from the one that starts with head (past its
  # spaces) to the one that starts with last, at 80 columns, as a count.
  #: (String, String, String) -> Integer
  def self.span_rows(text, head, last)
    rows = page(text, "unicode", 80)
    from = 0
    from += 1 while from < rows.length && !rows[from].strip.start_with?(head.to_s)
    upto = rows.length - 1
    upto -= 1 while upto > from && !rows[upto].strip.start_with?(last.to_s)
    upto - from + 1
  end

  # How many blank rows stand between the row that starts with head and
  # the row that starts with last, at 80 columns.
  #: (String, String, String) -> Integer
  def self.blank_rows(text, head, last)
    rows = page(text, "unicode", 80)
    from = 0
    from += 1 while from < rows.length && !rows[from].strip.start_with?(head.to_s)
    count = 0
    i = from
    while i < rows.length && !rows[i].strip.start_with?(last.to_s)
      count += 1 if rows[i].empty?
      i += 1
    end
    count
  end

  # A table of n body rows in one single-word column.
  #: (Integer) -> String
  def self.numbered(n)
    out = +"| n |\n|---|"
    i = 1
    while i <= n.to_i
      out << "\n| #{i} |"
      i += 1
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_reading_table_rhythm")

    samples = SAMPLES.join("\n")
    # The page at 80: the three samples, an H2 and a lead line before each,
    # each table's rows matching from its header to its last body row.
    t.assert_equal(DRAW_80.join("\n"), drawn(samples, "unicode", 80), "A table that wraps has a blank row between its rows: the three samples at 80 columns, cell for cell")
    # The same page at 60 and 100, the start: the short table at the
    # margin, the reference table as records at 60 and at col 14 at 100.
    t.assert_equal(DRAW_60.join("\n"), top(samples, 60, DRAW_60.length), "the three samples at 60 columns, the start: the reference table as records")
    t.assert_equal(DRAW_100.join("\n"), top(samples, 100, DRAW_100.length), "the three samples at 100 columns, the start: the tables at column 14")
    # The 30-row table whose rows never wrap: 5 blank rows, 37 rows.
    t.assert_equal(DRAW_CODES.join("\n"), drawn(CODES.join("\n"), "unicode", 80), "A long table that never wraps has a blank row after every fifth row: the error codes at 80 columns, cell for cell")
    codes = CODES.join("\n")
    t.assert_equal([37, 5], [span_rows(codes, "Code", "1030"), blank_rows(codes, "Code", "1030")], "the 30-row table is 37 rows from its header to its last body row, 5 of them blank, 32 without them")
    t.assert_equal([87, 29], [span_rows(samples, "Key", "tz"), blank_rows(samples, "Key", "tz")], "the reference table is 87 rows from its header to its last body row at 80 columns, one blank row between each two body rows")

    # The ascii set draws the same rows with - for the rule and nothing
    # else changed.
    ascii = drawn(samples, "ascii", 80)
    t.assert_equal([DRAW_80.join("\n").gsub("─", "-"), true], [ascii, ascii.bytesize == ascii.length], "the ascii set draws the three samples at 80 columns with - for the rule and nothing else changed")

    # A table with ten body rows has none inside, one with eleven has two.
    ten = page(numbered(10), "unicode", 80)
    eleven = page(numbered(11), "unicode", 80)
    t.assert_equal(12, ten.length, "A table of ten rows has none: its header, its rule, and ten rows")
    t.assert_equal(["    5", "", "    6", "    10", "", "    11"], [eleven[6], eleven[7], eleven[8], eleven[12], eleven[13], eleven[14]], "a table of eleven rows has a blank row after its fifth and its tenth row, none after the last")

    # One blank row before a table and one after it, whatever the source
    # holds between the blocks.
    t.assert_equal("    text\n\n    a\n    ──\n    b\n\n    after", drawn("text\n| a |\n|---|\n| b |\nafter", "unicode", 80), "A table is parted from the text around it by one blank row before and one after")
    t.assert_equal("    text\n\n    a\n    ──\n    b\n\n    after", drawn("text\n\n| a |\n|---|\n| b |\n\nafter", "unicode", 80), "a blank line before and after a table adds no second blank row")
    t.assert_equal("    a\n    ──\n    b", drawn("| a |\n|---|\n| b |", "unicode", 80), "a table at the start or the end of a document has no blank row outside it")

    t.finish
  end
end

DomainReadingTableRhythmTest.main if __FILE__ == $0
