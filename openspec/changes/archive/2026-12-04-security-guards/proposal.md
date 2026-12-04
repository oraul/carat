# Proposal: the security and guard lows

## Why

The user's request of 2026-12-03 planned this sprint (docs/sprints/sprint.20261203T220600Z.md) from five Pool items of docs/queue-backlog.md, the Medium first: the agents' Skill tool is in no hook matcher, so an agent led astray can load any skill, including one that changes the configuration; a pager key in .git/config runs a shell command whenever git pages, and the guard does not refuse it; a file operation checks containment and acts in a separate call; a paste can end itself on a terminal that passes the end mark through; and the OpenSpec command and the gateway's decoded paths accept more than they should.

## What Changes

- Skill goes through the guard (sprint task 1, skill-guard): the PreToolUse matchers of contributor.md and planner.md hold Skill, the contributor profile of tools/agent_guard.sh admits a Skill call naming one of the six openspec-* skills under .claude/skills/ and refuses any other name, a call with no name, and a name holding a path, and docs/workflow.md says the hook judges Skill calls.
- The pager keys join RISKY_CONFIG (task 2, risky-config-pager): `pager.CMD` keys are refused by the guard and the origin gate, the two RISKY_CONFIG lines still equal.
- File operations and ex ranges (task 3, ex-files-lows): the make_path create no longer follows a parent swapped for a link (or the Spinel limit is recorded), ex ranges resolve `+N`, `-N`, `;`, `/pat/`, `?pat?`, and `'a` to `'z`, and the duplicated count readers, letter tests, and count ranges become one each; dead members and comments go.
- Pastes and the key path (task 4, key-input-lows): keys read straight after a paste's end mark are dropped, a pasted newline breaks the line unmapped, a lone prefix of a user binding times out, one mode decision after a prompt, one handle call in pump, one WriteQuitAll, injected request holders, one contract for step's queue, and fewer allocations per key.
- The OpenSpec command and decoded paths (task 5, lane-guard-lows-c): OPENSPEC_CMD is honoured only for the tools test's stub, and a decoded path holding a control character is answered as no path.

Only the first theme is applied by the run that proposes the change; the next runs apply the others.

## Out of scope

The council items of the user's list, the debugger items, and the parts of the lane-guard entries that went with workflow v1.
