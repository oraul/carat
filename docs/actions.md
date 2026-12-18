# Actions

The action names a keymap value may use, in `namespace.action` form, or `plugin.<name>.<action>` for a plugin's action. A keymap value that is not an action name is a key sequence in Vim notation to replay. Actions that `config/default.caratrc` already binds but that a later roadmap item implements are listed under a Reserved section, none today; pressing their keys shows "Not implemented: name". Every name under Implemented and Reserved is registered in the editor's action table, and `test/use_cases_actions.rb` fails when the table and this file differ. A binding whose value is an action name that neither this file nor a registered plugin declares is reported when the configuration loads, with its file and line, as `.caratrc:3: unknown action foo.bar`, and is not added. A binding is a line `keymap.<mode> <keys> <action>` of a configuration file, and the action `none` removes the binding instead. Every core action is registered with a short description, at most 32 characters, which the key hints show beside its keys; a plugin's come from its manifest.

In normal, operator-pending, and the visual modes the command grammar reads an action by the kind of the handler the action table registered for it: `cursor.*` and `motion.*` are motions, which move the cursor on their own and give an operator its range; `operator.delete`, `operator.change`, `operator.yank`, `operator.indent`, `operator.dedent`, `operator.swap_case`, `operator.lowercase`, `operator.uppercase`, and `operator.comment` are the pending operators, which wait for a motion, a text object, or themselves again for a linewise command; `fold.create` waits as they do; `textobject.*` actions are text objects, usable after an operator or in a visual mode; `register.select`, the four find motions, and `visual.replace` read one more key; `search.forward` and `search.backward` read a pattern on the command line and are then motions; every other action, the `window.*`, `scroll.*`, `tab.*`, `tabline.*`, `visual.*`, and `plugin.*` actions included, completes at once with the count and register typed before it. In a visual mode the nine operators do not wait: they act on the selection at once, and a motion moves the cursor end of the selection.

In the Modes column, `visual` stands for the three visual maps, `visual`, `visual_line`, and `visual_block`, which bind the same keys, and `completion` for the keymap layer looked up first in insert mode while the completion popup shows. A `plugin.<name>.<action>` action is routed to the plugin that declared it in its manifest; a plugin's default bindings live in its manifest, not in `config/default.caratrc`, and a user binding of the same keys replaces them.

## Implemented

| Action | Modes | Effect |
| --- | --- | --- |
| `cursor.left` | normal, operator_pending, visual, insert | Count columns left |
| `cursor.right` | normal, operator_pending, visual, insert | Count columns right; under an operator may reach the end of the line |
| `cursor.up` | normal, operator_pending, visual, insert | Count rows up, keeping the wanted column; linewise |
| `cursor.down` | normal, operator_pending, visual, insert | Count rows down, keeping the wanted column; linewise |
| `cursor.line_start` | normal, operator_pending, visual | Column 0 |
| `cursor.first_nonblank` | normal, operator_pending, visual | First non-blank character |
| `cursor.line_end` | normal, operator_pending, visual | End of the line count minus one rows down; inclusive; wanted column at the line end |
| `cursor.buffer_start` | normal, operator_pending, visual | Line count, or the first line; linewise |
| `cursor.buffer_end` | normal, operator_pending, visual | Line count, or the last line; linewise |
| `motion.find_forward` | normal, operator_pending, visual | Count-th occurrence of the next key to the right; inclusive |
| `motion.find_backward` | normal, operator_pending, visual | Count-th occurrence of the next key to the left |
| `motion.till_forward` | normal, operator_pending, visual | Before the count-th occurrence to the right; inclusive |
| `motion.till_backward` | normal, operator_pending, visual | After the count-th occurrence to the left |
| `motion.repeat_find` | normal, operator_pending, visual | Repeat the last find or till |
| `motion.repeat_find_reverse` | normal, operator_pending, visual | Repeat it the other way |
| `motion.line_down` | normal, operator_pending, visual | Count lines down, first non-blank; linewise |
| `motion.line_up` | normal, operator_pending, visual | Count lines up, first non-blank; linewise |
| `motion.line` | normal, operator_pending, visual | Count minus one lines down, first non-blank; linewise |
| `motion.word_forward` | normal, operator_pending, visual | Start of the next word; under an operator stops at the line end |
| `motion.big_word_forward` | normal, operator_pending, visual | Start of the next WORD |
| `motion.word_backward` | normal, operator_pending, visual | Start of the current or previous word |
| `motion.big_word_backward` | normal, operator_pending, visual | Start of the current or previous WORD |
| `motion.word_end` | normal, operator_pending, visual | End of the current or next word; inclusive |
| `motion.big_word_end` | normal, operator_pending, visual | End of the current or next WORD; inclusive |
| `motion.word_end_backward` | normal, operator_pending, visual | End of the previous word; inclusive |
| `motion.big_word_end_backward` | normal, operator_pending, visual | End of the previous WORD; inclusive |
| `motion.sentence_forward` | normal, operator_pending, visual | Start of the next sentence |
| `motion.sentence_backward` | normal, operator_pending, visual | Start of the current or previous sentence |
| `motion.paragraph_forward` | normal, operator_pending, visual | Next empty line, or the end of the buffer |
| `motion.paragraph_backward` | normal, operator_pending, visual | Previous empty line, or the start of the buffer |
| `motion.screen_top` | normal, operator_pending, visual | Line count from the top of the window; linewise |
| `motion.screen_middle` | normal, operator_pending, visual | Middle of the visible lines; linewise |
| `motion.screen_bottom` | normal, operator_pending, visual | Line count from the bottom of the window; linewise |
| `motion.match_pair` | normal, operator_pending, visual | `%`: the bracket matching the first one at or after the cursor on its line; inclusive; with a count the line at count percent, linewise |
| `motion.fold_next` | normal, operator_pending, visual | `zj`: the first line of the next fold, a closed fold counted as one, the deepest level that moves the cursor winning; column 0; exclusive; a jump |
| `motion.fold_previous` | normal, operator_pending, visual | `zk`: the last line of the previous fold, as `zj` counts them; column 0; exclusive; a jump |
| `motion.fold_start` | normal, operator_pending, visual | `[z`: the first line of the innermost open fold holding the cursor, or of the fold holding it when already there; column 0; exclusive; a jump |
| `motion.fold_end` | normal, operator_pending, visual | `]z`: the last line of the innermost open fold holding the cursor, or of the fold holding it when already there; column 0; exclusive; a jump |
| `search.forward` | normal, operator_pending, visual | `/`: read a pattern on the command line, then the count-th match after the cursor; exclusive |
| `search.backward` | normal, operator_pending, visual | `?`: read a pattern, then the count-th match before the cursor; exclusive |
| `search.next` | normal, operator_pending, visual | `n`: the last search again in its direction; exclusive |
| `search.previous` | normal, operator_pending, visual | `N`: the last search in the other direction; exclusive |
| `search.word_forward` | normal, operator_pending, visual | `*`: the next match of the keyword under or after the cursor as a whole word; exclusive |
| `search.word_backward` | normal, operator_pending, visual | `#`: the previous match of that word; exclusive |
| `search.partial_word_forward` | normal, operator_pending, visual | `g*`: as `*` without the word boundaries |
| `search.partial_word_backward` | normal, operator_pending, visual | `g#`: as `#` without the word boundaries |
| `search.token_forward` | normal | `*` in a container's log tab (the `keymap.logs` binding): the next match of the whole token under the cursor, the run of ASCII letters, digits, and `. : / _ -` read from the cursor's source line (a request id, or `client.rb:88:in`, whole, a token a wrap split over rows too), as a literal with a word boundary at each end that is a keyword character, so an id is not found inside a longer one; the search starts at the token's first cell, becomes the last search and a history entry, shows the count `[n/N]`, and pauses the follow when the cursor leaves the last row; a cell that is no token cell says `no token under the cursor`; outside a log it is `search.word_forward`; exclusive |
| `search.token_backward` | normal | `#` in a container's log tab (the `keymap.logs` binding): as `search.token_forward` toward the start |
| `operator.delete` | normal, operator_pending, visual | Delete the range into the register; doubled, count lines; in visual mode on the selection at once |
| `operator.change` | normal, operator_pending, visual | Delete the range into the register and enter insert mode; doubled, count lines; in visual mode on the selection at once |
| `operator.yank` | normal, operator_pending, visual | Copy the range into the register; doubled, count lines; in visual mode on the selection at once |
| `operator.indent` | normal, operator_pending, visual | Indent the lines of the range by shiftwidth; doubled, count lines; in visual mode on the selection at once |
| `operator.dedent` | normal, operator_pending, visual | Dedent the lines of the range by shiftwidth; doubled, count lines; in visual mode on the selection at once |
| `operator.swap_case` | normal, operator_pending, visual | `g~`: switch the case of the characters of the range, as `~` does, writing no register; doubled (`g~~`, `g~g~`, `~` in operator-pending mode), count lines; in visual mode on the selection at once |
| `operator.lowercase` | normal, operator_pending, visual | `gu`: lower the case of the characters of the range; doubled (`guu`, `gugu`, `u` in operator-pending mode), count lines; in visual mode on the selection at once |
| `operator.uppercase` | normal, operator_pending, visual | `gU`: upper the case of the characters of the range; doubled (`gUU`, `gUgU`, `U` in operator-pending mode), count lines; in visual mode on the selection at once |
| `operator.comment` | normal, visual | `gc`: toggle the comment of the lines of the range by the marker of the buffer's filetype (`#` by default); doubled by its last key (`gcc`), count lines; in visual mode on the selected lines at once |
| `operator.delete_char` | normal | Delete count characters under and after the cursor |
| `operator.substitute_char` | normal | Delete count characters and enter insert mode |
| `operator.substitute_line` | normal | Change count lines, keeping the indent with autoindent |
| `operator.change_to_end` | normal | Change to the end of the line, count minus one lines down |
| `operator.delete_to_end` | normal | Delete to the end of the line, count minus one lines down |
| `operator.yank_to_end` | normal | Yank to the end of the line, count minus one lines down |
| `operator.join` | normal | Join count lines, at least two |
| `operator.put_after` | normal | Put the register after the cursor count times |
| `operator.put_before` | normal | Put the register before the cursor count times |
| `operator.replace_char` | normal | Replace count characters from the cursor with the next key typed; nothing when fewer remain |
| `operator.toggle_case` | normal | Switch the case of count characters from the cursor and move past them |
| `register.select` | normal, visual | Read the next key as the register name for the command |
| `textobject.inner_word` | operator_pending, visual | The word under the cursor, or the blanks |
| `textobject.a_word` | operator_pending, visual | The word and the blanks after it, or before it |
| `textobject.inner_big_word` | operator_pending, visual | The WORD under the cursor, or the blanks |
| `textobject.a_big_word` | operator_pending, visual | The WORD and the blanks after it, or before it |
| `textobject.inner_sentence` | operator_pending, visual | The sentence without the blanks after it |
| `textobject.a_sentence` | operator_pending, visual | The sentence with the blanks after it, or before it |
| `textobject.inner_paragraph` | operator_pending, visual | The paragraph's lines, or the empty lines; linewise |
| `textobject.a_paragraph` | operator_pending, visual | The paragraph and the empty lines after it, or before it; linewise |
| `textobject.inner_paren`, `textobject.a_paren` | operator_pending, visual | Inside, or including, the enclosing `()` |
| `textobject.inner_bracket`, `textobject.a_bracket` | operator_pending, visual | Inside, or including, the enclosing `[]` |
| `textobject.inner_brace`, `textobject.a_brace` | operator_pending, visual | Inside, or including, the enclosing `{}` |
| `textobject.inner_angle`, `textobject.a_angle` | operator_pending, visual | Inside, or including, the enclosing `<>` |
| `textobject.inner_double_quote`, `textobject.a_double_quote` | operator_pending, visual | Inside, or including, the `"` string on the line |
| `textobject.inner_single_quote`, `textobject.a_single_quote` | operator_pending, visual | Inside, or including, the `'` string on the line |
| `textobject.inner_backtick`, `textobject.a_backtick` | operator_pending, visual | Inside, or including, the backtick string on the line |
| `textobject.comment` | operator_pending | `gc`: the adjacent commented lines around the cursor, linewise |
| `mode.insert` | normal | Insert before the cursor |
| `mode.insert_after` | normal | Insert after the cursor |
| `mode.insert_line_start` | normal | Insert at the first non-blank character |
| `mode.insert_line_end` | normal | Insert after the last character |
| `mode.insert_open_below` | normal | Open a line below and insert |
| `mode.insert_open_above` | normal | Open a line above and insert |
| `mode.normal` | insert, cmdline, operator_pending, visual | Back to normal mode, cancelling a pending command or leaving the selection for `gv` |
| `mode.cmdline` | normal, visual | Enter command-line mode; from a visual mode leave it and start the line with `'<,'>` |
| `mode.visual` | normal, visual | Start charwise visual mode, leave it when it is current, or switch to it from another visual mode |
| `mode.visual_line` | normal, visual | Start linewise visual mode, leave it, or switch to it |
| `mode.visual_block` | normal, visual | Start blockwise visual mode, leave it, or switch to it |
| `visual.reselect` | normal, visual | Select the window's last selection again; in visual mode exchange it with the current one |
| `visual.swap_ends` | visual | Exchange the anchor and the cursor |
| `visual.swap_corner` | visual | In a block, go to the other corner on the same row; otherwise as `visual.swap_ends` |
| `visual.join` | visual | Join the selected lines, at least two |
| `visual.join_raw` | visual | Join the selected lines without inserting or removing blanks |
| `visual.put` | visual | Replace the selection with the register count times; the removed text goes to the unnamed register |
| `visual.put_keep` | visual | Replace the selection with the register count times, leaving every register unchanged |
| `visual.replace` | visual | Replace every selected character with the next key |
| `visual.toggle_case` | visual | Toggle the case of the selected characters |
| `visual.lowercase` | visual | Lower the case of the selected characters |
| `visual.uppercase` | visual | Upper the case of the selected characters |
| `visual.delete_lines` | visual | Delete the selected lines; in a block, the block |
| `visual.delete_to_end` | visual | Delete the selected lines; in a block, from its left edge to the end of every row |
| `visual.change_lines` | visual | Change the selected lines as one, in every kind |
| `visual.change_to_end` | visual | Change the selected lines; in a block, from its left edge to the end of every row |
| `visual.yank_lines` | visual | Yank the selected lines; in a block, the block |
| `visual.insert` | visual | Insert before the selection; in a block, on every row that reaches it when insert mode is left |
| `visual.append` | visual | Append after the selection; in a block, on every row, padding short rows |
| `insert.newline` | insert | Split the line at the cursor |
| `insert.backspace` | insert | Delete before the cursor |
| `insert.delete` | insert | Delete under the cursor |
| `insert.tab` | insert | Insert a tab or spaces |
| `completion.next` | completion | Select the next row of the completion popup, wrapping |
| `completion.previous` | completion | Select the previous row of the completion popup, wrapping |
| `completion.insert` | completion | Put the selected completion in place of the typed part |
| `completion.replace` | completion | Put the selected completion in place of the whole word |
| `completion.close` | completion | Close the completion popup, staying in insert mode |
| `completion.keyword_next` | completion | Complete the word before the cursor from the words of the listed buffers, scanning forward, and open the popup on the nearest match |
| `completion.keyword_previous` | completion | Complete the word before the cursor from the words of the listed buffers, scanning backward, and open the popup on the nearest match |
| `cmdline.execute` | cmdline | Run the command line |
| `cmdline.backspace` | cmdline | Remove the character before the cursor, nothing at the start of a line with text, or leave when empty |
| `cmdline.history_older` | cmdline | Recall the next older entry of the prompt's history that starts with the typed text |
| `cmdline.history_newer` | cmdline | Recall the next newer entry, or the typed text after the newest |
| `cmdline.left` | cmdline | Move the command line's cursor one character left, stopping at the start |
| `cmdline.right` | cmdline | Move the cursor one character right, stopping at the end |
| `cmdline.home` | cmdline | Move the cursor to the start of the command line |
| `cmdline.end` | cmdline | Move the cursor to the end of the command line |
| `cmdline.word_left` | cmdline | Move the cursor to the start of the blank-separated word before it |
| `cmdline.word_right` | cmdline | Move the cursor to the start of the next blank-separated word, or the end |
| `cmdline.delete` | cmdline | Remove the character under the cursor; at the end of the line act as `cmdline.backspace` |
| `cmdline.delete_word` | cmdline | Remove the word before the cursor; nothing on an empty line |
| `cmdline.delete_line` | cmdline | Remove everything before the cursor; nothing on an empty line |
| `cmdline.complete_next` | cmdline | At the `:` prompt, complete the word before the cursor (a command name, or a path after `:e`, `:w`, `:sp`, `:vs`, `:tabe`) with its first match and show the matches in a popup above the line, or insert the next match, after the last the typed text; nothing at another prompt |
| `cmdline.complete_previous` | cmdline | As `cmdline.complete_next`, starting from the last match and stepping back |
| `message.quit_hint` | normal | Show the quit hint |
| `history.undo` | normal | Undo count states along the current branch of the undo tree |
| `history.redo` | normal | Redo count states along the current branch |
| `history.undo_line` | normal | Put the last changed line back as it was before the latest run of changes on it, as a change of its own |
| `history.older` | normal | Go count states back in the order they were made, across branches |
| `history.newer` | normal | Go count states forward in the order they were made, across branches |
| `history.repeat` | normal | Repeat the last change; a count replaces its count |
| `window.split` | normal | Split the window horizontally, the new window above; a count is its text rows |
| `window.vsplit` | normal | Split the window vertically, the new window to the left; a count is its columns |
| `window.left`, `window.down`, `window.up`, `window.right` | normal | Go to the neighbour window in that direction, count times |
| `window.next` | normal | Next window in layout order, wrapping; a count is a window number |
| `window.previous` | normal | Previous window in layout order, wrapping; a count is a window number |
| `window.last_accessed` | normal | Back to the previously used window |
| `window.close` | normal | Close the window, or window count; the last window of the last tab page reports E444 |
| `window.only` | normal | Close every other window of the tab page |
| `window.equalize` | normal | Make the windows of every split the same size, the sidebars' widths and the panel's height kept |
| `window.quit` | normal | `:q` on the window, or on window count |
| `tab.next` | normal | Next tab page, wrapping; a count is a tab page number |
| `tab.previous` | normal | Count tab pages back, wrapping |
| `tab.last_accessed` | normal | The tab page current before the current one, as `g<Tab>`; nothing when it closed |
| `tabline.next` | normal | Next buffer tab, wrapping, a count the count-th tab; under `option.gt tabpages` as `tab.next` |
| `tabline.previous` | normal | Count buffer tabs back, wrapping; under `option.gt tabpages` as `tab.previous` |
| `float.close` | normal | Close the topmost floating window of the tab page; nothing when none is open |
| `scroll.page_down` | normal, visual, insert | Scroll forward count pages of the window's text rows minus two, the cursor kept in view; with the last line shown, go to the last line |
| `scroll.page_up` | normal, visual, insert | Scroll back count pages, the cursor kept in view |
| `scroll.half_page_down` | normal, visual | Scroll down and move the cursor down by the `scroll` option, half the window when 0; a count sets the option first |
| `scroll.half_page_up` | normal, visual | Scroll up and move the cursor up by the `scroll` option; a count sets the option first |
| `scroll.line_down` | normal, visual | Scroll the view down count lines, the cursor staying on its line while it is in view |
| `scroll.line_up` | normal, visual | Scroll the view up count lines, the cursor staying on its line while it is in view |
| `scroll.cursor_top` | normal, visual | Scroll so the cursor line, or line count, is at the top of the window, with scrolloff |
| `scroll.cursor_middle` | normal, visual | Scroll so the cursor line, or line count, is in the middle of the window |
| `scroll.cursor_bottom` | normal, visual | Scroll so the cursor line, or line count, is at the bottom of the window, with scrolloff |
| `fold.create` | normal, visual | Wait for a motion or text object and make a closed manual fold of the window over its lines; in visual mode fold the selected lines at once |
| `fold.open` | normal | Open the closed fold under the cursor; E490 with no fold |
| `fold.close` | normal | Close the innermost open fold under the cursor, the cursor going to its first line; E490 with no fold |
| `fold.toggle` | normal | Open the fold under the cursor when it is closed, else close it; E490 with no fold |
| `fold.delete` | normal | Delete the fold under the cursor, a closed one first, keeping the folds nested in it; E490 with no fold |
| `fold.delete_all` | normal | Delete every fold of the window |
| `fold.open_all` | normal | Open every fold of the window |
| `fold.close_all` | normal | Close every fold of the window, the cursor going to the first line of the closed fold it is in |
| `substitute.repeat` | normal | `&`: repeat the last substitute on the cursor line without its flags, on count lines with a count |
| `substitute.repeat_all` | normal | `g&`: repeat the last substitute on every line with its flags and the last search pattern |
| `file.save` | normal, insert | Write the current buffer as `:w` does; in insert mode stay in insert mode |
| `quit.all` | normal | Quit as `:qa` does, refused by unsaved work with its messages |
| `quit.write_all` | normal | Write every modified buffer and quit as `:wqa` does |
| `buffer.list` | normal | List the buffers as `:ls` does |
| `buffer.next` | normal | Go to the next listed buffer as `:bn` does, count buffers on |
| `buffer.previous` | normal | Go to the previous listed buffer as `:bp` does, count buffers back |
| `buffer.first` | normal | Go to the first listed buffer as `:bfirst` does |
| `buffer.last` | normal | Go to the last listed buffer as `:blast` does |
| `buffer.delete` | normal | Delete the current buffer as `:bd` does, or with a count the buffer of that number; a container's logs are deleted too, their tab closing, or in a split their window (the `keymap.logs` binding of `q`) |
| `buffer.alternate` | normal | Show the window's alternate buffer as `Ctrl-^` does, or with a count the buffer of that number |
| `docs.hover` | normal | Ask the language server for the documentation under the cursor and show it in a float; while the float shows, enter it |
| `docs.pin` | normal | Pin the documentation float into a horizontal split over a scratch copy, closing the float |
| `docs.toggle_reading` | normal | Show a Markdown file (`.md`, `.markdown`) as reading text in a `[reading]` scratch buffer, a centred page whose text is at most 72 columns wide, its markers within the icon set; the view opens on the row drawn from the cursor's line; again, show the file with its cursor on the source line of the view's cursor row, the scroll keeping the cursor on its screen row both ways |
| `docs.edit_source` | normal | In a reading view (a `keymap.reading` binding, `i` by default), leave it for the source with the cursor on the source line of the view's cursor row, in insert mode before the cursor |
| `docs.edit_source_after` | normal | In a reading view (`a` by default), leave it for the source in insert mode after the cursor |
| `docs.edit_source_below` | normal | In a reading view (`o` by default), leave it for the source in insert mode on a new line below the cursor row's line |
| `docs.next_heading` | normal | In a reading view (a `keymap.reading` binding, `]]` by default), move the cursor to the next heading of level 1 to 3 (the minor headings are no stops), count times, stopping at the last; the heading lands on the window's third row |
| `docs.prev_heading` | normal | In a reading view (`[[` by default), move the cursor to the previous heading of level 1 to 3, count times, stopping at the first; the heading lands on the window's third row |
| `docs.outline` | normal | In a reading view (`gO` by default), open the outline in the definition pick list: one row per heading, the deeper ones indented and dim, its cursor on the section the view's cursor is in; Enter lands the view on the heading, `q` or Esc closes it; `No headings` when the view has none |
| `docs.next_link` | normal | In a reading view (a `keymap.reading` binding, `]l` by default), move the cursor to the first cell of the next link, count times, stopping at the last; a link wrapped onto more rows is one stop and a footnote's mark is none |
| `docs.prev_link` | normal | In a reading view (`[l` by default), move the cursor to the first cell of the previous link, count times, stopping at the first |
| `docs.follow_link` | normal | In a reading view (`<CR>` and `gd` by default), follow the link under the cursor: a relative Markdown file opens in its own reading view, a `#anchor` puts the cursor on its heading, any other relative file opens as source, a target outside the project or with a scheme is shown and never opened, a missing file shows a dim `No such file`; on a footnote's mark go to its note; `<C-o>` comes back |
| `definition.jump` | normal | Ask the language server for the definition under the cursor and go there, adding the position left to the jump list; several targets open a pick list |
| `definition.peek` | normal | Ask the language server for the definition under the cursor and show its source in a float, the cursor staying in the buffer |
| `definition.choose` | normal | In the definition pick list (a `keymap.pick` binding, Enter by default), go to or peek at the target of the row under the cursor; in a reading view's outline, land the view on the row's heading |
| `jump.older` | normal | Go to the older position in the jump list, by the count |
| `jump.newer` | normal | Go to the newer position in the jump list, by the count |
| `palette.open` | normal | Open the command palette: every action and ex command with its key and description, filtered as you type at the `> ` prompt on the float's first row, Enter runs the selected one |
| `palette.next` | cmdline | Select the next palette entry; nothing outside the palette |
| `palette.previous` | cmdline | Select the previous palette entry; nothing outside the palette |
| `layout.toggle_sidebar` | normal | Hide the left sidebar, keeping its view, or show it again with its size and cursor; "No view in the left sidebar" when empty |
| `layout.toggle_right_sidebar` | normal | Hide or show the right sidebar as `layout.toggle_sidebar` does the left |
| `layout.toggle_panel` | normal | Hide or show the bottom panel as `layout.toggle_sidebar` does the left sidebar |
| `hints.window` | normal | Open the key hints dock over the root of the focused buffer's own keymap, titled with the buffer's title (`containers` in the containers panel, the container's name in its log tab), `Esc close` in its border and no back, one entry per action (the first key bound to it; none for `hints.window`); the next key closes the dock and runs; `No keys of its own here` for a buffer with no keymap of its own. Unbound by default except `?` in the containers panel and in a container's log tab (`keymap.logs ? hints.window`), where backward search gives way and `/` then `N` still searches up; in a log tab the labels are short (`Follow`, `Search`, `Close`); a user may bind it globally in the user file (a project file may not, as `PROJECT_BINDABLE` leaves it out) |
| `logs.filter` | normal | `&` in a container's log tab (the `keymap.logs` binding): open a live prompt on the command line, `&` dim at column 1, a bar cursor, and the token under the cursor (the run of letters, digits, and `. : / _ -`) as a dim placeholder that enter accepts and typing replaces; each change of the text asks the page's record filter (one literal, ASCII smartcase, a task under the search budget, the older task cancelled), the text becoming the last search, and escape puts back the filter that stood when it opened; with a filter on it opens with the filter's text; an empty text with no token clears the filter |
| `logs.clear` | normal | `<Esc>` in a container's log tab (the `keymap.logs` binding): close the topmost float when one is open, else clear the page's filter and hide the matches of the last search, the cursor staying on the same source line, now in full context |
| `logs.next_error` | normal | `]e` in a container's log tab (the `keymap.logs` binding): move the cursor to the first row of the next ERROR or FATAL record, the count-th with a count (the last one when fewer are left), a record being its level line and the lines after it with none, so a stack trace is passed whole; it is a motion, so it pauses the follow, and in a filter it walks the shown records only; with none after, the cursor stays and the message row says `no more errors` |
| `logs.previous_error` | normal | `[e` in a container's log tab (the `keymap.logs` binding): as `logs.next_error` toward the start, from the cursor's own record, so inside a stack trace it goes to the error before that one |
| `logs.next_warning` | normal | `]w` in a container's log tab (the `keymap.logs` binding): as `logs.next_error` for WARN and WARNING records, the message row saying `no more warnings` when there is none |
| `logs.previous_warning` | normal | `[w` in a container's log tab (the `keymap.logs` binding): as `logs.next_warning` toward the start |
| `logs.open` | normal | `<CR>` and `gF` in a container's log tab (the `keymap.logs` binding): open the file a log line names, at its line, in a new tab with the cursor on the line's first non-blank: the place is the `path:line` under the cursor, else the first `path:line` of the cursor's source line (a place split by a wrap is read whole); under `option.gt buffers` the file is a buffer tab in the log's window, as `:e` would show it, and a log in a split opens a tab page; the log tab stays, `gT` comes back to it, and its follow goes on; a line with no place says `no file:line on this line`, and a path that does not exist under the working directory, or leaves it (an absolute path, `..`, a link that leads out), says `not in this project: ` and the path and line, cut with a `…` when long, a directory or another file that is no regular one says why, and none opens anything |
| `logs.restart` | normal | `r` in a container's log tab (the `keymap.logs` binding): restart the container the tab follows, as `r` on its row of the containers panel does (the host's control request with the container's id and the verb restart, nothing else); the head row's state reads `restarting…` with a dim `…` until the task ends, then the state the list read again gives, and the message row says `containers: restart NAME: done` or the tool's reason as an error, a refused or failed restart leaving the page and the follow as they were; `r` while a restart runs asks the port nothing more, and outside a log tab `r` keeps its meaning |
| `logs.yank` | normal | `y` in a container's log tab (the `keymap.logs` binding): copy the cursor's record whole into the register the command names, the unnamed one by default, as a linewise yank: the source lines from the record's level line to the line before the next record's, shown or hidden by a filter, never the rows of the page nor a mark or its space, joined by newlines; the message row says `N lines copied` (`1 line copied`); in visual mode `y` yanks the selection as everywhere, and outside a log tab `y` keeps its meaning |

## Plugins

| Action | Plugin | Default keys | Effect |
| --- | --- | --- | --- |
| `plugin.explorer.toggle` | `explorer` | `<leader>e` | Toggle the file tree |
| `plugin.explorer.focus` | `explorer` | none | Open the file tree or focus it |
| `plugin.explorer.open` | `explorer` | `l` in the tree | Open the file under the cursor in the editing window, or expand the directory |
| `plugin.explorer.collapse` | `explorer` | `h` in the tree | Collapse the directory under the cursor, or go to its parent |
| `plugin.explorer.toggle_dir` | `explorer` | `<CR>`, `o` in the tree | Expand or collapse the directory under the cursor, or open the file |
| `plugin.explorer.open_split` | `explorer` | `s` in the tree | Open the file under the cursor in a horizontal split |
| `plugin.explorer.open_vsplit` | `explorer` | `v` in the tree | Open the file under the cursor in a vertical split |
| `plugin.explorer.open_tab` | `explorer` | `t` in the tree | Open the file under the cursor as a tab: a buffer tab under option.gt buffers, a tab page under option.gt tabpages |
| `plugin.explorer.create` | `explorer` | `a` in the tree | Create a file, or a directory with a trailing /, next to the entry |
| `plugin.explorer.rename` | `explorer` | `r` in the tree | Rename the entry under the cursor |
| `plugin.explorer.delete` | `explorer` | `d` in the tree | Delete the file or empty directory under the cursor after confirmation |
| `plugin.explorer.refresh` | `explorer` | `R` in the tree | List the tree again from disk |
| `plugin.explorer.toggle_hidden` | `explorer` | `H` in the tree | Show or hide entries whose name starts with a dot |
| `plugin.explorer.root_up` | `explorer` | `-` in the tree | Make the parent of the root the root |
| `plugin.explorer.set_root` | `explorer` | `C` in the tree | Make the directory under the cursor the root |
| `plugin.explorer.close` | `explorer` | `q` in the tree | Close the file tree |
| `plugin.explorer.help` | `explorer` | `?` in the tree | Show the tree's keys in the message row |
| `plugin.finder.open` | `finder` | `<leader>ff`, `<C-p>` | Find a file of the project by a substring or initials match of its path (terms in any order; a substring above initials, a file name above a directory) |
| `plugin.finder.grep` | `finder` | `<leader>fg` | Find a line in the files of the project by the words of its text, and open the file there |
| `plugin.finder.buffers` | `finder` | `<leader>fb` | Find an open buffer by a substring or initials match of its path |
| `plugin.finder.recent` | `finder` | `<leader>fr` | Find a recently opened file, most recent first, by a substring or initials match of its path |
| `plugin.finder.resume` | `finder` | `<leader>fR` | Open the last finder search again with its text and highlight |
| `plugin.finder.word` | `finder` | `<leader>fw` | Find a line in the files of the project by the word under the cursor, an empty search when the cursor is on no word |
| `plugin.finder.next` | `finder` | `<C-n>`, `<Down>` in the finder | Highlight the next file in the finder |
| `plugin.finder.previous` | `finder` | `<C-p>`, `<Up>` in the finder | Highlight the previous file in the finder |
| `plugin.finder.page_down` | `finder` | `<C-d>` in the finder | Highlight the match half a page of the finder's list down, the list scrolling with it |
| `plugin.finder.page_up` | `finder` | `<C-u>` in the finder | Highlight the match half a page of the finder's list up, the list scrolling with it |
| `plugin.finder.open_split` | `finder` | `<C-x>`, `<C-s>` in the finder | Open the highlighted file in a horizontal split |
| `plugin.finder.open_vsplit` | `finder` | `<C-v>` in the finder | Open the highlighted file in a vertical split |
| `plugin.finder.open_tab` | `finder` | `<C-t>` in the finder | Open the highlighted file as a tab: a buffer tab under option.gt buffers, a tab page under option.gt tabpages |
| `plugin.finder.switch` | `finder` | `<C-g>` in the finder | Switch the finder between the file picker and the grep picker, keeping the typed text |
| `plugin.git.panel` | `git` | `<leader>gs`, `:Git` | Open the git panel listing the changed files of the working tree under Staged and Changes headings, each with its group's letter in the second to last cell |
| `plugin.git.open` | `git` | `<CR>` in the panel | Open the file under the cursor in the editing window, as a tab when no window shows a file |
| `plugin.git.stage` | `git` | `s` in the panel | Stage the file under the cursor with `git --literal-pathspecs add -- PATH`, then list the changed files again |
| `plugin.git.unstage` | `git` | `u` in the panel | Unstage the file under the cursor with `git --literal-pathspecs restore --staged -- PATH`, then list the changed files again |
| `plugin.git.commit` | `git` | `c` in the panel | Read a commit message through a prompt and ask the host to commit with it, run as a job with hooks and signing off |
| `plugin.git.push` | `git` | `<leader>gp`, `:GitPush` | Push the current branch to its upstream as a job of the host's transport request, started only once the repository root is read and held to the trusted roots: the argv, the policy words, and the environment are the host's, the job's lines are shown as untrusted text with its exit status, and the branch counts and an open panel are read again when it ends |
| `plugin.git.pull` | `git` | `<leader>gl`, `:GitPull` | Pull the current branch from its upstream as a job, fast-forward only with no editor, a pull that cannot fast-forward ending with its status and no merge started, and a pull that moved HEAD marking the open buffers of the files it changed as changed on disk (modified, `:e!` reads them again) |
| `plugin.git.cancel` | `git` | `<leader>gx`, `:GitCancel` | Cancel the push or pull that is running, which ends its child |
| `plugin.git.diff` | `git` | `<leader>gd`, `:GitDiff` | Open the current file's diff against HEAD (`git diff HEAD --no-color --no-ext-diff --no-textconv -- PATH`, so a staged change is in it) in a scratch buffer beside it, under a first row that starts with a control character (drawn `^A`) which alone makes the buffer a diff, so no file name of the panel takes a diff color, its added, removed, hunk, and header lines colored, after the tracked, filter, and HEAD checks; a buffer with no file, a path outside the working directory, an untracked file, a repository with no commit, and a repository filter driver are refused with a message, and a modified buffer is told the diff is of the saved file |
| `plugin.git.blame` | `git` | `<leader>gb`, `:GitBlame` | Show the blame of the cursor's line (`git blame --porcelain --no-textconv -L N,N -- PATH`) in a float with its commit, author, date, and summary, the author and the summary as safe text, a line not committed yet shown as such; the tracked, filter, HEAD, and holds-the-file checks come first, and a buffer with no file, a path outside the working directory, an untracked file, a repository with no commit, a file added and not committed, and a repository filter driver are refused with a message, and a modified buffer is told the blame is of the saved file |
| `plugin.git.diff_close` | `git` | `q` in the diff | Close the diff's scratch buffer |
| `plugin.git.refresh` | `git` | `R` in the panel | List the changed files again |
| `plugin.git.close` | `git` | `q` in the panel | Close the git panel |
| `plugin.containers.panel` | `containers` | `<leader>cc`, `:Containers` | Open the containers panel in the bottom slot listing each container's name, image, and state, one row each, as safe text |
| `plugin.containers.start` | `containers` | `s` in the panel | Start the container of the cursor's row through the host's container request, which takes its id alone, show the result as a message, and read the list again |
| `plugin.containers.stop` | `containers` | `x` in the panel | Stop the container of the cursor's row, as `s` starts it |
| `plugin.containers.restart` | `containers` | `r` in the panel | Restart the container of the cursor's row, as `s` starts it |
| `plugin.containers.logs` | `containers` | `L` and `<CR>` in the panel | Follow the logs of the container of the cursor's row through the host's container request, which takes its id and the place (`plugin.containers.logs`), in a read-only buffer, a tab named after the container (never its id) that closes the panel, which gains each line as it comes, each line as untrusted text, the job's end a last line with its status, at most 10000 lines kept; closing the buffer cancels the job and stops its child (the log buffer's own keys are the `keymap.logs` lines: `q` closes the tab, in the split the window, `G` goes to the last row, `<C-d>` and `<C-u>` page, and `/`, `n`, and `N` search), and a second `L` on the container shows the buffer, starting a new job in it once the job ended |
| `plugin.containers.refresh` | `containers` | `R` in the panel | List the containers again |
| `plugin.containers.close` | `containers` | `q` in the panel | Close the containers panel |

The git panel's options are lines of its manifest that a user's configuration overrides: `plugin.git.width` is the width of the panel in columns, at least 12, default 0, which is the sidebar rule clamp(cols - 87, 24, 36) (24 at 80 columns, 33 at 120, 36 at 160; the bottom slot keeps 40 rows); `plugin.git.side` is the slot it opens in, `left`, `right`, or `bottom`, default right; `plugin.git.diff_width` is the width of the diff in columns, its height in rows in the bottom slot, default 60, at least 12. The diff opens in the panel's slot and replaces the panel's view there; the panel's keys apply only while the panel is the current window; `:Git` opens it as `<leader>gs` does, and `c` reads the commit message through a prompt.

The containers panel's options are lines of its manifest that a user's configuration overrides: `plugin.containers.side` is the slot it opens in, `left`, `right`, or `bottom`, default bottom; `plugin.containers.size` is its height in rows in the bottom slot and its width in columns in a sidebar, at least 3, default 0, which is 10 rows at the bottom and the sidebar rule at a side; `plugin.containers.logs` is where a container's logs open, `tab` or `split` (a full-height right edge slot min(floor((cols - 1)/2), cols - 47) columns wide, so the code window keeps 46 cells or more), default tab, any other word refused with a message and no logs opened. Its rows are one container each, the name, the image, and the state in columns as safe text, a name cut to 30 cells and an image to 40 with an ellipsis; an empty list, a failed list, and no container tool are each one row saying so; the panel's keys apply only while the panel is the current window, `s`, `x`, and `r` act on the row's container by its id alone, and the list is read again when the task ends. `<C-d>` and `<C-u>` page half the panel's rows (floor(rows / 2), `scroll.half_page_down` and `scroll.half_page_up`), the cursor moving exactly that far with no scrolloff. `?` opens the dock of the panel's keys, titled `containers` (`hints.window`, bound in the panel's keymap), the labels short so none is cut at 80 columns.

The keys marked "in the finder" are bound in the finder's prompt, shared by the file finder, the grep picker, and the buffer and recent files pickers, a live prompt, its text on the first row of the list float, whose own keymap answers before the command-line keymap while it is open; `<CR>` opens the highlighted file and `<Esc>` closes the finder, as they end any prompt. The keys marked "in the tree" are bound in the tree window's own keymap, which the plugin gives its scratch buffer, so they apply only while the tree is the current window; every other key falls through to the normal keymap. The test fixture `hello` (`carat/plugins/hello/`) declares `plugin.hello.greet` on `<leader>hh`, but it is not in the registry, so the editor does not contain it.
