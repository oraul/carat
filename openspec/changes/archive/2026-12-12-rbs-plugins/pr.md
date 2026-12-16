chore(rbs-plugins): type the plugin layer and put it under both scopes

## Summary

Types the plugin layer (carat/plugins/, carat/plugin_api.rb, carat.rb, carat/version.rb) so that no widened slot and no strict-rbs error that carat's code controls starts there, and puts the layer under both scopes of the guard. Spinel types a method's parameters once for the whole program, so a slot the plugins widen is widened for every test and for the editor, and the user asked for full RBS coverage with the strict checks on so nothing is forgotten again. Every void plugin method that Spinel widened now ends in nil, empty literals that reach a pinned slot are typed, and the explorer's list of nodes is a class with a typed reader.

---

## Changes

- Add the plugin layer to the widening scope and to the strict scope of the guard, so a build now fails on a widened slot or a strict-rbs error located there.
- Fix the git, git signs, explorer, containers, finder, Ruby, and Dockerfile plugins so that their void methods end in nil and the slots they widened are typed, which takes the slots starting in the layer from 169 to 184 per root down to 0.
- Add Explorer NodeList, a pinned list of tree nodes with a typed reader, so the explorer's tree no longer widens the parameter of its child reader.
- Type the empty hashes and flag arrays the git panel and the line diff hand to pinned parameters, which also removes the two strict-rbs errors of the panel's marks and cuts.
- Rename the tokenizer's encode so the key benchmark compile types it, and correct the spinel-notes pitfall to name the top-level clash as its likely cause.
- Lower the count of reasoned untyped in test/lint.rb from 143 to 142, and record in docs/conventions.md, docs/spinel-notes.md, and docs/codebase-map.md that the scopes name the layer and what typing it taught.
- Document in docs/sprints/deferred.md the slots Spinel makes itself and the callers elsewhere that start the rest, with counts per root and pin.
- Let the figures checks of tools/rbs_plugins_test.sh and of tools/rbs_helpers_test.sh pass in CI's two-commit shallow checkout, which lacks the merged commit of main that the design names, where they failed on it; a checkout with the whole history still fails for a commit it does not hold.
- End the on_action of the plugin that make new-plugin writes in nil, as the layer's plugins do, so the generated plugin widens no slot and generators-check passes in CI; tools/rbs_plugins_test.sh generated-plugin writes one in a copy of the tree and compiles a root that calls it.
- Add tools/rbs_plugins_test.sh with one group per task and wire the groups that need no compile into tools/tools_test.sh.

---

## Testing

- Run every task's test in a throwaway worktree through the tdd step, each red before its fix and green after, all 25 tasks confirmed, with task 5.2 closed by a search that finds nothing.
- Run the groups of tools/rbs_plugins_test.sh that need no compile (widen-scope, strict-scope, deferred, figures, untyped, docs, wired, pitfall-cause, pitfall-builtin, shallow, pr-text, pr-findings, notes-strict, deferred-comma, pr-groups, archived) on the final head, and its generated-plugin group, which compiles one small root, all pass.
- Compile bin/carat.rb, the test runner, and six plugin tests with warn-widen and strict-rbs at Spinel d6d4a5f0: no slot that carat's code controls starts in the layer, and no strict-rbs error is located in it or names it, in any root.
- Run the security review of the worktree diff against origin/main: no finding.
- Run the code review of the worktree diff against origin/main: seven findings over its rounds, that the pitfall in docs/spinel-notes.md blamed a builtin class for what is a clash with the top-level encode of bench/keys.rb (closed by task 7.1), that the pull request text lagged the change (closed by task 9.1), that the reworded pitfall still claimed no builtin class has an encode though Spinel's runtime lists one for strings (closed by task 11.1), and that this line counted one finding where the tasks held two (closed by task 11.2), that the notes denied any fix of the layer for strict-rbs where the design and this text record the two errors removed (closed by task 12.1), that a comma was missing in the deferred entry's list of declared untyped (closed by task 12.2), and that this list of groups run lagged the script by two (closed by task 13.1), each with its own red test, and the last round reported no finding.

---

## Notes

The change is developed and measured at Spinel d6d4a5f0, the pin the Makefile names, by the user's decision to hold the bump to 5d4a2888 until every RBS sprint has merged, so every figure in the design names its pin. The sprint ran in parallel with rbs-use-cases, rbs-adapters, and rbs-domain from main at 50b97154, which had not moved when the figures were taken, so the design's counts of slots located outside the layer will move when those sprints merge. By the user's decision to exclude Spinel's own slots, the splat parameters and the returns Spinel synthesizes are left out by the guard's rule, never by a raised number, and are counted in docs/sprints/deferred.md; the host's untyped returns are left to rbs-use-cases and rbs-adapters, which is why plugins end void methods in nil and never read the host's answer.
