# Carat command map.
#
# Every target is a thin wrapper over spin, spinel, OpenSpec, or a script under
# tools/. Nothing is built here directly; see docs/architecture.md.
# Run `make help` for the list.

# Everything make toolchain fetches or installs lives under tmp/, which git
# ignores, in two locations, SPINEL_SRC and PREFIX, which make
# toolchain-clean removes and nothing else of tmp/, where the worktrees of
# the deliveries live. Both can still be overridden on the command line. The
# two default directories are hidden because spin
# treats every visible directory under the repository as part of the project:
# it would report Spinel's C sources as undeclared and feed the .rbs sidecars
# in Spinel's tests to the compiler, which fails on them. spin skips hidden
# directories.
SPINEL_SRC  ?= $(CURDIR)/tmp/.spinel
SPINEL_REPO ?= matz/spinel
# The exact Spinel commit this project builds with. Bump it deliberately, in
# its own pull request, after make check passes with the new commit, and
# regenerate tools/spinel/spinel_rt_responds_generated.h in that same pull
# request (see the spinel-header target).
SPINEL_REF  ?= 26bc71e318914867f966ed1af0d9c94d7526c007
PREFIX      ?= $(CURDIR)/tmp/.toolchain
FILE       ?= README.md
# The most objects one key of the cursor scenario of the benchmark may
# allocate; make bench-budget fails at this number or above. One key
# allocated 25.0 objects before key-input-lows and allocates 21.0 since
# (no Transaction for a motion, no copy of the bytes of a read), so the
# budget is 24.
ALLOC_BUDGET ?= 24
# The most objects one key of the float, finder, palette, grep, grep-paste,
# reading, command-line popup, and logs scenarios may allocate, as name:maximum
# pairs: the float's, the palette's, the reading's, the command line's, and the
# logs' are about 1.6 times their figures at the commit that set them (21.0,
# 287.5, 21.8, 79.5, and 75.0 for the keys j, k, a search, and n over a log
# page of 10000 lines that wrap), so a doubled figure fails; the logs'
# logs:120 was set at 75.0 before task 8.10 and kept, since the scenario
# measures logs 66.8 at Spinel 26bc71e3 now, so 120 is 1.8 times it and a
# doubled figure of 133.6 still fails; the finder's is one
# above its figure of 383.0, since the rows it styles must not cost more than
# main's, the grep's one above its 527.5, since grep-speed (the search keeps
# what a backspace takes back) lowered it from 1100, and the grep-paste's one
# above its 320.5, the one search and prompt update a paste of a string into
# the grep picker costs (it was 2097.5 with one per character).
SCENARIO_BUDGETS ?= lh-float:34 finder:384 palette:450 grep:528 reading:35 cmdline-tab:128 grep-paste:321 logs:120
# The test runner: every test program under test/ in four Spinel programs,
# the shards test/runner/shard_K.rb, compiled side by side by make test-build
# into TEST_BIN_K and run once per test through TEST_BIN, the script that runs
# a test from the shard that holds it (tools/shards.sh and tools/run_tests.sh).
# Each test program used to be its own compile of the whole library: about 25
# seconds of Spinel's analysis and 10 to 40 of C compile, 50 times over; the
# one program that held them all took 70 seconds of analysis, and four shards
# side by side 45 to 55 (the design of compile-root-cause). TEST_RUNNER is the
# whole runner in one program, which requires every shard: the root of make
# analysis-budget, make diagnose, and make build-baseline.
TEST_RUNNER := test/runner/run_all.rb
TEST_SHARDS := 1 2 3 4
TEST_BIN    := build/test/run_all
SHARD_TARGETS := $(addprefix test-build-shard-,$(TEST_SHARDS))
# The development build of the test runner, of one test (make test-one),
# and of spinel-doctor's checks: Spinel's -O 0, and for the runner and one
# test also --incremental, which cuts the C into units and takes the object
# of every unit whose text did not change from SPINEL_CACHE_DIR. Both are
# documented development modes of Spinel: the same answers, slower code.
# The release binary, build/bin/carat, never gets them: make build compiles
# it with spin build at -O 2. On four cores the runner's C compiled in 9 s
# at -O 0, 30 s at -O 1, and 46 s at -O 2; a warm cache leaves about 2 s.
TEST_OPT    ?= 0
DEV_FLAGS   := -O $(TEST_OPT) --incremental
# The checks every compile carries (tools/spinel_warnings.sh): --warn-widen
# prints each slot Spinel widens to untyped and --strict-rbs refuses a
# signature the code contradicts; the guard fails a build on either.
RBS_FLAGS   := --warn-widen --strict-rbs
export SPINEL_CACHE_DIR ?= $(CURDIR)/build/spinel-cache
# The days make cache-prune keeps an object for since it was last read.
CACHE_DAYS ?= 7
# The development build of the editor (make dev-build): bin/carat.rb with
# DEV_FLAGS into DEV_BIN, which CI's smoke test runs on pull requests in
# place of the release build. On four cores its C compiled in 2.5 s cold
# against 15 s for the release build at -O 2;
# the analysis, about 28 s, is the same for both (27.9 s at d6d4a5f0).
# It is kept out of build/bin, so spin build never takes it for an up to
# date release binary.
DEV_BIN     := build/dev/carat
# The editor binary the smoke test runs (test/smoke_editor.rb reads it):
# the release build by default, DEV_BIN when CI, whose stages leave out
# build on a pull request, passes CARAT_BIN.
export CARAT_BIN ?= build/bin/carat
# The tests make test-run runs: every test/*.rb when empty, e.g.
# make test-run TESTS=test/smoke_editor.rb.
TESTS      ?=
# The parts make test-timing times, each a make target run in turn: the runner's
# compile, the tests, the generators check, the tools tests, and make test-one
# when T names a test.
PARTS      ?= test-build test-run generators-check tools-test $(if $(T),test-one)
# The benchmark binary make bench-budget builds with DEV_FLAGS: it counts
# objects, not time, and every scenario allocated the same objects and
# bytes per key at -O 0 as at -O 2, so it needs no release build. make
# bench and make profile, which measure time, keep -O 2 in build/bench/keys.
BUDGET_BIN  := build/bench/keys-budget
# T names the test program of make test-one and make diagnose-one.
T          ?=
# The spinel-doctor legs make diagnose skips. The behavior leg compares
# against a CRuby, which this project never runs. make diagnose runs by
# hand, in no stage: the compiles that already run carry its legs that can
# fail (SPINEL_WARN_UNRESOLVED in dev_compile, test-one, build, and
# gen-config; the compile itself fails on an unsupported construct), and the
# inference and advice legs report at info severity and never fail.
DIAGNOSE_SKIP ?= behavior
# The legs make diagnose also skips on the test runner, which holds every
# test program and analyzes in about 70 s, three times in the doctor: the build,
# the unsupported constructs, the unresolved calls, and the requires are what
# make test-build's compile carries and checks (the same flags, and
# SPINEL_WARN_UNRESOLVED), so diagnose reads the report test-build wrote
# ($(TEST_BIN).timing, through the guard) when no file of DIAGNOSE_INPUTS is
# newer than it, and runs make test-build to write it otherwise. What the
# doctor still runs on the runner are its inference and advice legs.
DIAGNOSE_RUNNER_SKIP ?= build,unsupported,unresolved,requires
DIAGNOSE_INPUTS ?= carat.rb carat test
# A Spinel warning fails every target that compiles with Spinel
# (tools/spinel_warnings.sh): dev-build, test-build, and bench-budget
# check the report they write; test-one, bench, and types run the compile
# through its run mode, which streams Spinel's standard error and keeps it
# beside their output (ONE_DIR, BENCH_KEYS, TYPES_RBS), test-one in the
# report of its phases (dev_compile, below);
# build and gen-config keep spin's in BUILD_LOG and GEN_CONFIG_LOG and,
# on a warning, remove the binaries spin wrote (BUILD_BINS, GEN_CONFIG_BIN),
# since spin compiles nothing while a binary is newer than its sources and
# a second run would pass silently; and
# diagnose and diagnose-one run spinel-doctor with the script as its
# compiler, which collects the warnings of every root in DIAGNOSE_LOG.
SPINEL_WARNINGS := sh tools/spinel_warnings.sh check
SPINEL_RUN := sh tools/spinel_warnings.sh run
# The guard has no scope: every compile fails on a widened slot or a
# --strict-rbs error wherever it starts or is located (the slots Spinel makes
# itself, the ones of a signature that says untyped, and the ones born in a
# file bundled with the toolchain are counted apart). RBS_WIDEN_SCOPE and
# RBS_STRICT_SCOPE, the lists the layers' sprints used to extend, are gone, and
# make refuses a run that sets either, so nothing narrows a build silently.
ifneq ($(origin RBS_WIDEN_SCOPE)$(origin RBS_STRICT_SCOPE),undefinedundefined)
$(error RBS_WIDEN_SCOPE and RBS_STRICT_SCOPE are gone: every compile fails on a widened slot or a --strict-rbs error wherever it starts, see docs/spinel-notes.md)
endif
# ESCAPE_BUDGET, the file of held escape counts a tools test names (a stub
# toolchain's slots are no measure of the editor's), would turn the ratchet of
# every compile off, so make refuses it unless a tools test sets its marker.
ifneq ($(origin ESCAPE_BUDGET),undefined)
ifndef CARAT_TOOLS_TEST
$(error ESCAPE_BUDGET turns the escape ratchet off and is for the tools tests alone: unset it)
endif
endif
BUILD_LOG    ?= build/release.log
DIAGNOSE_LOG ?= build/diagnose/warnings.log
GEN_CONFIG_LOG ?= build/gen-config.log
# every bin/*.rb, as spin build compiles them, so a new program has its
# binary removed on a warning too
BUILD_BINS   ?= $(patsubst bin/%.rb,build/bin/%,$(wildcard bin/*.rb))
GEN_CONFIG_BIN ?= build/bin/carat-gen-config
# What make build shares with make gen-config: spin build compiles every
# bin/*.rb, carat-gen-config among them, with the flags make gen-config
# compiles it with, so a passing build stamps that binary with the key of
# make gen-config (GEN_CONFIG_KEY), and make gen-config, which make check runs
# after make build, finds it up to date. Empty, and nothing shared, when the
# build does not write GEN_CONFIG_BIN (a stub run of the tools tests).
BUILD_SHARES = $(filter $(GEN_CONFIG_BIN),$(BUILD_BINS))
# make build's freshness: spin build -- FLAGS never takes a binary for up to
# date (spin skips a build only when it is given no flags, and every compile
# of carat carries RBS_FLAGS), so make build keeps a stamp of its own, written
# after a build that passed with the flags and the binaries it compiled (so a
# stub run of the tools tests, whose binaries are elsewhere, never makes a real
# build look current), and compiles
# again only when the stamp, a binary, or the flags are missing or changed, or
# a file of BUILD_INPUTS or the installed spinel is newer than the stamp.
BUILD_STAMP  ?= build/build.stamp
BUILD_INPUTS ?= bin carat carat.rb spin.toml
ONE_DIR      := build/test-one
# The compiled test of make test-one, which T names.
ONE_BIN       = $(ONE_DIR)/$(basename $(notdir $(T)))
BENCH_KEYS   := build/bench/keys
PROFILE_BIN  := build/profile/keys
# make types writes its signatures into a hidden directory, which spin does
# not scan: a file under build/ would be read by every later compile, which
# fails on its doubled namespace separators.
TYPES_RBS    := tmp/.types/carat.rbs
# The analysis budget (tools/analysis_budget.sh): the most re-narrowing
# rounds Spinel's analysis of a compile root may take, which fails, and
# the analysis milliseconds above which it only warns, since time depends
# on the machine. make test-build checks the test runner's own report, so
# the budget costs no second analysis; make analysis-budget compiles
# ANALYSIS_ROOTS to C one after another and checks them. The figures move
# with each Spinel pin, so none is kept here: make dev-build and make
# test-build print each root's analysis time, and the check its rounds.
ANALYSIS_ROOTS  ?= bin/carat.rb $(TEST_RUNNER)
ANALYSIS_ROUNDS ?= 1
ANALYSIS_MS     ?= 30000
# The root compiled beside the one dev-build checks, which make dev-bench sets
# (bench/keys.rb): the ANALYSIS_MS warning of a compile that ran beside another
# says so (tools/analysis_budget.sh), and make dev-build alone, the compile CI
# runs, says nothing of the kind.
ANALYSIS_BESIDE ?=
# The regression guard of a Spinel bump: the analysis milliseconds of a
# root over its an_cls_facts milliseconds, which fails when over the bound
# (tools/analysis_budget.sh). A pass of the analysis that gets slower leaves
# an_cls_facts alone and raises the ratio, as the bump to 5d4a2888 did about
# fivefold (the runner's 5.9 became 28.2, the editor's 4.1 became 10.6). The
# bounds are set at the d6d4a5f0 figures with a small margin, 6.2 for the
# test runner (measured 4.8 to 6.1) and 4.4 for the other roots (measured
# 3.9 to 4.2), and are only ever tightened, never raised: see the design of
# the change build-repeats for the figures each was set from.
ANALYSIS_RATIO        ?= 4.4
ANALYSIS_RATIO_RUNNER ?= 6.2
ANALYSIS_BOUNDS = MAX_RATIO=$(ANALYSIS_RATIO) MAX_RATIO_FOR="$(TEST_RUNNER)=$(ANALYSIS_RATIO_RUNNER) $(foreach k,$(TEST_SHARDS),test/runner/shard_$(k).rb=$(ANALYSIS_RATIO_RUNNER))"
# The ratio moves by about a fifth between runs of one tree with the load of
# the machine, so a root over its bound is compiled to C once more (no C
# compiler time) and fails only when that compile is over it too:
# $(call ratio_repeat,ROOT,OUTPUT) is the command tools/analysis_budget.sh --check
# runs, which writes Spinel's phase report to its argument with the flags of
# every compile (RBS_FLAGS): Spinel refuses a compile for a --strict-rbs error
# anywhere and nothing compiles again without the flag, so the first compile
# has already passed them.
ratio_repeat = RATIO_REPEAT='SP_TIMING=1 $(SPINEL_RUN) ratio-repeat "$$1" "$(1) did not compile" -- spinel $$(spin flags) $(1) -c -O $(TEST_OPT) $(RBS_FLAGS) -o $(2).repeat.c > /dev/null'
# The build-time baseline (tools/build_baseline.sh): make build-baseline
# compiles the test of T (default test/editor_motions.rb) and the runner as
# make test-one and make test-build do, with --warn-widen besides, cold,
# warm, and after a one-line edit of BASELINE_EDIT, in a copy of the tree
# under BASELINE_DIR, and prints one row per compile.
BASELINE_EDIT  ?= carat/domain/buffer.rb
BASELINE_DIR   ?= build/baseline
BASELINE_FLAGS  = $(DEV_FLAGS) $(RBS_FLAGS)
# Where the widened slots start (tools/widen_origins.sh): make widen-origins
# compiles the root of T (default bin/carat.rb) to C with --warn-widen into
# WIDEN_DIR and prints the WIDEN_TOP files and origins with most slots.
WIDEN_ROOT  ?= bin/carat.rb
WIDEN_TOP   ?= 15
WIDEN_DIR   ?= build/widen
WIDEN_FLAGS  = -c -O $(TEST_OPT) $(RBS_FLAGS)
# Prints one line from the phase report of a development build: the
# analysis time, the units of C, how many missed the cache and were
# compiled, and the C compile's wall time, so a log shows how much of the
# compile cache a build reused.
UNIT_SUMMARY := awk '/^spinel-timing: phase=analysis / { a = $$3 } /^spinel-timing: phase=cc_compile / { sub(/^spinel-timing: phase=cc_compile /, ""); print "analysis " a ", C compile " $$0; exit }'
# What decides a stamped compile besides Spinel's version and flags (the key of
# tools/up_to_date.sh): the pin, the development flags, and the checks.
UP_KEY = $(SPINEL_REF) $(DEV_FLAGS) $(RBS_FLAGS)
# The same for make types and make gen-config, whose compiles carry no
# development flags (spin build takes none either, so its own up-to-date check
# never skips with the checks on): the pin, the checks, and the kind.
TYPES_KEY      = $(SPINEL_REF) $(RBS_FLAGS) types
GEN_CONFIG_KEY = $(SPINEL_REF) $(RBS_FLAGS) gen-config
# The timed development compile of dev-build, test-build, test-one, and bench-budget:
# $(call dev_compile,LABEL,ROOT,OUTPUT,FAILURE) compiles ROOT with DEV_FLAGS
# into OUTPUT, with Spinel's phase report in OUTPUT.timing, fails with
# "LABEL: FAILURE" or on a warning (tools/spinel_warnings.sh), and prints
# the unit summary. A fifth argument, any word, makes the compile stamped
# (tools/up_to_date.sh): it begins by removing the binary and its stamp,
# a compile that fails or warns removes them again, and one that passed
# writes the stamp, so no stale binary is left to run. It sets SPINEL_WARN_UNRESOLVED, so Spinel prints a
# warning line for each unresolved call or constant, which the same guard
# fails: the leg of make diagnose that finds them, in the compile itself.
define dev_compile
	@mkdir -p $(dir $(3))
	$(if $(5),$(dev_compile_stamped),$(dev_compile_plain))
endef
define dev_compile_plain
	@rm -f $(3)
	@echo "spinel $(2) $(DEV_FLAGS) $(RBS_FLAGS) -o $(3)"
	@SP_TIMING=1 SPINEL_WARN_UNRESOLVED=1 $(SPINEL_RUN) $(1) $(3).timing "$(4)" -- spinel $$(spin flags) $(2) $(DEV_FLAGS) $(RBS_FLAGS) -o $(3)
	@$(UNIT_SUMMARY) $(3).timing
endef
define dev_compile_stamped
	@$(dev_compile_stamped_sh)
endef
# The shell text of the stamped compile, which make test-one also runs inside
# its own recipe line when the runner is not up to date for the test.
define dev_compile_stamped_sh
if why=$$(sh tools/up_to_date.sh check $(3) $(2) "$(UP_KEY)"); then \
	  echo "$(1): $(2) up to date, no compile ($(3))"; \
	else \
	  echo "$(1): $$why"; \
	  sh tools/up_to_date.sh begin $(3); \
	  echo "spinel $(2) $(DEV_FLAGS) $(RBS_FLAGS) -o $(3)"; \
	  SP_TIMING=1 SPINEL_WARN_UNRESOLVED=1 $(SPINEL_RUN) $(1) $(3).timing "$(4)" -- spinel $$(spin flags) $(2) $(DEV_FLAGS) $(RBS_FLAGS) -o $(3) \
	    || { sh tools/up_to_date.sh drop $(3); exit 1; }; \
	  sh tools/up_to_date.sh stamp $(3) $(2) "$(UP_KEY)"; \
	  $(UNIT_SUMMARY) $(3).timing; \
	fi
endef
# The canonical stage list: make check runs it in order, and CI runs the
# same targets but gates, which need the branch's history, which a pull
# request's checkout lacks; diagnose is no stage, a second analysis of every
# root for legs the compiles already carry, left to run by hand; build,
# the release build, runs with its smoke test only on a push to main
# (.github/workflows/main.yml), pull requests smoke testing dev-build. docs-lint
# comes right after doctor: it needs no build and fails in a second.
# dev-bench, dev-build and bench-budget side by side in one make -j 2, is no
# stage: CHECK_STAGES, FAST_STAGES, and CI keep naming both of its targets, so
# every check stays in every list, and the target is for a hand that wants the
# two compiles at once (docs/deferred.md holds naming it in the lists).
# generators-check follows the tests: it copies the tree, runs the five
# generators there, and compiles, lints, and tests the copy, so it takes a
# second full analysis of the library; it is not one of FAST_STAGES, the push
# runs the tests but not that copy, and CI runs it in the job generators beside the tests.
CHECK_STAGES := doctor docs-lint build dev-build config-current test-build test-run generators-check no-cruby bench-budget metrics tools-test gates
# The stages a push needs, which make stages prints and the workflow runs
# each through make check-stage S=NAME (tools/workflow.sh stages names those a
# branch's diff needs, build and this whole list for a code change, a test
# keeping the two the same): the one CI leaves out, the tests, the measurement
# (metrics and the builds it reads), and tools-test, which tests the tools,
# agents, and workflow file of the delivery workflow (tools/ci_scope.sh counts those as
# code for CI too). Every other stage runs once, in CI, on every pull
# request, except build, which runs on a push to main
# (.github/workflows/main.yml).
FAST_STAGES := docs-lint dev-build test-build test-run bench-budget metrics tools-test gates
# The measurement make metrics writes from the builds of dev-build,
# test-build, and bench-budget (tools/metrics.sh), and the base make
# metrics-compare compares it with: CI restores the measurement of the last
# push to main there.
METRICS_OUT  := build/metrics/current.tsv
BASE_METRICS ?= build/metrics/base.tsv
# The generated files make config-current checks.
GENERATED    := carat/domain/default_config.rb carat/plugins/registry.rb
# OpenSpec at one exact version, never a tag the registry moves: it runs
# beside the push credentials. tools/spec_validate.sh reads this line; the
# contributor's npx case in tools/agent_guard.sh and CLAUDE.md's OpenSpec
# line name the same package, which tools test cases keep equal; a bump edits
# all three, the guard's refusal naming OPENSPEC_PACKAGE rather than the
# version.
OPENSPEC_PACKAGE := @fission-ai/openspec@2.1.1
OPENSPEC   := OPENSPEC_TELEMETRY=0 npx -y $(OPENSPEC_PACKAGE)

# tools/noruby holds a ruby that refuses to run and exits 127. It comes first
# on the PATH of every recipe, so no target can start a CRuby installed on
# the machine: spin test compares a test program that has no .expected
# snapshot against `ruby` from the PATH, and Spinel's own Makefile probes
# `ruby -rprism`; both reach the stub instead. The installed toolchain comes
# next, so after make toolchain every other target finds spinel, spin, and
# spinel-doctor with no shell setup. The override keeps both in front even
# when PATH is given on the make command line.
NORUBY := $(CURDIR)/tools/noruby
override export PATH := $(NORUBY):$(PREFIX)/bin:$(PATH)

.DEFAULT_GOAL := help

# ---------------------------------------------------------------- toolchain

# Spinel's own build runs a CRuby script, tools/gen_respond_to_tables.rb, to
# generate lib/spinel_rt_responds_generated.h, a header that is not in
# Spinel's git. tools/spinel/spinel_rt_responds_generated.h is that script's
# output at the pinned commit SPINEL_REF, copied into this repository so that
# no Ruby interpreter is needed to build the toolchain. The toolchain target
# copies it into the checkout after the checkout step and before make deps,
# so the copy is newer than its prerequisites and Spinel's rule leaves it
# alone. It is a pure function of Spinel's sources. A bump regenerates it
# in the same pull request with make spinel-header, before make toolchain:
# tools/spinel/gen_respond_to_tables.rb is the part of Spinel's script that
# reads the sources, compiled by the Spinel already installed, so no CRuby
# is needed for that either.
SPINEL_GENERATED_HEADER := tools/spinel/spinel_rt_responds_generated.h
SPINEL_HEADER_GEN := tools/spinel/gen_respond_to_tables.rb
SPINEL_HEADER_BIN := build/spinel/gen_respond_to_tables

# Fetches SPINEL_REF into SPINEL_SRC and checks it out (toolchain and
# spinel-header): a new repository here, on the one line that holds the
# address of the clone, the URL the rules allow, then tools/spinel_checkout.sh,
# which reads no global git configuration and refuses a risky key or a hook
# in the shared checkout.
define spinel_checkout
	@if [ ! -d "$(SPINEL_SRC)/.git" ]; then \
	  echo "Initializing Spinel checkout in $(SPINEL_SRC)"; \
	  git init -q "$(SPINEL_SRC)"; \
	  git -C "$(SPINEL_SRC)" remote add origin "https://github.com/$(SPINEL_REPO)"; \
	fi
	sh tools/spinel_checkout.sh "$(SPINEL_SRC)" "$(SPINEL_REF)"
endef

## toolchain: fetch the pinned Spinel commit SPINEL_REF into SPINEL_SRC (default tmp/.spinel), build it without Ruby, and install spinel, spin, and spinel-doctor under PREFIX (default tmp/.toolchain)
toolchain:
	$(spinel_checkout)
	cp "$(SPINEL_GENERATED_HEADER)" "$(SPINEL_SRC)/lib/spinel_rt_responds_generated.h"
	$(MAKE) -C "$(SPINEL_SRC)" deps
	$(MAKE) -C "$(SPINEL_SRC)"
	$(MAKE) -C "$(SPINEL_SRC)" install PREFIX="$(PREFIX)"
	@echo
	@echo "Installed spinel, spin, and spinel-doctor ($(SPINEL_REF)) under $(PREFIX)/bin."
	@echo "The make targets find them there automatically; no PATH change is needed."

## spinel-source: fetch SPINEL_REF into SPINEL_SRC and check it out, and build nothing: CI runs it before make tools-test, since its cache holds the installed toolchain alone and the upstream probes of tools/spinel_pin_test.sh read Spinel's sources at the pin
spinel-source:
	$(spinel_checkout)

## spinel-header: regenerate the vendored tools/spinel/spinel_rt_responds_generated.h for SPINEL_REF without Ruby: fetch SPINEL_REF into SPINEL_SRC, compile tools/spinel/gen_respond_to_tables.rb with the installed spinel, and run it on the checkout; a bump runs it after changing SPINEL_REF and before make toolchain
spinel-header:
	@command -v spinel >/dev/null 2>&1 || { echo "spinel-header: no spinel installed; run make toolchain at the current pin first" >&2; exit 1; }
	$(spinel_checkout)
	@mkdir -p "$(dir $(SPINEL_HEADER_BIN))"
	@$(SPINEL_RUN) spinel-header "$(SPINEL_HEADER_BIN).log" "$(SPINEL_HEADER_GEN) did not compile" -- spinel "$(SPINEL_HEADER_GEN)" $(RBS_FLAGS) -o "$(SPINEL_HEADER_BIN)"
	"$(SPINEL_HEADER_BIN)" "$(SPINEL_SRC)" > "$(SPINEL_HEADER_BIN).h"
	mv "$(SPINEL_HEADER_BIN).h" "$(SPINEL_GENERATED_HEADER)"
	@git diff --stat -- "$(SPINEL_GENERATED_HEADER)"

## toolchain-clean: remove SPINEL_SRC and PREFIX, the Spinel checkout and the installed toolchain (default tmp/.spinel and tmp/.toolchain), and nothing else, so the worktrees under tmp/ stay; a directory not under this repository's tmp/ (or spelled with .., or as tmp/ itself with trailing slashes) is refused and nothing is removed
toolchain-clean:
	@for dir in "$(SPINEL_SRC)" "$(PREFIX)"; do \
	  bare=$$(printf '%s' "$$dir" | sed 's|//*$$||'); \
	  case "$$bare" in \
	    *..*) echo "toolchain-clean: $$dir has .., refusing to remove anything" >&2; exit 1 ;; \
	    */.|*/./*) echo "toolchain-clean: $$dir has a . part, refusing to remove anything" >&2; exit 1 ;; \
	    "$(CURDIR)/tmp/"?*) ;; \
	    *) echo "toolchain-clean: $$dir is not under $(CURDIR)/tmp, refusing to remove anything" >&2; exit 1 ;; \
	  esac; \
	done; \
	rm -rf "$(SPINEL_SRC)" "$(PREFIX)"

## spinel-rev: print the Spinel commit the build is pinned to, which SPINEL_REF must be (40 hex digits), used as the CI cache key; anything else fails
spinel-rev:
	@if echo "$(SPINEL_REF)" | grep -qE '^[0-9a-f]{40}$$'; then \
	  echo "$(SPINEL_REF)"; \
	else \
	  echo "spinel-rev: SPINEL_REF=$(SPINEL_REF) is not a commit (40 hex digits)" >&2; exit 1; \
	fi

## doctor: check that spinel, spinel-doctor, spin, a C compiler, make, git, curl, and node for OpenSpec are available, and that the ruby every target reaches is the refusing stub in tools/noruby, never a CRuby
doctor:
	@ok=1; \
	for tool in spinel spinel-doctor spin cc make git curl node; do \
	  if command -v $$tool >/dev/null 2>&1; then echo "ok       $$tool: $$(command -v $$tool)"; \
	  else echo "missing  $$tool"; ok=0; fi; \
	done; \
	ruby=$$(command -v ruby || true); \
	if [ "$$ruby" = "$(NORUBY)/ruby" ]; then \
	  "$$ruby" -v >/dev/null 2>&1; status=$$?; \
	  if [ $$status -eq 127 ]; then echo "ok       ruby: refused (stub)"; \
	  else echo "error    ruby: the stub $$ruby exited $$status instead of refusing with 127"; ok=0; fi; \
	elif [ -z "$$ruby" ]; then echo "missing  ruby: the stub $(NORUBY)/ruby is not on the make PATH"; ok=0; \
	else echo "error    ruby: $$ruby would be reached instead of the stub $(NORUBY)/ruby"; ok=0; fi; \
	test $$ok -eq 1

## no-cruby: prove that a test program without a snapshot fails instead of being compared against a CRuby: run spin test on a one-line program in a temporary project outside the repository and require the stub's refusal
no-cruby:
	@dir=$$(mktemp -d "$${TMPDIR:-/tmp}/carat-no-cruby.XXXXXX"); \
	trap 'rm -rf "$$dir"' EXIT; \
	mkdir "$$dir/test"; \
	printf '[package]\nname = "probe"\nversion = "0.1.0"\n' > "$$dir/spin.toml"; \
	echo 'puts "probe"' > "$$dir/test/probe.rb"; \
	if (cd "$$dir" && spin test) > "$$dir/report" 2>&1; then \
	  cat "$$dir/report"; \
	  echo "no-cruby: spin test passed a program without a snapshot, so it compared against an interpreter" >&2; exit 1; \
	fi; \
	if ! grep -q "carat never runs a CRuby interpreter; refused: ruby" "$$dir/report"; then \
	  cat "$$dir/report"; \
	  echo "no-cruby: spin test failed, but not because it reached the ruby stub" >&2; exit 1; \
	fi; \
	sed 's/^/  /' "$$dir/report"; \
	echo "no-cruby: spin test reached $$(command -v ruby) and failed the program without a snapshot, as it must"

# -------------------------------------------------------------------- build

## build: compile every bin/*.rb into build/bin and print how to run the editor from anywhere; with the sources, the flags, and the toolchain unchanged since the last build that passed, and every binary there, it compiles nothing (BUILD_STAMP)
build:
	@if [ -f "$(BUILD_STAMP)" ] && [ "$$(cat "$(BUILD_STAMP)")" = "$(RBS_FLAGS) $(BUILD_BINS)" ] \
	  && [ -z "$$(for b in $(BUILD_BINS); do [ -x "$$b" ] || echo "$$b"; done)" ] \
	  && [ -z "$$(find $(BUILD_INPUTS) "$(PREFIX)/bin/spinel" -newer "$(BUILD_STAMP)" 2> /dev/null | head -n 1)" ]; then \
	  echo "spin build: up to date, no source, flag, or toolchain changed since the last build"; \
	else \
	  rm -f "$(BUILD_STAMP)"; \
	  echo "spin build"; \
	  $(if $(BUILD_SHARES),sh tools/up_to_date.sh begin $(GEN_CONFIG_BIN);) \
	  SPINEL_WARN_UNRESOLVED=1 $(SPINEL_RUN) build $(BUILD_LOG) "spin build failed" -- spin build -- $(RBS_FLAGS) || { rm -f $(BUILD_BINS); $(if $(BUILD_SHARES),sh tools/up_to_date.sh drop $(GEN_CONFIG_BIN);) exit 1; }; \
	  $(if $(BUILD_SHARES),sh tools/up_to_date.sh stamp $(GEN_CONFIG_BIN) bin/carat-gen-config.rb "$(GEN_CONFIG_KEY)";) \
	  mkdir -p "$$(dirname "$(BUILD_STAMP)")" && echo "$(RBS_FLAGS) $(BUILD_BINS)" > "$(BUILD_STAMP)"; \
	fi
	@echo
	@echo "Built $(CURDIR)/build/bin/carat"
	@echo "To run it from anywhere, add an alias to your shell profile (~/.bashrc, ~/.zshrc, or ~/.config/fish/config.fish):"
	@echo "  bash and zsh:  alias carat='$(CURDIR)/build/bin/carat'"
	@echo "  fish:          alias carat '$(CURDIR)/build/bin/carat'"
	@echo "Or run make install PREFIX=dir to copy it to dir/bin, a directory on your PATH, instead."

## dev-build: compile the editor bin/carat.rb with the development flags (-O TEST_OPT, --incremental) into build/dev/carat, the binary CI's smoke test runs on pull requests (make test-run CARAT_BIN=build/dev/carat); make build stays the release build; it skips the compile when the binary is up to date (build/dev/carat.stamp, tools/up_to_date.sh)
dev-build:
	$(call dev_compile,dev-build,bin/carat.rb,$(DEV_BIN),bin/carat.rb did not compile,stamped)
	ANALYSIS_BESIDE="$(ANALYSIS_BESIDE)" $(ANALYSIS_BOUNDS) $(call ratio_repeat,bin/carat.rb,$(DEV_BIN)) sh tools/analysis_budget.sh --check $(ANALYSIS_ROUNDS) $(ANALYSIS_MS) bin/carat.rb $(DEV_BIN).timing

## dev-bench: make dev-build and make bench-budget side by side, in one make -j 2 (the editor and the key benchmark, each compiled and checked as its own target does, a failure or a warning of either failing this one, and the ANALYSIS_MS warning of bin/carat.rb saying it was measured beside the compile of bench/keys.rb); it is no stage, the stage lists and CI name dev-build and bench-budget; at d6d4a5f0 a pass took 38 s against 72 s one after the other (the design of the change verify-speed, Joint figures)
dev-bench:
	@$(MAKE) --no-print-directory -j 2 --output-sync=target ANALYSIS_BESIDE=bench/keys.rb dev-build bench-budget

## run: build and run the editor on FILE (default README.md), e.g. make run FILE=path/to/file
run:
	spin run carat -- "$(FILE)"

## install: copy the built executables to PREFIX/bin (default tmp/.toolchain/bin, the PATH of every make target); PREFIX=dir installs into dir/bin (no RBS checks: spin install takes no compiler flags)
install:
	spin install --prefix "$(PREFIX)/bin"
	@echo "Installed $(PREFIX)/bin/carat. Run make install PREFIX=dir to install into dir/bin, a directory on your own PATH."

## pack: write a self-contained C source tree to dist/ that builds without Spinel (no RBS checks: spin pack takes no compiler flags)
pack:
	spin pack --out dist

## clean: remove build output
clean:
	spin clean
	rm -rf dist

# --------------------------------------------------------------------- test

## test: compile the editor (make build; the smoke test runs build/bin/carat) and the test runner (make test-build), then run every test from the runner against its committed snapshot (make test-run); a compile failure stops before any test runs
test: build test-build test-run

## test-build: compile the shards of the test runner, every test program in four, side by side into build/test/run_all_K with the development flags (-O 0, --incremental), check the analysis of each against the analysis budget, and write build/test/run_all, which runs a test from its shard, and build/test/run_all.timing, the report of the slowest shard; a shard whose compile is up to date is skipped (build/test/run_all_K.stamp)
test-build:
	@$(MAKE) --no-print-directory -j $(words $(TEST_SHARDS)) --output-sync=target $(SHARD_TARGETS)
	sh tools/shards.sh dispatcher $(TEST_BIN)
	sh tools/shards.sh report $(TEST_BIN)

# One shard: its compile and the check of its own report, which is how a
# shard over the ratio or the rounds fails the build.
$(SHARD_TARGETS): test-build-shard-%:
	$(call dev_compile,test-build,test/runner/shard_$*.rb,$(TEST_BIN)_$*,test/runner/shard_$*.rb did not compile; no test ran,stamped)
	$(ANALYSIS_BOUNDS) $(call ratio_repeat,test/runner/shard_$*.rb,$(TEST_BIN)_$*) sh tools/analysis_budget.sh --check $(ANALYSIS_ROUNDS) $(ANALYSIS_MS) test/runner/shard_$*.rb $(TEST_BIN)_$*.timing

## test-run: run every test from the compiled runner (or the TESTS named, e.g. TESTS=test/smoke_editor.rb), each in its own process, 4 at a time (RUN_TESTS_JOBS), and compare its output with its committed snapshot, printed in the order of the tests; the smoke test runs CARAT_BIN (default build/bin/carat); make test-build compiles the runner
test-run:
	sh tools/run_tests.sh $(TEST_BIN) $(TESTS)

## test-one: run one test against its snapshot, e.g. make test-one T=test/domain_buffer.rb, from build/test/run_all when the shard that holds the test is up to date for every file the test loads (build/test/run_all_K.stamp, tools/up_to_date.sh), and otherwise by compiling the test alone, which keeps Spinel's phase report in build/test-one/NAME.timing, prints its unit summary as dev-build does, and skips the compile, saying so, when build/test-one/NAME is up to date; its outputs are kept in build/test-one; a smoke test builds the editor first
test-one:
	@case "$(T)" in test/*.rb) ;; *) echo "usage: make test-one T=test/NAME.rb" >&2; exit 2 ;; esac
	@case "$(T)" in test/smoke_*) $(MAKE) --no-print-directory build ;; esac
	@mkdir -p $(ONE_DIR)
	@k=$$(sh tools/shards.sh list | awk -v n="$(basename $(notdir $(T)))" '$$2 == n { print $$1 }'); \
	if [ -z "$$k" ]; then why="$(T) is in no shard"; \
	elif [ ! -x $(TEST_BIN) ]; then why="no runner at $(TEST_BIN)"; \
	elif unfinished=$$(for s in $(TEST_BIN)_*.stamp; do [ $(TEST_BIN) -ot $$s ] && echo $$s; done | head -n 1) && [ -n "$$unfinished" ]; then why="the last test-build did not finish: $(TEST_BIN) is older than $$unfinished"; \
	elif why=$$(sh tools/up_to_date.sh check $(TEST_BIN)_$$k test/runner/shard_$$k.rb "$(UP_KEY)" $(T)); then why=; \
	fi; \
	if [ -z "$$why" ]; then \
	  echo "test-one: $(T) runs from the runner $(TEST_BIN)_$$k, up to date for every file it loads"; \
	  RUN_TESTS_OUT=$(ONE_DIR) sh tools/run_tests.sh $(TEST_BIN) $(T) \
	    || { echo "test-one: $(T) failed from the runner $(TEST_BIN)_$$k; its output is $(ONE_BIN).out"; exit 1; }; \
	else \
	  echo "test-one: not from the runner: $$why"; \
	  $(call dev_compile_stamped_sh,test-one,$(T),$(ONE_BIN),$(T) did not compile); \
	  RUN_TESTS_OUT=$(ONE_DIR) sh tools/run_tests.sh $(ONE_BIN) $(T) \
	    || { echo "test-one: $(T) failed from its own compile $(ONE_BIN); its output is $(ONE_BIN).out"; exit 1; }; \
	fi

## test-timing: time each part of PARTS (default test-build, test-run, generators-check, tools-test, and test-one when T names a test), one make target after the other, then print the report of tools/test_timing.sh: the seconds of each part, of each shard's phases (analysis, C generation, C compile, the units of C the cache served and missed), of each test, and of make test-one; a part that fails is reported and fails the target after the others ran
test-timing:
	@mkdir -p $(dir $(TEST_BIN))
	@: > $(dir $(TEST_BIN))parts.tsv
	@status=0; \
	for part in $(PARTS); do \
	  PARTS_FILE=$(dir $(TEST_BIN))parts.tsv sh tools/test_timing.sh part $$part $(MAKE) --no-print-directory $$part || status=1; \
	done; \
	sh tools/test_timing.sh report $(dir $(TEST_BIN)) $(ONE_DIR); \
	exit $$status

## lint: compile and run only the lint test program (make test-one T=test/lint.rb)
lint:
	@$(MAKE) --no-print-directory test-one T=test/lint.rb

## snapshots: compile the editor and the test runner, then rewrite every test's .expected snapshot from the runner's output, standard output and error together as make test compares them, and fail after the loop when the runner exited nonzero on a test; review the diff before committing
snapshots: build test-build
	@status=0; \
	for t in test/*.rb; do \
	  name=$$(basename $$t .rb); \
	  $(TEST_BIN) $$name > $$t.expected 2>&1; code=$$?; \
	  echo "wrote $$t.expected"; \
	  if [ $$code -ne 0 ]; then echo "snapshots: $$name exited $$code; its snapshot holds what it printed" >&2; status=1; fi; \
	done; \
	exit $$status
	@echo "Snapshots come from the Spinel binaries, never from CRuby. Review the diff before committing."

## diagnose: run spinel-doctor on every compile root, bin/*.rb and the test runner, which holds every test program: unsupported constructs, unresolved calls, widened slots, boxing advice, and a build at -O TEST_OPT; on the runner the doctor keeps its inference and advice legs and the rest is read from the report of make test-build (run when that report is missing or older than a source). The behavior leg is skipped: it compares against a CRuby on the path, which this project never uses and which differs from Ruby 4 output
diagnose:
	@mkdir -p $(dir $(DIAGNOSE_LOG))
	@: > $(DIAGNOSE_LOG); status=0; \
	for root in bin/*.rb $(TEST_RUNNER); do \
	  echo "== $$root"; skip=$(DIAGNOSE_SKIP); \
	  if [ "$$root" = "$(TEST_RUNNER)" ]; then \
	    skip="$$skip,$(DIAGNOSE_RUNNER_SKIP)"; \
	    if [ -f "$(TEST_BIN).timing" ] && [ -z "$$(find $(DIAGNOSE_INPUTS) -newer "$(TEST_BIN).timing" 2> /dev/null | head -n 1)" ]; then \
	      echo "the report of make test-build is current: $(TEST_BIN).timing"; \
	    else \
	      $(MAKE) --no-print-directory test-build || status=1; \
	    fi; \
	  fi; \
	  SPINEL=$(CURDIR)/tools/spinel_warnings.sh SPINEL_WARNINGS_LOG=$(abspath $(DIAGNOSE_LOG)) \
	    spinel-doctor --quiet --skip "$$skip" "$$root" -- $$(spin flags) -O $(TEST_OPT) $(RBS_FLAGS) || status=1; \
	done; \
	$(SPINEL_WARNINGS) diagnose $(DIAGNOSE_LOG) $(TEST_BIN).timing || status=1; \
	exit $$status

## diagnose-one: run spinel-doctor on one file as make diagnose does, e.g. make diagnose-one T=test/domain_buffer.rb
diagnose-one:
	@case "$(T)" in *.rb) ;; *) echo "usage: make diagnose-one T=path/NAME.rb" >&2; exit 2 ;; esac
	@mkdir -p $(dir $(DIAGNOSE_LOG))
	@: > $(DIAGNOSE_LOG); \
	echo "spinel-doctor --quiet --skip $(DIAGNOSE_SKIP) $(T) -- -O $(TEST_OPT) $(RBS_FLAGS)"; \
	SPINEL=$(CURDIR)/tools/spinel_warnings.sh SPINEL_WARNINGS_LOG=$(abspath $(DIAGNOSE_LOG)) \
	  spinel-doctor --quiet --skip $(DIAGNOSE_SKIP) "$(T)" -- $$(spin flags) -O $(TEST_OPT) $(RBS_FLAGS); \
	status=$$?; $(SPINEL_WARNINGS) diagnose-one $(DIAGNOSE_LOG) || status=1; \
	exit $$status

## bench: build the key benchmark bench/keys.rb into build/bench and run its scenarios (all, or SCENARIOS="lh j"): time per key for handling and rendering, the slowest key, bytes written, the collector's share, and allocations per key, pinned to one core when taskset exists
bench:
	@mkdir -p $(dir $(BENCH_KEYS))
	@echo "spinel bench/keys.rb $(RBS_FLAGS) -o $(BENCH_KEYS)"
	@$(SPINEL_RUN) bench $(BENCH_KEYS).log "bench/keys.rb did not compile" -- spinel $$(spin flags) bench/keys.rb $(RBS_FLAGS) -o $(BENCH_KEYS)
	BENCH_BIN=$(BENCH_KEYS) sh bench/run.sh $(SCENARIOS)

## bench-budget: build the key benchmark with the development flags into build/bench/keys-budget (allocations are the same at -O 0 as at -O 2) and fail when one key of the cursor scenario (lh) allocates ALLOC_BUDGET objects or more (default 24) or one key of the float, finder, palette, grep, reading, or cmdline-tab scenario, or of the grep-paste or logs scenario, allocates its maximum of SCENARIO_BUDGETS or more (default lh-float:34 finder:384 palette:450 grep:528 reading:35 cmdline-tab:128 grep-paste:321 logs:120, each under twice its figure but the finder's, the grep's, and the grep-paste's, which are one above their figures, at 20 and 120 keys), since a grep key takes milliseconds; the time of the grep scenario over 150,000 lines has no budget, since machines differ, and make metrics records it; CI runs it; its compile is skipped when up to date (build/bench/keys-budget.stamp)
bench-budget:
	$(call dev_compile,bench-budget,bench/keys.rb,$(BUDGET_BIN),bench/keys.rb did not compile,stamped)
	BENCH_BIN=$(BUDGET_BIN) sh bench/run.sh --budget lh $(ALLOC_BUDGET)
	BENCH_BIN=$(BUDGET_BIN) BENCH_SMALL=20 BENCH_LARGE=120 sh bench/run.sh --budgets "$(SCENARIO_BUDGETS)"

## metrics: measure the tree into build/metrics/current.tsv from the reports and the binary of dev-build, test-build, and bench-budget: the re-narrowing rounds and analysis milliseconds of both compile roots, and allocations and time per key of nine scenarios, grep's over 150,000 lines among them (or SCENARIOS="lh j")
metrics:
	sh tools/metrics.sh measure $(METRICS_OUT) $(SCENARIOS)

## metrics-compare: compare build/metrics/current.tsv with BASE_METRICS (default build/metrics/base.tsv): fail when allocations per key or re-narrowing rounds grew, warn when time grew by more than TIME_TOLERANCE percent (default 20); pass with a notice when there is no base
metrics-compare:
	sh tools/metrics.sh compare $(BASE_METRICS) $(METRICS_OUT)

## profile: build the key benchmark with spinel --profile into build/profile and, when perf works (or PERF names one that does), record the j and lh scenarios and print the top functions by self time with their Ruby names
profile:
	@mkdir -p $(dir $(PROFILE_BIN))
	@$(SPINEL_RUN) profile $(PROFILE_BIN).log "bench/keys.rb did not compile" -- spinel $$(spin flags) bench/keys.rb $(RBS_FLAGS) --profile -o $(PROFILE_BIN)
	sh bench/profile.sh $(PROFILE_BIN)

## analysis-budget: compile ANALYSIS_ROOTS (default bin/carat.rb and the test runner) to C one after another with SP_TIMING=1 and fail when Spinel's analysis of one needs more than ANALYSIS_ROUNDS re-narrowing rounds (default 1); warn when it takes more than ANALYSIS_MS milliseconds (default 30000). make test-build checks the runner's own report
analysis-budget:
	SPIN_FLAGS="$$(spin flags) $(RBS_FLAGS)" $(ANALYSIS_BOUNDS) sh tools/analysis_budget.sh $(ANALYSIS_ROUNDS) $(ANALYSIS_MS) $(ANALYSIS_ROOTS)

## build-baseline: print the build-time baseline, one row per compile: the test T (default test/editor_motions.rb) and the runner, each cold (an empty cache directory of its own), warm (the same directory again), and after a one-line edit of BASELINE_EDIT (default carat/domain/buffer.rb), all in a copy of the tree under build/baseline, with the pin, the wall seconds, the phases of Spinel's report (the analysis phase itself among them), the bytes of C, the --warn-widen count, and the peak memory of the Spinel process in megabytes (read from /proc, ? where there is none); it leaves the shared compile cache alone and takes as long as six compiles
build-baseline:
	sh tools/build_baseline.sh run $(if $(T),$(T),test/editor_motions.rb) $(TEST_RUNNER) $(BASELINE_EDIT) $(BASELINE_DIR) $(BASELINE_FLAGS)

## widen-origins: compile the root T (default bin/carat.rb; the test runner or a test program too) to C with --warn-widen into build/widen and print the slots it widened to untyped, by the side of the origin and of the file (test and its helpers against carat's own code), and the WIDEN_TOP (default 15) files and origins with most slots; it takes one compile
widen-origins:
	sh tools/widen_origins.sh run $(if $(T),$(T),$(WIDEN_ROOT)) $(WIDEN_TOP) $(WIDEN_DIR) $(WIDEN_FLAGS)

## types: print the signatures Spinel inferred for the editor, marking where inference widened to untyped; it skips the compile when tmp/.types/carat.rbs is up to date
types:
	@mkdir -p $(dir $(TYPES_RBS))
	@if sh tools/up_to_date.sh check $(TYPES_RBS) bin/carat.rb "$(TYPES_KEY)" > /dev/null; then \
	  echo "types: bin/carat.rb up to date, no compile ($(TYPES_RBS))" >&2; \
	else \
	  sh tools/up_to_date.sh begin $(TYPES_RBS); \
	  $(SPINEL_RUN) types $(TYPES_RBS).log "bin/carat.rb did not compile" -- spinel $$(spin flags) bin/carat.rb $(RBS_FLAGS) --emit-rbs -o $(TYPES_RBS) > /dev/null \
	    || { sh tools/up_to_date.sh drop $(TYPES_RBS); exit 1; }; \
	  sh tools/up_to_date.sh stamp $(TYPES_RBS) bin/carat.rb "$(TYPES_KEY)"; \
	fi
	@cat $(TYPES_RBS)

## gen-config: regenerate carat/domain/default_config.rb and carat/plugins/registry.rb from config/; it skips the compile of carat-gen-config when the binary is up to date (a passing make build stamps it), and always runs it
gen-config:
	@mkdir -p $(dir $(GEN_CONFIG_LOG))
	@if sh tools/up_to_date.sh check $(GEN_CONFIG_BIN) bin/carat-gen-config.rb "$(GEN_CONFIG_KEY)" > /dev/null; then \
	  echo "gen-config: bin/carat-gen-config.rb up to date, no compile ($(GEN_CONFIG_BIN)), then run it"; \
	else \
	  echo "spin build carat-gen-config, then run it"; \
	  sh tools/up_to_date.sh begin $(GEN_CONFIG_BIN); \
	  SPINEL_WARN_UNRESOLVED=1 $(SPINEL_RUN) gen-config $(GEN_CONFIG_LOG) "spin build carat-gen-config failed" -- spin build carat-gen-config -- $(RBS_FLAGS) \
	    || { sh tools/up_to_date.sh drop $(GEN_CONFIG_BIN); exit 1; }; \
	  sh tools/up_to_date.sh stamp $(GEN_CONFIG_BIN) bin/carat-gen-config.rb "$(GEN_CONFIG_KEY)"; \
	fi
	@$(GEN_CONFIG_BIN)

## config-current: run gen-config and fail when it changed the config mirror or the plugin registry, which were then stale
config-current:
	@before=$$(cat $(GENERATED) | cksum); \
	$(MAKE) --no-print-directory gen-config || exit 1; \
	if [ "$$(cat $(GENERATED) | cksum)" != "$$before" ]; then \
	  echo "config-current: make gen-config rewrote $(GENERATED); commit what it wrote" >&2; exit 1; \
	fi; \
	echo "config-current: $(GENERATED) match config/"

## tools-test: test the shell tools in temporary repositories: tools/ci_scope.sh, tools/spinel_warnings.sh (on the build targets with a stub toolchain), tools/metrics.sh, tools/open_pr.sh, tools/agent_guard.sh, tools/docs_lint.sh, tools/new.sh, tools/spec_validate.sh, tools/scan_text.sh and tools/rules.sh (the one scanner and its rules), tools/pr_scan.sh (the pull request scan), every gate of tools/gates.sh, passing and refusing, and tools/workflow_test.sh
tools-test:
	env -u TOOLS_TEST_ONLY -u TOOLS_TEST_LIST sh tools/tools_test.sh
	@RBS_FLAGS="$(RBS_FLAGS)" sh tools/rbs_probes.sh --skip-missing

## tools-test-changed: run only the groups of tools-test that read what this branch changed against BASE (default origin/main), by commits, working tree, and new files, through TOOLS_TEST_ONLY (tools/tools_scope.sh): the contributor's loop beside a task's own test; a shared path (docs, the Makefile, .claude, the shared helpers) or one the map does not know runs every group, and verify and CI run the whole make tools-test, never a scoped one
tools-test-changed:
	@sh tools/tools_scope.sh run $(if $(BASE),$(BASE),origin/main)

## tools-test-ci: run make tools-test the way CI does, with SPINEL_SRC at a directory of its own that holds the pin's sources and nothing else (tools/tools_ci.sh, which only reads tmp/.spinel), so a test that reads a Spinel source CI does not provide fails here before the push
tools-test-ci:
	@TOOLS_CI_SOURCE=$${TOOLS_CI_SOURCE:-pin} sh tools/tools_ci.sh run

## rbs-probes: compile a probe that widens a slot and one that contradicts a signature (tools/probes/) through the guard with RBS_FLAGS, the flags of every compile, and a clean one, and fail unless the first two fail and the third passes, so the strictness of every compile cannot be dropped silently (tools/rbs_probes.sh); make tools-test runs it with --skip-missing, so a change of documents alone, which CI tests with no toolchain, skips it
rbs-probes:
	RBS_FLAGS="$(RBS_FLAGS)" sh tools/rbs_probes.sh

## docs-lint: check the documents agents read (tools/docs_lint.sh): CLAUDE.md within 4 KiB, each agent file within 8 KiB, docs/architecture.md within its budget, no URL, email, secret, session id, or model name, each lane queue within its budget and shape, no hard-wrapped pull request text, and no backticked path that does not exist, no numbered section reference to docs/architecture.md
docs-lint:
	sh tools/docs_lint.sh

## generators-check: run the five generators of tools/new.sh in a copy of the tree, then make gen-config, lint, test-build, and test-run there, so the code they write compiles, lints, and passes its tests, and compile the header generator of tools/spinel, whose output at SPINEL_REF must be the vendored header (tools/generators_check.sh)
generators-check:
	MAKE="$(MAKE)" PREFIX="$(PREFIX)" CARAT_BIN="$(CARAT_BIN)" sh tools/generators_check.sh generators
	SPINEL_SRC="$(SPINEL_SRC)" SPINEL_REF="$(SPINEL_REF)" RBS_FLAGS="$(RBS_FLAGS)" sh tools/generators_check.sh header

## gates: run the rule gates that need only git on the branch against origin/main (trailer, content, snapshots, docs, scenarios, cases, attribution); tools/gates.sh has the rest
gates:
	sh tools/gates.sh static

## stages: print FAST_STAGES, the stages a push needs, of which the workflow runs those tools/workflow.sh stages names, one at a time with make check-stage S=NAME; make check runs CHECK_STAGES in order
stages:
	@echo $(FAST_STAGES)

## check-stage: run one stage of CHECK_STAGES as make check runs it, e.g. make check-stage S=docs-lint; S=diagnose, a stage until build-repeats, only says it is none and passes, because the verify of a delivery runs the stages of main's copy of tools/workflow.sh, which names it until this change is on main
check-stage:
	@case "$(S)" in diagnose) echo "diagnose: no longer a stage, run make diagnose by hand"; exit 0 ;; esac; \
	case " $(CHECK_STAGES) " in *" $(S) "*) ;; *) echo "usage: make check-stage S=STAGE, one of: $(CHECK_STAGES)" >&2; exit 2 ;; esac; \
	$(MAKE) --no-print-directory $(S)

## check: every stage, the push's FAST_STAGES and the ones CI runs besides, the stages of CHECK_STAGES in order: doctor, docs-lint, build, dev-build and test-build with their analysis budgets, config-current, test-run, generators-check, no-cruby, bench-budget, metrics, tools-test, and gates
check: $(CHECK_STAGES)

# ---------------------------------------------------------------- scaffold

# The generators (tools/new.sh): each writes one kind in the shape of its
# golden example in docs/examples.md and wires it in, so the tree compiles
# and passes lint and the tests before the behavior is written. NAME is
# snake_case; GROUP is the name of a context group of docs/codebase-map.md,
# the text of its ### heading, quoted.

## new-use-case: scaffold a use case, e.g. make new-use-case NAME=scroll_view DIR=windows GROUP='Windows tabs and buffers': carat/use_cases/[DIR/]NAME.rb with a signed call, its require in carat.rb, and its entry in the map group
new-use-case:
	sh tools/new.sh use-case "$(NAME)" "$(GROUP)" "$(DIR)"

## new-action: scaffold an action handler, e.g. make new-action NAME=scroll ACTION=scroll.down [GROUP='Dispatch and key handling']: the handler with self.register, its requires and registration in EditorAssembly, its docs/actions.md row, and its entry in the map group
new-action:
	sh tools/new.sh action "$(NAME)" "$(ACTION)" "$(GROUP)"

## new-ex-command: scaffold an ex command, e.g. make new-ex-command NAME=sort SPEC='sor[t]' [GROUP='Ex commands and files']: the ExHandler with its Vim name, its requires and registration before the plugin commands, its docs/compatibility.md row, and its entry in the map group
new-ex-command:
	sh tools/new.sh ex-command "$(NAME)" "$(SPEC)" "$(GROUP)"

## new-test: scaffold a table-driven test, e.g. make new-test NAME=domain_widget GROUP='Window tests': test/NAME.rb, a snapshot that matches its output, its runner lines, and its entry in the map group
new-test:
	sh tools/new.sh test "$(NAME)" "$(GROUP)"

## new-plugin: scaffold a compiled plugin, e.g. make new-plugin NAME=greeter [GROUP=...]: carat/plugins/NAME/plugin.rb with a manifest of one action, its config/plugins.caratrc and enabled lines, its docs/actions.md row, its entry in the map group GROUP or in a group of its own, and the registry regenerated by make gen-config
new-plugin:
	sh tools/new.sh plugin "$(NAME)" "$(GROUP)"
	@$(MAKE) --no-print-directory gen-config

# ----------------------------------------------------------------- openspec

## spec-list: list active OpenSpec changes
spec-list:
	$(OPENSPEC) list

## spec-validate: validate every OpenSpec change and spec in strict mode, then each active change as its archive would leave the specs, archived in a copy under build/spec-preview (tools/spec_validate.sh)
spec-validate:
	sh tools/spec_validate.sh

## spec-update: refresh the generated OpenSpec commands and skills under .claude/
spec-update:
	$(OPENSPEC) update

## cache-prune: by hand only, remove the objects of SPINEL_CACHE_DIR whose access time is older than CACHE_DAYS days (default 7); it refuses while a compile uses the cache and on a mount with noatime, and no step of the workflow runs it (tools/cache_prune.sh)
cache-prune:
	@sh tools/cache_prune.sh "$(SPINEL_CACHE_DIR)" "$(CACHE_DAYS)"

# --------------------------------------------------------------------- help

## help: list the targets
help:
	@echo "Carat targets:"
	@grep -E '^## [a-z-]+:' $(MAKEFILE_LIST) | sed -E 's/^## ([a-z-]+): (.*)/  \1\t\2/' | expand -t 16
	@echo
	@echo "Variables: SPINEL_SRC=$(SPINEL_SRC)  SPINEL_REPO=$(SPINEL_REPO)  SPINEL_REF=$(SPINEL_REF)  PREFIX=$(PREFIX)  FILE=$(FILE)  T=$(T)  TEST_OPT=$(TEST_OPT)  SPINEL_CACHE_DIR=$(SPINEL_CACHE_DIR)  CACHE_DAYS=$(CACHE_DAYS)  CARAT_BIN=$(CARAT_BIN)  TESTS=$(TESTS)  PARTS=\"$(PARTS)\"  ALLOC_BUDGET=$(ALLOC_BUDGET)  SCENARIO_BUDGETS=\"$(SCENARIO_BUDGETS)\"  SCENARIOS=\"$(SCENARIOS)\"  ANALYSIS_ROOTS=\"$(ANALYSIS_ROOTS)\"  ANALYSIS_ROUNDS=$(ANALYSIS_ROUNDS)  ANALYSIS_MS=$(ANALYSIS_MS)  ANALYSIS_RATIO=$(ANALYSIS_RATIO)  ANALYSIS_RATIO_RUNNER=$(ANALYSIS_RATIO_RUNNER)  BASELINE_EDIT=$(BASELINE_EDIT)  WIDEN_TOP=$(WIDEN_TOP)  BASE_METRICS=$(BASE_METRICS)  TIME_TOLERANCE=$(TIME_TOLERANCE)  S=$(S)  NAME=$(NAME)  GROUP=\"$(GROUP)\"  DIR=$(DIR)  ACTION=$(ACTION)  SPEC=\"$(SPEC)\""

.PHONY: toolchain spinel-source spinel-header toolchain-clean spinel-rev doctor no-cruby build dev-build dev-bench run install pack clean test test-build $(SHARD_TARGETS) test-run test-one test-timing lint snapshots diagnose diagnose-one bench bench-budget metrics metrics-compare analysis-budget build-baseline widen-origins profile types gen-config config-current generators-check cache-prune tools-test tools-test-changed tools-test-ci rbs-probes docs-lint gates stages check-stage check new-use-case new-action new-ex-command new-test new-plugin spec-list spec-validate spec-update help
