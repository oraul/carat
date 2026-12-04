# Backlog: README.md

## The README's commands table omits six make targets

- Where: `README.md` line 14, the commands table, which has no row for `make clean`, `make pack`, `make spinel-rev`, or `make help` (line 12 now names `make install`), periodic quality advisory at df5a203, nor for `make metrics` or `make metrics-compare`, periodic quality at 3895e21.
- Why it matters: the map's Build and CI rule gives every command a README line, and goal 12 keeps the README current.
- Fix outline: add one row naming the missing targets, or one row per target, checked against `make help`.
- Category: design
- Added: 2026-11-09
- Merged: ### the commands table omits make pack, clean, spinel-rev, and at README.md:21 (sprint-26 sweep quality, note 48)
- Location: README.md:21
- Why: the commands table omits make pack, clean, spinel-rev, and help, while the rule of map area 1 gives every command a target, a Commands line, and a README line
- Fix: add the four rows

## Completion docs advisories

- Where: `README.md` (line 63 at 334d899), where the raw-mode sentence explaining why Ctrl-S works moved to the end of the completion paragraph; the language-services area of `docs/codebase-map.md` (line 593) names only `test/domain_rpc_framer.rb` for `ControlText`, though `test/domain_fuzzy_match.rb` (line 267 of the map) also holds the `ControlText.plain`, `CompletionItem`, and `CompletionList` tables; the 5.3 bullet of `docs/architecture.md` (line 180) says these use cases answer an unavailable service with an empty response and a message, while completion with no ready source opens nothing and reports nothing. Quality advisories in `completion`.
- Why it matters: the README sentence no longer follows the Ctrl-S sentence it explains, the map hides where the `ControlText.plain` table lives, and the architecture contradicts the completion spec (typing behaves as without completion).
- Fix outline: put the raw-mode sentence back after "Ctrl-S saves ... stay in insert mode." and keep the completion paragraph on its own; name `test/domain_fuzzy_match.rb` for `ControlText.plain` in the language-services line or move those tables to a test named after them; say completion stays silent when its source is not ready, or state the `CompletionPort` route in the 5.1 completion bullet instead.
- Also: docs/codebase-map.md, test/domain_rpc_framer.rb, test/domain_fuzzy_match.rb, docs/architecture.md
- Category: design
- Added: 2026-11-07

## The README's parameter-info sentence splits a paragraph

- Where: `README.md` line 64 at c1b3a12 (periodic quality). Queued in `docs-index`.
- Why it matters: the sentence follows the raw-mode Ctrl-S note, separating it from the language-service description.
- Fix outline: move it before the raw-mode sentence.
- Category: design
- Added: 2026-11-09

### Quality advisory: README says finder boxes share an edge under every border (README.md:58)

- Location: README.md:58
- Why: docs currency; it says the finder's list and preview boxes share an edge, but under option.winborder none they stand two columns apart.
- Fix: say they share an edge under a drawn border and keep a gap under none.
- Category: design
- Added: 2026-11-14

### Spinel's MIT notice does not travel with the vendored generated header (README.md:212)

- Location: README.md:212, the credit line, and tools/spinel/spinel_rt_responds_generated.h.
- Why: the MIT condition asks that Spinel's copyright and permission notice go with copies of substantial portions; the credit line names the license without carrying that notice for the vendored header. Found by the quality review of mit-license (advisory).
- Fix outline: in a later item, put Spinel's copyright line and MIT notice in a comment at the top of the tools/spinel/ files, or record in the design why the generated method-name tables need none.
- Also: tools/spinel/spinel_rt_responds_generated.h
- Category: design
- Added: 2026-11-15

### The README omits gt and node (sprint-18 sweep quality)
- Location: `README.md:91`, `README.md:9`; `Makefile:218`.
- Why it matters: the option list lacks gt; the prerequisites lack node, which `make doctor` requires and the js tools cases run.
- Fix outline: add gt beside jumptab; name node as a prerequisite of the checks or drop it from doctor.
- Also: Makefile
- Category: design
- Added: 2026-11-18
