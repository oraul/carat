# Tasks

## 1. The guard and open_pr

- [x] 1.1 tools/agent_guard.sh keeps only the contributor profile and names no removed v1 tool, and tools/open_pr.sh has no write or message step, their cases trimmed (test: sh tools/v2_test.sh trim)

## 2. The pin

- [ ] 2.1 every agent hook line drops the pinned digest of origin and refuses an origin whose scheme is not https, and the guard's header, the code map, and the hook cases describe the scheme check (test: sh tools/v2_test.sh pin)
