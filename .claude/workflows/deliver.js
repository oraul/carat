export const meta = {
  name: 'deliver',
  description: 'The workflow: plan every request, or deliver one planned change: the OpenSpec loop, a security and a code review of the diff, verify, package, merge',
  whenToUse: 'The user names a planned change to deliver ({ change, branch }), or asks for the plans to be written ({ change, branch, plan }); add decided, a list of the finding titles the user decided (12 characters or more each), whenever the user has answered a stopped question about a review finding; add reviews, the review rounds the user granted for this one run (10 to 30), whenever the user grants more than 10',
  phases: [
    { title: 'Prepare', detail: 'the worktree and the preflight' },
    { title: 'Build', detail: 'the OpenSpec loop: explore, propose, apply, one theme a start' },
    { title: 'Review', detail: 'a security review and a code review of the diff, every finding looping back' },
    { title: 'Verify', detail: 'archive, the check, and the red and green commits' },
    { title: 'Ship', detail: 'the outcome, the pull request text, the push, and the merge' },
  ],
}

// The workflow (docs/workflow.md). Agents do judgment work: the planner
// writes the plans, the contributor edits, the reviewer reads. Every
// mechanical step is a command of tools/workflow.sh or git that the runner
// agent runs and returns as { exit, output }; this script decides from the
// exit code alone.

const MAX_STARTS = 10
const MAX_REVIEWS = 10
// the most review rounds args.reviews may grant one run
const MAX_GRANTED_REVIEWS = 30
const MAX_SHIPS = 3
// the detached tdd proof: each wait is one runner start of at most 540
// seconds, under the runner's ten-minute command limit, 14 of them two hours
const MAX_TDD_WAITS = 14
const TDD_WAIT_SECONDS = 540
// a check stage: the same waits of at most 540 seconds, at most 4, and a ceiling
// of 800 seconds a stage (the user's figure for tools-test), never raised
const STAGE_WAIT_SECONDS = 540
const MAX_STAGE_WAITS = 4
const STAGE_CEILING = 800
// a stage that passes at 450 seconds or more, three quarters of the runner's
// 600 second command limit, is flagged in the report; it is a warning only, it
// never fails or skips a stage and never raises the ceiling
const STAGE_FLAG = 450
// norm: a title as lowercase words, every run of other characters one space.
const norm = (x) => String(x).toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim()
const MIN_TITLE = 12
const TRAILER = 'Co-Authored-By: Claude <noreply@anthropic.com>'

// nextLoop: after a contributor start, whether the OpenSpec loop goes on.
function nextLoop({ open, closed, starts, ceiling }) {
  if (starts === 0) return 'continue'
  if (open === 0) return 'done'
  if (starts >= ceiling) return 'stop-ceiling'
  if (closed <= 0) return 'stop-no-progress'
  return 'continue'
}

// runnerResult: every command prints "run-exit=N" last, and N decides: the
// runner's own exit field is ignored, and a missing line fails closed. An
// exit 0 whose output reports a failure is a contradiction, run again once.
// The output comes back without that line. The runner's tool sometimes
// appends "[exited with code N]" after it: the run-exit line is the one
// before those lines, not the last line.
function runnerResult(r) {
  const text = String((r && r.output) || '').replace(/(\n[ \t]*\[exited with code -?[0-9]+\][ \t]*)+\s*$/, '')
  const m = text.match(/(?:^|\n)run-exit=([0-9]+)\s*$/)
  const output = m ? text.slice(0, m.index) : text
  if (!m) return { ok: false, exit: null, contradiction: false, output }
  const exit = Number(m[1])
  const contradiction = exit === 0 && /(^|\n)(FAIL\b|refused\b|make: \*\*\*)/.test(output)
  return { ok: exit === 0 && !contradiction, exit, contradiction, output }
}

// The shell text the detached tdd proof and the detached check stages share,
// each run's log ending in its own run-exit line.
// GROUP_ALIVE: succeeds while a process of the group $p lives, a zombie not.
const GROUP_ALIVE = `ps -eo pgid=,stat= | awk -v p="$p" '$1 == p && $2 !~ /^Z/ { f = 1 } END { exit !f }'`
// RUN_DONE: succeeds when the log $f holds the run-exit line.
const RUN_DONE = `grep -q '^run-exit=' "$f" 2>/dev/null`
// RUN_EXIT: the exit status the log $f holds.
const RUN_EXIT = `(exit "$(sed -n 's/^run-exit=//p' "$f" | tail -n 1)")`

// endGroup: the commands that end the process group recorded in PIDF (TERM,
// then KILL after GRACE seconds) when its leader is the group's own, the
// group is not the running shell's own, and the leader's command line holds
// MARKER.
function endGroup(marker, pidf, grace) {
  return `p=$(cat ${pidf} 2>/dev/null); case "$p" in ""|*[!0-9]*) ;; *) if test "$(ps -o pgid= -p "$p" | tr -d " ")" = "$p" && test "$p" != "$(ps -o pgid= -p $$ | tr -d " ")" && ps -ww -o args= -p "$p" | grep -q -F "${marker}"; then kill -TERM -"$p" 2>/dev/null; for s in $(seq 1 ${grace}); do ${GROUP_ALIVE} || break; sleep 1; done; ! ${GROUP_ALIVE} || kill -KILL -"$p" 2>/dev/null; fi ;; esac`
}

// runEnded: succeeds when a run ended without its run-exit line: its group in
// PIDF gone, or no group recorded while the log $f exists or after the first
// 10 seconds of the loop's $s.
function runEnded(pidf) {
  return `{ p=$(cat ${pidf} 2>/dev/null); case "$p" in ""|*[!0-9]*) test -e "$f" || test "$s" -gt 10 ;; *) ! ${GROUP_ALIVE} ;; esac; } && ! ${RUN_DONE}`
}

// detachedStart: the command that first ends an earlier detached run (the
// group in PIDF whose leader's command line holds MARKER, TERM, then KILL
// after 10 seconds), drops the FILES it left, then runs the shell SCRIPT
// detached, in a session of its own with no input, and prints "started" at
// once.
function detachedStart(marker, files, pidf, script) {
  return `{ ${endGroup(marker, pidf, 10)}; true; } && rm -f ${files} && { setsid nohup sh -c '${script}' > /dev/null 2>&1 < /dev/null & } && echo started`
}

// tddStart: the command that first ends an earlier detached run of the
// change, the process group recorded in PIDF when its leader is a tdd run
// of CHANGE and the group is not the starting shell's own (TERM, then KILL
// after 10 seconds), then starts the proof of every done task detached,
// into the log LOGF, the run's own exit appended as its last line, its
// group recorded in PIDF and dropped when it ends on its own, and prints
// "started" at once.
function tddStart(tool, change, logf, pidf) {
  return detachedStart(`tdd ${change} >`, `${logf} ${pidf}`, pidf, `echo $$ > ${pidf}; ${tool} tdd ${change} > ${logf} 2>&1; echo "run-exit=$?" >> ${logf}; test "$(cat ${pidf} 2>/dev/null)" != $$ || rm -f ${pidf}`)
}

// tddWait: the command that waits at most SECONDS for that log, at the head
// H under proof: a finished log is printed without its run-exit line and
// exits with its code; a run that ended without that line (its group in
// PIDF gone, or no group recorded while the log exists or after the first
// 10 seconds: killed, or never started) prints a reason and exits 1 at
// once; an unfinished one prints "still running" and exits 75. A run that
// ends on its own writes run-exit before it drops PIDF, so the log decides.
function tddWait(h, logf, seconds, pidf) {
  return `test "$(git rev-parse HEAD)" = ${h} && f=${logf} && for s in $(seq 1 ${seconds}); do ${RUN_DONE} && break; ${runEnded(pidf)} && break; sleep 1; done && if ${RUN_DONE}; then sed '$d' "$f"; ${RUN_EXIT}; elif ${runEnded(pidf)}; then echo "the tdd run ended without its run-exit line"; (exit 1); else echo "still running"; (exit 75); fi`
}

// stageStart: the command that first ends an earlier detached run of the
// same step (its group recorded in PIDF, when its leader runs COMMAND and the
// group is not the starting shell's own: TERM, then KILL after 10 seconds),
// then runs COMMAND detached, into the log LOGF, its group recorded in PIDF
// and its start, in seconds of the clock, in PIDF.start, the group dropped
// when the run ends on its own, and prints "started" at once. Where the run
// ends it measures its seconds: a "stage-seconds=N" line of the log, then a
// line "LABEL N EXIT" appended to RECF, then the run's own exit as the log's
// last line.
function stageStart(command, logf, pidf, recf = '/dev/null', label = 'stage') {
  return detachedStart(`${command} >`, `${logf} ${pidf} ${pidf}.start`, pidf, `echo $$ > ${pidf}; date +%s > ${pidf}.start; ${command} > ${logf} 2>&1; x=$?; n=$(( $(date +%s) - $(cat ${pidf}.start) )); echo "stage-seconds=$n" >> ${logf}; echo "${label} $n $x" >> ${recf}; echo "run-exit=$x" >> ${logf}; test "$(cat ${pidf} 2>/dev/null)" != $$ || rm -f ${pidf}`)
}

// stageWait: the command that waits at most SECONDS for the log LOGF of a
// stage at the head H, its group in PIDF: a wait at another head fails; a
// finished log is printed, its last 60 lines without its run-exit line, and
// exits with its code; a run that ended without that line (its group gone, or
// no group recorded while the log exists or after the first 10 seconds)
// prints a reason and exits 1 at once; a run still going CEILING seconds after
// its start (PIDF.start) has its group ended (TERM, then KILL after GRACE
// seconds), and prints the tail of its log and its seconds and the ceiling,
// exit 1; any other unfinished one prints "still running" and exits 75.
function stageWait(h, logf, seconds, pidf, ceiling, grace = 10) {
  const since = `$(( $(date +%s) - $(cat ${pidf}.start 2>/dev/null || date +%s) ))`
  const over = `test "${since}" -ge ${ceiling}`
  return `test "$(git rev-parse HEAD)" = ${h} && f=${logf} && for s in $(seq 1 ${seconds}); do ${RUN_DONE} && break; ${runEnded(pidf)} && break; ${over} && break; sleep 1; done && if ${RUN_DONE}; then tail -n 60 "$f" | sed '$d'; ${RUN_EXIT}; elif ${runEnded(pidf)}; then echo "the stage ended without its run-exit line"; (exit 1); elif ${over}; then ${endGroup(logf, pidf, grace)}; tail -n 60 "$f"; echo "the stage was still running at ${since} s, over the ceiling of ${ceiling} s, and its group was ended"; (exit 1); else echo "still running"; (exit 75); fi`
}

// refreshTools: the command, run from the worktree, that archives origin
// main's tools/ into .git/workflow/CHANGE again, beyond the branch's and
// the editors' reach, so a gate group judges with the newest main's checks
// even on a resume, whose Prepare replays the copy it made then.
function refreshTools(change) {
  return `git fetch -q origin main && rm -rf ../../.git/workflow/${change}/tools && mkdir -p ../../.git/workflow/${change} && git archive FETCH_HEAD tools | tar -x -C ../../.git/workflow/${change}`
}

// syncBody: the command that copies the archived pr.md (PR, a glob)
// committed at HEAD, when there is one, back into STATE's title (its first
// line) and body.md (its lines after the title and the blank line), so pr
// writes the same text and a pr.md fixed by a later commit is kept instead
// of being rebuilt from an older body.md a replayed body start left.
function syncBody(pr, state) {
  return `{ pf=$(ls -d ${pr} 2>/dev/null | head -n 1); test -z "$pf" || ! git cat-file -e "HEAD:$pf" 2>/dev/null || { git show "HEAD:$pf" | sed -n 1p > ${state}/title && git show "HEAD:$pf" | tail -n +3 > ${state}/body.md; }; }`
}

// wrap: COMMAND with its exit code printed last, in the brace form on the
// first attempt and the subshell form on the second, for a runner that
// dropped the brace (bash then answers with a syntax error and no run-exit
// line); the semicolon before the closing parenthesis keeps the push form
// the runner's guard admits, which a ; or && or the end must follow.
function wrap(command, attempt) {
  // every command of the runner starts by pointing git's global and system
  // configuration at nothing, so a hooks path or an insteadOf that code of
  // the branch wrote there acts on none of its git commands; the push still
  // authenticates, since its credentials come from the repository's own
  // configuration and the environment, which stay; the identity of the
  // runner's own two commits (the merge of main, the outcome) is the
  // trailer's, since the global one is gone
  const who = TRAILER.replace(/^Co-Authored-By: /, '').replace(/ <.*$/, '')
  const mail = TRAILER.replace(/^.*</, '').replace(/>.*$/, '')
  const env = `export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=${who} GIT_AUTHOR_EMAIL=${mail} GIT_COMMITTER_NAME=${who} GIT_COMMITTER_EMAIL=${mail}`
  return attempt === 1 ? `{ ${env}; ${command}; }; echo "run-exit=$?"` : `( ${env}; ${command}; ); echo "run-exit=$?"`
}

const RUN = {
  type: 'object',
  properties: {
    exit: { type: 'integer', description: 'the exit code of the command, copied from the tool result' },
    output: { type: 'string', description: 'the command output, verbatim, at most its last 4000 characters' },
  },
  required: ['exit', 'output'],
}
const FINDING = {
  type: 'object',
  properties: {
    severity: { type: 'string', enum: ['high', 'medium', 'low', 'advisory'] },
    file: { type: 'string' },
    line: { type: 'integer' },
    title: { type: 'string' },
    detail: { type: 'string', description: 'what is wrong, a concrete failure, and the fix' },
  },
  required: ['severity', 'file', 'title', 'detail'],
}
const REVIEWED = {
  type: 'object',
  properties: {
    status: { type: 'string', enum: ['done', 'stopped'] },
    security: { type: 'array', items: FINDING, description: 'the security findings still open, empty when clean' },
    code: { type: 'array', items: FINDING, description: 'the code findings still open, empty when clean' },
    settled: { type: 'array', items: FINDING, description: 'the findings already closed: a [review] task of tasks.md, or an entry under "## Decided by the user"; never counted as left' },
    question: { type: 'string', description: 'when stopped: the exact question for the user' },
  },
  required: ['status', 'security', 'code'],
}
const WORK = {
  type: 'object',
  properties: {
    status: { type: 'string', enum: ['done', 'partial', 'stopped'] },
    summary: { type: 'string' },
    question: { type: 'string', description: 'when stopped: the exact question for the user' },
  },
  required: ['status', 'summary'],
}
const PACKAGED = {
  type: 'object',
  properties: {
    summary: { type: 'string', description: 'what the body and title files say' },
  },
  required: ['summary'],
}
const MERGED = {
  type: 'object',
  properties: {
    status: { type: 'string', enum: ['merged', 'red', 'conflict', 'pending', 'stopped'] },
    sha: { type: 'string' },
    problem: { type: 'string' },
  },
  required: ['status'],
}

const CHANGE_RE = /^[a-z0-9][a-z0-9-]*$/
const BRANCH_RE = /^(feature|bugfix|hotfix|release|chore)\/[a-z0-9]+(-[a-z0-9]+)*$/
// the args a run takes
const ARGS = ['change', 'branch', 'plan', 'decided', 'ceiling', 'reviews']
const change = String((args && args.change) || '')
const branch = String((args && args.branch) || '')
const plan = String((args && args.plan) || '')
// decided: finding titles the user decided, given by the orchestrating
// session in args, which the contributor cannot write; the Decided by the
// user section of tasks.md is the contributor's, so it settles nothing
const decided = (args && args.decided !== undefined) ? args.decided : []
const ceiling = (args && args.ceiling !== undefined) ? args.ceiling : MAX_STARTS
// reviews: the review rounds the user granted for this one run, from
// MAX_REVIEWS to MAX_GRANTED_REVIEWS, recorded in the report
const maxReviews = (args && args.reviews !== undefined) ? args.reviews : MAX_REVIEWS
const tree = `tmp/.deliver-${change}`
const state = `build/workflow/${change}`
// main's tools, copied at Prepare from a fresh fetch into .git/workflow/CHANGE,
// where neither the branch nor the editors' guard lets a write reach
const COPY = `.git/workflow/${change}/tools`
const TOOL = `sh ../../${COPY}/workflow.sh`
const GATES = `sh ../../${COPY}/gates.sh`
const report = []
const say = (line) => { report.push(line); log(line) }

function stop(why) {
  say(`stopped: ${why}`)
  return { change, branch, stopped: why, report }
}

if (!CHANGE_RE.test(change) || !BRANCH_RE.test(branch) || !Object.keys(args || {}).every((k) => ARGS.includes(k))
  || !Number.isInteger(ceiling) || ceiling < 1 || ceiling > MAX_STARTS
  || !Array.isArray(decided) || !decided.every((x) => typeof x === 'string' && norm(x).length >= MIN_TITLE)
  || !Number.isInteger(maxReviews) || maxReviews < MAX_REVIEWS || maxReviews > MAX_GRANTED_REVIEWS) {
  return stop(`invalid args: change is kebab-case, branch type/kebab-case, no arg but change, branch, plan, ceiling, decided, and reviews, ceiling 1 to ${MAX_STARTS}, decided a list of finding titles of 12 characters or more, reviews an integer from ${MAX_REVIEWS} to ${MAX_GRANTED_REVIEWS}`)
}
if (args && args.reviews !== undefined) say(`the user granted ${maxReviews} review rounds`)

// shell: one command through the runner, from the main checkout; the
// command prints its own exit code last, which decides. An answer without
// that line (the runner can drop it), or an exit 0 whose output reports a
// failure, runs once more; a second such answer fails closed. The retry
// depends on the answer alone, so a resume that replays the answer replays
// the retry too. The second attempt runs the subshell form of wrap; the
// first start is given that form too, to run itself when the brace form
// prints no run-exit line, so a dropped brace is repaired inside the one
// start and adds no agent call to the positional sequence a resume replays.
async function shell(command, label) {
  let v = null
  for (let attempt = 1; attempt <= 2; attempt++) {
    const fallback = attempt === 1 ? `\n\nA run-exit line followed only by a trailing [exited with code N] line is a finished command: never run it again. Only when no line run-exit=N is in the output, ignoring a trailing [exited with code N] line (bash answers with a syntax error when the opening brace is lost), run this fallback form of it once, in the same way:\n\n${wrap(command, 2)}` : ''
    const r = await start(`Run exactly this one command with Bash, from your starting directory (the main checkout), once:\n\n${wrap(command, attempt)}${fallback}\n\nReturn the exit code of the last command you ran as \`exit\` and its output as \`output\`, its run-exit line kept.`,
      { agentType: 'runner', schema: RUN, label })
    // a miss is no command result: missed tells every caller to stop
    if (r && r.missed) return { ok: false, exit: null, contradiction: false, missed: true, output: r.why }
    v = runnerResult(r)
    if (v.exit !== null && !v.contradiction) return v
  }
  return v.contradiction ? { ok: false, exit: null, contradiction: true, output: 'the command reported exit 0 with a failure twice' } : v
}
const run = (command, label) => shell(`cd ${tree} && ${command}`, label)

// start: one agent start; agent() throws when the agent ends without
// calling StructuredOutput, so a throw whose text names StructuredOutput
// starts it once more with the same prompt and options, and a second one
// is a miss, { missed, why }, the why naming the agent and its label. Any
// other throw (an unknown agent type, a schema error, an abort) is not
// retried: it comes back as { missed, failed, why }, the why carrying the
// error's text, and every log line of a throw carries it too. Every agent
// starts through it: a contributor's miss is a partial start, its failure
// and any other agent's miss or failure stop the run.
async function start(prompt, opts) {
  for (let attempt = 1; attempt <= 2; attempt++) {
    try {
      return await agent(prompt, opts)
    } catch (e) {
      const text = String((e && e.message) || e).slice(0, 500)
      log(`${opts.label}: ${text} (${attempt} of 2)`)
      if (!/StructuredOutput/.test(text)) return { missed: true, failed: true, why: `the ${opts.agentType} start ${opts.label} failed: ${text}` }
    }
  }
  return { missed: true, why: `the ${opts.agentType} start ${opts.label} ended twice without calling StructuredOutput` }
}

// contributor: a contributor start; a miss is a partial start, so the loop
// counts the open tasks again and goes on or stops as for any partial start;
// a failure, which no further start repairs, is a stopped start.
async function contributor(task, label) {
  const w = await start(`${task}\n\nChange: ${change}. Worktree: ${tree} (work only there). Branch: ${branch}. Base: origin/main. ${plan ? '' : `Plan: openspec/changes/${change}/plan.md.`} Follow .claude/agents/contributor.md.`,
    { agentType: 'contributor', schema: WORK, label })
  if (w && w.failed) return { status: 'stopped', summary: w.why, question: w.why }
  return w && w.missed ? { status: 'partial', summary: w.why } : w
}

// counts: the open and done tasks of the change's tasks.md, or null.
async function counts() {
  const r = await run(`${TOOL} open ${change}`, 'runner: open')
  const m = r.output.trim().split('\n').pop().match(/^([0-9]+) ([0-9]+)$/)
  return r.ok && m ? { open: Number(m[1]), done: Number(m[2]) } : null
}

// loop: contributor starts until no task is open; the first start counts
// as progress, a later one by the tasks it finished.
async function loop(firstTask, nextTask, label) {
  let starts = 0
  let done = null
  for (;;) {
    const w = await contributor(starts === 0 ? firstTask : nextTask, label(starts))
    starts += 1
    if (w && w.status === 'stopped') return `contributor: ${w.question || w.summary}`
    const c = await counts()
    if (c === null) return 'the open tasks could not be counted'
    const closed = done === null ? 1 : c.done - done
    done = c.done
    const next = nextLoop({ open: c.open, closed, starts, ceiling })
    say(`start ${starts}: ${c.open} task(s) open`)
    if (next === 'done') return null
    if (next === 'stop-ceiling') return `${c.open} task(s) still open after ${starts} starts, the ceiling; raise it or split the plan`
    if (next === 'stop-no-progress') return `a start closed no task (${c.open} open): ${(w && w.summary) || ''}`
  }
}

// at: a command that carries the head it runs at as a leading no-op, so
// its text changes with every commit and a resumed run runs it live
// instead of replaying the result it cached at an earlier head.
const at = (sha, command) => `: head ${sha} && ${command}`

async function head() {
  const r = await run('git rev-parse HEAD', 'runner: head')
  const sha = r.ok ? r.output.trim().split('\n').pop() : ''
  return /^[0-9a-f]{40}$/.test(sha) ? sha : null
}

// reviews: the reviewer agent does the security review and the code review
// of the worktree diff itself, once a round, and changes nothing; the
// contributor adds each finding as a [review] task with its own red test and
// applies it test first; then the reviewer runs again on the new head, until
// a round has no finding, at most MAX_REVIEWS rounds, or the rounds
// args.reviews granted. Returns the reviewed
// head and whether a round's fixes were applied, or a stop reason when
// findings are left or a start stops.
// SETTLED_AWK is one line, since the runner guard refuses a command of
// several lines. It decodes the titles given as hexadecimal digits in t (a
// title worded like a network tool would be refused by that guard if written
// in the command), reads each ticked task's proof from the end of its line,
// collects the title and the (finding: ...) text of each ticked [review] task
// whose proof is a test, or a dup-of whose target is a ticked task with a
// test proof (a gone proof settles nothing), and prints the titles it did not
// find as `missing N`, N the title's position in t and never its text, so a
// title of any length leaves the runner's 4000-character output cap a short
// verdict, then
// a last line proving the program ran to its end and counting the `missing`
// lines it printed (`settled check end M`), since a crash that printed
// nothing must not read as every title found, and a tail of the output that
// cut early `missing` lines must not read as titles found.
const hex = (x) => [...x].map((c) => c.charCodeAt(0).toString(16).padStart(2, '0')).join('')
const SETTLED_AWK = String.raw`function norm(s) { s = tolower(s); gsub(/[^a-z0-9]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); return s } function dec(h, s, i, x) { s = ""; x = "0123456789abcdef"; for (i = 1; i < length(h); i += 2) s = s sprintf("%c", (index(x, substr(h, i, 1)) - 1) * 16 + index(x, substr(h, i + 1, 1)) - 1); return s } function last(s, u, r, o, p) { r = 0; o = 0; while ((p = index(substr(s, o + 1), u)) > 0) { r = o + p; o = r } return r } BEGIN { n = split(t, w, " ") } /^- \[x\] [0-9]+\.[0-9]+ / { l = $0; sub(/^- \[x\] /, "", l); id = l; sub(/ .*/, "", id); sub(/^[0-9]+\.[0-9]+ /, "", l); p = 0; kind = ""; a = last(l, " (test: "); if (a > p) { p = a; kind = "test" } a = last(l, " (gone: "); if (a > p) { p = a; kind = "gone" } a = last(l, " (dup-of: "); if (a > p) { p = a; kind = "dup" } if (p == 0 || l !~ /\)$/) next; x = substr(l, p); l = substr(l, 1, p - 1); if (kind == "test") ok[id] = 1; if (kind == "dup") { sub(/^ \(dup-of: /, "", x); sub(/\)$/, "", x); dup[id] = x } if (!sub(/ \[review\]$/, "", l)) next; k = index(l, " (finding: "); y = ""; if (k) { y = substr(l, k + 11); sub(/\)$/, "", y); l = substr(l, 1, k - 1) } c++; tid[c] = id; t1[c] = norm(l); t2[c] = norm(y) } END { for (i = 1; i <= c; i++) { g = tid[i]; if (ok[g] || (g in dup && ok[dup[g]])) { f[t1[i]] = 1; if (t2[i] != "") f[t2[i]] = 1 } } m = 0; for (i = 1; i <= n; i++) { s = dec(w[i]); if (!(s in f)) { print "missing " i; m++ } } print "settled check end " m }`

let round = 0
async function reviews(knownHead) {
  round += 1
  let at = knownHead || await head()
  if (!at) return { why: 'the head could not be read as a commit id' }
  // narrowed only while the reviewed head is still on the branch and
  // every merge since brought in main's commits alone
  const mainOnly = reviewedHead ? (await run(`git merge-base --is-ancestor ${reviewedHead} HEAD && bad=0; for m in $(git rev-list --merges ${reviewedHead}..HEAD); do git merge-base --is-ancestor "$m^2" origin/main || bad=1; done; test $bad = 0`, 'runner: merges')).ok : false
  const since = mainOnly ? ` Only the branch's own commits since the last clean review are new, \`git -C ${tree} log --first-parent --no-merges ${reviewedHead}..HEAD\`, and of each merge of main since then, from \`git -C ${tree} rev-list --merges ${reviewedHead}..HEAD\`, only its conflict resolution, \`git -C ${tree} show --remerge-diff MERGE\`; the rest was reviewed clean, so review those.` : ''
  for (let n = 1; ; n += 1) {
    if (n > 1) {
      at = await head()
      if (!at) return { why: 'the head could not be read as a commit id' }
    }
    // the contributor starts that came before this reviewer start must have
    // committed everything, so a dirty tree is blamed on the contributor, and
    // no commit subject on the branch may be over 72 characters, which the
    // pr step refuses at the push
    const tidy = await run(`: head ${at} && test -z "$(git status --porcelain)" && s=$(git log --format=%s origin/main..HEAD | awk 'length($0) > 72') && { test -z "$s" || { echo "a commit subject over 72 characters: $s"; false; }; }`, 'runner: contributor clean')
    if (!tidy.ok) return { why: `the contributor left the worktree dirty or a commit subject over 72 characters before review ${round}.${n}: ${tidy.output.slice(0, 500)}` }
    const r = await start(`Review the diff of ${branch} at ${at} in the worktree ${tree}: read git -C ${tree} diff origin/main...HEAD, git -C ${tree} log --oneline origin/main..HEAD, and any file you need.${since} Do both the security review and the code review yourself, the security review first. Change nothing. Return the security findings still open in security, the code findings still open in code, and those already closed as a [review] task of the change's tasks.md (openspec/changes/${change}/, or its archive once archived) or listed there under "## Decided by the user", each with the title of that task or entry, word for word and in full, in settled. Follow .claude/agents/reviewer.md.`,
      { agentType: 'reviewer', schema: REVIEWED, label: `reviewer: review ${round}.${n}` })
    // the reviewer's Bash is held only by the contributor profile of the
    // guard, so it could write: the worktree must still be clean and HEAD
    // the head the review began at, before anything it reported is read
    const clean = await run(`: head ${at} && test -z "$(git status --porcelain)" && test "$(git rev-parse HEAD)" = ${at}`, 'runner: reviewer clean')
    if (!clean.ok) return { why: `the reviewer changed the worktree or its head (review ${round}.${n}): ${clean.output.slice(0, 500)}` }
    if (r && r.missed) return { why: r.why }
    if (!r || !Array.isArray(r.security) || !Array.isArray(r.code)) return { why: `the review returned nothing (review ${round}.${n})` }
    if (r.status === 'stopped') return { why: `reviewer: ${r.question || 'stopped in the review'}` }
    const left = r.security.concat(r.code)
    const closed = Array.isArray(r.settled) ? r.settled : []
    say(`review ${round}.${n}: ${left.length} finding(s) left${closed.length > 0 ? `, ${closed.length} finding(s) settled` : ''}`)
    // a settled finding must stand on a ticked [review] task of the change's
    // tasks.md with a test proof, or a title the user decided that the
    // orchestrating session passed in args.decided: its title, as lowercase
    // words, equal to the task's title or its (finding: ...) text, or to the
    // decided title; the Decided by the user entries of tasks.md, which the
    // contributor writes, settle nothing
    if (closed.length > 0) {
      const titles = closed.map((f) => norm(f.title || ''))
      const trusted = new Set(decided.map(norm))
      const long = titles.filter((x) => x.length >= MIN_TITLE && !trusted.has(x))
      let missing = new Set()
      if (long.length > 0) {
        const t = await run(`awk -v t='${long.map(hex).join(' ')}' '${SETTLED_AWK}' $(ls openspec/changes/${change}/tasks.md openspec/changes/archive/????-??-??-${change}/tasks.md 2>/dev/null) < /dev/null; true`, 'runner: settled')
        const lines = t.output.split('\n').map((l) => l.trim()).filter(Boolean)
        // the runner returns only the last 4000 characters of the output, so a
        // list padded with many missing titles cuts the early `missing` lines
        // while the end line stays: the end line carries the count M, and
        // every title is missing unless exactly M `missing` lines were read
        const end = lines.find((l) => /^settled check end [0-9]+$/.test(l))
        const found = lines.filter((l) => /^missing [0-9]+$/.test(l))
        missing = t.ok && end !== undefined && found.length === Number(end.slice(18)) ? new Set(found.map((l) => long[Number(l.slice(8)) - 1])) : new Set(long)
      }
      const bare = closed.filter((f, i) => titles[i].length < MIN_TITLE || (!trusted.has(titles[i]) && missing.has(titles[i])))
      if (bare.length > 0) return { why: `settled finding(s) with no ticked [review] task proved by a test and no title in args.decided: ${bare.map((f) => f.title).join('; ').slice(0, 1000)}` }
    }
    if (left.length === 0) return { head: at, fixed: n > 1 }
    if (n >= maxReviews) return { why: `findings left after ${n} review rounds: ${JSON.stringify(left).slice(0, 2000)}` }
    const why = await loop(`The review round ${round}.${n} of ${branch} found these findings:\n\n${JSON.stringify(left)}\n\nAdd each finding, blocking or not, to the change's tasks.md (openspec/changes/${change}/, or its archive once archived) as a task "[review]", using the OpenSpec update step, with its own red test, and apply those tasks test first. Write each finding's title verbatim in the title of its task or in its (finding: ...) text. Never dismiss a finding: if one is wrong, its task's test shows it, and you say so in the summary.`,
      `Apply the next open tasks of tasks.md for the review round ${round}.${n}, test first: for each task a test(tID) commit holding only its failing test, then its fix commit; tick each task when its test passes.`,
      (k) => k === 0 ? `contributor: findings ${round}.${n}` : `contributor: findings ${round}.${n} more ${k}`)
    if (why) return { why }
  }
}

// reviewed: before a push, the reviews run again when commits came after
// the last clean round.
let reviewedHead = null
async function reviewed() {
  const now = await head()
  if (now && now === reviewedHead) return null
  const r = await reviews(now)
  if (r.why) return r.why
  reviewedHead = r.head
  return r.fixed ? 'fixed' : null
}

// settled: reviews again until a round is clean with no new fix; after
// a round's fixes, verify must pass before the push, at most 3 fixes.
async function settled() {
  let mustVerify = false
  let fixes = 0
  for (;;) {
    const r = await reviewed()
    if (r !== null && r !== 'fixed') return r
    if (r === 'fixed') mustVerify = true
    if (!mustVerify) return null
    const failed = await verify()
    if (!failed) { mustVerify = false; continue }
    if (failed.stop) return failed.stop
    if (fixes >= 3) return `verify failed 3 times after a late review: ${failed.slice(-1500)}`
    fixes += 1
    const w = await contributor(`The verify step failed. Fix the cause, test first where it is a behavior, and commit:\n\n${failed}`, `contributor: verify fix late ${fixes}`)
    if (w && w.status === 'stopped') return `contributor: ${w.question || w.summary}`
  }
}

phase('Prepare')
const links = 'tmp/.spinel tmp/.toolchain build/spinel-cache'
const made = await shell(`git fetch -q origin main && rm -rf .git/workflow/${change} && mkdir -p .git/workflow/${change} && git archive FETCH_HEAD tools | tar -x -C .git/workflow/${change} && { test -d ${tree} || if git show-ref -q --verify refs/heads/${branch}; then git worktree add -q ${tree} ${branch}; else git worktree add -q -b ${branch} ${tree} origin/main; fi; } && test "$(git -C ${tree} rev-parse --abbrev-ref HEAD)" = ${branch} && mkdir -p ${tree}/${state} && for p in ${links}; do test -e "$p" || continue; mkdir -p "${tree}/$(dirname "$p")"; test -e "${tree}/$p" || ln -s "$PWD/$p" "${tree}/$p" || exit 1; done`, 'runner: worktree')
if (!made.ok) return stop(`the worktree could not be made: ${made.output}`)
const pre = await run(plan ? `${TOOL} preflight check` : `${TOOL} preflight contributor ${change}`, 'runner: preflight')
if (!pre.ok) return stop(`preflight: ${pre.output}`)

phase('Build')
if (plan) {
  const p = await start(`Plan everything at once for this request of the user:\n\n${plan}\n\nChange: ${change}. Worktree: ${tree} (work only there). Branch: ${branch}. Follow .claude/agents/planner.md: write each plan as openspec/changes/NAME/plan.md, NAME the change that delivers it, with its .openspec.yaml and a short proposal.md beside it, move each item out of its backlog file or queue, run the OpenSpec loop for the change, and commit.`,
    { agentType: 'planner', schema: WORK, label: 'planner' })
  if (p && p.missed) return stop(p.why)
  if (!p || p.status !== 'done') return stop(`planner: ${(p && (p.question || p.summary)) || 'no result'}`)
  say(`planned: ${p.summary}`)
} else {
  const why = await loop('Explore the code every task of the plan.md of the change touches, then propose the OpenSpec change: tasks.md with one task per plan task (more when one needs it), each "- [ ] ID TITLE [sprint N] (test: COMMAND)", grouped into themes; then apply the first theme, test first.',
    'Apply the next theme of open tasks in tasks.md, test first: for each task a test(tID) commit holding only its failing test, then its fix commit; tick each task when its test passes.',
    (n) => n === 0 ? 'contributor: propose' : `contributor: apply ${n}`)
  if (why) return stop(why)
}

phase('Review')
const first = await reviews(null)
if (first.why) return stop(first.why)
reviewedHead = first.head

// tddProof: the proof of every done task at the head H, run detached into a
// log under the state directory named after H, then waited on by later
// runner starts, each at most TDD_WAIT_SECONDS, at most MAX_TDD_WAITS.
async function tddProof(h) {
  const logf = `${state}/tdd-${h.slice(0, 12)}.log`
  const s = await run(at(h, tddStart(TOOL, change, logf, `${state}/tdd.pgid`)), 'runner: tdd start')
  if (!s.ok) return s
  for (let i = 1; i <= MAX_TDD_WAITS; i++) {
    const w = await run(at(h, tddWait(h, logf, TDD_WAIT_SECONDS, `${state}/tdd.pgid`)), `runner: tdd wait ${i}`)
    // still running is still running whatever the exit (75, another code,
    // or none, since the runner can drop the run-exit line)
    if (/(^|\n)still running\s*$/.test(w.output)) continue
    return w
  }
  return { ok: false, exit: null, contradiction: false, output: 'the tdd proof did not finish within two hours' }
}

// stageSeconds: the seconds a finished stage's output reports in its
// "stage-seconds=N" line, or null when it holds none.
function stageSeconds(output) {
  const m = String(output).match(/(?:^|\n)stage-seconds=([0-9]+)[ \t]*(?:\n|$)/)
  return m ? Number(m[1]) : null
}

// stageRun: the check stage S at the head H, run detached into a log of the
// state directory named after the stage and the head, then waited on by later
// runner starts, each at most STAGE_WAIT_SECONDS, at most MAX_STAGE_WAITS: a
// wait whose output ends in "still running" is followed by another wait,
// whatever its exit, never a second run of the stage.
async function stageRun(s, h) {
  const logf = `${state}/stage-${s}-${h.slice(0, 12)}.log`
  const pidf = `${state}/stage-${s}.pgid`
  const st = await run(at(h, stageStart(s === 'build' ? 'make build' : `make check-stage S=${s}`, logf, pidf, `${state}/stage-seconds.log`, `${s} ${h.slice(0, 12)}`)), `runner: ${s} start`)
  if (!st.ok) return st
  for (let i = 1; i <= MAX_STAGE_WAITS; i++) {
    const w = await run(at(h, stageWait(h, logf, STAGE_WAIT_SECONDS, pidf, STAGE_CEILING)), `runner: ${s} wait ${i}`)
    if (/(^|\n)still running\s*$/.test(w.output)) continue
    return w
  }
  return { ok: false, exit: null, contradiction: false, output: `the stage ${s} did not finish within ${MAX_STAGE_WAITS} waits` }
}

// verify: each check step the diff needs, then the proof of every done
// task in one detached tdd run (it empties the confirmed file itself).
// The stage that failed the last pass runs first at the new head, then every
// other stage in the list's order: a fix that fails again gets its verdict
// before the stages it did not touch run, and a pass counts only when every
// stage of the list passed at its one head (the stage that passed first is
// its run at that head, one that passed at an older head runs again).
// Returns null on a pass, the failure for a contributor to fix, or
// { stop } when a runner start missed, which no contributor can fix.
let verifiedHead = null
let failedStage = null
async function verify() {
  const h = await head()
  if (!h) return 'the head could not be read as a commit id'
  verifiedHead = h
  const st = await run(at(h, `${TOOL} stages`), 'runner: stages')
  // every caller reads an empty string as a pass, so a failure with no
  // output is given a reason
  if (st.missed) return { stop: st.output }
  if (!st.ok) return st.output.trim() ? st.output : `the stages step failed with no output (exit ${st.exit === null ? 'none' : st.exit})`
  const steps = st.output.trim().split('\n').filter((l) => !/^run-exit=/.test(l)).join(' ').split(/\s+/).filter(Boolean)
  const order = failedStage !== null && steps.includes(failedStage) ? [failedStage, ...steps.filter((x) => x !== failedStage)] : steps
  for (const s of order) {
    if (!/^[a-z-]+$/.test(s)) return `unknown stage ${s}`
    const r = await stageRun(s, h)
    if (r.missed) return { stop: r.output }
    if (!r.ok) {
      failedStage = s
      return `${s} failed with exit ${r.exit === null ? 'none' : r.exit}: ${r.output.trim() ? r.output.slice(-3000) : 'no output, the head may have moved'}`
    }
    // a stage that passed is flagged when its seconds reach the warning line: a
    // line of the report only, the stage is neither failed nor skipped
    const seconds = stageSeconds(r.output)
    if (seconds !== null && seconds >= STAGE_FLAG) say(`warning: ${s} took ${seconds} s, at or over the warning line of ${STAGE_FLAG} s`)
  }
  failedStage = null
  if (plan) {
    const r = await run(at(h, `bad=0; for f in openspec/changes/*/plan.md; do c="\${f#openspec/changes/}"; ${TOOL} plan-check "\${c%/plan.md}" || bad=1; done; test "$bad" = 0`), 'runner: plan-check')
    if (r.missed) return { stop: r.output }
    return r.ok ? null : r.output.slice(-3000)
  }
  // The proof runs after the last stage, never beside the compile stages:
  // starting it with the first stage was measured at the pin and moved two
  // timed upstream probes toward their bounds (the design of verify-speed,
  // Overlap figures), so the report says where it runs.
  say('the tdd proof runs after the last stage, its overlap with the compile stages having been measured and dropped')
  const t = await tddProof(h)
  if (t.missed) return { stop: t.output }
  if (!t.ok) {
    // the refusal lines alone, the other tasks' confirmed lines dropped
    const refused = t.output.split('\n').filter((l) => /^refused /.test(l)).join('\n')
    // a wait at a moved head fails and prints nothing, and an empty string
    // would read as a pass
    const why = refused || t.output
    return why.trim() ? why.slice(-3000) : `the tdd proof failed with no output (exit ${t.exit === null ? 'none' : t.exit}), the head may have moved`
  }
  if (!/^confirmed /m.test(t.output)) return 'no done task to prove'
  return null
}

// verifyFixed: verify, and after a failure a contributor start given TASK
// and the failure, labelled LABEL.N, then verify again: at most 2 fixes,
// the third failure the stop reason WHY: the failure.
async function verifyFixed(task, label, why) {
  for (let n = 1; ; n++) {
    const failed = await verify()
    if (!failed) return null
    if (failed.stop) return failed.stop
    if (n >= 3) return `${why}: ${failed.slice(-1500)}`
    const w = await contributor(`${task}\n\n${failed}`, `${label}.${n}`)
    if (w && w.status === 'stopped') return `contributor: ${w.question || w.summary}`
  }
}

// pushFixTask: the contributor's task when the push gates failed with the
// FAIL lines FAILS, AFTER naming the merge of main when one came first.
function pushFixTask(fails, after) {
  return `The push gates failed on ${branch}${after} (main may have gained a gate since this change was reviewed). The failing lines:\n\n${fails.join('\n')}\n\nFix each at its cause and commit. For a docs FAIL about README.md: update README.md where this change alters what it documents (a command, binding, option, make target, or the process); where README.md rightly stays as it is, record why in the change's archived proposal, openspec/changes/archive/????-??-??-${change}/proposal.md, in the form the gate names ("- README.md: unchanged, REASON"). Then show that \`BASE=origin/main sh tools/gates.sh static\` passes. Test first where it is a behavior. Leave ${state}/ as it is.`
}

// shipPush: the push, COMMAND() built when it runs, at the head read just
// before; a failure with FAIL lines (a gate main gained since the review)
// goes to a contributor start, then verify with up to 2 fixes, the late
// review, and the push again, at most 2 fixes of the push; a failure with
// no FAIL line, or a third, is the stop reason WHY: the output. The late
// review runs before the first push too when REVIEW_FIRST; LABEL(N) and
// FIX(N) name the Nth push again and the Nth fix.
async function shipPush({ command, label, fix, after, why, reviewFirst }) {
  for (let n = 0; ; n++) {
    if (n > 0 || reviewFirst) {
      const late = await settled()
      if (late) return late
    }
    const h = await head()
    if (!h) return 'the head could not be read as a commit id'
    const p = await run(at(h, command()), label(n))
    if (p.ok) return null
    if (p.missed) return `${why}: ${p.output}`
    const fails = p.output.split('\n').filter((l) => /^FAIL /.test(l))
    if (n >= 2 || fails.length === 0) return `${why}: ${p.output.slice(-1500)}`
    const w = await contributor(pushFixTask(fails, after), fix(n + 1))
    if (w && w.status === 'stopped') return `contributor: ${w.question || w.summary}`
    const vf = await verifyFixed('The verify step failed after the push fix. Fix the cause, test first where it is a behavior, and commit:',
      `contributor: verify fix after ${fix(n + 1).replace(/^contributor: /, '')}`, 'verify after the push fix')
    if (vf) return vf
  }
}

phase('Verify')
const archived = await contributor('Archive the OpenSpec change (with --skip-specs when it has no delta spec) and commit the archive.', 'contributor: archive')
if (!archived || archived.status !== 'done') return stop(`archive: ${(archived && (archived.question || archived.summary)) || 'no result'}`)
for (let attempt = 1; ; attempt++) {
  const failed = await verify()
  if (!failed) break
  if (failed.stop) return stop(failed.stop)
  if (attempt >= 3) return stop(`verify failed 3 times: ${failed.slice(-1500)}`)
  const w = await contributor(`The verify step failed. Fix the cause, test first where it is a behavior, and commit:\n\n${failed}`, `contributor: verify fix ${attempt}`)
  if (w && w.status === 'stopped') return stop(`contributor: ${w.question || w.summary}`)
}

phase('Ship')
if (!plan) {
  const o = await run(at(verifiedHead, `${TOOL} outcome ${change} && git add docs/deferred.md && { git diff --cached --quiet || git commit -q -m "docs(deferred): defer the unfinished tasks" -m "${TRAILER}"; }`), 'runner: outcome')
  if (!o.ok) return stop(`outcome: ${o.output}`)
  say(o.output.trim())
}
const late = await settled()
if (late) return stop(late)
const pkg = await start(`Write the pull request body for ${change} to ${tree}/${state}/body.md in the four sections of docs/pull-requests.md (Summary, Changes, Testing, Notes), each paragraph and bullet on one line; the Testing section names, in these exact words, "the security review" and "the code review", each with its result; and its title, a conventional commit subject of at most 72 characters holding no single quote, as the one line of ${tree}/${state}/title. Before you return, run \`BASE=origin/main sh tools/gates.sh pr-body ${state}/body.md\` from ${tree} on the body, and fix the body until it passes. Do not commit. Follow .claude/agents/contributor.md.`,
  { agentType: 'contributor', schema: PACKAGED, label: 'contributor: body' })
if (pkg && pkg.missed) return stop(pkg.why)
if (!pkg) return stop('no pull request text')
const prFile = `openspec/changes/archive/????-??-??-${change}/pr.md`
// the fetch and origin gate, once more if main moved between them; the first
// try prints nothing, so a retry that passes leaves no FAIL line beside exit 0,
// and the retry checks configuration and hooks again before its own fetch
const fetchGate = `{ { git fetch -q origin main && ${GATES} origin; } > /dev/null 2>&1 || { BASE=HEAD ${GATES} origin && git fetch -q origin main && ${GATES} origin; }; }`
// each gate group of the copy refreshes it first, after the configuration
// and hooks check the copy it has makes before any fetch
const refresh = refreshTools(change)
const push = `test "$(git rev-parse --abbrev-ref HEAD)" = ${branch} && BASE=HEAD ${GATES} origin && ${fetchGate} && ${GATES} static && git push -q -u origin HEAD:refs/heads/${branch}`
// the packaging start may not commit: HEAD must still be the reviewed
// head, or after a restart its child holding only pr.md; a function, so it
// reads reviewedHead when the push runs, after any late review moved it
const atReviewed = () => `{ test "$(git rev-parse HEAD)" = ${reviewedHead} || { test "$(git rev-parse HEAD^)" = ${reviewedHead} && test "$(git diff --name-only HEAD^ HEAD)" = "$(ls -d ${prFile})"; }; }`
const pushed = await shipPush({
  command: () => `BASE=HEAD ${GATES} origin && ${refresh} && ${atReviewed()} && test -z "$(git status --porcelain)" && ${syncBody(prFile, state)} && ${TOOL} pr ${change} && git add ${prFile} && { git diff --cached --quiet || git commit -q -m "docs: add the pull request text" -m "${TRAILER}"; } && ${TOOL} preflight push && ${push}`,
  label: (n) => n === 0 ? 'runner: push' : `runner: push ${n}`,
  fix: (n) => `contributor: push fix ${n}`,
  after: '', why: 'push', reviewFirst: false,
})
if (pushed) return stop(pushed)

for (let ship = 1; ; ship++) {
  const m = await start(`Merge the pull request of the branch ${branch} once CI is green on its head, found with \`gh api -X GET repos/OWNER/NAME/pulls -f state=open -f head=OWNER:${branch}\` (head=OWNER:${branch}, the full branch name, its type/ prefix included, never the change name alone), with the squash message, in two calls, each from the main checkout, your starting directory: first write it to the file ${tree}/${state}/message with \`cd ${tree} && ${TOOL} message ${change} > ${state}/message\` as a Bash call of its own, then merge in a later Bash call with no cd, holding only \`gh api -X PUT repos/OWNER/NAME/pulls/NUMBER/merge -f merge_method=squash -f sha=SHA -f commit_title='TITLE (#NUMBER)' -F commit_message=@${tree}/${state}/message\`, the file's path relative to the main checkout. Worktree: ${tree}. Change: ${change}. Follow .claude/agents/merger.md.`,
    { agentType: 'merger', schema: MERGED, label: `merger ${ship}` })
  if (m && m.missed) return stop(m.why)
  if (m && m.status === 'merged') { say(`merged: ${m.sha || ''}`); break }
  if (ship >= MAX_SHIPS || !m || m.status === 'stopped') return stop(`merge: ${(m && (m.problem || m.status)) || 'no result'}`)
  if (m.status === 'pending') continue
  if (m.status === 'conflict') {
    // the gates and the fetch, retried once inside, stop the run on failure;
    // only a failed merge goes to the contributor as a conflict
    const conflictHead = await head()
    if (!conflictHead) return stop('the head could not be read as a commit id')
    const mg = await run(at(conflictHead, `BASE=HEAD ${GATES} origin && ${refresh} && ${fetchGate}`), 'runner: merge gates')
    if (!mg.ok) return stop(`merge of main: ${mg.output.slice(-1500)}`)
    const mm = await run(`git merge -q --no-ff --no-commit origin/main && git commit -q -m "chore: merge main into the branch" -m "${TRAILER}"`, 'runner: merge main')
    if (mm.missed) return stop(`merge of main: ${mm.output}`)
    if (!mm.ok) {
      // a merge with nothing to commit fails its commit, and the conflict
      // the merger reported is none when origin/main is already part of the
      // branch: asking a contributor to resolve it, or pushing the same head
      // into the same conflict, would only loop to the ship limit
      const merged = await run(at(conflictHead, 'git merge-base --is-ancestor origin/main HEAD'), 'runner: main merged')
      if (merged.missed) return stop(`merge of main: ${merged.output}`)
      if (merged.ok) return stop(`merge of main: origin/main is already merged into the branch, so the conflict the merger reported is none a merge of main can resolve; read its answer on the pull request: ${mm.output.slice(-1000)}`)
      const w = await contributor(`Merging origin/main into ${branch} conflicts. Resolve every conflict keeping both sides' behavior, and commit the merge with the message "chore: merge main into the branch" and the trailer:\n\n${mm.output.slice(-2000)}`, 'contributor: conflict')
      if (w && w.status === 'stopped') return stop(`contributor: ${w.question || w.summary}`)
    }
  } else {
    const w = await contributor(`CI is red on ${branch}. Fix the cause, test first where it is a behavior, and commit:\n\n${(m.problem || '').slice(-3000)}`, 'contributor: CI fix')
    if (w && w.status === 'stopped') return stop(`contributor: ${w.question || w.summary}`)
  }
  const vf = await verifyFixed(`The verify step failed after ${m.status === 'conflict' ? 'merging main' : 'the CI fix'}. Fix the cause, test first where it is a behavior, and commit:`,
    `contributor: verify fix after ${m.status} ${ship}`, `verify after ${m.status}`)
  if (vf) return stop(vf)
  const p = await shipPush({
    command: () => `BASE=HEAD ${GATES} origin && ${refresh} && test "$(git rev-parse HEAD)" = ${reviewedHead} && ${syncBody(prFile, state)} && ${TOOL} pr ${change} && git diff --exit-code -- ${prFile} && ${TOOL} preflight push && ${push}`,
    label: (n) => n === 0 ? 'runner: push again' : `runner: push again ${ship}.${n}`,
    fix: (n) => `contributor: push fix after ${m.status} ${ship}.${n}`,
    after: m.status === 'conflict' ? ' after main was merged in' : ' after the CI fix', why: `push after ${m.status}`, reviewFirst: true,
  })
  if (p) return stop(p)
}

return { change, branch, report }
