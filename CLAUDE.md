# CLAUDE.md

carat: a terminal IDE in Ruby 4, built only with Spinel, with Neovim's modal editing, language servers, and a plugin system. Before changing code read docs/architecture.md (binding), docs/codebase-map.md (every file), docs/design.md (binding for UI), and docs/conventions.md (the code rules and the commands).

## Hard rules

These are checked twice: before the pull request opens (deliver-v2 runs tools/gates.sh static, tools/v2.sh pr, and tools/v2.sh preflight push before its push) and before the merge (CI's text check, with main's scanner, and the v2 merger's guard on the squash message).

- Every change goes through workflow v2 (docs/workflow-v2.md) and OpenSpec, test first.
- No URL anywhere, except the Spinel clone address in the Makefile.
- No email address, except the trailer below.
- No model name, except the `model:` line of an agent's frontmatter.
- No secrets, tokens, or .env files.
- Ruby 4 through Spinel only, never CRuby; tests only through make.
- Never push to main; never rewrite shared history.
- Every commit ends with exactly this line, and no other trailer: `Co-Authored-By: Claude <noreply@anthropic.com>`

## Git

- Branch: type/kebab-case, type one of feature, bugfix, hotfix, release, chore.
- Commit: Conventional Commits, `type(scope): subject`, imperative, lowercase, at most 72 characters, no trailing period; a body says why.
- Pull request: squash-merged; the title is a conventional commit subject; the body follows docs/pull-requests.md, its four sections one line per paragraph or bullet.

## Workflow

- The planner writes every sprint into docs/sprints/sprint.TIMESTAMP.md.
- deliver-v2 delivers one sprint file: the contributor applies its tasks test first, runs its review loop, and archives; verify, the push, and the merge follow.
- Work set aside goes to docs/sprints/deferred.md.
- OpenSpec lives under openspec/, its specs the source of truth for behavior.
- Run it with `npx @fission-ai/openspec@2.1.1 <command>`, pinned, with `OPENSPEC_TELEMETRY=0`.

## Commands

- make toolchain, build, test, test-one T=test/NAME.rb, check, stages, check-stage S=NAME, gates
- sh tools/v2.sh (its header lists every step)
