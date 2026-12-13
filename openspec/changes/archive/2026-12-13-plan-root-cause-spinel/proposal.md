# Proposal: fold the compile root cause council into compile-root-cause and the bump

## Why

On 2026-12-13 the user asked for a council on the real bottleneck of the compile: "Please make a council to analyze the REAL BOTTLENECK on it... why the compile takes longer... is it because the tests? Is it because of the code way to load? Get a flame graph or something like this to analyze". They added "The intention is the new commit please", so the council measured Spinel's newest upstream commit 3f2edb3f against the pin d6d4a5f0, and "the plan is to see what's the issue in long buildings, the root cause ok? So add more POV on it".

A council of ten worked in scratch files only and committed nothing. It measured on main 554a8cd0 and found:

- The root cause: Spinel types and solves every loaded node on every sweep of its fixpoint, whether or not anything calls it.
- carat loads its whole library into 401 of 416 tests. tools/new.sh:307 writes that require, and docs/conventions.md:99 makes it the convention.
- So cost follows what is required, not what is called: the whole library calling nothing costs 37.4 s, the domain alone 6.2 s.
- Two carat causes make the fixpoint run again:
  - Host#read_buffer only raises and has no return signature.
  - Boxed key_of inputs come from Manifest's untyped @bindings.
- An alias in one test is miscompiled at 3f2edb3f.
- Spinel's own costs (sga_index, class_value_escapes) make up the rest of the newest runner's +16.7 s.

The user decided "Both" (carat-side shrinking, and Spinel patches offered upstream with figures, never pinned from a fork) and "Fold all in" (amend compile-root-cause with the council's fixes).

## What Changes

This change is outside the roadmap of `docs/architecture.md`: it plans work and changes no editor behavior.

- Amend compile-root-cause (`docs/sprints/sprint.20261211T110417Z.md`), which goes from 5 tasks to 9, renumbered in delivery order:
  - task 1, the root cause, gains the council's chain, figures, and open questions;
  - task 2 is C1, narrow requires after a lint rule that every carat file requires what it names;
  - task 3 is C2, the typed key_of inputs and manifests, behind a guard on an_settle_seed_boxes changed=;
  - task 4 is C3, Host#read_buffer answering a missing BufferView;
  - task 5 is the old task 3, the rest of the balloon fixes;
  - task 6 is C5, the build wiring build-repeats left;
  - task 7 is the old task 4, the upstream list, which gains S1 to S5;
  - task 8 is the old task 5, the shards (C6), measured after C1 to C3;
  - task 9 is C7, the plugins out of carat.rb, only if measured.
- Amend the Spinel bump (`docs/sprints/sprint.20261210T134632Z.md`), whose task 5 is C4: drop the alias at test/domain_messages.rb:9, red as the cc failure at the new pin.

## Out of scope

- Any delivery, measurement, or code change. The sprints do those.
- Every other sprint file, and the order of track A, which is unchanged.
- docs/queue-feature.md, which already names this order and is at its byte budget.
- Backlog and queue items: none holds this work, so none moves.
- The entries of `docs/sprints/deferred.md`, which stay; task 7 adds S1 to S5 when delivered.
- The council's reports, which are scratch files outside the repository.

## Impact

- Two amended sprint files under `docs/sprints/`.
- No delta specs (`skip_specs: true`).
