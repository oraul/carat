chore(sprints): plan readme-demo for a recorded demo gif in readme

## Summary

Plans the README demo as one sprint, so a recorded GIF of carat opening, its explorer and a Ruby file, a Ruby language server popup, and the file finder can be delivered next. The user asked for a video of carat in the README, and the deliver workflow only delivers sprint files, so the request needs one.

---

## Changes

- Add the sprint file docs/sprints/sprint.20261214T062324Z.md with one task, readme-demo, on branch chore/readme-demo, that records the user's three decisions: a GIF kept in the repository, the user's own ruby-lsp for the recording only, and delivery right after this plan beside compile-root-cause
- Add the archived OpenSpec change plan-readme-demo, with a proposal, a design, and a one-line task, and no delta spec because no editor behavior changes

---

## Testing

- Run the sprint check on the new sprint file, it reports ok with 1 task
- Run the trailer, content, and docs gates against origin/main, all pass
- Run the security review of the branch diff, which holds docs and OpenSpec files only, it ended with no finding before the archive
- Run the code review of the branch diff, it ended with no finding before the archive

---

## Notes

The sprint is not delivered here: no GIF, script, or README change lands in this pull request. The sprint keeps the Makefile unchanged so it can run beside compile-root-cause, and it does not touch the sprint files or branches of compile-root-cause or plan-cf-solve-notes. The user's exception to the no-CRuby rule covers only a recording of ruby-lsp outside the repository and never a test, make target, or CI.
