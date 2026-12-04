# Sprint 20261203T225535Z

Decisions: the user's request of 2026-12-03 ("put in the plan sprint all tools files in the same sprint") plans one sprint holding the backlog of every file under tools/, all in this one sprint, no split, the scope confirmed as written; it delivers right after the README sprint (docs/sprints/sprint.20261203T223853Z.md) and before the facet sprint (docs/sprints/sprint.20261202T093540Z.md), the full delivery order being: architecture and map (docs/sprints/sprint.20261203T120216Z.md), README, tools (this file), facet, git (docs/sprints/sprint.20261202T134859Z.md), security (docs/sprints/sprint.20261203T220600Z.md), features (docs/sprints/sprint.20261203T220601Z.md), deferred (docs/sprints/sprint.20261203T220602Z.md), containers (docs/sprints/sprint.20261203T220603Z.md), recorded in the Decisions of docs/queue-feature.md; the input is the 16 backlog files under docs/backlog/tools/, 236 entries (gates.sh 49, tools_test.sh 46, agent_guard.sh 35, open_pr.sh 24, ci_scope.sh 24, docs_lint.sh 14, metrics.sh 13, rules.sh 10, spec_validate.sh 7, new.sh 6, spinel/gen_respond_to_tables.rb 3, and one each for spinel_warnings.sh, scan_text.sh, run_tests.sh, pr_scan.sh, analysis_budget.sh), each moved here whole and its backlog file removed, so docs/backlog/tools/ is gone; why, in the user's words: tools/gates.sh and tools/tools_test.sh are v1-era files cut down by the v1 removal (2573b13, #343: 761 to 358 and 7572 to 1932 lines) and still used by the workflow, so many of their entries describe deleted code (records, the findings gate, groom, run state, lanes) and the live ones cite stale line numbers, the other tools files likely the same; the user chose to triage and fix the live ones; one task per file, the small files grouped by the code they touch, 10 tasks, the files with security entries first (agent_guard.sh 13, gates.sh 10, ci_scope.sh 4, open_pr.sh 4, rules.sh 2, spec_validate.sh 1), tools_test.sh last since every other task adds rows to it; each task (1) closes as gone, with the v1 removal (2573b13, #343) or the trim-guard-rename-workflow change (915da83, #344) named, every entry whose code no longer exists, (2) re-points every live entry at its current lines, (3) fixes the live entries test first, each with a tools/tools_test.sh, tools/workflow_test.sh, or docs-lint row that fails before its fix; the triage happens at delivery against the code then on main, since the architecture and README sprints touch tools/new.sh, tools/rules.sh, tools/workflow.sh, tools/docs_lint.sh, tools/gates.sh, and tools/tools_test.sh first, so each Where line gives the file's lines at planning (da5159e) and the cited lines already past its end; from docs/queue-backlog.md, Pool item 6's `sprint-29-lows`, whose entries are all in agent_guard.sh.md and gates.sh.md, leaves the queue (its line in task 2's Entry), while `tools-lows-c` (its sweep 51 and 54), `ci-trust-lows` (its `tools/ci_scope.sh:99` part), and `tools-bugs` (its open_pr.sh:138, metrics.sh:110, and spec_validate.sh:26 parts) also name entries outside tools/, so their tools entries move here and their lines are narrowed to what is left; `scan-scheme-host` (tools/scan_text.sh) and `ruby-guard` (tools/agent_guard.sh), which hold no backlog entry, only their queue lines, were first left in the queue, outside this scope, and then added by the amendment at the end of these Decisions; the tools part of the deferred sprint's task 1 (Close the backlog entries left on removed v1 code) is done by this sprint, recorded there, that task narrowed to the backlog files outside tools/; the security sprint's tools items (skill-guard, risky-config-pager, lane-guard-lows-c) stay where they are, and this sprint's guard edits (tasks 1 and 5) land before them, one guard edit at a time; the rules.sh entry "## RISKY_CONFIG omits command-bearing keys", which the security sprint cited and left in place, moves here with its file (task 5), which adds its submodule and trailer keys and leaves the pager keys to the security sprint's risky-config-pager, the security sprint's citation updated to say so; tools/workflow_test.sh's v1-records row, which named docs/backlog/tools/gates.sh.md among the backlog files kept for the planner, names docs/backlog/CLAUDE.md.md instead, and tools/tools_test.sh gains a case running that group, as the cases gate asks of a changed tool script. Amended by the plan-tools-additions change (2026-12-03): `ruby-guard` joins task 1 and `scan-scheme-host` joins task 5, each with its docs/queue-backlog.md queue line as its Entry, a Where at the lines of main at planning (36fc261), and an Accepted when naming a tools/tools_test.sh row that fails before its fix; both leave Pool item 8 of docs/queue-backlog.md, which keeps `main-docs-lint`, recorded in its Decisions; no other sprint changes, and the delivery order stays as recorded above; why: the user asked on 2026-12-03 to put every tools file in the same sprint; asked whether to add these two, the user did not answer within 5 minutes, and the user's standing rule of 2026-12-03 is to apply the recommendation (add both) when they do not answer within 5 minutes.

## Task 1: The guard's backlog is triaged against the trimmed guard and its live entries fixed

- Source: docs/backlog/tools/agent_guard.sh.md (35 entries); the agent_guard.sh headings of docs/queue-backlog.md Pool item 6, `sprint-29-lows` (its queue line in task 2's Entry); docs/queue-backlog.md Pool item 8, `ruby-guard` (its queue line, added by the plan-tools-additions change)
- Heading: ## The guard does not judge input redirections; ## The guard judges relative words after a cd against the project; ## The guard admits date with any argument; ## The guard decodes the JSON escapes \b and \f to letters; ## uniq -f 1 FILE is refused; ## The guard header lists printf without its restriction; ## The guard skips a short cluster that names cp's target directory; ## The guard does not read a tilde after = or : as bash expands it; ## The guard reads the shown profile name from the environment; ## The close profile records a phase for any change and commit; ## The pinned fetch is matched on the joined arguments; ## The guard's worktree check resolves the common directory on every call; ## The merger profile may set BASE before the merge gates; ## The merge hook leaves the squash title and message unchecked; ## The contributor may rewrite the agent files later starts load; ## A submodule's own git config runs a command past the guard; ## pr-by-tag quality advisory at tools/agent_guard.sh:588; ### Contributor keeps a pull request number permission (late `pr-by-tag` quality advisory); ### moved writes the run state yet stays a read-profile verb for agents; ### The squash trailer repeats the gates' trailer; ### Two JSON string decoders in the guard; ### Two lookups of the archived pr.md; ### The squash-merge hook leaves the commit title unchecked (sprint-17 review security Low (4)); ### The planner's guard refuses backlog-pick, which its sprint mode runs; ### The contributor guard still admits the bare openspec command outside the pin (`pr-trust-lows` security Low (3), two passes); ### An agent's git fetch in the shared toolchain clone voids a lane's check; ### The merger profile can run a lane worktree's copies of run_state.sh and ci_wait.sh; ### A dangling .claude link refuses every write with the dangling-path message; ### The runner profile records any phase or review (sprint-29 review security Low (5)); ### runner:note repeats read:note's refusal (sprint-29 review quality); ### base-figures save is allowed to every read-profile agent; ### the runner profile admits run_state.sh review and phase with at tools/agent_guard.sh:707 (sprint-30 sweep security Low (4), note 1); ### and 100 the profile header lines run past the at tools/agent_guard.sh:77 (sprint-30 sweep quality, note 19); ### merger:lane-close reads pushed from the run state with sed at tools/agent_guard.sh:690 (sprint-30 sweep quality, note 61); ### The merge hook does not check the pull request number or the commit title; `ruby-guard`
- Where: tools/agent_guard.sh:1 to :784 (784 lines at da5159e; 1,302 after the v1 removal (2573b13, #343), cut to 769 by the trim-guard-rename-workflow change (915da83, #344), which removed the read, close, merger, and runner profiles and the write, message, and wait steps they judged), :84 (MAKE_VARS), :158 (lex), :220 (real_path), :303 (write_target), :385 (git_form), :570 (sort_form), :601 (uniq_form), :621 (date_form), :636 (judge), :697 (redirect), :712 (RISKY_CONFIG, the copy of tools/rules.sh:60); the entries cite :48, :77, :153, :588, :612, :613, :688 to :690, :707, :717, and :854, :896, :964, :970, :1027 past its end, every one a line from before #344; tools/workflow_guard.sh:57 to :87 (the merger's merge call, where the squash title, message, and pull request number checks now live); tools/tools_test.sh:510 to :963 (the guard cases); docs/codebase-map.md (the guard's entry); for `ruby-guard`: tools/agent_guard.sh:663 (the read commands the profile admits, no interpreter among them), :689 (the catch-all, which refuses `ruby` and `python3` today only as "NAME is not a command of this profile", naming neither CLAUDE.md's Ruby-through-Spinel rule nor make), :35 to :59 (the header's forms, silent on CRuby); tools/tools_test.sh:528 to :560 (the contributor's refusals, where its row goes); Makefile:147 to :155 (the tools/noruby stub first on every target's PATH, the no-cruby guard of #22, docs/codebase-map.md:763), which covers make's targets but not an agent's own Bash call
- Accepted when: each of the 35 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base (the read, close, merger, and runner profiles, run_state.sh, ci_wait.sh, the lane worktrees, backlog-pick, base-figures, moved, the merge hook) closed as gone, naming the v1 removal (2573b13, #343) or the trim-guard-rename-workflow change (915da83, #344), and an entry whose check moved to tools/workflow_guard.sh closed citing the line that now does it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row in the guard section that fails before its fix, the security entries first (input redirections, cp's target directory cluster, the pinned fetch's joined arguments, the agent files later starts load, a submodule's own git config, the bare openspec command outside the pin); two headings recording one defect fixed once, the other closed as its duplicate; `make check-stage S=tools-test` and `make gates` pass; `ruby-guard`: a tools/tools_test.sh row in the guard section, "guard: contributor refuses CRuby naming the Spinel rule", expecting status 2 and a reason naming Spinel and make for `ruby -e 1`, with one row each for `irb`, `gem`, `bundle`, `rake`, and `python3 -c 1`, which fails before the fix since the guard refuses them only with the generic "is not a command of this profile"; the fix a named refusal in judge before the catch-all and a line in the header's forms
- Entry: the backlog entries, whole, from docs/backlog/tools/agent_guard.sh.md (35):
  ## The guard does not judge input redirections

  - Where: `redirect` in `tools/agent_guard.sh` (line 752), which checks only write targets. Security Low (5) of `guard-allowlist` at 31a93d257317.
  - Why it matters: `< /dev/tcp/HOST/PORT` opens an outbound connection from any profile, a path for exfiltration through the hostname or DNS by an agent that text in the tree leads astray.
  - Fix outline: refuse a read target under `/dev/tcp/` or `/dev/udp/` (or allow only targets in the project and `/dev/null`), with a `tools/tools_test.sh` case. Queued in `guard-lows`.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-04

  ## The guard judges relative words after a cd against the project

  - Where: the `cd` form in `judge`, `tools/agent_guard.sh` (line 724). Quality advisory of `guard-allowlist` at a979633e8a4d and again at 31a93d257317.
  - Why it matters: `cd tmp/.base && mkdir -p tmp/scout/x` passes with DIR `tmp/scout` and writes `tmp/.base/tmp/scout/x`; benign today, since only DIR- or `build/stages`-prefixed paths inside the worktree are reachable, but the guard no longer reads the command as the shell runs it.
  - Fix outline: refuse a relative write target after a `cd` other than to the project, or resolve it against the `cd` target, with a `tools/tools_test.sh` case. Queued in `guard-lows`.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-04

  ## The guard admits date with any argument

  - Where: the shared plain tools in `judge`, `tools/agent_guard.sh` (line 710). Quality advisory of `guard-allowlist` at 31a93d257317.
  - Why it matters: `date -s 2001-01-01` passes every profile and, run as root, sets the system clock that git and the run state's timestamps read, against an allowlist of what each agent needs (the scout runs only `date -u +FORMAT`).
  - Fix outline: admit `date` only with `-u` and a `+FORMAT` word, with a refusal case in `tools/tools_test.sh`. Queued in `guard-lows`.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-04

  ## The guard decodes the JSON escapes \b and \f to letters

  - Where: `field` in `tools/agent_guard.sh` (line 114), whose else branch keeps the escaped character. Quality advisory of `guard-allowlist` at 5af7fd9d9784, 14b18734b96e, and 31a93d257317.
  - Why it matters: the guard judges the word `lsb` where bash runs `ls` and a backspace, against the header's "any other one ?"; no blank or operator diverges, since bash reads backspace and form feed as word characters, but the guard should read the command as the shell does.
  - Fix outline: decode `\b` and `\f` to `?` like `\u0008` and `\u000c`, with a `tools/tools_test.sh` case for `ls\b#; git push origin x`. Queued in `guard-lows`.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-04

  ## uniq -f 1 FILE is refused

  - Where: `uniq_form` in `tools/agent_guard.sh` (line 668). Quality advisory of `guard-allowlist` at 3efc71ba34f8 and again at 31a93d257317.
  - Why it matters: the value of `-f`, `-s`, or `-w` given as a separate word counts as an operand, so a normal read-only form is refused (it fails closed).
  - Fix outline: skip the word after `-f`, `-s`, and `-w`, with a `tools/tools_test.sh` case. Queued in `guard-lows`.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-04

  ## The guard header lists printf without its restriction

  - Where: the shared forms of the header of `tools/agent_guard.sh` (line 25). Quality advisory of `guard-allowlist` at 3efc71ba34f8 and again at 31a93d257317.
  - Why it matters: `judge` refuses `printf` with a leading option, so the header no longer says what the code allows.
  - Fix outline: write `printf (no leading option)` in the header's shared forms. Queued in `guard-lows`.
  - Category: pipeline
  - Added: 2026-11-04

  ## The guard skips a short cluster that names cp's target directory

  - Where: `files_form` in `tools/agent_guard.sh` (line 625), which skips any letters-only short cluster. Periodic security Low (7) at 598cf1b.
  - Why it matters: `cp -r -tbuild pipeline` passes the contributor profile and copies a project-root `pipeline` directory into `build/pipeline`, overwriting run state records (`stage.*`, `phase.check`, `pushed`) the guard refuses to write directly.
  - Fix outline: refuse a cluster holding `t`, `T`, or `S` for `cp` and `mv`, or judge the attached value and every operand placed under it as a write target, with a `tools/tools_test.sh` case. Queued in `guard-lows`.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-04

  ## The guard does not read a tilde after = or : as bash expands it

  - Where: the lexer of `tools/agent_guard.sh` (line 173), which refuses only a leading `~`. Periodic quality advisory at 598cf1b.
  - Why it matters: `cat a=~/x` and `BASE=~ sh tools/gates.sh trailer` pass while bash runs them with the home directory expanded, against the header's claim that a command is read as the shell reads it; harmless today, since no form takes a path value with a tilde.
  - Fix outline: refuse an unquoted `~` right after `=` or `:` in a word that starts with an identifier and `=`, with a `tools/tools_test.sh` case. Queued in `guard-lows`.
  - Also: tools/gates.sh, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-04

  ## The guard reads the shown profile name from the environment

  - Where: `refuse` and the profile `case` in `tools/agent_guard.sh` (line 101 in the reviewed commit), which set `shown` only for the `close` profile and print `${shown:-$profile}`. Quality advisory at e8c5b43 in `pipeline-speed-c`.
  - Why it matters: an inherited `shown` variable misnames the profile in every refusal, so a refused agent is told the wrong profile's rules.
  - Fix outline: initialize `shown=$profile` beside `closing=0` and print `$shown` in `refuse`. Queued in `guard-lows`.
  - Category: pipeline
  - Added: 2026-11-04

  ## The close profile records a phase for any change and commit

  - Where: the `close` profile of `tools/agent_guard.sh` (line 538 at f31f4e8) and `phase` in `tools/run_state.sh`. Periodic security Low (3) at f31f4e8.
  - Why it matters: the profile records phase plan, implement, package, ci, merge, retro, or report for any change name and commit, so a retrospective steered by text it reads could write `phase.implement` for another queued change and make that change's resumed run skip planning and implementation; no merge gate reads these phases.
  - Fix outline: limit the closing records to the run's own change and merged commit, or refuse a plan or implement phase from the close path, with a `tools/tools_test.sh` case. Queued in `guard-lows`.
  - Also: tools/run_state.sh, tools/tools_test.sh
  - Category: security
  - Added: 2026-11-04

  ## The pinned fetch is matched on the joined arguments

  - Where: the `fetch` case of `tools/agent_guard.sh` line 456 at the `pinned-main` change; security Low (5) and a quality advisory of `pinned-main`.
  - Why it matters: the rule compares the joined `$*`, so a quoted word can regroup the arguments: `git fetch -q --refmap= 'origin +refs/heads/main:refs/remotes/origin/main'` passes, and git reads the quoted word as a local-path repository and fetches from it, which `local_origin` misses since it checks only origin's URL. The impact is limited (only `FETCH_HEAD` is written, `origin/main` is not updated, and the planted directory must exist first). The rule also admits the fetch without `-q`, a second form the header at line 37 does not name.
  - Fix outline: compare by count and position, admitting only the green line's four words: `[ $# -eq 4 ] && [ "$1" = -q ] && [ "$2" = --refmap= ] && [ "$3" = origin ] && [ "$4" = "$MAIN_REFSPEC" ]`, and add `tools/tools_test.sh` cases refusing the quoted regroupings and the form without `-q`.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-09

  ## The guard's worktree check resolves the common directory on every call

  - Where: `worktree` in `tools/agent_guard.sh` line 381 at the `pinned-main` change, called once per `tmp` entry in `metrics_out`'s loop (line 633); quality advisory of `pinned-main`.
  - Why it matters: each call spawns `git rev-parse` and a `cd`, so a guard run over many entries repeats the same lookup.
  - Fix outline: resolve the common directory once beside `project_real` and reuse it in `worktree`.
  - Category: pipeline
  - Added: 2026-11-09

  ## The merger profile may set BASE before the merge gates

  - Where: `tools/agent_guard.sh` line 610, at df4654c. Periodic security Low (6). Queue item `guard-lows`.
  - Why it matters: `BASE=HEAD` skips the origin ref check and empties the trailer and content scans while the gate still records gated.
  - Fix outline: admit `BASE` only for the read profile and have the merge group refuse a base other than `origin/main`, with a `tools/tools_test.sh` case.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-09

  ## The merge hook leaves the squash title and message unchecked

  - Where: `merge_tool` in `tools/agent_guard.sh` line 875 at 3895e21. Periodic security Low (6). Queue item `merge-gate-tidy`.
  - Why it matters: the hook checks the method and the expected head only, so a merger steered by branch-controlled CI log text can squash onto main a message holding a URL, a secret, or another trailer the body gate refused.
  - Fix outline: refuse a merge whose message differs from the run's body file plus the trailer or whose title is not the pull request title with its number, with a `tools/tools_test.sh` case.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-09

  ## The contributor may rewrite the agent files later starts load

  - Where: `tools/agent_guard.sh` line 330 at 2f54bb5: the contributor's guard allows writes under `.claude/agents`, `.claude/workflows`, and `.claude/settings.json`, which later starts load from the branch's working tree. Periodic security at 2f54bb5, Medium (4). Queued in `guard-lows`.
  - Why it matters: a misled contributor could drop a later agent's guard hook for the rest of the run.
  - Fix outline: refuse contributor writes there unless the plan names the file, or load agent hooks from main, with a refusal case in `tools/tools_test.sh`.
  - Also: .claude/settings.json, tools/tools_test.sh
  - Category: security
  - Added: 2026-11-10

  ## A submodule's own git config runs a command past the guard

  - Where: `tools/agent_guard.sh:854` and the origin gate `tools/gates.sh:136` read only the superproject's `.git/config` and hooks. Periodic security Medium (6) at d0d783c.
  - Why it matters: a populated submodule's configuration under the common git directory's `modules` folder runs a command on `git status` (`core.fsmonitor`, verified with git 2.43).
  - Fix outline: refuse while the `modules` folder holds anything, or scan every `modules/*/config` with `RISKY_CONFIG` and every `modules/*/hooks`, in both scripts, with `tools/tools_test.sh` cases. Queue item `guard-lows`.
  - Also: tools/gates.sh, tools/tools_test.sh
  - Category: security
  - Added: 2026-11-11

  ## pr-by-tag quality advisory at tools/agent_guard.sh:588

  - Where: `tools/agent_guard.sh:588`. Delivery review of `pr-by-tag` (quality advisory) at 742ba5f.
  - Why it matters: the contributor keeps the permission tools/run_state.sh set CHANGE pr N (header line 66, test 'contributor pushes and opens the pull request'), though pr_tag.sh wait now records the number and the agent must never record a pull request another way.
  - Fix outline: drop contributor:pr and the header's set CHANGE pr N, and the set from that guard test.
  - Also: tools/run_state.sh
  - Category: pipeline
  - Added: 2026-11-11

  ### Contributor keeps a pull request number permission (late `pr-by-tag` quality advisory)

  - Location: `tools/agent_guard.sh` contributor rule allowing `tools/run_state.sh set CHANGE pr N`, the `tools/run_state.sh` header line naming it, and the guard test "contributor pushes and opens the pull request".
  - Why it matters: once the delivery records the number of the pull request GitHub Actions opened, a contributor that may still write `pr` can record a number of a pull request it did not open, and the merger would act on it.
  - Fix outline: drop the contributor's `pr` permission and the header line once the wait step records the number, and turn the guard test into a refusal case; keep any bootstrap path the workflow itself needs.
  - Also: tools/run_state.sh
  - Category: pipeline
  - Added: 2026-11-11

  ### moved writes the run state yet stays a read-profile verb for agents
  - Location: tools/agent_guard.sh:612
  - Why: security: moved now writes the run state (drop_key, write_key) and its record gates the review record the merge gate reads, yet the checker and reviewers may run it with any commit.
  - Fix: in a follow-up (the guard runs from main), restrict moved's COMMIT for agents or move the record's write out of the agent-run command, and say in the guard header that moved writes.
  - Category: pipeline
  - Added: 2026-11-18

  ### The squash trailer repeats the gates' trailer
  - Location: tools/agent_guard.sh:964 (SQUASH_TRAILER), tools/gates.sh:78 (TRAILER)
  - Why: quality advisory, duplication: two copies of the trailer line that must stay equal, or the merge hook and the gates disagree on the squash message.
  - Fix: a tools_test.sh case comparing the two lines, as "the guard's risky keys are the gates'" does for RISKY_CONFIG; this change's head already carries it as "guard: the squash trailer is the gates' trailer", so the grooming may close this entry once it confirms the case on main.
  - Also: tools/gates.sh
  - Category: pipeline
  - Added: 2026-11-18

  ### Two JSON string decoders in the guard
  - Location: tools/agent_guard.sh:970 (json_text), tools/agent_guard.sh:153 (field)
  - Why: quality advisory, duplication: json_text repeats field's key match, escape loop, and hex decoding, two JSON string decoders to keep in step.
  - Fix: have field decode through json_text and apply its folding of newlines and non-ASCII after.
  - Category: pipeline
  - Added: 2026-11-18

  ### Two lookups of the archived pr.md
  - Location: tools/agent_guard.sh:1027 (merge hook lookup), tools/open_pr.sh:167
  - Why: quality advisory, one clear way: the hook finds the archived pr.md by a non-recursive listing and a cat-file check while open_pr.sh still lists the whole archive with ls-tree -r, two lookups of the same file that grow apart.
  - Fix: give open_pr.sh the same non-recursive listing of the archive's entries, or share one lookup.
  - Also: tools/open_pr.sh
  - Category: pipeline
  - Added: 2026-11-18

  ### The squash-merge hook leaves the commit title unchecked (sprint-17 review security Low (4))

  - Where: `squash_message` in `tools/agent_guard.sh` (line 950 at 522a0e1).
  - Why it matters: the hook compares `commit_message` with the archived pr.md but never `commit_title`, so a misled merger start could squash with a subject carrying a URL or a model name, and the subject of the commit on main is never compared.
  - Fix outline: read `commit_title` as `commit_message` is read and require line 1 of the archived pr.md followed by ` (#N)`, N the run state's pull request; a tools-test case for a changed title. Queued in `ci-trust-gaps-c`.
  - Category: security
  - Added: 2026-11-18

  ### The planner's guard refuses backlog-pick, which its sprint mode runs

  - Location: tools/agent_guard.sh:613 (run_state_form, the read profile)
  - Why: the planner's sprint mode (.claude/agents/planner.md step 2, sprint-planning.js line 222) runs `sh tools/run_state.sh backlog-pick docs/backlog.md docs/findings/*.md`, but the read profile lists only backlog-dups among the backlog commands, so the guard refuses it ("refused for the read profile: tools/run_state.sh backlog-pick") and the planner must pick the batches by hand; backlog-throughput added backlog-oldest to the profile but left backlog-pick out of scope.
  - Fix: add `read:backlog-pick` to the read profile and its header comment, with a guard case beside "guard: the read profile lists backlog duplicates" in tools/tools_test.sh.
  - Also: .claude/agents/planner.md, tools/run_state.sh, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-18

  ### The contributor guard still admits the bare openspec command outside the pin (`pr-trust-lows` security Low (3), two passes)
  - Location: tools/agent_guard.sh:896 and :902, `judge`, the contributor's OpenSpec cases.
  - Why: the bare `openspec` command resolves through PATH to whatever installation exists, so the version pin does not cover that path; it predates the change, and the design keeps it on purpose as an installation the user made.
  - Fix: either check in the guard, or in a wrapper, that the PATH `openspec` reports the pinned version, or limit the contributor to the pinned npx (or vendored binary) form, with a tools-test case for the refusal.
  - Category: security
  - Added: 2026-11-20

  ### An agent's git fetch in the shared toolchain clone voids a lane's check
  - Location: tools/agent_guard.sh (the hook's working directory is never read), and the agents' starting directory, the main checkout's tmp/.spinel, which every lane links as its tmp/.spinel.
  - Why: the check of contributor-harness at 142649463415 passed every stage and was voided by writes to tmp/.spinel/.git (FETCH_HEAD, a pack, refs/remotes/origin/master), whose reflog records a plain `fetch -q origin` at 18:28:13 UTC, the form the reviewers' and planner's step 1 runs, made from the agents' starting directory while the stages ran; no stage and no line of this change fetches there, so a sound check counted as failed and cost a round.
  - Fix: have tools/agent_guard.sh refuse a git call whose hook working directory is neither the project nor a tmp/.NAME worktree of it (or make the workflow start agents in the project), with a tools-test case for a fetch from tmp/.spinel.
  - Category: pipeline
  - Added: 2026-11-21

  ### The merger profile can run a lane worktree's copies of run_state.sh and ci_wait.sh
  - Location: tools/agent_guard.sh:717 (script_form, merger profile)
  - Why: security Low, confidence 6, predating this change: after `cd tmp/.lane-CHANGE` the merger profile still allows tools/run_state.sh and tools/ci_wait.sh, so a branch, or code its checks run, that rewrites either script in the lane worktree runs arbitrary code with the merger's GitHub merge rights, outside every guard form; task 7.1 of the change named this entry.
  - Fix: in script_form, refuse every tools/*.sh form of the merger profile while cd_worktree is set, as the open_pr.sh message and lane_facts.sh cases already are, keeping MERGE_GATES exempt as main's copy in tmp/.merge-gates; add a tools_test case for each refusal.
  none
  - Also: tools/run_state.sh, tools/ci_wait.sh
  - Category: security
  - Added: 2026-11-21

  ### A dangling .claude link refuses every write with the dangling-path message
  - Location: `tools/agent_guard.sh`, `write_target`, the loop over `LOCAL_FILES` after `real_path`.
  - Why: each write resolves the real path of every local settings file; while `.claude` is a dangling link, `real_path` refuses every write as "a path through a dangling link: .claude/settings.local.json", which names neither the write nor the reason. The refusal is on the safe side, so only the message misleads (merge-path-lows quality review).
  - Fix: resolve the local settings paths once at the guard's start, skipping a dangling one, and compare each write's real path with that list.
  none
  - Category: pipeline
  - Added: 2026-11-22

  ### The runner profile records any phase or review (sprint-29 review security Low (5))

  - Location: tools/agent_guard.sh:688
  - Why: the runner profile accepts tools/run_state.sh phase, review, metric, and ci-stages with any arguments, and the resume start, which reads run-state note text through `trusted`, shares it; note text quoting reviewed code could steer the cheap-tier runner into recording a forged `review CHANGE security pass ... COMMIT`. The merge gate's RECORDS comparison and the workflow's rule of skipping a phase only on a pass recorded by this start limit the damage.
  - Fix: check runner:review and runner:phase arguments against the forms the workflow queues (kinds, pass or blocked, a 7 to 40 hex commit, a summary of key=integer words), or split the profile so the resume start runs only show, get, trusted, plan-needed, lane-open, init, and make doctor or toolchain; accepted when a tools-test case of a forged review line from the resume start is refused.
  - Also: tools/run_state.sh
  - Category: security
  - Added: 2026-11-22

  ### runner:note repeats read:note's refusal (sprint-29 review quality)

  - Location: tools/agent_guard.sh:689 to :697 (runner:note), :718 to :730 (read:note)
  - Why: the late, held, and unpushed finding refusal and the data_at=6 rule are copied, so a new close-only note kind added to one profile is missed by the other.
  - Fix: one `read:note|runner:note` branch; accepted when the existing guard cases pass for both profiles.
  - Category: pipeline
  - Added: 2026-11-22

  ### base-figures save is allowed to every read-profile agent
  - Location: tools/agent_guard.sh, the read profile's `base-figures` form
  - Why: the form is shared by every agent of the read profile, though only the benchmark agent saves; save now builds and measures main's tracked tree itself, so a planted output no longer reaches the stored figures, but any read-profile agent can still trigger the build and the store.
  - Fix: give the benchmark its own guard profile (or an `only_profiles` check on `save`) and add the guard cases for the other profiles refusing it.
  none
  - Category: pipeline
  - Added: 2026-11-23

  ### the runner profile admits run_state.sh review and phase with at tools/agent_guard.sh:707 (sprint-30 sweep security Low (4), note 1)

  - Location: tools/agent_guard.sh:707
  - Why: the runner profile admits run_state.sh review and phase with any arguments, and the delivery flush runs review records and note lines carrying up to 400 characters of reviewer text in one runner start on the smallest model, so text planted in reviewed code and quoted into a finding could steer the runner to record a security pass the merge gate reads
  - Fix: restrict runner review and phase in the guard to a result, kind, and commit form the workflow fixes (or a per-run nonce), and run note lines in a start separate from review records
  - Category: security
  - Added: 2026-11-23

  ### and 100 the profile header lines run past the at tools/agent_guard.sh:77 (sprint-30 sweep quality, note 19)

  - Location: tools/agent_guard.sh:77
  - Why: and 100 the profile header lines run past the header wrap width the rest of the block keeps
  - Fix: rewrap them
  - Category: pipeline
  - Added: 2026-11-23
  - Merged: ### header comment lines of 102 to 119 columns (also at tools/agent_guard.sh:77 (sprint-30 sweep quality, note 60)
  - Location: tools/agent_guard.sh:77
  - Why: style: header comment lines of 102 to 119 columns (also tools/agent_guard.sh:48 and tools/ci_scope.sh:38) break the wrapping the rest of each header keeps
  - Fix: rewrap them
  - Also: tools/ci_scope.sh

  ### merger:lane-close reads pushed from the run state with sed at tools/agent_guard.sh:690 (sprint-30 sweep quality, note 61)

  - Location: tools/agent_guard.sh:690
  - Why: order: merger:lane-close reads pushed from the run state with sed before it checks the file exists and is not a link
  - Fix: test -f and ! -L first, then read the head (a possible security point, unexamined here)
  - Category: pipeline
  - Added: 2026-11-23

  ### The merge hook does not check the pull request number or the commit title
  - Location: tools/agent_guard.sh merge_tool (the merge hook), beside tools/open_pr.sh wait
  - Why: wait records a lone pull request on the pushed head without a scripted check of its head repository, so a fork's pull request on the same commit could be recorded and, if the merger skipped its step 1, squash-merged with the fork's own title as the commit subject; merge_tool checks expectedHeadSha, gated, and commit_message but not pullNumber or commit_title.
  - Fix: in merge_tool, which needs no gh, refuse a merge whose pullNumber is not the run state's pr and one whose commit_title is not the archived pr.md title followed by a space and the number in parentheses, with a tools-test case each; separately clear pr in the run state when the merger returns stale.
  - Also: tools/open_pr.sh
  - Category: pipeline
  - Added: 2026-11-23
  The queue line, whole, from docs/queue-backlog.md Pool item 8, whose third item is `ruby-guard` (the line kept there with `main-docs-lint` alone):
  "8. T1 defects (estimated small each): `main-docs-lint`, `scan-scheme-host` (critical b tools/scan_text.sh), `ruby-guard`."
  Its earlier wordings, for the evidence: at b70f456 (#292), "7. `ruby-guard` (T1 pipeline defect, estimated small, critical b tools/agent_guard.sh): 1 CRuby call in 71 implement calls, 0 guard lines (colorscheme-command note 2); a tools-test case refusing an agent's `ruby`."; at 01e20fe (#310), "5. `ruby-guard` (T1 defect, estimated small, critical b tools/agent_guard.sh): 1 CRuby call in 71 implement calls; python3 1 of 36 scout calls (files-ex-lows retro 3)."

## Task 2: The gates' backlog is triaged against the cut-down gates and its live entries fixed

- Source: docs/backlog/tools/gates.sh.md (49 entries); docs/queue-backlog.md, Pool item 6, `sprint-29-lows` (its line leaves the queue, its agent_guard.sh headings in task 1)
- Heading: ## The merge's stages gate cannot pass a renamed or removed stage; ## The content gate skips files git treats as binary; ## No case covers a secret only in a merge resolution; ## The gates header says pre-push runs static; ## The attribution gate matches its values anywhere in the settings file; ## merge-gate-integrity's open quality advisories; ## A gate after a failed one prints its ok line; ## The cases gate passes every changed tool script on one added case; ## The docs and scenarios gates split changed path names unquoted; ## The docs gate accepts a self-written unchanged line as proof; ## The scenarios gate counts a name found anywhere under test/; ## The docs and scenarios gates misjudge their inputs; ## gate_records reads its review commit unchecked; ## The content gates drop the scanner's exit status; ## The content gate's header comment has a doubled close; ## Trusted tooling reads origin/main through replace refs; ## Small tidy-ups found at bd86828; ## delivery-speed quality advisory at tools/gates.sh:489; ## delivery-speed quality advisory at tools/gates.sh:35; ## The records-only path list is kept by hand in three places; ## Findings of sprints-gate after its package step; ### The gates split file lists on spaces; ### The merge gate and resume trust review records branch code can write; ### The docs gate holds two rules for one agent-file case; ### gates.sh's header misstates the stages source; ### gate_pushes passes a non-numeric count; ### groom_row reads the shared sprint marker, refusing a records row merged from main (quality, behavior cost); ### Tools gates fail open on edge inputs (sprint-14 sweep quality); ### Shell helpers are copied across four tools scripts (sprint-14 sweep quality); ## Two defects are recorded twice in the backlog; ### Findings gate docs say BASE where the code uses the fork point; ### Comment drift (sprint-20 review quality, gates.sh:30); ### tools/gates.sh:595: pre-push runs the static gates without gate_attribution, though the (sprint-22 sweep quality); ### tools/gates.sh:43: the usage says stages reads STAGES else CHECK_STAGES while (sprint-22 sweep quality); ### tools/gates.sh:340: the comment says the cases gate works per script (sprint-22 sweep quality); ### INSTRUCTION_RECORDS_RE is defined twice beside the rules file both scripts source (`review-trust-lows` quality advisory); ### Queue edits after a security pass reach the next brief unreviewed (sprint-24 review security Low (3)); ### TAB is set and unused in two scripts (sprint-24 sweep quality); ### The gates usage header misstates stages and pushes (sprint-24 sweep quality); ### The gate_cases comment asks a case per script (sprint-24 sweep quality); ### The gates accept a tracked symbolic link under the records-only paths; ### The gates header and comments disagree with the code at tools/gates.sh:64 (sprint-28 sweep quality, notes 46, 47); ### gate_records passes a run-state value to git rev-parse unchecked at tools/gates.sh:503 (sprint-28 sweep quality, note 59, security point unexamined); ### The findings gate still trusts a plain entry's gone, duplicate, and merged plan lines; ### The carrier allowance of the findings gate takes proof that groom itself would refuse; ### carrier_unproven accepts a removed entry whose bare heading stands anywhere under docs/backlog; ### The findings gate files a security entry by its heading alone at tools/gates.sh:662 (sprint-30 review security Low (6)); ### groom_row chains [ -z row_ok ] || test || at tools/gates.sh:172 (sprint-30 sweep quality, note 18); ### the tools/gates.sh entry lists every gate but findings (gate_findings, gates.sh:552 at docs/codebase-map.md:51 (sprint-32 sweep quality, note 19); `sprint-29-lows`
- Where: tools/gates.sh:1 to :358 (358 lines at da5159e, cut from 761 by the v1 removal (2573b13, #343), which took the records, findings, stages, pushes, passed, security, pre-push, and merge gates, groom_row, carrier_unproven, and every run-state read), :1 to :45 (the header and usage), :92 (gate_origin), :133 (gate_trailer), :156 (gate_content), :172 (gate_snapshots), :197 (gate_docs), :254 (gate_scenarios), :280 (gate_cases), :299 (gate_attribution), :310 (gate_pr_body); the entries cite :13 to :351 and :397, :415, :436, :489, :503, :552, :595, :662 past its end, every one a line from before #343; tools/scan_text.sh and tools/pr_scan.sh (the content gate's scanner and its copy of the range scan, task 5's); tools/rules.sh (RECORDS_RE, documentation, TOOLS_RE); tools/tools_test.sh:1262 to :1383 (the gates cases); tools/workflow_test.sh:1530 to :1538 (the v1-gates rows: no removed gate, static's gate list); docs/codebase-map.md (the gates' entry)
- Accepted when: each of the 49 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base (the records, findings, stages, pushes, passed, security, pre-push, and merge gates, groom_row, carrier_unproven, gate_records, review records, briefs, the run state, sprints.tsv) closed as gone, naming the v1 removal (2573b13, #343), among them `sprint-29-lows`' gates.sh headings and "### INSTRUCTION_RECORDS_RE is defined twice beside the rules file both scripts source", which the deferred entry named; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row in the gates section that fails before its fix, the security entries first (the content gate skipping files git treats as binary, the docs and scenarios gates splitting path names unquoted, trusted tooling reading origin/main through replace refs), the header and comments matching the code; two headings recording one defect fixed once, the other closed as its duplicate; `make check-stage S=tools-test` and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/tools/gates.sh.md (49):
  ## The merge's stages gate cannot pass a renamed or removed stage

  - Where: `tools/gates.sh` line 195, the merge's stages gate, which reads `CHECK_STAGES` from main's Makefile with `sed`, while `tools/run_state.sh check` reads the list with `make -s stages`. Quality advisory at d820b39 in `pipeline-speed-b`; the archived design of `pipeline-speed-b` does not cover the case.
  - Why it matters: a change that renames or removes a stage cannot pass its own merge, since main's list names a stage the branch never ran, and the stage list now has two readers that can disagree.
  - Fix outline: use one reader of the list for both scripts, and accept a stage main names that the branch's `CHECK_STAGES` dropped when the branch's diff removes it from the Makefile (or record the rename in the run state), with a `tools/tools_test.sh` case. Queued in `merge-gate-tidy`.
  - Also: Makefile, tools/run_state.sh, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-04

  ## The content gate skips files git treats as binary

  - Where: `tools/gates.sh` line 126 (`gate_content` reads `git log -p`, which prints no lines for a file with a NUL byte or one `.gitattributes` marks `-diff` or `binary`, and the merge gates run from the branch's checkout, so the branch can set them). Security Low (6) of `backup-secret-scan`; raised to periodic security Medium (7) at b0dd342 (`tools/gates.sh` line 179). Since `url-email-guard`, `tools/scan_text.sh` prints a `note:` line naming such a file in the content gate's output ("a binary file, not scanned"), but does not refuse it; the refusal stays here.
  - Why it matters: a committed secret in such a file passes the secret, URL, email, and model checks.
  - Fix outline: pass `--text` and `--no-textconv` to the `git log -p` scan, or refuse an added binary file and a `.gitattributes` change setting `diff`, `binary`, or `textconv` unless a reviewer allows it, with a `tools/tools_test.sh` case. Queued in `content-gate-gaps`.
  - Also: tools/scan_text.sh, tools/tools_test.sh
  - Category: security
  - Added: 2026-11-05

  ## No case covers a secret only in a merge resolution

  - Where: `tools/gates.sh` line 126 (the content gate scans with `-m` so a merge's resolution is read) and `tools/tools_test.sh` lines 1324 to 1351 (every secret case is a linear commit). Periodic quality advisory at d386c74.
  - Why it matters: dropping `-m` would let a secret introduced while resolving a merge pass `make tools-test`.
  - Fix outline: add a case where the secret appears only in a merge commit's resolution and the gate refuses it. Queued in `content-gate-gaps`.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-05

  ## The gates header says pre-push runs static

  - Where: the mode list at the top of `tools/gates.sh` (line 41 at `package-clean`), which says pre-push is static, security, stages. Quality advisory of `package-clean`. At 38628bb the header still omits that `gate_attribution` is left out of the pre-push group (`tools/gates.sh` line 455, periodic quality). Queued in `merge-gate-tidy`.
  - Why it matters: static now adds the attribution gate, which pre-push deliberately leaves out (the gates stage runs it), so a reader trusting the header expects a check the push never makes.
  - Fix outline: list pre-push as origin, trailer, content, snapshots, docs, scenarios, cases, security, stages, noting attribution runs through the gates stage.
  - Category: pipeline
  - Added: 2026-11-05

  ## The attribution gate matches its values anywhere in the settings file

  - Where: `gate_attribution` in `tools/gates.sh` (line 336 at `package-clean`), which greps the three values as fixed strings over the whole of `.claude/settings.json`. Quality advisory of `package-clean`.
  - Why it matters: a matching `pr` or `sessionUrl` line outside the attribution object passes while the attribution object itself could still allow pull request text or a session link.
  - Fix outline: cut the attribution block by its lines (a sed range from the attribution line to its closing brace) and run the greps on that block, with a `tools/tools_test.sh` case of a value outside it.
  - Also: .claude/settings.json, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-05

  ## merge-gate-integrity's open quality advisories

  - Where: at e368486 on the unpushed commits: `tools/gates.sh` line 436 (the gated failures report under an empty or the `pr-body` gate), line 136 (a hosted origin judged by a denylist while `tools/agent_guard.sh` line 347 and `.claude/workflows/deliver-change.js` line 438 use other forms), line 41 (the origin gate's header line stops mid-phrase); `docs/codebase-map.md` line 50 (the `rules.sh` entry lost its separator). Quality advisories in `merge-gate-integrity`.
  - Why it matters: a failed gated write names the wrong gate, one origin rule has three diverging definitions, and two documents misread.
  - Fix outline: set the gate name before each gated call, keep one allowlist pattern in `tools/rules.sh` used by all three, and repair both lines. Queued in item 45 of `docs/queue.md`, the batch of backlog items.
  - Also: tools/agent_guard.sh, .claude/workflows/deliver-change.js, docs/codebase-map.md, tools/rules.sh
  - Category: pipeline
  - Added: 2026-11-07

  ## A gate after a failed one prints its ok line

  - Where: `tools/gates.sh` line 122 at cd87445: each gate takes `start=$failed` and prints ok unless `failed` changed, while `bad` sets `failed=1`. Periodic quality at cd87445.
  - Why it matters: after one gate of a group (pre-push, merge) fails, every later gate prints ok even when it also failed, so the output contradicts itself and hides a second failure.
  - Fix outline: count failures in `bad` or keep a per-gate flag, with a `tools/tools_test.sh` case of two failing gates. Queued in `merge-gate-tidy`.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-07

  ## The cases gate passes every changed tool script on one added case

  - Where: `gate_cases` in `tools/gates.sh` (line 242, the check at line 253 at 4f653d2) and its comment, which say a case per script, and the row in `README.md` line 40 that says a case for every changed tool script. Two quality advisories in `implement-contracts`.
  - Why it matters: the gate names the changed scripts one by one, but one added `expect` line for any script satisfies all of them, so a branch changing `gates.sh` and `run_state.sh` passes with only a gates case, and the README and the comment promise more than the gate checks.
  - Fix outline: for each changed script require an added `expect` line whose command word is the script's basename, with a case in `tools/tools_test.sh`; or reword the README row and the comment to an added case when a tool script changes.
  - Also: README.md, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-07

  ## The docs and scenarios gates split changed path names unquoted

  - Where: `gate_docs` in `tools/gates.sh` line 250 (`stays`, nested, reading the caller's `proposals`) and 251 (`for p in $proposals`), and `gate_scenarios` line 279 (`for spec in $deltas`), at 3895e21. Periodic security Low (4) and periodic quality. Queue item `content-gate-gaps`.
  - Why it matters: a branch path under `openspec/changes` with a space or a glob character makes the scenarios gate read another spec, skipping a delta's scenarios, or the stays check read another proposal.
  - Fix outline: a top-level `stays` function; read names with `git diff --name-only -z` into `while IFS= read -r` loops under `set -f`, each quoted; cases for a spaced and a globbed path.
  - Category: security
  - Added: 2026-11-09

  ## The docs gate accepts a self-written unchanged line as proof

  - Where: the `unchanged, REASON` attestation of `gate_docs` in `tools/gates.sh`. Retrospective of `implement-contracts-b` (#86). Queue item `implement-contracts-c`.
  - Why it matters: #86's one quality blocker was README and help-list drift behind an untrue `README.md unchanged` line the gate accepted; quality first pass 0 there and 17 of 50 overall, doc prose 9 of 47 recorded blockers.
  - Fix outline: a case where a branch changes a target's help or a gate list and attests the README unchanged fails the gate; the acceptance is doc-prose blockers at 0 over the next five runs.
  - Also: README.md
  - Category: pipeline
  - Added: 2026-11-09

  ## The scenarios gate counts a name found anywhere under test/

  - Where: `gate_scenarios` in `tools/gates.sh` line 300 at 3895e21. Periodic quality advisory. Queue item `implement-contracts-c`.
  - Why it matters: a scenario passes when its name appears, in any case, as a substring of any file under `test/`, snapshots included, so a short name counts as tested by coincidence.
  - Fix outline: match the name only in `.rb` test files and as a whole label or comment.
  - Category: pipeline
  - Added: 2026-11-09

  ## The docs and scenarios gates misjudge their inputs

  - Where: `tools/gates.sh` line 250 (`gate_docs` defines `stays` inside its body), line 238 against 262 (two overlapping CLAUDE.md checks, one excused cause printing two FAIL lines), line 288 (`gate_scenarios` accepts a name found anywhere under `test/` or in `tools/tools_test.sh` fixtures, or as a substring). Periodic quality at 8d8832f, queued in `content-gate-gaps`.
  - Why it matters: a scenario with no proving test passes when a fixture holds its words, and a proposal's excuse line is refused by the older check.
  - Fix outline: define helpers at top level; fold the two CLAUDE.md checks into one; match a scenario only as a whole label or comment outside the fixtures, with cases.
  - Also: CLAUDE.md, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-10

  ## gate_records reads its review commit unchecked

  - Where: `tools/gates.sh:436`. Periodic quality.
  - Why it matters: every other gate checks a run-state commit as hex and passes `--end-of-options`.
  - Fix outline: the same check as `gate_stages`. Queue item `content-gate-gaps`.
  - Category: pipeline
  - Added: 2026-11-10

  ## The content gates drop the scanner's exit status

  - Where: `report()` in `tools/gates.sh:189` (also 197 and 491) and `tools/docs_lint.sh:79`. Quality advisory of `url-email-guard`.
  - Why it matters: `report()` reads only the scanner's output, so a scanner error (exit 2 from `mktemp`, `awk`, or a missing file) leaves the content, pr-body, and docs content checks printing ok, while `tools/pr_scan.sh` does check the status.
  - Fix outline: keep the scanner's status (run it into a variable, not through `sort` in a pipeline) and call `bad()` when it is 2, with a `tools/tools_test.sh` case. Queue item `content-gate-gaps`.
  - Also: tools/docs_lint.sh, tools/pr_scan.sh, tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-10

  ## The content gate's header comment has a doubled close

  - Where: `tools/gates.sh:13`. Quality advisory of `url-email-guard`.
  - Why it matters: the header reads `a literal password or token); (tools/scan_text.sh); no commit adds`, a doubled close from the inserted line, which misreads.
  - Fix outline: write `a literal password or token), through tools/scan_text.sh; no commit adds`. Queue item: backlog batches (comment wraps).
  - Also: tools/scan_text.sh
  - Category: pipeline
  - Added: 2026-11-10

  ## Trusted tooling reads origin/main through replace refs

  - Where: every read of `origin/main` by trusted tooling (the origin gate in `tools/gates.sh`, `tools/agent_guard.sh`, and the run state's base reads). Security Medium (5) of the `hooks-path-fix` review, not fixed by `remove-commit-hooks`.
  - Why it matters: a `refs/replace/` ref in the clone makes git return other objects for `origin/main`, so a check that trusts main's content can be shown content main never held.
  - Fix outline: set `GIT_NO_REPLACE_OBJECTS=1` wherever trusted tooling reads `origin/main`, and refuse `refs/replace` in the origin gate and the guard, each with a `tools/tools_test.sh` case. Queue item `guard-lows`.
  - Also: tools/agent_guard.sh, tools/tools_test.sh
  - Category: security
  - Added: 2026-11-11

  ## Small tidy-ups found at bd86828

  - Where: dead code at `tools/gates.sh:79` and `tools/docs_lint.sh:23` (`TAB`), `carat/domain/options.rb:93` (`KEYHINTS_DELAY`), `carat/use_cases/ex/ex_table.rb:56` (`@index` never read); stale comments at `tools/docs_lint.sh:12` and :27, `carat/use_cases/plugins/ui_requests.rb:112`; the variable `report` shadowing the function at `tools/docs_lint.sh:67`; per-call tallies in instance variables at `carat/use_cases/history/walk_history.rb:32`; `carat/use_cases/repeat_last.rb:49` resets `replaying` without `ensure`; `carat/use_cases/plugins/plugin_host.rb:78` builds a second `ResolveInside` outside `EditorAssembly`; `carat/use_cases/plugins/plugin_events.rb:142` queues an unwanted resize event; `carat/domain/syntax_cache.rb:159` repeats `start_of`; `tools/spec_validate.sh:129` erases the first failed preview. Periodic quality.
  - Why it matters: each is a second way to do one thing, a rule of CLAUDE.md, or a lost diagnostic.
  - Fix outline: fix each in the batch of its domain, with a row where behavior changes. Queue item: backlog batches.
  - Also: tools/docs_lint.sh, carat/domain/options.rb, carat/use_cases/ex/ex_table.rb, carat/use_cases/plugins/ui_requests.rb, carat/use_cases/history/walk_history.rb, carat/use_cases/repeat_last.rb, carat/use_cases/plugins/plugin_host.rb, carat/use_cases/plugins/plugin_events.rb, carat/domain/syntax_cache.rb, tools/spec_validate.sh, CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-11

  ## delivery-speed quality advisory at tools/gates.sh:489

  - Where: `tools/gates.sh:489`. Delivery review of `delivery-speed` (quality advisory) at 2dcfd3d.
  - Why it matters: the session-line pattern refuses any word session followed by a colon anywhere in a line, such as a Notes sentence about the next session:, a false refusal of a valid body.
  - Fix outline: anchor it to a line start, as in ^ *(claude-)?session([ _-]?(id.
  - Category: pipeline
  - Added: 2026-11-11

  ## delivery-speed quality advisory at tools/gates.sh:35

  - Where: `tools/gates.sh:35`. Delivery review of `delivery-speed` (quality advisory) at 2dcfd3d.
  - Why it matters: the header still says the stages gate requires every canonical stage from CHECK_STAGES, while stage_list now reads FAST_STAGES first.
  - Fix outline: say FAST_STAGES, else CHECK_STAGES.
  - Category: pipeline
  - Added: 2026-11-11

  ## The records-only path list is kept by hand in three places

  - Source: quality review of sprints-gate, advisory.
  - Location: tools/gates.sh:113 (`settled_at`), tools/run_state.sh:223 (`TEST_ONLY`), tools/ci_scope.sh:45 (`documentation()`).
  - Why: one clear way: the records-only path list now differs between `settled_at` (with docs/sprints.tsv) and `TEST_ONLY` and `documentation()` (without it), three hand-kept copies of one list that drift, so a groom write is not treated alike by the gates, the stage carry, the fix scope, and CI.
  - Fix: name the planning-records pattern once and use it in all three, or add docs/sprints.tsv to `TEST_ONLY` and `ci_scope` in a follow-up.
  - Also: tools/run_state.sh, tools/ci_scope.sh, docs/sprints.tsv
  - Category: pipeline
  - Added: 2026-11-12

  ## Findings of sprints-gate after its package step

  - security Low (3) tools/gates.sh:113 settled_at exempts any edit to docs/sprints.tsv, not only an appended row, so after the review a commit could rewrite the last sprint row's 'last' column. That moves sprint_base in tools/run_state.sh sprint_state and shrinks the combined diff the sprint-end security review covers. Each change keeps its own security review, and the PR scan still reads the edit.; 
  - Also: docs/sprints.tsv, tools/run_state.sh
  - Category: security
  - Added: 2026-11-12

  ### The gates split file lists on spaces

  - Location: tools/gates.sh:224 and :299 (sprint-4 sweep, quality advisory).
  - Why: the snapshots and scenarios loops split paths on spaces, so the scenarios gate skips a delta spec whose path holds one and fails open.
  - Fix: read paths line by line as gate_content does.
  - Category: pipeline
  - Added: 2026-11-14

  ### The merge gate and resume trust review records branch code can write

  - Location: tools/gates.sh:415, tools/run_state.sh:610 (sprint-8 sweep, security Medium (6)); queued in `gate-object-pin`.
  - Why: gate_passed and the resume read run-state review records that executed branch code can write, and the check clone links back into the project through tmp/.toolchain.
  - Fix: keep review records where branch code cannot write them (a workflow-held key, a signed record, or check runs the workflow posts), verify them in the gate and the resume, and drop the link back.
  - Also: tools/run_state.sh
  - Category: security
  - Added: 2026-11-16

  ### The docs gate holds two rules for one agent-file case
  - Location: tools/gates.sh:260-263 and 286-290
  - Why: an added or removed agent, command, or workflow file needs a CLAUDE.md change without the proposal escape at 260, while 286-290 accepts "- CLAUDE.md: unchanged, REASON" for every change of the same files. Folded into tools-docs-tidy.
  - Fix: drop the process part of 260-263 and let process_change decide, keeping target_change for the README check.
  - Also: CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-17

  ### gates.sh's header misstates the stages source

  - Location: tools/gates.sh:39, :355 (sweep, quality).
  - Why: the header says CHECK_STAGES while stage_list reads FAST_STAGES first.
  - Fix outline: say STAGES, else FAST_STAGES, else CHECK_STAGES.
  - Category: pipeline
  - Added: 2026-11-17

  ### gate_pushes passes a non-numeric count

  - Location: tools/gates.sh:397 (sweep, quality).
  - Why: -gt on a non-numeric pushes, ci_fixes, or review_fixes errors and the gate prints ok.
  - Fix outline: refuse a value that is not digits.
  - Category: pipeline
  - Added: 2026-11-17

  ### groom_row reads the shared sprint marker, refusing a records row merged from main (quality, behavior cost)
  - Location: tools/gates.sh:128
  - Why: groom_row reads the marker in the shared build/plan, so a lane that merged main's records-only sprint row after its reviews has it refused once the planner writes the next sprint's marker, and a review re-runs needlessly.
  - Fix: accept a sprint row already on BASE (brought by a merge from main), or name the cost in the design's Risks.
  - Category: pipeline
  - Added: 2026-11-17

  ### Tools gates fail open on edge inputs (sprint-14 sweep quality)

  - Location: tools/gates.sh:333 (gate_cases: one expect line anywhere satisfies every changed script); tools/gates.sh:266 (has() matches a path as a regex); tools/open_pr.sh:123 (WAIT_STEP 0 loops forever); tools/metrics.sh:71 (measure reports a stale file with status 0).
  - Why: each check passes or hangs on an input it should refuse.
  - Fix outline: an expect line naming each changed script, grep -F, a positive step, die on a failed write; tools-test cases. Queued in `tools-fail-open`.
  - Also: tools/open_pr.sh, tools/metrics.sh
  - Category: pipeline
  - Added: 2026-11-17

  ### Shell helpers are copied across four tools scripts (sprint-14 sweep quality)

  - Location: tools/gates.sh:86 (bad, ok), tools/docs_lint.sh:37, tools/ci_scope.sh:65 (hex), the log pipeline of tools/gates.sh:222 in tools/pr_scan.sh:49.
  - Why: duplication; a fix to one copy misses the others.
  - Fix outline: keep the helpers once in tools/rules.sh and the pipeline behind one scan_text.sh option; a rules.sh edit lands alone first. Queued in `tools-docs-tidy`.
  - Also: tools/docs_lint.sh, tools/ci_scope.sh, tools/pr_scan.sh, tools/rules.sh
  - Category: pipeline
  - Added: 2026-11-17

  ## Two defects are recorded twice in the backlog

  - Location: docs/backlog.md:7470 (duplication), with :7380, :7375, and :7476.
  - Why: the folded merge-record-check findings and the groomed sprint-14 entries record the same two defects twice: 'groom_row trusts history rows the branch can append after review' (:7380) against 'groom_row compares newline-stripped rows and trusts untracked inputs' (:7470), both at tools/gates.sh:131, and 'squash_commit falls back to HEAD' (:7375) against 'merged_at without a pr accepts any ancestor of HEAD' (:7476).
  - Fix: fold each pair into one entry at the next grooming (backlog-dups), keeping the sprint-14 wording and the security Low (4) rating.
  - Category: security
  - Added: 2026-11-17

  ### Findings gate docs say BASE where the code uses the fork point
  - Location: tools/gates.sh:29, :505, :524
  - Why: the usage line says headings at BASE, the gate_findings comment mixes the fork point with BASE..HEAD, and the failure message says present at the base, while the code reads the fork point and fork..HEAD
  - Fix: say the fork point of BASE and HEAD and fork..HEAD in all three
  - Category: pipeline
  - Added: 2026-11-19

  ### Comment drift (sprint-20 review quality, gates.sh:30)

  - Location: `tools/gates.sh:30`
  - Why: comment drift: the header says the findings gate compares headings 'at BASE', but gate_findings compares the merge-base fork point (line 517), and its comment line 505 overruns the wrap
  - Fix: name the fork point in the header and rewrap lines 504 to 509
  - Category: pipeline
  - Added: 2026-11-19

  ### tools/gates.sh:595: pre-push runs the static gates without gate_attribution, though the (sprint-22 sweep quality)

  - Location: `tools/gates.sh:595`
  - Why: pre-push runs the static gates without gate_attribution, though the usage (line 62) says pre-push is origin, static, security, stages
  - Fix: call gate_attribution in pre-push, or reword the usage
  - Category: pipeline
  - Added: 2026-11-20

  ### tools/gates.sh:43: the usage says stages reads STAGES else CHECK_STAGES while (sprint-22 sweep quality)

  - Location: `tools/gates.sh:43`
  - Why: the usage says stages reads STAGES else CHECK_STAGES while stage_list (line 374) prefers FAST_STAGES, and line 46 says pushes allows one push plus one per CI fix and one review fix, omitting the main-moved and text pushes gate_pushes counts
  - Fix: update both usage lines
  - Category: pipeline
  - Added: 2026-11-20

  ### tools/gates.sh:340: the comment says the cases gate works per script (sprint-22 sweep quality)

  - Location: `tools/gates.sh:340`
  - Why: the comment says the cases gate works per script, but gate_cases accepts one added expect line anywhere in tools_test.sh for every changed script
  - Fix: reword the comment, or require an added case naming each changed script
  - Category: pipeline
  - Added: 2026-11-20

  ### INSTRUCTION_RECORDS_RE is defined twice beside the rules file both scripts source (`review-trust-lows` quality advisory)
  - Location: `tools/gates.sh:117`, `tools/run_state.sh:465`, `tools/tools_test.sh` ("rules: the instruction records are the gates'"), `tools/rules.sh:69`
  - Why: the same pattern lives in two scripts that both source `tools/rules.sh`, held equal only by a test, so a later edit of one copy is a test failure rather than one edit; this change may not edit `tools/rules.sh`, the merge gate's own rules.
  - Fix: in a separate rules change landing first, alone, move `INSTRUCTION_RECORDS_RE` beside `RECORDS_RE` in `tools/rules.sh`, drop the two copies and the equality test.
  - Merged: ### INSTRUCTION_RECORDS_RE is defined twice and held equal by a test (review-trust-lows quality advisory, raised twice)
  - Location: tools/gates.sh:117 and tools/run_state.sh:465 (also reported at :466)
  - Why: both scripts source tools/rules.sh, yet each keeps its own copy of the line, held equal only by the tools-test case "rules: the instruction records are the gates'", so one rule has two homes.
  - Fix: in a separate tools/rules.sh change landing first and alone, move INSTRUCTION_RECORDS_RE beside RECORDS_RE in tools/rules.sh, drop both copies and the equality test.
  - Also: tools/run_state.sh, tools/tools_test.sh, tools/rules.sh
  - Category: pipeline
  - Added: 2026-11-21

  ### Queue edits after a security pass reach the next brief unreviewed (sprint-24 review security Low (3))

  - Location: `tools/gates.sh:117`, `tools/run_state.sh:466`
  - Why: INSTRUCTION_RECORDS_RE names only `docs/goals.md`, so a commit after the security pass that edits only a `docs/queue-*.md` line merges under the earlier review, and the line reaches the next contributor as instructions nobody reviewed.
  - Fix: add the lane queues' item lines to the instruction records, or re-review a queue-only diff with the scanner and a light review; a tools-test case fails before the fix.
  - Also: tools/run_state.sh, docs/goals.md
  - Category: security
  - Added: 2026-11-21

  ### TAB is set and unused in two scripts (sprint-24 sweep quality)

  - Location: `tools/gates.sh:85`, `tools/docs_lint.sh:35`
  - Why: dead lines.
  - Fix: delete both.
  - Also: tools/docs_lint.sh
  - Category: pipeline
  - Added: 2026-11-21

  ### The gates usage header misstates stages and pushes (sprint-24 sweep quality)

  - Location: `tools/gates.sh:44`, `:47`, `:385`
  - Why: stage_list reads FAST_STAGES first, and gate_pushes also allows the main-moved and pull request text pushes.
  - Fix: update both entries.
  - Category: pipeline
  - Added: 2026-11-21

  ### The gate_cases comment asks a case per script (sprint-24 sweep quality)

  - Location: `tools/gates.sh:351`
  - Why: the gate passes on one expect line for any number of changed scripts.
  - Fix: reword to the one-case rule, or check per script.
  - Category: pipeline
  - Added: 2026-11-21

  ### The gates accept a tracked symbolic link under the records-only paths
  - Location: tools/gates.sh, tools/rules.sh (RECORDS_RE, docs/backlog/.+\.md$)
  - Why: file_entries now refuses to write through a symbolic link under docs/backlog/, but a commit adding such a link still lands as records-only after the security review was recorded; another writer of those paths (plan-apply, history) could follow it.
  - Fix: have the merge gates refuse a tracked symbolic link (git ls-files -s mode 120000) under the RECORDS_RE paths, in a rules change of its own since it edits tools/rules.sh or the gate reading it.
  - Also: tools/rules.sh
  - Category: pipeline
  - Added: 2026-11-21

  ### The gates header and comments disagree with the code at tools/gates.sh:64 (sprint-28 sweep quality, notes 46, 47)

  - Location: tools/gates.sh:47, :50, :64, :352, :607
  - Why: pre-push is said to run attribution (it does not); stages names CHECK_STAGES though FAST_STAGES is read first; pushes omits main-moved and text; gate_cases passes on one expect line however many scripts changed.
  - Fix: align the header and comment with the code, or add gate_attribution to pre-push and require a case per changed script.
  - Category: pipeline
  - Added: 2026-11-22

  ### gate_records passes a run-state value to git rev-parse unchecked at tools/gates.sh:503 (sprint-28 sweep quality, note 59, security point unexamined)

  - Location: tools/gates.sh:503
  - Why: unlike the other gates it checks neither hex form nor end-of-options before rev-parse.
  - Fix: refuse a non-hex value and pass `--end-of-options`; for the security reviewer to judge.
  - Category: pipeline
  - Added: 2026-11-22

  ### The findings gate still trusts a plain entry's gone, duplicate, and merged plan lines
  - Location: tools/gates.sh:carrier_unproven
  - Why: a plain (non-security) entry removed from docs/findings/ passes when the local plan's groom.txt holds any gone, duplicate, or merged line for its heading, or a bare "- Merged:" line names it; groom's proofs of those kinds (paths gone at HEAD, a location named by another heading) need the entry in the backlog, which no longer stands after groom, so the gate cannot repeat them. A contributor-written plan line can still delete a plain entry. Security entries are covered: they leave only by a verified listed or fixed line or a merged line under a security entry holding the body.
  - Fix: have groom write the proof it checked (the paths held, the location named) beside each removal into a tracked record, such as the sprint's row file, and let the gate compare it, or file removed plain entries' headings in the pull request's archived change so the gate reads tracked text only.
  - Category: pipeline
  - Added: 2026-11-22

  ### The carrier allowance of the findings gate takes proof that groom itself would refuse
  - Location: tools/gates.sh carrier_unproven (the `- Merged:` and groom.txt branches)
  - Why: security Low (4). A carrier contributor can delete a security finding by adding a bare `- Merged: ### HEADING` line under any backlog entry, or by writing a `listed x ### HEADING` or `fixed x ### HEADING` line into build/plan/groom.txt, which the guard leaves writable; groom itself would refuse both. This change's task 4.6 already requires a security entry's `- Merged:` line to sit under a security entry with its body after it and hands `listed` and `fixed` lines to `groom-proof`; what remains is that the plan file is still a local file the contributor can write.
  - Fix: accept a groom.txt line only after the checks groom applies (for listed, a sprint change whose item lists the heading; for fixed, a commit in the sprint's range that touches the entry), or rely on the docs/backlog evidence at HEAD alone and stop reading the local plan file.
  - Category: security
  - Added: 2026-11-22

  ### carrier_unproven accepts a removed entry whose bare heading stands anywhere under docs/backlog
  - Location: tools/gates.sh carrier_unproven (near line 647)
  - Why: security Low (4). A carrier contributor can add only the `### HEADING` line to a backlog file and delete the entry's body and severity from docs/findings, and the gate passes; the merged_security_kept check requires the body for the merged form only.
  - Fix: for a security entry filed under its heading, require the same body check as merged_security_kept: the entry's non-heading lines (its Why, Location, and severity) must stand under that heading in docs/backlog at HEAD, else the entry is unproven.
  none
  - Category: security
  - Added: 2026-11-22

  ### The findings gate files a security entry by its heading alone at tools/gates.sh:662 (sprint-30 review security Low (6))

  - Location: tools/gates.sh:662 (carrier_unproven)
  - Why: the findings gate lets a branch carrying the sprint's groom row remove a docs/findings security entry when only its heading line stands anywhere under docs/backlog/, since carrier_unproven runs the heading check before the SECURITY_MARK check; a misled contributor can delete a High finding and add its bare heading to any backlog file, and its severity, location, and fix are lost, as nothing else gates docs/backlog.
  - Fix: run the security check first; count a security entry as filed only when its heading and its body lines stand under one security entry at HEAD (as merged_security_kept checks for Merged lines), else require a proven listed or fixed groom line; accepted when a tools-test case filing a security heading without its body is refused.
  - Category: security
  - Added: 2026-11-23

  ### groom_row chains [ -z row_ok ] || test || at tools/gates.sh:172 (sprint-30 sweep quality, note 18)

  - Location: tools/gates.sh:172
  - Why: groom_row chains [ -z row_ok ] || test || row_ok= three times, which reads as cleverness
  - Fix: an if chain that sets row_ok once, the temporary files removed after it
  - Category: pipeline
  - Added: 2026-11-23

  ### the tools/gates.sh entry lists every gate but findings (gate_findings, gates.sh:552 at docs/codebase-map.md:51 (sprint-32 sweep quality, note 19)
  - Location: docs/codebase-map.md:51
  - Why: the tools/gates.sh entry lists every gate but findings (gate_findings, gates.sh:552: findings append-only, a groom carrier's removals proven by carrier_unproven, groom_removals, and merged_security_kept), which the static, pre-push, and merge groups all run
  - Fix: add the findings gate and its helpers to the entry
  - Merged: sprint-32 sweep note 55, the same finding
  - Category: quality
  The queue part, Pool item 6 of docs/queue-backlog.md, whole as it stood: "6. `sprint-29-lows` (T1 security Lows (6), (5), (4), estimated medium, critical a tools/gates.sh); `design-drift-sync` (T2 user request, docs, estimated small): `docs/design.md` sections 3 and 7, `docs/compatibility.md:527`." (only `sprint-29-lows` moves; `design-drift-sync` stays as item 6). Its fuller wording (5a517e3): "2. `sprint-29-lows` (T1 security Lows (6), (5), (4), estimated medium, critical a tools/gates.sh): its 6 headings at 9df178c; "### The findings gate files a security entry by its heading alone at tools/gates.sh:662 (sprint-30 review security Low (6))"; sprint-30 sweep note 1 (runner review and phase, `agent_guard.sh:707`)." Its 6 headings: "### The runner profile records any phase or review (sprint-29 review security Low (5))", "### groom's fixed proof takes a commit of the carrying branch (sprint-29 review security Low (4))", "### groom and groom_proof copy the fixed proof (sprint-29 review quality)", "### runner:note repeats read:note's refusal (sprint-29 review quality)", "### groom-proof checks a carrier's plan line against evidence the carrier controls", "### The carrier allowance of the findings gate takes proof that groom itself would refuse"; the two groom proof headings left with the v1 removal, the others are entries of task 1 and of this task.

## Task 3: The CI scope's backlog is triaged and its live entries fixed

- Source: docs/backlog/tools/ci_scope.sh.md (24 entries); the `tools/ci_scope.sh:99` part of docs/queue-backlog.md Pool item 9, `ci-trust-lows`, and sweep 51 of Pool item 3, `tools-lows-c` (both lines narrowed, not moved)
- Heading: ## The CI scope script word-splits the changed paths; ## The CI scope reads a moved code file by its new path; ## The CI scope asks the same API twice; ### ci_scope.sh lost its executable bit (`ci-time` quality advisory); ### Redundant parameter defaults in ci_scope.sh (`ci-time` quality advisory); ## records-once quality advisory at tools/ci_scope.sh:8; ### Stop glob expansion of changed paths in tools/ci_scope.sh:95; ### Read changed paths without splitting in tools/ci_scope.sh:96; ### Query the commit's pull request once in tools/ci_scope.sh:76; ### Keep the case pattern for the sha test in tools/ci_scope.sh:107; ### ci_scope asks the same pull request query twice; ### ci_scope.sh answer comment overruns its wrap and omits the tools line; ### An orphan line in the ci_scope.sh Environment comment; ### ci_scope.sh splits path lists on blanks; ### ci_scope.sh fetches one pull request twice; ### ci_scope.sh answer comment overruns its wrap; ### ci_scope.sh splits changed paths at whitespace; ### ci_scope.sh repeats its API calls; ### ci_scope.sh loops over unquoted paths and asks gh twice (sprint-16 sweep quality); ### ci_scope splits changed paths on whitespace and globs (sprint-24 sweep quality); ### ci_scope calls the same pulls endpoint twice (sprint-24 sweep quality); ### ci_scope.sh repeats two API queries at tools/ci_scope.sh:80 (sprint-28 sweep quality, notes 12, 51); ### the changed paths are iterated unquoted (for path in changed at tools/ci_scope.sh:99 (sprint-32 sweep security Low (3), note 3); ### the push branch calls gh api repos/REPO/commits/SHA/pulls twice (lines 80 at tools/ci_scope.sh:80 (sprint-32 sweep quality, note 51)
- Where: tools/ci_scope.sh:1 to :126 (126 lines at da5159e, unchanged by the v1 removal), :42 (answer), :62 (digits), :65 (hex), :72 (GREEN_LOOKUPS), :80 (the push branch's two lookups), :95 to :99 (the unquoted loop over the changed paths); the entries cite :1 to :119, every one inside the file, though the file changed since several were written; .github/workflows/ci.yml (the caller); tools/rules.sh:65 (RECORDS_RE); tools/tools_test.sh:81 to :323 (the ci_scope cases)
- Accepted when: each of the 24 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base (the run state, records-only lanes) closed as gone, naming the v1 removal (2573b13, #343); every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row in the ci_scope section that fails before its fix, the security entries first (the changed paths word-split and glob-expanded, a moved code file read by its new path); two headings recording one defect fixed once, the other closed as its duplicate; `make check-stage S=tools-test` and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/tools/ci_scope.sh.md (24):
  ## The CI scope script word-splits the changed paths

  - Where: `tools/ci_scope.sh` (line 66, the unquoted `for path in $changed`, over `git diff --name-only`). Low (3) finding of the periodic security review at 6ea61b1, and Low (5) finding of the security review of `untrusted-config-limits`; queued in `pipeline-hardening`.
  - Why it matters: the loop splits names on spaces and expands glob characters, so a pull request whose changed paths contain them, such as `a.md .claude/x`, can make a change to code read as documentation only and CI skips `spin check`.
  - Fix outline: read `git diff --name-only -z` into a `while read` loop with `IFS` unset and `set -f`, quote `"$path"`, and add a `tools/tools_test.sh` case with a spaced path and one with a glob character.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-03
  - Merged: ### PR-controlled file names are word-split and glob-expanded in for at tools/ci_scope.sh:99 (sprint-26 sweep security Low (4), note 17)
  - Location: tools/ci_scope.sh:99
  - Why: PR-controlled file names are word-split and glob-expanded in for path in $changed (and $since at 123), so a path with spaces or glob characters is classified by fragments or by other files' names when deciding to skip the checks
  - Fix: set -f and read the names line by line (while IFS= read -r path), or use git diff -z
  - Merged: ### the loops over changed (and since at line 123) at tools/ci_scope.sh:99 (sprint-30 sweep security Low (2), note 4)
  - Location: tools/ci_scope.sh:99
  - Why: the loops over changed (and since at line 123) word-split and glob-expand pull request paths; examined: a name with a space, a glob, or a newline splits into or quotes as a code word, or keeps a .rb ending, so no code path reads as documentation and no scope bypass was found
  - Fix: read the paths with while IFS= read -r for robustness
  - Merged: ### for path in $changed (and line 123, $since) splits at tools/ci_scope.sh:99 (sprint-30 sweep quality, note 17)
  - Location: tools/ci_scope.sh:99
  - Why: for path in $changed (and line 123, $since) splits paths on whitespace and expands globs, so a changed path with a space or a glob character is judged in pieces
  - Fix: set -f with IFS set to a newline, or read the list with while IFS= read -r path; lines 80 and 81 also call gh api commits/SHA/pulls twice, fix: one call printing both fields
  - Merged: ### the unquoted for loops over changed (:99) and since at tools/ci_scope.sh:99 (sprint-30 sweep quality, note 55)
  - Location: tools/ci_scope.sh:99
  - Why: quoting: the unquoted for loops over changed (:99) and since (:123) split the git path list on spaces and expand glob characters, so a path holding a space is judged by its pieces
  - Fix: read the list line by line with while IFS= read -r path, or set -f with IFS a newline (a possible security point, unexamined here)

  ## The CI scope reads a moved code file by its new path

  - Where: the documentation-only test of `tools/ci_scope.sh` (line 62), which uses `git diff --name-only` with rename detection on. Periodic security Low (5) at 8c340cd.
  - Why it matters: a pull request that only moves code files to a Markdown or `openspec/` path is listed by the new paths, so CI skips `spin check`, and the push to `main` then skips it as a passed head.
  - Fix outline: list the paths without rename detection, together with the fix of the entry "The CI scope script word-splits the changed paths", and add a `tools/tools_test.sh` case. Queued in `ci-hardening`.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-04

  ## The CI scope asks the same API twice

  - Where: the push branch of `tools/ci_scope.sh` lines 47 and 48 at b0dd342. Periodic quality. Queued in `ci-hardening`. At 38628bb the header also omits `docs/metrics.tsv` (`tools/ci_scope.sh` lines 8 and 95, periodic quality), still at 7711421 (header lines 8 to 12, note 47).
  - Why it matters: two calls for one commit's head and number double the rate-limited requests and can disagree.
  - Fix outline: one call printing both fields, read once.
  - Raised again as "ci_scope asks for the same pull request twice": Where: `tools/ci_scope.sh:50` and `:51`. Periodic quality. Raised again at be4b63a (owner `check-skip`). Why it matters: two calls for the head and the number can disagree. Fix outline: one call printing both fields. Queue item `ci-hardening`.
  - Raised again as "The CI scope fetches one answer twice": Where: `tools/ci_scope.sh:50-51` (two calls fetch the same commit's pull request). Periodic quality at bd86828. Why it matters: CI time and API calls. Fix outline: one call read into both values. Queue item `ci-time`.
  - Category: pipeline
  - Added: 2026-11-07

  ### ci_scope.sh lost its executable bit (`ci-time` quality advisory)

  - Location: `tools/ci_scope.sh:1`.
  - Why it matters: the file mode goes from 100755 to 100644, which the change does not mention.
  - Fix outline: restore the executable bit, or name the change in a proposal.
  - Category: pipeline
  - Added: 2026-11-11

  ### Redundant parameter defaults in ci_scope.sh (`ci-time` quality advisory)

  - Location: `tools/ci_scope.sh:85` and `tools/ci_scope.sh:92`.
  - Why it matters: the `${PR:-}` and `${HEAD_SHA:-}` defaults are redundant after the guard at line 82.
  - Fix outline: use `$PR` and `$HEAD_SHA`.
  - Category: pipeline
  - Added: 2026-11-11

  ## records-once quality advisory at tools/ci_scope.sh:8

  - Location: tools/ci_scope.sh:8 and line 46.
  - Why: the header still describes skippable documentation as Markdown and openspec/.claude files, not the shared RECORDS_RE list (docs/metrics.tsv, docs/sprints.tsv), and line 46 writes the records test as a double negation (! grep || return 0).
  - Fix outline: name RECORDS_RE in the header and write printf | grep -q -E ... && return 0.
  - Also: docs/sprints.tsv
  - Category: pipeline
  - Added: 2026-11-12

  ### Stop glob expansion of changed paths in tools/ci_scope.sh:95

  - Location: tools/ci_scope.sh:95 and tools/ci_scope.sh:119, the loops over `$changed` and `$since` (security Low, confidence 4, existing code).
  - Why: the unquoted path lists get word splitting and wildcard expansion, so a fork pull request can add a code file named like a wildcard (for example `docs/[a-z]*`) that expands to existing documentation; the scope step then answers run=false and the required spin check passes without running the tests.
  - Fix: run `set -f` before the loops (or read `git diff --name-only -z` and handle each NUL-separated path), and add a tools-test case with a wildcard path asserting run=true.
  - Category: security
  - Added: 2026-11-14

  ### Read changed paths without splitting in tools/ci_scope.sh:96

  - Location: tools/ci_scope.sh:96, `for path in $changed` (quality advisory, pre-existing in the touched script).
  - Why: a path with glob characters (`notes[.]md` beside `notes.md`) expands against the checkout and a path with spaces splits, which can count a code file as documentation and skip the tests.
  - Fix: `set -f` before the loops, or read the paths with `while IFS= read -r path`.
  - Category: pipeline
  - Added: 2026-11-14

  ### Query the commit's pull request once in tools/ci_scope.sh:76

  - Location: tools/ci_scope.sh:76 (quality advisory, duplication).
  - Why: the same endpoint `repos/$REPO/commits/$SHA/pulls` is called twice for head.sha and number, doubling the request and letting the two answers disagree.
  - Fix: one call with `--jq '.[0] | "\(.head.sha) \(.number)"'`, split and validated once.
  - Category: pipeline
  - Added: 2026-11-14

  ### Keep the case pattern for the sha test in tools/ci_scope.sh:107

  - Location: tools/ci_scope.sh:107 (quality advisory, simplicity).
  - Why: `[ -n "$(hex "$sha")" ]` replaces an in-process case test with a command substitution per listed sha only to test a pattern.
  - Fix: keep the case pattern there, or give the filters a predicate form for checks that need no value.
  - Category: pipeline
  - Added: 2026-11-14

  ### ci_scope asks the same pull request query twice

  - Location: tools/ci_scope.sh:78. Sprint-6 sweep, quality advisory. Queue item `ci-scope-quoting`.
  - Why: two identical gh api calls read the head sha and the number.
  - Fix outline: one call printing both, split with read.
  - Category: pipeline
  - Added: 2026-11-15

  ### ci_scope.sh answer comment overruns its wrap and omits the tools line

  - Location: tools/ci_scope.sh:31
  - Why: the answer comment line runs far past the file's 72-column wrap and the next line still says GITHUB_OUTPUT keeps one run= and one reason= line, not the new tools= line.
  - Fix: rewrap it and name the three lines.
  - Category: pipeline
  - Added: 2026-11-16

  ### An orphan line in the ci_scope.sh Environment comment

  - Location: tools/ci_scope.sh:31
  - Why: the Environment comment leaves an orphan line '# a pull request' after the CACHED insertion (quality advisory, ci-time-tidy-b).
  - Fix: reflow the paragraph.
  - Category: pipeline
  - Added: 2026-11-16

  ### ci_scope.sh splits path lists on blanks

  - Location: tools/ci_scope.sh:99 and :123 (sprint-8 sweep, quality); queued in `ci-scope-quoting`.
  - Why: `for path in $changed` splits and globs, so a path with a space is judged piece by piece and can skip the checks.
  - Fix: read the lists line by line with `while IFS= read -r path`, or set -f and a newline IFS around the loops.
  - Category: pipeline
  - Added: 2026-11-16

  ### ci_scope.sh fetches one pull request twice

  - Location: tools/ci_scope.sh:80 (sprint-8 sweep, quality); queued in `ci-scope-quoting`.
  - Why: two identical gh api calls on the commit's pulls fetch the head sha and the number separately.
  - Fix: one call whose jq prints both fields, split with read.
  - Category: pipeline
  - Added: 2026-11-16

  ### ci_scope.sh answer comment overruns its wrap

  - Location: tools/ci_scope.sh:42 and :30 (sprint-8 review, quality); queued in `ci-scope-quoting`.
  - Why: the answer line runs to 110 columns and the Environment comment breaks mid-sentence.
  - Fix: rewrap both comment blocks.
  - Category: pipeline
  - Added: 2026-11-16

  ### ci_scope.sh splits changed paths at whitespace

  - Location: tools/ci_scope.sh:98, :118 (sweep, quality).
  - Why: for path in $changed and $since are unquoted, so a path is split and its globs expanded; a path whose pieces each look like documentation skips the CI checks (fails open).
  - Fix outline: set -f and a newline IFS around both loops, or while IFS= read -r path.
  - Category: pipeline
  - Added: 2026-11-17

  ### ci_scope.sh repeats its API calls

  - Location: tools/ci_scope.sh:80, :81, :84, :117 (sweep, quality).
  - Why: the commits pulls call runs twice and the spin check-runs query twice.
  - Fix outline: one call printing both fields and a spin_passed helper.
  - Category: pipeline
  - Added: 2026-11-17

  ### ci_scope.sh loops over unquoted paths and asks gh twice (sprint-16 sweep quality)

  - Location: tools/ci_scope.sh:99 and :123 (for path in $changed, $since), :80 (two gh calls for repos/REPO/commits/SHA/pulls).
  - Why: the unquoted loop splits on spaces and expands globs in changed paths, failing safe but in the shape the tools avoid; the push path pays two API calls for one answer.
  - Fix outline: read the lines with while IFS= read -r, or set -f with a newline IFS as moved_change does; one gh call printing both fields. Pool item `ci-trust-gaps-b`.
  - Category: pipeline
  - Added: 2026-11-18

  ### ci_scope splits changed paths on whitespace and globs (sprint-24 sweep quality)

  - Location: `tools/ci_scope.sh:99`, `:123`
  - Why: `for path in $changed` splits on whitespace and expands globs without `set -f`, so a path is judged by its fragments.
  - Fix: read the names line by line with `while IFS= read -r path`.
  - Category: pipeline
  - Added: 2026-11-21

  ### ci_scope calls the same pulls endpoint twice (sprint-24 sweep quality)

  - Location: `tools/ci_scope.sh:80`
  - Why: one call for the head sha and one for the number.
  - Fix: one call whose jq prints both.
  - Category: pipeline
  - Added: 2026-11-21

  ### ci_scope.sh repeats two API queries at tools/ci_scope.sh:80 (sprint-28 sweep quality, notes 12, 51)

  - Location: tools/ci_scope.sh:80, :81, :84, :117
  - Why: the same commits/SHA/pulls call runs twice and the spin check-runs query twice.
  - Fix: one call printing number and head, split with set --; a spin_passed SHA helper.
  - Category: pipeline
  - Added: 2026-11-22
  - Merged: ### duplication: the push path calls gh api repos/REPO/commits/SHA/pulls twice at tools/ci_scope.sh:80 (sprint-26 sweep quality, note 46)
  - Location: tools/ci_scope.sh:80
  - Why: duplication: the push path calls gh api repos/REPO/commits/SHA/pulls twice, once for the head sha and once for the number
  - Fix: one call with --jq on .[0] printing both values, split into head and number
  - Merged: ### tools/ci_scope.sh:80: duplication: two gh api calls to the same commits/SHA/pulls (sprint-22 sweep quality)
  - Location: `tools/ci_scope.sh:80`
  - Why: duplication: two gh api calls to the same commits/SHA/pulls endpoint for the head sha and the number
  - Fix: one call whose jq prints both, split with read
  - Merged: ### the push path calls gh api on commits/SHA/pulls twice at tools/ci_scope.sh:80 (sprint-30 sweep quality, note 56)
  - Location: tools/ci_scope.sh:80
  - Why: duplication: the push path calls gh api on commits/SHA/pulls twice (:80 and :81), once for the head sha and once for the number
  - Fix: one call whose jq prints both, split with read


  ### the changed paths are iterated unquoted (for path in changed at tools/ci_scope.sh:99 (sprint-32 sweep security Low (3), note 3)
  - Location: tools/ci_scope.sh:99
  - Why: the changed paths are iterated unquoted (for path in changed and since at line 123), so each name is word split and glob expanded before documentation() classifies it, and a crafted name could be read as documentation fragments and skip the checks
  - Fix: read the names line by line with IFS set to a newline and set -f, or use git diff -z, and treat any quoted or unusual name as code
  - Merged: sprint-32 sweep note 50, the same finding
  - Category: security

  ### the push branch calls gh api repos/REPO/commits/SHA/pulls twice (lines 80 at tools/ci_scope.sh:80 (sprint-32 sweep quality, note 51)
  - Location: tools/ci_scope.sh:80
  - Why: the push branch calls gh api repos/REPO/commits/SHA/pulls twice (lines 80 and 81) for the head sha and the number
  - Fix: make one call that prints both fields and split them
  - Category: quality

## Task 4: The pull request tool's backlog is triaged against its trimmed steps and its live entries fixed

- Source: docs/backlog/tools/open_pr.sh.md (24 entries); the open_pr.sh:138 part of docs/queue-backlog.md Pool item 9, `tools-bugs` (the line narrowed, not moved)
- Heading: ## pr-on-push quality advisory at tools/open_pr.sh:43; ## pr-on-push quality advisory at tools/open_pr.sh:112; ## pr-on-push quality advisory at tools/open_pr.sh:180; ## pr-on-push quality advisory at tools/open_pr.sh:126; ### The branch types are written in three places (`sprint-1` review quality); ### One title and body equality helper in open_pr.sh (quality advisory); ### open_pr.sh's wait step, double read, and branch pattern; ### checks-and-pr-lows correctness: open_pr wait can replace a recorded pull request number; ### Scanner errors pass the text gates; ### Pull request finding counts are hand-written and checked after the push (closing-loop retro 11); ### Pull request finding counts are hand-written and checked after the push (closing-loop retro 11); ### Gh pr list/view/edit --head BRANCH also match a fork's pull request of (sprint-20 sweep security Low (5), open_pr.sh:196); ### A pull request's benchmark figure can compare different builds and sources; ### tools/open_pr.sh:132: WAIT_STEP=0 passes the [0-9]{1,3} check, and the wait loop (sprint-22 sweep quality); ### A fork's pull request on the pushed commit still delays a first push's wait; ### Pull request text claim check blocks a first pass (showtabline evidence for the package step's over-claim entry); ### WAIT_STEP is matched by [0-9]{1,3}, so 0 is accepted at tools/open_pr.sh:138 (sprint-26 sweep quality, note 44); ### open_pr.sh message skips the blank-line check at tools/open_pr.sh:186 (sprint-28 sweep quality, note 55); ### WAIT_STEP=0 passes the [0-9]{1,3} check, and the loop then at tools/open_pr.sh:137 (sprint-30 sweep quality, note 58); ### open_pr.sh matches is a whole-line match (grep -x) while at tools/open_pr.sh:77 (sprint-30 sweep quality, note 59); ## security Low: a fork's lone pull request can be recorded by wait; ## security Low (6): wait records a lone pull request without a scripted head-repository check (package, first); ## security Low (6): the merge hook does not check pullNumber or commit_title (package, second); ### WAIT_STEP passes the check [0-9]{1,3} with 0, and then wait at tools/open_pr.sh:138 (sprint-32 sweep quality, note 52)
- Where: tools/open_pr.sh:1 to :188 (188 lines at da5159e; 295 before the v1 removal (2573b13, #343), 243 after it, cut to 188 by the trim-guard-rename-workflow change (915da83, #344), which removed its write, message, and wait steps), :40 (BRANCH_RE), :41 (PR_MD_RE), :59 (gate_text), :70 (live_text), :76 (chomped); the entries cite :43 to :186 and :196 past its end, WAIT_STEP (:138 then) among them; tools/workflow.sh (the pr step that now writes pr.md); .github/workflows/open-pr.yml; tools/tools_test.sh:367 to :509 (the open_pr cases)
- Accepted when: each of the 24 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base (the write, message, and wait steps, WAIT_STEP, the merge hook, the run state) closed as gone, naming the v1 removal (2573b13, #343) or the trim-guard-rename-workflow change (915da83, #344); every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row in the open_pr section that fails before its fix, the security entries first (a fork's pull request matched by --head BRANCH; the merge hook's pullNumber and commit_title, now checked by tools/workflow_guard.sh:57 to :87, closed citing that line); two headings recording one defect fixed once, the other closed as its duplicate; `make check-stage S=tools-test` and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/tools/open_pr.sh.md (24):
  ## pr-on-push quality advisory at tools/open_pr.sh:43

  - Where: `tools/open_pr.sh:43`. Delivery review of `pr-on-push` (quality advisory) at e873e89.
  - Why it matters: BRANCH_RE takes no dot or nested slash while branch-push.yml fires on every type/** push, so a push of release/1.2.0 (the example in CLAUDE.md) turns open-pr red.
  - Fix outline: have read print nothing to open and exit 0 for a branch it does not take, or narrow the branch-push filter to match.
  - Also: CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-11

  ## pr-on-push quality advisory at tools/open_pr.sh:112

  - Where: `tools/open_pr.sh:112`. Delivery review of `pr-on-push` (quality advisory) at e873e89.
  - Why it matters: WAIT_STEP=0 passes the [0-9]{1,3} check and waited never grows, so wait polls origin forever.
  - Fix outline: match [1-9][0-9]{0,2}.
  - Category: pipeline
  - Added: 2026-11-11

  ## pr-on-push quality advisory at tools/open_pr.sh:180

  - Where: `tools/open_pr.sh:180`. Delivery review of `pr-on-push` (quality advisory) at e873e89.
  - Why it matters: the read-back looks the pull request up by branch name (gh pr view "$branch") instead of the URL gh pr create printed, so a branch with an earlier pull request can compare the wrong one.
  - Fix outline: keep the create output and pass that URL to both gh pr view calls.
  - Category: pipeline
  - Added: 2026-11-11

  ## pr-on-push quality advisory at tools/open_pr.sh:126

  - Where: `tools/open_pr.sh:126`. Delivery review of `pr-on-push` (quality advisory) at a2d4b6c.
  - Why it matters: wait counts only its sleeps toward SECONDS, not the up to 55 git ls-remote reads of origin, so a slow origin pushes the 540 s poll past the 600000 ms Bash timeout contributor.md:51 now sets and the tool kills it before its refuse message.
  - Fix outline: stop on a deadline from date +%s, or lower MAX_WAIT to leave the reads room.
  - Category: pipeline
  - Added: 2026-11-11

  ### The branch types are written in three places (`sprint-1` review quality)

  - Location: `tools/open_pr.sh:43` (BRANCH_RE), `tools/agent_guard.sh:101` (BRANCH), `.github/workflows/branch-push.yml:10` (branches).
  - Why it matters: adding a type to one list silently breaks the open-pr path.
  - Fix outline: a tools-test check that the three lists match, or one derived from another. Queue item `open-pr-tidy`.
  - Also: tools/agent_guard.sh, .github/workflows/branch-push.yml
  - Category: pipeline
  - Added: 2026-11-12

  ### One title and body equality helper in open_pr.sh (quality advisory)

  - Where: `tools/open_pr.sh:186`
  - Why it matters: the title and body equality test is written twice, in the early exit and in the read-back loop, so the two can drift.
  - Fix outline: one `same_text DIR` helper used by both.
  - Category: pipeline
  - Added: 2026-11-14

  ### open_pr.sh's wait step, double read, and branch pattern

  - Location: tools/open_pr.sh:121, :82, :45 (sprint-4 sweep, quality).
  - Why: WAIT_STEP=0 passes its check and wait polls forever; two gh pr view calls read title and body; BRANCH_RE copies agent_guard.sh:101 with no equality case.
  - Fix: require a step from 1; one view call; a tools_test equality case.
  - Category: pipeline
  - Added: 2026-11-14

  ### checks-and-pr-lows correctness: open_pr wait can replace a recorded pull request number
  - Location: tools/open_pr.sh:135
  - Why: a single number on the pushed head is taken even when the run state already records a different pr, so a later push can overwrite the branch's pull request number with another one, a fork's included.
  - Fix: when pr is recorded, accept only that number and keep waiting otherwise.
  - Category: pipeline
  - Added: 2026-11-17

  ### Scanner errors pass the text gates

  - Location: tools/open_pr.sh:76, tools/gates.sh:208, :520, tools/docs_lint.sh:95, tools/scan_text.sh:82, :90 (sweep, quality).
  - Why: the callers judge only the scanner's output, so an exit 2 with no output passes; --diff mode with a missing FILE scans nothing.
  - Fix outline: fail on an exit other than 0 or 1, as pr_scan.sh does, and check each --diff FILE exists.
  - Also: tools/gates.sh, tools/docs_lint.sh, tools/scan_text.sh
  - Category: pipeline
  - Added: 2026-11-17

  ### Pull request finding counts are hand-written and checked after the push (closing-loop retro 11)
  - Location: `tools/open_pr.sh` (the body gate before the first push)
  - Why: two counts were wrong in closing-loop's body (Changes "two non-blocking advisories" against 5 entries, 4 distinct; Testing "one advisory"), costing a body round and a second push: prtext 5,495 output tokens / 11 calls, pr_text_fixes 1, pushes 2.
  - Fix: refuse before the first push a body whose finding counts differ from the run state's reviews or the findings file, or keep counts out of the body; accepted when the next runs record no prtext phase from a count.
  - Category: pipeline
  - Added: 2026-11-19

  ### Pull request finding counts are hand-written and checked after the push (closing-loop retro 11)
  - Location: `tools/open_pr.sh` (the body gate before the first push)
  - Why: two counts were wrong in closing-loop's body (Changes "two non-blocking advisories" against 5 entries, 4 distinct; Testing "one advisory"), costing a body round and a second push: prtext 5,495 output tokens / 11 calls, pr_text_fixes 1, pushes 2.
  - Fix: refuse before the first push a body whose finding counts differ from the run state's reviews or the findings file, or keep counts out of the body; accepted when the next runs record no prtext phase from a count.
  - Category: pipeline
  - Added: 2026-11-19

  ### Gh pr list/view/edit --head BRANCH also match a fork's pull request of (sprint-20 sweep security Low (5), open_pr.sh:196)

  - Location: `tools/open_pr.sh:196`
  - Why: gh pr list/view/edit --head BRANCH also match a fork's pull request of the same branch name, so open-pr with PR_TOKEN can edit the fork's title and body instead of opening ours, or be blocked by it
  - Fix: list with --json number,isCrossRepository, keep only same-repository pull requests, and view or edit by number
  - Category: security
  - Added: 2026-11-19

  ### A pull request's benchmark figure can compare different builds and sources

  - Location: tools/open_pr.sh (the Testing section) and the run state's us_per_key (no grep scenario figure recorded)
  - Why: the finder-grep-c body (retro 6) says 25.3 ms per key (dev budget build, bench-budget log) against about 45 ms before (release, the proposal's estimate), while its implement start measured 3.2 ms against main's 12.5 ms in release on the same scenario.
  - Fix: record the grep scenario figure in the run state and let the Testing section cite only recorded run-state or stage-log figures, any before figure main's at the same build and scenario; accepted when a body citing an unrecorded timing is refused.
  - Category: pipeline
  - Added: 2026-11-20

  ### tools/open_pr.sh:132: WAIT_STEP=0 passes the [0-9]{1,3} check, and the wait loop (sprint-22 sweep quality)

  - Location: `tools/open_pr.sh:132`
  - Why: WAIT_STEP=0 passes the [0-9]{1,3} check, and the wait loop then never advances waited, so it spins until killed
  - Fix: refuse 0, accepting 1 to 999, with a tools-test case
  - Category: pipeline
  - Added: 2026-11-20

  ### A fork's pull request on the pushed commit still delays a first push's wait
  - Location: `tools/open_pr.sh` `wait` (the several-numbers refusal)
  - Why: git shows no head repository, so a fork that opens a pull request on the pushed commit before the run state records a number makes the wait refuse; the merger now refuses a fork's pull request, but the delivery stops until the number is set by hand.
  - Fix: have the open-pr workflow publish the number it opened or edited where git can read it (for example a check run name on the head the wait reads through the merger), or let the merger resolve the number from the branch with the GitHub read tool.
  - Category: pipeline
  - Added: 2026-11-21

  ### Pull request text claim check blocks a first pass (showtabline evidence for the package step's over-claim entry)

  - Location: `tools/open_pr.sh` gate and the contributor's package mode; showtabline notes 6, 7; near-same as "### The package step's pull request text over-claims its own bookkeeping commits", to be merged into it.
  - Why: showtabline pr-text-blocked round 1 (a table-driven claim true for 1 of 4 test files), prtext 4,347 output on 13 calls, pushes 2; pr_text_fixes in 6 of the 13 newest runs.
  - Fix: as that entry; accepted when pr-text-blocked appears in at most 1 of the next 6 runs.
  - Category: pipeline
  - Added: 2026-11-21

  ### WAIT_STEP is matched by [0-9]{1,3}, so 0 is accepted at tools/open_pr.sh:138 (sprint-26 sweep quality, note 44)

  - Location: tools/open_pr.sh:138
  - Why: WAIT_STEP is matched by [0-9]{1,3}, so 0 is accepted and wait never advances waited, polling ls-remote past SECONDS forever
  - Fix: match [1-9][0-9]{0,2}
  - Category: pipeline
  - Added: 2026-11-22

  ### open_pr.sh message skips the blank-line check at tools/open_pr.sh:186 (sprint-28 sweep quality, note 55)

  - Location: tools/open_pr.sh:186, :215
  - Why: message drops two lines without checking line 2 is blank, which read refuses.
  - Fix: refuse in message too, or share one helper.
  - Category: pipeline
  - Added: 2026-11-22

  ### WAIT_STEP=0 passes the [0-9]{1,3} check, and the loop then at tools/open_pr.sh:137 (sprint-30 sweep quality, note 58)

  - Location: tools/open_pr.sh:137
  - Why: wait loop: WAIT_STEP=0 passes the [0-9]{1,3} check, and the loop then never advances waited, so wait spins until a pull request appears instead of ending after its seconds
  - Fix: require [1-9][0-9]{0,2}
  - Category: pipeline
  - Added: 2026-11-23

  ### open_pr.sh matches is a whole-line match (grep -x) while at tools/open_pr.sh:77 (sprint-30 sweep quality, note 59)

  - Location: tools/open_pr.sh:77
  - Why: one clear way: open_pr.sh matches is a whole-line match (grep -x) while tools/agent_guard.sh:337 matches is unanchored, the same name with two meanings, and CHANGE_RE is copied in both files
  - Fix: name the whole-line helper apart (whole_match) or give both one meaning
  - Also: tools/agent_guard.sh
  - Category: pipeline
  - Added: 2026-11-23

  ## security Low: a fork's lone pull request can be recorded by wait

  - Location: `tools/open_pr.sh`, the `wait` case, the recorded-number preference when several pull requests share the pushed head.
  - Why it matters: with the read-back gone, `wait` can record a fork's lone pull request on the pushed head. The merger's step 1 returns `stale` for it, but the recorded-number preference then keeps the fork's number even after this repository's own pull request appears, so the run stalls until `pr` is cleared.
  - Fix outline: drop the recorded preference when the merger returns `stale`, or clear `pr` on a stale result.
  - Category: security
  - Added: 2026-11-23

  ## security Low (6): wait records a lone pull request without a scripted head-repository check (package, first)

  - Location: tools/open_pr.sh:164 (wait records a lone pull request on the pushed head); tools/agent_guard.sh merge_tool.
  - Why it matters: someone pushes the public branch commit to a fork and opens a pull request on it before open-pr opens ours, so wait records the fork's number. If the merger skips or misreads its step 1, it squash-merges that pull request with the fork's own title as commit_title. The tree is the same as ours (same sha), but the subject on main is controlled by the attacker. The merge hook checks expectedHeadSha, gated, and commit_message, not pullNumber or commit_title.
  - Fix outline: add a check in tools/agent_guard.sh merge_tool that needs no gh. Refuse a merge whose pullNumber is not the run state's pr, and one whose commit_title is not the archived pr.md title followed by ' (#pr)'. Separately, clear pr in the run state when the merger returns stale, so a fork's recorded number does not stall the run.
  - Also: tools/agent_guard.sh
  - Category: security
  - Added: 2026-11-23

  ## security Low (6): the merge hook does not check pullNumber or commit_title (package, second)

  - Location: tools/open_pr.sh:164 (wait); tools/agent_guard.sh merge_tool, line 1121.
  - Why it matters: the same attack as the entry above; wait records a lone pull request on the pushed head without a scripted check of its head repository, and the merge hook still checks only expectedHeadSha, gated, and commit_message, so a merger that skips its step 1 would squash-merge with a fork's title as the subject on main.
  - Fix outline: in tools/agent_guard.sh merge_tool, with no gh needed, refuse a merge whose pullNumber is not the run state's pr, and one whose commit_title is not the archived pr.md title followed by ' (#pr)'. Add a tools-test case for each. Separately, clear pr in the run state when the merger returns stale.
  - Also: tools/agent_guard.sh
  - Category: security
  - Added: 2026-11-23

  ### WAIT_STEP passes the check [0-9]{1,3} with 0, and then wait at tools/open_pr.sh:138 (sprint-32 sweep quality, note 52)
  - Location: tools/open_pr.sh:138
  - Why: WAIT_STEP passes the check [0-9]{1,3} with 0, and then wait with no matching pull request loops forever because waited never grows
  - Fix: refuse a step of 0 (match [1-9][0-9]{0,2})
  - Category: quality

## Task 5: The rules and the two scanners' backlog is triaged and its live entries fixed

- Source: docs/backlog/tools/rules.sh.md (10 entries), docs/backlog/tools/scan_text.sh.md (1), docs/backlog/tools/pr_scan.sh.md (1); docs/queue-backlog.md Pool item 8, `scan-scheme-host` (its queue line, added by the plan-tools-additions change)
- Heading: docs/backlog/tools/rules.sh.md: ## RISKY_CONFIG omits command-bearing keys; ## Tooling headers and double negatives found at 8b9bf6a; ### rules.sh documentation() comment disagrees with TOOLS_RE on .claude/commands; ### A docs/architecture.md-only change skips the tests that read it; ### rules.sh documentation comment misstates tools-test scope; ### The configuration-file pattern of the secret check leaves out common formats; ### The bare assignment pattern refuses a shell test comparison; ### tools/rules.sh:68: the documentation() comment says no tool case reads a (sprint-22 sweep quality); ### RECORDS_RE still names the removed docs/backlog.md; ## The branch pattern and the trailer are spelled three times each; docs/backlog/tools/scan_text.sh.md: ## The scanner and gates miss statuses and paths found at bd86828; docs/backlog/tools/pr_scan.sh.md: ## The range scan of commit messages and added lines has two copies; `scan-scheme-host` (critical b tools/scan_text.sh)
- Where: tools/rules.sh:1 to :94 (94 lines at da5159e, 100 before the v1 removal (2573b13, #343)), :12 to :20 (URL_RE, EMAIL_RE, SESSION_RE, MODEL_RE), :33 to :38 (the secret patterns, CONFIG_PATH_RE), :43 (report), :60 (RISKY_CONFIG), :65 (RECORDS_RE), :75 (documentation), :94 (TOOLS_RE); tools/agent_guard.sh:712 (RISKY_CONFIG's copy, kept equal by tools/tools_test.sh); tools/scan_text.sh:1 to :146 (unchanged since the entry), :83 (the --diff status); tools/pr_scan.sh:1 to :58, :44 to :50 (the range scan); tools/gates.sh:156 (gate_content, the range scan's other copy) and :197 (gate_docs, its process files); tools/tools_test.sh:1384 to :1446 (the scan_text cases) and :1447 to :1821 (pr_scan); cited, not moved: the security sprint's task 2 (docs/sprints/sprint.20261203T220600Z.md), which adds the pager keys; for `scan-scheme-host`: tools/rules.sh:12 (URL_RE, whose first form, a scheme of a letter then letters, digits, plus, dot, or hyphen, followed by a colon and two slashes, asks for no host after them, so a sed substitution with colon delimiters and an empty pattern, s then a colon, two slashes, a colon, and g, is reported as a url, checked at planning) and its comment :8 to :11; tools/scan_text.sh:3 to :4 (the header's URL forms), :70 (the split-URL join, reading the same pattern), :132 (the url hit and its tail); tools/tools_test.sh:1400 to :1404 (the URL-form rows, its host split before its dot), where its rows go
- Accepted when: each of the 12 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base (RECORDS_RE's v1 records, the groom dispatch of run_state.sh) closed as gone, naming the v1 removal (2573b13, #343); every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row that fails before its fix, the security entries first: RISKY_CONFIG refusing `submodule.NAME.update`, `submodule.recurse`, and `trailer.TOKEN.cmd` and `command` in both copies (tools/rules.sh and tools/agent_guard.sh, edited together), the pager keys left to the security sprint's risky-config-pager, and the secret check's configuration-file pattern covering the common formats; tools/scan_text.sh --diff exiting nonzero on a missing file; the range scan in one function both tools/pr_scan.sh and the content gate call; `make check-stage S=tools-test` and `make gates` pass; `scan-scheme-host`: a tools/tools_test.sh row in the scan_text section, "scan_text: allows a scheme-like token with no host", expecting status 0 and no output for that sed substitution, built in the test from split parts as the section builds its hosts, which fails before the fix since the scanner reports it as a url, beside a row refusing a scheme form with a host right after the two slashes, the scheme row at :1401 passing still; the fix URL_RE's scheme form asking for a host character after the two slashes, the comments of tools/rules.sh and tools/scan_text.sh saying so
- Entry: the backlog entries, whole, from docs/backlog/tools/rules.sh.md (10):
  ## RISKY_CONFIG omits command-bearing keys

  - Where: `tools/rules.sh:51` and its copy in the guard. Periodic security Low (4) at d0d783c.
  - Why it matters: `submodule.NAME.update`, `submodule.recurse`, `pager.CMD`, and `trailer.TOKEN.cmd` or `command` can run a command and pass the check.
  - Fix outline: add submodule, pager, and trailer key patterns to both copies, with a `tools/tools_test.sh` case per key. Queue item `guard-lows`.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-11

  ## Tooling headers and double negatives found at 8b9bf6a

  - Where: `tools/rules.sh:1` header omits RECORDS_RE; `tools/ci_scope.sh:45` and the groom dispatch in `tools/run_state.sh:1691` write `! cmd || return`. Sprint-2 review and sweep.
  - Why it matters: the header no longer names what three scripts source it for, and the double negatives read backwards.
  - Fix outline: name RECORDS_RE in the header and write both as plain `if` tests.
  - Also: tools/ci_scope.sh, tools/run_state.sh
  - Category: pipeline
  - Added: 2026-11-14

  ### rules.sh documentation() comment disagrees with TOOLS_RE on .claude/commands

  - Location: tools/rules.sh:70 against :86 (sprint-8 review, quality); queued in `ci-scope-quoting`.
  - Why: the comment says it is true only for paths no case reads, yet it is true for .claude/commands/*, which tools-test reads; only the separate TOOLS_RE check keeps tools-test running.
  - Fix: return 1 for .claude/commands/* too, or say tools-test is decided by TOOLS_RE alone.
  - Category: pipeline
  - Added: 2026-11-16

  ### A docs/architecture.md-only change skips the tests that read it

  - Location: tools/rules.sh:73, test/lint.rb:772 and :1285 (sprint-8 sweep, quality, correctness); queued in `ci-scope-quoting`.
  - Why: documentation() counts docs/architecture.md as documentation, but lint compares its section 6 port table with the ports, so such a change skips the test stage in CI and the checker and can merge a table the next code change fails on.
  - Fix: return 1 for docs/architecture.md beside docs/actions.md, with a tools-test expect case.
  - Also: test/lint.rb, docs/architecture.md, docs/actions.md
  - Category: pipeline
  - Added: 2026-11-16

  ### rules.sh documentation comment misstates tools-test scope

  - Location: tools/rules.sh:62, tools/ci_scope.sh:9 (sweep, quality).
  - Why: documentation() is said to be read by no tool case, yet TOOLS_RE (:88) scopes tools-test on CLAUDE.md and .claude/commands.
  - Fix outline: say no test or build reads them, tools-test scoped by TOOLS_RE.
  - Also: tools/ci_scope.sh, CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-17

  ### The configuration-file pattern of the secret check leaves out common formats
  - Location: tools/rules.sh:37 (CONFIG_PATH_RE)
  - Why: security Low (confidence 4): .json, .ini, .conf, .cfg, .properties, and .env.* variants are not matched, so an unquoted credential such as password=hunter2hunter2 committed in one of them passes the content gate and the pull request scan.
  - Fix: add those extensions and a (^|/)\.env(\.[^/]*)?$ form to CONFIG_PATH_RE, each with a refusing expect case in tools/tools_test.sh.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-18

  ### The bare assignment pattern refuses a shell test comparison
  - Location: tools/rules.sh:38 (BARE_ASSIGN_RE, separator form)
  - Why: correctness: the optional quote lets the closing quote of an expansion stand before =, so [ "$token" = expected_value ] in a shell file is refused, a false positive the design's risks do not name.
  - Fix: require the name not to follow a dollar sign or brace, for example (^|[^$A-Za-z0-9_{])[A-Za-z0-9_-]* before the secret word, with a pass case in tools/tools_test.sh.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-18

  ### tools/rules.sh:68: the documentation() comment says no tool case reads a (sprint-22 sweep quality)

  - Location: `tools/rules.sh:68`
  - Why: the documentation() comment says no tool case reads a .claude/ file but the agents, workflows, and settings.json, while TOOLS_RE (line 97) and tools_test.sh read .claude/commands/ and CLAUDE.md; the separate tools output keeps CI right, so only the comment drifts
  - Fix: say documentation() decides the compile and test stages and TOOLS_RE the tools stage
  - Also: CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-20

  ### RECORDS_RE still names the removed docs/backlog.md

  - Location: `tools/rules.sh:70`, the `docs/(backlog|queue-feature|queue-backlog|goals)\.md$` alternative of `RECORDS_RE`, and its comment at `tools/rules.sh:63`.
  - Why: backlog-per-file removed `docs/backlog.md`; the alternative now matches no file, and the brief left the merge gate's rules untouched, so a later rules change removes it alone.
  - Fix: drop `backlog|` from the alternative and the file from the comment, with the `records_case yes docs/backlog.md` case of `tools/tools_test.sh` turned to `no`.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-21

  ## The branch pattern and the trailer are spelled three times each

  - Where: tools/rules.sh, tools/open_pr.sh, tools/agent_guard.sh, tools/gates.sh, tools/scan_text.sh
  - Why it matters: each copy can drift from the others; run-state-backlog left it open because one shared copy edits the merge gate's rules, which goes first and alone.
  - Fix outline: one BRANCH_RE and one TRAILER in tools/rules.sh, sourced by the other tools, in a change of its own.
  - Category: pipeline
  - Added: 2026-11-30
  The backlog entry, whole, from docs/backlog/tools/scan_text.sh.md (1):
  ## The scanner and gates miss statuses and paths found at bd86828

  - Where: `tools/scan_text.sh:83` (`--diff` keeps only awk's status, so a missing FILE scans clean); `tools/gates.sh:282` (the docs gate's process files omit `tools/rules.sh`, `tools/scan_text.sh`, `tools/pr_scan.sh`, `.github/workflows/`). Periodic quality.
  - Why it matters: a scanner error reads as clean, and a process change escapes its CLAUDE.md check.
  - Fix outline: a nonzero status for a missing file and the paths added to the docs gate, each with a `tools_test` case. Queue item `content-gate-gaps`.
  - Also: tools/gates.sh, tools/rules.sh, tools/pr_scan.sh, CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-11
  The backlog entry, whole, from docs/backlog/tools/pr_scan.sh.md (1):
  ## The range scan of commit messages and added lines has two copies

  - Where: `tools/pr_scan.sh:44-50` and `gate_content` in `tools/gates.sh:186-198`. Quality advisory of `url-email-guard`.
  - Why it matters: both scan a range's commit messages and added lines with `tools/scan_text.sh`, so a rule change in one leaves the other behind (one clear way to do each thing).
  - Fix outline: move the range scan into one function in `tools/rules.sh`, say `scan_range BASE HEAD`, that both call. Queue item `content-gate-gaps`.
  - Also: tools/gates.sh, tools/scan_text.sh, tools/rules.sh
  - Category: pipeline
  - Added: 2026-11-11
  The queue line, whole, from docs/queue-backlog.md Pool item 8, whose second item is `scan-scheme-host` (the line kept there with `main-docs-lint` alone):
  "8. T1 defects (estimated small each): `main-docs-lint`, `scan-scheme-host` (critical b tools/scan_text.sh), `ruby-guard`."
  Its earlier wording, for the evidence, at 01e20fe (#310): "`scan-scheme-host` (T1 defect, estimated small, critical b tools/scan_text.sh): a sed expression with a scheme-like token and no host was refused as a link, a soft reset of 2 commits in cheap-tier (implement 142 calls, lane median 52.5); accepted when a tools-test case passes a hostless scheme token and still fails one with a host (cheap-tier retro 3)."

## Task 6: The spec preview, the test runner, and the warnings wrapper's backlog is triaged and its live entries fixed

- Source: docs/backlog/tools/spec_validate.sh.md (7 entries), docs/backlog/tools/run_tests.sh.md (1), docs/backlog/tools/spinel_warnings.sh.md (1); the spec_validate.sh:26 part of docs/queue-backlog.md Pool item 9, `tools-bugs` (the line narrowed, not moved)
- Heading: docs/backlog/tools/spec_validate.sh.md: ## The spec preview of a failed change is deleted by the next change's; ## The spec preview copies symbolic links under openspec/; ### spec_validate removes a failed preview; ### spec_validate.sh deletes the failed preview it promises to keep; ### Each active change's iteration runs rm -rf on build/spec-preview (sprint-20 sweep quality, spec_validate.sh:25); ### spec_validate hard-codes the OpenSpec version (sprint-24 sweep quality); ### correctness of the report: the preview is removed and at tools/spec_validate.sh:26 (sprint-26 sweep quality, note 42); docs/backlog/tools/run_tests.sh.md: ### runner=$1 under set -u fails with the shell's parameter-not-set at tools/run_tests.sh:17 (sprint-30 sweep quality, note 43); docs/backlog/tools/spinel_warnings.sh.md: ### tools/spinel_warnings.sh:42 the wrapper's temporary file has no trap
- Where: tools/spec_validate.sh:1 to :47 (47 lines at da5159e, unchanged by the v1 removal), :18 to :26 (the preview copy and its rm -rf), :20 (the OpenSpec command and its pinned version, whose OPENSPEC_CMD part is the security sprint's lane-guard-lows-c, left to it); the entries cite :18, :25, :26, and :60 past its end; tools/run_tests.sh:1 to :50, :17 (runner=$1 under set -u); tools/spinel_warnings.sh:1 to :50, :22 (PATTERN), :42 (the temporary file with no trap); Makefile (the spec-validate, test-run, and build targets that run them); tools/tools_test.sh:1197 to :1261 (the spec_validate cases) and the spinel_warnings cases
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base closed as gone, naming the v1 removal (2573b13, #343); every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row that fails before its fix, the security entry first (the spec preview copying symbolic links under openspec/), then a failed change's preview kept from the next change's rm -rf, tools/run_tests.sh printing its usage with exit 1 when no runner is given, and tools/spinel_warnings.sh removing its temporary file on every exit; `make check-stage S=tools-test` and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/tools/spec_validate.sh.md (7):
  ## The spec preview of a failed change is deleted by the next change's

  - Where: the loop over `openspec/changes/` in `tools/spec_validate.sh` (line 25 at `package-clean`), which empties `build/spec-preview` for each active change while the header and the failure message promise a failed preview is kept. Quality advisory of `package-clean`. Raised again at be4b63a, a duplicate of the failed spec preview entry (owner `backlog-compaction`).
  - Why it matters: with two active changes, the first one's failed preview is gone before anyone reads it, so the message points at a directory holding the wrong change.
  - Fix outline: preview each change under `build/spec-preview/<name>`, or stop after the first failure.
  - Raised again as "A failed spec preview is deleted by the next change's preview": Where: `tools/spec_validate.sh` line 129. Periodic quality at 8d8832f, queued in `run-budgets-tidy`. Raised again at be4b63a, a duplicate of the spec preview entry (owner `backlog-compaction`). Why it matters: the header promises a failed preview is kept for reading, but each active change resets it. Fix outline: one preview directory per change, or stop resetting after a failure, with a case.
  - Category: pipeline
  - Added: 2026-11-05

  ## The spec preview copies symbolic links under openspec/

  - Where: the copy of `openspec/` in `tools/spec_validate.sh` (line 26 at `explorer-folder-toggle`), with `cp -R`, which keeps symbolic links. Periodic security Low (3) at 3a99ddd.
  - Why it matters: the archive run in `build/spec-preview` writes a merged spec through a link a branch commits under `openspec/specs/` to a file outside the preview.
  - Fix outline: refuse a symbolic link under `openspec/` before the copy, or copy with links followed, with a `tools/tools_test.sh` case. Batched with the entry "The spec preview of a failed change is deleted by the next change's" in queue item 41.
  - Also: tools/tools_test.sh
  - Category: security
  - Added: 2026-11-05

  ### spec_validate removes a failed preview

  - Location: tools/spec_validate.sh:25 (sprint-4 sweep, quality).
  - Why: the header promises a failed preview is kept, but the next active change's run removes build/spec-preview.
  - Fix: preview each change under its own directory, or stop removing after a failure.
  - Category: pipeline
  - Added: 2026-11-14

  ### spec_validate.sh deletes the failed preview it promises to keep

  - Location: tools/spec_validate.sh:60, :70 (sweep, quality).
  - Why: each preview starts with rm -rf "$preview", deleting an earlier change's failed preview, though the header says it is kept in build/spec-preview.
  - Fix outline: preview each change in build/spec-preview/NAME, or stop at the first failure.
  - Category: pipeline
  - Added: 2026-11-17

  ### Each active change's iteration runs rm -rf on build/spec-preview (sprint-20 sweep quality, spec_validate.sh:25)

  - Location: `tools/spec_validate.sh:25`
  - Why: each active change's iteration runs rm -rf on build/spec-preview, so an earlier change's failed preview is deleted by the next one while its message says the preview is in build/spec-preview
  - Fix: preview each change under build/spec-preview/NAME
  - Category: pipeline
  - Added: 2026-11-19

  ### spec_validate hard-codes the OpenSpec version (sprint-24 sweep quality)

  - Location: `tools/spec_validate.sh:18`
  - Why: a copy of the Makefile's OPENSPEC_PACKAGE kept equal only by a tools case.
  - Fix: pass OPENSPEC_CMD from the target and drop the literal.
  - Also: Makefile
  - Category: pipeline
  - Added: 2026-11-21

  ### correctness of the report: the preview is removed and at tools/spec_validate.sh:26 (sprint-26 sweep quality, note 42)

  - Location: tools/spec_validate.sh:26
  - Why: correctness of the report: the preview is removed and rebuilt for every active change, so with two active changes a failed earlier preview is wiped by the next one, contrary to the header (a failed preview is kept for reading) and the message naming build/spec-preview
  - Fix: one preview directory per change (build/spec-preview/NAME), or stop at the first failure
  - Category: pipeline
  - Added: 2026-11-22
  - Merged: ### tools/spec_validate.sh:26: rm -rf of build/spec-preview for every active change removes (sprint-22 sweep quality)
  - Location: `tools/spec_validate.sh:26`
  - Why: rm -rf of build/spec-preview for every active change removes the preview of an earlier failed change, so the message the preview is in build/spec-preview (line 37) and the header claim a failed preview is kept are wrong with two active changes
  - Fix: one preview directory per change (build/spec-preview/NAME), or stop after the first failure
  The backlog entry, whole, from docs/backlog/tools/run_tests.sh.md (1):
  ### runner=$1 under set -u fails with the shell's parameter-not-set at tools/run_tests.sh:17 (sprint-30 sweep quality, note 43)

  - Location: tools/run_tests.sh:17
  - Why: runner=$1 under set -u fails with the shell's parameter-not-set error when no runner is given, before the usage the header documents
  - Fix: check $# first and print the usage line with exit 1
  - Category: pipeline
  - Added: 2026-11-23
  The backlog entry, whole, from docs/backlog/tools/spinel_warnings.sh.md (1):
  ### tools/spinel_warnings.sh:42 the wrapper's temporary file has no trap

  - Where: tools/spinel_warnings.sh:42.
  - Why: the wrapper's mktemp file has no trap, so an interrupted or killed diagnose compile leaves carat-spinel.XXXXXX files in TMPDIR (quality advisory, shell hygiene).
  - Fix: trap 'rm -f "$err"' EXIT INT TERM after mktemp.
  - Category: pipeline
  - Added: 2026-11-15

## Task 7: The docs lint's backlog is triaged and its live entries fixed

- Source: docs/backlog/tools/docs_lint.sh.md (14 entries)
- Heading: ## The docs_lint budget comment has a sentence with no subject; ## The architecture and the queue sit at their byte budgets; ## The backlog has no byte budget; ### docs_lint header gives the old sprint size (`sprint-planning` quality advisory); ### The contributor budget is enforced twice; ## docs-lint scans the sprint section twice; ### docs-lint counts beyond-the-sprint items in the sprint cap; ### The docs-lint path check fails a delivery that removes a file its own queue entry names (ruby-structure-remove retro); ### docs-lint's own queue item skip needs a symbolic branch (pipeline-diet quality); ### The backlog-lane sprint size entry repeats the drift entry; ### tools/docs_lint.sh:23: the header says the backlog lane Sprint holds 0 (sprint-22 sweep quality); ### docs_lint and the map say a backlog sprint holds 0 to 2 items (sprint-24 sweep quality); ### A plan's queue cut that greens a red main docs-lint waits for the package step; ### drift: the header says a sprint holds 0 to at tools/docs_lint.sh:22 (sprint-26 sweep quality, note 40)
- Where: tools/docs_lint.sh:1 to :301 (301 lines at da5159e, 312 before the v1 removal (2573b13, #343)), :1 to :31 (the header listing each check), :55 (BUDGETS), :64 and :65 (the queue budgets), :68 to :75 (RETIRED_V1, RETIRED), :86 (documents), :94 (check_budgets), :169 (check_paths), :197 (planner_branch), :203 (own_lane), :234 (check_queue), :263 (check_lane); the entries cite :19 to :232, every one inside the file, though it changed since several were written; tools/tools_test.sh:964 to :1129 (the docs_lint cases); docs/codebase-map.md (the docs lint's entry)
- Accepted when: each of the 14 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base (the v1 sprint-planning workflow and its lane sprint sections) closed as gone, naming the v1 removal (2573b13, #343); every live entry re-pointed in the design at its current lines; every live entry fixed test first, a docs-lint row in tools/tools_test.sh that fails before its fix, the header and comments matching the checks; two headings recording one defect fixed once, the other closed as its duplicate; `make check-stage S=docs-lint`, `make check-stage S=tools-test`, and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/tools/docs_lint.sh.md (14):
  ## The docs_lint budget comment has a sentence with no subject

  - Where: the comment above `BUDGETS` in `tools/docs_lint.sh` (line 40 at 3a4db08), which reads "The queue's holds what the planner rewrites". Quality advisory of `agent-inputs`.
  - Why it matters: the sentence drops its noun, so a reader raising or checking the queue's budget has to guess what it bounds.
  - Fix outline: write "The queue's budget bounds what the planner rewrites and every agent may read at a start." Queued in `phase-shares`.
  - Category: pipeline
  - Added: 2026-11-04

  ## The architecture and the queue sit at their byte budgets

  - Where: `BUDGETS` in `tools/docs_lint.sh` line 44: `docs/architecture.md` 88,058 of 88,064 bytes, at b76b722. Periodic quality. Queue items `breadcrumbs` and `architecture-drift`. At ce6abdb (periodic quality) the architecture is 88,063 of 88,064 bytes, so every spec change rewords text it does not change to fit, as #93 did; queue item `docs-index`. Raised again at be4b63a, 88,061 of 88,064 bytes (owner `docs-index`). At 9a92265 `.claude/agents/contributor.md` had 29 bytes left of 8,192 (#99 note 32); `url-email-guard` filled it to 8,192 adding `make hooks`.
  - Why it matters: the next change adding a sentence to the architecture fails `docs-lint` in its check stage.
  - Fix outline: trim history and detail the archived designs already hold to restore working headroom.
  - Raised again at 6a0db20 (periodic quality, note 22): `docs/architecture.md` is 88,061 of 88,064 bytes (`tools/docs_lint.sh:44`). Owner: queue item `docs-index`.
  - Also: docs/architecture.md, .claude/agents/contributor.md
  - Category: pipeline
  - Added: 2026-11-09

  ## The backlog has no byte budget

  - Where: `docs/backlog.md` (301 KB, 471 entries at 5e4c140, up from 151 KB over 20 changes; 424,794 bytes at 9a92265) and `BUDGETS` in `tools/docs_lint.sh`. Periodic quality. Queue item `docs-index`. Duplicates for `backlog-compaction` (#99 notes 12 and 33), by their lines at 9a92265: 3976 repeats 3497, 2753 repeats 215, 3857 repeats 2313, 3851 repeats 2028, and the Makefile's timed compile is entered three times (2292, 3433, 3983).
  - Why it matters: no agent can read it whole to find fixed entries or avoid recording a finding twice.
  - Fix outline: give it a budget in `BUDGETS` and fold its entries per area, removing those no longer true.
  - Also: Makefile
  - Category: pipeline
  - Added: 2026-11-09

  ### docs_lint header gives the old sprint size (`sprint-planning` quality advisory)

  - Location: `tools/docs_lint.sh:19`, against the check at line 151 and the map.
  - Why it matters: the header still says the sprint items are 1 to 5 while the check and the map moved to 0 to 5, a drained sprint.
  - Fix outline: say 0 to 5, 0 once the sprint's deliveries drained it.
  - Category: pipeline
  - Added: 2026-11-11

  ### The contributor budget is enforced twice

  - Location: tools/docs_lint.sh:48 and tools/tools_test.sh:2540 (sprint-4 review, quality).
  - Why: tools_test checks the size under 7000 and greps docs_lint for the budget line, so the limit lives in two places.
  - Fix: keep it only in BUDGETS and drop the tools_test copy.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-14

  ## docs-lint scans the sprint section twice

  - Location: tools/docs_lint.sh:157
  - Why: the marker awk repeats the sprint-section scan of line 150's awk.
  - Fix: one awk pass, or a shared helper printing the sprint section's lines that both filters read.
  - Source: quality advisory, brief-only-relay.
  - Category: pipeline
  - Added: 2026-11-15

  ### docs-lint counts beyond-the-sprint items in the sprint cap

  - Location: tools/docs_lint.sh:154 (sprint-8 review, quality); queued in `sprint-marker-tidy`.
  - Why: run_state.sh leaves marked items out of the five, but docs-lint counts every numbered item, so five items plus one marked fail docs-lint though review-due accepts them.
  - Fix: leave items whose parenthesis holds the mark out of the count, with a docs_lint case.
  - Category: pipeline
  - Added: 2026-11-16

  ### The docs-lint path check fails a delivery that removes a file its own queue entry names (ruby-structure-remove retro)
  - Location: `tools/docs_lint.sh:128` (check_paths), over the delivery's own item in `docs/queue-feature.md`
  - Why: ruby-structure-remove's check failed in 5 s on 2 removed paths its own queue item named: first.check 0, 1 rework round (a contributor fix start and a second checker start, check 6,950 output tokens over two passes), and the fix's queue edit was discarded by plan-apply; check first pass 142/144.
  - Fix: a delivery deleting a file its own queue entry names passes the check on its first pass with no hand edit of a lane queue; accepted when the next such delivery records first.check 1.
  - Also: docs/queue-feature.md
  - Category: pipeline
  - Added: 2026-11-17

  ### docs-lint's own queue item skip needs a symbolic branch (pipeline-diet quality)
  - Location: tools/docs_lint.sh:134 (own_change)
  - Why: own_change reads only a symbolic branch, so a detached checkout (CI's pull_request merge ref) never skips the own queue item; harmless today since plan-apply removes the item before the push, but the comment claims only the check clone.
  - Fix: say so in the comment, or fall back to GITHUB_HEAD_REF.
  - Category: pipeline
  - Added: 2026-11-18

  ### The backlog-lane sprint size entry repeats the drift entry

  - Location: `docs/backlog.md:8361` and `:8520` (`:8521` in the second review pass); `tools/docs_lint.sh:22`, `docs/codebase-map.md:55` (sprint-18-records quality review, raised twice)
  - Why: "The code map says the backlog lane's sprint holds 0 to 2 items" repeats part of "Doc comments and map entries drift".
  - Fix: merge the two at the next grooming.
  - Also: docs/codebase-map.md
  - Category: pipeline
  - Added: 2026-11-19

  ### tools/docs_lint.sh:23: the header says the backlog lane Sprint holds 0 (sprint-22 sweep quality)

  - Location: `tools/docs_lint.sh:23`
  - Why: the header says the backlog lane Sprint holds 0 to 2 items, and docs/codebase-map.md:55 repeats it, while check_queue checks backlog:3 (line 183) since the 3 + 3 sprint
  - Fix: say 0 to 3 in each lane in the header and the map entry
  - Also: docs/codebase-map.md
  - Category: pipeline
  - Added: 2026-11-20

  ### docs_lint and the map say a backlog sprint holds 0 to 2 items (sprint-24 sweep quality)

  - Location: `tools/docs_lint.sh:23`, `docs/codebase-map.md:55`
  - Why: check_queue allows 3, as CLAUDE.md's three backlog changes ask.
  - Fix: say 0 to 3 in both.
  - Also: docs/codebase-map.md, CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-21

  ### A plan's queue cut that greens a red main docs-lint waits for the package step

  - Location: `tools/docs_lint.sh:208` (QUEUE_BUDGET 17,969, both lanes together) and the package step's `plan-apply`; showtabline note 4, backlog-per-file note 2.
  - Why: showtabline's check at a3a1729 failed docs-lint on main's queue (18,297 of 17,969 bytes at 7f96588) though its plan cut the queue, first.check=0, rework 1 of 3, check 142,908 of 452,689 output (31.6 percent); backlog-per-file paid a fix round for the same base overrun (branch 18,295 bytes), check 36,159 output over three passes.
  - Fix: a change that does not grow the lane queues passes while its base is over budget, and the commit pushing them over is the one refused; accepted when a plan that records a Red main docs-lint decision passes docs-lint at its first check without a fix round.
  - Category: pipeline
  - Added: 2026-11-21

  ### drift: the header says a sprint holds 0 to at tools/docs_lint.sh:22 (sprint-26 sweep quality, note 40)

  - Location: tools/docs_lint.sh:22
  - Why: drift: the header says a sprint holds 0 to 2 items in the backlog lane, but check_queue passes a share of 3 for both lanes (docs_lint.sh:232) and its own comment at :215 says 3, and docs/codebase-map.md area 1 (the docs_lint.sh bullet) repeats 0 to 2
  - Fix: say 0 to 3 in each lane in the header and the map
  - Also: docs/codebase-map.md
  - Category: pipeline
  - Added: 2026-11-22

## Task 8: The metrics and the analysis budget's backlog is triaged and its live entries fixed

- Source: docs/backlog/tools/metrics.sh.md (13 entries), docs/backlog/tools/analysis_budget.sh.md (1); the metrics.sh:110 part of docs/queue-backlog.md Pool item 9, `tools-bugs`, and sweep 54 of Pool item 3, `tools-lows-c` (both lines narrowed, not moved)
- Heading: docs/backlog/tools/metrics.sh.md: ## metrics compare passes a strict metric missing from the run; ## metrics.sh ignores a failed field read; ### metrics compare ignores a missing figure; ### metrics.sh compare passes a base key the current run lacks; ### metrics.sh compare passes a base name never measured; ### Tools pass what their usage says fails (sprint-18 sweep quality); ### metrics compare passes a strict base name the current run lacks (sprint-24 sweep quality); ### compare ignores a name present only in BASE, so at tools/metrics.sh:110 (sprint-26 sweep quality, note 43); ### The benchmark cannot see growth in the float, finder, or palette allocations (picker-speed retro note 4); ### metrics compare passes a base name current lacks at tools/metrics.sh:104 (sprint-28 sweep quality, notes 11, 43); ### allocs.grep measured 685.3 once on identical sources; ### compare walks only the current file, so an allocs.* at tools/metrics.sh:105 (sprint-30 sweep quality, note 57); ### compare reports only the names in the current measurement, so at tools/metrics.sh:105 (sprint-32 sweep quality, note 54); docs/backlog/tools/analysis_budget.sh.md: ### tools/analysis_budget.sh:202: the rounds comparison runs inside an if, so a (sprint-22 sweep quality)
- Where: tools/metrics.sh:1 to :135 (135 lines at da5159e, unchanged by the v1 removal), :34 (DEFAULT_SCENARIOS), :45 (measure), :95 (compare), :104 to :110 (compare's walk over the current names only); tools/analysis_budget.sh:1 to :98, :53 (check); the entry cites :202 past its end; bench/run.sh (the scenarios measured); Makefile (the metrics and bench-budget stages); tools/tools_test.sh:324 to :366 (the metrics cases)
- Accepted when: each of the 14 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base closed as gone, naming the v1 removal (2573b13, #343); every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row that fails before its fix: compare reporting a name present only in BASE and a strict metric missing from the run, tools/analysis_budget.sh refusing a rounds value that is not digits rather than passing it; two headings recording one defect fixed once, the other closed as its duplicate; `make check-stage S=tools-test` and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/tools/metrics.sh.md (13):
  ## metrics compare passes a strict metric missing from the run

  - Where: `compare` in `tools/metrics.sh` line 86 at 38628bb (periodic quality). Queued in `run-budgets-tidy`. Raised again at be4b63a, notes 23 and 43 (owner `run-budgets-tidy`).
  - Why it matters: only the current names are walked, so an `allocs.*` or `rounds.*` name of the base that the run lacks passes, against the header's rule.
  - Fix outline: fail each strict base name not seen, with a `tools/tools_test.sh` case.
  - Raised again at 6a0db20 (periodic quality, note 47): `tools/metrics.sh:86`. Owner: queue item `run-budgets-tidy`.
  - Also: tools/tools_test.sh
  - Category: pipeline
  - Added: 2026-11-09

  ## metrics.sh ignores a failed field read

  - Where: `tools/metrics.sh` lines 55 and 57 at 3895e21 (`set --` from `analysis_budget.sh --fields`). Periodic quality advisory. Queue item `run-budgets-tidy`.
  - Why it matters: a failure stops on `set -u` with an unclear message and leaves the temporary output file.
  - Fix outline: read the fields into a variable with `|| die`, check both, and remove the temporary file on failure.
  - Category: pipeline
  - Added: 2026-11-09

  ### metrics compare ignores a missing figure

  - Location: tools/metrics.sh:86 and :55 (sprint-4 sweep, quality).
  - Why: compare walks only CURRENT, so a base scenario with no current line passes; line 55 splits fields unquoted, so a ? field globs.
  - Fix: fail each strict base name not seen; read the fields with read.
  - Category: pipeline
  - Added: 2026-11-14

  ### metrics.sh compare passes a base key the current run lacks
  - Location: tools/metrics.sh:86
  - Why: compare reads only CURRENT's names, so an allocs.* or rounds.* key in BASE that CURRENT lacks passes, though the header says a value not measured fails. Folded into tools-docs-tidy.
  - Fix: print FAIL in END for each strict base key never seen in CURRENT.
  - Category: pipeline
  - Added: 2026-11-17

  ### metrics.sh compare passes a base name never measured

  - Location: tools/metrics.sh:85, :17 (sweep, quality).
  - Why: compare walks only the current file, so a strict base allocs or rounds name missing from the current run passes, against the header.
  - Fix outline: mark names seen and fail every unseen strict base name in END.
  - Category: pipeline
  - Added: 2026-11-17

  ### Tools pass what their usage says fails (sprint-18 sweep quality)
  - Location: `tools/metrics.sh:86`; `tools/gates.sh:266`; `tools/run_state.sh:2538`; `tools/spec_validate.sh:25`; `tools/ci_scope.sh:80`.
  - Why it matters: compare passes a base name CURRENT lacks; `has()` matches paths as a regex; backlog-oldest skips `####` entries backlog-pick takes; only the last spec preview survives; the push path calls one endpoint twice.
  - Fix outline: fail every unseen strict base name; `grep -q -x -F`; one heading test in ENTRY_AWK; a preview directory per change; one gh call.
  - Also: tools/gates.sh, tools/run_state.sh, tools/spec_validate.sh, tools/ci_scope.sh
  - Category: pipeline
  - Added: 2026-11-18

  ### metrics compare passes a strict base name the current run lacks (sprint-24 sweep quality)

  - Location: `tools/metrics.sh:104`
  - Why: compare walks only CURRENT's names, so an allocs or rounds name in BASE that the bench did not print passes, and an empty value counts as 0, though the usage says a value not measured fails.
  - Fix: fail in END for every unseen strict base name and treat an empty value as unmeasured.
  - Category: pipeline
  - Added: 2026-11-21

  ### compare ignores a name present only in BASE, so at tools/metrics.sh:110 (sprint-26 sweep quality, note 43)

  - Location: tools/metrics.sh:110
  - Why: compare ignores a name present only in BASE, so an allocs.* or rounds.* line missing from CURRENT passes silently, though the usage at :18 says an unmeasured strict value fails and run_state.sh bench_compare reports base keys not seen
  - Fix: in the END block, FAIL each allocs or rounds name of BASE absent from CURRENT
  - Category: pipeline
  - Added: 2026-11-22
  - Merged: ### tools/metrics.sh:110: compare walks only the names of CURRENT, so an (sprint-22 sweep quality)
  - Location: `tools/metrics.sh:110`
  - Why: compare walks only the names of CURRENT, so an allocs or rounds name present in BASE and missing from CURRENT passes silently, against the usage (fail when not measured) and unlike run_state.sh bench_compare, which reports it as none
  - Fix: in END, fail for each strict base name not seen

  ### The benchmark cannot see growth in the float, finder, or palette allocations (picker-speed retro note 4)
  - Location: tools/metrics.sh (the allocs column), bench/run.sh `PICKER_BUDGETS`.
  - Why: tools/metrics.sh records no lh-float, finder, or palette allocations, so make metrics-compare cannot fail on their growth; PICKER_BUDGETS allows about 60 percent growth under its fixed maxima.
  - Fix: record lh-float, finder, and palette in the allocs column; accepted when the next metrics row holds them and a growth of one object a key in any of them fails make metrics-compare.
  - Also: bench/run.sh
  - Category: pipeline
  - Added: 2026-11-22

  ### metrics compare passes a base name current lacks at tools/metrics.sh:104 (sprint-28 sweep quality, notes 11, 43)

  - Location: tools/metrics.sh:104, :19
  - Why: compare walks only CURRENT, so a scenario dropped from DEFAULT_SCENARIOS or an unparsed bench line passes, against the header's "a value not measured fails".
  - Fix: in END fail each strict base name not seen, or reword the header if a subset must pass.
  - Category: pipeline
  - Added: 2026-11-22

  ### allocs.grep measured 685.3 once on identical sources
  - Location: tools/metrics.sh measure, the grep scenario of bench/keys.rb
  - Why: the metrics stage of the first check of this change read allocs.grep 685.3 against main's 685.0 though carat/, bench/, and the Makefile equal main's; three reruns of the same binary read 685.0 and the rerun check passed, so the allocation count of the grep scenario varies with load, which would block an unrelated change at random.
  - Fix: find what in the grep picker's setup varies (a reader thread's timing, or the stages running beside the metrics stage), make the count exact or have measure take the lowest of a few runs for grep.
  none
  - Also: bench/keys.rb, Makefile
  - Category: pipeline
  - Added: 2026-11-23

  ### compare walks only the current file, so an allocs.* at tools/metrics.sh:105 (sprint-30 sweep quality, note 57)

  - Location: tools/metrics.sh:105
  - Why: gap against its usage: compare walks only the current file, so an allocs.* or rounds.* name the base holds but the current measurement lacks passes silently, though the usage says such a value fails when not measured
  - Fix: mark names seen and, in END, fail each strict base name the current file did not hold
  - Category: pipeline
  - Added: 2026-11-23

  ### compare reports only the names in the current measurement, so at tools/metrics.sh:105 (sprint-32 sweep quality, note 54)
  - Location: tools/metrics.sh:105
  - Why: compare reports only the names in the current measurement, so a strict allocs or rounds metric present in the base and missing from current (a dropped scenario) passes silently
  - Fix: in END, print a FAIL line for each strict base name that current did not hold
  - Category: quality
  The backlog entry, whole, from docs/backlog/tools/analysis_budget.sh.md (1):
  ### tools/analysis_budget.sh:202: the rounds comparison runs inside an if, so a (sprint-22 sweep quality)

  - Location: `tools/analysis_budget.sh:202`
  - Why: the rounds comparison runs inside an if, so a rounds value that is not a number makes test error, which reads as false and passes the budget (fails open)
  - Fix: refuse a rounds value that is not digits before comparing, with a tools-test case
  - Category: pipeline
  - Added: 2026-11-20

## Task 9: The generators' backlog is triaged and its live entries fixed

- Source: docs/backlog/tools/new.sh.md (6 entries), docs/backlog/tools/spinel/gen_respond_to_tables.rb.md (3)
- Heading: docs/backlog/tools/new.sh.md: ## Nothing compiles the generators' output on every check; ## The generated action description passes the length check; ### tools/new.sh:280 generated TODO description placeholder passes the description check (quality); ### tools/new.sh:275 hand-reflowed template comment (quality, style); ### A placeholder comment in the generator now matches the bare assignment pattern; ### Generator TODO placeholders can reach a merge (sprint-24 sweep quality); docs/backlog/tools/spinel/gen_respond_to_tables.rb.md: ## gen_respond_to_tables.rb repeats work and types its rows loosely; ### gen_respond_to_tables types Row arrays as untyped; ### Nothing checks the vendored Spinel header against its generator
- Where: tools/new.sh:1 to :439 (439 lines at da5159e, unchanged by the v1 removal), :134 (fill), :144 (use_case), :181 (action), :237 (ex_command), :295 (test_program), :351 (plugin); the entries cite :133, :176, :221, :275, :280; tools/spinel/gen_respond_to_tables.rb:1 to :317 (317 lines at da5159e, 227 when its entries were written), :68 and :117 (the row types), :126 (generate), :205 (rows_of); the entries cite :95 and :114; Makefile (the new-* and spinel-header targets); docs/examples.md (the golden examples the generators copy); tools/tools_test.sh:1130 to :1196 (the new.sh cases); tools/spinel_pin_test.sh (the header's check)
- Accepted when: each of the 9 entries is accounted for in the change's tasks.md and design: every entry whose code no longer exists at the delivery's base closed as gone, naming the v1 removal (2573b13, #343) or the change that rewrote it; every live entry re-pointed in the design at its current lines; every live entry fixed test first, a tools/tools_test.sh row (or a make check-stage row for the generators' compiled output) that fails before its fix, the generators' output compiled on every check as the first entry asks; the vendored header regenerated by `make spinel-header` unchanged unless the fix means to change it; `make check-stage S=tools-test` and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/tools/new.sh.md (6):
  ## Nothing compiles the generators' output on every check

  - Where: `tools/new.sh` and its tests in `tools/tools_test.sh`, which check the files each generator writes and the lines it inserts, not that they compile.
  - Why it matters: a convention that changes (a base class's constructor, an anchor's neighbor, a lint rule) could leave a generator writing code that no longer compiles or lints, and nothing would say so until an author ran it. The `authoring-kit` change compiled, linted, and tested the output of all five generators by hand in a scratch worktree (59 tests, `spinel-doctor` clean).
  - Fix outline: a `make generators-check` target that runs every generator in a temporary worktree, then `make gen-config`, `make lint`, `make test-build`, and `make test-run` there, run by the checker when `tools/new.sh`, `carat.rb`, `EditorAssembly`, the handler bases, or `test/lint.rb` change rather than on every check, since it costs a full analysis of the library. The same holds for `tools/spinel/gen_respond_to_tables.rb`, the Ruby 4 port of Spinel's header generator (quality advisory at spinel-bump): no check compiles it, so a later pin that breaks it is found only at the next bump; compile it in `make tools-test` or in the same target.
  - Also: tools/tools_test.sh, carat.rb, test/lint.rb, tools/spinel/gen_respond_to_tables.rb
  - Category: pipeline
  - Added: 2026-11-03

  ## The generated action description passes the length check

  - Where: `tools/new.sh` (line 221 at `leader-layout`) writes the placeholder description `TODO: short description`, 23 characters, which the 1-to-32-character check of `test/use_cases_actions.rb` accepts. Quality advisory of `leader-layout`.
  - Why it matters: a forgotten description passes every check and ships to the key hints.
  - Fix outline: have the test reject a description starting with `TODO`, or generate an empty one so the check fails until it is written.
  - Also: test/use_cases_actions.rb
  - Category: pipeline
  - Added: 2026-11-05

  ### tools/new.sh:280 generated TODO description placeholder passes the description check (quality)

  - Where: tools/new.sh:280 for an ex command, tools/new.sh:221 for an action, and the check at test/use_cases_actions.rb:190.
  - Why: the generated placeholder TODO: short description is 23 characters, so the 1-to-32 length check passes an ex command or action that still ships the placeholder in the palette, weakening the rule that the test fails on an ex command without a description.
  - Fix: make both description checks also reject text starting with TODO.
  - Also: test/use_cases_actions.rb
  - Category: pipeline
  - Added: 2026-11-15

  ### tools/new.sh:275 hand-reflowed template comment (quality, style)

  - Where: tools/new.sh:275.
  - Why: the template comment was reflowed by hand, leaving the short line a handler that runs a use case takes it as a before a wrapped remainder.
  - Fix: rewrap the three lines to the file's width.
  - Category: pipeline
  - Added: 2026-11-15

  ### A placeholder comment in the generator now matches the bare assignment pattern
  - Location: tools/new.sh:133
  - Why: correctness: the existing comment '# fill TOKEN=VALUE...:' matches BARE_ASSIGN_RE, so the next change that edits that line fails the content gate on a placeholder; this change edits only the gate rules, so the line was left as is.
  - Fix: reword it to 'fill NAME=VALUE...', or skip shell comment lines in the configuration check.
  - Category: pipeline
  - Added: 2026-11-18

  ### Generator TODO placeholders can reach a merge (sprint-24 sweep quality)

  - Location: `tools/new.sh:176`, `:231`
  - Why: the generators write TODO placeholders into `docs/actions.md`, `docs/codebase-map.md`, and Ruby, and no check refuses one.
  - Fix: a docs-lint or lint check failing on a left placeholder.
  - Also: docs/actions.md, docs/codebase-map.md
  - Category: pipeline
  - Added: 2026-11-21
  The backlog entries, whole, from docs/backlog/tools/spinel/gen_respond_to_tables.rb.md (3):
  ## gen_respond_to_tables.rb repeats work and types its rows loosely

  - Where: `tools/spinel/gen_respond_to_tables.rb:95` (three `if`s map array names to arrays inside the family loop), line 101 (a second `uniq` after `family_names` already dedups), and lines 111, 138, and 156 (rows typed `Array[untyped]` where `Array[Row]` holds). Quality advisory at spinel-bump.
  - Why it matters: the port is read at every Spinel bump; the repeated lookups and loose types make it harder to compare with upstream and hide a wrong row from the analysis.
  - Fix outline: build one name-to-array hash before the loop, drop the second `uniq`, and type the rows `Array[Row]`.
  - Category: pipeline
  - Added: 2026-11-10

  ### gen_respond_to_tables types Row arrays as untyped

  - Location: tools/spinel/gen_respond_to_tables.rb:114, :141, :159 (sweep, quality).
  - Why: Array[untyped] where every element is a Row.
  - Fix outline: Array[Row].
  - Category: pipeline
  - Added: 2026-11-17

  ### Nothing checks the vendored Spinel header against its generator

  - Location: tools/spinel/gen_respond_to_tables.rb, docs/codebase-map.md:78 (sweep, quality).
  - Why: a drift shows only at the next SPINEL_REF bump.
  - Fix outline: a tools-test case or a CI step on a SPINEL_REF change running make spinel-header and diffing the header.
  - Also: docs/codebase-map.md
  - Category: pipeline
  - Added: 2026-11-17

## Task 10: The tools test's backlog is triaged against the cut-down test and its live entries fixed

- Source: docs/backlog/tools/tools_test.sh.md (46 entries)
- Heading: ## The queue budget test writes its filler twice; ## The workflow's verdict parsing has no test case; ## The backup's kept base and a failed backup deletion have no case; ## A tools test case repeats the spent-over case; ## tools_test cases grep the workflow source instead of testing behavior; ## The tools test's wait for the runner's stage fails silently; ## A tools test rebuilds the forged .git file by a round trip; ## Tooling header, refspec, and compare message drift; ## The tools test leaves the MODIFIED scenario and archived attestation paths untested; ## Leftovers of the commit hooks in the tools tests and the map; ## delivery-speed quality advisory at tools/tools_test.sh:1992; ## pr-on-push quality advisory at tools/tools_test.sh:558; ### ci_scope.sh fallbacks have no tools test (`ci-time` quality advisory); ## records-once quality advisory at tools/tools_test.sh:1564; ### Drop the duplicated contributor size test (quality advisory); ### Exercise the head tree and check-run filters in tools/tools_test.sh:172; ### Make each ci_scope expectation stand alone in tools/tools_test.sh:170; ### Drop the extra blank line in tools/tools_test.sh:188; ### Define merge_hook once in the guard hook tests; ### Stop hardcoding the hook count in the main-resolution check; ### Check the hook runs before the empty TMPDIR assertion; ### tools/tools_test.sh:2926 the wrapper status case never sees a failing status; ## The docs-lint line-start marker case does not prove the line-start rule; ## Static grep counts in tools_test prove text, not behavior; ### Records-only case labels ci_scope under RECORDS_RE; ### Scout tools_test cases grep the workflow source text; ### Pack-currency tools_test cases match prose by regex; ### Sprint-8 tools_test cases grep scout and workflow prose; ### No plan-needed case heads the feature lane; ### Lane and merge-main refusals have no tools-test case; ### The not-due parseDue case uses review-due's old text; ### checks-and-pr-lows test gap: the unstamped forged late-finding note is overwritten before it is checked; ### tools_test pins whole prose sentences; ### A lost runner's stage jobs keep running, and its test waits them out with a fixed sleep; ### The sprint and parallel-check tests grep source lines and sleep fixed seconds (sprint-13 quality); ### The planted-object case pins fsck's exact exit status (missing-test robustness); ### The unpinned-git case proves the add, not that the planted gates ran (missing test); ### No case for a merged sha git cannot resolve; ### No case refuses a carried review when the moved record names another head; ### No case pins the eight-character boundary of the bare assignment check; ### Fix-in-place round test checks only a hand-built state; ### 'workflow: a blocking round never settles' repeats other settle cases (review-lite quality advisory); ### Quality handler note test only greps the literal text; ### firstPassMiss cases duplicate each other; ### Sprint-row fixtures still write docs/backlog.md; ### The check round's carry has no end-to-end workflow test
- Where: tools/tools_test.sh:1 to :1932 (1,932 lines at da5159e, cut from 7,572 by the v1 removal (2573b13, #343) and to 1,878 by the trim-guard-rename-workflow change (915da83, #344)), its sections :81 (ci_scope.sh), :324 (metrics.sh), :367 (open_pr.sh), :510 (agent_guard.sh), :964 (docs_lint.sh), :1130 (new.sh), :1197 (spec_validate.sh), :1262 (gates.sh), :1384 (scan_text.sh), :1447 (make toolchain, pr_scan.sh), :1822 (bench/run.sh); the entries cite :157 to :1862 and :1992, :2499, :2718, :2790, :2795, :2833, :2845, :2926, :3441, :3442, :3493, :3691, :3701, :4063, :4301, :4303 past its end, most lines from before #343; tools/workflow_test.sh (the workflow's own tests, where a case about the deliver workflow now belongs); Makefile:445 (the tools-test target)
- Accepted when: each of the 46 entries is accounted for in the change's tasks.md and design: every entry whose cases no longer exist at the delivery's base (the run state, lanes, records, scout, groom, the sprint and parallel-check runs, the workflow v1 verdict and settle cases, the docs/backlog.md fixtures) closed as gone, naming the v1 removal (2573b13, #343) or the trim-guard-rename-workflow change (915da83, #344); every live entry re-pointed in the design at its current lines; every live entry fixed test first: a missing case added so that it fails against the defect it guards (shown by reverting or breaking that code in the red commit), a case that greps source or prose replaced by one that runs the tool, a fixed sleep replaced by a wait on the event; two headings recording one defect fixed once, the other closed as its duplicate; `make check-stage S=tools-test` and `make gates` pass
- Entry: the backlog entries, whole, from docs/backlog/tools/tools_test.sh.md (46):
  ## The queue budget test writes its filler twice

  - Where: the `queuesize` case of `tools/tools_test.sh` (line 1061 at 3a4db08), whose first `head -c 17369 /dev/zero` is cut again by a second `head -c` that sets the length. Quality advisory of `agent-inputs`.
  - Why it matters: the redundant stage makes the one length that matters harder to read and to change with the budget.
  - Fix outline: `head -c "$((17369 - $(wc -c < docs/queue.md)))" /dev/zero | tr '\0' x >> docs/queue.md`. Queued in `phase-shares`.
  - Category: pipeline
  - Added: 2026-11-04

  ## The workflow's verdict parsing has no test case

  - Where: `tools/tools_test.sh` line 295 covers the routing only by grepping the `RERUN_WORDS` source line of `.claude/workflows/deliver-change.js`; `checkVerdict`'s parsing (the `run_state:` prefix, a refusal, a verdict at another commit) has no case. Quality advisory of `pipeline-durability`.
  - Why it matters: a change to the verdict regexes could misroute a killed or superseded check into a fix round, or a failure into a rerun, without a test failing.
  - Fix outline: extract the verdict regexes into a contract the shell test feeds sample verdict lines through.
  - Also: .claude/workflows/deliver-change.js
  - Category: pipeline
  - Added: 2026-11-05

  ## The backup's kept base and a failed backup deletion have no case

  - Where: `tools/tools_test.sh` line 443 (`branch_base` says a later merge of `origin/main` keeps the base, and `drop_backup` reports a failed deletion, but neither path is tested). Quality advisory of `backup-secret-scan`.
  - Why it matters: a regression in either path passes `make tools-test`, and a wrong base lets the gates read too much or too little of the branch.
  - Fix outline: add a backup after merging a new main commit (the base unchanged) and a `drop_backup` against an unreachable origin (exit 1, the message naming `abandon`).
  - Category: pipeline
  - Added: 2026-11-05

  ## A tools test case repeats the spent-over case

  - Where: the case 'spent never stops a run' in `tools/tools_test.sh` (line 635 at `run-budgets`) repeats the exit-0 over case at line 629. Quality advisory of `run-budgets`.
  - Why it matters: the duplicate adds run time and a second place to update without covering anything more.
  - Fix outline: drop the case.
  - Category: pipeline
  - Added: 2026-11-06

  ## tools_test cases grep the workflow source instead of testing behavior

  - Where: `tools/tools_test.sh:1741`, also 1694-1696, 1746-1747, 1752-1755, 1762-1763 (periodic quality at 5722559).
  - Why it matters: the cases grep exact lines of `deliver-change.js`, `periodic-review.js`, and the agent files, so they pass whatever those lines do and fail on any rewording.
  - Fix outline: move each decision (security pass with files left, merge stop without a checked sha, partial periodic record, worktree name) into a pure helper run through js, and drop the source greps.
  - Category: pipeline
  - Added: 2026-11-07

  ## The tools test's wait for the runner's stage fails silently

  - Where: `tools/tools_test.sh` line 323 at d46ecff, the loop that waits for `stage.slow` to read `running` before superseding the runner. Quality advisory in `completion-docs`.
  - Why it matters: after 20 tries the loop falls through, so a slow runner surfaces as an unrelated supersede failure.
  - Fix outline: fail with a message naming the stage when `stage.slow` never reads `running`. Queued in `check-runner-safety`.
  - Category: pipeline
  - Added: 2026-11-07

  ## A tools test rebuilds the forged .git file by a round trip

  - Where: `tools/tools_test.sh` lines 1261 to 1263 at the `pinned-main` change; quality advisory of `pinned-main`.
  - Why it matters: a `cat`, `sed`, and `printf` round trip with a temporary file and `mv` does what one copy does, which makes the case harder to read.
  - Fix outline: `rm -rf "$proj/tmp/.planted/.git"`, then `cp "$proj/tmp/.base/.git" "$proj/tmp/.planted/.git"`.
  - Category: pipeline
  - Added: 2026-11-09

  ## Tooling header, refspec, and compare message drift

  - Where: `tools/tools_test.sh` line 2 (the header omits the tool-call caps section at line 1879 and the workflows' js cases); `tools/gates.sh` line 135 and `tools/agent_guard.sh` line 103 (the default fetch refspec defined twice); `tools/metrics.sh` line 105 (compare says the figures grew when a strict metric was only not measured), at 31919d9. Periodic quality. Queue items `run-budgets-tidy` (header, compare) and `merge-gate-tidy` (refspec, with merge-gate-integrity's open quality advisories).
  - Why it matters: a header that misleads a reader, one rule in two places, and a failure message naming the wrong cause.
  - Fix outline: list both sections in the header; define the refspec once in `tools/rules.sh` for the gates, the guard's copy under an equality case; say "grew or were not measured".
  - Also: tools/gates.sh, tools/agent_guard.sh, tools/metrics.sh, tools/rules.sh
  - Category: pipeline
  - Added: 2026-11-09

  ## The tools test leaves the MODIFIED scenario and archived attestation paths untested

  - Where: `spec_file` in `tools/tools_test.sh` (line 1652 at the `implement-contracts-b` change) has no MODIFIED section, and no case attests a scenario in an archived proposal. Quality advisory of `implement-contracts-b`.
  - Why it matters: the MODIFIED branch of `gate_scenarios` and the archive path of the stays attestation in `gate_docs` can break without a failing case.
  - Fix outline: add a MODIFIED scenario to `spec_file` and a case whose attestation lives in an archived proposal under `openspec/changes/archive/`.
  - Category: pipeline
  - Added: 2026-11-09

  ## Leftovers of the commit hooks in the tools tests and the map

  - Where: `tools/tools_test.sh:1754` (the case `pr_scan: the base's scanner reads a head that replaces the scanner` runs `$here/pr_scan.sh`, which already used the scanner beside it, so it passes without the change and proves nothing about `scan.yml`'s base checkout; the grep case after it does); `tools/tools_test.sh:846` (the review-due case still says it names the commit hooks and touches `.githooks/pre-commit`); `tools/tools_test.sh:1696` (about 20 lines build a stand-in Spinel repository and run the full `make toolchain` target to show `core.hooksPath` stays unset, which the grep case at 1718 already proves); `docs/codebase-map.md:48` (two parentheticals run together: `(a copy of rules.sh's) (core.hooksPath among them)`). Quality advisories of the `remove-commit-hooks` review.
  - Why it matters: the case name describes hooks that no longer exist, the stand-in repository is speculative generality that costs test time, and the map line reads unlike its neighbor.
  - Fix outline: rename the pr_scan case to state the contract it guards (`pr_scan.sh` reads the scanner beside itself, never the checkout's) or drop it; rename the review-due case to say it names a re-added `.githooks` file (or drop `[.]githooks/` from `REVIEW_AREAS` and the case); keep only the grep case at 1718 and remove the fakespinel and tooled setup and its case; merge the map's parentheticals into `(a copy of rules.sh's, core.hooksPath among them)`, as the `gates.sh` line above reads.
  - Also: docs/codebase-map.md
  - Category: pipeline
  - Added: 2026-11-11

  ## delivery-speed quality advisory at tools/tools_test.sh:1992

  - Where: `tools/tools_test.sh:1992`. Delivery review of `delivery-speed` (quality advisory) at 2dcfd3d.
  - Why it matters: sed s/^None$/None/ body.md is a no-op substitution used as a copy.
  - Fix outline: cp body.md session.md.
  - Category: pipeline
  - Added: 2026-11-11

  ## pr-on-push quality advisory at tools/tools_test.sh:558

  - Where: `tools/tools_test.sh:558`. Delivery review of `pr-on-push` (quality advisory) at e873e89.
  - Why it matters: the open_pr cases prove no refusal of a branch with two new pr.md files, of a title with forbidden text at gate, or of a bad WAIT_STEP.
  - Fix outline: add one expect case for each.
  - Category: pipeline
  - Added: 2026-11-11

  ### ci_scope.sh fallbacks have no tools test (`ci-time` quality advisory)

  - Location: `tools/tools_test.sh:173`.
  - Why it matters: the new fallbacks of `tools/ci_scope.sh` (no PR or HEAD_SHA, a green head that cannot be fetched, the GREEN_LOOKUPS limit) have no case.
  - Fix outline: add an expect case for each, run=true.
  - Also: tools/ci_scope.sh
  - Category: pipeline
  - Added: 2026-11-11

  ## records-once quality advisory at tools/tools_test.sh:1564

  - Location: tools/tools_test.sh:1564, the rules: the records-only list is named once case.
  - Why: the case packs two greps, a sed, and comma-joined printf output into one sh -c line that is hard to read and to diagnose on failure.
  - Fix outline: two plain expects, one that grep -l of the literal path list over tools/*.sh names only rules.sh and one per reader that it names RECORDS_RE.
  - Category: pipeline
  - Added: 2026-11-12

  ### Drop the duplicated contributor size test (quality advisory)

  - Where: `tools/tools_test.sh:2499`
  - Why it matters: the contributor size test repeats the new docs_lint budget and greps its literal line, so a budget change must be made twice.
  - Fix outline: rely on the docs-lint budget and drop the test, or keep only the size check.
  - Category: pipeline
  - Added: 2026-11-14

  ### Exercise the head tree and check-run filters in tools/tools_test.sh:172

  - Location: tools/tools_test.sh:172, the ci_scope error cases (quality advisory, tests).
  - Why: the new cases fail only the number query or every query (where head fails first), so the hex filter on head_tree and the digits filter on passed in the push branch are never exercised.
  - Fix: add `err_scope tree.sha` and `err_scope check-runs` expectations asserting run=true.
  - Category: pipeline
  - Added: 2026-11-14

  ### Make each ci_scope expectation stand alone in tools/tools_test.sh:170

  - Location: tools/tools_test.sh:170 (quality advisory, test independence).
  - Why: `well_formed` reads `$work/scope-out` left by the preceding `err_scope` expectation, so each pair depends on its order.
  - Fix: have one helper run `err_scope` and then check the file, so each expectation stands alone.
  - Category: pipeline
  - Added: 2026-11-14

  ### Drop the extra blank line in tools/tools_test.sh:188

  - Location: tools/tools_test.sh:188 (quality advisory, style).
  - Why: the added ci_scope block ends with a blank line before the existing one, leaving two blank lines before the green_pr comment where the file uses one.
  - Fix: drop the extra blank line at 188.
  - Category: pipeline
  - Added: 2026-11-14

  ### Define merge_hook once in the guard hook tests

  - Location: tools/tools_test.sh:1575 (quality advisory, duplication; also reported at 1562 against an earlier revision).
  - Why: the merge-hook case inlines a copy of merge_hook (defined at 1647) with its own GIT_CONFIG_COUNT env instead of answered, so the two copies can drift.
  - Fix: define merge_hook once above the hook cases, wrapped in answered, and call it from the merge-hook case.
  - Category: pipeline
  - Added: 2026-11-14

  ### Stop hardcoding the hook count in the main-resolution check

  - Location: tools/tools_test.sh:1538 (quality advisory, brittle check; also reported at 1534).
  - Why: the check that every hook line resolves main the same way hardcodes ^10 1$, so adding an agent or a hook fails it with no drift.
  - Fix: assert only that the unique count is 1 and that the line count equals the number of command: lines under .claude/agents.
  - Category: pipeline
  - Added: 2026-11-14

  ### Check the hook runs before the empty TMPDIR assertion

  - Location: tools/tools_test.sh:1597 (quality advisory, vacuous test).
  - Why: the two hook runs before it discard their status and output, so if the hook failed before mktemp, or mktemp ignored TMPDIR, the empty directory still passes.
  - Fix: wrap the two runs in expect with their 0 and 2 statuses, or assert the directory was used.
  - Category: pipeline
  - Added: 2026-11-14

  ### tools/tools_test.sh:2926 the wrapper status case never sees a failing status

  - Where: tools/tools_test.sh:2926, the case named 'the wrapper keeps spinel's status'.
  - Why: it only runs a stub that exits 0, so a wrapper that lost a failing status (spinel-doctor then reading a missing .c) would still pass (quality advisory, tests).
  - Fix: add a stub run exiting non-zero and expect that status, plus diagnose-one and dev-build pass cases.
  - Category: pipeline
  - Added: 2026-11-15

  ## The docs-lint line-start marker case does not prove the line-start rule

  - Location: tools/tools_test.sh:1829
  - Why: the case 'a marker not at a line start does not count' rewrites the marker to 'An exception', which a substring match would not find either, so the line-start rule stays unproven.
  - Fix: put the marker mid-line (for example 'Note: The user-approved exception ...') and expect the failure.
  - Source: quality advisory, brief-only-relay.
  - Category: pipeline
  - Added: 2026-11-15

  ## Static grep counts in tools_test prove text, not behavior

  - Location: tools/tools_test.sh:2718
  - Why: the static cases counting the word args and the agentType: contributor call site prove text, not behavior, and break on any new mention or call site.
  - Fix: keep the startInput and contributorTask behavior cases and drop or narrow the grep counts.
  - Source: quality advisory, brief-only-relay.
  - Category: pipeline
  - Added: 2026-11-15

  ### Records-only case labels ci_scope under RECORDS_RE

  - Location: tools/tools_test.sh:1862
  - Why: the records-only case now counts ci_scope by its documentation call yet still prints it under the label RECORDS_RE, which ci_scope.sh no longer names.
  - Fix: drop ci_scope from that list (documentation is in rules.sh, already counted) or label the readers by what they call.
  - Category: pipeline
  - Added: 2026-11-16

  ### Scout tools_test cases grep the workflow source text

  - Location: tools/tools_test.sh:2790
  - Why: 'no scout start without a needed area' and 'the area plan is measured apart' grep the workflow's source text, so a reformatting breaks them and a logic change can pass.
  - Fix: drop the source-text greps, since the scoutTargets cases already prove the behavior, or test the phase through a stubbed measured.
  - Category: pipeline
  - Added: 2026-11-16

  ### Pack-currency tools_test cases match prose by regex

  - Location: tools/tools_test.sh:2795
  - Why: the pack-currency cases (2795, 2797, 2798) match the prose of PACK_CURRENT, the workflow source, and scout.md by regex, so a rewording breaks them and they prove no behavior, the pattern of the advisory at tools/tools_test.sh:2790.
  - Fix: keep one case that PACK_CURRENT reaches the area-plan prompt through a stubbed agent, or accept them as wording guards and say so in a comment.
  - Category: pipeline
  - Added: 2026-11-16

  ### Sprint-8 tools_test cases grep scout and workflow prose

  - Location: tools/tools_test.sh:2833, :2836, :2840, :2936 (sprint-8 review, quality); queued in `prose-grep-cases`.
  - Why: the cases grep scout.md steps and contributorTask text; they break on rewording and prove no behavior.
  - Fix: fold into `prose-grep-cases`, keeping the js-evaluated helper cases.
  - Category: pipeline
  - Added: 2026-11-16

  ### No plan-needed case heads the feature lane
  - Location: tools/tools_test.sh:1360
  - Why: every plan-needed case puts the head in docs/queue-backlog.md, so nothing proves a change heading docs/queue-feature.md is taken as written
  - Fix: add an expect with the change as item 1 of docs/queue-feature.md printing not needed: NAME heads docs/queue-feature.md
  - Also: docs/queue-backlog.md, docs/queue-feature.md
  - Category: pipeline
  - Added: 2026-11-16

  ### Lane and merge-main refusals have no tools-test case
  - Location: tools/tools_test.sh:1593; tools/run_state.sh:2330, :2365, :2383-2385
  - Why: missing test: no case covers lane-open or lane-close over a non-worktree tmp/.lane-CHANGE, nor merge-main on a detached HEAD, on main, or with a dirty tracked tree.
  - Fix: add one refusing expect case each.
  - Also: tools/run_state.sh
  - Category: pipeline
  - Added: 2026-11-17

  ### The not-due parseDue case uses review-due's old text
  - Location: tools/tools_test.sh:3442
  - Why: missing test: the case feeds parseDue 'for the next package step', which review_due no longer prints (now 'for its records change, sprint-N-records'), so the case no longer tracks the real output and a regression in parsing the new line goes unseen.
  - Fix: use review_due's current not-due line in the fixture, or capture it from review_due itself.
  - Category: pipeline
  - Added: 2026-11-17

  ### checks-and-pr-lows test gap: the unstamped forged late-finding note is overwritten before it is checked
  - Location: tools/tools_test.sh:986
  - Why: the unstamped forged note.7 is overwritten by the following `state note history overrun`, numbered by the note count plus one (7), so the without-a-stamp case of late_findings is never exercised.
  - Fix: set the forged notes after the overrun note or at numbers above the next note number.
  - Category: pipeline
  - Added: 2026-11-17

  ### tools_test pins whole prose sentences

  - Location: tools/tools_test.sh:3493 (sweep, quality).
  - Why: the planner and lanes cases grep -F whole sentences of planner.md and CLAUDE.md, so any rewording fails tools-test.
  - Fix outline: pin each rule's key terms.
  - Also: CLAUDE.md
  - Category: pipeline
  - Added: 2026-11-17

  ### A lost runner's stage jobs keep running, and its test waits them out with a fixed sleep
  - Location: tools/tools_test.sh:558, check_lost in tools/run_state.sh
  - Why: the fixed `sleep 3` is timing-fragile and shows that check_lost leaves a hard-killed runner's stage jobs running, writing into the stage logs the next check reuses.
  - Fix: have check_lost stop the lost runner's process group (setsid makes its pid the group id) and drop the sleep from the test.
  - Also: tools/run_state.sh
  - Category: pipeline
  - Added: 2026-11-17

  ### The sprint and parallel-check tests grep source lines and sleep fixed seconds (sprint-13 quality)
  - Location: tools/tools_test.sh:3701, :472, :558.
  - Why: the sprint tests grep exact lines of sprint-planning.js (const reviewed, const swept, const plan), so reformatting breaks them, and the parallel-check tests depend on 1 s and 4 s stage timings (sleep 3) and may flake on a loaded CI.
  - Fix: test through exported helpers with js as the securityLine test does, and wait on the job status files or run state records. Queue item `prose-grep-cases`.
  - Category: pipeline
  - Added: 2026-11-17

  ### The planted-object case pins fsck's exact exit status (missing-test robustness)
  - Location: tools/tools_test.sh:3441
  - Why: the case expects exit status 3, the OR of git's internal fsck error bits (object plus reachability), which another git version may report differently, so the case can fail with the gate still working.
  - Fix: assert that the line fails and its output names the mismatch, without the exact status.
  - Category: pipeline
  - Added: 2026-11-17

  ### The unpinned-git case proves the add, not that the planted gates ran (missing test)
  - Location: tools/tools_test.sh:157 (the case an unpinned git would run the replaced gates past fsck)
  - Why: the case sends the line's output to /dev/null and only cats the checked-out gates.sh, so it proves the worktree add followed the replace ref, not that fsck passed and the planted gates ran.
  - Fix: assert the line's own output, sh -c "$2" 2>/dev/null expecting ^planted$, instead of the cat.
  - Category: pipeline
  - Added: 2026-11-17

  ### No case for a merged sha git cannot resolve
  - Location: tools/tools_test.sh:311
  - Why: the proposal counts a reported merged sha git cannot resolve (a mistyped hash) as a disagreement, but only a resolvable pushed head is tested, so a regression in that path would pass tools-test.
  - Fix: add an expect running phase CHANGE merge merged with a hex value naming no commit and checking that the squash commit is recorded and the merge-disagreement note is written.
  - Category: pipeline
  - Added: 2026-11-17

  ### No case refuses a carried review when the moved record names another head
  - Location: tools/tools_test.sh:860
  - Why: missing test: the head check of the moved record behind a carried review has no case proving a record from an earlier head is refused.
  - Fix: run moved to exit 0 at one head, commit, and expect review carried=1 at the new head refused.
  - Category: pipeline
  - Added: 2026-11-18

  ### No case pins the eight-character boundary of the bare assignment check
  - Location: tools/tools_test.sh:2845
  - Why: missing test: a workflow line such as 'id-token: write' in a .yml file, the most edited configuration kind, passing is untested, so a later edit of the value length could refuse it unnoticed.
  - Fix: add a pass case for a seven-character value in config/app.yml beside the refused eight-character one.
  - Category: pipeline
  - Added: 2026-11-18

  ### Fix-in-place round test checks only a hand-built state
  - Location: tools/tools_test.sh:3691
  - Why: the case named for the fix-in-place round only checks passedAt on a hand-built state and inPlaceCheck, so the alone branch of rounds() (contributor fix start, continue, check and both reviews again) and the reviews() wiring of reviewFindings (security only in_change non-blocking, quality advisories) are unexercised; raised twice by the quality review, merged here.
  - Fix: extract the end-of-round decision into a helper returning the next step and test it, or drop the claim from the case name.
  - Category: pipeline
  - Added: 2026-11-18

  ### 'workflow: a blocking round never settles' repeats other settle cases (review-lite quality advisory)

  - Location: tools/tools_test.sh:4063
  - Why: the rewritten case repeats 'workflow: findings in place ride with the blocking ones' (line 4084, inPlaceRound(true, ...) is 'with') and the alone case of line 4086, and its settleFrom element repeats line 4049, so it adds no proof and costs upkeep.
  - Fix: drop it from settle_js (and inPlaceRound from settle_js's names) and cite the place_js cases in tasks.md 2.6
  - Category: pipeline
  - Added: 2026-11-19

  ### Quality handler note test only greps the literal text
  - Location: tools/tools_test.sh:4303
  - Why: the handler case only greps the literal note text, so the order (re-raises removed before misses are noted) and that an unmarked finding is not noted go unexercised.
  - Fix: move the quality blocking split into a pure helper returning the raised and missed findings and test it through speed_js.
  - Category: pipeline
  - Added: 2026-11-19

  ### firstPassMiss cases duplicate each other
  - Location: tools/tools_test.sh:4301
  - Why: the firstPassMiss case at 4301 and the marker case at 4305 both prove a marked finding counts.
  - Fix: fold the unmarked case of 4301 into the 4305 case and drop 4301.
  - Category: pipeline
  - Added: 2026-11-19

  ### Sprint-row fixtures still write docs/backlog.md

  - Location: `tools/tools_test.sh`, the `printf '# Backlog\n' > docs/backlog.md` lines of the sprint-row and groom-refusal fixtures (four of them, near the "groomed sprint row" cases).
  - Why: groom no longer reads the file, so the lines are inert fixture noise that suggests the old layout.
  - Fix: drop them, or write `docs/backlog/_general.md` where a fixture needs a backlog file.
  - Category: pipeline
  - Added: 2026-11-21

  ### The check round's carry has no end-to-end workflow test
  - Location: `tools/tools_test.sh` (the carried cases), `.claude/workflows/deliver-change.js` (`rounds`)
  - Why: the tests prove `carryWanted`, `carriedRun`, the command, and the source order of the carry before the checker start, but `rounds` has no harness, so the wiring (the check record, budget note, and bench phase taking the carried result) is read, not run
  - Fix: add a harness for `rounds` with a stub agent and `recordStart`, and assert no checker start and `phase.check` queued at the head when `carried` answers
  - Also: .claude/workflows/deliver-change.js
  - Category: pipeline
  - Added: 2026-11-23
