export const meta = {
  name: 'deliver-v2',
  description: 'Workflow v2: plan every sprint file, or deliver one: the OpenSpec loop, a security and a code review of the diff, verify, package, merge',
  whenToUse: 'The user names a sprint file to deliver ({ change, branch, sprint }), or asks for the sprints to be planned ({ change, branch, plan })',
  phases: [
    { title: 'Prepare', detail: 'the worktree and the preflight' },
    { title: 'Build', detail: 'the OpenSpec loop: explore, propose, apply, one theme a start' },
    { title: 'Review', detail: 'a security review and a code review of the diff, every finding looping back' },
    { title: 'Verify', detail: 'archive, the check, and the red and green commits' },
    { title: 'Ship', detail: 'the outcome, the pull request text, the push, and the merge' },
  ],
}

// Workflow v2 (docs/workflow-v2.md). Agents do judgment work: the planner
// writes the sprint files, the contributor edits, the reviewers read. Every
// mechanical step is a command of tools/v2.sh or git that the v2-runner
// agent runs and returns as { exit, output }; this script decides from the
// exit code alone.

const MAX_STARTS = 10
const MAX_REVIEWS = 5
const MAX_SHIPS = 3
const TRAILER = 'Co-Authored-By: Claude <noreply@anthropic.com>'

// nextLoop: after a contributor start, whether the OpenSpec loop goes on.
function nextLoop({ open, closed, starts, ceiling }) {
  if (starts === 0) return 'continue'
  if (open === 0) return 'done'
  if (starts >= ceiling) return 'stop-ceiling'
  if (closed <= 0) return 'stop-no-progress'
  return 'continue'
}

// nextReview: after a round of both reviews, clean, another fix round, or
// a stop at the ceiling of rounds.
function nextReview({ security, code, round }) {
  const findings = (security || []).length + (code || []).length
  if (findings === 0) return 'clean'
  if (round >= MAX_REVIEWS) return 'stop-ceiling'
  return 'fix'
}

// runnerResult: a runner's answer is ok only with an integer exit 0 and an
// output that does not report a failure; an exit 0 that does is a
// contradiction, run again once.
function runnerResult(r) {
  if (!r || !Number.isInteger(r.exit)) return { ok: false, exit: null, contradiction: false }
  const contradiction = r.exit === 0 && /(^|\n)(FAIL\b|refused:)/.test(String(r.output || ''))
  return { ok: r.exit === 0 && !contradiction, exit: r.exit, contradiction }
}

const RUN = {
  type: 'object',
  properties: {
    exit: { type: 'integer', description: 'the exit code of the command, copied from the tool result' },
    output: { type: 'string', description: 'the command output, verbatim, at most its last 4000 characters' },
  },
  required: ['exit', 'output'],
}
const FINDINGS = {
  type: 'object',
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          severity: { type: 'string', enum: ['high', 'medium', 'low', 'advisory'] },
          file: { type: 'string' },
          line: { type: 'integer' },
          title: { type: 'string' },
          detail: { type: 'string', description: 'what is wrong, a concrete failure, and the fix' },
        },
        required: ['severity', 'file', 'title', 'detail'],
      },
    },
  },
  required: ['findings'],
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
    title: { type: 'string', description: 'the pull request title, a conventional commit subject' },
    summary: { type: 'string' },
  },
  required: ['title', 'summary'],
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

const change = String((args && args.change) || '')
const branch = String((args && args.branch) || '')
const sprint = String((args && args.sprint) || '')
const plan = String((args && args.plan) || '')
const ceiling = Number.isInteger(args && args.ceiling) ? args.ceiling : MAX_STARTS
const tree = `tmp/v2-${change}`
const state = `build/v2/${change}`
const report = []
const say = (line) => { report.push(line); log(line) }

// run: one command in the worktree, through the runner; a contradiction
// runs once more.
async function run(command, label) {
  const full = `cd ${tree} && ${command}`
  for (let attempt = 1; attempt <= 2; attempt++) {
    const r = await agent(`Run exactly this one command with Bash, from /home/user/carat, once:\n\n${full}\n\nReturn its exit code as \`exit\` and its output as \`output\`.`,
      { agentType: 'v2-runner', schema: RUN, label })
    const v = runnerResult(r)
    if (!v.contradiction) return { ...v, output: String((r && r.output) || '') }
  }
  return { ok: false, exit: null, contradiction: true, output: 'the runner reported exit 0 with a failure twice' }
}

async function contributor(task, label) {
  return agent(`${task}\n\nChange: ${change}. Worktree: ${tree} (work only there). Branch: ${branch}. Base: origin/main. ${sprint ? `Sprint file: ${sprint}.` : ''} Follow .claude/agents/v2-contributor.md.`,
    { agentType: 'v2-contributor', schema: WORK, label })
}

async function openTasks() {
  const r = await run(`sh tools/v2.sh open openspec/changes/${change}/tasks.md`, 'runner: open')
  const n = parseInt(r.output.trim().split('\n').pop(), 10)
  return r.ok && Number.isInteger(n) ? n : null
}

function stop(why) {
  say(`stopped: ${why}`)
  return { change, branch, stopped: why, report }
}

if (!change || !branch || (!sprint && !plan)) return stop('args need change, branch, and sprint or plan')

phase('Prepare')
const made = await agent(`Run exactly this one command with Bash, from /home/user/carat, once:\n\ngit fetch -q origin main && { test -d ${tree} || git worktree add -q -b ${branch} ${tree} origin/main; } && mkdir -p ${tree}/${state}\n\nReturn its exit code as \`exit\` and its output as \`output\`.`,
  { agentType: 'v2-runner', schema: RUN, label: 'runner: worktree' })
if (!runnerResult(made).ok) return stop(`the worktree could not be made: ${made && made.output}`)
const pre = await run(sprint ? `sh tools/v2.sh preflight contributor ${sprint}` : 'sh tools/v2.sh preflight check', 'runner: preflight')
if (!pre.ok) return stop(`preflight: ${pre.output}`)

phase('Build')
if (plan) {
  const p = await agent(`Plan every sprint at once for this request of the user:\n\n${plan}\n\nChange: ${change}. Worktree: ${tree} (work only there). Branch: ${branch}. Follow .claude/agents/v2-planner.md: write each sprint file under docs/sprints/, move each item out of its backlog file or queue, run the OpenSpec loop for the change, and commit.`,
    { agentType: 'v2-planner', schema: WORK, label: 'planner' })
  if (!p || p.status !== 'done') return stop(`planner: ${(p && (p.question || p.summary)) || 'no result'}`)
  say(`planned: ${p.summary}`)
} else {
  let starts = 0
  let open = null
  for (;;) {
    const before = open
    const first = starts === 0
    const w = await contributor(first
      ? 'Explore the code every task of the sprint file touches, then propose the OpenSpec change: tasks.md with one task per sprint task (more when one needs it), each "- [ ] ID TITLE [sprint N] (test: COMMAND)", grouped into themes; then apply the first theme, test first.'
      : 'Apply the next theme of open tasks in tasks.md, test first: for each task a test(tID) commit holding only its failing test, then its fix commit; tick each task when its test passes.', first ? 'contributor: propose' : `contributor: apply ${starts}`)
    starts += 1
    if (w && w.status === 'stopped') return stop(`contributor: ${w.question || w.summary}`)
    open = await openTasks()
    if (open === null) return stop('the open tasks could not be counted')
    const closed = before === null ? 1 : before - open
    const next = nextLoop({ open, closed, starts, ceiling })
    say(`start ${starts}: ${open} task(s) open`)
    if (next === 'done') break
    if (next === 'stop-ceiling') return stop(`${open} task(s) still open after ${starts} starts, the ceiling; raise it or split the sprint`)
    if (next === 'stop-no-progress') return stop(`a start closed no task (${open} open): ${(w && w.summary) || ''}`)
  }
}

phase('Review')
for (let round = 1; ; round++) {
  const scope = `The diff of ${branch} from origin/main, in the worktree ${tree}. Follow .claude/agents/v2-reviewer.md.`
  const [sec, code] = await Promise.all([
    agent(`Mode: security. Review ${scope}`, { agentType: 'v2-reviewer', schema: FINDINGS, label: `review: security ${round}` }),
    agent(`Mode: code. Review ${scope}`, { agentType: 'v2-reviewer', schema: FINDINGS, label: `review: code ${round}` }),
  ])
  if (!sec || !code) return stop(`a review returned nothing in round ${round}`)
  const next = nextReview({ security: sec.findings, code: code.findings, round })
  say(`review round ${round}: ${sec.findings.length} security, ${code.findings.length} code finding(s)`)
  if (next === 'clean') break
  if (next === 'stop-ceiling') return stop(`findings left after ${MAX_REVIEWS} review rounds: ${JSON.stringify(sec.findings.concat(code.findings)).slice(0, 2000)}`)
  const w = await contributor(`Every finding below goes into the open OpenSpec change with its update step, as a task "[review]" with its own red test, then apply them, test first:\n\n${JSON.stringify(sec.findings.concat(code.findings), null, 1)}`, `contributor: findings ${round}`)
  if (w && w.status === 'stopped') return stop(`contributor: ${w.question || w.summary}`)
  const left = await openTasks()
  if (left !== 0) return stop(`${left === null ? 'an unknown number of' : left} task(s) open after the findings of round ${round}`)
}

phase('Verify')
const archived = await contributor('Archive the OpenSpec change (with --skip-specs when it has no delta spec) and commit the archive.', 'contributor: archive')
if (!archived || archived.status !== 'done') return stop(`archive: ${(archived && (archived.question || archived.summary)) || 'no result'}`)
for (let attempt = 1; ; attempt++) {
  const proof = plan ? 'for f in docs/sprints/sprint.*.md; do sh tools/v2.sh sprint-check "$f" || exit 1; done' : `sh tools/v2.sh tdd ${change}`
  const v = await run(`sh tools/v2.sh preflight check && make stages && ${proof}`, `runner: verify ${attempt}`)
  if (v.ok) break
  if (attempt >= 3) return stop(`verify failed 3 times: ${v.output.slice(-1500)}`)
  const w = await contributor(`The verify step failed. Fix the cause, test first where it is a behavior, and commit:\n\n${v.output.slice(-3000)}`, `contributor: verify fix ${attempt}`)
  if (w && w.status === 'stopped') return stop(`contributor: ${w.question || w.summary}`)
}

phase('Ship')
if (sprint) {
  const o = await run(`sh tools/v2.sh outcome ${change} ${sprint} && git add docs/sprints && { git diff --cached --quiet || git commit -q -m "docs(sprints): defer the tasks ${change} did not finish" -m "${TRAILER}"; }`, 'runner: outcome')
  if (!o.ok) return stop(`outcome: ${o.output}`)
  say(o.output.trim())
}
const pkg = await agent(`Write the pull request body for ${change} to ${tree}/${state}/body.md in the four sections of CLAUDE.md (Summary, Changes, Testing with the security review and the code review reported, Notes), each paragraph and bullet on one line, and return its title, a conventional commit subject. Do not commit. Follow .claude/agents/v2-contributor.md.`,
  { agentType: 'v2-contributor', schema: PACKAGED, label: 'contributor: body' })
if (!pkg || !pkg.title) return stop('no pull request title')
const title = pkg.title.replace(/["`$\\]/g, '')
const pushed = await run(`sh tools/v2.sh pr ${change} "${title}" && git add -A openspec && git commit -q -m "docs: add the pull request text of ${change}" -m "${TRAILER}" && sh tools/v2.sh preflight push && git push -q -u origin ${branch}`, 'runner: push')
if (!pushed.ok) return stop(`push: ${pushed.output}`)

for (let ship = 1; ; ship++) {
  const m = await agent(`Merge the pull request of the branch ${branch} once CI is green on its head, with the squash message that \`cd ${tree} && sh tools/v2.sh message ${change}\` prints. Follow .claude/agents/v2-merger.md.`,
    { agentType: 'v2-merger', schema: MERGED, label: `merger ${ship}` })
  if (m && m.status === 'merged') { say(`merged: ${m.sha || ''}`); break }
  if (ship >= MAX_SHIPS || !m || m.status === 'stopped') return stop(`merge: ${(m && (m.problem || m.status)) || 'no result'}`)
  if (m.status === 'pending') continue
  if (m.status === 'conflict') {
    const mm = await run('git fetch -q origin main && git merge -q --no-edit origin/main', 'runner: merge main')
    if (!mm.ok) {
      const w = await contributor(`Merging origin/main into ${branch} conflicts. Resolve every conflict keeping both sides' behavior, and commit the merge:\n\n${mm.output.slice(-2000)}`, 'contributor: conflict')
      if (w && w.status === 'stopped') return stop(`contributor: ${w.question || w.summary}`)
    }
  } else {
    const w = await contributor(`CI is red on ${branch}. Fix the cause, test first where it is a behavior, and commit:\n\n${(m.problem || '').slice(-3000)}`, 'contributor: CI fix')
    if (w && w.status === 'stopped') return stop(`contributor: ${w.question || w.summary}`)
  }
  const again = await run(`sh tools/v2.sh preflight check && make stages && git push -q origin ${branch}`, 'runner: verify and push')
  if (!again.ok) return stop(`verify after ${m.status}: ${again.output.slice(-1500)}`)
}

return { change, branch, report }
