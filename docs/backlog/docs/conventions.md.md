# Backlog: docs/conventions.md

## The README's commands table omits six make targets

- Where: `docs/conventions.md`, moved from `README.md` by `readme-rewrite`: `README.md` line 14, the commands table, which has no row for `make clean`, `make pack`, `make spinel-rev`, or `make help` (line 12 now names `make install`), periodic quality advisory at df5a203, nor for `make metrics` or `make metrics-compare`, periodic quality at 3895e21.
- Why it matters: the map's Build and CI rule gives every command a README line, and goal 12 keeps the README current.
- Fix outline: add one row naming the missing targets, or one row per target, checked against `make help`.
- Category: design
- Added: 2026-11-09
- Merged: ### the commands table omits make pack, clean, spinel-rev, and at README.md:21 (sprint-26 sweep quality, note 48)
- Location: README.md:21
- Why: the commands table omits make pack, clean, spinel-rev, and help, while the rule of map area 1 gives every command a target, a Commands line, and a README line
- Fix: add the four rows

### The README omits gt and node (sprint-18 sweep quality)
- Location: `docs/conventions.md`, moved from `README.md` by `readme-rewrite`: `README.md:91`, `README.md:9`; `Makefile:218`.
- Why it matters: the option list lacks gt; the prerequisites lack node, which `make doctor` requires and the js tools cases run.
- Fix outline: add gt beside jumptab; name node as a prerequisite of the checks or drop it from doctor.
- Also: Makefile
- Category: design
- Added: 2026-11-18
