# Design: the security and guard lows

## Tests

Tools tasks name their own script's test, `sh tools/guard_lows_test.sh GROUP`, one group per task, written to fail before its fix; tools/tools_test.sh runs the script's groups as cases, so the tools check holds them. Carat tasks use `make test-one T=test/NAME.rb`.

## Skill guard (theme 1)

The guard fetched from origin's main judges a tool by name. A `Skill` case reads the `skill` field of the tool input with the guard's own `field`, and admits only a name in a fixed list of the six skills the two agents use (openspec-apply-change, openspec-archive-change, openspec-explore, openspec-propose, openspec-sync-specs, openspec-update-change). The list lives in the guard, which main's copy holds, not in a read of .claude/skills/ of the branch, since the branch can add a skill directory and the contributor may write there; a test keeps the list equal to the directory names. A name with a path character, an empty name, and a plugin-qualified name are refused by the same test of the list. The matchers of the two agent files gain `Skill`; the hook command lines are unchanged, so the pinned digest and the equal-lines tests hold. The slash commands of .claude/commands/opsx start the same skills by name, so the agents call the openspec-* skills directly.

## Pager keys (theme 1)

RISKY_CONFIG in tools/rules.sh and its copy in tools/agent_guard.sh gain `pager\..+`, in the one change, since a tools test keeps them equal.

## Ex files (theme 2)

The create parent is held by its descriptor, entered, and its physical path checked against the root, so a link swapped in after a caller's check changes which directory is reached, never what is checked and then acted in (DiskFiles#create_within; the open itself follows links, the check comes after it). ExRange resolves the missing addresses; one capped number reader and one letter predicate live in the domain; one count range serves `:d` and `:s`.

## Key input (theme 3)

The decoder drops the keys read in the same feed straight after an end mark. A pasted newline in insert mode goes through the insert.newline handler, not the keymap. A keymap trie node records whether a shipped default or a plugin binding passes through it (`builtin`); a prefix reaching only nodes the user's or a project's lines made answers `:expiring`, so timeoutlen applies unless the key hints open first (the hints of a configured prefix are a shipped feature, and a hint float that vanished 200 ms after opening would be useless), after which the keys wait as `:waiting` ones do. The remaining items are structure: one mode decision after a prompt, one handle call, WriteQuitAll, injected holders, one queue contract; `make bench` records allocations per key before and after.

## Lane guard lows (theme 4)

Each Low of the 186ddfb entry is read at HEAD first; the fixed ones are closed with the commit named. OPENSPEC_CMD is honoured only when the tools test's stub marker (OPENSPEC_STUB=tools-test) is set, which protects against a leftover value only, not one planted with its marker beside it, since whoever can set both variables of the environment can run a command as whoever can set PATH can; path_of answers no path for a decoded control character.
