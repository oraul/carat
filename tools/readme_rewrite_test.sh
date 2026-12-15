#!/bin/sh
# Tests the README rewrite: that each text the README held before the rewrite
# is in the document that owns it now, word for word, and what the new README
# and the checks that hold it say.
# Usage: sh tools/readme_rewrite_test.sh [GROUP...]   with no group, every group runs;
# groups: targets, workflow-docs, config-docs, ex-docs, view-docs, key-docs,
# summary-docs, readme, budget, paragraphs, mermaid, gates, backlog-closed,
# backlog-moved, review-docs-lint, review-scopes, review-scopes-none,
# review-scopes-space, review-backlog, review-plugins
# The groups of the moved text read the documents the text lands in, never
# README.md, which stops holding it. Run from the repository root.
set -u
here=$(cd "$(dirname "$0")" && pwd)
# the groups that read the tree read this repository, whatever the caller's directory
cd "$here/.." || exit 2
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-readme-rewrite.XXXXXX")
trap 'rm -rf "$work"' EXIT

# section FILE HEADING: the text under the line HEADING of FILE, up to the
# next heading of the same or a higher level; a line inside a fenced block
# is no heading.
section() {
  awk -v h="$2" '
    function level(s,   n) { n = 0; while (substr(s, n + 1, 1) == "#") n++; return n }
    /^```/ { fence = !fence }
    !fence && $0 == h { on = 1; lv = level($0); next }
    on && !fence && /^#/ && level($0) <= lv { exit }
    on { print }' "$1" 2> /dev/null
}

# has_in FILE HEADING: each phrase read from standard input is in the section
# HEADING of FILE, word for word; a missing section or phrase is reported.
has_in() {
  section "$1" "$2" > "$work/section"
  if [ ! -s "$work/section" ]; then
    echo "fail: $1 has no section $2"
    fail=1
    cat > /dev/null
    return
  fi
  while IFS= read -r phrase; do
    if ! grep -q -F -e "$phrase" "$work/section"; then
      echo "fail: the section $2 of $1 does not hold: $phrase"
      fail=1
    fi
  done
}

# group_targets: the build steps and the make target table of the old README
# are in docs/conventions.md, in the Commands section.
group_targets() {
  has_in docs/conventions.md '### Building from source' << 'PHRASES'
The prerequisites are a C compiler, `make`, `git`, and `
n, so a CRuby installed on the machine is never reached.
1. `make toolchain` fetches the pinned Spinel commit int
ere on its own, and `make toolchain-clean` removes them.
2. `make build` compiles the editor to `build/bin/carat`
 anywhere; `make install` puts it on the `PATH` instead.
3. `make check` runs the canonical stage list: the toolc
 `spin test` compares against the `ruby` on your `PATH`.
PHRASES
  has_in docs/conventions.md '### Make targets' << 'PHRASES'
| Command | What it does |
| --- | --- |
| `make doctor` | Check that `spinel`, `spinel-doctor`, `spin`, a C compiler, `make`, `git`, `curl`, and `node` are on the path, and tha
t the `ruby` every target reaches is the refusing stub |
| `make no-cruby` | Prove that a test program without a 
apshot fails instead of being compared against a CRuby |
| `make toolchain` | Fetch, build without Ruby, and install the pinned Spinel commit under `tmp/` |
| `make spinel-header` | Regenerate the vendored Spinel 
; run it when bumping the pin, before `make toolchain` |
| `make toolchain-clean` | Remove SPINEL_SRC and PREFIX, the Spinel checkout and the installed toolchain (default `tmp/.spinel` and `tmp/.toolchain`), and nothing else of `tmp/`, where the delivery worktrees live |
| `make build` | Compile `bin/*.rb` into `build/bin` and print how to run it from anywhere; a build that passed also stamps `build/bin/carat-gen-config` for `make gen-config`, which then finds it up to date (`tools/up_to_date.sh`), and one that fails or warns leaves no such binary and stamp |
| `make dev-build` | Compile the editor with the develop
t runs on pull requests, and check its analysis budget; it skips the compile
| `make run FILE=path` | Build and run the editor on a file |
| `make test` | Build, compile every test into the four shards of the test runner, then run each test against its snapshot |
| `make test-build`, `make test-run` | The two halves of
e test step: compile the four shards of the runner side by side, run the tests from them; each shard skips its compile
| `make test-one T=test/NAME.rb` | Run one test against its snapshot, from `build/test/run_all` (the runner) when the shard that holds the test is up to date for every file the test loads: `build/test/run_all_K.stamp` holds the key (the shard's program, the Spinel version line, `spin flags`, the pin, and the flags of the compile) and neither the shard's program nor any file of Spinel's load graph of the test, nor any toolchain file `spin flags --deps` names, is newer than the stamp (`tools/up_to_date.sh`), and no shard was stamped after `build/test/run_all` was written, so a `make test-build` that did not finish is never trusted; it says `runs from the runner`, compiles nothing, and a failure names the runner and the output file; otherwise it says `not from the runner` and why (the test is in no shard, the runner is missing, the last test-build did not finish, or a file, a flag, the pin, or Spinel changed) and compiles the test alone, a test the runner does not hold (a runner that exits 2 for its name) never passes from it, and a test in no shard is compiled alone; the compile of the test alone skips itself, and says `up to date, no compile`, when `build/test-one/NAME` is up to date by the same check on its own stamp (`build/test-one/NAME.stamp`), recompiles, naming why, when the test, a file it loads, a flag, the pin, or Spinel changed, or the binary or its stamp is missing, and a compile that fails or warns leaves no binary and no stamp, so a stale one never runs; on every call, on both paths, it compares the output of the test with the snapshot byte for byte, keeps the output in `build/test-one/NAME.out` (never in `build/test/`, whose `times.tsv` is the whole suite's), and keeps Spinel's phase report of a compile in `build/test-one/NAME.timing` |
| `make lint` | Run the lint test program only |
| `make types` | Print the signatures Spinel inferred; it skips the compile, saying `up to date, no compile` on standard error, when `tmp/.types/carat.rbs` is up to date (its `.stamp`, `tools/up_to_date.sh`) and recompiles on a change, and a compile that fails or warns leaves no binary (the output) and no stamp |
| `make diagnose` | Run `spinel-doctor` on every compile root: `bin/*.rb` and the test runner |
| `make diagnose-one T=path` | Run `spinel-doctor` on one file |
| `make bench` | Build and run the key benchmark: time, 
ytes written, collector share, and allocations per key |
| `make bench-budget` | Build the benchmark with the dev
ey of the grep scenario over 150,000 lines; CI runs it; it skips the compile
| `make analysis-budget` | Fail when Spinel's analysis o
ake test-build` check their own reports on every build |
| `make profile` | Build the benchmark with `spinel --pr
 and print the top functions with `perf` when it works |
| `make snapshots` | Rebuild the test runner and rewrite every test's snapshot from it |
| `make gen-config` | Regenerate the default config mirror and the plugin registry; it skips the compile of `carat-gen-config`, and says `up to date, no compile`, when `build/bin/carat-gen-config` is up to date (its `.stamp`, `tools/up_to_date.sh`, which a passing `make build` writes too) and always runs the binary; a compile that fails or warns leaves no binary and no stamp, and a change recompiles |
| `make config-current` | Fail when `make gen-config` rewrote the config mirror or the plugin registry; with the generator up to date (after a passing `make build`) it compiles nothing |
| `make docs-lint` | Check the documents agents read: `d
 item of the lane queues tagged with a tier and a size |
| `make tools-test` | Test the shell tools behind CI and the workflow in temporary repositories, whose fixture commits are unsigned (`commit.gpgsign=false` through the environment, so a run does not depend on the signing configuration of whoever starts it); a row, `tools/test_timing.sh counts row`, fails a test whose assertions dropped, or whose snapshot vanished, since the merge base of the branch with origin/main |
| `make gates` | Check the branch against the rules: the
very changed tool script, and the attribution settings |
| `make check` | Run every stage of `CHECK_STAGES` in or
ages a push needs); `make check-stage S=NAME` runs one |
| `make new-use-case`, `make new-action`, `make new-ex-c
and a snapshot; `docs/examples.md` lists the arguments |
| `make spec-list`, `make spec-validate`, `make spec-upd
ach active change as its archive would leave the specs |
PHRASES
}

# group_workflow_docs: the paragraphs of the old README on the gates and the
# document budget are in docs/workflow.md, worded for the gates as they read
# after the rewrite (a default configuration change needs the documents that
# hold the configuration, a spec change the compatibility table).
group_workflow_docs() {
  has_in docs/workflow.md '## Gates and the document budget' << 'PHRASES'
Rules are checked, not remembered. `tools/gates.sh` refu
 hook a checkout can write would run code of any branch.
Documents are budgeted too. `make docs-lint`, a stage of
moving to `docs/spinel-notes.md` and `docs/examples.md`.
PHRASES
  has_in docs/workflow.md '## Gates and the document budget' << 'PHRASES'
a make target change without CLAUDE.md or `docs/conventions.md`
a default configuration change without `docs/compatibility.md` or `docs/examples.md`
a spec change that leaves `docs/compatibility.md` or `docs/architecture.md` as they were
PHRASES
}

# group_config_docs: the configuration section of the old README, the files
# and their lines, is in docs/examples.md.
group_config_docs() {
  has_in docs/examples.md '## Configuration' << 'PHRASES'
Carat reads its settings from plain text files of one se
ash), `#` starts a comment, and blank lines are ignored.
# ~/.config/carat/caratrc
option.number true
option.tabstop 2
option.theme carat-dark
keymap.normal <leader>e plugin.explorer.toggle
keymap.normal <leader>w :w<CR>
keymap.normal Q none
plugin.explorer.enabled true
plugin.explorer.width 30
plugin.explorer.ignore .git build tmp
plugin.finder.ignore .git build tmp node_modules
- `option.<name>` sets an option by its Vim name (`numbe
l` for every one; `startscreen` is read only at startup.
- `keymap.<mode> <keys> <action>` binds keys in Vim nota
`keymap.leader <Space>` sets what `<leader>` stands for.
- `plugin.<name>.enabled` turns a plugin on or off, and `plugin.<name>.<option>` sets one of its options.
- `language.<name>.lsp` names the command a language ser
<leader>` write and quit bindings onto keys such as `d`.
The files load in order, and a later line wins: the buil
oned repository cannot hang or exhaust Carat at startup.
PHRASES
}

# group_ex_docs: the search, substitute, and global details of the old README
# are in the Search, Substitute, and Global sections of docs/compatibility.md.
group_ex_docs() {
  has_in docs/compatibility.md '### Searching' << 'PHRASES'
`/pattern<CR>` searches forward and `?pattern<CR>` backw
rlier patterns or commands starting with what you typed.
- Patterns are Vim's magic patterns: `. * \+ \= \{n,m} ^
ring; back references and look-around are not supported.
- `hlsearch` (on) highlights every match until `:noh`, t
 view, are painted in `MatchParen` (not in insert mode).
- A pattern can never hang Carat: one too large is refus
 a search that would scan too long stops with a message.
- `:messages` keeps what the message row told you, an er
left out, the wrap message and a failed search are kept.
PHRASES
  has_in docs/compatibility.md '### Substituting' << 'PHRASES'
`:s/pattern/string/` replaces the first match on the cur
g, `\u \U \l \L \e` for case, and `\r` for a line break.
- The flags `& e g i I n r p #` work as in Vim: `:%s/x//
Not implemented and leave the last substitute as it was.
- `:&`, `:s` alone, and `&` repeat the last substitute o
&` on every line with the last search pattern and flags.
- A substitute is one undo step, its pattern becomes the
 would work too long changes nothing and reports `E363`.
PHRASES
  has_in docs/compatibility.md '### Running commands on matching lines' << 'PHRASES'
`:g/pattern/command` runs an ex command on every line th
he lines (`:10,20g/x/d`); without one every line counts.
- A line is visited only if it matched before the comman
command deletes or inserts are never visited by mistake.
- `:[range]d [x] [count]` deletes lines into a register, the numbered registers shifting as with `dd`.
- A global is one undo step, its pattern becomes the las
arch for `n`, and like a search it can never hang Carat.
PHRASES
}

# group_view_docs: the syntax highlighting, file tree, and icons details of the
# old README are in the Syntax highlighting, File explorer, and Options read
# so far sections of docs/compatibility.md.
group_view_docs() {
  has_in docs/compatibility.md '### Highlighting and themes' << 'PHRASES'
Carat highlights the files whose filetype a plugin token
s only until the colors after it are the same as before.
- `:syntax off` draws every buffer plain and `:syntax on` brings the colors back.
- `:set filetype=ruby` (or `:set ft=ruby`) highlights th
rns one buffer plain, and `:set ft?` shows the filetype.
The colors come from a palette, chosen by the `option.th
e row blank, since the status bar's pill shows the mode.
option.theme light_plus
option.background terminal
Carat writes 24-bit colors when the terminal sets `COLOR
hlighting off, add the line `plugin.ruby.enabled false`.
PHRASES
  has_in docs/compatibility.md '### The file tree' << 'PHRASES'
Each tab page has a left and a right sidebar and a botto
>ls`, `<leader>lr`, and `<leader>lp` hide and show them.
With two or more file windows each shows a winbar on its
bold, with no gem. Every tab ends in a thin `│` (`|`).
`<leader>e` (Space, then `e`) or `:Explorer` opens a fil
` reveals the current file in the tree. Inside the tree:
- `<CR>` or `l` opens a file in the window you came from
s it or goes to the parent (a top-level entry has none).
- `s`, `v`, and `t` open the file in a horizontal split, a vertical split, or a new tab page.
- `a` creates a file next to the entry, or a directory w
ped on the command line, Enter confirms, Escape cancels.
- `R` refreshes, `H` shows dot files, `-` moves the root
the root, `q` closes the tree, and `?` shows these keys.
- `j`, `k`, `gg`, `G`, and the `<C-w>` commands work as 
 the last file window quits even while the tree is open.
The tree draws its folders and file types with the icons
out a Nerd Font. Its options live in your configuration:
plugin.explorer.width 0
plugin.explorer.side left
plugin.explorer.show_hidden false
plugin.explorer.ignore .git build tmp
`side` is `left` or `right`, `show_hidden` lists names s
der>e` to something else, or to `none`, to free the key.
PHRASES
  has_in docs/compatibility.md '### Icons and Nerd Fonts' << 'PHRASES'
The file explorer, the diagnostics, and the plugins draw
xtra font is needed. The `icons` option chooses the set:
option.icons unicode
`unicode` is the default; `nerd` draws Nerd Font glyphs 
y name, so the option switches every icon in the editor.
To use the Nerd Font icons, install a Nerd Font, select 
n.icons nerd`. JetBrainsMono Nerd Font is a good choice.
- macOS: `brew install --cask font-jetbrains-mono-nerd-f
rainsMono Nerd Font" in the terminal's profile settings.
- Arch Linux: `pacman -S ttf-jetbrains-mono-nerd`.
- Other Linux distributions: download the `JetBrainsMono
 it into `~/.local/share/fonts/`, and run `fc-cache -f`.
- Windows: install the font on the Windows side (unpack 
le, so a terminal running Carat under WSL draws with it.
Then select the font in the terminal: in iTerm2, Termina
 a Nerd Font the `nerd` icon cells show boxes or blanks.
PHRASES
  has_in docs/compatibility.md '### The file tree' << 'PHRASES'
with the icons of Icons and Nerd Fonts, so it reads well with or without a Nerd Font
PHRASES
}

# group_key_docs: the starting, cursor, leader key, completion, and command
# line text of the old README is in the Start screen, Cursor line and cursor
# shape, Key hints and command palette, Completion popup, and Command-line
# mode sections of docs/compatibility.md.
group_key_docs() {
  has_in docs/compatibility.md '### Starting' << 'PHRASES'
`carat FILE` opens a file, or starts a new one when noth
cture is drawn in plain ASCII without colors of its own.
PHRASES
  has_in docs/compatibility.md '### The cursor and the terminal' << 'PHRASES'
The cursor is a block in normal mode, a bar in insert mo
inal gets its own cursor shape and its main screen back.
PHRASES
  has_in docs/compatibility.md '### Leader keys' << 'PHRASES'
The leader is Space. Its keys come in groups named by th
r the next key however long it takes; Escape cancels it.
- `<leader>w` windows: `ws` split, `wv` split vertically
 `wo` keep only this one; a count works as with `<C-w>`.
- `<leader>q` quit: `qq` quits as `:qa` does, `qw` writes every changed buffer and quits as `:wqa` does.
- `<leader>f` files: `fs` saves as `:w` does; `ff`, like
file picker and the grep picker, keeping what you typed.
- `<leader>b` buffers: `bb` lists them as `:ls` does, `b
tes this one, or with a count the buffer of that number.
- `<leader>d` docs: `dp` pins the documentation float `K
dd` peeks at the definition under the cursor in a float.
- `<leader>l` layout: `ls` hides the left sidebar and sh
ame for the right sidebar and `lp` for the bottom panel.
- `<leader>e` opens the file tree, as before.
- `<leader>p` (or F1) opens the command palette: every a
l-P move the selection, Enter runs it, Escape closes it.
Pause after a group key, or after `g`, `z`, or `<C-w>`, 
 a group of your own, as `keymap.group <leader>w panes`.
Ctrl-S saves in normal and in insert mode, where you stay in insert mode.
Text pasted through the terminal is text, never keys: in
ped on the command line), normal mode puts it after the cursor as `p` puts charwise text, a newline breaking the line there, as one undo step per read
a visual mode replaces its selection with it as `P` does, which ends the mode, and the other modes ignore it.
These keys moved: `<leader>w` used to write the file and
p.normal <leader>q :q<CR>` to `~/.config/carat/caratrc`.
PHRASES
  has_in docs/compatibility.md '#### In use' << 'PHRASES'
In insert mode a completion popup lists the names the la
rgument and closes when you leave the call or press Esc.
PHRASES
  has_in docs/compatibility.md '### The command line' << 'PHRASES'
`:` opens the command line, `/` and `?` the search promp
here yet; `docs/compatibility.md` lists the differences.
PHRASES
}

# group_summary_docs: the summary of what Carat implements, the old README's
# opening list, is in docs/compatibility.md before the command grammar, saying
# file finder, the plugin matching by substring or initials.
group_summary_docs() {
  has_in docs/compatibility.md '## What Carat implements today' << 'PHRASES'
Today it is an editor with split windows, tab pages, a p
 `docs/backlog/` the known items left for later changes.
PHRASES
  has_in docs/compatibility.md '## What Carat implements today' << 'PHRASES'
a file tree, and a file finder: normal, insert
the global commands `:g`, `:g!`, and `:v`
manual folds per window with `zf zo zc za zd zE zR zM`
A file that is not valid UTF-8 opens with its bytes kept
the built-in `git_signs` plugin, which shows the git branch
the file tree of the File explorer section
This file lists every Neovim command it implements with its test, and `docs/backlog/` the known items left for later changes.
PHRASES
  if section docs/compatibility.md '## What Carat implements today' | grep -q -F 'fuzzy file finder'; then
    echo "fail: the summary of docs/compatibility.md still says fuzzy file finder"
    fail=1
  fi
}

# group_readme: README.md is written for people, in the order of the sprint:
# what carat is, a quick start of three commands, what it does today, first
# steps in the editor, where everything else lives (one line per document),
# how it is built with AI with one mermaid block, and the license with the
# Spinel notice; the details it held live in the documents the groups above
# read, and the tests that read its old text read those documents now.
group_readme() {
  grep '^#' README.md > "$work/headings"
  printf '%s\n' '# carat' '## Quick start' '## What it does today' '## First steps' \
    '## Where everything else lives' '## How carat is built with AI' '## License' > "$work/want"
  if ! cmp -s "$work/headings" "$work/want"; then
    echo "fail: the headings of README.md are not, in order: Quick start, What it does today, First steps, Where everything else lives, How carat is built with AI, License"
    sed 's/^/  | /' "$work/headings"
    fail=1
  fi
  has_in README.md '## Quick start' << 'PHRASES'
make toolchain
make build
build/bin/carat
PHRASES
  if [ "$(section README.md '## Quick start' | grep -c -E '^(make toolchain|make build|build/bin/carat)')" -ne 3 ]; then
    echo "fail: the quick start of README.md is not three command lines: make toolchain, make build, build/bin/carat"
    fail=1
  fi
  has_in README.md '## First steps' << 'PHRASES'
<leader>e
<leader>f
<C-p>
PHRASES
  for doc in architecture design codebase-map conventions compatibility examples plugins spinel-notes workflow pull-requests actions; do
    if ! section README.md '## Where everything else lives' | grep -q -E "^- \`docs/$doc\.md\`"; then
      echo "fail: the section Where everything else lives of README.md has no bullet for docs/$doc.md"
      fail=1
    fi
  done
  has_in README.md '## How carat is built with AI' << 'PHRASES'
at most 10 rounds
```mermaid
PHRASES
  if [ "$(grep -c '^```mermaid$' README.md)" -ne 1 ]; then
    echo "fail: README.md does not hold exactly one mermaid block"
    fail=1
  fi
  has_in README.md '## License' << 'PHRASES'
MIT License
`LICENSE`
Spinel
PHRASES
  for old in '| `make doctor` |' 'hlsearch' 'fuzzy file finder' 'option.number true' 'JetBrainsMono' '`:g/pattern/command`'; do
    if grep -q -F -e "$old" README.md; then
      echo "fail: README.md still holds text that moved to a document: $old"
      fail=1
    fi
  done
  # the tests that read the README's old text read the documents now, and pass
  if grep -q -F '$root/README.md' tools/guard_lows_test.sh; then
    echo "fail: tools/guard_lows_test.sh still reads README.md"
    fail=1
  fi
  if grep -q -F "map group' README.md" tools/architecture_map_test.sh; then
    echo "fail: tools/architecture_map_test.sh still reads README.md"
    fail=1
  fi
  if grep -q -F 'tidy3: the README names' tools/workflow_test.sh; then
    echo "fail: tools/workflow_test.sh still reads README.md in its tidy3 group"
    fail=1
  fi
  sh tools/guard_lows_test.sh readme-ranges > "$work/out" 2>&1 || { echo "fail: readme-ranges of tools/guard_lows_test.sh"; sed 's/^/  | /' "$work/out"; fail=1; }
  sh tools/architecture_map_test.sh generator-text > "$work/out" 2>&1 || { echo "fail: generator-text of tools/architecture_map_test.sh"; sed 's/^/  | /' "$work/out"; fail=1; }
  sh tools/workflow_test.sh tidy3 max-reviews-readme > "$work/out" 2>&1 || { echo "fail: tidy3 or max-reviews-readme of tools/workflow_test.sh"; sed 's/^/  | /' "$work/out"; fail=1; }
}

# lint_tree NAME: a tree of the documents tools/docs_lint.sh reads, all
# passing; prints its path. README.md holds one line, "# readme", for the
# groups below to replace.
lint_tree() {
  d="$work/$1"
  rm -rf "$d"
  mkdir -p "$d/docs"
  printf '# Rules\n' > "$d/CLAUDE.md"
  echo "# readme" > "$d/README.md"
  echo "# design" > "$d/docs/design.md"
  echo "$d"
}

# lint_out DIR: the output of tools/docs_lint.sh on the tree DIR.
lint_out() {
  (cd "$1" && sh "$here/docs_lint.sh" . 2>&1)
}

# filled BYTES: a text of exactly BYTES bytes in lines of 80.
filled() {
  awk -v n="$1" 'BEGIN {
    s = sprintf("%79s", ""); gsub(/ /, "x", s)
    while (n >= 80) { print s; n -= 80 }
    if (n > 0) print substr(s, 1, n - 1) }'
}

# group_budget: README.md has a byte budget in tools/docs_lint.sh, 6144 bytes,
# which leaves room for the flowchart; a README of one byte more is refused,
# and this repository's README, diagram included, is within it.
group_budget() {
  d=$(lint_tree budget-over)
  filled 6145 > "$d/README.md"
  out=$(lint_out "$d")
  case $out in
    *"FAIL budgets: README.md is 6145 bytes, over its budget of 6144"*) ;;
    *) echo "fail: docs_lint does not refuse a README.md of 6145 bytes with its budget of 6144"; printf '%s\n' "$out" | grep budgets | sed 's/^/  | /'; fail=1 ;;
  esac
  d=$(lint_tree budget-at)
  filled 6144 > "$d/README.md"
  out=$(lint_out "$d")
  case $out in
    *"FAIL budgets"*) echo "fail: docs_lint refuses a README.md of 6144 bytes"; printf '%s\n' "$out" | grep budgets | sed 's/^/  | /'; fail=1 ;;
    *"ok   budgets: "*) ;;
    *) echo "fail: docs_lint prints no budgets line"; fail=1 ;;
  esac
  size=$(wc -c < README.md | tr -d ' ')
  if [ "$size" -gt 6144 ]; then
    echo "fail: README.md is $size bytes, over 6144"
    fail=1
  fi
  if ! grep -q '^```mermaid$' README.md; then
    echo "fail: README.md holds no diagram for the budget to leave room for"
    fail=1
  fi
}

# long_line BYTES: one line of exactly BYTES bytes of words.
long_line() {
  awk -v n="$1" 'BEGIN { s = ""; while (length(s) < n) s = s "word "; print substr(s, 1, n - 1) "x" }'
}

# group_paragraphs: tools/docs_lint.sh refuses a README.md paragraph past 600
# bytes (the lines of a run of non-blank lines joined by a space; a bullet,
# a heading, and a fenced line are each judged alone or not at all), and
# this repository's README.md passes.
group_paragraphs() {
  d=$(lint_tree para-over)
  { echo "# readme"; echo; long_line 601; } > "$d/README.md"
  out=$(lint_out "$d")
  case $out in
    *"FAIL paragraphs: README.md:3 is 601 bytes, over the 600 of a paragraph"*) ;;
    *) echo "fail: docs_lint does not refuse a README.md paragraph of 601 bytes"; printf '%s\n' "$out" | grep paragraphs | sed 's/^/  | /'; fail=1 ;;
  esac
  d=$(lint_tree para-wrapped)
  { echo "# readme"; echo; long_line 300; long_line 300; } > "$d/README.md"
  out=$(lint_out "$d")
  case $out in
    *"FAIL paragraphs: README.md:3 is 601 bytes"*) ;;
    *) echo "fail: docs_lint does not count the lines of a wrapped README.md paragraph together"; printf '%s\n' "$out" | grep paragraphs | sed 's/^/  | /'; fail=1 ;;
  esac
  d=$(lint_tree para-at)
  { echo "# readme"; echo; long_line 600; echo; long_line 590 | sed 's/^/- /'; long_line 50 | sed 's/^/- /'
    echo; echo '```'; long_line 700; echo '```'; } > "$d/README.md"
  out=$(lint_out "$d")
  case $out in
    *"FAIL paragraphs"*) echo "fail: docs_lint refuses a README.md paragraph of 600 bytes, bullets of 592 and 52, or a long fenced line"; printf '%s\n' "$out" | grep paragraphs | sed 's/^/  | /'; fail=1 ;;
    *"ok   paragraphs: "*) ;;
    *) echo "fail: docs_lint prints no paragraphs line"; fail=1 ;;
  esac
  out=$(lint_out "$PWD")
  case $out in
    *"ok   paragraphs: "*) ;;
    *) echo "fail: the paragraphs check does not pass on this repository's README.md"; printf '%s\n' "$out" | grep paragraphs | sed 's/^/  | /'; fail=1 ;;
  esac
}

# diagram [WORD...]: a mermaid block naming the planner, contributor,
# reviewer, and merger, then each WORD as a line of its own inside it.
diagram() {
  printf '%s\n' '```mermaid' 'flowchart TD' '  P["Planner: sprints"]' '  C["Contributor: tasks"]' \
    '  R["Reviewer: rounds"]' '  M["Merger: squash"]' '  P --> C' '  C --> R' '  R --> M'
  for w in "$@"; do printf '  %s\n' "$w"; done
  echo '```'
}

# mermaid_out NAME: the docs_lint output on a tree whose README.md is the
# standard input.
mermaid_out() {
  d=$(lint_tree "mermaid-$1")
  cat > "$d/README.md"
  lint_out "$d"
}

# group_mermaid: tools/docs_lint.sh refuses a README.md that holds other than
# one mermaid block, a block that does not name the planner, contributor,
# reviewer, and merger, or a link in the block; this repository's README.md
# passes.
group_mermaid() {
  out=$({ echo "# readme"; echo; } | mermaid_out none)
  case $out in
    *"FAIL mermaid: README.md holds 0 mermaid blocks, not 1"*) ;;
    *) echo "fail: docs_lint does not refuse a README.md without a mermaid block"; printf '%s\n' "$out" | grep mermaid | sed 's/^/  | /'; fail=1 ;;
  esac
  out=$({ echo "# readme"; echo; diagram; echo; diagram; } | mermaid_out two)
  case $out in
    *"FAIL mermaid: README.md holds 2 mermaid blocks, not 1"*) ;;
    *) echo "fail: docs_lint does not refuse a README.md with two mermaid blocks"; printf '%s\n' "$out" | grep mermaid | sed 's/^/  | /'; fail=1 ;;
  esac
  for role in Planner Contributor Reviewer Merger; do
    out=$({ echo "# readme"; echo; diagram | grep -v "\"$role"; } | mermaid_out "no-$role")
    word=$(printf '%s' "$role" | tr 'A-Z' 'a-z')
    case $out in
      *"FAIL mermaid: the mermaid block of README.md does not name the $word"*) ;;
      *) echo "fail: docs_lint does not refuse a mermaid block without the $word"; printf '%s\n' "$out" | grep mermaid | sed 's/^/  | /'; fail=1 ;;
    esac
  done
  for link in 'click P href "docs/workflow.md"' 'P --> X["a [link](docs/workflow.md)"]' 'click C call go()'; do
    out=$({ echo "# readme"; echo; diagram "$link"; } | mermaid_out link)
    case $out in
      *"FAIL mermaid: the mermaid block of README.md holds a link"*) ;;
      *) echo "fail: docs_lint does not refuse a link in the mermaid block: $link"; printf '%s\n' "$out" | grep mermaid | sed 's/^/  | /'; fail=1 ;;
    esac
  done
  out=$({ echo "# readme"; echo; diagram; echo; echo 'See [the text](docs/workflow.md).'; } | mermaid_out outside)
  case $out in
    *"FAIL mermaid"*) echo "fail: docs_lint refuses a link outside the mermaid block"; printf '%s\n' "$out" | grep mermaid | sed 's/^/  | /'; fail=1 ;;
    *"ok   mermaid: "*) ;;
    *) echo "fail: docs_lint prints no mermaid line"; fail=1 ;;
  esac
  out=$(lint_out "$PWD")
  case $out in
    *"ok   mermaid: "*) ;;
    *) echo "fail: the mermaid check does not pass on this repository's README.md"; printf '%s\n' "$out" | grep mermaid | sed 's/^/  | /'; fail=1 ;;
  esac
}

# git_q ARGS: git as Claude, on a main branch.
git_q() {
  git -c user.name=Claude -c user.email=noreply@anthropic.com -c init.defaultBranch=main "$@"
}

# gate_repo NAME: a repository with a base commit on main and the branch
# chore/NAME checked out, changed into; nothing printed.
gate_repo() {
  cd "$work" || exit 2
  rm -rf "$1"
  git_q init -q "$1"
  cd "$1" || exit 2
  mkdir -p docs config tools
  printf '## build: compile\nbuild:\n\ttrue\n' > Makefile
  echo "# map" > docs/codebase-map.md
  echo "# rules" > CLAUDE.md
  echo "# readme" > README.md
  echo "# conventions" > docs/conventions.md
  echo "# examples" > docs/examples.md
  echo "# compatibility" > docs/compatibility.md
  echo "# architecture" > docs/architecture.md
  echo "# workflow" > docs/workflow.md
  echo "option.number true" > config/default.caratrc
  git_q add -A
  git_q commit -q -m "chore: base" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  git_q checkout -q -b "chore/$1"
}

# gate_commit: commit everything.
gate_commit() {
  git_q add -A
  git_q commit -q -m "chore: change" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
}

# gate_docs: the docs gate of tools/gates.sh against main, its status and
# output on standard output, the status on the last line.
gate_docs() {
  BASE=main sh "$here/gates.sh" docs 2>&1
  echo "status $?"
}

# expect_gate NAME STATUS PATTERN: the docs gate ends with STATUS and says PATTERN.
expect_gate() {
  out=$(gate_docs)
  case $out in
    *"status $2"*) ;;
    *) echo "fail: $1: the docs gate did not end with status $2"; printf '%s\n' "$out" | sed 's/^/  | /'; fail=1; return ;;
  esac
  printf '%s\n' "$out" | grep -q -E -- "$3" || { echo "fail: $1: the docs gate did not say /$3/"; printf '%s\n' "$out" | sed 's/^/  | /'; fail=1; }
}

# spec_delta: a delta spec of a change c, with one added scenario.
spec_delta() {
  mkdir -p openspec/changes/c/specs/a
  printf '## ADDED Requirements\n\n### Requirement: Ghosts\n\n#### Scenario: Lint refuses a ghost\n' > openspec/changes/c/specs/a/spec.md
}

# group_gates: the docs gate of tools/gates.sh asks for the document that
# holds the moved text in place of README.md: a default configuration
# change needs docs/compatibility.md or docs/examples.md, and a spec change
# needs docs/compatibility.md and docs/architecture.md, or a proposal line
# saying why one stays; nothing else asks for README.md.
group_gates() {
  gate_repo gates-config
  echo "option.tabstop 2" >> config/default.caratrc
  gate_commit
  expect_gate "a default configuration change without a document" 1 "neither docs/compatibility.md nor docs/examples.md"
  echo more >> README.md
  gate_commit
  expect_gate "a README.md change does not stand for the documents" 1 "neither docs/compatibility.md nor docs/examples.md"
  echo more >> docs/examples.md
  gate_commit
  expect_gate "a default configuration change with docs/examples.md" 0 "ok   docs"
  gate_repo gates-config2
  echo "option.tabstop 2" >> config/default.caratrc
  echo more >> docs/compatibility.md
  gate_commit
  expect_gate "a default configuration change with docs/compatibility.md" 0 "ok   docs"
  gate_repo gates-compat
  echo more >> docs/compatibility.md
  gate_commit
  expect_gate "a compatibility table change asks for no README.md" 0 "ok   docs"
  gate_repo gates-agent
  mkdir -p .claude/agents
  echo agent > .claude/agents/new.md
  echo more >> CLAUDE.md
  gate_commit
  expect_gate "an agent change with CLAUDE.md asks for no README.md" 0 "ok   docs"
  gate_repo gates-spec
  spec_delta
  echo "# Proposal" > openspec/changes/c/proposal.md
  echo more >> README.md
  gate_commit
  expect_gate "a spec change with README.md only: compatibility" 1 "a spec changed, but docs/compatibility.md did not"
  expect_gate "a spec change with README.md only: architecture" 1 "a spec changed, but docs/architecture.md did not"
  echo more >> docs/compatibility.md
  echo more >> docs/architecture.md
  gate_commit
  expect_gate "a spec change with both documents" 0 "ok   docs"
  gate_repo gates-spec2
  spec_delta
  printf '# Proposal\n\n- docs/compatibility.md: unchanged, no key changes\n- `docs/architecture.md`: unchanged, no layer changes\n' > openspec/changes/c/proposal.md
  gate_commit
  expect_gate "a spec change whose proposal says why each document stays" 0 "ok   docs"
  if sed -n '1,45p' "$here/gates.sh" | grep -q 'README'; then
    echo "fail: the header of tools/gates.sh still names README.md"
    fail=1
  fi
  cd "$here/.." || exit 2
}

# scope_repo NAME BRANCH: a repository holding a copy of tools/guard_lows_test.sh
# as its own tools/, with a base commit on main holding the archived tasks of
# security-guards (9.9), the branch BRANCH checked out, a commit of it adding
# the tasks of the change foo (3.1), and one commit each for the scopes t3-1
# and, when a third argument SCOPE is given, that scope; changed into.
scope_repo() {
  cd "$work" || exit 2
  rm -rf "$1"
  git_q init -q "$1"
  cd "$1" || exit 2
  mkdir -p tools openspec/changes/archive/2026-01-01-security-guards
  cp "$here/guard_lows_test.sh" tools/guard_lows_test.sh
  printf '# Tasks\n\n- [x] 9.9 A task [sprint 1] (test: sh t.sh)\n' > openspec/changes/archive/2026-01-01-security-guards/tasks.md
  git_q add -A
  git_q commit -q -m "chore: base" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  git_q checkout -q -b "$2"
  mkdir -p openspec/changes/foo
  printf '# Tasks\n\n- [x] 3.1 A task [sprint 1] (test: sh t.sh)\n' > openspec/changes/foo/tasks.md
  git_q add -A
  git_q commit -q -m "chore: add the change foo" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  for sc in t3-1 ${3:-}; do
    echo "$sc" >> note
    git_q add -A
    git_q commit -q -m "test($sc): a test" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  done
}

# expect_scopes NAME STATUS PATTERN: the commit-scopes group of the copy of
# tools/guard_lows_test.sh in the repository changed into ends with STATUS
# and prints PATTERN.
expect_scopes() {
  out=$(BASE=main sh tools/guard_lows_test.sh commit-scopes 2>&1)
  status=$?
  if [ "$status" != "$2" ] || ! printf '%s\n' "$out" | grep -q -E -- "$3"; then
    echo "fail: $1: commit-scopes ended with $status, wanted $2 and /$3/"
    printf '%s\n' "$out" | sed 's/^/  | /'
    fail=1
  fi
}

# group_commit_scopes: the commit-scopes group of tools/guard_lows_test.sh
# judges the task scopes of a branch against the tasks.md of each change the
# branch adds, read first, and else against the tasks.md of the branch's own
# change by name, open or archived, as the fallback; it no longer reads the
# archived tasks of security-guards; a detached head has no change, so
# nothing is judged.
group_commit_scopes() {
  scope_repo scopes-open chore/foo
  expect_scopes "a scope of the branch's own change passes" 0 '^ok   guard lows: commit-scopes$'
  scope_repo scopes-missing chore/foo t9-9
  expect_scopes "a scope the branch's change lacks fails, though security-guards has it" 1 '[|]  t9-9$'
  scope_repo scopes-archived chore/foo
  mkdir -p openspec/changes/archive/2026-02-02-foo
  git_q mv openspec/changes/foo/tasks.md openspec/changes/archive/2026-02-02-foo/tasks.md
  git_q commit -q -m "chore: archive the change foo" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  expect_scopes "an archived tasks.md of the change is read" 0 '^ok   guard lows: commit-scopes$'
  scope_repo scopes-detached chore/foo t9-9
  git_q checkout -q --detach
  expect_scopes "a detached head judges nothing" 0 '^ok   guard lows: commit-scopes$'
  scope_repo scopes-feature feature/foo
  expect_scopes "the type of the branch is not part of the change name" 0 '^ok   guard lows: commit-scopes$'
  scope_repo scopes-named chore/foo
  git_q branch -f main HEAD~1
  expect_scopes "a change opened on main is read by the branch's name" 0 '^ok   guard lows: commit-scopes$'
  scope_repo scopes-added chore/triage-bar
  git_q rm -q -r openspec/changes/foo
  git_q commit -q -m "chore: drop the change foo" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  mkdir -p openspec/changes/archive/2026-02-02-bar
  printf '# Tasks\n\n- [x] 3.1 A task [sprint 1] (test: sh t.sh)\n- [x] 7.7 A task [sprint 1] (test: sh u.sh)\n' > openspec/changes/archive/2026-02-02-bar/tasks.md
  echo t7-7 >> note
  git_q add -A
  git_q commit -q -m "test(t7-7): a test" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  expect_scopes "the change the branch adds holds its task numbers" 0 '^ok   guard lows: commit-scopes$'
  scope_repo scopes-added-lacks chore/triage-bar t7-7
  git_q rm -q -r openspec/changes/foo
  git_q commit -q -m "chore: drop the change foo" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  mkdir -p openspec/changes/archive/2026-02-02-bar
  printf '# Tasks\n\n- [x] 7.7 A task [sprint 1] (test: sh u.sh)\n' > openspec/changes/archive/2026-02-02-bar/tasks.md
  git_q add -A
  git_q commit -q -m "chore: add the change bar" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  expect_scopes "a scope the added change lacks fails" 1 '[|]  t3-1$'
  cd "$here/.." || exit 2
}

# entry FILE TITLE: the backlog entry titled TITLE in FILE, from its heading
# (## or ###) to the next heading; empty when the file or the entry is missing.
# A sprint file holds a moved entry in its task's Entry, each line indented
# by two spaces, which are dropped.
entry() {
  awk -v t="$2" '
    { l = $0; sub(/^  /, "", l) }
    l ~ /^##+ / { on = (l == "## " t || l == "### " t) }
    on { print l }' "$1" 2> /dev/null
}

# The folder sweeps that moved the README's backlog file (sweep six) and
# docs/conventions.md's (sweep seven) whole into their sprint files, and the
# last sweep that moved docs/compatibility.md's (sweep eight).
SWEEP_SIX=openspec/changes/backlog-sweep-six/plan.md
SWEEP_SEVEN=openspec/changes/backlog-sweep-seven/plan.md
SWEEP_EIGHT=openspec/changes/backlog-sweep-eight/plan.md

# has_entry FILE TITLE: the entry is in FILE.
has_entry() {
  if [ -z "$(entry "$1" "$2")" ]; then
    echo "fail: $1 holds no entry titled: $2"
    fail=1
  fi
}

# no_entry FILE TITLE: the entry is not in FILE; a missing FILE holds none.
no_entry() {
  if [ -n "$(entry "$1" "$2")" ]; then
    echo "fail: $1 still holds the entry titled: $2"
    fail=1
  fi
}

# the entries the rewrite made obsolete, the text each corrected being gone
# from the README; the entries that move with their text to the document
# that holds it now
closed_titles() {
  cat << 'TITLES'
The README says the merger runs the metric line before its work
check-isolation's open quality advisories
The scout step's README line says the area plan's figures are apart
README wording of the miss rule differs from the agent file
README summary still says fuzzy file finder
The README names a PRUNE_COUNT all value that does not exist (sprint-24 sweep quality)
TITLES
}

# group_backlog_closed: the entries of docs/backlog/README.md.md that the
# rewrite made obsolete are closed: in no backlog file, as none of them moved.
group_backlog_closed() {
  closed_titles | while IFS= read -r title; do
    for f in docs/backlog/README.md.md docs/backlog/docs/*.md.md; do
      no_entry "$f" "$title"
    done
  done > "$work/closed"
  if [ -s "$work/closed" ]; then
    cat "$work/closed"
    fail=1
  fi
}

# moved_entry FILE DOC TITLE: the entry is in FILE with its text, its
# location line naming DOC, and it is gone from the README's backlog file.
moved_entry() {
  has_entry "$1" "$3"
  no_entry docs/backlog/README.md.md "$3"
  entry "$1" "$3" | grep -E '^- (Where|Location):' | head -1 > "$work/loc"
  if ! grep -q -F -e "$2" "$work/loc"; then
    echo "fail: the location line of the entry in $1 does not name $2: $3"
    fail=1
  fi
}

# group_backlog_moved: the other entries of docs/backlog/README.md.md moved
# with their text to the backlog file of the document that holds the text now;
# the one whose text the README still holds stayed. The folder sweeps then
# moved docs/conventions.md's backlog file into sweep seven and the README's
# into sweep six, whole, and sweep eight moved docs/compatibility.md's, so the
# entries are read there.
group_backlog_moved() {
  comp=$SWEEP_EIGHT
  moved_entry $SWEEP_SEVEN docs/conventions.md "The README's commands table omits six make targets"
  moved_entry $SWEEP_SEVEN docs/conventions.md "The README omits gt and node (sprint-18 sweep quality)"
  moved_entry $comp docs/compatibility.md "Completion docs advisories"
  moved_entry $comp docs/compatibility.md "The README's parameter-info sentence splits a paragraph"
  moved_entry $comp docs/compatibility.md "Quality advisory: README says finder boxes share an edge under every border (README.md:58)"
  has_entry $SWEEP_SIX "Spinel's MIT notice does not travel with the vendored generated header"
  # the moved entries carry their whole text: the merged entry and the facts
  grep -q -F -e "the commands table omits make pack, clean, spinel-rev, and help" $SWEEP_SEVEN 2> /dev/null || {
    echo "fail: $SWEEP_SEVEN lost the merged entry of the commands table"
    fail=1
  }
  grep -q -F -e "From docs/backlog/docs/conventions.md.md (" $SWEEP_SEVEN 2> /dev/null || {
    echo "fail: $SWEEP_SEVEN does not hold docs/conventions.md's backlog file"
    fail=1
  }
  for f in docs/backlog/README.md.md docs/backlog/docs/conventions.md.md docs/backlog/docs/compatibility.md.md; do
    if [ -e "$f" ]; then
      echo "fail: $f is still there, though a sweep moved it whole"
      fail=1
    fi
  done
}

# group_review_docs_lint: the make docs-lint row of docs/conventions.md and
# the budget paragraph of docs/workflow.md name the README checks of
# tools/docs_lint.sh: the byte budget, the paragraph limit, and the one
# linkless mermaid block naming the four roles (review round 1).
group_review_docs_lint() {
  has_in docs/conventions.md '### Make targets' << 'PHRASES'
`README.md` 6 KiB
no paragraph past 600 bytes
one linkless mermaid block naming the planner, contributor, reviewer, and merger
PHRASES
  has_in docs/workflow.md '## Gates and the document budget' << 'PHRASES'
`README.md` within 6 KiB
no paragraph past 600 bytes
one linkless mermaid block naming the planner, contributor, reviewer, and merger
PHRASES
  # the numbers the documents state are the ones the lint holds
  grep -q -E '^README.md 6144$' tools/docs_lint.sh || {
    echo "fail: tools/docs_lint.sh does not budget README.md at 6144 bytes, the 6 KiB the documents name"
    fail=1
  }
  grep -q -E '^README_PARAGRAPH=600$' tools/docs_lint.sh || {
    echo "fail: tools/docs_lint.sh does not limit a README.md paragraph to 600 bytes"
    fail=1
  }
}

# group_review_scopes: a branch named for no change still has its scopes
# judged against the change it adds; a detached head judges nothing (review
# round 1; a branch that adds no change is group_review_scopes_none).
group_review_scopes() {
  scope_repo scopes-renamed chore/foo-2
  expect_scopes "a branch named for no change is judged by the change it adds" 0 '^ok   guard lows: commit-scopes$'
  scope_repo scopes-renamed-detached chore/foo-2
  git_q checkout -q --detach
  expect_scopes "a detached head with no change still judges nothing" 0 '^ok   guard lows: commit-scopes$'
  cd "$here/.." || exit 2
}

# group_review_scopes_none: a branch whose commits name task scopes fails
# commit-scopes, naming them, when it adds no tasks.md, whether it adds no
# change at all or only renames a change opened on main into the archive
# (review round 8).
group_review_scopes_none() {
  scope_repo scopes-nochange chore/foo-2 t9-9
  git_q rm -q -r openspec/changes/foo
  git_q commit -q -m "chore: drop the change foo" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  expect_scopes "a branch that adds no change fails with its scopes named" 1 't3-1 t9-9$'
  scope_repo scopes-rename chore/foo
  git_q checkout -q main
  git_q merge -q --ff-only chore/foo
  git_q checkout -q -b chore/bar
  echo t9-9 >> note
  git_q add -A
  git_q commit -q -m "test(t9-9): a test" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  mkdir -p openspec/changes/archive/2026-02-02-foo
  git_q mv openspec/changes/foo/tasks.md openspec/changes/archive/2026-02-02-foo/tasks.md
  git_q commit -q -m "chore: archive the change foo" -m "Co-Authored-By: Claude <noreply@anthropic.com>"
  expect_scopes "a branch that renames a change into the archive is judged by it" 1 '[|]  t9-9$'
  cd "$here/.." || exit 2
}

# group_review_scopes_space: a checkout whose path holds a space is read
# whole, so a branch whose scopes name tasks of its change passes
# commit-scopes (review round 8).
group_review_scopes_space() {
  scope_repo "scopes spaced dir" chore/foo
  expect_scopes "a space in the repository path splits no tasks.md path" 0 '^ok   guard lows: commit-scopes$'
  cd "$here/.." || exit 2
}

# group_review_backlog: the one entry left in docs/backlog/README.md.md, which
# sweep six moved whole, names no README line number, which the rewrite made
# stale, and its location names the credit line of README.md (review round 1).
group_review_backlog() {
  has_entry $SWEEP_SIX "Spinel's MIT notice does not travel with the vendored generated header"
  if entry $SWEEP_SIX "Spinel's MIT notice does not travel with the vendored generated header" | grep -q -E 'README[.]md:[0-9]+'; then
    echo "fail: the credit line entry still names a line of README.md"
    fail=1
  fi
  entry $SWEEP_SIX "Spinel's MIT notice does not travel with the vendored generated header" |
    grep -q -F -e '- Location: README.md, the credit line, and tools/spinel/spinel_rt_responds_generated.h.' || {
    echo "fail: the location of the credit line entry does not name the credit line of README.md"
    fail=1
  }
  if ! grep -q -F -e 'MIT License' README.md; then
    echo "fail: README.md holds no credit line for the entry to name"
    fail=1
  fi
}

# group_review_plugins: docs/plugins.md sends the reader to the section of
# docs/compatibility.md that holds the icon fonts, never to the README, which
# holds no font text (review round 1).
group_review_plugins() {
  if grep -q -F -e 'see the README for the fonts' docs/plugins.md; then
    echo "fail: docs/plugins.md still sends the reader to the README for the fonts"
    fail=1
  fi
  grep -q -F -e 'see docs/compatibility.md, Icons and Nerd Fonts, for the fonts' docs/plugins.md || {
    echo "fail: docs/plugins.md does not point to docs/compatibility.md, Icons and Nerd Fonts, for the fonts"
    fail=1
  }
  grep -q -F -e '### Icons and Nerd Fonts' docs/compatibility.md || {
    echo "fail: docs/compatibility.md holds no Icons and Nerd Fonts section"
    fail=1
  }
}

groups=${*:-targets workflow-docs config-docs ex-docs view-docs key-docs summary-docs readme budget paragraphs mermaid gates commit-scopes backlog-closed backlog-moved review-docs-lint review-scopes review-scopes-none review-scopes-space review-backlog review-plugins}
for g in $groups; do
  case $g in
    targets) group_targets ;;
    workflow-docs) group_workflow_docs ;;
    config-docs) group_config_docs ;;
    ex-docs) group_ex_docs ;;
    view-docs) group_view_docs ;;
    key-docs) group_key_docs ;;
    summary-docs) group_summary_docs ;;
    readme) group_readme ;;
    budget) group_budget ;;
    paragraphs) group_paragraphs ;;
    mermaid) group_mermaid ;;
    gates) group_gates ;;
    commit-scopes) group_commit_scopes ;;
    backlog-closed) group_backlog_closed ;;
    backlog-moved) group_backlog_moved ;;
    review-docs-lint) group_review_docs_lint ;;
    review-scopes) group_review_scopes ;;
    review-scopes-none) group_review_scopes_none ;;
    review-scopes-space) group_review_scopes_space ;;
    review-backlog) group_review_backlog ;;
    review-plugins) group_review_plugins ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   readme rewrite: $groups"; fi
exit "$fail"
