fix(backlog): sweep ten backlog files and fix their live entries

## Summary

Closes the 377 entries of ten backlog files by checking each against today's code and docs: entries whose text is gone or duplicated are closed with a search, and the live ones are fixed. Most of the entries cite text that the architecture rewrite, the README rewrite, the v1 removal, and the tools-backlog change have since replaced, so the files were stale and hid the few real defects. Each live fix is a task of the sprint, written test first, with the open entries moved to the backlog file or the deferred list that fits them.

---

## Changes

- Change HandleKey so a broken key sequence or a timeout fires its longest bound prefix, a multi-key keymap.completion line is reported, and a paste is put after the cursor in normal mode and replaces the selection in a visual mode.
- Change the keymap so a plugin's keymap.pick or keymap.reading line is refused, a scoped line binds only a known action, a key sequence value is checked at load, a leader is exactly one key, and a group name goes with its plugin.
- Change the buffer list so a tab page closed by its last window lets go of its hidden views, a scratch buffer counts as no unsaved work for the edit and exit commands, and a buffer keeps the directory it was opened in.
- Fix the language gateway so a file that leaves the project by a link is left unsent, failing closed when a link cannot be resolved, and drop the blank line that ended the gateway class.
- Fix the Makefile so make types writes inside the build tree, toolchain-clean removes only SPINEL_SRC and PREFIX under tmp and refuses any other directory, the PHONY list and BUILD_BINS follow the documented targets and bin, and doctor checks make, git, curl, and spinel-doctor.
- Add tools/spinel_checkout.sh and one run mode of tools/spinel_warnings.sh to replace the repeated recipes of the Makefile.
- Fix the benchmark runner so its report is made in a private directory removed on every exit, bench/run.sh runs every scenario that bench/keys.rb lists, and an empty budget list is refused.
- Fix a key sequence value holding an Alt of less-than so it is stored in the spelling the replay parses, and make bind private to the keymap with one parse and one walk.
- Document the codebase map as a table of contents, the architecture's floats, one-shot path, and TerminalPort row, the conventions' constructor rule, Stack, command table, and benchmark paragraph, and the README prerequisites.
- Add delta specs for key-input, keymap-config, layout-slots, command-line-mode, buffer-list, and language-server, and archive the change with its tasks and design.

---

## Testing

- Run the tdd step over every task pair of the change in a throwaway worktree, every pair confirmed and the run exits 0.
- Run the security review of the worktree diff over several rounds, its findings on the toolchain-clean guard and the link root check each closed by a test first task, and no finding is left open.
- Run the code review of the worktree diff over several rounds, its fifteen findings in section 12 of the change's tasks each closed by a test first task, and no finding is left open.
- Run the pull request body gate with BASE set to origin/main, passes.

---

## Notes

Not fixed here, by design: the replace-mode paste is recorded as a gap in docs/compatibility.md since no key enters replace mode, the OpenSpec lockfile question goes to docs/sprints/deferred.md, and the entries that need a compiled run (the Vim messages entry, the lh-winbar and n budgets, three Spinel entries) move to the backlog files of their own. The frame presenter and the process runner with their backlog files are out of scope, since other sprints change them now.
