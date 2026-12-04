# Backlog: README.md

### Spinel's MIT notice does not travel with the vendored generated header (README.md:212)

- Location: README.md:212, the credit line, and tools/spinel/spinel_rt_responds_generated.h.
- Why: the MIT condition asks that Spinel's copyright and permission notice go with copies of substantial portions; the credit line names the license without carrying that notice for the vendored header. Found by the quality review of mit-license (advisory).
- Fix outline: in a later item, put Spinel's copyright line and MIT notice in a comment at the top of the tools/spinel/ files, or record in the design why the generated method-name tables need none.
- Also: tools/spinel/spinel_rt_responds_generated.h
- Category: design
- Added: 2026-11-15
