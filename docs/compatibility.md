# Neovim compatibility

Every Neovim command Carat implements has a row here and a table-driven test. The test column names the `test/*.rb` program whose table or assertions cover the row. Commands from later roadmap items are not listed until they land; pressing a key bound to one of them shows a "Not implemented" message. The commands plugins add are Carat's own, not Neovim's, and are listed in `docs/actions.md` and `docs/plugins.md`; the file explorer's and the file finder's are in the File explorer and File finder sections below. A scratch window a plugin opens behaves as a `nofile` buffer in a `winfixwidth` window with `nonumber`: `:w` reports `E382`, `:wa` skips it, and `:q` closes it; `:q` in the last window that shows a file, when the only other windows of its tab page are plugin windows, closes that tab page, or ends the editor on the last one, as Neovim's tree plugins arrange, unless the buffer-tab rule of the `:q` row closes the buffer's tab.

## What Carat implements today

Today it is an editor with split windows, tab pages, a plugin host, a file tree, and a file finder: normal, insert, operator-pending, command-line, and the charwise, linewise, and blockwise visual modes (`v V <C-v>`, `o O gv`, every motion and text object, and `d x y c s > < J gJ p P r ~ u U X D C S R Y I A gc` on the selection); counts, the `"x` register prefix, and Neovim's `[count] operator [count] motion` grammar; the motions `h l 0 ^ $ f F t T ; , j k G gg + - _ w W b B e E ge gE ( ) { } H M L`; search with `/ ? n N * # g* g#`, also under an operator and in the visual modes; substitute with `:s`, `:&`, `&`, `g&`, and the ranges `% . $ N '<,'>` with offsets `+N` and `-N`, `;`, `/pat/` and `?pat?` (the marks `'a` to `'z` answer `E20: Mark not set`); the global commands `:g`, `:g!`, and `:v`, and the line commands `:d`, `:m`, `:co`, `:t`, `:j`, `:>`, `:<`, `:normal`, and `:p`; the text objects `iw aw iW aW is as ip ap` and the bracket and quote objects; the operators `d c y > < g~ gu gU` with `dd cc yy >> << g~~ guu gUU` and `x s S C D Y J p P r ~`; Neovim's commenting with `gc{motion}`, `gcc`, visual `gc`, and the `gc` text object (`dgc`), by the marker of the filetype (`#` for Ruby and for any filetype without its own row); undo and redo with branches (`u`, `<C-r>`, `U`, `g-`, `g+`, `:undo`, `:redo`, `:undolist`, `:earlier`, `:later`) and the dot command `.`; the unnamed, named, numbered, small delete, black hole, and read-only registers with `:registers`; insert-mode editing; the window commands `<C-w>s v h j k l w W p c o = q`, also with Ctrl held on `s v h j k l w p o q`, which wait for their second key however long it takes; `gt` and `gT` over the buffer tabs of the top row (`option.gt tabpages` gives them Vim's tab pages back), whose tab `:q` on the last window closes while another buffer tab is left and `:bd` closes keeping every window, the empty startup buffer leaving the row once a file opens in another window or tab page, from the explorer moving the file window's buffer tab, which stays the selected one while the explorer has focus, as `:bn` and `:bp` do, while in a reading view they switch that window, which is no side window, and the explorer's `t` opens a buffer tab there, `<C-PageDown>`, `<C-PageUp>`, and `g<Tab>` over the tab pages, and `[b ]b [B ]B` over the buffers; scrolling with `<C-f> <C-b> <PageDown> <PageUp> <C-d> <C-u> <C-e> <C-y> zt zz zb` and the `scroll` option; manual folds per window with `zf zo zc za zd zE zR zM` and the fold motions `zj zk [z ]z`, nested as Neovim nests them, a closed fold drawn as one dim row in the `Folded` group, passed by `j` and `k` as one line, and taken whole by a linewise operator such as `dd`, opened by insert and replace mode, and dropped with a closed window; and the ex commands `:w :q :wq :x :wa :qa :wqa :xa :e :sp :vs :new :vnew :close :only`, the buffer list commands `:ls :buffers :files :bnext :bprevious :bNext :bfirst :brewind :blast :buffer N :bdelete`, and `:tabnew :tabedit :tabclose :tabonly :tabnext :tabprevious :tabfirst :tablast`, with a tab page number for `:tabclose :tabonly :tabnext :tabprevious`. Ruby files are highlighted in color, and `:syntax on`, `:syntax off`, `:set filetype=`, and `:set syntax=` switch it. `:e` refuses a directory, a FIFO, a device, a symbolic link whose target is missing, or a file over 64 MiB with Vim's message and keeps the current buffer. A file that is not valid UTF-8 opens with its bytes kept and written back as they were, `[ILLEGAL BYTE in line N]` naming its first such line and each illegal byte drawn as one U+FFFD cell; a zero-width, directional, or separator code point in a line, such as U+200B or U+202E, is drawn as a marker like `<202e>`, so it can neither hide text nor reorder the row. Compiled plugins add actions, ex commands, side windows, floating windows, and tokenizers through the API in `docs/plugins.md`; Escape in normal mode closes the topmost floating window, and `:q` or `<C-w>c` in a focused one closes it; the built-in `explorer` plugin, the file tree of the File explorer section, and the built-in `ruby` plugin, the Ruby tokenizer, the built-in `git` plugin, whose panel (`<leader>gs` or `:Git`) lists the changed files of the working tree with their staged and unstaged letters, from the repository root even when Carat runs in a subdirectory of it, stages (`s`) and unstages (`u`) the file under the cursor, pushes (`<leader>gp`, `:GitPush`) and pulls (`<leader>gl`, `:GitPull`) the branch as jobs that `<leader>gx` cancels, shows the current file's diff against HEAD in a scratch buffer beside it (`<leader>gd`, `:GitDiff`) and the blame of the cursor's line in a float (`<leader>gb`, `:GitBlame`), read from git as tasks that leave the keys and the frames running, and the built-in `git_signs` plugin, which shows the git branch with its ahead and behind counts in the status bar (`± main ↑1 ↓2`) and a sign on each line added, changed, or deleted since HEAD (`┃`, `┇`, `▁`), a window focus with HEAD unchanged running no git and a git command past its deadline running none until HEAD moves, when Carat runs in a directory under a root of `language.trusted_roots` (elsewhere it runs no git, since a cloned repository's configuration can name a command, and even there git runs with lazy fetching, the `ext::` transport, and the fsmonitor hook off), are built on it. This file lists every Neovim command it implements with its test, and `docs/backlog/` the known items left for later changes.

## Command grammar

| Keys | Behavior | Test |
| --- | --- | --- |
| `[count]` | `1` to `9` start a count and `0` to `9` extend it; counts before and after an operator multiply | `editor_grammar`, `domain_grammar` |
| `"x` | Select register `"`, `a` to `z`, `A` to `Z`, `0` to `9`, `-`, `_`, `.`, `:`, `%`, or `/` for the command; another name drops the prefix | `editor_grammar`, `editor_registers` |
| operator twice | `dd`, `cc`, `yy`, `>>`, `<<` act linewise over count lines | `editor_grammar`, `editor_operators` |
| `<Esc>` in operator-pending mode | Cancel the pending operator, count, and register | `editor_grammar` |
| unbound key | Drop the pending count and register | `editor_grammar` |
| pending keys | The keys typed so far show at the right of the message row in `MsgDim`, as `showcmd` | `editor_grammar`, `adapters_frame_presenter` |
| prefix wait | Keys that only begin a command (`g`, `z`, `<C-w>`, `<leader>`) wait for the next key with no time limit, as Neovim's built-in commands do; a key that is bound and begins a longer binding, a prefix in insert or command-line mode, and a prefix that only configured bindings (the user's or a project's keymap lines) begin, are resolved after `timeoutlen`, the last unless the key hints open first | `editor_normal`, `editor_windows`, `editor_explorer`, `smoke_editor` |

Differences from Neovim: a different operator after a pending one cancels silently instead of beeping; the `o_v`, `o_V`, and `o_CTRL-V` prefixes are not implemented; counts before `i a I A o O` are ignored.

## Normal mode

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `[count]h`, `<Left>` | `cursor.left` | Count columns left, not past column 0 | `editor_normal`, `editor_motions` |
| `[count]l`, `<Right>` | `cursor.right` | Count columns right, not past the last character | `editor_normal`, `editor_motions` |
| `[count]k`, `<Up>` | `cursor.up` | Count rows up, keeping the wanted column | `editor_normal`, `editor_motions` |
| `[count]j`, `<Down>` | `cursor.down` | Count rows down, keeping the wanted column | `editor_normal`, `editor_motions` |
| `0` | `cursor.line_start` | Column 0 | `editor_normal`, `editor_grammar` |
| `^` | `cursor.first_nonblank` | First character that is not a space or a tab | `editor_normal` |
| `[count]$` | `cursor.line_end` | Last character, count minus one lines down; vertical motions then stick to line ends | `editor_normal`, `editor_motions` |
| `[count]gg` | `cursor.buffer_start` | Line count, or the first line, keeping the wanted column | `editor_normal`, `editor_motions` |
| `[count]G` | `cursor.buffer_end` | Line count, or the last line, keeping the wanted column | `editor_normal`, `editor_motions` |
| `[count]f{char}` | `motion.find_forward` | To the count-th occurrence of char to the right | `editor_motions` |
| `[count]F{char}` | `motion.find_backward` | To the count-th occurrence of char to the left | `editor_motions` |
| `[count]t{char}` | `motion.till_forward` | Before the count-th occurrence of char to the right | `editor_motions` |
| `[count]T{char}` | `motion.till_backward` | After the count-th occurrence of char to the left | `editor_motions` |
| `[count];` | `motion.repeat_find` | Repeat the last `f F t T`; after `t T` skip an adjacent match | `editor_motions` |
| `[count],` | `motion.repeat_find_reverse` | Repeat it in the opposite direction | `editor_motions` |
| `[count]+` | `motion.line_down` | Count lines down, on the first non-blank | `editor_motions` |
| `[count]-` | `motion.line_up` | Count lines up, on the first non-blank | `editor_motions` |
| `[count]_` | `motion.line` | Count minus one lines down, on the first non-blank | `editor_motions` |
| `[count]w` | `motion.word_forward` | Count words forward | `editor_motions` |
| `[count]W` | `motion.big_word_forward` | Count WORDs forward | `editor_motions` |
| `[count]b` | `motion.word_backward` | Count words backward | `editor_motions` |
| `[count]B` | `motion.big_word_backward` | Count WORDs backward | `editor_motions` |
| `[count]e` | `motion.word_end` | Forward to the end of word count | `editor_motions` |
| `[count]E` | `motion.big_word_end` | Forward to the end of WORD count | `editor_motions` |
| `[count]ge` | `motion.word_end_backward` | Backward to the end of word count | `editor_motions` |
| `[count]gE` | `motion.big_word_end_backward` | Backward to the end of WORD count | `editor_motions` |
| `[count])` | `motion.sentence_forward` | Count sentences forward | `editor_motions` |
| `[count](` | `motion.sentence_backward` | Count sentences backward | `editor_motions` |
| `[count]}` | `motion.paragraph_forward` | Count paragraphs forward | `editor_motions` |
| `[count]{` | `motion.paragraph_backward` | Count paragraphs backward | `editor_motions` |
| `[count]H` | `motion.screen_top` | Line count from the top of the window, honoring scrolloff | `editor_motions` |
| `M` | `motion.screen_middle` | Middle line of the window | `editor_motions` |
| `[count]L` | `motion.screen_bottom` | Line count from the bottom of the window, honoring scrolloff | `editor_motions` |
| `%`, `[count]%` | `motion.match_pair` | The bracket matching the first `(`, `[`, `{`, `)`, `]`, or `}` at or after the cursor on its line, nested pairs of its kind counted across lines, inclusive; with a count the line at count percent of the buffer, rounded up, keeping the wanted column; a jump | `editor_motions`, `editor_jumps` |
| `i` | `mode.insert` | Insert before the cursor | `editor_normal` |
| `a` | `mode.insert_after` | Insert after the cursor | `editor_normal` |
| `I` | `mode.insert_line_start` | Insert at the first non-blank character | `editor_normal` |
| `A` | `mode.insert_line_end` | Insert after the last character | `editor_normal` |
| `o` | `mode.insert_open_below` | Open a line below, with autoindent; on a closed fold below its last line | `editor_normal`, `editor_insert`, `editor_folds` |
| `O` | `mode.insert_open_above` | Open a line above, with autoindent; on a closed fold above its first line | `editor_normal`, `editor_folds` |
| `:` | `mode.cmdline` | Enter command-line mode | `editor_cmdline` |
| `<C-c>` | `message.quit_hint` | Show how to quit with unsaved changes | `editor_normal` |
| `[count]<leader>ws`, `[count]<leader>wv`, `[count]<leader>wh`, `wj`, `wk`, `wl`, `[count]<leader>wc`, `<leader>wo` | `window.*` | Carat's window group: as `<C-w>` with the same last key | `editor_leader`, `domain_keymap` |
| `<leader>qq`, `<leader>qw` | `quit.all`, `quit.write_all` | Carat's quit group: `:qa`, and `:wqa` | `editor_leader`, `editor_cmdline`, `smoke_editor` |
| `<leader>fs`, `<C-s>` | `file.save` | Carat's file group and save key: `:w`, Ctrl-S also in insert mode, staying in it | `editor_leader`, `smoke_editor` |
| `K` | `docs.hover` | The language server's hover documentation under the cursor in a bordered float, its markdown as plain rows; `K` again enters it, `Esc` or a cursor move closes it; with no server Neovim runs `keywordprg` instead, Carat says `No hover provider for this buffer` | `adapters_hover` |
| `gd` | `definition.jump` | The language server's definition under the cursor, asked without waiting: one target opens in the window with the cursor on it and the position left in the jump list, several open a pick list (Enter goes, Esc closes), a target outside the project opens as a read-only buffer with its own tab, which no write takes (`E45`, no bang overriding it), or shows the file's listed buffer; under `option.jumptab replace`, as shipped, a target with no tab takes the tab of the buffer left, at its position, and that buffer goes unlisted, where Neovim keeps every opened file listed (Vim's behavior is `option.jumptab keep`), since the user wants a jump not to fill the tab row; with no server Neovim searches for a local declaration instead, Carat says `method textDocument/definition is not supported by any of the servers registered for the current buffer`, and an empty answer `No locations found` | `adapters_definitions` |
| `<leader>dd` | `definition.peek` | The definition's source in a bordered float at the cursor, 12 rows from the target line, the cursor staying put; `Esc` or a cursor move closes it (Carat's own key) | `adapters_definitions` |
| `<C-o>` | `jump.older` | The older position of the window's jump list, by the count, across buffers; each window keeps its own list of at most 100 entries, one per line, a new window (a split, `:new`, a tab page) copying its parent's, and `gd`, every buffer switch (`:e`, `:b`, `:bn`, `:bp`, `:bN`, `:bfirst`, `:blast`, `<C-^>`, the buffer keys, the finder, the explorer), and the jump motions (`G`, `gg`, `%`, `(`, `)`, `{`, `}`, `H`, `M`, `L`, `zj`, `zk`, `[z`, `]z`, `/`, `?`, `n`, `N`, `*`, `#`, `g*`, `g#`, a range alone such as `:N`) add the position left when they move, also in the visual modes and under an operator, as in Neovim; under `option.jumptab replace` a file buffer with no tab takes the tab of the buffer left, as after `gd` | `adapters_definitions`, `editor_jumps`, `domain_jump_list` |
| `<C-i>`, `<Tab>` | `jump.newer` | The newer position of the window's jump list, by the count, with the tab rule of `<C-o>` | `adapters_definitions`, `editor_jumps` |
| `option.jumptab` | none | What a jump (`gd`, a pick-list choice, `<C-o>`, `<C-i>`) does with the tab of the buffer it leaves when the target has none: `replace` (shipped) gives the target that tab and unlists the buffer left, unless it is modified or another window shows it, and a scratch buffer neither takes nor gives one; `keep` (without a configuration) keeps it, as Neovim does; a target with a tab is only selected; `file:line: unknown jumptab mode WORD` for another word, read from `option.*` lines only | `adapters_definitions`, `domain_options_config` |
| `<leader>dp` | `docs.pin` | Carat's docs group: the documentation float pinned into a split | `adapters_hover` |
| `<leader>bb`, `[count]<leader>bn`, `[count]<leader>bp`, `[count]<leader>bd` | `buffer.*` | Carat's buffer group: `:ls`, `:bn`, `:bp`, `:bd` or `:bd N` | `editor_leader` |
| `[count]]b`, `[count][b`, `[B`, `]B` | `buffer.next`, `buffer.previous`, `buffer.first`, `buffer.last` | vim-unimpaired's buffer keys: `:bn`, `:bp`, `:bfirst`, `:blast`, the same with any number of tab pages and under either `option.gt` | `editor_tabs`, `domain_keymap` |
| `[count]<C-^>`, `<C-6>` | `buffer.alternate` | The window's alternate buffer, the one it showed before the current one, as `:b N` shows it, or with a count buffer count; every buffer switch sets it, a split and a new tab page copy it; `E23: No alternate file` without one, `E37` for a modified buffer when `option.hidden` is off | `editor_jumps`, `domain_keys` |

Differences from Neovim: `startofline` is off, so `gg G H M L` keep the wanted column; keyword characters are ASCII letters, digits, underscore, and every code point from U+00C0 upward until `iskeyword` exists; sentence ends are `. ! ?` with optional `) ] " '` before a blank or the line end, and paragraph boundaries are empty lines only (no nroff macros, no form feeds); `H` and `L` take `scrolloff` into account when moving the cursor and ignore it under an operator, as Neovim does; `%` matches brackets only, without `matchpairs`, the C comment and `#if` items, or Vim's skipping of brackets inside quotes; the bracket under the cursor and its partner are drawn in `MatchParen` as Neovim's matchparen plugin does, in the current window in the modes of the grammar (not insert), only when the partner is in a row the window shows and the window holds no closed fold (at most 200,000 code points are read a frame), pairing as `%` does and not as the plugin's syntax skipping does, covered by `adapters_frame_presenter`; `<C-^>` shows no file message, as `:b N` shows none here; the quit hint names `:q!` as Neovim does for the last window. A format code point in a line (U+200B to U+200F, U+202A to U+202E, U+2060 to U+206F, and U+FEFF) is drawn as `<xxxx>` six cells wide, as Neovim draws it, and so are U+061C, U+2028, and U+2029, which Neovim leaves raw (`adapters_frame_presenter`).

## Operators

The operand is a motion from the table above, a text object from the table below, or the operator key again for count lines.

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `d{motion}`, `[count]dd` | `operator.delete` | Delete into the register; charwise leaves the cursor at the start, linewise on the first non-blank | `editor_operators` |
| `c{motion}`, `[count]cc` | `operator.change` | Delete into the register and enter insert mode; `cw` on a non-blank acts as `ce`; `cc` keeps the indent with autoindent | `editor_operators` |
| `y{motion}`, `[count]yy` | `operator.yank` | Copy into the register; the cursor goes to the start of the range | `editor_operators` |
| `>{motion}`, `[count]>>` | `operator.indent` | Indent the lines by shiftwidth, leaving empty lines empty | `editor_operators` |
| `<{motion}`, `[count]<<` | `operator.dedent` | Dedent the lines by shiftwidth, never below column 0 | `editor_operators` |
| `g~{motion}`, `[count]g~~`, `g~g~` | `operator.swap_case` | Switch the case of every character of the range, writing no register; charwise leaves the cursor at the start, linewise where it was on the first line; a letter with no single-letter form stays | `editor_case_operators` |
| `gu{motion}`, `[count]guu`, `gugu` | `operator.lowercase` | Lower the case of every character of the range, the cursor as for `g~` | `editor_case_operators` |
| `gU{motion}`, `[count]gUU`, `gUgU` | `operator.uppercase` | Upper the case of every character of the range, the cursor as for `g~`; `ß` becomes `SS` as in Neovim | `editor_case_operators` |
| `gc{motion}`, `[count]gcc` | `operator.comment` | Toggle the comment of every line the operand touches: when every non-blank line is commented each is uncommented (the marker and one space after it removed, a line left blank becomes empty), otherwise each non-blank line gets the marker and one space at the smallest indent; blank lines are untouched; the marker is the filetype's (`#` for ruby, `#` for an unknown filetype); one undo step, repeated by `.`; the cursor goes to the first non-blank of the first line | `editor_comments` |
| `[count]x` | `operator.delete_char` | Delete count characters under and after the cursor, within the line | `editor_operators` |
| `[count]s` | `operator.substitute_char` | Delete count characters and enter insert mode | `editor_operators` |
| `[count]S` | `operator.substitute_line` | As `cc` | `editor_operators` |
| `[count]C` | `operator.change_to_end` | As `c$` | `editor_operators` |
| `[count]D` | `operator.delete_to_end` | As `d$` | `editor_operators` |
| `[count]Y` | `operator.yank_to_end` | As `y$`, Neovim's default mapping | `editor_operators` |
| `[count]J` | `operator.join` | Join count lines, at least two, with one space unless the line ends in a blank or the next starts with `)` or is empty | `editor_operators` |
| `[count]p` | `operator.put_after` | Put the register after the cursor count times | `editor_operators`, `editor_registers` |
| `[count]P` | `operator.put_before` | Put the register before the cursor count times | `editor_operators`, `editor_registers` |
| `[count]r{char}` | `operator.replace_char` | Replace count characters with char, the cursor on the last; nothing when fewer remain | `editor_operators`, `editor_repeat` |
| `[count]~` | `operator.toggle_case` | Switch the case of count characters, as many as remain, and move past them | `editor_operators`, `editor_repeat` |

Exclusive motions follow Vim's two adjustments: an operator range ending in column 0 of a later line ends at the end of the previous line inclusively, and becomes linewise when it started at or before the first non-blank; `w` under an operator stops at the end of the line when the last word moved over ends there (`editor_operators`).

Differences from Neovim: `gc` has no `commentstring` option yet, its markers are a fixed table by filetype with `#` for every other, and markers with a right part (`/* %s */`) are not supported; Differences from Neovim: the `=` and `gq` operators and `X` are not implemented in normal mode (visual mode has `u U X`); a letter changes by itself as Neovim's simple case mapping has it, with `ß` becoming `SS` under `gU` and `U` and `İ` becoming `i` when lowered, and a letter whose case form is several characters (a ligature) stays; `r<CR>` does not split the line and `r` with fewer characters left than its count does nothing silently where Neovim beeps; `tildeop` does not exist; `joinspaces` is off; `p` of an empty register shows `E353` as Vim does.

## Text objects

Usable after an operator, in operator-pending mode, and in the visual modes (see Visual mode).

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `[count]iw`, `[count]aw` | `textobject.inner_word`, `textobject.a_word` | The word, or the word with the blanks after it (before it at the line end); the count takes more runs or words | `editor_text_objects` |
| `[count]iW`, `[count]aW` | `textobject.inner_big_word`, `textobject.a_big_word` | The same over WORDs | `editor_text_objects` |
| `is`, `as` | `textobject.inner_sentence`, `textobject.a_sentence` | The sentence, without or with the blanks after it | `editor_text_objects` |
| `[count]ip`, `[count]ap` | `textobject.inner_paragraph`, `textobject.a_paragraph` | The paragraph's lines, without or with the empty lines after it | `editor_text_objects` |
| `[count]i( a( i) a) ib ab` | `textobject.inner_paren`, `textobject.a_paren` | Inside or including the count-th enclosing `()` | `editor_text_objects` |
| `[count]i[ a[ i] a]` | `textobject.inner_bracket`, `textobject.a_bracket` | Inside or including the count-th enclosing `[]` | `editor_text_objects` |
| `[count]i{ a{ i} a} iB aB` | `textobject.inner_brace`, `textobject.a_brace` | Inside or including the count-th enclosing `{}`; the inner form is linewise when the braces end their lines | `editor_text_objects` |
| `[count]i< a< i> a>` | `textobject.inner_angle`, `textobject.a_angle` | Inside or including the count-th enclosing `<>` | `editor_text_objects` |
| `i" a"`, `i' a'`, `` i` a` `` | `textobject.inner_double_quote`, `textobject.a_double_quote`, `textobject.inner_single_quote`, `textobject.a_single_quote`, `textobject.inner_backtick`, `textobject.a_backtick` | Inside or including the quoted string on the line, skipping backslash-escaped quotes | `editor_text_objects` |
| `gc` | `textobject.comment` | The adjacent commented lines around the cursor, linewise, a blank line ending the block; nothing when the cursor line is not commented; operator-pending mode only, as in Neovim | `editor_comments` |

Differences from Neovim: `is` and `as` take no count; quote objects pair quotes from the start of the line and `2i"` has no special meaning; tag objects `it at` wait for a tokenizer.

## Search

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `[count]/pattern<CR>` | `search.forward` | Open the `/` prompt, then the count-th match after the cursor; an empty pattern reuses the last one; `<Esc>` or `<BS>` on an empty prompt cancels | `editor_search`, `domain_search` |
| `[count]?pattern<CR>` | `search.backward` | The same backward, with the `?` prompt | `editor_search`, `domain_search` |
| `[count]n` | `search.next` | The last search again in its direction, its highlight shown again | `editor_search` |
| `[count]N` | `search.previous` | The last search in the other direction | `editor_search` |
| `[count]*`, `[count]#` | `search.word_forward`, `search.word_backward` | The keyword under or after the cursor as `\<word\>`, or the non-blank text there; becomes the last pattern and a history entry; ignores `smartcase` | `editor_search` |
| `[count]g*`, `[count]g#` | `search.partial_word_forward`, `search.partial_word_backward` | The same without `\<` and `\>` | `editor_search` |
| operator + search | any of the above | Exclusive charwise motion; a delete or change over it writes `"1`; `.` repeats it with the same pattern | `editor_search` |
| visual mode + search | any of the above | Moves the cursor end of the selection; `<Esc>` at the prompt returns to the visual mode | `editor_search` |
| wrap | | `search hit BOTTOM, continuing at TOP`, `search hit TOP, continuing at BOTTOM` | `editor_search`, `domain_search` |
| errors | | `E486: Pattern not found: pat`, `E35: No previous regular expression`, `E348: No string under cursor` | `editor_search` |
| `hlsearch`, `incsearch` | | Every match of the last pattern in the `Search` group until `:noh`, the match holding a window's cursor in `CurSearch`, bold; while typing, the cursor on the first match in `IncSearch`, back on `<Esc>` | `editor_search`, `adapters_frame_presenter` |
| `ignorecase`, `smartcase`, `\c`, `\C` | | Case ignored with `ignorecase` unless `smartcase` and an uppercase letter; `\c` ignores and `\C` matches case | `editor_search`, `domain_vim_pattern` |

Patterns (`domain_vim_pattern`) are Vim's magic patterns, translated for the regular expression engine Spinel bundles (`docs/spinel-notes.md`): literal text; `.`; the multis `*`, `\+`, `\=`, `\?`, `\{n,m}`, `\{n}`, `\{n,}`, `\{,m}`, `\{}`, and the lazy `\{-...}`; `^` at the start of a branch (a second `^` right after it is a literal) and `$` at its end; `[...]` with ranges, `^` negation, `[:alpha:]` and the other POSIX classes, and the escapes `\e \t \r \\ \] \^ \-`; `\(\)`, `\%(\)`, and `\|`; `\<` and `\>`; the classes `\s \S \d \D \w \W \a \A \l \L \u \U \x \X \h \H \o \O \k \K`; `\t \e \r`; `\c` and `\C`; and the modes `\v`, `\m`, `\M`, and `\V`. Malformed patterns give Vim's errors: `E54: Unmatched \(`, `E55: Unmatched \)`, `E61: Nested *`, `E62: Nested \+`, `E64: \+ follows nothing`, `E554: Syntax error in \{...}`, `E944: Reverse range in character class`, and `E33: No previous substitute regular expression` for `~` before any substitute. In a substitute's pattern `\(\)` captures for `\1` to `\9` (`E51: Too many \(` past nine); in a search's, a substitute's, and a `:g` or `:v` pattern `~` matches the previous replacement string. At the prompt a `/` or `?` inside a collection does not end the pattern, the collection read as the compiler reads it.

Differences from Neovim: back references `\1` to `\9`, look-around `\@`, `\z`, `\%` items other than `\%(`, the `\_` classes, `\n`, `\&`, and `\i \I \f \F \p \P` answer `Not implemented: \1 in a pattern`, and search offsets (`/foo/e`) answer `Not implemented: search offset e`; `\<` and `\>` are both a word boundary, so `\<` also matches at the end of a word before a non-keyword item; `smartcase` looks for an uppercase ASCII letter; a pattern of more than 2,000 states or 4,096 bytes is refused with `E363: pattern uses more memory than 'maxmempattern'`, and a search that would scan more than its budget (the line's length for each match tried plus the characters scanned times the pattern's size) stops with `E363: search stopped, pattern too costly here`, where Neovim has `'maxmempattern'` and `'redrawtime'`; a line that is not valid UTF-8 is matched with each illegal byte as U+FFFD; `'wrapscan'` is always on; there is no search count `[1/5]`; the wrap message is drawn as a plain message; under an operator the pattern is not echoed; `'history'` is 50.

### Searching

`/pattern<CR>` searches forward and `?pattern<CR>` backward, `n` and `N` repeat the last search in the same or the other direction, and `*`, `#`, `g*`, and `g#` search for the word under the cursor. Each takes a count, works after an operator (`d/foo<CR>`, `cn`) and in the visual modes, wraps around the buffer with Vim's "search hit BOTTOM, continuing at TOP", and the last pattern is in the `/` register. `<Up>` and `<Down>` at the `/` or `:` prompt recall earlier patterns or commands starting with what you typed.

- Patterns are Vim's magic patterns: `. * \+ \= \{n,m} ^ $ [a-z] \( \) \| \< \> \s \d \w \k \c \C \v \V` and the rest `docs/compatibility.md` lists, with `~` for the last substitute's replacement string; back references and look-around are not supported.
- `hlsearch` (on) highlights every match until `:noh`, the match under the cursor bold in a stronger color as Neovim's `CurSearch`, `incsearch` (on) moves to the first match while you type, and `ignorecase` with `smartcase` ignores case unless the pattern has a capital letter; set them with `option.hlsearch false` in a configuration file or `:set nohls`, `:set ic`, `:set scs?`. The bracket under the cursor and its partner, when the partner is in view, are painted in `MatchParen` (not in insert mode).
- A pattern can never hang Carat: one too large is refused with `E363`, and a search that would scan too long stops with a message.
- `:messages` keeps what the message row told you, an error of several lines whole; the pattern a search shows when it jumps (`n N * #`) is left out, the wrap message and a failed search are kept.

## Registers

| Keys | Behavior | Test |
| --- | --- | --- |
| `""` and no prefix | The unnamed register, written by every delete, change, and yank, read by `p` and `P` | `editor_registers`, `domain_registers` |
| `"a` to `"z` | A named register, written together with the unnamed one and read by `p` and `P` | `editor_registers`, `domain_registers` |
| `"A` to `"Z` | Append to the lowercase register: charwise text joins, a linewise part makes the result linewise | `editor_registers`, `domain_registers` |
| empty register | `E353: Nothing in register x` | `editor_operators`, `editor_registers` |
| `"0` | The last yank that named no register | `editor_registers`, `domain_registers` |
| `"1` to `"9` | Deletes and changes of whole lines, of more than one line, or with `( ) { }`, also when a register is named; each shifts `"1` to `"8` down and drops `"9` | `editor_registers`, `domain_registers` |
| `"-` | Deletes and changes within one line that named no register | `editor_registers`, `domain_registers` |
| `"_` | The black hole: a delete, change, or yank into it stores nothing, the unnamed register included; a put reports `E353` | `editor_registers`, `domain_registers` |
| `".` | The text typed in the last insert session; read-only | `editor_registers`, `domain_registers` |
| `":` | The last command line run; read-only | `editor_registers`, `domain_registers` |
| `"%` | The current file's name; read-only | `editor_registers`, `domain_registers` |
| `"/` | The last search pattern; read-only | `editor_registers`, `editor_search`, `domain_registers` |
| write to `. : % /` | Refused with `E354: Invalid register name: '.'`; the text is left alone | `editor_registers` |

Differences from Neovim: the registers are written as Neovim's `op_yank` and `op_delete` code does, which differs from its help text in that a big delete naming a register also writes `"1`; after an uppercase append the unnamed register holds only the new text, where Neovim's points to the whole register; a delete, change, or yank into a read-only register shows `E354`, which Neovim shows only for `:let @.`, where it beeps; a visual `p` stores the replaced text by the delete rules, as Neovim's `v_p` does; the `"#`, `"=`, `"*`, and `"+` registers and `:let @x` are not implemented; any other register name drops the prefix instead of beeping.

## Undo and repeat

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `[count]u` | `history.undo` | Undo count states along the current branch; the cursor goes to the first changed line, at its place before the change when the change started there | `editor_undo`, `domain_undo_tree` |
| `[count]<C-r>` | `history.redo` | Redo count states along the current branch | `editor_undo`, `domain_undo_tree` |
| `U` | `history.undo_line` | Put back the last changed line as it was before the latest run of changes on it, as a change `u` undoes and `U` reverses | `editor_undo`, `domain_undo_tree` |
| `[count]g-` | `history.older` | Go count states back in the order they were made, across branches | `editor_undo`, `domain_undo_tree` |
| `[count]g+` | `history.newer` | Go count states forward in the order they were made, across branches | `editor_undo`, `domain_undo_tree` |
| `[count].` | `history.repeat` | Repeat the last change: an operator with its motion or text object, `x s S C D J p P r ~`, an insert command with its text, or a visual operator over a region of the same size; a count replaces the change's count, and `"1` to `"8` step to the next register | `editor_repeat` |

Every change to a file buffer is one undo state: a normal-mode, visual-mode, or command-line command, an insert session from the command that entered insert mode to leaving it (a visual block insert included), and a plugin's edit request. The messages are Neovim's: `1 line less; before #3  0 seconds ago`, `1 more line`, `N fewer lines`, `N more lines`, `1 change`, `N changes`, `after #N`, `Already at oldest change`, and `Already at newest change`; undo and redo back to the state of the last write leave the buffer unmodified. `undolevels` (default 1000, at most 10000) limits the states a buffer keeps.

Differences from Neovim: times are always shown as seconds ago, also after 100 seconds, where Neovim shows the time of day, because the editor's clock is monotonic; `g-` at the oldest state and `g+` at the newest say `Already at oldest change` and `Already at newest change`; an `undolevels` of 0 keeps no state, where Neovim's Vi-compatible mode lets `u` undo itself, and a negative value is not accepted; buffers a plugin owns keep no undo history; `U` forgets its line when a change inserts or removes lines, and does nothing silently where Neovim beeps; a count before `i a I A o O` is ignored, so `.` after an insert puts its text in once; `.` repeats a plugin's action only when that action is a change the editor knows, which none is; persistent undo, `:undojoin`, `<C-g>u`, and `undoreload` are not implemented (`:e!` is always undoable).

## Visual mode

The selection runs from the anchor, where visual mode started, to the cursor, both included; it belongs to the window, and only the current window draws it, with the `Visual` highlight in reverse video and the cell under the cursor left plain. In visual mode the cursor may rest on the end of a line, where `l`, `$`, and a vertical motion to a shorter line put it, and a charwise selection ending there or on an empty line includes the line break. Counts and the `"x` register prefix work as in normal mode, every motion of the normal-mode table moves the cursor end in all three kinds, and the status bar's pill names the mode, the message row shows no visual indicator, and the pending keys end at `cols - 2`. Every row of the two tables below is covered by `editor_visual`, the selection ranges and the block's display columns by `domain_selection`, and the drawing by `adapters_frame_presenter`.

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `v`, `V`, `<C-v>` | `mode.visual`, `mode.visual_line`, `mode.visual_block` | Start charwise, linewise, or blockwise visual mode at the cursor; the same key again leaves, another switches the kind keeping the selection | `editor_visual` |
| `<Esc>`, `<C-c>` | `mode.normal` | Leave visual mode, moving the cursor off the end of the line | `editor_visual` |
| `o` | `visual.swap_ends` | Exchange the anchor and the cursor | `editor_visual` |
| `O` | `visual.swap_corner` | In a block, go to the other corner on the same row; otherwise as `o` | `editor_visual` |
| `gv` | `visual.reselect` | Select the window's last selection again, clamped to the buffer; in visual mode exchange it with the current one | `editor_visual` |
| `:` | `mode.cmdline` | Leave the visual mode and enter command-line mode with `'<,'>`, the lines of the selection | `editor_substitute` |
| `[count]iw aw iW aW is as ip ap` and the bracket and quote objects | `textobject.*` | On one character (one row for `ip ap`) select the object; on more, words, sentences, and paragraphs extend the cursor end and brackets and quotes select the smallest larger object | `editor_visual` |
| `["x]d`, `x`, `<Del>` | `operator.delete` | Delete the selection; the cursor goes to its start, the first non-blank for lines, the top-left for a block | `editor_visual` |
| `["x]y` | `operator.yank` | Yank the selection; the cursor goes to its start | `editor_visual` |
| `["x]c`, `s` | `operator.change` | Change the selection; lines keep the indent with autoindent; a block's text is repeated on every row that reaches it when insert mode is left | `editor_visual` |
| `[count]>`, `[count]<` | `operator.indent`, `operator.dedent` | Shift the lines count times by shiftwidth; in a block, insert or remove spaces at its left edge | `editor_visual` |
| `J`, `gJ` | `visual.join`, `visual.join_raw` | Join the selected lines, at least two, with or without the blank handling of `J` | `editor_visual` |
| `["x][count]p` | `visual.put` | Replace the selection with the register; the removed text goes to the unnamed register and to `"1` or `"-` as a delete | `editor_visual` |
| `["x][count]P` | `visual.put_keep` | Replace the selection with the register, leaving every register unchanged | `editor_visual` |
| `r{char}` | `visual.replace` | Replace every selected character, not the line breaks | `editor_visual` |
| `~`, `u`, `U` | `visual.toggle_case`, `visual.lowercase`, `visual.uppercase` | Toggle, lower, or upper the case of the selection | `editor_visual`, `editor_case_operators` |
| `g~`, `gu`, `gU` | `operator.swap_case`, `operator.lowercase`, `operator.uppercase` | As `~`, `u`, and `U`, on the selection at once; the dot command repeats them on as many characters or lines | `editor_case_operators` |
| `gc` | `operator.comment` | Toggle the comment of every line the selection touches, in every visual mode, a block included, by the rule of normal `gc`; the cursor goes to the first non-blank of the first line | `editor_comments` |
| `["x]X`, `["x]D` | `visual.delete_lines`, `visual.delete_to_end` | Delete the selected lines; in a block `X` deletes the block and `D` to the end of every row | `editor_visual` |
| `["x]Y` | `visual.yank_lines` | Yank the selected lines; in a block, the block | `editor_visual` |
| `["x]C`, `["x]S`, `["x]R` | `visual.change_to_end`, `visual.change_lines` | Change the selected lines; in a block `C` changes to the end of every row | `editor_visual` |
| `I`, `A` | `visual.insert`, `visual.append` | Insert before or append after the selection; in a block, on every row when insert mode is left, `I` skipping short rows and `A` padding them, after `$` at every row's end | `editor_visual` |
| `$` in a block | `cursor.line_end` | The block reaches the end of every row | `editor_visual`, `domain_selection` |

Blockwise registers: a block yank or delete stores a blockwise entry, and `p` and `P` in normal mode put it as a block from the display column after or at the cursor, padding short rows with spaces and adding rows past the end of the buffer (`editor_visual`, `editor_registers`, `domain_registers`).

Differences from Neovim: there are no `'<` and `'>` marks yet and no `:'<,'>` ranges, so `:` does nothing in visual mode; a count before `v V <C-v>` and on `J gJ r ~ u U I A` is ignored; `selection` is always `inclusive` and `virtualedit` does not exist; in a block a tab or a wide character the block's columns only partly cover is taken whole by the operators instead of being split into spaces, and `>` and `<` on a block insert and remove spaces, never tabs; the showcmd area shows the pending keys, not the size of the selection; a register prefix typed before `v` is not kept for the operator; on a larger selection a quote object selects the string around the selection's start when that is larger and otherwise leaves the selection alone; `p` with an empty register leaves visual mode with `E353`; `.` after a visual operator uses its count for the operator over a region of the original size; `gq`, `g?`, `=`, `!`, `<C-a>`, `<C-x>`, select mode, and the mouse are not implemented.

## Insert mode

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| printable | none | Insert the character at the cursor | `editor_insert` |
| `<Esc>` | `mode.normal` | Back to normal mode, one column left | `editor_insert` |
| `<CR>` | `insert.newline` | Split the line, copying the indent with autoindent | `editor_insert` |
| `<BS>` | `insert.backspace` | Delete before the cursor, joining lines at column 0 | `editor_insert` |
| `<Del>` | `insert.delete` | Delete under the cursor, joining lines at the end | `editor_insert` |
| `<Tab>` | `insert.tab` | Spaces to the next tabstop with expandtab, else a tab | `editor_insert` |
| `<Left>`, `<Right>`, `<Up>`, `<Down>` | `cursor.*` | Move, allowing the column after the last character | `editor_insert` |
| `<C-n>` | `completion.keyword_next` | With no popup showing: keyword completion of the word before the cursor from the listed buffers, scanning forward from the cursor (the rest of the line, the lines below, then from the top), then the other listed file buffers in list order; the matches, each listed once, open the popup on the nearest; no match reads `Pattern not found`; at most 200 matches and 1,000,000 bytes read per press; unlike Neovim the match is inserted only with `<CR>` or `<Tab>`, the original text is no stop in the cycle, and `complete`, `ignorecase`, and `iskeyword` are not read | `editor_word_completion` |
| `<C-p>` | `completion.keyword_previous` | The same, scanning backward from the cursor (the line before it, the lines above, then from the bottom), each other buffer bottom to top; the nearest match is the last row and selected | `editor_word_completion` |

### Completion popup

A typed character opens the popup when the completion source is ready and the cursor follows word characters (ASCII letters, digits, `_`, any non-ASCII character); typing and `<BS>` filter it again, an empty word or no match closes it. Matching cuts the typed part at `_` into parts, each part's first letter starting a part of the candidate (its start, after a non-word character, or an uppercase letter after a lowercase one) after the previous part's, its other letters following in order, ASCII case ignored: `fn_na` finds `file_name`, which Neovim's prefix matching does not. Labels starting with the typed text come first. A popup opened by `<C-n>` or `<C-p>` shows the buffers' words in the order found and takes the same keys. While the popup shows, these `keymap.completion` keys answer first:

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `<C-n>`, `<Down>` | `completion.next` | Select the next row, wrapping; unlike Neovim the item is not inserted yet (`completeopt=noinsert`) | `editor_completion` |
| `<C-p>`, `<Up>` | `completion.previous` | Select the previous row, wrapping | `editor_completion` |
| `<CR>` | `completion.insert` | Put the selected item in place of the typed part | `editor_completion` |
| `<Tab>` | `completion.replace` | Put the selected item in place of the whole word under the cursor | `editor_completion` |
| `<Esc>` | `completion.close` | Close the popup and stay in insert mode; Neovim's `<Esc>` also leaves insert mode | `editor_completion` |

The selected item's documentation shows in a float beside the popup, as Neovim's `completeopt=popup` does: on its right, or its left without the room, at most 60 columns and 12 rows, markdown read as plain text, closed with the popup. A language server's item documented only through `completionItem/resolve` is resolved once the selection rests on it for 0.1 seconds, at most once per item of an answer (`editor_completion`, `adapters_server_completions`).

#### In use

In insert mode a completion popup lists the names the language server offers for the word before the cursor, matched fuzzily (`fn_na` finds `file_name`), each with its kind's icon and its type on the right: Ctrl-N and Down select the next, Ctrl-P and Up the previous, Enter inserts the item over what you typed, Tab replaces the whole word, and Esc closes the popup. The names come from the file type's language server when it offers completion: Carat asks it once you pause for a tenth of a second, without making a key wait, cancels a question about a word you have left, and fills the popup when the answer arrives. Without a language server, or before it answers, Ctrl-N and Ctrl-P complete the word before the cursor from the words of the open buffers, as in Neovim: Ctrl-N scans forward from the cursor through the current buffer and then the other buffers, Ctrl-P backward, and the words show in the same popup with the nearest selected, or `Pattern not found` when none matches. The selected name's documentation shows beside the popup, from the answer or asked for once the selection rests on it for a tenth of a second, once per name. In normal mode `K` asks the language server for the documentation under the cursor and shows it in a bordered float when the answer arrives; `K` again enters the float so the usual keys scroll it, `Esc` or moving the cursor closes it, and `<leader>dp` keeps it in a split. Both floats and the split draw the documentation with its headings, emphasis, code spans, links, and fenced code styled, the code highlighted like a buffer of its language when a plugin tokenizes the language the fence names (unless `:syntax off`), and plain with `NO_COLOR` set. In a Markdown file (`.md` or `.markdown`) `<leader>dr` shows it as reading text in the same window, a centred page whose text is at most 72 columns wide (tables and code may grow to the window less 4 columns), its headings, emphasis, code, and links styled the same way, lists as bullets and quotes indented and dim with no bar, the lines of a paragraph or a quote flowed into one text wrapped at the measure (a line ending in two spaces keeps its break) with a list item's indent on every wrapped row, tables drawn with no frame, a dim header over one faint rule, in aligned columns whose cells wrap to fit, fenced code drawn as a band on the raise hung into the margin (a plain 2-cell indent at 16 colours or under `NO_COLOR`), and `<leader>dr` again shows the file with the cursor where you left it; very large files are read up to 256 KiB. Carat runs the terminal in raw mode, so flow control is off and Ctrl-S reaches it instead of freezing the screen. In normal mode `gd` asks the language server for the definition under the cursor and goes there when the answer arrives, opening its file; Ctrl-O goes back to where you were and Ctrl-I (Tab) forward again, through every position `gd`, a jump motion (`G`, `gg`, `%`, `{`, `}`, `H`, `L`, a search, `n`, `:N`), or a switch to another file (`:e`, `:b`, `:bn`, the finder, the explorer) left, each window keeping its own list as in Neovim, and Ctrl-^ or `:e #` shows the file the window showed before. Several definitions show a short list to pick from with Enter, a definition outside the project opens read-only, which no write takes, a jump to a file with no tab takes over the tab of the file you leave so the tab row does not fill up (`option.jumptab keep` keeps both, as Vim; the file left stays loaded, shown by `:ls!` and reached again with Ctrl-O or `:b N`), and with no server offering definitions or no answer you get Neovim's message. Typing `(` or `,` inside a call asks the language server for its signature, shown in a small float above the cursor with the argument you are at highlighted; it follows the cursor from argument to argument and closes when you leave the call or press Esc.

### Parameter info

Neovim shows signature help on request (`vim.lsp.buf.signature_help()`, `<C-s>` in insert mode since 0.11); Carat shows it as the common signature plugins do, with no key, and keeps `<C-s>` for saving.

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `(`, `,` | none | Inserted; inside a call on the row, when the buffer's language server gives signature help, its signature shows in a one-row float above the cursor, the active parameter in `Visual` (Neovim's `LspSignatureActiveParameter` link), asked once typing pauses for 0.1 seconds | `adapters_signature` |
| any key in the call | none | Asks again so the mark follows the cursor; the float closes past the call's `)`, before its `(`, on another row, window, or buffer, and on an empty answer | `adapters_signature` |
| `<Esc>` | `mode.normal` | Leaves insert mode and closes the float | `adapters_signature` |

## Command-line mode

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| printable | none | Insert at the cursor of the command line, which moves after the text | `editor_cmdline`, `editor_cmdline_edit` |
| `<BS>` | `cmdline.backspace` | Remove the character before the cursor; nothing at the start of a line with text; leave when empty | `editor_cmdline`, `editor_cmdline_edit` |
| `<Del>` | `cmdline.delete` | Remove the character under the cursor; at the end of the line as `<BS>`, leaving when empty | `editor_cmdline_edit` |
| `<C-w>` | `cmdline.delete_word` | Remove the word before the cursor: the blanks before it, then one run of word characters or one run of other non-blank characters; nothing on an empty line | `editor_cmdline_edit`, `domain_command_line_text` |
| `<C-u>` | `cmdline.delete_line` | Remove everything before the cursor; nothing on an empty line | `editor_cmdline_edit` |
| `<Left>`, `<Right>` | `cmdline.left`, `cmdline.right` | Move the cursor one character, never past either end of the text; a wide character is one move | `editor_cmdline_edit` |
| `<Home>`, `<C-b>` | `cmdline.home` | Move the cursor to the start of the line | `editor_cmdline_edit` |
| `<End>`, `<C-e>` | `cmdline.end` | Move the cursor to the end of the line | `editor_cmdline_edit` |
| `<S-Left>`, `<C-Left>` | `cmdline.word_left` | Move the cursor to the start of the blank-separated word before it | `editor_cmdline_edit`, `domain_command_line_text` |
| `<S-Right>`, `<C-Right>` | `cmdline.word_right` | Move the cursor to the start of the next blank-separated word, or the end | `editor_cmdline_edit`, `domain_command_line_text` |
| `<Esc>` | `mode.normal` | Discard the command line; with the completion menu open, close the menu and keep the line as shown | `editor_cmdline`, `editor_cmdline_complete` |
| `<Tab>` | `cmdline.complete_next` | At the `:` prompt, complete the word before the cursor and show the matches in a bordered popup menu above the command line (`Pmenu`, the inserted match `PmenuSel`, the typed characters `PmenuMatch`, at most 10 rows, `No matches  Esc close` when none): a command name when the text before the cursor is only letters, from the ex commands in the precedence order below; a path after `:e`, `:w`, `:sp`, `:vs`, or `:tabe` and an optional `!`, read through the file port relative to the working directory, as typed after `/` or `../`, under the home after `~/`, a directory ending in `/`, a dot file only for a typed name starting with `.`, at most 1000 entries read per directory; a shipped palette name after `:colorscheme`, in their order; while the menu is open insert the next match, after the last the typed text again; a key that changes the line closes the menu, keeping the line; nothing at another prompt | `editor_cmdline_complete`, `drivers_disk_files` |
| `<S-Tab>` | `cmdline.complete_previous` | As `<Tab>`, starting from the last match and stepping back | `editor_cmdline_complete` |
| `<CR>` | `cmdline.execute` | Run the command, or search at a `/` or `?` prompt | `editor_cmdline`, `editor_search` |
| `<Up>` | `cmdline.history_older` | The next older entry of the prompt's history (`:` or search) that starts with the text typed before the first recall, the cursor at its end | `editor_cmdline`, `editor_search` |
| `<Down>` | `cmdline.history_newer` | The next newer entry, or the typed text after the newest | `editor_cmdline`, `editor_search` |
| `<C-n>`, `<C-p>` | `palette.next`, `palette.previous` | At the command palette's `>` prompt, select the next or previous entry; nothing elsewhere (Neovim's history keys are `<Up>` and `<Down>` here) | `editor_palette` |

Differences from Neovim: the cursor, the keys above, and the bar drawn at the cursor's cell serve the `:` line, the `/` and `?` prompts, the command palette's `>` prompt (drawn on the first row of its float), and a plugin's prompt alike; `<S-Left>` and `<S-Right>` are bound as `<C-Left>` and `<C-Right>` are, by blank-separated word, as Neovim has them; a `<S-Left>`, `<S-Right>`, `<C-Left>`, or `<C-Right>` a mode does not bind acts as the plain arrow, so only the command line gives them a word move; the terminal's Shift and Ctrl arrows are decoded from the xterm modifier forms (`ESC [ 1 ; 2 D`, `ESC [ 1 ; 5 D`) only; a bracketed paste (the terminal's own paste, which the editor turns on) is text, never keys: insert mode and the command line take its characters, a newline breaking the line in insert mode and dropped in the command line, an `<Esc>` or other control character dropped, and no other mode does anything with it, where Neovim puts the text in, and a terminal that passes an end mark through inside the pasted text ends the paste there, the keys read with it after the end mark are dropped, so the bytes of that read after it never run as keys, and a later read decodes as usual (the rest of a paste split there runs as keys), at the cost that a key typed in the same read right after an end mark is dropped too; there is no `<C-r>` register insert, `<C-v>` literal insert, `<C-k>` digraph, `<S-Insert>` paste, `<Insert>` overstrike, `<C-f>` command-line window, `<C-h>`, or `<C-d>` list; completion works as Neovim's with `wildoptions=pum`, except that there are no `wildmode`, `wildoptions`, `wildmenu`, `wildignore`, `wildchar`, or `fileignorecase` options, nothing but command names, the paths of `:e`, `:w`, `:sp`, `:vs`, and `:tabe`, and the palette names of `:colorscheme` is completed (no option names, buffer names, or other arguments; `:r` and `:cd` are not implemented), a path is the rest of the line, its blanks unescaped, as `:e` reads it, a directory over 1000 entries completes from the first 1000 the system lists, the menu's `<C-n>`, `<C-p>`, `<Up>`, `<Down>`, `<C-y>`, and `<C-e>` are not bound (`<C-n>` and `<C-p>` keep the palette's meaning), and `<Esc>` closes an open menu, keeping the line, where Neovim abandons the line; `<S-Tab>` is decoded from `ESC [ Z` only; there is no `<C-g>` or `<C-t>` search match stepping.

### The command line

`:` opens the command line, `/` and `?` the search prompts, and the command palette and the finder their `> ` prompt, drawn on the first row of their float with the cursor in it; all of them keep a cursor, drawn as a bar, and are edited as Neovim's command line is. `<Left>` and `<Right>` move by character, `<Home>` and `<C-b>` to the start, `<End>` and `<C-e>` to the end, `<S-Left>` and `<C-Left>`, and `<S-Right>` and `<C-Right>`, by blank-separated word; typed text goes in at the cursor, `<BS>` removes the character before it and `<Del>` the one under it, `<C-w>` the word before it and `<C-u>` everything before it, and `<Up>` and `<Down>` recall the history with the cursor at the end of the line. A `<BS>` on an empty line leaves the command line. At the `:` prompt `<Tab>` completes a command name, a palette name after `:colorscheme`, or a path after `:e`, `:w`, `:sp`, `:vs`, and `:tabe` (relative to the working directory, or as typed from `/`, `../`, or `~/`, a directory ending in `/`, at most 1000 entries read per directory), and lists the matches in a popup above the line; `<Tab>` and `<S-Tab>` step through them and back to the typed text, typing goes on from the match, and `<Esc>` closes the popup before it discards the line. `<C-r>` register insert and the `wildmode` and `wildoptions` options are not there yet; `docs/compatibility.md` lists the differences.

## Ex commands

| Command | Behavior | Messages | Test |
| --- | --- | --- | --- |
| `:w[rite] [file]` | Write the buffer to its path or to file | `"name" 2L, 8B written`, `E32`, `E212` | `use_cases_ex`, `editor_cmdline` |
| `:q[uit]` | Close the window when another exists anywhere, else quit unless a file buffer is modified: the current one refuses with `E37`, another is named and shown in the window. Differs from Neovim under `option.gt buffers`, the default: where it would quit and another listed file buffer exists, it closes the current buffer's tab instead, the buffer leaving the list and its windows showing the next listed file buffer, or the one before, side windows staying (`E37` still refuses a modified one, `:q!` discards it, and `:wq`, `:x`, and `<C-w>q` do the same) | `E37`, `E37` and `E162: No write since last change for buffer "name"` | `use_cases_ex`, `editor_cmdline`, `editor_windows`, `editor_buffers`, `editor_explorer` |
| `:q[uit]!` | Close the window, or quit discarding changes; on the last window a modified hidden buffer is named and shown instead, the current buffer's changes discarded | `E37` and `E162` | `use_cases_ex`, `editor_cmdline`, `editor_windows` |
| `:wq [file]`, `:wq!` | Write, then close the window or quit; a modified hidden buffer is named and shown instead | as `:w`, `E37` and `E162` | `use_cases_ex`, `editor_cmdline` |
| `:x[it] [file]`, `:exi[t] [file]`, `:x!` | Write when modified or given a file, then close the window or quit; a modified hidden buffer is named and shown instead | as `:w`, `E37` and `E162` | `use_cases_ex`, `editor_cmdline` |
| `:wa[ll]`, `:wa!` | Write every modified buffer in every tab page, in list order | as `:w`, `E141: No file name for buffer N` with the buffer number | `use_cases_ex`, `editor_cmdline`, `editor_windows` |
| `:qa[ll]`, `:quita[ll]` | Quit unless a file buffer in the list is modified, hidden ones included; else name the first, the current buffer before the other windows' and the hidden ones, and go to it | `E37: No write since last change` and `E162: No write since last change for buffer "name"` | `use_cases_ex`, `editor_cmdline`, `editor_tabs` |
| `:qa[ll]!`, `:quita[ll]!` | Quit all, discarding changes | | `use_cases_ex`, `editor_cmdline` |
| `:wqa[ll]`, `:xa[ll]`, `:wqa!`, `:xa!` | Write every modified buffer, then quit all | as `:w`, `E141` | `use_cases_ex`, `editor_cmdline`, `editor_tabs` |
| `:e[dit] [file]` | Show the file in the window: the listed buffer for it, or the file read from disk; reload the current one in place; the buffer left stays listed, hidden, with its changes under `option.hidden` (on as shipped), `E37` without it unless `:e!`, and `:e` of the current file refuses a modified buffer either way; bytes that are not UTF-8 are kept and drawn as U+FFFD; a directory, a FIFO, a device, a link whose target is missing, or a file over 64 MiB is refused and the window keeps its buffer | `"name" 1L, 3B`, `"name" [New]`, `"name" [ILLEGAL BYTE in line 2] 2L, 8B`, `"name" is a directory`, `"name" is not a file`, `E37`, `E484` | `use_cases_ex`, `editor_cmdline`, `editor_windows` |
| `:e[dit]! [file]` | Open or reload, discarding changes | | `use_cases_ex`, `editor_cmdline` |
| `:e[dit] #` | Edit the file of the window's alternate buffer as `:e name` does | `E194: No alternate file name to substitute for '#'`, `E499: Empty file name for '%' or '#', only works with ":p:h"` | `editor_jumps` |
| `:sp[lit] [file]` | Split the window horizontally, the new window above showing the same buffer or file | `E36`, as `:e` | `use_cases_ex`, `editor_windows` |
| `:vs[plit] [file]` | Split the window vertically, the new window to the left | `E36`, as `:e` | `use_cases_ex`, `editor_windows` |
| `:new` | Split horizontally with a new unnamed buffer | `E36` | `use_cases_ex`, `editor_windows` |
| `:vne[w]` | Split vertically with a new unnamed buffer | `E36` | `use_cases_ex`, `editor_windows` |
| `:clo[se]` | Close the window, or its tab page when it was the last one there | `E444` | `use_cases_ex`, `editor_windows` |
| `:on[ly]` | Close every other window of the tab page | `Already only one window` | `use_cases_ex`, `editor_windows` |
| `:tabnew`, `:tabe[dit] [file]` | Open a tab page after the current one on a new buffer or the file, a listed file showing its buffer with no empty buffer left listed | as `:e` | `use_cases_ex`, `editor_tabs` |
| `:tabc[lose] [N]` | Close the tab page, or tab page N; the next one, or the previous when it was last, becomes current | `E784` first with one tab page, `E16: Invalid range` for 0, `E475: Invalid argument: x` for a word or a number past the last | `use_cases_ex`, `editor_tabs` |
| `:tabo[nly] [N]` | Close every other tab page, after going to tab page N | `Already only one tab page` first, then as `:tabc N` | `use_cases_ex`, `editor_tabs` |
| `:tabn[ext] [N]` | Next tab page, wrapping, or tab page N | as `:tabc N` | `use_cases_ex`, `editor_tabs` |
| `:tabp[revious] [N]`, `:tabN[ext] [N]` | Previous tab page, or N back, wrapping | `E475: Invalid argument: x` for anything but a positive number | `use_cases_ex`, `editor_tabs` |
| `:tabfir[st]`, `:tabl[ast]` | First and last tab page | `E488: Trailing characters: x` | `use_cases_ex`, `editor_tabs` |
| `:ls`, `:buffers`, `:files` | List the file buffers: number, flags (`%` current, `a` shown or `h` hidden, `=` read-only, `+` modified), the quoted name, and the line of the cursor, the current window's for the current buffer and where a window last left the others; in number order; with `!` also the unlisted buffers, flagged `u`: the plugins' scratch buffers and those a jump left under `option.jumptab replace`, which `:bn`, `:bp`, and `:bd`'s next buffer skip and any open lists again; an argument keeps the buffers matching each of its flags `u + a h % =`, and `# - x R F ?` keep none | | `editor_buffers` |
| `:b[uffer] N`, `:b[uffer]! N` | Show buffer number N in the window with the cursor where a window last left it; the buffer left stays listed, hidden, with its changes under `option.hidden`, `E37` when it is off unless `:b!`; without N stay | `E86: Buffer N does not exist`, `E37`, `Not implemented: :buffer name` | `editor_buffers`, `use_cases_ex` |
| `:bn[ext] [N]`, `:bn[ext]! [N]` | Show the next listed file buffer, or the Nth, wrapping; 0 stays; run in a side window, a sidebar or panel window such as the explorer, every buffer switch (`:b N`, `:bn`, `:bp`, Ctrl-^, `gt`, `gT`) shows the buffer in the file window and focuses it, the side window kept, a refused one changing no window, and with no file window says `No file window to show the buffer in`; a reading view is not a side window and switches itself | `E85: There is no listed buffer`, `E37`, `E488: Trailing characters: x` | `editor_buffers`, `use_cases_ex`, `editor_tab_flows` |
| `:bp[revious] [N]`, `:bN[ext] [N]`, `:bp[revious]! [N]` | Show the previous listed file buffer, or the Nth before, wrapping | as `:bn` | `editor_buffers`, `use_cases_ex` |
| `:bf[irst]`, `:br[ewind]`, `:bf[irst]!` | Show the first listed file buffer, a modified buffer left hidden under `option.hidden`, else `E37` unless `:bf!` | `E85: There is no listed buffer`, `E37`, `E488: Trailing characters: x` | `editor_buffers` |
| `:bl[ast]`, `:bl[ast]!` | Show the last listed file buffer | as `:bfirst` | `editor_buffers` |
| `:bd[elete] [N]`, `:bd[elete]! [N]` | Remove the current buffer, or buffer N, from the list; the bang discards the changes. Differs from Neovim under `option.gt buffers`, the default: no window closes, every window that showed it shows the next listed file buffer, or the one before, or a new empty buffer when none is left. Under `option.gt tabpages` every window that shows it closes, its tab page with its last window, but the last window, and a tab page's last file window beside plugin windows, show that replacement | `E89: No write since last change for buffer N (add ! to override)`, `E516: No buffers were deleted: bd N`, `Not implemented: :bdelete name` | `editor_buffers`, `editor_explorer`, `use_cases_ex` |
| `:u[ndo]` | Undo one state | as `u`, `Already at oldest change` | `editor_undo` |
| `:u[ndo] N` | Go to the text after state N, 0 for the original | `2 changes; after #1  0 seconds ago`, `E830: Undo number N not found`, `E474: Invalid argument` | `editor_undo` |
| `:red[o]` | Redo one state | as `<C-r>`, `Already at newest change` | `editor_undo` |
| `:undol[ist]` | List the states without later states on their branch: number, changes from the original, seconds ago, and the write number | `Nothing to undo` | `editor_undo` |
| `:ea[rlier] [N]` | Go N states back in time order, one without a count | as `g-`, `E475: Invalid argument: x` | `editor_undo` |
| `:lat[er] [N]` | Go N states forward in time order, one without a count | as `g+`, `E475: Invalid argument: x` | `editor_undo` |
| `:reg[isters] [names]`, `:di[splay] [names]` | List the registers that hold text, or only the ones named | `Type Name Content` | `editor_registers` |
| `:sy[ntax] on`, `:sy[ntax] enable`, `:sy[ntax] off` | Turn syntax highlighting on or off for every buffer; it starts on | `E410: Invalid :syntax subcommand: x`, `Not implemented: :syntax list` | `editor_syntax`, `use_cases_ex` |
| `:se[t] filetype=x`, `:se[t] ft=x`, `:se[t] syntax=x`, `:se[t] syn=x` | Set the current buffer's filetype and its syntax, or its syntax alone (`OFF` for none, `ON` for the filetype's); several arguments in one command, a refused one stopping it with the ones before kept | `E518: Unknown option: x`, `Not implemented: :set ft&` | `editor_syntax`, `use_cases_ex`, `editor_set_options` |
| `:se[t] ft?`, `:se[t] filetype` | Show the filetype or the syntax | `  filetype=ruby` | `editor_syntax` |
| `:se[t] ic`, `:se[t] noscs`, `:se[t] invhls`, `:se[t] is!`, `:se[t] hls?`, `:se[t] nu&` | Set, clear, switch, show, or reset a flag: `ignorecase` (`ic`), `smartcase` (`scs`), `hlsearch` (`hls`), `incsearch` (`is`), `cursorline` (`cul`), `number` (`nu`), `relativenumber` (`rnu`), `expandtab` (`et`), `autoindent` (`ai`), `list`, `hidden` (`hid`), `reducedmotion`, `startscreen` | `  hlsearch`, `nohlsearch`, `E474: Invalid argument: hls=1`, `Not implemented: :set startscreen live` | `editor_search`, `editor_set_options` |
| `:se[t] ts=4`, `:se[t] sw+=2`, `:se[t] so-=1`, `:se[t] ul^=2`, `:se[t] ts?`, `:se[t] ts`, `:se[t] ts&` | Set, add to, subtract from, multiply, show, or reset a number: `tabstop` (`ts`), `shiftwidth` (`sw`), `scroll` (`scr`), `scrolloff` (`so`), `timeoutlen` (`tm`), `undolevels` (`ul`), `showtabline` (`stal`), each in the range of its `option.*` line | `  tabstop=4`, `E521: Number required after =: ts=x`, `E474: Invalid argument: ts=0` | `editor_set_options`, `domain_options_config` |
| `:se[t] lcs=tab:>\ ,trail:-`, `:se[t] winborder?`, `:se[t] icons`, `:se[t] breadcrumbs&`, `:se[t] theme=one_dark`, `:se[t] bg&` | Set, show, or reset a word: `listchars` (`lcs`), `winborder`, `icons`, `breadcrumbs`, `theme`, `background` (`bg`), a backslash keeping a blank or a backslash in the value, each value one its `option.*` line takes; a new `theme` or `background` draws every group again at once, as `:colorscheme` does | `  winborder=single`, `E474: Invalid argument: icons=emoji`, `Not implemented: :set lcs+=x` | `editor_set_options`, `editor_colorscheme` |
| `:se[t]`, `:se[t] all` | List under `--- Options ---` the options that differ from the shipped defaults and a set `filetype` and `syntax`, or every option `:set` takes, one per line | `nonumber`, `  tabstop=4` | `editor_set_options` |
| `:colo[rscheme] [name]` | Make the shipped palette of that name the theme at once, every group drawn again in its colors at the terminal's depth as at startup; with no name show the current palette's name; Tab completes the names | `E185: Cannot find color scheme 'x'` | `editor_colorscheme`, `use_cases_ex`, `editor_cmdline_complete` |
| `:noh[lsearch]` | Stop highlighting the last search's matches until the next search, `n`, or `:set hlsearch` | | `use_cases_ex`, `editor_search` |
| `:s[ubstitute]` | `:[range]s/{pattern}/{string}/[flags] [count]`: replace the first match on each line of the range (the cursor line without one), every match with `g`; without a pattern, `:s [flags] [count]` repeats the last substitute; see Substitute | `N substitutions on M lines`, `E486`, `E33`, `E35`, `E488`, `E939` | `editor_substitute`, `domain_substitute`, `use_cases_ex` |
| `:&` | `:[range]&[&][flags] [count]`: repeat the last substitute's pattern and string on the range without its flags, with them after `&&` | as `:s` | `editor_substitute`, `use_cases_ex` |
| `:g[lobal]` | `:[range]g/{pattern}/[cmd]`: mark every line of the range (every line without one) that matches, then run the ex command cmd on each marked line in turn, listing them without one; see Global | `Pattern not found: pat`, `E148`, `E146`, `E35`, `E33`, `E147`, `E363` | `editor_global`, `domain_global`, `use_cases_ex` |
| `:g[lobal]!` | As `:v` | as `:v` | `editor_global` |
| `:v[global]` | `:[range]v/{pattern}/[cmd]`: as `:g` on the lines that do not match | `Pattern found in every line: pat`, as `:g`, `E477` | `editor_global`, `use_cases_ex` |
| `:d[elete]` | `:[range]d [x] [count]`: delete the lines of the range (the cursor line without one), or count lines from its last line, into register x or the unnamed one, shifting the numbered registers; the cursor to the first non-blank of the line after them | `E488: Trailing characters: x`, `E939`, `E477` | `editor_global`, `domain_global`, `use_cases_ex` |
| `:LspStart` | nvim-lspconfig's command: starts the current buffer's language server when none runs for its file type, in any directory, the start a directory outside `language.trusted_roots` waits for; the `lsp` slot reads `starting` | `No language server for this buffer`, `Cannot start ruby-lsp`, `E488: Trailing characters: x` | `editor_lsp`, `use_cases_ex` |
| `:LspRestart` | nvim-lspconfig's command: stops every language server, clears their drawn diagnostics, and starts the current buffer's again; the `lsp` slot reads `starting` | `No language server for this buffer`, `Cannot start ruby-lsp`, `E488: Trailing characters: x` | `editor_lsp`, `use_cases_ex` |
| `:mes[sages]`, `:mes[sages] clear` | Show the message history (Messages and notifications): one entry on the message row, several as a listing with the hit-enter prompt, none as nothing; `clear` empties it | `E474: Invalid argument` | `editor_messages`, `use_cases_ex` |
| `:m[ove]` | `:[range]m {address}`: move the lines of the range (the cursor line without one) below the line the address names, `0` above the first; the address is a line number, `.`, `$`, `'<`, or `'>`; a target just above or below the range changes nothing; the cursor to the last moved line at the wanted column; one undo step | `N lines moved` above two lines, `E134: Cannot move a range of lines into itself`, `E16: Invalid range`, `Not implemented: address +1`, `E477` | `editor_line_commands`, `domain_ex_range`, `use_cases_ex` |
| `:co[py]`, `:t` | `:[range]co {address}`, `:[range]t {address}`: put a copy of the lines of the range (the cursor line without one) below the line the address names, `0` above the first, the address as for `:m`; the cursor to the last copied line at the wanted column; one undo step | `N more lines` above two lines, `E16: Invalid range`, `Not implemented: address +1`, `E477` | `editor_line_commands`, `domain_ex_range`, `use_cases_ex` |
| `:j[oin]`, `:j[oin]!` | `:[range]j [count]`: join the lines of the range, the cursor line and the next without one, or count lines from the range's last line, with the blank handling of `J`, or as they are with `!`; the cursor to the first non-blank of the joined line; one line given with two addresses, or the last line, changes nothing; one undo step | `E939`, `E488: Trailing characters: x`, `E16: Invalid range` | `editor_line_commands`, `use_cases_ex` |
| `:>`, `:<` | `:[range]> [count]`, `:[range]< [count]`: shift the lines of the range (the cursor line without one), or count lines from its last line, by shiftwidth once for each `>` or `<` typed (`:>>` twice), empty lines left empty, never below column 0; the cursor to the first non-blank of the last line; one undo step | `N lines >ed M times` above two lines, `E939`, `E488: Trailing characters: x`, `E477` | `editor_line_commands`, `use_cases_ex` |
| `:norm[al]`, `:norm[al]!` | `:[range]norm {commands}`: run the characters of commands, read literally (`<Esc>` is five characters, trailing blanks kept), as keys typed in normal mode, once at the cursor, or once on each line of the range with the cursor on its column 0, stopping at the last line; an unfinished command ends as if Esc were typed (an insert is left, a command line is not run); one undo step, but a `u`, `<C-r>`, `g-`, or `g+` among the keys, or an `:undo`, `:redo`, `:earlier`, or `:later` they run, first makes the keys before it an undo state, and the keys after it are one more | `E471: Argument required`, `E192: Recursive use of :normal too deep` | `editor_line_commands`, `use_cases_ex` |
| `:p[rint]` | `:[range]p [count]`: show the lines of the range (the cursor line without one), or count lines from its last line, one per message line; the cursor to the last at the wanted column, the position left recorded as a jump | `E749: Empty buffer`, `E488: Trailing characters: x`, `E477` | `editor_line_commands`, `use_cases_ex` |
| unknown | Report the command | `E492: Not an editor command: name` | `use_cases_ex`, `editor_cmdline` |

Every command is recognized from its abbreviation to its full name, as the `name[suffix]` notation of the table means: `:vs`, `:vsp`, and `:vsplit` all split vertically, and `:tabf` and `:vsplitx` are unknown; the commands are tried in the order of this table, which is Vim's order where two could match, and the commands plugins declare come after them (`use_cases_ex` checks every spelling of every row, `editor_cmdline` runs `:vsp`, `:spl`, `:wr`, `:wal`, `:xi`, and `:tabfirs`).

Differences from Neovim: `:wa` shows the message of the last write only; `:e` of a directory, a FIFO, a device, or a link whose target is missing shows Vim's message (`"name" is not a file` for the link) and keeps the buffer, where Vim opens an empty buffer for a directory and for the link, whose write would create its target, and reads a FIFO, and a file over 64 MiB is refused with `E484: Can't open file name: File too large`, where Vim has no limit; with `option.hidden` on, the default as in Neovim, `:e` of another file and `:b`, `:bn`, `:bp`, `:bN`, `:bfirst`, `:blast`, Ctrl-^, and `gt` leave a modified buffer hidden, and with it off they refuse it without a bang even when another window shows it, as Neovim does with `'hidden'` off; `:e` of the current file reloads it and refuses a modified buffer either way, and `<C-o>`, `<C-i>`, and a jump to a definition in another file still refuse a modified buffer with `E37` under `hidden`, where Neovim lets them through; closing a window keeps a modified buffer hidden and every buffer no window shows stays loaded, so `:e` and `:b` show its text without reading the file again; `:bd` forgets the buffer, where Neovim keeps it unlisted, so `:b N` of a deleted buffer is `E86` and `:ls!` adds only the plugins' scratch buffers, which `:b` and `:bd` do not take; `:bd` of the current buffer shows the next listed one, where Neovim prefers the one visited last; a buffer remembers one cursor position, where Neovim keeps one per window, and `:ls` shows line 1 for a buffer no window has left, where Neovim shows 0; `:b name`, `:bd name`, several numbers or a range for `:bd`, a count before `:b`, `:bn`, `:bp`, and `:bd`, `:ls t`, `:badd`, `:bwipeout`, `:bunload`, `:sbuffer`, `#` anywhere but `:e #`, and the `#` flag of `:ls` are not implemented; `:x` with a file argument writes even an unmodified buffer, where Neovim writes only a changed one; no write takes a read-only buffer, the target `gd` opens outside the project, where Neovim's `:w!` overrides `'readonly'`; `:earlier` and `:later` with a time (`10s`, `5m`, `1h`, `1d`) or a write count (`1f`) answer `Not implemented: :earlier 10s`; a listing of several lines, as `:undolist` and `:registers` print, shows its last lines when it is taller than the screen, with no `-- More --` paging and no scrolling back at the hit-enter prompt; `:Nsplit`, `:tabm[ove]`, `:update`, and `:saveas` arrive with later changes, a tab ex argument is a number only, Vim's `+N`, `-N`, `$`, and `#` answering `E475`, and a range before any command but `:s`, `:&`, `:g`, `:v`, `:d`, `:m`, `:co`, `:t`, `:j`, `:>`, `:<`, `:normal`, and `:p` is refused with `E481: No range allowed`, where Vim lets `:w` and others take one; the target address of `:m`, `:co`, and `:t` takes no offset (`:m+1`), pattern, or mark other than `'<` and `'>`, those answering `Not implemented: address x`, and no flags, text after it being `E16: Invalid range`; `:j`, `:>`, `:<`, and `:p` take no flags (`l`, `p`, `#`), which answer `E488`, and `:>` ignores `shiftround`; `:normal!` runs the same keys as `:normal`, every Carat key being a keymap binding, `:normal` takes no `|`, and its nesting stops at 100 where Neovim's `'maxmapdepth'` is 1000, the `E192` then ending every `:normal` running where Neovim goes on with the enclosing ones; `:p` shows `E749` on a buffer of one empty line, where Neovim shows it only on a buffer with no line; `:set` takes every option the editor has but `indentguides`, `keyhints.delay`, `layout.*`, `jumptab`, and `gt`, which are Carat's own and answer `E518`; every option is global, with no `:setlocal`, `:set all&`, or the comma-list forms `+=`, `-=`, `^=` of a word option (`Not implemented: :set lcs+=x`); a bare `:set` and `:set all` list one option per line, where Neovim lays them out in columns; `startscreen` is read only at startup, so a form that would change it answers `Not implemented: :set startscreen live`; a refused value is `E474` where Neovim gives some options their own code (`E487: Argument must be positive` for `tabstop`); `:filetype` does not exist yet, `:syntax` has no subcommand but `on`, `enable`, and `off`, and the syntax switch is global and not a configuration option.

## Substitute

A range comes before the command name; `:s`, `:&`, `:g`, `:v`, and the line commands `:d`, `:m`, `:co`, `:t`, `:j`, `:>`, `:<`, `:normal`, and `:p` take one, and a range alone moves the cursor.

| Range | Lines | Test |
| --- | --- | --- |
| none | The cursor line | `editor_substitute`, `domain_ex_range` |
| `%` | Every line | `editor_substitute`, `domain_ex_range` |
| `.`, `$`, `N` | The cursor line, the last line, line N (0 is 1) | `editor_substitute`, `domain_ex_range` |
| `'<`, `'>` | The first and last line of the window's last visual selection; `E20: Mark not set` without one | `editor_substitute`, `domain_ex_range` |
| `'a` to `'z` | `E20: Mark not set`, since the editor sets no named mark yet | `editor_ex_marks`, `domain_ex_range` |
| `a,b` | From a to b; an empty address is the cursor line, and of more than two the last two count | `editor_substitute`, `domain_ex_range` |
| `+N`, `-N` | An offset after an address or alone (from the cursor line), a sign alone being one; each adds to what came before; line 0 is line 1, a line before it or past the last is `E16` | `editor_ex_offsets`, `domain_ex_range` |
| `a;b` | As `a,b`, the second address read with the cursor on the first: `1;+2` is lines 1 to 3, where `1,+2` runs to two lines below the cursor | `editor_ex_offsets`, `domain_ex_range` |
| `/pat/`, `?pat?` | The next line holding the pattern after the cursor line (the line before it for `?`), wrapping round the buffer, the cursor line last; an empty pattern is the last search pattern; `E486` when nothing matches, `E363` past the search work budget, `E35` with no last pattern | `editor_ex_patterns` |
| `N:` | A count typed before `:` starts the line with `.,.+(N-1)`, `.` for one; the range past the last line is `E16`, as in Vim | `editor_ex_offsets` |
| `:N`, `:$`, `:'>` | A range alone: the cursor to its last line, keeping the wanted column as `G` does | `editor_substitute`, `use_cases_ex` |
| errors | `E16: Invalid range` past the last line, `E493: Backwards range given`, `E481: No range allowed` | `editor_substitute`, `domain_ex_range`, `use_cases_ex` |

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `[count]&` | `substitute.repeat` | The last substitute again on the cursor line without its flags, as `:s`; with a count on count lines, `E16` past the last | `editor_substitute` |
| `g&` | `substitute.repeat_all` | `:%s//~/&`: the last search pattern replaced by the last string on every line, with the last flags | `editor_substitute` |

| Flag | Effect | Test |
| --- | --- | --- |
| `&` | First: keep the last substitute's flags; without it the flags start from none | `editor_substitute`, `domain_substitute` |
| `g` | Every match in the line (switches a kept `g`) | `editor_substitute`, `domain_substitute` |
| `e` | No `E486` when nothing matches (switches) | `editor_substitute`, `domain_substitute` |
| `i`, `I` | Ignore or match case, over `ignorecase` and `smartcase`, for this substitute only: `n` and `N` match by the options | `editor_substitute`, `domain_substitute` |
| `n` | Count the matches, `N matches on M lines`, and change nothing | `editor_substitute`, `domain_substitute` |
| `r` | `:&` and `:s` without a pattern use the last search pattern, not the last substitute's | `editor_substitute` |
| `p`, `#` | Show the last changed line, with `#` after its number | `editor_substitute`, `domain_substitute` |
| `[count]` | After the flags: count lines from the range's last line; `E939: Positive count required` for 0 | `editor_substitute`, `domain_substitute` |

| In the string | Inserts | Test |
| --- | --- | --- |
| `&`, `\0` | The whole match | `editor_substitute`, `domain_substitute` |
| `\1` to `\9` | The text of the pattern's `\(\)` groups, nothing for one that did not match | `editor_substitute`, `domain_substitute` |
| `~` | The previous substitute's string | `editor_substitute`, `domain_substitute` |
| `\u`, `\l`, `\U`, `\L`, `\e`, `\E` | The next character in upper or lower case; the following ones until `\e` or `\E` | `editor_substitute`, `domain_substitute` |
| `\r` | A line break | `editor_substitute`, `domain_substitute` |
| `\t`, `\\`, `\&`, `\~`, `\x` | A tab, a backslash, `&`, `~`, and any other escaped character as itself | `domain_substitute` |

The delimiter is any ASCII character but a letter (`E146: Regular expressions can't be delimited by letters`), a digit, a blank, `\`, `"`, or `|`; a missing closing delimiter ends the string at the end of the line; text after the flags and count is `E488: Trailing characters: x`. An empty pattern uses the last search pattern, and with no previous substitute `:&`, `:s`, and `&` report `E33: No previous substitute regular expression`, an empty pattern or `g&` with no search `E35: No previous regular expression`. A substitute reports `N substitutions on M lines` above two substitutions and `E486: Pattern not found: pat` when nothing matched; it is one undo state, `.` does not repeat it, the cursor goes to the first non-blank of the last line changed, and its pattern becomes the last search pattern, the `/` register, and a search history entry.

Differences from Neovim: the `c` and `l` flags, `\=` expressions, and `\n` in the string answer `Not implemented` and change nothing; `p` and `#` show the line instead of the count message; a mark other than `'<` and `'>` answers `E20: Mark not set` for `'a` to `'z`, which the editor does not set yet, and `Not implemented: range x` for any other, a range's pattern does not become the last search pattern and shows no highlight, and `:~`, `:sg`-style abbreviations with flags, and `|` between commands are not implemented; a backwards range is refused with `E493` where Neovim asks to swap it; `'<` and `'>` are not moved by later edits and stop at the last line; `'report'` is always 2; `:s` and `:&` take no bang (`E477: No ! allowed`); every line's scan and every character of replacement text are charged to one work budget per command, each replacement before it is built, and a command that runs out changes nothing and reports `E363: search stopped, pattern too costly here`, and a string whose `~` would expand past 1 MiB is refused with `E1240: Resulting text too long`.

### Substituting

`:s/pattern/string/` replaces the first match on the cursor line, and `g` after it every match: `:%s/old/new/g` changes every line, `:2,5s/a/b/` lines 2 to 5, `:.,+3s/a/b/` the cursor line and the three below, and `:` in a visual mode starts the command line with `'<,'>`, the selected lines, and a count before `:` (`3:`) with `.,.+2`. A range alone moves the cursor (`:12`, `:$`). The string takes `&` for the match, `\1` to `\9` for the pattern's `\(\)` groups, `~` for the last string, `\u \U \l \L \e` for case, and `\r` for a line break.

- The flags `& e g i I n r p #` work as in Vim: `:%s/x//gn` counts the matches, `e` keeps quiet when there is none, `i` and `I` set the case of that substitute alone, `n` then searching by the options, and `&&` reuses the last flags; `c` and `l` answer Not implemented and leave the last substitute as it was.
- `:&`, `:s` alone, and `&` repeat the last substitute on the range or the cursor line, `3&` on three lines, and `g&` on every line with the last search pattern and flags.
- A substitute is one undo step, its pattern becomes the last search for `n`, and like a search it can never hang Carat: one that would work too long changes nothing and reports `E363`.

## Global

`:g` works in Vim's two passes: it marks the lines of the range the pattern matches, `:g!` and `:v` those it does not, then runs the command once per marked line from the top, the cursor at the start of the line. A line keeps its mark however the lines above it move, so a marked line that an earlier run deleted is not visited and lines a run inserts are not either: `:g/x/d` deletes exactly the lines holding `x`.

| Case | Behavior | Test |
| --- | --- | --- |
| The argument | The delimiter is any ASCII character but a letter (`E146`); the pattern ends at the next delimiter no backslash escapes, and the rest is the command; no argument is `E148: Regular expression missing from :global` | `editor_global`, `domain_global` |
| The pattern | Compiled as a search pattern under `ignorecase` and `smartcase`; an empty one is the last search pattern (`E35` without one); it becomes the last search and substitute pattern, the `/` register, and a search history entry, so `n` and `:s//x/` use it | `editor_global` |
| No command | The marked lines are listed, the cursor on the first non-blank of the last | `editor_global` |
| Trailing blanks | A pattern with no closing delimiter keeps its trailing blanks, as Neovim does (`:g/a ` marks the lines holding `a` and a blank); a command of blanks only, as in `:g/x/ `, lists the marked lines, where Neovim runs the blank command on each | `editor_global` |
| No marked line | `Pattern not found: pat` for `:g`, `Pattern found in every line: pat` for `:g!` and `:v`; nothing runs | `editor_global` |
| Messages | The first command that fails stops the global with its message; otherwise the lines every `:p` showed are shown together, and else the last message a command gave | `editor_global`, `editor_line_commands` |
| Undo and repeat | One undo step; `.` does not repeat it | `editor_global` |
| Nested | A global run by a global's command acts on the cursor line only; with a range other than every line it is `E147: Cannot do :global recursive with a range` | `editor_global` |
| The budget | The scan that marks the lines is charged to the search work budget; when it runs out nothing runs and the message is `E363` | `editor_global` |

Differences from Neovim: `\/`, `\?`, and `\&` as the delimiter and a delimiter that is not ASCII answer `Not implemented`; a global runs every ex command Carat has, `:m`, `:t`, `:p`, and `:normal` among them (`:g/x/m0` reverses the lines holding `x` at the top, `:g/x/normal A;` appends `;` to them); after a global the message is the last one its command gave, the lines of the `:p` commands it ran together, not Vim's totals (`N substitutions on M lines` over every line, `N fewer lines`); a command that switches to another buffer stops the global, where Vim goes on there; a command that closes the undo step, as `:undo` does, splits the global into more than one; Ctrl-C does not interrupt it; `:d` reports no line count, as `dd` reports none.

### Running commands on matching lines

`:g/pattern/command` runs an ex command on every line that matches: `:g/TODO/d` deletes those lines, `:g/^#/s/x/y/` substitutes on the comment lines, `:g/x/m0` moves those lines to the top in reverse order, and `:g/x` alone lists them. `:v/pattern/command` and `:g!` run on the lines that do not match. A range limits the lines (`:10,20g/x/d`); without one every line counts.

- A line is visited only if it matched before the command ran on any line, so lines a command deletes or inserts are never visited by mistake.
- `:[range]d [x] [count]` deletes lines into a register, the numbered registers shifting as with `dd`.
- A global is one undo step, its pattern becomes the last search for `n`, and like a search it can never hang Carat.

## Messages and notifications

Every kind of message, where it shows, when it goes, and whether `:messages` keeps it.

| Kind | Placement | Expiry | History | Test |
| --- | --- | --- | --- | --- |
| Information | The message row in `MsgDim` (a file written, `Not implemented: name`, a plugin's message) | The next key | Kept, the oldest past 500 dropped; the pattern echo of a search that finds its match (`/`, `?`, `n`, `N`, `*`, `#`) is not kept, the wrap message is | `domain_messages`, `editor_messages`, `adapters_frame_presenter` |
| Error | The message row: the `error` icon of `option.icons` in `DiagnosticError` (`X` with `ascii`, and under `NO_COLOR`), a space, the code (`E492:`) in `ErrorMsg` (bold red), the text in `Normal`; a message with no code has the icon and the text (`E492`, a plugin disabled) | The next key | Kept, an error of several lines (the refusal of a quit over an unsaved buffer) whole | `domain_messages`, `editor_messages`, `adapters_frame_presenter` |
| Listing | The rows above the message row with the hit-enter prompt in `Question` (`:registers`, `:ls`, `:undolist`, `:messages`) | Enter or Space, or any other key run as a command | Not kept | `domain_messages`, `editor_messages` |
| Info notification | One frame at the top right, from the row under the buffer tabs, its right border on column cols - 2, as wide as the widest text and four (at most 60 and half the screen), each notice marked on its top or joining border row (`├──┤`) by its glyph `◆` in `DiagnosticInfo` on the float's fill, the text in `NormalFloat` wrapped at a blank to three rows and ending in a dim `…`; at most three stacked oldest first, a fourth replacing the oldest, none reaching the status bar or on a screen under 8 columns | 3 seconds | Kept | `domain_messages`, `editor_messages`, `adapters_notice_frame`, `adapters_notice_title`, `adapters_notice_wrap` |
| Warning notification | As info, `▲` in `DiagnosticWarn` (a language server's `window/showMessage` of type 2) | 5 seconds | Kept | `domain_messages`, `editor_messages`, `adapters_language_gateway` |
| Error notification | As info, `✖` in `DiagnosticError` (`window/showMessage` of type 1; other types are info) | 8 seconds | Kept | `domain_messages`, `editor_messages`, `adapters_language_gateway` |
| Progress | The status bar's progress segment (Status bar and buffer tabs) | The work's end (0.5 seconds later when the segment was shown), or its server stopping | Not kept | `adapters_status_bar`, `adapters_language_gateway` |

On the message row the pending keys end at `cols - 2` in `MsgDim` (`adapters_frame_presenter`, `smoke_editor` for the bytes at 16 colors, 256 colors, and under `NO_COLOR`), the command line's prompt (`:`, `/`, `?`, `>`, or a plugin's) is `MsgDim` and the typed text `Normal`; insert and visual modes draw no mode message, since the status bar's pill shows the mode; under `NO_COLOR` the row keeps its groups, so the bold of the code stays. Differences from Neovim: no code draws a warning (`WarningMsg`, yellow without bold, for its icon), which is themed and painted by nothing yet, a `-- More --` pager, so there is no `MoreMsg` group, or a match count, and a message of several lines in the rows above keeps its whole-line `ErrorMsg`.

Notifications never animate, so `option.reducedmotion` changes only the progress spinner; under `NO_COLOR` the frame is `+`, `-`, and `|` in `Normal`, the glyphs `i`, `!`, and `X`. A server's message is one line without control characters or escape sequences, cut at 200 bytes. Differences from Neovim: `:{count}messages` is refused with `E481`, the history is not colored, `messagesopt` is not an option, notifications are not dismissed by a key and come only from language servers (no plugin request yet), and `window/showMessageRequest` and `window/logMessage` show nothing.

## Windows

Every window shows one buffer from the buffer list with its own cursor and scroll position; a window above another ends in a separator row and windows side by side are separated by one column, both in `WinSeparator`, except where a sidebar meets the editor, which has no glyph (the sidebar is on a darker background; NO_COLOR and 16 colors keep the glyph), and one status bar serves them all (Status bar and buffer tabs below). A count before `<C-w>` is taken where Neovim takes one.

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `[count]<C-w>s` | `window.split` | Split horizontally: the new window above shows the same view with half the text rows, or count rows | `editor_windows`, `domain_layout` |
| `[count]<C-w>v` | `window.vsplit` | Split vertically: the new window to the left shows the same view with half the columns, or count columns | `editor_windows`, `domain_layout` |
| `[count]<C-w>h`, `j`, `k`, `l` | `window.left`, `window.down`, `window.up`, `window.right` | To the neighbour whose layout rectangle abuts the window's and overlaps the cursor's screen row or column, so in a nested split the cursor's row picks between two stacked windows, count times, stopping at the edge | `editor_windows`, `domain_layout` |
| `[count]<C-w>w` | `window.next` | Next window in layout order, wrapping; with a count, window number count or the last | `editor_windows` |
| `[count]<C-w>W` | `window.previous` | Previous window in layout order, wrapping; with a count, as `<C-w>w` | `editor_windows` |
| `<C-w>p` | `window.last_accessed` | The window that was current before the last change, if it still exists | `editor_windows` |
| `[count]<C-w>c` | `window.close` | Close the window, or window count; its space goes to the window after it, or before it when last | `editor_windows`, `domain_layout` |
| `<C-w>o` | `window.only` | Close every other window of the tab page | `editor_windows` |
| `<C-w>=` | `window.equalize` | Make the windows of every split the same size, the sidebars' widths and the panel's height kept | `editor_windows`, `domain_layout`, `editor_plugins` |
| `[count]<C-w>q` | `window.quit` | `:q` on the window, or on window count | `editor_windows` |
| `[count]<C-w><C-s>`, `[count]<C-w><C-v>`, `[count]<C-w><C-h>`, `<C-j>`, `<C-k>`, `<C-l>`, `[count]<C-w><C-w>`, `<C-w><C-p>`, `<C-w><C-o>`, `[count]<C-w><C-q>` | as the plain second key | The same command with Ctrl held on the second key, in a file window and in the explorer tree | `editor_windows`, `editor_explorer`, `domain_keymap` |

Messages: `E36: Not enough room` when the current window has fewer than three text rows or cannot give both windows one text column plus the number column and a separator; `E444: Cannot close last window` from `<C-w>c` and `:close` on the last window of the last tab page; `Already only one window` from `<C-w>o` and `:only`.

Differences from Neovim: `splitbelow` and `splitright` are off and not options; a window's minimum height is one text row and its minimum width one column plus the number column, with no `winminheight` or `winminwidth`; a fixed-width window (`winfixwidth`) is a sidebar and a fixed-height one (`winfixheight`) the panel (Layout slots below), neither set by `:set`; `<C-w>` followed by a count (`<C-w>3j`) is not read, only a count before `<C-w>`; `<C-w>t b x r R H J K L T`, `<C-w>+ - < >`, `:resize`, the held-Ctrl forms of those commands, and scroll binding arrive with later changes; the neighbour for `<C-w>h j k l` is the window whose layout rectangle overlaps the cursor's row or code point column, not its display column. `<C-w><C-c>` is not bound: as Vim's help says of it (`CTRL-W_CTRL-C`), the `<C-c>` cancels the window command, with the count typed before it, and does not close the window.

## Scrolling

Each command scrolls the current window and then keeps the cursor on a line the window shows, `scrolloff` lines in from an edge that is not the start or the end of the buffer, in its wanted column. They work in normal mode and the three visual modes, where the cursor end of the selection moves; `<PageDown>` and `<PageUp>` work in insert mode too.

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `[count]<C-f>`, `[count]<PageDown>` | `scroll.page_down` | Forward count pages of the text rows minus two; with the last line shown, the cursor goes to the last line | `editor_scroll`, `smoke_editor` |
| `[count]<C-b>`, `[count]<PageUp>` | `scroll.page_up` | Back count pages | `editor_scroll` |
| `[count]<C-d>` | `scroll.half_page_down` | Down by `scroll` lines, half the window when 0, the cursor moving as far; a count sets `scroll` first | `editor_scroll` |
| `[count]<C-u>` | `scroll.half_page_up` | Up by `scroll` lines, the cursor moving as far; a count sets `scroll` first | `editor_scroll` |
| `[count]<C-e>` | `scroll.line_down` | The view count lines down, the cursor staying on its line while it is shown | `editor_scroll` |
| `[count]<C-y>` | `scroll.line_up` | The view count lines up, the cursor staying on its line while it is shown | `editor_scroll` |
| `[count]zt` | `scroll.cursor_top` | The cursor line, or line count, at the top of the window, with `scrolloff` | `editor_scroll` |
| `[count]zz` | `scroll.cursor_middle` | The cursor line, or line count, in the middle of the window | `editor_scroll` |
| `[count]zb` | `scroll.cursor_bottom` | The cursor line, or line count, at the bottom of the window, with `scrolloff` | `editor_scroll` |

Differences from Neovim: the view never scrolls past the last line, so the window never shows filler rows after the end of a buffer longer than the window, and `<C-e>` and `<C-f>` stop at the last full window (`<C-f>` there moves the cursor to the last line, where Neovim's repeated `<C-f>` ends); `<C-b>` at the first line changes nothing instead of beeping; `scroll` is global, not local to the window, and `:set scroll` sets it for every window; `z<CR>`, `z.`, `z-`, `zh`, `zl`, `zs`, `ze`, `<S-Down>`, `<S-Up>`, and smooth scrolling are not implemented.

## Folding

Manual folds, Neovim's `foldmethod=manual`, kept per window: a split copies them and showing another buffer drops them, and they move with the lines edited above or inside them, a fold whose lines are all deleted going with them. A closed fold is drawn as one row, Neovim's default fold text `+--  N lines: text` (a dash more per nesting level, the first line's leading blanks removed and its tabs made spaces) filled with `·`; `j`, `k`, and the scrolling that keeps the cursor in view count it as one line, a cursor any other command (`G`, `gg`, a search, a mark) leaves inside it moves to its first line outside insert mode, and a linewise operator whose range starts or ends on one acts on all its lines, so `dd` deletes the fold and `2dd` the fold and the line after it. `o` and `O` on a closed fold open the new line below its last line or above its first, leaving the fold closed over its lines. Insert and replace mode open the closed folds holding the cursor, as Neovim's foldOpenCursor does when an insert session starts, and closing a window drops its folds.

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `zf{motion}`, `{Visual}zf` | `fold.create` | A closed fold over the lines the motion or the selection covers, the cursor on its first line; inside a fold it nests, sharing its first or last row included, and over one it holds it; crossing one it grows to hold it | `editor_folds` |
| `zo` | `fold.open` | Open the closed fold under the cursor; `E490: No fold found` without one | `editor_folds` |
| `zc` | `fold.close` | Close the innermost open fold under the cursor, the cursor going to its first line; `E490` without one | `editor_folds` |
| `za` | `fold.toggle` | Open the fold under the cursor when it is closed, else close it; `E490` without one | `editor_folds` |
| `zd` | `fold.delete` | Delete the fold under the cursor, a closed one first, keeping the folds nested in it; `E490` without one | `editor_folds` |
| `zE` | `fold.delete_all` | Delete every fold of the window | `editor_folds` |
| `zR` | `fold.open_all` | Open every fold of the window; no message without one | `editor_folds` |
| `zM` | `fold.close_all` | Close every fold of the window, the cursor going to the first line of the closed fold it is in; no message without one | `editor_folds` |
| `[count]zj` | `motion.fold_next` | The first line of the next fold, a closed fold counted as one fold, the deepest level that moves the cursor winning, count times; column 0, exclusive, a jump; no move where no fold is below | `editor_folds` |
| `[count]zk` | `motion.fold_previous` | The last line of the previous fold, counted as `zj` counts, count times; column 0, exclusive, a jump; no move where no fold is above | `editor_folds` |
| `[count][z` | `motion.fold_start` | The first line of the innermost open fold holding the cursor, or of the fold holding that one when already there, count times, stopping at a closed fold; column 0, exclusive, a jump | `editor_folds` |
| `[count]]z` | `motion.fold_end` | The last line of the innermost open fold holding the cursor, or of the fold holding that one when already there, count times, stopping at a closed fold; column 0, exclusive, a jump | `editor_folds` |

Differences from Neovim: `zF`, `zD`, `zO`, `zC`, `zA`, `zv`, `zx`, `zX`, `zn`, `zN`, `zi`, a count before `zo` and `zc`, `zo` and the other keys in visual mode, and every other fold method and fold option (`foldlevel`, `foldcolumn`, `foldtext`, `foldopen`, `foldclose`) are not implemented, nor yet `:fold`, `:foldopen`, and `:foldclose`; `zR` and `zM` set every fold open or closed, not `foldlevel`, and are not bound in visual mode; Neovim gives `zj` and `zk` no motion type of their own, an operator taking the last command's, where here they are exclusive charwise as `[z` and `]z` are; a fold row's text is drawn in `Folded` with no background of its own; search, `G`, and jumps do not open a fold but land on its first line; `H`, `M`, `L`, the scroll keys, and relative numbers count the lines of a closed fold; a charwise operator on a closed fold acts on its range only; folds are not kept for a buffer the window shows again.

## Tab pages

Each tab page holds its own window layout; from two tab pages their numbers stand at the right end of the buffer tabs row (Status bar and buffer tabs below).

| Keys | Action name | Behavior | Test |
| --- | --- | --- | --- |
| `[count]<C-PageDown>` | `tab.next` | Next tab page, wrapping; with a count, tab page count, or nothing when there is none | `editor_tabs`, `domain_keymap` |
| `[count]<C-PageUp>` | `tab.previous` | Count tab pages back, wrapping | `editor_tabs`, `domain_keymap` |
| `g<Tab>` | `tab.last_accessed` | The tab page current before the current one; nothing when it closed or there is none | `editor_tabs`, `domain_keymap` |
| `[count]gt`, `[count]gT` | `tabline.next`, `tabline.previous` | Under `option.gt buffers` (shipped): the next buffer tab, wrapping, with a count the count-th tab of the row or nothing when there is none, and count buffer tabs back, the tab page staying, `E37` for a modified buffer when `option.hidden` is off, as `:bn`, from the explorer acting on the file window as `:bn` does; under `option.gt tabpages` (without a configuration, Vim's) as `<C-PageDown>` and `<C-PageUp>` | `editor_tabs`, `domain_keymap` |
| `option.gt` | none | `buffers` or `tabpages`; `file:line: unknown gt mode WORD` for another word | `domain_options_config` |

Each tab page's number is a space, the number, and a space, the current one bold in `TabLineName` and the others in `TabLine`, with no accent fill; `gt` moves between the buffer tabs and the tab pages are the numbers at the right (`editor_tabs`, `adapters_tab_bar`).

Differences from Neovim: the top row lists buffers rather than tab pages, as bufferline plugins do, and a tab page shows only its number, so `gt` and `gT` follow the buffer tabs unless `option.gt tabpages` is set; `:tabm[ove]`, `:tabs`, and `:tabdo` arrive with later changes.

## Status bar and buffer tabs

One status bar on the row above the message row serves every window, as `laststatus=3`, and the top row lists the buffers, as the bufferline plugins do; the bar is not an option yet, the top row's showing is `option.showtabline`. Each segment has a space on each side and a segment that starts an independent group a cell more before it, so the pill and the file and the position and the percent are two cells apart and the other groups three, with no separator glyph; the file name and the position lead in bold `StatusLine`, and the folder before the name, the branch, the server's name, the file type, and the percent step back in `StatusLineDim`, the `PANEL_DIM` color (4.5:1 or more on the bar at every depth, the bar's own text color at 16 colors, where only the weight differs), the pill being the quiet fill of normal mode and a strong one for another mode, and the server's state shown by its name, an ellipsis while it starts, and the error glyph before the name of a crash, with no dot (`adapters_status_bar`, `domain_theme`).

| Part | Behavior | Test |
| --- | --- | --- |
| Mode pill | `NORMAL`, `INSERT`, `VISUAL`, `V-LINE`, `V-BLOCK`, `REPLACE`, `PENDING`, or `COMMAND` in `StatusLineModeNormal`, `Insert`, `Visual`, `Replace`, or `Command`, a fill of 9 cells (columns 0 to 8) for every mode, its name from column 1; priority 100 | `adapters_status_bar` |
| File | At column 11, two cells after the pill: the path, the scratch title, or `[No Name]`, and the `modified` icon when modified; the path's folder (everything up to its last `/`) in `StatusLineDim` and its last segment in `StatusLine`; priority 90, cut last | `adapters_status_bar`, `editor_screen` |
| Branch, diagnostics, `lsp` | Empty until git and language services fill them, then the branch after the `git` icon (40, the last of the right group's transient segments, so it holds its column) in `StatusLineDim`, the quiet text, cut to fit with a dim `…` before it goes, each count above zero after its icon in its `Diagnostic` group, `✖ 1  ▲ 1  ◆ 1` (a glyph and its number one apart, pairs two apart; 70, the current buffer's at the idle tick), and the server's name in `StatusLineDim` alone while ready, stopped, or untrusted, with a dim `…` (`...` in ascii) after it while starting or indexing, and after a crash the `error` icon of the set and the name in `StatusLineLspError` (bold red), no coloured dot in any state, a crash and an untrusted directory naming `crashed :LspRestart` or `untrusted :LspStart` after the name in the same group, indexing's percent left to the progress segment, the three on `StatusLine`'s background (the server's name 30) | `adapters_status_bar`, `editor_lsp` |
| Plugin segments | In the order first set, before the branch (a segment at the branch's priority 40 stands with it, after the others), each at its own priority, 10 for `set_status`, growing leftward | `adapters_status_bar`, `adapters_status_fields`, `editor_plugins` |
| Git branch | The `git_signs` plugin's segment at the branch's priority (40): the `git` icon, the branch of the working directory, and the `ahead` and `behind` icons with the counts against its upstream, each only above zero (`± main ↑1 ↓2`, `g main ^1 v2` under `option.icons ascii`), as the gitsigns status in a statusline plugin; refreshed when a buffer opens or is saved and when a window gains the focus, a focus with `.git`'s HEAD, branch ref, `packed-refs`, and `logs/HEAD` unchanged keeping it without running git; after a git command runs past 2 seconds no git runs until those change; nothing outside a repository, on a detached head, or without git | `editor_git_signs` |
| Git signs | The `git_signs` plugin's signs, as gitsigns.nvim's against HEAD: `git_added` (`▎`, `+` under ascii, green in `Added`) on a line added since HEAD, `git_changed` (`▎`, `~`, cyan in `Changed`) on each line of a run that replaced lines, and `git_deleted` (`▁`, `_`, red in `Removed`) on the line above removed lines, and `git_topdelete` (`▔`, `'`, in `Removed`) on the first line when they were at the top; from the buffer's text, unsaved edits included, against `git cat-file blob HEAD:./PATH`, placed on activation, open, save, and focus, not per keystroke, a focus with `.git` and the buffer's path unchanged reusing the text read, a renamed buffer reading its new path's; none for a file git does not hold or that is empty at HEAD, a text at HEAD over 65,532 bytes or holding a NUL, a buffer outside the working directory, or on a detached head; no hunk actions or index base | `editor_git_signs`, `plugins_git_signs_diff` |
| Progress | While long work runs (a language server's `$/progress`), its title and message (40 bytes), a dim `…`, and one spinner cell at the left of the right group, before the plugins' segments and the branch: the braille dots `⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏` in `StatusLineLspStarting` four a second, held on the first under `option.reducedmotion true`; `...` and `|/-\` under `option.icons ascii` and `NO_COLOR`, where all of it is in `StatusLine`; shown once the work has run 0.3 seconds and kept 0.5 seconds after it ends (50; the label goes first on a narrow bar and the spinner cell stays at 85) | `adapters_status_bar`, `adapters_language_gateway` |
| File type | The filetype when there is one and no server names it (20), in `StatusLineDim`; no encoding, carat reading only `utf-8` | `adapters_status_bar` |
| Position, percent | `row:col` (80) in `StatusLine`, right-aligned in a field of 7 cells ending at column cols - 7, and `N%` (55) in `StatusLineDim`, in a field of 3 cells ending at cols - 2, blank when the window shows no percent (a reading view shows `All`, `Top`, `Bot`, or `N%`) | `adapters_status_bar`, `adapters_status_fields`, `editor_screen` |
| Narrow bar | One order, the lowest priority first and the later of equals first: a plugin's segment, the file type, the server's name, the branch (cut, then gone), the progress label (its spinner cell staying), the percent, the counts, the position; the file is cut from the right and the pill never goes | `adapters_status_bar`, `adapters_status_fields` |
| Buffer tabs | Under `option.showtabline` 2 (shipped) always, under 1 from two listed file buffers or two tab pages, under 0 never: a tab per file buffer with its name and modified icon, no file icon and no separator glyph, the current window's in `TabLineSel` (bold on the editor's background, no accent fill, no gem), under 16 colors and NO_COLOR the row with no fill and every other name in `Normal`, the row starting at the editor's first column, after a left sidebar, whose width above it reads the project and branch (`carat · main`, a hyphen for the dot under ascii); the tabs that do not fit counted as ` <N ` and ` N> `; the tab-page numbers at the right end | `adapters_tab_bar`, `editor_tabs`, `adapters_frame_presenter`, `use_cases_arrange_view` |
| `option.showtabline` | 0, 1, or 2: the row never shows, shows only from two files or two tab pages, or always (default 2, as Neovim's `showtabline=2` that tabline plugins expect); a value out of range or a word is `file:line: option.showtabline takes a number from 0 to 2` and keeps the one before it; `:set showtabline=N` and `:set stal=N` set it, a value out of range being `E474` | `domain_options_config`, `editor_set_options`, `adapters_frame_presenter` |

Differences from Neovim: there is no `laststatus`, `statusline`, or `tabline` option, `showtabline` is read from `option.*` lines and `:set` and shows or hides the buffer tabs row, not a tab pages row, no winbar, and no per-window status line; tabs are not clickable and equal file names are not told apart; the encoding is always `utf-8` and never shown.

## File explorer

The built-in `explorer` plugin is Carat's own, not part of Neovim; its keys follow the conventions common to Neovim's tree plugins, such as nvim-tree and neo-tree, so they feel familiar, but they are not copied from any one of them. Every row is covered by `test/editor_explorer.rb`, and the tree model by `test/plugins_explorer.rb`.

| Keys | Where | Action name | Behavior |
| --- | --- | --- | --- |
| `<leader>e`, `:Explorer` | normal mode | `plugin.explorer.toggle` | Open the tree in the left sidebar slot (the right one with `plugin.explorer.side right`) at `plugin.explorer.width` (0, the default, is clamp(cols - 87, 24, 36) cells: 24 at 80 columns, 33 at 120, 36 at 160, plus the layout's edge cell) unless the slot's width option is set, focus it when it is open or its slot is hidden, close it when it is current |
| `:ExplorerFind` | command line | none | Open or focus the tree with the current file revealed and the cursor on it |
| `l` | tree | `plugin.explorer.open` | Open the file in the previously used file window, or expand the directory and leave an expanded one expanded |
| `h` | tree | `plugin.explorer.collapse` | Collapse the directory, or go to the parent's line |
| `<CR>`, `o` | tree | `plugin.explorer.toggle_dir` | Toggle the directory, or open the file in the previously used file window |
| `s`, `v`, `t` | tree | `plugin.explorer.open_split`, `open_vsplit`, `open_tab` | Open the file in a horizontal split, a vertical split, or a tab: a buffer tab under option.gt buffers, a tab page under option.gt tabpages, and with no file window beside the tree a file window as `l` opens |
| `a` | tree | `plugin.explorer.create` | Prompt for a name and create a file, or a directory when it ends with `/`, in the entry's directory |
| `r` | tree | `plugin.explorer.rename` | Prompt for a new name, starting from the current one, and rename in place |
| `d` | tree | `plugin.explorer.delete` | Ask `Delete name? (y/n)` and delete a file or an empty directory |
| `R`, `H` | tree | `plugin.explorer.refresh`, `toggle_hidden` | List again from disk; show or hide dot files |
| `-`, `C` | tree | `plugin.explorer.root_up`, `set_root` | Root up one directory; root at the directory under the cursor |
| `q`, `?` | tree | `plugin.explorer.close`, `help` | Close the tree; show the keys in the message row |

`j`, `k`, `gg`, `G`, counts, `<C-w>` commands, and `:` work in the tree as in any window. The tree's first row is its slot's header, and `<leader>ls` hides and shows it with its cursor (Layout slots). The tree keeps its width on `<C-w>=` and on resizes, and `:q` in it closes only the tree. Not implemented: copy, cut, and paste of files, bookmarks, git status, recursive delete, trash, and live updates when files change outside the editor.

### The file tree

Each tab page has a left and a right sidebar and a bottom panel. A plugin's view opens in one of them; the left sidebar is headed by the project and branch (`carat · main`) on the buffer tabs row, or on its first row when no tabs row shows, and by a header row naming its views once it holds two, the other slots keeping a header row naming theirs; the buffer tabs start at the editor's first column, after the left sidebar, with no file icon and no separator glyph between them, two blank cells apart, a dim parent folder before the name while another tab has the same name (`a/x.rb` beside `b/x.rb`), the current tab bold on the editor's background and the current tab-page number, winbar name, and shown view bold with no accent fill (at 16 colors and under NO_COLOR the row has no fill); a sidebar is drawn on a darker background than the editor and no separator glyph stands where it meets the editor (the glyph stays under NO_COLOR and at 16 colors, where the backgrounds do not show the edge), while two editor windows side by side keep their `│` line, and its rows below its text are blank, not `~`; a sidebar keeps its width and the panel its height when windows are equalized, and `<leader>ls`, `<leader>lr`, and `<leader>lp` hide and show them.

With two or more file windows each shows a winbar on its first row: its file's path and, when the language server offers document symbols, the class and method the cursor is in, as `a.rb › Foo › bar` (`a.rb > Foo > bar` under `option.icons ascii`), the path and the outer names dimmed and the innermost name, or the path when there is none, on the accent the selected buffer tab shares in the current window. `option.breadcrumbs always` shows it on a single window too and `never` turns it off. The selected buffer tab reads by its accent background and bold, with no gem. Every tab ends in a thin `│` (`|`).

`<leader>e` (Space, then `e`) or `:Explorer` opens a file tree in the left sidebar, 30 columns wide, rooted at the directory you started Carat in (the tab row above names it, so the tree starts at its entries), with the current file revealed and its row drawn as a full-width highlight with a bar at its left edge; the same key focuses the tree when it is open and closes it when it is focused. `:ExplorerFind` reveals the current file in the tree. Inside the tree:

- `<CR>` or `l` opens a file in the window you came from; on a directory `<CR>` and `o` toggle it, `l` expands it, and `h` collapses it or goes to the parent (a top-level entry has none).
- `s`, `v`, and `t` open the file in a horizontal split, a vertical split, or a new tab page.
- `a` creates a file next to the entry, or a directory when the name ends with `/`; `r` renames; `d` deletes a file or an empty directory after asking `y` or `n`. The name is typed on the command line, Enter confirms, Escape cancels.
- `R` refreshes, `H` shows dot files, `-` moves the root up, `C` makes the directory under the cursor the root, `q` closes the tree, and `?` shows these keys.
- `j`, `k`, `gg`, `G`, and the `<C-w>` commands work as in any window; `:q` in the last file window quits even while the tree is open.

Inside a git repository under a root of `language.trusted_roots` the tree shows each changed file's state in the last cell of its row, `M` in cyan for a modified file, `A` in green for an added one, `?` dim for an untracked one, and `D` in red for a deleted one, and a dot in cyan after a folder holding a change at any depth; a name holding a control or an invisible format character shows `!` there. The state is read from git as tasks, when the tree opens, refreshes, or takes a new root, so keys and frames keep running while git answers, and a repository whose own configuration sets a filter driver shows none, since git would run it.

The tree draws its folders and file types with the icons of Icons and Nerd Fonts, so it reads well with or without a Nerd Font. Its options live in your configuration:

```
plugin.explorer.width 0
plugin.explorer.side left
plugin.explorer.show_hidden false
plugin.explorer.ignore .git build tmp
```

`side` is `left` or `right`, `show_hidden` lists names starting with a dot from the start, and `ignore` names entries the tree never lists. Add `plugin.explorer.enabled false` to turn the tree off, and bind `<leader>e` to something else, or to `none`, to free the key.

## File finder

The built-in `finder` plugin is Carat's own, not part of Neovim; its keys follow the conventions of Neovim's fuzzy finders, such as telescope and fzf-lua. Every row is covered by `test/editor_finder.rb` (the word under the cursor also by `test/plugins_finder_matcher.rb`), and the ranking by `test/plugins_finder_matcher.rb`.

| Keys | Where | Action name | Behavior |
| --- | --- | --- | --- |
| `<leader>ff`, `<C-p>` | normal mode | `plugin.finder.open` | List the files below the working directory, without the names of `plugin.finder.ignore` (`.git build tmp`), links leading out of it, or the inside of linked directories, in a float titled `Files N/M` whose first row is the query, the `> ` prompt and the typed text with the bar cursor in it, the command-line row blank |
| `<leader>fb` | normal mode | `plugin.finder.buffers` | The same picker over the listed file buffers in `:ls` order, scratch and unnamed buffers left out, titled `Buffers N/M` |
| `<leader>fr` | normal mode | `plugin.finder.recent` | The same picker over the recent files, most recent first, titled `Recent N/M`: every file shown in a window since the editor started, kept after `:bd`, at most 100, for this run only (no shada `oldfiles`) |
| `<leader>fR` | normal mode | `plugin.finder.resume` | Open the last picker closed again with its typed text, its list read again, and its highlight (on the last row when fewer match); `No search to resume` before any |
| `<leader>fw` | normal mode | `plugin.finder.word` | Open the grep picker with the word under the cursor typed on its prompt (letters, digits, underscores, and multi-byte characters around the cursor), the empty prompt when the cursor is on a blank, past the end of a line, or in an empty buffer |
| typed text | finder | none | Filter by a match of the path ignoring case, best first: the text (or each space-separated term, in any order) as a substring of the path, or as initials (a few runs each after the first at a word start), never scattered letters; a substring ranks above initials, the file name above a directory, a shorter path breaks a tie; when nothing matches the list reads `No matches  Esc close`, dim in `PmenuExtra`, starting on the list's text column (the grep picker's hint too) |
| `<C-n>`, `<Down>`, `<C-p>`, `<Up>` | finder | `plugin.finder.next`, `previous` | Move the highlight, stopping at the ends |
| `<CR>` | finder | none | Open the highlighted file in the editing window and close the finder; with no match the finder stays open on the typed text, so it can be corrected |
| `<C-x>`, `<C-s>`, `<C-v>`, `<C-t>` | finder | `plugin.finder.open_split`, `open_vsplit`, `open_tab` | Open the highlighted file in a horizontal split, a vertical split, or a tab: a buffer tab under option.gt buffers, a tab page under option.gt tabpages |
| `<C-g>` | finder | `plugin.finder.switch` | Close the picker and open the file picker from the grep picker, or the grep picker from the file, buffer, or recent picker, on the text typed so far, the highlight on the first row |
| `<Esc>`, `<BS>` on the empty prompt | finder | none | Close the finder and open nothing |
| none | finder, 100 columns or more | none | Preview the first rows of the highlighted file in a second float titled with its path, its text starting 4 cells after the joint with the bar column empty, the column the grep preview's text has (`editor_float_inset_preview`) |

## Syntax highlighting

The filetype of a buffer comes from its name (`ruby` for `.rb`, `.rake`, `.gemspec`, `.ru`, `Gemfile`, `Rakefile`, `config.ru`) or from a `#!` line naming `ruby`, directly or through `env` (`domain_filetype`). A plugin that declares the filetype tokenizes it, the built-in `ruby` plugin for Ruby (`plugins_ruby`), and the visible rows are drawn in Neovim's standard groups (`Comment`, `String`, `Type`, ...) colored by the theme (`editor_syntax`, `adapters_screen_presenter`). Differences from Neovim: there are no syntax files, `:highlight`, or `syntax sync` options; a tokenizer works line by line with an integer state, so a construct the Ruby plugin cannot encode (a third nested string or heredoc at the end of a line) is highlighted less precisely after it; the colors come from the options of Themes below, which `:colo[rscheme]` and `:set` change while the editor runs.

### Highlighting and themes

Carat highlights the files whose filetype a plugin tokenizes; the built-in `ruby` plugin covers Ruby: `.rb`, `.rake`, `.gemspec`, and `.ru` files, `Gemfile`, `Rakefile`, `config.ru`, and any file whose first line is a `ruby` shebang. Comments and their `TODO`s, keywords, definitions, constants, variables, symbols, numbers, strings with escapes and nested interpolation, percent literals, heredocs, and regular expressions get Neovim's standard highlight groups, and a construct that spans lines keeps its color on the lines that follow. Only the rows on the screen and the rows above them are ever tokenized, so a large file opens as fast as a plain one, and an edit re-highlights only until the colors after it are the same as before.

- `:syntax off` draws every buffer plain and `:syntax on` brings the colors back.
- `:set filetype=ruby` (or `:set ft=ruby`) highlights the current buffer as Ruby, `:set syntax=OFF` turns one buffer plain, and `:set ft?` shows the filetype.

The colors come from a palette, chosen by the `option.theme` line of the configuration: Carat's own `carat-dark`, the default, and `carat-light`, one family drawn as `carat-light` when the terminal reports a light background (OSC 11) and `carat-dark` when it reports a dark one, `carat-blue`, the blue palettes they were, kept as a theme of its own and picked the same way, or the other editors' `one_dark` and `dark_plus` (Visual Studio Code's Dark+) for a dark terminal and `one_light` and `light_plus` for a light one. `:colorscheme one_dark` (`:colo`, `<Tab>` completing the names) or `:set theme=one_dark` switches the palette while the editor runs, every color drawn again at once, `:colorscheme` alone shows its name, and `:set bg=terminal` switches the background. Each palette has its own syntax colors and colors the status bar and its mode pill, the file name and the position leading in bold while the file's folder, the branch, the server's name, the file type, and the percent step back in a quiet color of the bar's own that reads at 4.5:1 at every color depth, the groups of the bar three cells apart, the language server's segment and the diagnostics counts drawn on the bar's own background and readable there at 16 colors too, the buffer tabs, the line numbers, the selection, the search matches, the messages, and the file tree's icons as well, and every text color in it is readable on its background and on the cursor line at WCAG AA contrast. Carat's two palettes frame floats in a border color of their own that stays out of the text's way, draw the search matches on a soft tint, and keep their panels apart from the background at 256 colors; the command line's mode pill is cyan in every palette. Each sign takes its kind's color: an error red, a warning yellow, and git's added, changed, and deleted lines green, cyan, and red. By default the palette paints its own background under every cell, the cleared screen included, which needs a terminal that clears with the current background color, as most do; `option.background terminal` keeps the terminal's own background instead. In the bottom row an error shows an icon, its code in bold red, and its text, any other message and the command line's prompt and pending keys are dim, and insert and visual modes leave the row blank, since the status bar's pill shows the mode.

```
option.theme light_plus
option.background terminal
```

Carat writes 24-bit colors when the terminal sets `COLORTERM` to `truecolor` or `24bit` (most modern terminals do), the 256-color palette otherwise, and the 16 basic colors when `TERM` names a terminal that has only those, such as the Linux console (`linux`). To turn the Ruby highlighting off, add the line `plugin.ruby.enabled false`.

## Themes

The editor knows 77 UI groups: Neovim's 40 by its names (`Normal`, `LineNr`, `StatusLine`, ... `CursorLine`, `Pmenu`, `NormalFloat`, `DiffAdd`, `DiagnosticError`, ...), the thirty syntax groups, thirteen file-icon groups named as nvim-web-devicons names them (`DevIconRb`, ...; the explorer's icons are drawn in them), and thirteen markup groups, six named as Neovim's tree-sitter captures (`@markup.heading`, ...) and seven the reading view's tones (`@markup.heading.title`, ..., and `@markup.quote`, dim and italic); the status bar's twelve (its mode pills, its language server slot, and its diagnostics counts, all on the bar's background but the pills, readable there at 16 colors under xterm's default colors too) and the indent guides' two, `IblIndent` and `IblScope` as indent-blankline names them, follow Neovim's 40, then `FloatTitle`, Neovim's popup menu groups `PmenuMatch`, `PmenuMatchSel`, `PmenuExtra`, and `PmenuExtraSel`, Neovim's `Added`, `Changed`, and `Removed`, `LineNrFifth`, the group of every fifth relative number, `MsgDim`, the dim group of the command line's prompt and pending keys and of an information message, Neovim's `Folded`, the dim group of a closed fold's row, its text in it at every depth, under `option.icons ascii`, and under `NO_COLOR` (`adapters_frame_presenter`), `PmenuMarkSel` and `PmenuLabelSel`, the bar `▎` and the bold label of a selected list row on the selection, reverse and bold at 16 colors, the bar in the `MARK` role held to 3:1 (`domain_theme`, `editor_finder`), and `StatusLineDim`, the bar's quiet text in the `PANEL_DIM` role on the bar's background, readable at 4.5:1 in every palette at 24 bits, 256 colors, and 16 colors (`domain_theme`), `DiagnosticUnderline`, the text color underlined on the terminal's own background at every depth, which underlines the code of another line's error or warning from the diagnostic's column, the cursor line's message after its code being `MsgDim` and cut with `…` at the window's edge, or at `cols - 2` when the window reaches the last column (`editor_lsp`), `StartGemLeft` and `StartGemRight`, the start screen's half-block cells where the gem's crown meets its pavilion, `Function` over `Keyword` and `Keyword` over `Function`, which carry no text (`domain_theme`, `editor_start_screen`), and `SidebarProject`, `SidebarDot`, and `SidebarBranch`, the sidebar head's project name in the text color, its dot in the faint color, and its branch in the dim color, none with a background of its own, which also draw a slot's view titles, the shown one in `SidebarProject` and the others in `SidebarBranch` (`adapters_tab_bar`, `domain_theme`). `StartSparkle` and `Shadow` follow them: the start screen's sparkle in the accent (`MARK`) with no background of its own, and the depth step under modal floats, `SHADOW_FG` on `SHADOW`, shown at 24 bits and 256 colors and off at 16 colors (`domain_theme_groups`, `editor_start_screen`). Each sign is drawn in the group of its icon, as Neovim's `DiagnosticSign*` groups link to the diagnostic groups and gitsigns.nvim's to `Added`, `Changed`, and `Removed`: `error` red in `DiagnosticError`, `warning` yellow in `DiagnosticWarn`, `info` in `DiagnosticInfo`, `hint` in `DiagnosticHint`, the git signs green, cyan, and red, any other icon and the empty sign cells in `SignColumn` (`adapters_frame_presenter`, `domain_theme`). The sign column of an editing window is always there and one cell wide, as Neovim draws `signcolumn=yes:1`, where its default `auto` takes two, so the code starts at x + 6 and the first sign shifts nothing; a plugin's scratch buffer has it only while it has signs (`adapters_frame_presenter`). Every shipped palette meets WCAG AA on its own background and on its cursor line, 4.5:1 for text and 3:1 for decorations (the line numbers among them), at 24-bit and at 256 colors, but for the indent guides of carat-dark and carat-light and `Whitespace`, which takes their color, which recede below `Comment` instead, and their `FloatBorder`, its own border color (#55493f, #d2c6b6) kept at least 1.3:1 from the float's background (`domain_theme`). Carat's palettes draw `Search` on a soft tint (#5e4829, #f4dfa4) in a text color of its own and `CurSearch` strong and bold; carat-light's selection is #dec5b1 and its floats #fffdf9, its inactive bar #efe9df; at 256 colors carat-dark's panels are index 233, apart from the background's 234. The command pill, which the query pickers' prompts draw too, is cyan in every palette (`domain_theme`). At 256 colors a palette may give its own index where the nearest one would lose contrast or hue; at 16 colors a group may use an attribute in place of a color the basic set lacks, reverse video for the selection and a menu's selected row and underline for the cursor line (`adapters_screen_presenter`).

| Option | Values | Effect | Problem | Tests |
| --- | --- | --- | --- | --- |
| `option.theme` | Carat's own `carat-dark` (default) and `carat-light`, then `carat-blue`, `one_dark`, `one_light`, `dark_plus`, `light_plus` | The palette every group takes its colors from, each with its own syntax colors; the carat palettes follow the background the terminal reports, the others are drawn as named | `file:line: unknown theme x` | `domain_theme`, `domain_theme_background`, `domain_theme_blue`, `adapters_screen_presenter`, `editor_colorscheme` |
| `option.background` | `theme` (default), `terminal` | `terminal` leaves `Normal` and the background to the terminal; `theme`, the default, paints the palette's background and text color under every cell, the cleared screen and scrolled-in rows included, which needs a terminal with background color erase | `file:line: unknown background x` | `domain_theme`, `adapters_screen_presenter`, `editor_screen`, `editor_colorscheme` |

Differences from Neovim: `background` in Neovim names `dark` or `light` and lets a color scheme choose; Carat's names who paints the background, since `theme` chooses the palette. Both change while the editor runs, with `:set theme=x` and `:set bg=x` or with `:colo[rscheme] x` for the palette, the next frame drawn in full in the new colors at the terminal's depth; `:colorscheme` names only a shipped palette, there being no color scheme files, and ignores a bang, which Neovim refuses with `E477`; there is no `:highlight`.

## Cursor line and cursor shape

With `cursorline` on, the cursor's line in the current window is drawn over `CursorLine` from the window's left edge, the sign column, number, and gap included, to its right edge, each cell keeping its group's color and a group with a background of its own (the selection, search matches) keeping it, the number in `CursorLineNr`, bold; the other numbers are `LineNr` (faint), and with `relativenumber` every fifth is `LineNrFifth` (dim, a theme's own dim color, so the marker needs 256 colors: at 16 colors and under `NO_COLOR` it looks like the others); at 16 colors the line is underlined (`adapters_frame_presenter`, `adapters_screen_presenter`). Text on the cursor line keeps 3:1 contrast in every palette, as on the selection (`domain_theme`). The cursor is a steady block in normal, visual, and operator-pending mode, a bar in insert mode, on the command line, and at the hit-enter question, which every query prompt shares, an underline in replace mode, and no cursor on the start screen; leaving the editor by any path, `SIGINT` and `SIGTERM` included, gives the terminal its own cursor shape back (`DECSCUSR` 0) and shows the cursor (`adapters_screen_presenter`, `smoke_editor`).

| Option | Values | Effect | Problem | Tests |
| --- | --- | --- | --- | --- |
| `option.cursorline`, `:set cursorline` (`cul`) | `false` (Neovim's default), `true` (shipped) | Draws the cursor line of the current window | `file:line: option.cursorline takes true or false` | `adapters_frame_presenter`, `domain_options_config`, `editor_search` |

Differences from Neovim: `cursorline` is global and drawn in the current window only, where Neovim's is window-local and drawn in every window that sets it; there is no `cursorlineopt` or `CursorLineSign`; the shapes are fixed, with no `guicursor`, and an operator waits with the block cursor, where Neovim's default shows an underline; replace mode itself (`R`) arrives with a later change.

### The cursor and the terminal

The cursor is a block in normal mode, a bar in insert mode, on the command line, and at the hit-enter question, an underline in replace mode, and no cursor on the start screen, and the current window highlights the cursor's line, its gutter included (`option.cursorline false` or `:set nocul` turns it off). However carat ends, `:q`, a signal, or an error, the terminal gets its own cursor shape and its main screen back.

## Indent guides

Neovim draws no indent guides; Carat draws them as the indent-blankline plugin does, by indentation alone. With `indentguides` `true`, a file window draws the guide character at each `shiftwidth` level of a line's leading whitespace, in `IblIndent`, and the guide of the cursor's block as a solid `│` (`|` with `option.icons ascii`) in `IblScope`; `scope`, the shipped value, draws that solid guide alone and no `IblIndent` guide. Each palette colors the two groups with roles of its own: carat-dark #3b352f and #5a5148, carat-light #e4ddd2 and #c9bdad, where at 24-bit and 256 colors `IblIndent` is fainter than `IblScope` and `IblScope` fainter than `Comment`, on the background and the cursor line, each at least 1.1:1; at 16 colors both are basic color 8 and the scope guide is told apart by its solid glyph; the other palettes hold both to the decorations' 3:1, on the cursor line too (`domain_theme`). Each case is a row of the table in `adapters_indent_guides`.

| Case | Effect | Tests |
| --- | --- | --- |
| Levels | A guide at every multiple of `shiftwidth` before a line's first non-blank, `tabstop` when `shiftwidth` is 0, a tab counted to the next multiple of `tabstop` | `adapters_indent_guides` |
| Scrolled sideways | The guides move with the window's horizontal scroll | `adapters_indent_guides` |
| Blank lines | A blank or whitespace-only line shows the guides of the smaller of the nearest non-blank lines' indents above and below, none past 1000 lines or the buffer's ends | `adapters_indent_guides` |
| The cursor's block | In the current window, the guide at the deepest level below the cursor line's indent, over the rows around it indented past that level, is in `IblScope`, drawn as a solid `│`, `|` with `option.icons ascii`; on a line of no indent none is | `adapters_indent_guides` |
| Cursor line | The guides on the cursor line take the cursor-line layer of their groups | `adapters_indent_guides` |
| Windows | File windows only: a plugin's window, a float, and the start screen show none | `adapters_indent_guides` |

| Option | Values | Effect | Problem | Tests |
| --- | --- | --- | --- | --- |
| `option.indentguides` | `true`, `false`, or `scope`; `false` (fresh options, as Neovim), `scope` (shipped) | `true` draws every guide, `scope` only the guide of the cursor's block, `false` none | `file:line: option.indentguides takes true, false, or scope` | `domain_options_config`, `adapters_indent_guides` |
| `option.indentguides.char` | One character one column wide, not a control; `┊` by default | The guide character; with `option.icons ascii` one outside ASCII is drawn as `\|` | `file:line: option.indentguides.char takes one character one column wide` | `domain_options_config`, `adapters_indent_guides` |

Differences from indent-blankline: the cursor's block is found by indentation, not by tree-sitter scope, and only in the current window; there is one color for every level but the cursor's block, whose glyph is fixed; the options are read at startup, with no `:set` or `:IBLToggle`.

## Whitespace marks

With Neovim's `list` on, a file window draws the marks of `listchars` over a row's text cells in `Whitespace`, which takes the indent guides' color so the marks never compete with the text: carat-dark #3b352f, carat-light #e4ddd2, basic color 8 at 16 colors, and `IblIndent`'s color in the other palettes, where it keeps the decorations' 3:1 (`domain_theme`). Under `NO_COLOR` the mark characters still show. Each case is a row of the table in `adapters_whitespace_marks`.

| Case | Effect | Tests |
| --- | --- | --- |
| Tab | The `tab` mark's first character on a tab's first cell, its second on the cells after, its third, when given, on the last cell, alone on a one-cell tab (`tab:<->` shows `<-->` and `>`) | `adapters_whitespace_marks` |
| Trailing spaces | The `trail` mark on each space after the line's last other character, every space of a line of spaces | `adapters_whitespace_marks` |
| No-break spaces | The `nbsp` mark on each U+00A0 and U+202F | `adapters_whitespace_marks` |
| Scrolled sideways | Only the visible cells of a tab or the trailing spaces show their marks | `adapters_whitespace_marks` |
| Over a guide | A tab's mark shows over an indent guide in its cell, as indent-blankline draws a tab's `listchars`; the matches and the selection color a mark as they color text | `adapters_whitespace_marks` |
| Not drawn | Plugin windows, floats, and the row of a closed fold draw no marks | `adapters_whitespace_marks` |

| Option | Values | Effect | Problem | Tests |
| --- | --- | --- | --- | --- |
| `option.list` | `false` (fresh options and shipped, as Neovim), `true` | Draws the marks | `file:line: option.list takes true or false` | `domain_options_config`, `adapters_whitespace_marks` |
| `option.listchars` | Comma-separated `tab:xy[z]`, `trail:x`, `nbsp:x`, each character one column wide and not a control, a later item of a key winning, `""` for none; Neovim's `tab:> ,trail:-,nbsp:+` in fresh options, `"tab:→ ,trail:·,nbsp:␣"` shipped | The marks; a key left out draws none; with `option.icons ascii` a mark outside ASCII is Neovim's `>` (a blank for the tab's middle), `-`, or `+` | `file:line: option.listchars takes tab:xy, trail:x, and nbsp:x, comma-separated, each one column wide` | `domain_options_config`, `adapters_whitespace_marks` |

Differences from Neovim: `listchars` takes only `tab`, `trail`, and `nbsp`, refusing `space`, `lead`, `leadmultispace`, `multispace`, `eol`, `extends`, `precedes`, and `conceal`; with `list` on and no `tab` item a tab shows blanks, where Neovim shows `^I`; `list` is global, where Neovim's is window-local; both are read from the configuration and set by `:set` (`:set list`, `:set lcs=tab:>-`), and the marks follow `option.icons ascii` rather than a second switch.

## Start screen

Started with no argument or on a directory, Carat shows a start screen over the empty buffer in place of Neovim's intro message: a point, the gem's table, crown, and pavilion, a sparkle at its top, and then `c a r a t`, the version under it, and six key hints in two columns, six frames 0.125 s apart, the last staying until a key, which ends the screen and is handled as usual (`editor_start_screen`, every frame in its snapshot).

| Option | Values | Effect | Problem | Tests |
| --- | --- | --- | --- | --- |
| `option.startscreen` | `true` (default), `false` | Whether the start screen shows; off, the editor starts on the empty buffer and a directory argument is refused as by `:e` | `file:line: option.startscreen takes true or false` | `editor_start_screen`, `domain_options_config` |
| `option.reducedmotion` | `false` (default), `true` | Shows the last frame at once, with no animation | `file:line: option.reducedmotion takes true or false` | `editor_start_screen`, `domain_options_config` |
| `NO_COLOR` (environment) | set and not empty | The start screen in ASCII glyphs and the `Normal` group; the rest of the editor keeps the theme | none | `editor_start_screen` |

The gem takes the theme's `Operator`, `Function`, and `Keyword` colors, the point `Type`, the sparkle `StartSparkle` (the accent), the wordmark `Title`, the version `MsgDim`, and the hints `Special` and `Comment`. A window smaller than 40 columns or 16 rows shows only the wordmark. Differences from Neovim: there is no `:intro`, and the intro's `shortmess` flag `I` is `option.startscreen`; `:set reducedmotion` changes the progress spinner at once, while `startscreen`, read only at startup, answers `Not implemented: :set startscreen live` to a form that would change it.

### Starting

`carat FILE` opens a file, or starts a new one when nothing is there. `carat` with no argument, or with a directory, starts on an empty buffer and shows the start screen: a gem drawn in half blocks forms from a point in about 0.6 seconds (the triangles at 16 colors), a sparkle lights its top, and `c a r a t` appears with the version and the keys to insert text, open a file, and quit, and to open the palette, the explorer, and the buffer list, in two columns. Any key ends it and does what it always does. `option.startscreen false` turns it off, `option.reducedmotion true` shows the finished picture without the animation, a terminal too small for the gem shows only the wordmark, and with the `NO_COLOR` environment variable set the picture is drawn in plain ASCII without colors of its own.

## Layout slots

Carat's own, in place of the sidebar and panel plugins Neovim users add. Each tab page has a left and a right sidebar slot and a bottom panel slot; a plugin's view (the explorer's tree, a test plugin's lists) opens in the slot its side names, and a slot shows one view at a time in one window, a view opened in a slot with a window taking that window and the view shown before let go. The sidebars span the tab page's height at its edges and keep their width; the panel spans the width between them above the status bar and keeps its height. Each slot window's first row is a header listing the titles of the views opened in it, the shown one bold in `TabLineName`, the others in `TabLine`, the rest in `TabLineFill`; the left sidebar's header row stays only while it holds two views or no buffer tabs row shows, and with one view reads the project and branch instead of a title (`carat · main`, the project bright, the dot faint, the branch dim, on the sidebar's layer, with the buffer tabs row showing the same over the sidebar's width); the rows of a sidebar window below its text are blank, not `~`. A slot window closed by `:q`, `<C-w>c`, or its plugin, or one that took a file, empties the slot (`editor_slots`, `editor_plugins`, `domain_slot`, `domain_layout`).

| Keys or line | Action name | Behavior | Problem | Tests |
| --- | --- | --- | --- | --- |
| left sidebar | none | A view at side `left`, such as the explorer, at the tab page's left edge, full height | `E36: Not enough room` | `editor_slots`, `editor_plugins`, `domain_layout` |
| right sidebar | none | A view at side `right` at the right edge, full height | `E36: Not enough room` | `editor_plugins`, `domain_layout` |
| bottom panel | none | A view at side `bottom` (plugin API 2.4) across the bottom between the sidebars | `E36: Not enough room` | `editor_plugins`, `domain_layout` |
| `option.layout.left_width`, `option.layout.right_width` | none | The sidebar's width in columns, 0 to 500, 0 by default: 0 keeps the width the view asks for (`plugin.explorer.width`, itself 0 for clamp(cols - 87, 24, 36) cells) | `file:line: option.layout.left_width takes a number from 0 to 500` | `editor_slots`, `editor_plugins`, `domain_options_config` |
| `option.layout.panel_height` | none | The panel's height in rows, header and status row included, 0 to 500, 0 by default keeping the view's | `file:line: option.layout.panel_height takes a number from 0 to 500` | `editor_plugins`, `domain_options_config` |
| `<leader>ls` | `layout.toggle_sidebar` | Hide the left sidebar, its view and cursor kept, another window current if it was; again, show it with its size, the focus staying; its plugin opening the view shows it too | `No view in the left sidebar`; `E444: Cannot close last window` | `editor_slots` |
| `<leader>lr` | `layout.toggle_right_sidebar` | The same for the right sidebar | `No view in the right sidebar` | `editor_slots` |
| `<leader>lp` | `layout.toggle_panel` | The same for the panel | `No view in the panel` | `editor_slots`, `editor_plugins` |

Not implemented: choosing a view from the header, moving a view between slots, resizing a slot with keys, and a core view for the panel.

## Breadcrumbs

In place of Neovim's `winbar` option and the breadcrumb plugins (such as nvim-navic) Neovim users add. Each file window, a window showing a buffer that is not a plugin's scratch buffer, gives its first row to a winbar: one space, the buffer's path (the scratch title or `[No Name]`), and, when the language server of the current window's buffer offers `documentSymbolProvider` and its answer for that buffer is held, ` > ` and each symbol whose range holds the window's cursor row, outermost first; every name in `TabLine` but the current window's last one, its innermost symbol or else its path, bold in `TabLineName`, the rest of the row in `TabLineFill`. Slot and plugin windows show none and are not counted; a window of one text row keeps its row; a split count still gives the new window that many text rows under its winbar.

| Keys or line | Action name | Behavior | Problem | Tests |
| --- | --- | --- | --- | --- |
| one file window | none | No winbar under `auto` | none | `editor_breadcrumbs` |
| two or more file windows | none | A winbar on each file window under `auto`, gone again when one is left | none | `editor_breadcrumbs`, `editor_cmdline`, `editor_plugins` |
| `option.breadcrumbs` | none | `auto` (default), `always` (every file window), or `never` | `file:line: unknown breadcrumbs mode WORD` | `editor_breadcrumbs`, `domain_options_config` |
| symbol path | none | The symbols spanning the cursor row, from a hierarchical or flat answer, at most 500 symbols, 8 levels, names without control characters and cut to 40 bytes; a window on another buffer shows its path only | none | `editor_breadcrumbs` |
| symbol requests | none | `textDocument/documentSymbol` at an idle tick, only while a winbar shows, once per text of the current window's buffer, one in flight; an edit meanwhile is asked after the answer; unanswered for two seconds it is cancelled and its late answer dropped; a key never waits for one | none | `editor_breadcrumbs` |

Differences from Neovim: Neovim's `winbar` is an empty statusline format by default and shows nothing; Carat's has no format, is read from `option.breadcrumbs` and `:set breadcrumbs`, and shows no symbol kinds or icons. Not implemented: picking a symbol from the winbar, and symbols for a buffer other than the current window's until it becomes current.

## Key hints and command palette

Carat's own, in place of the which-key and command palette plugins Neovim users add. Keys that only begin bindings (the leader, `g`, `z`, `<C-w>`), left with no key for `option.keyhints.delay` milliseconds, show a bordered panel centered at the bottom titled with the keys and their group name, one row per next key: its action's description, a group's name, the first segment shared by the actions under an unnamed prefix (`group` when they share none), or the keys a remap replays, in columns when taller than the screen. The next key closes it and is handled as usual. A prefix that is bound itself shows no hints, as `timeoutlen` resolves it; a prefix that only configured bindings begin waits at most `timeoutlen` unless these hints open first, and with `option.keyhints.delay` at 0 it is dropped after `timeoutlen`; insert and command-line modes show none (`editor_key_hints`, `domain_keymap`).

| Keys or line | Action name | Behavior | Problem | Tests |
| --- | --- | --- | --- | --- |
| `option.keyhints.delay` | none | Milliseconds before the hints, 0 to 10000, 300 by default; 0 turns them off | `file:line: option.keyhints.delay takes a number from 0 to 10000` | `editor_key_hints`, `domain_options_config` |
| `keymap.group <keys> <name>` | none | Names a normal-mode prefix in the hints, a later line winning; read from a project file too, as it binds nothing; the defaults name `<leader>w` windows, `q` quit, `f` files, `b` buffers, `d` docs, `l` layout, `g` goto, `z` view, `<C-w>` window | `file:line: keymap.group takes keys and a name` | `editor_key_hints`, `domain_keymap` |
| `<leader>p`, `<F1>` | `palette.open` | A float titled `Commands N/M` (N matching, M listed) whose first row is the query, the `> ` prompt and the typed text with the bar cursor in it and the command-line row blank (on a screen with no room for a list row the `> ` prompt stays on the command line), then every core action, enabled plugin action, and ex command (`:` and its full name), each row, after the bar column (`▎` on the selected row) and a space, so its text starts where the typed text does (4 cells after the left border, `editor_float_inset_palette`), its description first, with no id column (the name of the selected row is the float's footer, task 5.3), then two cells and its first normal-mode key in the last 12 cells, a text too long for its column cut at a character and ended with `…` (`>` under `option.icons ascii`), a control key in caret notation (`^Ws`); typing filters by the completion popup's fuzzy match over the name and description (a leading `:` ignored), the matched characters of the description drawn in `PmenuMatch` (`PmenuMatchSel` on the selected row), "No match" when none; `<C-n>` and `<C-p>` move the selection; Enter runs it, an action as its key would (an operator then waits for its motion), an ex command as typed after `:`; Esc closes | none | `editor_palette`, `use_cases_actions` |

Differences from Neovim: Neovim's `F1` opens `:help`, which Carat does not have.

### Leader keys

The leader is Space. Its keys come in groups named by their first letter, and each group key waits for the next key however long it takes; Escape cancels it.

- `<leader>w` windows: `ws` split, `wv` split vertically, `wh` `wj` `wk` `wl` go to the window left, below, above, or right, `wc` close, `wo` keep only this one; a count works as with `<C-w>`.
- `<leader>q` quit: `qq` quits as `:qa` does, `qw` writes every changed buffer and quits as `:wqa` does.
- `<leader>f` files: `fs` saves as `:w` does; `ff`, like `<C-p>`, opens the file finder: type to filter the project's files, by a substring of the path or by initials (`ep` finds `explorer_plugin`, `fgr` finds `finder/grep.rb`: up to four runs of letters, each after the first at the start of a path segment or word), several words in any order, case ignored, a substring above initials and a file name above a directory, and letters scattered through a word match nothing, `<C-n>` and `<C-p>` move the highlighted row (a clay `▎` on the selection color with its path in bold), `<CR>` opens (with no match it keeps the finder open on what you typed, so a typo costs only its correction), `<C-x>`, `<C-v>`, and `<C-t>` open in a split, a vertical split, or a tab (a buffer tab under `option.gt buffers`, a tab page under `option.gt tabpages`), `<Esc>` closes, and a terminal of 100 columns or more previews the highlighted file in a box beside the list, the two joined in one frame by `┬` and `┴` (they keep a column between them under `winborder none`), the picker's keys, `⏎ open  ^s split  ^v vsplit  ^t tab`, in the bottom border; `fg` opens the same picker over file contents: the picker opens at once and the project's files are read once as a task, in the background, so keys are handled and the rows filter what has arrived, grow as more does, and the line count ends in `…` until the last file is read, and closing the picker stops the reading, typing lists the lines that hold every typed word as a substring, in any order (words split at spaces, case ignored, whole-word hits first, then lines with more hits, each matching file's best line before any file's second, at most 200 rows, the title counting the matching lines over the lines stored as `Grep 586/148091`), each as path, line number, and text, and the same keys open the pick at its line and column (every line of a file of at most 256 KiB is searched, a binary file is skipped, a line is cut at 400 bytes, up to 400,000 lines are stored and 16 MiB of file text read, with the title marking a larger tree, a key checks at most 30,000 new lines, checking the last key's matches again and continuing where it stopped while the typed words only grow, with `+` on the counts while lines remain unchecked, bidirectional marks, zero-width characters, and line separators show as spaces, a terminal of 100 columns or more previews the highlighted row's file beside the list from the text already read, its matched line in the middle and marked with a clay bar, down to the file's last line, safely shown); `fb` opens the same picker over the open buffers, in `:ls` order, `fr` over the files you opened, most recent first, also after `:bd` and after Carat restarted (the list is written as absolute paths to `~/.local/state/carat/recent_files` when Carat ends and read when it starts, a missing or unreadable file or a line that is not a usable path read as empty, never an error, and a file outside the working directory is listed by its absolute path, and the directories made for it are mode 0700 and the file is mode 0600, written beside itself and renamed over, never through a link), at most 100, and `fR` opens the last picker you closed again, with what you typed and the highlight where you left it; `fw` opens the grep picker on the word under the cursor (the empty prompt on a blank), and `<C-g>` in any picker switches between the file picker and the grep picker, keeping what you typed.
- `<leader>b` buffers: `bb` lists them as `:ls` does, `bn` and `bp` go to the next and previous one, `bd` deletes this one, or with a count the buffer of that number.
- `<leader>d` docs: `dp` pins the documentation float `K` opened into a split, `dd` peeks at the definition under the cursor in a float.
- `<leader>l` layout: `ls` hides the left sidebar and shows it again where it was, `lr` does the same for the right sidebar and `lp` for the bottom panel.
- `<leader>e` opens the file tree, as before.
- `<leader>p` (or F1) opens the command palette: every action and ex command, each row its description first, then its dotted name, dimmed, and its key on the right (a control key as `^W`), a text too long for its column cut with `…` (`>` under `option.icons ascii`) and the name left out on a narrow screen, the key too on the narrowest, so a row always shows its description, filtered as you type with the typed letters marked; Ctrl-N and Ctrl-P move the selection, Enter runs it, Escape closes it.

Pause after a group key, or after `g`, `z`, or `<C-w>`, and a panel docked at the bottom above the status bar lists the keys that may follow and what each does in four columns (three under 100 columns, each key right-aligned in its column, a long label cut and ended in a dim `…`), a group (`+files`) in clay and named by the actions under it when you name none, `⌫ back  Esc close` in its border; Backspace drops the last key. `option.keyhints.delay` sets the pause in milliseconds (300; 0 turns the hints off), and `keymap.group <keys> <name>` names a group of your own, as `keymap.group <leader>w panes`.

Ctrl-S saves in normal and in insert mode, where you stay in insert mode.

Text pasted through the terminal is text, never keys: insert mode and the command line take it (an Escape in it is dropped, and a newline breaks the line in insert mode and is dropped on the command line), and the other modes ignore it.

These keys moved: `<leader>w` used to write the file and `<leader>q` to quit the window. Press `<leader>fs` or Ctrl-S to write, and `:q` or `<C-w>q` to close a window, or `<leader>qq` to quit. To get the old keys back, add `keymap.normal <leader>w :w<CR>` and `keymap.normal <leader>q :q<CR>` to `~/.config/carat/caratrc`.

## Float borders

Every float has one blank column of padding inside its left and right sides. Bordered floats (hover, the definition peek, the finder, the palette, the key hints, a plugin's float) and the notification boxes are drawn in the `option.winborder` style, a float's title at the left of its top edge in `FloatTitle`, its count (a last word that starts with a digit) dim and cut between the corners when longer; the completion popup stays borderless, as Neovim's popup menu (`editor_floats`, `editor_messages`).

| Keys or line | Action name | Behavior | Problem | Tests |
| --- | --- | --- | --- | --- |
| `option.winborder` | none | `rounded` (default, `╭╮╰╯─│`), `single` (`┌┐└┘─│`), `double` (`╔╗╚╝═║`), `solid` (blank cells in `FloatBorder`), or `none` (no edge and no title, the padding kept); with `option.icons ascii` or `NO_COLOR` set the styles with lines draw `+`, `-`, and `\|` | `file:line: unknown border style WORD` | `domain_options_config`, `editor_floats` |

Differences from Neovim: Neovim's `winborder` is empty by default, drawing no border, and also takes `bold`, `shadow`, and a list of characters; Carat's is `rounded` by default, takes none of those, and is read from `option.winborder` and `:set winborder`.

## Options read so far

`number`, `relativenumber`, `tabstop`, `shiftwidth`, `expandtab`, `autoindent`, `scroll`, `scrolloff`, `timeoutlen`, `keyhints.delay` (Key hints), `layout.left_width`, `layout.right_width`, and `layout.panel_height` (Layout slots), `breadcrumbs` (Breadcrumbs), `undolevels`, `icons`, `theme`, and `background` (Themes), `showtabline` (Status bar and buffer tabs), `startscreen` and `reducedmotion` (Start screen), `indentguides` and `indentguides.char` (Indent guides), `list` and `listchars` (Whitespace marks), `hidden` (the `:e` and `:b` rows), `winborder` (Float borders), from the `option.*` lines of the configuration files; every one of them but `theme`, `background`, `keyhints.delay`, the `layout.*` sizes, `indentguides`, and `indentguides.char` is set by `:set` too (`startscreen` only at startup), checked by the rule of its line, and shows at once (the frame drawn again, the number column, tab stops, and winbars following), `name&` resetting it to the value the shipped configuration gives it; `ignorecase`, `smartcase`, `hlsearch`, `incsearch`, and `cursorline` have Neovim's defaults (off, off, on, on, off; the shipped configuration turns `smartcase` and `cursorline` on); `hidden` is on, as in Neovim: a switch to another buffer leaves a modified one hidden, and `option.hidden false` refuses it with `E37` (the `:e` and buffer rows); `filetype` and `syntax` per buffer, set by `:set`. `scrolloff` is capped at half the window height as in Neovim. `scroll` of 0 scrolls half the window, as in Neovim, but the option is global. `shiftwidth` of 0 uses `tabstop`, as in Neovim.

### Icons and Nerd Fonts

The file explorer, the diagnostics, and the plugins draw small icons: folders, file types, error and warning markers. By default they are triangles, bullets, and geometric shapes that common terminal fonts already have, each one cell wide, so no extra font is needed. The `icons` option chooses the set:

```
option.icons unicode
```

`unicode` is the default; `nerd` draws Nerd Font glyphs and needs a Nerd Font, below; `ascii` uses plain characters such as `+`, `-`, `*`, and `!`, and also draws the window separators as `|` and `-`, the progress spinner as `|`, `/`, `-`, and `\`, and the bullets, quote bars, rules, and table borders of the documentation floats as `*`, `|`, `-`, and `+`, and the bullets, task marks, and rules of the reading view as `*`, `-`, `o`, `x`, and `-`, so the whole screen is ASCII. Plugins ask for icons by name, so the option switches every icon in the editor.

To use the Nerd Font icons, install a Nerd Font, select it in your terminal, and set `option.icons nerd`. JetBrainsMono Nerd Font is a good choice.

- macOS: `brew install --cask font-jetbrains-mono-nerd-font`, then pick "JetBrainsMono Nerd Font" in the terminal's profile settings.
- Arch Linux: `pacman -S ttf-jetbrains-mono-nerd`.
- Other Linux distributions: download the `JetBrainsMono` archive from the Nerd Fonts project's releases, unpack it into `~/.local/share/fonts/`, and run `fc-cache -f`.
- Windows: install the font on the Windows side (unpack the same archive and select the font files, then "Install") and choose it in Windows Terminal's profile, so a terminal running Carat under WSL draws with it.

Then select the font in the terminal: in iTerm2, Terminal.app, Windows Terminal, GNOME Terminal, Konsole, Alacritty, WezTerm, kitty, and the others, the font is a setting of the profile or the configuration file; the terminal, not Carat, draws the glyphs. Without a Nerd Font the `nerd` icon cells show boxes or blanks.
