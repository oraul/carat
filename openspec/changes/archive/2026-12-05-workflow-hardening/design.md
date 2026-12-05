# Design: harden the workflow's resume and recovery

## Tests

Every task names a group of its own in tools/workflow_test.sh, written to fail before its fix, and every new group joins the default list, so `make check-stage S=tools-test` holds it. The rows drive the script the way the existing rows do: `js` evaluates a top-level function or constant of deliver.js, `flow2` runs the whole script with agent() stubbed and prints its labels, commands, and result, and the guard and workflow.sh rows run the tools on a throwaway directory. New flow2 scenarios are added to the stub; an existing row whose exact text a fix changes (the tdd call's label and command) is updated in the red commit of that task.

## The runner's answers (theme 1: sprint tasks 1, 2, and 8)

runnerResult (task 1.1) drops trailing "[exited with code N]" lines, which the runner's tool sometimes appends after the command's own output, before it reads the last line as `run-exit=N`; the run-exit line is the one before them, not the last line.

shell (task 1.2) runs a command once more when the answer holds no run-exit line, the same rule for every command: the open count, the settled check, a tdd wait, and the rest. A second answer without one fails closed as today, and a contradiction (exit 0 with a failure in the output) still runs once more. The session copy's per-call retries with a changed text (`&& true`, `&& :`) are not ported: one retry inside shell() covers every command.

The detached tdd run (task 1.3) replaces the one runner start that held the whole proof, which outlived the runner's ten-minute command limit on a long sprint. A start removes the log `build/workflow/CHANGE/tdd-HEAD12.log` (HEAD12 the first 12 digits of the head under proof) and runs `setsid nohup sh -c 'TOOL tdd CHANGE > LOG 2>&1; echo "run-exit=$?" >> LOG'` in the background, printing `started`. Up to 14 waits follow, each a runner start that checks HEAD is still the head under proof, polls the log once a second for 540 seconds for its run-exit line, and prints the log without that line and exits with its code, or prints `still running` and exits 75. After 14 waits verify fails with "the tdd proof did not finish within two hours".

A wait whose output ends in `still running` (task 1.4) counts as still running whatever its exit, 75, another code, or none, since the runner can drop the run-exit line from it: the next wait follows, and no contributor start and no new tdd start. A finished log's run-exit decides the result.

The second attempt (task 1.5) runs the subshell form `( CMD; ); echo "run-exit=$?"`, for a runner that drops the opening brace of `{ CMD; }; echo "run-exit=$?"` (bash then answers "syntax error near unexpected token `}'" and prints no run-exit line). The first attempt keeps the brace form: the subshell form is not as good from the start, since the session never met a lost parenthesis and the brace form is the one every guard row reads. The semicolon before the closing parenthesis keeps the runner guard's push form, which admits the workflow's push only when `;`, `&&`, or the end follows it; a guard row shows the push in the subshell form still passes.

Resume reuse is positional (task 1.6): the workflow replays the longest unchanged prefix of agent() calls, so a call that is added on a resume, and not on the recorded run, makes every later call run live. Two parts keep the sequence stable. The runner is given the subshell form in the same start, to run itself once when the first form's output holds no run-exit line, so the slip met on 2026-12-04 (the dropped brace) is repaired inside the one start and adds no agent call; `.claude/agents/runner.md` says so, its "no retry" rule naming this one fallback. The script's own retry is a function of the answer alone, never of a counter or a changed command text, so a resume that replays the answer replays the retry too. A flow2 row records a run in which one runner call needed its retry, resumes from that record with a stub that replays each call whose prompt equals the recorded one at its position, and shows no call run live.

## The agent starts (theme 2: sprint task 3)

agent() throws when an agent ends without calling StructuredOutput. One helper starts every agent: on a throw it starts it once more with the same prompt and options; on a second throw it returns a miss. A contributor's miss is a partial start (`{ status: 'partial' }`), so the loop counts the open tasks again and goes on or stops by nextLoop as for any partial start; a miss of the reviewer, planner, archive or body start, or merger stops the run with a reason naming the agent and its label.

## The ship steps (theme 3: sprint tasks 4 to 7)

After a conflict's merge or a CI fix (task 3.1), verify runs; when it fails and fewer than 3 verifies have run, a contributor start gets "The verify step failed after merging main. Fix the cause, test first where it is a behavior, and commit:" with the failure, labelled `contributor: verify fix after STATUS SHIP.N`; the third failure stops the run with "verify after STATUS: ...".

atReviewed becomes a function (task 3.2), so the push's head check names the reviewed head the push runs at, after a late review moved it.

A push that fails with FAIL lines (task 3.3) starts the contributor with those lines, its prompt naming, for a README docs FAIL, an update of README.md or the "- README.md: unchanged, REASON" line in the archived proposal; then the late review, verify with up to 2 contributor fixes, and the push run again, up to 2 contributor fixes of the push, at the first push and after a merge of main. A third failure, or one with no FAIL line, stops the run as today.

Each runner command that runs a gate group of the copy (task 3.4), the push, the merge gates, and the push after a merge of main, first fetches origin main and archives its tools/ into `.git/workflow/CHANGE` again, so a resumed run, whose Prepare replays from the cache, judges the branch with the newest main's checks. The copy stays under the main checkout's .git, out of the worktree and the branch.

Before `workflow.sh pr` (task 3.5), the push copies the archived pr.md committed at HEAD, when there is one, back into the state's body.md (its lines after the title and the blank line) and its title file (its first line). pr.md is the title, a blank line, and the body, so pr then writes the same text, and a pr.md fixed by a later commit is kept instead of being rebuilt from the older body.md a replayed body start left. A fresh pr.md, with none committed, still writes from the body start's files.

## The tdd owner (theme 4: sprint task 9)

`.claude/agents/contributor.md` says never to start `sh tools/workflow.sh tdd`, which the workflow starts (task 4.1). The contributor profile of `tools/agent_guard.sh` refuses a Bash call that runs `workflow.sh tdd` in each form the guard reads, a path to main's copy, a leading cd, a chained command, by a reason of its own (only the workflow starts tdd); main's guard already refuses every script but tools/gates.sh, tdd among them, with one generic reason, so the rule adds the named reason and widens nothing: open, sprint-check, and pr keep the answer they have today, and a row shows the tdd reason never reaches them; the runner's profile in `tools/workflow_guard.sh` is unchanged and still runs tdd (task 4.2). The detached start records its process group in `build/workflow/CHANGE/tdd.pgid` and, before it starts, ends the group recorded there when it is not its own (task 4.3).

## The args and the agent files (theme 5: sprint tasks 10 to 12)

`reviews` in the args (task 5.1) is an integer from MAX_REVIEWS to MAX_GRANTED_REVIEWS (30); the limit of the review loop is that number, and the report holds "the user granted N review rounds". Any other value is an invalid args stop, and meta.whenToUse names the field. No change name appears in the limit.

contributor.md states the one line shape the settled check reads (task 5.2), "- [x] ID FINDING TITLE (finding: FINDING TITLE) [review] (test: COMMAND)", `[review]` right before the closing proof and nothing after it; no contributor prompt of deliver.js carries the shape.

The contributor's model line reads the top short tier alias (task 5.3), the last alternative of TIERS in tools/rules.sh, read from TIERS by the row so the scanner passes the test file; reviewer, runner, and merger keep their lines.

## Review round 1.1 (theme 6)

A failed tdd proof whose output is empty (task 6.1), a wait at another head than the one under proof, which fails and prints nothing, or a tdd run that exits non-zero with no output, must not read as a passed verify, since every caller of verify reads an empty string as a pass: verify returns "the tdd proof failed with no output (exit N), the head may have moved" in its place, and a stage failure with no output names the stages step the same way.

A runner start that misses twice (task 6.2) comes back from shell() marked missed, the why naming the runner and its label. verify returns it as a stop, never as a failure to fix, so the Verify loop, settled(), and verifyFixed() stop the run with that reason; the push stops on it instead of reading it as a failed push, and the merge of main stops on it instead of handing it to the contributor as a conflict. No contributor start follows a runner miss, so no fix is spent and no commit moves HEAD under a detached tdd run.

The runner's fallback trigger (task 6.3) is worded, in `.claude/agents/runner.md` and in the prompt shell() builds, as "when no line run-exit=N is in the output, ignoring a trailing [exited with code N] line", so a run-exit line followed by the line the runner's tool appends never makes the runner run the command a second time, which would repeat a non-idempotent step such as a commit, a push, or a tdd start.

## Review round 1.2 (theme 7)

start() reads the error agent() threw (task 7.1). Only an error whose text names StructuredOutput is a miss: it is started once more, and a second one keeps today's handling (a contributor's a partial start, any other agent's a stop naming the agent). Any other error (an unknown agent type, a schema error, an abort) is not retried and is never read as a miss: the start comes back failed, its why naming the agent, its label, and the error's text, so the run stops with that reason, a contributor's included, since no partial start can repair it. The log line of every throw carries the error's text.

## Review round 1.3 (theme 8)

The push fix prompt (task 8.1) no longer asks the contributor to run `sh tools/workflow.sh pr CHANGE` and commit pr.md: the contributor profile of `tools/agent_guard.sh` runs no script but tools/gates.sh, so the call was refused, and the push command itself runs pr and commits pr.md. The prompt keeps the `BASE=origin/main sh tools/gates.sh static` proof.

A tdd wait (task 8.2) takes the run's recorded group file too. While the log has no run-exit line, the wait reads that file each second: a group that is gone (no live member), or no group recorded while the log exists or after the first 10 seconds, means the run ended without its run-exit line (killed, the machine restarted, or the detached start never ran), and the wait prints "the tdd run ended without its run-exit line" and exits 1 at once, so verify hands that reason on instead of 14 waits of 540 seconds each. A run that ends on its own writes run-exit before it drops its group file, so a finished log always decides first.
