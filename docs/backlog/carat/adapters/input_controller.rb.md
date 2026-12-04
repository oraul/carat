# Backlog: carat/adapters/input_controller.rb

## The read timeout cut to a notification's deadline has no test

- Where: `carat/adapters/input_controller.rb` line 152, at the `feedback` change; only the harness pump is exercised. Quality advisory of `feedback`.
- Why it matters: a regression that waits the full timeout leaves a notification on screen past its deadline unnoticed.
- Fix outline: have the terminal double record the timeout of `read_key` and assert it is cut while a notice shows.
- Category: editor
- Added: 2026-11-09

## The start screen check calls handle in both branches

- Where: `carat/adapters/input_controller.rb:128`. Periodic quality.
- Why it matters: duplicated call.
- Fix outline: dismiss when shown, then one handle call. Backlog batches (dead code).
- Category: editor
- Added: 2026-11-10

## InputController hand-writes a reader and repeats a call

- Where: `carat/adapters/input_controller.rb:128`, `:137`. Periodic quality advisory.
- Fix outline: `attr_reader :decoder #: KeyDecoder`; dismiss first, then one `handle`. Backlog batches (copies).
- Category: editor
- Added: 2026-11-10

### Asynchronous language features have no extension point (architecture-review H2)

Location: `carat/adapters/input_controller.rb:62` (constructor takes `show_completion`, `show_hover`, `show_definition`, `show_signature`, `signature`); `carat/use_cases/handle_key.rb:92-105` (`follow_hover`, `follow_definition`, `follow_signature`, `follow_palette`). Why: each new feature of this kind (references, rename) widens two constructors, the assembly, and the idle and after-key paths by hand, and the order answers are shown or floats followed is implicit. Fix outline: an ordered list of idle steps (`call(state)` answering whether it showed something) and one of after-key followers, filled by each feature's `register` like the action table, so `InputController` and `HandleKey` walk a list.
- Also: carat/use_cases/handle_key.rb
- Category: editor
- Added: 2026-11-15

### Pump writes handle (sprint-20 sweep quality, input_controller.rb:134)

- Location: `carat/adapters/input_controller.rb:134`
- Why: pump writes handle(state, @decoder.feed(bytes)) twice around the start screen's dismissal
- Fix: dismiss when showing, remember it, and return handle(...) || dismissed once
- Category: editor
- Added: 2026-11-19

### carat/adapters/input_controller.rb:134: duplication: both branches call handle(state, @decoder.feed(bytes)), the start-screen branch (sprint-22 sweep quality)

- Location: `carat/adapters/input_controller.rb:134`
- Why: duplication: both branches call handle(state, @decoder.feed(bytes)), the start-screen branch only adding dismiss and a forced true
- Fix: dismiss when showing, then return handle(...) || dismissed
- Category: editor
- Added: 2026-11-20

### pump calls handle(state, @decoder.feed(bytes)) in the start-screen branch and at carat/adapters/input_controller.rb:135 (sprint-26 sweep quality, note 14)

- Location: carat/adapters/input_controller.rb:135
- Why: pump calls handle(state, @decoder.feed(bytes)) in the start-screen branch and again after it
- Fix: dismiss the start screen when it shows, then one handle call, returning true when it was dismissed
- Category: editor
- Added: 2026-11-22
