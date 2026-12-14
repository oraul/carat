# CLAUDE.md

carat: a terminal IDE in Ruby 4, built only with Spinel, with Neovim's modal editing, language servers, and a plugin system. Before changing code read docs/architecture.md (binding), docs/codebase-map.md (every file), docs/design.md (binding for UI), and docs/conventions.md (the code rules and the commands).

## Hard rules

These are checked twice: before the pull request opens (the deliver workflow runs tools/gates.sh origin and static, tools/workflow.sh pr, and tools/workflow.sh preflight push before its push) and before the merge (CI's text check, with main's scanner, and the merger's guard on the squash message).

- Every change goes through the workflow (docs/workflow.md) and OpenSpec, test first.
- No URL anywhere, except the Spinel clone address in the Makefile.
- No email address, except the trailer below.
- No model name, except a short tier alias on the `model:` line of an agent under .claude/agents/, never a full model identifier.
- No secrets, tokens, or .env files.
- Ruby 4 through Spinel only, never CRuby; tests only through make.
- Never push to main; never rewrite shared history.
- Every commit ends with exactly this line, and no other trailer: `Co-Authored-By: Claude <noreply@anthropic.com>`

## Git

- Branch: type/kebab-case, type one of feature, bugfix, hotfix, release, chore; 2 to 5 words; never a session id, username, email, model name, or URL; an assigned name used exactly.
- Commit: Conventional Commits, `type(scope): subject`, type one of feat, fix, chore, docs, refactor, test, perf, style, build, ci, revert; imperative, lowercase, at most 72 characters, no trailing period; a body says why; a breaking change is marked with `!` after the type or scope and explained in the body, never with a footer.
- No pull request unless asked (the deliver workflow counts); `make stages` passes before every push.
- Pull request: squash-merged; the title is a conventional commit subject; the body follows docs/pull-requests.md, its four sections one line per paragraph or bullet.

## Workflow

- The planner writes every plan into openspec/changes/NAME/plan.md, which only the planner edits.
- The deliver workflow delivers one planned change: the contributor applies its plan's tasks test first, a reviewer agent reviews each round, and the contributor applies the reviewer's findings test first and archives; verify, the push, and the merge follow.
- Work set aside goes to docs/deferred.md.
- OpenSpec lives under openspec/, its specs the source of truth for behavior.
- Run it with `npx @fission-ai/openspec@2.1.1 <command>`, pinned, with `OPENSPEC_TELEMETRY=0`.

## Commands

- make toolchain, build, test, test-one T=test/NAME.rb, check, stages, check-stage S=NAME, gates
- sh tools/workflow.sh (its header lists every step)
