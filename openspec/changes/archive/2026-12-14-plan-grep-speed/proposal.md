# Proposal: plan grep-speed, the grep picker per key and one search per paste

## Why

On 2026-12-14 the user made two requests:

- "wdym this grep can be faster?", then "Plz" to a backlog item measured first, fixed test first, and planned after the current chain. At d6d4a5f0 a key of the bench's grep scenario takes about 18 ms and 528.5 allocations, under its budget of 1,100. Reading the code suggests a backspace rescans lines whose results were computed a key before.
- "when I paste in the search a string it lags, how can we improve it?" In the command-line mode each pasted character runs its own search (PreviewSearch for `/` and `?`, the picker's search for a plugin prompt), so a paste of N characters runs N searches.

The user decided to put both in one sprint: "yes add the paste fix to the grep sprint". The deliver workflow delivers sprint files, so this plan writes one.

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Add `docs/sprints/sprint.20261214T043844Z.md`, grep-speed (2 tasks, change grep-speed, branch feature/grep-speed):
  - task 1, `grep-per-key`: measure where a grep key's time and allocations go, then make the change the figures support, test first, results and order unchanged;
  - task 2, `paste-once-cmdline`: a bracketed paste into the command line gathers its characters and runs one edit, one search, and one prompt update at Key::PASTE_END, with a new paste scenario in bench/keys.rb and its allocation budget.
- The sprint goes last on track A, after compile-root-cause, the gated Spinel bump, and make-test-workflow, and is delivered only when the user asks.

## Out of scope

- Any delivery, measurement, or code change. The sprint does those.
- Every other planned sprint file, which stays as written.
- Backlog, queue, and deferred entries: none holds this work, so none moves.
- Anything sent to Spinel or its maintainers (the user's decision: "do not send anything to spinel").

## Impact

- One new sprint file under `docs/sprints/`.
- No delta specs (`skip_specs: true`).
