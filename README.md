# carat

carat is a terminal IDE written in Ruby 4 and built only with Spinel, which compiles Ruby to a native binary. It brings Neovim's modal editing, language servers, and a plugin system to the terminal, and it needs no Ruby interpreter to build or to run.

![carat opening, the file explorer, a Ruby file with a language server popup, and the file finder](docs/media/demo.gif)

The demo opens carat on its own repository, opens the file explorer and a Ruby file, shows a popup of the language server, and finds a file with the file finder; the language server in the demo is the user's own ruby-lsp, recorded once, and carat itself runs no Ruby interpreter.

## Quick start

You need a C compiler, `make`, `git`, `curl`, and `node`, which runs OpenSpec.

```sh
make toolchain
make build
build/bin/carat FILE
```

`make toolchain` fetches and builds the pinned Spinel once; `make build` compiles the editor; `carat` with no argument starts on an empty buffer and the start screen.

## What it does today

- Split windows, tab pages, a file tree, and a file finder.
- Neovim's modes, motions, operators, text objects, counts, registers, undo branches, and folds.
- Search, substitute, global, and the line commands of the command line.
- Syntax highlighting, themes, and git signs in the gutter.
- Language servers: completion, hover documentation, definitions, and diagnostics.
- Plugins compiled into the binary, on one API.
- Settings in plain text files, with a key map you can change.

## First steps

- The leader key is Space; pause after it and a hint lists what each group of keys does.
- `<leader>e` opens the file tree, `<leader>f` then `f` or `<C-p>` the file finder, `<leader>p` the command palette.
- `:w` saves, `:q` quits, and `/` searches, as in Neovim.

## Where everything else lives

- `docs/compatibility.md`: every Neovim command carat implements, with its keys, options, and tests.
- `docs/examples.md`: the settings files, and the golden file of each kind.
- `docs/architecture.md`: the layers and their hard rules.
- `docs/design.md`: the look, colors, and glyphs.
- `docs/codebase-map.md`: every source file by layer.
- `docs/conventions.md`: the coding rules, and every make target.
- `docs/plugins.md`: how to write a compiled plugin.
- `docs/actions.md`: the action names a key map may use.
- `docs/spinel-notes.md`: every Spinel pitfall met.
- `docs/workflow.md`: how a change is delivered, and the gates.
- `docs/pull-requests.md`: the pull request rules.

## How carat is built with AI

Claude agents write every change, from a feature to a one-line fix, through a test-first workflow, and a person decides what to build and reads the result. A planner writes sprint files, a contributor applies each task test first through OpenSpec, a reviewer reviews the diff in at most 10 rounds, and a merger squash-merges the pull request once CI is green. Scripts check the rules; see `docs/workflow.md`.

```mermaid
flowchart TD
  U["Your request"] --> P["Planner: writes sprint files"]
  P --> C["Contributor: each task test first, through OpenSpec"]
  C --> R["Reviewer: a security and a code review"]
  R -->|"findings, test first"| C
  R -->|"no finding, at most 10 rounds"| A["Contributor: archive"]
  R -.->|"what is left"| D["Deferred: docs/sprints/deferred.md"]
  A --> V["Verify and the gates"]
  V --> PR["Pull request and CI"]
  PR --> M["Merger: guarded squash merge into main"]
```

## License

carat is released under the MIT License; see `LICENSE`.

`tools/spinel/` holds a header generated from Spinel (MIT, by Yukihiro Matsumoto) and a generator modeled on Spinel's.
