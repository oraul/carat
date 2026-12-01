# Tasks

## 1. The guard and open_pr

- [x] 1.1 tools/agent_guard.sh keeps only the contributor profile and names no removed v1 tool, and tools/open_pr.sh has no write or message step, their cases trimmed (test: sh tools/v2_test.sh trim)

## 2. The pin

- [x] 2.1 (reverted by 5.1) every agent hook line drops the pinned digest of origin and refuses an origin whose scheme is not https, and the guard's header, the code map, and the hook cases describe the scheme check (test: sh tools/v2_test.sh pin)

## 3. The rename

- [x] 3.1 the workflow, its agents, its script, guard, and tests, its doc, and its state, copy, and worktree paths drop the v2 prefix, and no file but the records names a v2 path (test: sh tools/workflow_test.sh rename)

## 4. Review round 1

- [x] 4.1 [review] (its hook check reverted by 5.1) every agent hook refuses an origin that is not https: followed by // and a host, so a bare https, an scp-like https:PATH, a remote helper https::X, and an empty host never serve the guard; the merger's description, the Makefile, and the code map read whole, and the map names no removed test helper (test: sh tools/workflow_test.sh round1)

## 5. The pin stays

- [x] 5.1 [review] every agent hook pins origin by its digest again, by the user's decision of 2026-12-01 after round 1 showed that without it any https origin branch code points at would serve the guard; the guard's header, the code map, and the hook cases describe the pin, and the change drops the pin from its scope (test: sh tools/workflow_test.sh keeppin)

## 6. Review round 2

- [x] 6.1 [review] the docs lint retires no live agent file, the Makefile says what tools-test covers, and tasks 2.1 and 4.1 say task 5.1 reverted them (test: sh tools/workflow_test.sh round2)

## 7. Review round 3

- [x] 7.1 [review] the workflow's temporary directories carry no v2 name, no by-name migration group fails at the head, and the deferred backlog entry names the entries that point at the agent files the rename reused (test: sh tools/workflow_test.sh round3b)

## 8. Review round 4

- [x] 8.1 [review] no temporary file of the workflow carries a v2 name, the pull request title file included (test: sh tools/workflow_test.sh round4b)

## 9. Review round 5

- [x] 9.1 [review] the contributor cannot write the build directory itself, which holds the toolchain cache every worktree links, and the deferred backlog entry names the entries about the guard profiles and open_pr steps this change removed (test: sh tools/workflow_test.sh round5b)
