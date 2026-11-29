# Design

## Context

`splitAgainstUser` refuses a plan whose decisions or notes read as a split when the brief's USER DECISIONS says one delivery. It tested the raw text, so the word inside a code name or a quoted backlog heading counted.

## Goals / Non-Goals

**Goals:**
- Only the planner's own split stops the run.

**Non-Goals:**
- Any change to the plan step's stop, the plan schema, or the planner agent file.

## Decisions

- Strip before testing, not a new schema field: a local `bare` function removes backticked spans, double-quoted spans, `x.split`-style and `split.x`-style names, and `split(` from the line, and the same test then runs on what is left. The override and no-split exemptions still read the original line.
- A split worded as a directive stays a split inside quotes: a second test reads the line with only its quote marks removed for the word followed by the brief, the change, the work, into, up, off, or in two and more. A quoted heading ("splits its Usage list") and a code name (`split.raised`) do not match it. A quoted real split ("split into two changes", `split` the brief) therefore stops the run.
- Alternative: require the word split next to a verb about the change; rejected, since the planner words a split freely.

## Security first

No input crosses a trust boundary: the text is the planner's own result, matched by a regular expression with no nested quantifiers.
