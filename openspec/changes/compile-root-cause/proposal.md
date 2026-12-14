# Proposal: the root cause of the slow compile, and its fixes

## Why

The user asked on 2026-12-11 to find why a test program takes tens of seconds to compile ("check why we take too long time to build a file... it should be faster no? Maybe a bottleneck?", "And we need to find the root cause for compiling slowly"), and on 2026-12-13 had a council measure it: Spinel types and solves every loaded node on every sweep of its fixpoint whether or not anything calls it, and carat loads its whole library into 401 of its 416 test programs, so the cost follows what is required, not what is called. The sprint file is `docs/sprints/sprint.20261211T110417Z.md`: nine tasks, the root cause first and its fixes after, each judged by measured seconds, none by a figure the council took at another pin. Every RBS sprint has merged (rbs-strict last), so every compile now fails on a widened slot or a strict-rbs error, and the typing left is a floor, not a lever; what is left is the load, the dropped seeds, and Spinel itself.

## What Changes

- The root cause is measured again at the pin d6d4a5f0 and reproduced by reduced probes that run through Spinel as groups of a tools test, each failing when the probe does not show the cost the note claims; the note is in `docs/spinel-notes.md` and the evidence in the design (task 1).
- The dropped seeds stop re-running the fixpoint: a check fails a root whose report shows `an_settle_seed_boxes` changing slots, the `key_of` inputs and `Manifest`'s bindings are typed, and `Host#read_buffer` answers a missing `BufferView` as `ActionHandler#call` answers a failure (tasks 3 and 4).
- Test programs and library files require what they name, behind a lint rule and a budget of loaded files that only ever tightens (task 2).
- The constructs the note names beyond those are rewritten, the build parts build-repeats left are wired, and what only Spinel can change goes with its figures to `docs/sprints/deferred.md` (tasks 5, 6, and 7).
- The runner is split into shards, and the plugins leave `carat.rb`, only when the measured gain beats the noise band of about 15 s (tasks 8 and 9).

## Capabilities

None: no editor behavior changes (`skip_specs`).

## Out of scope

- A Spinel change, a fork pin, or an older Spinel: what needs one goes with its figures to `docs/sprints/deferred.md`.
- The Spinel bump to the newest upstream, gated after this sprint (`docs/sprints/sprint.20261210T134632Z.md`); every figure names its pin, and the figures at other commits are diagnosis in a scratch tree.
- A skipped, disabled, or quarantined test, a lost assertion, a loosened budget or guard.
