#!/bin/sh
# Tests the change verify-speed (the later ranks of the bottleneck council):
# the figures its design records, the CI job of its own for the tools tests,
# the memo of the tdd proof's gone verdicts, and the cache prune by hand. The
# rows of the workflow itself (deliver.js, tools/workflow.sh) are groups of
# tools/workflow_test.sh.
# Usage: sh tools/verify_speed_test.sh [GROUP...]   with no group, every group runs;
# groups: overlap-design overlap-deferred ci-tools-job ci-tools-moved ci-tools-spin
#         ci-tools-design ci-tools-docs generators-design joint-design joint-target gone-design
#         prune-design prune-age prune-running prune-noatime prune-bounds prune-warm prune-by-hand prune-docs prune-failure prune-zombie prune-comment prune-stub-ends prune-header pr-text
# Run from anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
fail=0
work=$(mktemp -d "${TMPDIR:-/tmp}/carat-verify-speed-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# matches NAME PATTERN TEXT: report a TEXT with no line matching PATTERN.
matches() {
  if ! printf '%s\n' "$3" | grep -q -E -e "$2"; then
    echo "fail: $1"
    printf 'wanted a line matching: %s\n' "$2"
    printf 'got:\n%s\n' "$3"
    fail=1
  fi
}

# job_lines FILE JOB: the lines of the job JOB of a workflow, from its
# "  JOB:" line to the next job.
job_lines() {
  awk -v h="  $2:" '$0 == h { on = 1; print; next } /^  [a-z][-a-z]*:$/ { on = 0 } /^[a-z]/ { on = 0 } on' "$1"
}

# step_text FILE JOB NAME: the lines of the step NAME of the job JOB, its
# comments left out, up to the step's last line.
step_text() {
  job_lines "$1" "$2" | awk -v h="      - name: $3" '
    $0 == h { on = 1 }
    on && /^      - name:/ && $0 != h { on = 0 }
    on && /^$/ { on = 0 }
    on && !/^ *#/'
}

# step_names FILE JOB: the names of the steps of the job JOB, in order.
step_names() {
  job_lines "$1" "$2" | sed -n 's/^      - name: //p'
}

# design_file: the design.md of the change verify-speed, open or archived.
design_file() {
  for d in "$root/openspec/changes/verify-speed" "$root"/openspec/changes/archive/????-??-??-verify-speed; do
    [ -f "$d/design.md" ] && { printf '%s' "$d/design.md"; return; }
  done
}

# section FILE HEADING: the lines of the section "## HEADING" of FILE.
section() {
  awk -v h="## $2" '$0 == h { on = 1; next } /^## / { on = 0 } on' "$1"
}

# group_overlap_design: the design records, at the pin, three runs each of a
# verify pass with the tdd proof overlapping the compile stages and without
# it, with the machine's load, the seconds, the analysis ratios against their
# bounds, and the ratios of the seven upstream probes, and its verdict is the
# one its own rule gives from those figures: the proof overlaps only when no
# ratio moved toward its bound, none varied more, and no warning fired that
# the serial runs did not fire.
group_overlap_design() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "Overlap figures")
  lines() { printf '%s\n' "$sec" | grep -c -E "$1"; }
  same "the figures name the pin and the machine" 1 "$(lines '^- pin: Spinel d6d4a5f0, four cores, [0-9]+ GB')"
  same "the figures state the rule of the verdict" 1 "$(lines '^- rule: ')"
  for layout in serial overlap; do
    for n in 1 2 3; do
      same "run $layout $n holds its load, its seconds, and its warnings" 1 "$(lines "^- run $layout $n: load [0-9]+[.][0-9]+, stages [0-9]+ s, proof [0-9]+ s, pass [0-9]+ s, warnings (none|fired)\$")"
    done
  done
  for p in upstream-cache upstream-regression upstream-sga upstream-handed upstream-miscompile upstream-seeds upstream-reachable; do
    same "the probe $p has its band and three ratios of each layout" 1 "$(lines "^- probe $p: band [0-9.]+ to [0-9.]+, serial [0-9.]+ [0-9.]+ [0-9.]+, overlap [0-9.]+ [0-9.]+ [0-9.]+\$")"
  done
  same "the ratio of bin/carat.rb has its bound of 4.4 and three ratios of each layout" 1 "$(lines '^- ratio bin/carat[.]rb: bound 4[.]4, serial [0-9.]+ [0-9.]+ [0-9.]+, overlap [0-9.]+ [0-9.]+ [0-9.]+$')"
  same "the ratio of the runner has its bound of 6.2 and three ratios of each layout" 1 "$(lines '^- ratio runner: bound 6[.]2, serial [0-9.]+ [0-9.]+ [0-9.]+, overlap [0-9.]+ [0-9.]+ [0-9.]+$')"
  same "the figures give one verdict, keep or drop" 1 "$(lines '^- verdict: (keep|drop)$')"
  # the verdict again from the figures: a series moves toward its bound when
  # the worst margin of the overlap runs (the distance to the nearest edge of
  # its band, or to its bound) falls short of the serial runs' by more than
  # the noise, the larger of 5 percent of the band and the serial runs' own
  # spread (largest minus smallest), since a shift inside the noise of the
  # runs without the overlap is no shift; it varies more when its spread
  # exceeds twice the serial spread by more than 5 percent of the band; and a
  # warning of the overlap runs counts when the serial runs fired none
  series=$(printf '%s\n' "$sec" | sed -n \
    -e 's/^- probe \([a-z-]*\): band \([0-9.]*\) to \([0-9.]*\), serial \([0-9. ]*\), overlap \([0-9. ]*\)$/\1 \2 \3 \4 , \5/p' \
    -e 's/^- ratio bin\/carat[.]rb: bound \([0-9.]*\), serial \([0-9. ]*\), overlap \([0-9. ]*\)$/bin 0 \1 \2 , \3/p' \
    -e 's/^- ratio runner: bound \([0-9.]*\), serial \([0-9. ]*\), overlap \([0-9. ]*\)$/runner 0 \1 \2 , \3/p')
  warned=$(printf '%s\n' "$sec" | awk '/^- run serial [123]: / && /warnings fired/ { s++ } /^- run overlap [123]: / && /warnings fired/ { o++ } END { print (o > 0 && s == 0) ? "yes" : "no" }')
  want=$(printf '%s\n' "$series" | awk -v warned="$warned" '
    function margin(lo, hi, v,   x) { x = hi - v; if (lo > 0 && v - lo < x) x = v - lo; return x }
    function worst(lo, hi, a, b, c,   m, x) {
      m = margin(lo, hi, a); x = margin(lo, hi, b); if (x < m) m = x; x = margin(lo, hi, c); if (x < m) m = x
      return m
    }
    function spread(a, b, c,   lo, hi) { lo = a; hi = a; if (b < lo) lo = b; if (c < lo) lo = c; if (b > hi) hi = b; if (c > hi) hi = c; return hi - lo }
    NF == 10 {
      lo = $2 + 0; hi = $3 + 0
      width = (lo > 0) ? hi - lo : hi
      tol = 0.05 * width
      noise = spread($4 + 0, $5 + 0, $6 + 0)
      if (noise < tol) noise = tol
      if (worst(lo, hi, $4 + 0, $5 + 0, $6 + 0) - worst(lo, hi, $8 + 0, $9 + 0, $10 + 0) > noise) drop = 1
      if (spread($8 + 0, $9 + 0, $10 + 0) > 2 * spread($4 + 0, $5 + 0, $6 + 0) + tol) drop = 1
      n++
    }
    END { if (warned == "yes") drop = 1; print (n == 9 && !drop) ? "keep" : "drop" }')
  same "the series count nine (seven probes and two ratios)" 9 "$(printf '%s\n' "$series" | grep -c .)"
  got=$(printf '%s\n' "$sec" | sed -n -e 's/^- verdict: \(keep\)$/\1/p' -e 's/^- verdict: \(drop\)$/\1/p')
  same "the verdict is the one the rule gives from the figures" "$want" "$got"
}

# group_overlap_deferred: docs/deferred.md holds the overlap of the proof with
# the compile stages, set aside by the verdict of the design, whole: the fields
# of every entry, the figures that decided it, and what makes it worth
# measuring again.
group_overlap_deferred() {
  df="$root/docs/deferred.md"
  title='Overlap the tdd proof with the compile stages (verify-speed)'
  entry=$(awk -v h="## $title" '$0 == h { on = 1; next } /^## / { on = 0 } on' "$df")
  same "docs/deferred.md holds the entry" 1 "$(grep -c -x -F -e "## $title" "$df")"
  for field in From Source Heading Where 'Accepted when' Entry; do
    same "the entry has one $field line" 1 "$(printf '%s\n' "$entry" | grep -c -E "^- $field: .")"
  done
  same "the entry's heading line is its title" 1 "$(printf '%s\n' "$entry" | grep -c -x -F -e "- Heading: $title")"
  for fig in d6d4a5f0 '77 s' upstream-sga upstream-handed 'rank 6' 'Overlap figures'; do
    same "the entry names $fig" yes "$(printf '%s\n' "$entry" | grep -q -F -e "$fig" && echo yes || echo no)"
  done
}

# group_ci_tools_job: ci.yml holds a job tools that runs make tools-test with
# the setup of the job checks it needs, step for step: the checkout, the
# base's scope decision, the Spinel commit, the toolchain from the cache and
# its cold build without Ruby, and the source of Spinel at the pin, each under
# the if: it has in checks, and the step Tools under the one it always had
# (the scope's tools output alone).
group_ci_tools_job() {
  ci="$root/.github/workflows/ci.yml"
  same "ci.yml holds one job tools" 1 "$(grep -c -x -F -e '  tools:' "$ci")"
  tools=$(job_lines "$ci" tools)
  same "the job tools sets the optimization level" 1 "$(printf '%s\n' "$tools" | grep -c -x -F -e '      TEST_OPT: "0"')"
  same "the job tools runs on the runner of the others" 1 "$(printf '%s\n' "$tools" | grep -c -x -F -e '    runs-on: ubuntu-latest')"
  want='Check out carat
Scope
Resolve the Spinel commit
Restore the toolchain from cache
Build and install the toolchain without Ruby
Fetch the Spinel source at the pin
Tools'
  same "the job tools has these steps, in this order, and no other" "$want" "$(step_names "$ci" tools)"
  for name in 'Check out carat' 'Scope' 'Resolve the Spinel commit' 'Restore the toolchain from cache' \
    'Build and install the toolchain without Ruby' 'Fetch the Spinel source at the pin'; do
    a=$(step_text "$ci" checks "$name")
    b=$(step_text "$ci" tools "$name")
    if [ -z "$b" ]; then echo "fail: the job tools has no step $name"; fail=1; continue; fi
    same "the step $name is the one of checks" "$a" "$b"
  done
  gate="steps.scope.outputs.run == 'true'"
  same "Resolve the Spinel commit runs when the scope says so" 1 "$(step_text "$ci" tools 'Resolve the Spinel commit' | grep -c -x -F -e "        if: $gate")"
  same "the toolchain restore runs when the scope says so" 1 "$(step_text "$ci" tools 'Restore the toolchain from cache' | grep -c -x -F -e "        if: $gate")"
  same "the cold build runs on a miss when the scope says so" 1 "$(step_text "$ci" tools 'Build and install the toolchain without Ruby' | grep -c -x -F -e "        if: $gate && steps.toolchain-cache.outputs.cache-hit != 'true'")"
  same "the source of Spinel is fetched when the scope says the tools tests run" 1 "$(step_text "$ci" tools 'Fetch the Spinel source at the pin' | grep -c -x -F -e "        if: $gate && steps.scope.outputs.tools == 'true'")"
  same "the Tools step runs when the scope says the tools tests run" 1 "$(step_text "$ci" tools Tools | grep -c -x -F -e "        if: steps.scope.outputs.tools == 'true'")"
  same "the Tools step runs make tools-test" 1 "$(step_text "$ci" tools Tools | grep -c -x -F -e '        run: make tools-test')"
  same "the job tools runs make tools-test once" 1 "$(printf '%s\n' "$tools" | grep -c -x -F -e '        run: make tools-test')"
  same "the job tools compiles no editor, test runner, or benchmark" 0 "$(printf '%s\n' "$tools" | grep -c -E '^        run: make (build|dev-build|test-build|test-run|bench-budget|metrics|generators-check)')"
  same "the job tools reads the base's scope script, as checks does" 1 "$(step_text "$ci" tools Scope | grep -c -F -e 'git show HEAD^1:tools/ci_scope.sh')"
}

# group_ci_tools_moved: the job checks keeps every step it had but Tools, in
# its order and with its commands, so nothing is checked less: the steps are
# those of the list below, which is checks' own before the job tools took the
# Tools step.
group_ci_tools_moved() {
  ci="$root/.github/workflows/ci.yml"
  want='Check out carat
Scope
Resolve the Spinel commit
Restore the toolchain from cache
Build and install the toolchain without Ruby
Restore the compile cache
Doctor
No CRuby
Docs lint
Fetch the Spinel source at the pin
Build the editor for the smoke test
Generated config is current
Compile the tests
Test
Allocation budget
Measure
Restore the measurement of main
Compare with main'
  same "the job checks has every step it had but Tools, in order" "$want" "$(step_names "$ci" checks)"
  checks=$(job_lines "$ci" checks)
  same "the job checks runs no make tools-test" 0 "$(printf '%s\n' "$checks" | grep -c -F -e 'make tools-test')"
  wantrun='make dev-build
make config-current
make test-build
make test-run CARAT_BIN=build/dev/carat
make bench-budget
make metrics
make metrics-compare BASE_METRICS=build/metrics/main/current.tsv
make docs-lint
make doctor
make no-cruby
make spinel-source
make toolchain'
  got=$(printf '%s\n' "$checks" | sed -n 's/^        run: \(make .*\)$/\1/p' | sort)
  same "the job checks runs the same make targets as before, less tools-test" "$(printf '%s\n' "$wantrun" | sort)" "$got"
  same "the job checks still sets the optimization level" 1 "$(printf '%s\n' "$checks" | grep -c -x -F -e '      TEST_OPT: "0"')"
  same "the job generators is still there" 1 "$(grep -c -x -F -e '  generators:' "$ci")"
  same "the job spin is still there" 1 "$(grep -c -x -F -e '  spin:' "$ci")"
  same "make tools-test is run by one job" 1 "$(grep -c -x -F -e '        run: make tools-test' "$ci")"
}

# group_ci_tools_spin: spin, the one check branch protection requires, needs
# checks, generators, and tools, runs whatever they say (a job whose needs
# failed would be skipped, and a skipped required check passes), and fails
# unless all three succeeded: its script is run here with every result of
# each job, and no other job is named spin.
group_ci_tools_spin() {
  ci="$root/.github/workflows/ci.yml"
  same "ci.yml holds one job spin" 1 "$(grep -c -x -F -e '  spin:' "$ci")"
  spin=$(job_lines "$ci" spin)
  same "spin needs checks, generators, and tools" 1 "$(printf '%s\n' "$spin" | grep -c -x -F -e '    needs: [checks, generators, tools]')"
  same "spin runs whatever they say" 1 "$(printf '%s\n' "$spin" | grep -c -x -F -e '    if: always()')"
  same "spin reads the result of checks" 1 "$(printf '%s\n' "$spin" | grep -c -F -e '${{ needs.checks.result }}')"
  same "spin reads the result of generators" 1 "$(printf '%s\n' "$spin" | grep -c -F -e '${{ needs.generators.result }}')"
  same "spin reads the result of tools" 1 "$(printf '%s\n' "$spin" | grep -c -F -e '${{ needs.tools.result }}')"
  same "spin checks out and compiles nothing" 0 "$(printf '%s\n' "$spin" | grep -c -E 'actions/checkout|run: make')"
  name=$(step_names "$ci" spin | head -n 1)
  script=$(printf '%s\n' "$spin" | awk -v h="      - name: $name" '
    $0 == h { on = 1; next }
    on && /^        run: [|]$/ { block = 1; next }
    on && block && /^          / { sub(/^          /, ""); print; next }
    on && block { exit }')
  if [ -z "$script" ]; then echo "fail: spin has a script to run"; fail=1; return; fi
  for c in success failure; do
    for g in success failure; do
      for t in success failure skipped cancelled; do
        want=1
        if [ "$c" = success ] && [ "$g" = success ] && [ "$t" = success ]; then want=0; fi
        env CHECKS=$c GENERATORS=$g TOOLS=$t sh -e -c "$script" > /dev/null 2>&1
        same "spin with checks $c, generators $g, tools $t exits $want" "$want" "$([ $? -eq 0 ] && echo 0 || echo 1)"
      done
    done
  done
  for t in skipped cancelled; do
    env CHECKS=success GENERATORS=success TOOLS=$t sh -e -c "$script" > /dev/null 2>&1
    same "spin with tools $t fails" 1 "$([ $? -eq 0 ] && echo 0 || echo 1)"
  done
}

# group_ci_tools_design: the design lists every step of every CI job before and
# after the job tools, so nothing is seen to be checked less (every step of
# before is in after, the Tools step in the job tools, and the after lists are
# the steps ci.yml has), and records the seconds of the job checks and the
# time to spin before, from the last four ordinary runs, with what they infer
# for after by the arithmetic of the figures.
group_ci_tools_design() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "CI steps before and after")
  ci="$root/.github/workflows/ci.yml"
  lines() { printf '%s\n' "$sec" | grep -c -x -F -e "$1"; }
  listed() { printf '%s\n' "$sec" | sed -n "s/^- $1: //p"; }
  same "the design lists 19 steps of checks before" 19 "$(listed 'before checks' | grep -c .)"
  same "the design lists 9 steps of generators before" 9 "$(listed 'before generators' | grep -c .)"
  same "the design lists the step of spin before" 1 "$(listed 'before spin' | grep -c .)"
  for job in checks generators tools spin; do
    same "the steps of $job after are the steps of ci.yml" "$(step_names "$ci" "$job")" "$(listed "after $job")"
  done
  # every step before is a step after, Tools in the job tools, the others
  # in the job they were in; the step of spin is renamed with its job's count
  for job in checks generators; do
    listed "before $job" | while IFS= read -r name; do
      if [ "$job" = checks ] && [ "$name" = Tools ]; then where=tools; else where=$job; fi
      if ! listed "after $where" | grep -q -x -F -e "$name"; then echo "fail: the step $name of $job before is not in $where after"; echo 1 > "$work/lost"; fi
    done
  done
  [ -f "$work/lost" ] && { fail=1; rm -f "$work/lost"; }
  same "the design lists the step Tools in checks before" 1 "$(listed 'before checks' | grep -c -x -F -e Tools)"
  same "the design lists no step Tools in checks after" 0 "$(listed 'after checks' | grep -c -x -F -e Tools)"
  same "the design lists the step Tools in tools after" 1 "$(listed 'after tools' | grep -c -x -F -e Tools)"
  same "the step of spin after says all three" 1 "$(listed 'after spin' | grep -c -x -F -e 'All three jobs succeeded')"
  for n in 1 2 3 4; do
    same "run $n before holds its branch, checks, Tools step, generators, and spin seconds" 1 "$(printf '%s\n' "$sec" | grep -c -E "^- before run $n: branch [a-z/-]+, checks [0-9]+ s, Tools step [0-9]+ s, generators [0-9]+ s, spin [0-9]+ s after the run started\$")"
    same "run $n inferred holds its seconds" 1 "$(printf '%s\n' "$sec" | grep -c -E "^- inferred after run $n: checks [0-9]+ s, tools [0-9]+ s, spin [0-9]+ s\$")"
  done
  # the arithmetic: checks after is checks before less the Tools step, the
  # job tools is the Tools step and the 13 s of its setup, and spin follows
  # the later of the two by the seconds spin took after checks before
  printf '%s\n' "$sec" | awk '
    /^- before run [0-9]+: / { n = $4; sub(/:/, "", n); c = $0; sub(/.*, checks /, "", c); sub(/ s,.*/, "", c); t = $0; sub(/.*Tools step /, "", t); sub(/ s,.*/, "", t); sp = $0; sub(/.*, spin /, "", sp); sub(/ s after.*/, "", sp); cb[n] = c + 0; tb[n] = t + 0; sb[n] = sp + 0 }
    /^- inferred after run [0-9]+: / { n = $5; sub(/:/, "", n); c = $0; sub(/.*checks /, "", c); sub(/ s,.*/, "", c); t = $0; sub(/.*, tools /, "", t); sub(/ s,.*/, "", t); sp = $0; sub(/.*, spin /, "", sp); sub(/ s$/, "", sp); ca[n] = c + 0; ta[n] = t + 0; sa[n] = sp + 0 }
    END {
      for (n = 1; n <= 4; n++) {
        wc = cb[n] - tb[n]; wt = tb[n] + 13; m = (wc > wt) ? wc : wt; ws = m + (sb[n] - cb[n])
        if (ca[n] != wc || ta[n] != wt || sa[n] != ws) printf "fail: run %d inferred is %d %d %d, wanted %d %d %d\n", n, ca[n], ta[n], sa[n], wc, wt, ws
        if (tb[n] >= cb[n] || cb[n] >= sb[n]) printf "fail: run %d before is not nested (Tools step, checks, spin)\n", n
      }
    }' > "$work/arith"
  same "the inferred seconds follow from the measured ones" "" "$(cat "$work/arith")"
  same "the design says where the seconds after are read" 1 "$(printf '%s\n' "$sec" | grep -c -E '^- after: .*pull request')"
}

# group_ci_tools_docs: docs/conventions.md says what CI runs on a pull
# request: three jobs, checks, generators, and tools, side by side, and the
# required job spin, which joins them and fails unless all three succeeded,
# and says no more that two jobs, or both of two, are what spin joins.
group_ci_tools_docs() {
  line=$(grep -F -e 'Continuous integration is' "$root/docs/conventions.md")
  same "conventions.md has one paragraph on continuous integration" 1 "$(printf '%s\n' "$line" | grep -c .)"
  has() { printf '%s\n' "$line" | grep -c -F -e "$1"; }
  same "it says three jobs" 1 "$([ "$(has 'three jobs')" -ge 1 ] && echo 1 || echo 0)"
  same "it names the job tools" 1 "$([ "$(has '`tools`')" -ge 1 ] && echo 1 || echo 0)"
  same "it names the jobs checks and generators" 1 "$([ "$(has '`checks`')" -ge 1 ] && [ "$(has '`generators`')" -ge 1 ] && echo 1 || echo 0)"
  same "it says spin fails unless all three succeeded" 1 "$([ "$(has 'unless all three succeeded')" -ge 1 ] && echo 1 || echo 0)"
  same "it says the job tools runs make tools-test" 1 "$([ "$(has 'runs `make tools-test`')" -ge 1 ] && echo 1 || echo 0)"
  same "it no longer says the jobs are two" 0 "$(has 'jobs `checks` and `generators`')"
  same "it no longer says spin fails unless both succeeded" 0 "$(has 'unless both succeeded')"
  same "it no longer says spin runs after both" 0 "$(has 'after both')"
}

# group_generators_design: the design says which of the three CI reds the
# council counted (generators-check twice on rbs-tests, the job scan on
# readme-demo) the new rules catch, each with the rule that catches it, says
# why the Makefile is not among the paths, and records three runs of
# generators-check at the pin with the load, and the seconds it adds, as the
# least and the most of those runs.
group_generators_design() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "generators-check in the stages")
  same "the design has the section generators-check in the stages" 1 "$([ -n "$sec" ] && echo 1 || echo 0)"
  red() { printf '%s\n' "$sec" | grep -E "^- red $1: "; }
  for n in 1 2 3; do
    same "red $n is one line saying what catches it" 1 "$(red $n | grep -c -E ' caught by ')"
  done
  same "red 1 names its job and the file the rule reads" 1 "$(red 1 | grep -c -E '151181277799.*test/lint\.rb')"
  same "red 2 names its job and the file the rule reads" 1 "$(red 2 | grep -c -E '151203249711.*test/lint\.rb')"
  same "red 3 is caught by the scan of the push preflight" 1 "$(red 3 | grep -c -E 'readme-demo.*caught by .*preflight push')"
  same "the design says why the Makefile is not among the paths" 1 "$(printf '%s\n' "$sec" | grep -c -E '^- the Makefile: not in the rule, because ')"
  secs=""
  for n in 1 2 3; do
    same "run $n of generators-check holds its seconds and its load" 1 "$(printf '%s\n' "$sec" | grep -c -E "^- run $n: [0-9]+ s, load [0-9]+[.][0-9]+, Spinel d6d4a5f0\$")"
    secs="$secs $(printf '%s\n' "$sec" | sed -n "s/^- run $n: \([0-9][0-9]*\) s, load.*/\1/p")"
  done
  least=$(printf '%s\n' $secs | sort -n | head -n 1)
  most=$(printf '%s\n' $secs | sort -n | tail -n 1)
  same "the design says the seconds it adds, the least and the most of the runs" 1 "$(printf '%s\n' "$sec" | grep -c -x -F -e "- adds: $least to $most s a pass where it runs")"
}

# group_joint_design: the design records, at the pin, three runs each of
# dev-build and bench-budget one after the other and of the joint target (one
# make -j of both), with the load, the seconds, the analysis milliseconds of
# both roots, the ratio of bin/carat.rb against its bound of 4.4, and the
# ANALYSIS_MS warning, and its verdict is the one its own rule gives from
# those figures: the joint target is applied only when the ratio did not move
# toward its bound beyond the noise of the serial runs, neither the
# ANALYSIS_MS warning nor metrics' time warning (more than TIME_TOLERANCE
# percent over the serial median) fired in a joint run when it fired in no
# serial run, and the joint pass is shorter than the serial one by 10 s or
# more on average.
group_joint_design() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "Joint figures")
  lines() { printf '%s\n' "$sec" | grep -c -E "$1"; }
  same "the figures name the pin and the machine" 1 "$(lines '^- pin: Spinel d6d4a5f0, four cores, [0-9]+ GB')"
  same "the figures state the rule of the verdict" 1 "$(lines '^- rule: ')"
  for n in 1 2 3; do
    same "run serial $n holds its load, seconds, analysis, ratio, and warnings" 1 "$(lines "^- run serial $n: load [0-9]+[.][0-9]+, dev-build [0-9]+ s, bench-budget [0-9]+ s, pass [0-9]+ s, analysis [0-9]+ ms, bench analysis [0-9]+ ms, ratio [0-9]+[.][0-9]+, warnings (none|fired)\$")"
    same "run joint $n holds its load, seconds, analysis, ratio, and warnings" 1 "$(lines "^- run joint $n: load [0-9]+[.][0-9]+, pass [0-9]+ s, analysis [0-9]+ ms, bench analysis [0-9]+ ms, ratio [0-9]+[.][0-9]+, warnings (none|fired)\$")"
  done
  same "the ratio of bin/carat.rb has its bound of 4.4 and three ratios of each layout" 1 "$(lines '^- ratio bin/carat[.]rb: bound 4[.]4, serial [0-9.]+ [0-9.]+ [0-9.]+, joint [0-9.]+ [0-9.]+ [0-9.]+$')"
  same "the figures give one verdict, apply or defer" 1 "$(lines '^- verdict: (apply|defer)$')"
  # the figures again, one line a run: layout, number, pass, analysis, ratio,
  # warnings, and for a serial run the seconds of its two stages
  printf '%s\n' "$sec" | sed -n \
    -e 's/^- run \(serial\|joint\) \([123]\): load [0-9.]*, \(dev-build \([0-9]*\) s, bench-budget \([0-9]*\) s, \)\{0,1\}pass \([0-9]*\) s, analysis \([0-9]*\) ms, bench analysis [0-9]* ms, ratio \([0-9.]*\), warnings \(.*\)$/\1 \2 \6 \7 \8 \9 \4 \5/p' > "$work/joint"
  same "the six runs are read" 6 "$(grep -c . "$work/joint")"
  # the pass of a serial run is its two stages, to the second a rounding makes
  awk '$1 == "serial" { d = $7 + $8 - $3; if (d < -1 || d > 1) print "fail: run serial " $2 ": pass " $3 " is not dev-build plus bench-budget" }' "$work/joint" > "$work/jointsum"
  same "a serial pass is the sum of its two stages" "" "$(cat "$work/jointsum")"
  # the warning of a run is what its analysis says: fired when over 30000 ms
  awk '{ w = ($4 > 30000) ? "fired" : "none"; if ($6 != w) print "fail: run " $1 " " $2 ": warnings " $6 ", analysis " $4 " ms" }' "$work/joint" > "$work/jointwarn"
  same "the warning of a run is the one its analysis ms gives" "" "$(cat "$work/jointwarn")"
  # the ratio line says the ratios of the run lines
  sr=$(awk '$1 == "serial" { printf "%s%s", (n++ ? " " : ""), $5 }' "$work/joint")
  jr=$(awk '$1 == "joint" { printf "%s%s", (n++ ? " " : ""), $5 }' "$work/joint")
  same "the ratio line holds the ratios of the six runs" 1 "$(lines "^- ratio bin/carat[.]rb: bound 4[.]4, serial $sr, joint $jr\$")"
  want=$(awk '
    function max3(a, b, c,   m) { m = a; if (b > m) m = b; if (c > m) m = c; return m }
    function min3(a, b, c,   m) { m = a; if (b < m) m = b; if (c < m) m = c; return m }
    $1 == "serial" { sr[$2] = $5 + 0; sa[$2] = $4 + 0; sp[$2] = $3 + 0 }
    $1 == "joint" { jr[$2] = $5 + 0; ja[$2] = $4 + 0; jp[$2] = $3 + 0 }
    END {
      # the ratio moves toward its bound when the worst margin of the joint
      # runs (the bound less the largest ratio) falls short of the serial
      # runs by more than the noise: the larger of 5 percent of the bound
      # and the spread of the serial ratios
      noise = max3(sr[1], sr[2], sr[3]) - min3(sr[1], sr[2], sr[3])
      if (noise < 0.05 * 4.4) noise = 0.05 * 4.4
      if (max3(jr[1], jr[2], jr[3]) - max3(sr[1], sr[2], sr[3]) > noise) drop = 1
      # the ANALYSIS_MS warning, in a joint run and in no serial run
      swarn = 0; jwarn = 0
      for (i = 1; i <= 3; i++) { if (sa[i] > 30000) swarn = 1; if (ja[i] > 30000) jwarn = 1 }
      if (jwarn && !swarn) drop = 1
      # metrics time warning: over 20 percent above the serial median
      med = sa[1] + sa[2] + sa[3] - max3(sa[1], sa[2], sa[3]) - min3(sa[1], sa[2], sa[3])
      smet = 0; jmet = 0
      for (i = 1; i <= 3; i++) { if ((sa[i] - med) * 100 > 20 * med) smet = 1; if ((ja[i] - med) * 100 > 20 * med) jmet = 1 }
      if (jmet && !smet) drop = 1
      # the gain: 10 s a pass on average
      if ((sp[1] + sp[2] + sp[3] - jp[1] - jp[2] - jp[3]) < 30) drop = 1
      print drop ? "defer" : "apply"
    }' "$work/joint")
  got=$(printf '%s\n' "$sec" | sed -n -e 's/^- verdict: \(apply\)$/\1/p' -e 's/^- verdict: \(defer\)$/\1/p')
  same "the verdict is the one the rule gives from the figures" "$want" "$got"
}

# joint_stub: a stub toolchain under $work/jt/bin, which the Makefile's PATH
# puts first (PREFIX), with its outputs under $work/jt/out. The stub spinel
# logs each compile of a root in order.log ("start NAME" when it begins and
# "end NAME" when it ends, "repeat NAME" for the compile the ratio check makes
# again), sleeps the seconds of the file sleep, refuses a root that has a file
# fail-NAME (status 1, no output), prints a Spinel warning for a root that has
# warn-NAME, and otherwise writes its -o file (a fake benchmark for the root
# keys, which allocates 10 objects a key) and, with SP_TIMING set, a phase
# report of the analysis milliseconds of the file analysis-NAME (1.0), the
# an_cls_facts milliseconds of facts-NAME (1.0), and the re-narrowing rounds
# of rounds-NAME (0).
joint_stub() {
  jt="$work/jt"
  rm -rf "$jt"
  mkdir -p "$jt/bin" "$jt/out"
  cat > "$jt/bin/fake-keys" <<'FAKE'
#!/bin/sh
if [ "${1:-}" = "--list" ]; then
  printf 'lh\n'
  exit 0
fi
if [ -n "${SPINEL_ALLOC_REPORT:-}" ]; then
  awk -v k="${2:-0}" 'BEGIN { printf "alloc;Object %d\n", 1000 + k * 10 }' > "$SPINEL_ALLOC_REPORT"
fi
echo "$1 lines=1 keys=1 total=   1.0us"
FAKE
  cat > "$jt/bin/spinel" <<'STUB'
#!/bin/sh
case " $* " in *" --version "* | *" --dump-load-graph "*) exit 0 ;; esac
out=
root=
prev=
for a in "$@"; do
  [ "$prev" = -o ] && out=$a
  case $a in *.rb) [ -n "$root" ] || root=$a ;; esac
  prev=$a
done
name=$(basename "$root" .rb)
kind=start
case " $* " in *" -c "*) kind=repeat ;; esac
echo "$kind $name" >> "$STUB_OUT/order.log"
[ -f "$STUB_OUT/sleep" ] && sleep "$(cat "$STUB_OUT/sleep")"
if [ -f "$STUB_OUT/fail-$name" ]; then
  echo "spinel: $root: refused" >&2
  echo "end $name" >> "$STUB_OUT/order.log"
  exit 1
fi
if [ -n "$out" ]; then
  case $out in
    *.c) : > "$out" ;;
    *)
      if [ "$name" = keys ]; then cp "$(dirname "$0")/fake-keys" "$out"; else : > "$out"; fi
      chmod +x "$out"
      ;;
  esac
fi
if [ -n "${SP_TIMING:-}" ]; then
  a=$(cat "$STUB_OUT/analysis-$name" 2> /dev/null || echo 1.0)
  f=$(cat "$STUB_OUT/facts-$name" 2> /dev/null || echo 1.0)
  r=$(cat "$STUB_OUT/rounds-$name" 2> /dev/null || echo 0)
  printf 'spinel-timing: phase=an_cls_facts ms=%s\nspinel-timing: phase=analysis ms=%s\nspinel-timing: phase=analysis_renarrow rounds=%s\n' "$f" "$a" "$r" >&2
fi
[ -f "$STUB_OUT/warn-$name" ] && echo "spinel: $root:1:1: warning: a stub warning" >&2
echo "end $name" >> "$STUB_OUT/order.log"
exit 0
STUB
  printf '#!/bin/sh\nexit 0\n' > "$jt/bin/spin"
  chmod +x "$jt/bin/spinel" "$jt/bin/spin" "$jt/bin/fake-keys"
}

# joint_reset: no output of a previous case is left, and none of its files.
joint_reset() {
  rm -rf "$jt/out"
  mkdir -p "$jt/out"
}

# joint_make TARGET [VAR=VALUE...]: the repository's make TARGET on the stubs;
# its output, standard output and error together, is in $out, its status in $st.
joint_make() {
  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL STUB_OUT="$jt/out" make -s --no-print-directory -C "$root" \
    PREFIX="$jt" DEV_BIN="$jt/out/dev" BUDGET_BIN="$jt/out/keys-budget" "$@" 2>&1)
  st=$?
}

# group_joint_target: make dev-bench compiles bin/carat.rb and bench/keys.rb
# side by side and checks what make dev-build and make bench-budget check, so
# a failure or a warning of either fails it and leaves no binary of that
# compile, dev-build's analysis budget and ratio check still run, and the
# ANALYSIS_MS warning of a compile measured beside another says so; the stage
# lists, CI's steps, and the other targets keep dev-build and bench-budget; the
# docs say it, and docs/deferred.md holds the naming of it in the stage lists.
group_joint_target() {
  joint_stub
  joint_reset
  echo 1 > "$jt/out/sleep"
  joint_make dev-bench
  same "make dev-bench passes on a clean toolchain" 0 "$st"
  same "it compiles bin/carat.rb once" 1 "$(grep -c -x 'start carat' "$jt/out/order.log")"
  same "it compiles bench/keys.rb once" 1 "$(grep -c -x 'start keys' "$jt/out/order.log")"
  same "the two compiles run side by side, both started before either ended" "start start" "$(sed -n 1,2p "$jt/out/order.log" | awk '{ printf "%s%s", (NR > 1 ? " " : ""), $1 }')"
  same "it leaves the editor" yes "$([ -x "$jt/out/dev" ] && echo yes || echo no)"
  same "it leaves the benchmark" yes "$([ -x "$jt/out/keys-budget" ] && echo yes || echo no)"
  matches "dev-build's analysis budget runs" '^analysis budget: bin/carat[.]rb: analysis 1[.]0 ms, fixpoint \? rounds, re-narrowing 0 rounds' "$out"
  matches "dev-build's check of the rounds passes" '^analysis budget: bin/carat[.]rb within 1 re-narrowing rounds$' "$out"
  matches "bench-budget's allocation budget runs" '^allocation budget: lh allocates 10[.]0 objects' "$out"
  # a compile that is refused, or prints a warning, fails the target and
  # leaves no binary and no stamp of its own, whichever of the two it is
  for pair in "carat dev" "keys keys-budget"; do
    name=${pair% *}
    bin=${pair#* }
    joint_reset
    : > "$jt/out/fail-$name"
    joint_make dev-bench
    same "a refused compile of $name fails the target" 1 "$([ "$st" -ne 0 ] && echo 1 || echo 0)"
    same "a refused compile of $name leaves no binary and no stamp" "" "$(ls "$jt/out" | grep -E "^$bin(\\.stamp)?\$")"
    joint_reset
    : > "$jt/out/warn-$name"
    joint_make dev-bench
    same "a warning of the compile of $name fails the target" 1 "$([ "$st" -ne 0 ] && echo 1 || echo 0)"
    matches "a warning of the compile of $name is counted" 'Spinel printed 1 warning' "$out"
    same "a warning of the compile of $name leaves no binary and no stamp" "" "$(ls "$jt/out" | grep -E "^$bin(\\.stamp)?\$")"
  done
  # dev-build's analysis budget and ratio check still run in the target
  joint_reset
  echo 5.0 > "$jt/out/analysis-carat"
  joint_make dev-bench
  same "a ratio of bin/carat.rb over its bound of 4.4 fails the target" 1 "$([ "$st" -ne 0 ] && echo 1 || echo 0)"
  matches "it says the ratio is over the bound" 'bin/carat[.]rb has an analysis to an_cls_facts ratio 5[.]00, more than 4[.]4' "$out"
  same "the ratio is checked again once, as dev-build does" 1 "$(grep -c -x 'repeat carat' "$jt/out/order.log")"
  joint_reset
  echo 4.0 > "$jt/out/analysis-carat"
  joint_make dev-bench
  same "a ratio of bin/carat.rb under its bound passes" 0 "$st"
  joint_reset
  echo 2 > "$jt/out/rounds-carat"
  joint_make dev-bench
  same "a second re-narrowing round of bin/carat.rb fails the target" 1 "$([ "$st" -ne 0 ] && echo 1 || echo 0)"
  matches "it says the rounds are over the budget" 'bin/carat[.]rb needs 2 re-narrowing rounds, more than 1' "$out"
  # the ANALYSIS_MS warning of a compile measured beside another says so, and
  # the one of make dev-build alone, which CI runs, says nothing of the kind
  joint_reset
  echo 31000.0 > "$jt/out/analysis-carat"
  echo 10333.0 > "$jt/out/facts-carat"
  joint_make dev-bench
  same "a slow analysis only warns in the target" 0 "$st"
  matches "the warning names the compile it was measured beside" 'warning: bin/carat[.]rb took 31000[.]0 ms of analysis, more than 30000 .*measured beside the compile of bench/keys[.]rb' "$out"
  joint_reset
  echo 31000.0 > "$jt/out/analysis-carat"
  echo 10333.0 > "$jt/out/facts-carat"
  joint_make dev-build
  same "a slow analysis only warns in make dev-build" 0 "$st"
  matches "make dev-build alone warns of the milliseconds" 'warning: bin/carat[.]rb took 31000[.]0 ms of analysis, more than 30000' "$out"
  same "make dev-build alone names no other compile" 0 "$(printf '%s\n' "$out" | grep -c 'measured beside')"
  # the script itself: ANALYSIS_BESIDE names the root compiled beside the checked one
  printf 'spinel-timing: phase=analysis ms=31000.0\nspinel-timing: phase=analysis_renarrow rounds=0\nspinel-timing: phase=an_cls_facts ms=10333.0\n' > "$work/beside.timing"
  got=$(ANALYSIS_BESIDE=bench/keys.rb sh "$root/tools/analysis_budget.sh" --check 1 30000 bin/carat.rb "$work/beside.timing" 2>&1)
  matches "ANALYSIS_BESIDE is named in the warning" 'more than 30000 .*measured beside the compile of bench/keys[.]rb' "$got"
  got=$(ANALYSIS_BESIDE= sh "$root/tools/analysis_budget.sh" --check 1 30000 bin/carat.rb "$work/beside.timing" 2>&1)
  same "an empty ANALYSIS_BESIDE names nothing" 0 "$(printf '%s\n' "$got" | grep -c 'measured beside')"
  got=$(sh "$root/tools/analysis_budget.sh" --check 1 30000 bin/carat.rb "$work/beside.timing" 2>&1)
  same "no ANALYSIS_BESIDE names nothing" 0 "$(printf '%s\n' "$got" | grep -c 'measured beside')"
  # every stage list keeps every check: dev-bench is no stage, the lists and
  # the steps of CI name dev-build and bench-budget as they did
  for list in CHECK_STAGES FAST_STAGES; do
    words=" $(sed -n "s/^$list := //p" "$root/Makefile") "
    for w in dev-build bench-budget; do
      case $words in *" $w "*) have=yes ;; *) have=no ;; esac
      same "$list holds $w" yes "$have"
    done
    case $words in *" dev-bench "*) have=yes ;; *) have=no ;; esac
    same "$list names no stage dev-bench" no "$have"
  done
  same "the code list of tools/workflow.sh holds dev-build and bench-budget" 1 "$(grep -c -F -e 'echo "build docs-lint dev-build test-build test-run bench-budget metrics tools-test gates"' "$root/tools/workflow.sh")"
  ci="$root/.github/workflows/ci.yml"
  same "the job checks runs make dev-build" 1 "$(job_lines "$ci" checks | grep -c -x -F -e '        run: make dev-build')"
  same "the job checks runs make bench-budget" 1 "$(job_lines "$ci" checks | grep -c -x -F -e '        run: make bench-budget')"
  # the docs and the help say it
  same "make help lists dev-bench" 1 "$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory -C "$root" help 2> /dev/null | grep -c -E '^  dev-bench[[:space:]]')"
  same "dev-bench is phony" 1 "$(grep -c -E '^[.]PHONY: .* dev-bench ' "$root/Makefile")"
  comment=$(sed -n '/^# The canonical stage list/,/^CHECK_STAGES :=/p' "$root/Makefile")
  same "the comment of the stage lists says dev-bench" 1 "$([ "$(printf '%s\n' "$comment" | grep -c -F -e 'dev-bench')" -ge 1 ] && echo 1 || echo 0)"
  row=$(grep -F -e '| `make dev-bench` |' "$root/docs/conventions.md")
  same "docs/conventions.md has a row for make dev-bench" 1 "$(printf '%s\n' "$row" | grep -c .)"
  for want in 'dev-build' 'bench-budget' 'side by side' 'measured beside' 'no stage'; do
    same "the row says $want" 1 "$([ "$(printf '%s\n' "$row" | grep -c -F -e "$want")" -ge 1 ] && echo 1 || echo 0)"
  done
  # the naming of it in the stage lists, set aside
  df="$root/docs/deferred.md"
  title='Name the joint compile target in the stage lists (verify-speed)'
  entry=$(awk -v h="## $title" '$0 == h { on = 1; next } /^## / { on = 0 } on' "$df")
  same "docs/deferred.md holds the entry" 1 "$(grep -c -x -F -e "## $title" "$df")"
  for field in From Source Heading Where 'Accepted when' Entry; do
    same "the entry has one $field line" 1 "$(printf '%s\n' "$entry" | grep -c -E "^- $field: .")"
  done
  same "the entry's heading line is its title" 1 "$(printf '%s\n' "$entry" | grep -c -x -F -e "- Heading: $title")"
  for fig in d6d4a5f0 '34 s' dev-bench CHECK_STAGES 'Joint figures'; do
    same "the entry names $fig" yes "$(printf '%s\n' "$entry" | grep -q -F -e "$fig" && echo yes || echo no)"
  done
}

# group_gone_design: the design records, at the pin, the seconds of a proof
# whose gone search compiles (the search of tools/seed_reruns_test.sh, the
# council's example) before the memo and after it: three runs of the search
# with the load, which a proof paid at every pass and the first proof at a
# head pays still, and the milliseconds of the read of its verdict, which
# every later proof at the same head pays; the means the lines give are the
# means of the runs, and the search exits 1 at the head it was measured at.
group_gone_design() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "Gone figures")
  lines() { printf '%s\n' "$sec" | grep -c -E "$1"; }
  same "the figures name the pin and the machine" 1 "$(lines '^- pin: Spinel d6d4a5f0, four cores, [0-9]+ GB')"
  same "the figures name the search and its exit" 1 "$(lines '^- search: sh tools/seed_reruns_test[.]sh named, exit 1$')"
  for n in 1 2 3; do
    same "run $n holds its load, its search seconds, and its memo read" 1 "$(lines "^- run $n: load [0-9]+[.][0-9]+, search [0-9]+ s, memo read [0-9]+ ms\$")"
  done
  printf '%s\n' "$sec" | sed -n 's/^- run [123]: load [0-9.]*, search \([0-9]*\) s, memo read \([0-9]*\) ms$/\1 \2/p' > "$work/gone"
  same "the three runs are read" 3 "$(grep -c . "$work/gone")"
  sm=$(awk '{ s += $1 } END { printf "%d", (s / NR) + 0.5 }' "$work/gone")
  mm=$(awk '{ s += $2 } END { printf "%d", (s / NR) + 0.5 }' "$work/gone")
  same "before: a proof pays the mean of the searches at every pass" 1 "$(lines "^- before: every proof pays the search, $sm s a proof\$")"
  same "after: the first proof at a head pays the search, every later one the mean memo read" 1 "$(lines "^- after: the first proof at a head pays $sm s, every later proof at the same head $mm ms\$")"
  same "the figures give one reading" 1 "$(lines '^- reading: ')"
}

# group_prune_design: the design records the cache the prune is chosen for,
# at the pin: its size, its objects, the free space and the mount, how long
# ago the objects were last read, how long ago the units that a warm
# dev-build and test-build hit were last read, and the N those figures give
# by the rule the design states: the larger of 7 days and twice the oldest
# hit age in whole days, under the 14 days of Spinel's own prune.
group_prune_design() {
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "Cache figures")
  lines() { printf '%s\n' "$sec" | grep -c -E "$1"; }
  same "the figures name the pin and the machine" 1 "$(lines '^- pin: Spinel d6d4a5f0, four cores, [0-9]+ GB$')"
  same "the figures hold the size, the objects, the free space, and the mount" 1 "$(lines '^- cache: [0-9]+ KiB [(]du -sk[)] in [0-9]+ objects, free [0-9]+ KiB [(]df -Pk[)], mounted (relatime|strictatime)$')"
  same "the figures hold the ages of the objects" 1 "$(lines '^- ages: older than 1 h [0-9]+, 6 h [0-9]+, 12 h [0-9]+, 18 h [0-9]+, 24 h [0-9]+, 48 h [0-9]+$')"
  objects=$(printf '%s\n' "$sec" | sed -n 's/^- cache: .* in \([0-9]*\) objects, .*$/\1/p')
  printf '%s\n' "$sec" | sed -n 's/^- ages: older than 1 h \([0-9]*\), 6 h \([0-9]*\), 12 h \([0-9]*\), 18 h \([0-9]*\), 24 h \([0-9]*\), 48 h \([0-9]*\)$/\1 \2 \3 \4 \5 \6/p' > "$work/ages"
  same "the ages are read" 1 "$(grep -c . "$work/ages")"
  ok=$(awk -v o="${objects:-0}" '{ v = (NF == 6 && $1 <= o) ? 1 : 0; for (i = 2; i <= NF; i++) if ($i > $(i - 1)) v = 0; print v }' "$work/ages")
  same "no age bucket holds more objects than a younger one or than the cache" 1 "${ok:-0}"
  same "dev-build's hits are recorded" 1 "$(lines '^- hits: dev-build [0-9]+ of [0-9]+ units, the oldest last read [0-9]+ s before$')"
  same "test-build's hits are recorded" 1 "$(lines '^- hits: test-build [0-9]+ of [0-9]+ units, the oldest last read [0-9]+ s before$')"
  oldest=$(printf '%s\n' "$sec" | sed -n 's/^- hits: [a-z-]* [0-9]* of [0-9]* units, the oldest last read \([0-9]*\) s before$/\1/p' | sort -n | tail -1)
  days=$(awk -v s="${oldest:-0}" 'BEGIN { d = int(s / 86400); if (d * 86400 < s) d++; print d }')
  same "the oldest hit is the larger of the two, in seconds and whole days" 1 "$(lines "^- oldest hit: ${oldest:-x} s, $days days?\$")"
  want=$(awk -v d="$days" 'BEGIN { n = 2 * d; if (n < 7) n = 7; print n }')
  same "the rule is stated" 1 "$(lines '^- rule: N is the larger of 7 and twice the oldest hit age in whole days, and under 14$')"
  same "N is the one the rule gives" 1 "$(lines "^- N: $want\$")"
  same "N is under the 14 days of Spinel's own prune" 1 "$([ "$want" -lt 14 ] && echo 1 || echo 0)"
  same "the figures give one reading" 1 "$(lines '^- reading: ')"
}

# The stub caches of the prune rows: prune_stub NAME makes $work/NAME/cache with
# the layout Spinel gives a cache (objects/XX/HASH.o), prune_obj NAME PATH DAYS
# writes an object whose access time is DAYS days ago (its modification time
# stays now), prune_mounts writes the mount tables the prune reads in place of
# the machine's (a hook it honors only with CARAT_TOOLS_TEST set), and
# prune_run MOUNTS DIR DAYS runs the script, its output in out and its exit
# status in st.
prune_stub() {
  rm -rf "${work:?}/$1"
  mkdir -p "$work/$1/cache/objects/ab" "$work/$1/cache/objects/cd"
}
prune_obj() {
  mkdir -p "$(dirname "$work/$1/cache/objects/$2")"
  head -c 1024 /dev/zero > "$work/$1/cache/objects/$2"
  touch -a -d "@$(( $(date +%s) - $3 * 86400 ))" "$work/$1/cache/objects/$2"
}
prune_mounts() {
  mkdir -p "$work/mounts"
  printf '36 1 8:1 / / rw,relatime shared:1 - ext4 /dev/sda1 rw\n' > "$work/mounts/relatime"
  printf '36 1 8:1 / / rw,noatime shared:1 - ext4 /dev/sda1 rw\n' > "$work/mounts/noatime"
  printf '36 1 8:1 / / rw shared:1 - ext4 /dev/sda1 rw\n' > "$work/mounts/strict"
}
prune_run() {
  out=$(CARAT_TOOLS_TEST=1 CACHE_PRUNE_MOUNTINFO="$work/mounts/$1" sh "$root/tools/cache_prune.sh" "$2" "$3" 2>&1)
  st=$?
}
prune_left() {
  (cd "$work/$1/cache/objects" && find . -type f | sort | tr '\n' ' ')
}

# group_prune_age: make cache-prune removes the objects of SPINEL_CACHE_DIR
# whose access time is older than CACHE_DAYS days and keeps the others, the
# modification time never deciding, says the size, the objects, and the free
# space before and after, takes its default N from the design, and refuses an
# N that is no whole number of days.
group_prune_age() {
  prune_mounts
  prune_stub age
  prune_obj age ab/old1.o 10
  prune_obj age ab/old2.o 8
  prune_obj age ab/aold.o 20
  prune_obj age cd/edge.o 6
  prune_obj age cd/new.o 2
  prune_obj age cd/fresh.o 0
  prune_obj age ab/mold.o 0
  touch -m -d "@$(( $(date +%s) - 30 * 86400 ))" "$work/age/cache/objects/ab/mold.o"
  prune_run strict "$work/age/cache" 7
  same "a prune of a stub cache passes" 0 "$st"
  same "the objects not read in 7 days are gone, the others kept, the modification time deciding nothing" "./ab/mold.o ./cd/edge.o ./cd/fresh.o ./cd/new.o " "$(prune_left age)"
  matches "it records the size, the objects, and the free space before" '^cache-prune: before: [0-9]+ KiB in 7 objects, [0-9]+ KiB free$' "$out"
  matches "it says what it removed" '^cache-prune: removed 3 objects not read in 7 days$' "$out"
  matches "it records the size, the objects, and the free space after" '^cache-prune: after: [0-9]+ KiB in 4 objects, [0-9]+ KiB free$' "$out"
  prune_run strict "$work/age/cache" 7
  same "a second prune passes" 0 "$st"
  matches "a second prune removes nothing" '^cache-prune: removed 0 objects not read in 7 days$' "$out"
  same "a second prune keeps what the first kept" "./ab/mold.o ./cd/edge.o ./cd/fresh.o ./cd/new.o " "$(prune_left age)"
  # a smaller N takes more
  prune_run strict "$work/age/cache" 1
  matches "N = 1 removes the objects read 6 and 2 days ago, not the one read now" '^cache-prune: removed 2 objects not read in 1 days$' "$out"
  same "N = 1 keeps what was read within a day" "./ab/mold.o ./cd/fresh.o " "$(prune_left age)"
  # the Makefile target, its variable, and its default N: the design's
  d=$(design_file)
  want=$(section "$d" "Cache figures" | sed -n 's/^- N: \([0-9]*\)$/\1/p')
  same "the Makefile's CACHE_DAYS default is the design's N" "$want" "$(sed -n 's/^CACHE_DAYS ?= \([0-9]*\)$/\1/p' "$root/Makefile")"
  same "cache-prune is phony" 1 "$(grep -c -E '^[.]PHONY: .* cache-prune ' "$root/Makefile")"
  prune_stub make
  prune_obj make ab/five.o 5
  prune_obj make ab/nine.o 9
  prune_obj make cd/now.o 0
  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL CARAT_TOOLS_TEST=1 CACHE_PRUNE_MOUNTINFO="$work/mounts/strict" make -s --no-print-directory -C "$root" cache-prune SPINEL_CACHE_DIR="$work/make/cache" 2>&1)
  st=$?
  same "make cache-prune passes" 0 "$st"
  matches "make cache-prune prunes at the default N" "^cache-prune: removed 1 objects not read in $want days\$" "$out"
  same "make cache-prune removed the object older than the default N" "./ab/five.o ./cd/now.o " "$(prune_left make)"
  out=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL CARAT_TOOLS_TEST=1 CACHE_PRUNE_MOUNTINFO="$work/mounts/strict" make -s --no-print-directory -C "$root" cache-prune SPINEL_CACHE_DIR="$work/make/cache" CACHE_DAYS=3 2>&1)
  same "make cache-prune CACHE_DAYS=3 passes" 0 "$?"
  same "CACHE_DAYS is the N" "./cd/now.o " "$(prune_left make)"
  # an N that is no whole number of days is a usage error and removes nothing
  prune_stub badn
  prune_obj badn ab/old.o 40
  for n in 0 -3 abc 1.5 ""; do
    prune_run strict "$work/badn/cache" "$n"
    same "N '$n' is refused with status 2" 2 "$st"
    same "N '$n' removes nothing" "./ab/old.o " "$(prune_left badn)"
  done
  out=$(CARAT_TOOLS_TEST=1 CACHE_PRUNE_MOUNTINFO="$work/mounts/strict" sh "$root/tools/cache_prune.sh" 2>&1)
  same "no argument is refused with status 2" 2 "$?"
}

# prune_proc NAME CACHE [VAR=VALUE...]: starts a process whose command name is
# NAME (a script whose file name is NAME, so the kernel shows NAME as its command
# name, which the prune reads from /proc as it reads a spinel, a spin, or a C
# compiler) with the variables given, its pid in proc_pid, and waits until the
# kernel shows the name. prune_stop ends it, and the script ends itself after 30
# seconds, so an interrupted test leaves no orphan keeping a compiler name.
proc_pid=
prune_proc() {
  pn=$1
  shift
  mkdir -p "$work/procbin"
  # a script, not a copy of sleep: a multicall coreutils refuses a copy under another name
  printf '%s\n' '#!/bin/sh' 'i=0' 'while [ "$i" -lt 30 ]; do sleep 1 > /dev/null 2>&1; i=$((i + 1)); done' > "$work/procbin/$pn"
  chmod +x "$work/procbin/$pn"
  env "$@" "$work/procbin/$pn" &
  proc_pid=$!
  i=0
  while [ "$(cat "/proc/$proc_pid/comm" 2> /dev/null)" != "$pn" ] && [ "$i" -lt 100 ]; do
    sleep 0.05
    i=$((i + 1))
  done
}
prune_stop() {
  [ -n "$proc_pid" ] && { kill "$proc_pid" 2> /dev/null; wait "$proc_pid" 2> /dev/null; }
  proc_pid=
}

# group_prune_running: the prune removes nothing and says why while a spinel, a
# spin, or a C compiler process uses the cache (by SPINEL_CACHE_DIR, or by the
# directory Spinel falls back to), and goes on when the compile uses another
# cache, when the process is no compile, or when it has ended.
group_prune_running() {
  prune_mounts
  c="$work/run/cache"
  for name in spinel spin gcc cc1 clang; do
    prune_stub run
    prune_obj run ab/old.o 40
    prune_proc "$name" SPINEL_CACHE_DIR="$c"
    prune_run strict "$c" 7
    prune_stop
    same "a $name process using the cache refuses the prune" 1 "$st"
    matches "the refusal for $name says a compile is running and names it" "^cache-prune: refused: a compile is running that uses the cache [(]$name, pid [0-9]+[)], nothing was removed\$" "$out"
    same "a prune refused for $name removed nothing" "./ab/old.o " "$(prune_left run)"
    same "a prune refused for $name printed no removal" 0 "$(printf '%s\n' "$out" | grep -c '^cache-prune: removed')"
  done
  # through a symlink to the cache, and through the directory Spinel falls back to
  prune_stub run
  prune_obj run ab/old.o 40
  ln -s "$c" "$work/run/link"
  prune_proc spinel SPINEL_CACHE_DIR="$work/run/link"
  prune_run strict "$c" 7
  prune_stop
  same "a compile that reaches the cache through a link refuses the prune" 1 "$st"
  mkdir -p "$work/xdg"
  rm -rf "$work/xdg/spinel"
  ln -s "$c" "$work/xdg/spinel"
  prune_proc spinel SPINEL_CACHE_DIR= XDG_CACHE_HOME="$work/xdg"
  prune_run strict "$c" 7
  prune_stop
  same "a compile with no SPINEL_CACHE_DIR falls back to XDG_CACHE_HOME/spinel and refuses the prune" 1 "$st"
  prune_proc spinel -u SPINEL_CACHE_DIR -u XDG_CACHE_HOME HOME="$work/home"
  mkdir -p "$work/home/.cache"
  rm -rf "$work/home/.cache/spinel"
  ln -s "$c" "$work/home/.cache/spinel"
  prune_run strict "$c" 7
  prune_stop
  same "a compile with neither variable falls back to HOME/.cache/spinel and refuses the prune" 1 "$st"
  same "the refused prunes removed nothing" "./ab/old.o " "$(prune_left run)"
  # what does not stop it
  prune_stub other
  prune_obj other ab/old.o 40
  mkdir -p "$work/other/elsewhere"
  prune_proc spinel SPINEL_CACHE_DIR="$work/other/elsewhere"
  prune_run strict "$work/other/cache" 7
  prune_stop
  same "a compile that uses another cache does not stop the prune" 0 "$st"
  same "the prune beside a compile of another cache removed the old object" "" "$(prune_left other)"
  prune_stub other
  prune_obj other ab/old.o 40
  prune_proc sleeper SPINEL_CACHE_DIR="$work/other/cache"
  prune_run strict "$work/other/cache" 7
  prune_stop
  same "a process that is no compile does not stop the prune" 0 "$st"
  prune_stub other
  prune_obj other ab/old.o 40
  prune_proc spinel SPINEL_CACHE_DIR="$work/other/cache"
  prune_stop
  prune_run strict "$work/other/cache" 7
  same "a compile that has ended does not stop the prune" 0 "$st"
  same "the prune after the compile ended removed the old object" "" "$(prune_left other)"
}

# group_prune_noatime: the prune refuses, removing nothing and saying so, on a
# mount with noatime, whose access times say nothing, or when it cannot read the
# mount options, takes the options of the longest mount point that holds the
# cache (a mount point that only starts like its path does not count), and reads
# relatime as day-grained: an object counts as not read in N days only past N
# and one more day, since the kernel moves an access time forward at most once
# a day.
group_prune_noatime() {
  prune_mounts
  here_phys=$(cd "$work" && pwd -P)
  prune_stub at
  prune_obj at ab/old.o 40
  prune_run noatime "$work/at/cache" 7
  same "a mount with noatime refuses the prune" 1 "$st"
  matches "the refusal says noatime" '^cache-prune: refused: the cache is on a mount with noatime, whose access times say nothing, nothing was removed$' "$out"
  same "a prune refused for noatime removed nothing" "./ab/old.o " "$(prune_left at)"
  same "a prune refused for noatime printed no removal" 0 "$(printf '%s\n' "$out" | grep -c '^cache-prune: removed')"
  prune_run missing "$work/at/cache" 7
  same "mount options that cannot be read refuse the prune" 1 "$st"
  matches "the refusal says the options cannot be read" '^cache-prune: refused: the mount options of the cache cannot be read, nothing was removed$' "$out"
  printf '36 1 8:1 / /elsewhere rw,relatime shared:1 - ext4 /dev/sda1 rw\n' > "$work/mounts/none"
  prune_run none "$work/at/cache" 7
  same "a table with no mount that holds the cache refuses the prune" 1 "$st"
  same "the refusals for options left the object" "./ab/old.o " "$(prune_left at)"
  # the longest mount point that holds the cache decides
  printf '36 1 8:1 / / rw,noatime - ext4 /dev/sda1 rw\n40 36 8:2 / %s rw,relatime - ext4 /dev/sdb1 rw\n' "$here_phys" > "$work/mounts/inner"
  prune_run inner "$work/at/cache" 7
  same "a relatime mount inside a noatime one decides" 0 "$st"
  printf '36 1 8:1 / / rw,relatime - ext4 /dev/sda1 rw\n40 36 8:2 / %s rw,noatime - ext4 /dev/sdb1 rw\n' "$here_phys" > "$work/mounts/innernoatime"
  prune_stub at
  prune_obj at ab/old.o 40
  prune_run innernoatime "$work/at/cache" 7
  same "a noatime mount inside a relatime one decides" 1 "$st"
  printf '36 1 8:1 / / rw,relatime - ext4 /dev/sda1 rw\n40 36 8:2 / %sx rw,noatime - ext4 /dev/sdb1 rw\n' "$here_phys" > "$work/mounts/prefix"
  prune_run prefix "$work/at/cache" 7
  same "a mount point that only starts like the path of the cache does not hold it" 0 "$st"
  # relatime is day-grained
  prune_stub rel
  prune_obj rel ab/a2.o 2
  prune_obj rel ab/a75.o 7
  prune_obj rel cd/a85.o 8
  prune_obj rel cd/a10.o 10
  touch -a -d "@$(( $(date +%s) - 7 * 86400 - 43200 ))" "$work/rel/cache/objects/ab/a75.o"
  touch -a -d "@$(( $(date +%s) - 8 * 86400 - 43200 ))" "$work/rel/cache/objects/cd/a85.o"
  prune_run relatime "$work/rel/cache" 7
  same "a relatime mount passes" 0 "$st"
  matches "it says the access times are day-grained and the cutoff" '^cache-prune: mounted relatime: access times are day-grained, so the cutoff is 8 days$' "$out"
  same "relatime keeps the objects read 2 and 7.5 days ago and removes those read 8.5 and 10 days ago" "./ab/a2.o ./ab/a75.o " "$(prune_left rel)"
  matches "it says what it removed" '^cache-prune: removed 2 objects not read in 7 days$' "$out"
  prune_stub rel
  prune_obj rel ab/a75.o 7
  touch -a -d "@$(( $(date +%s) - 7 * 86400 - 43200 ))" "$work/rel/cache/objects/ab/a75.o"
  prune_run strict "$work/rel/cache" 7
  same "the same object read 7.5 days ago goes without relatime" "" "$(prune_left rel)"
  same "a mount with no atime option prints no day-grain line" 0 "$(printf '%s\n' "$out" | grep -c 'day-grained')"
}

# group_prune_bounds: the prune touches only the objects of the cache,
# objects/XX/NAME.o as Spinel lays them: never the cache directory (empty or
# not), its objects directory, or the directories of objects, and nothing
# outside them (a file beside objects, deeper, behind a link, or hard linked
# elsewhere); it refuses a directory that is no cache, the root, and an objects
# directory that is a link.
group_prune_bounds() {
  prune_mounts
  prune_stub bd
  b="$work/bd"
  mkdir -p "$b/outside" "$b/cache/objects/ab/deep" "$b/cache/objects/cd/dir.o"
  prune_obj bd ab/old.o 40
  prune_obj bd cd/old.o 40
  prune_obj bd ab/keep.o 0
  prune_obj bd ab/deep/inner.o 40
  prune_obj bd cd/dir.o/inner.o 40
  head -c 100 /dev/zero > "$b/cache/root.o"
  head -c 100 /dev/zero > "$b/cache/objects/top.o"
  head -c 100 /dev/zero > "$b/cache/objects/ab/notes.txt"
  head -c 100 /dev/zero > "$b/outside/out.o"
  head -c 100 /dev/zero > "$b/outside/linked.o"
  ln "$b/outside/linked.o" "$b/cache/objects/cd/linked.o"
  ln -s "$b/outside/out.o" "$b/cache/objects/ab/symlink.o"
  mkdir -p "$b/outside/xx"
  head -c 100 /dev/zero > "$b/outside/xx/behind.o"
  ln -s "$b/outside/xx" "$b/cache/objects/ef"
  for f in root.o objects/top.o objects/ab/notes.txt objects/cd/linked.o; do touch -a -d "@$(( $(date +%s) - 40 * 86400 ))" "$b/cache/$f"; done
  touch -a -d "@$(( $(date +%s) - 40 * 86400 ))" "$b/outside/out.o" "$b/outside/xx/behind.o"
  prune_run strict "$b/cache" 7
  same "a prune of a cache with things beside its objects passes" 0 "$st"
  matches "it counts only objects of the layout" '^cache-prune: before: [0-9]+ KiB in 4 objects, [0-9]+ KiB free$' "$out"
  matches "it removes only those" '^cache-prune: removed 3 objects not read in 7 days$' "$out"
  same "what is not an object of the layout stays, a name hard linked elsewhere goes" "./ab/deep/inner.o ./ab/keep.o ./ab/notes.txt ./cd/dir.o/inner.o ./top.o " "$(cd "$b/cache/objects" && find . -type f | sort | tr '\n' ' ')"
  same "a file beside objects stays" 1 "$([ -f "$b/cache/root.o" ] && echo 1 || echo 0)"
  same "what lies outside the cache stays" "./linked.o ./out.o ./xx/behind.o " "$(cd "$b/outside" && find . -type f | sort | tr '\n' ' ')"
  same "the link to a file outside stays a link" 1 "$([ -L "$b/cache/objects/ab/symlink.o" ] && echo 1 || echo 0)"
  same "the link to a directory outside stays" 1 "$([ -L "$b/cache/objects/ef" ] && echo 1 || echo 0)"
  same "the directories of objects stay" "ab cd ef top.o " "$(cd "$b/cache/objects" && ls | tr '\n' ' ')"
  # the directory itself stays when no object is left
  prune_stub emp
  prune_obj emp ab/old.o 40
  prune_run strict "$work/emp/cache" 7
  same "a prune that removes every object passes" 0 "$st"
  same "the cache directory stays" 1 "$([ -d "$work/emp/cache" ] && echo 1 || echo 0)"
  same "its objects directory stays" 1 "$([ -d "$work/emp/cache/objects" ] && echo 1 || echo 0)"
  same "the directory of the object stays" 1 "$([ -d "$work/emp/cache/objects/ab" ] && echo 1 || echo 0)"
  # a link to the cache is the cache
  prune_stub lnk
  prune_obj lnk ab/old.o 40
  ln -s "$work/lnk/cache" "$work/lnk/link"
  prune_run strict "$work/lnk/link" 7
  same "a link to the cache prunes the cache" 0 "$st"
  same "the cache behind the link lost its old object" "" "$(prune_left lnk)"
  same "the link stays" 1 "$([ -L "$work/lnk/link" ] && echo 1 || echo 0)"
  # what it refuses
  prune_run strict "$work/none" 7
  same "a directory that is not there is refused" 1 "$st"
  matches "the refusal says it is no directory" '^cache-prune: refused: .* is no directory, nothing was removed$' "$out"
  mkdir -p "$work/nocache/sub"
  head -c 100 /dev/zero > "$work/nocache/sub/old.o"
  touch -a -d "@$(( $(date +%s) - 40 * 86400 ))" "$work/nocache/sub/old.o"
  prune_run strict "$work/nocache" 7
  same "a directory with no objects directory is refused" 1 "$st"
  matches "the refusal says it is no Spinel cache" '^cache-prune: refused: .* is no Spinel cache, it has no objects directory, nothing was removed$' "$out"
  same "the file of a directory that is no cache stays" 1 "$([ -f "$work/nocache/sub/old.o" ] && echo 1 || echo 0)"
  mkdir -p "$work/objlink/cache"
  ln -s "$b/outside" "$work/objlink/cache/objects"
  prune_run strict "$work/objlink/cache" 7
  same "an objects directory that is a link is refused" 1 "$st"
  matches "the refusal says the objects directory is a link" '^cache-prune: refused: .* has an objects directory that is a link, nothing was removed$' "$out"
  # the root is refused before anything is looked for: find, xargs, and rm are
  # stubs that only log (as are du and df, which would walk the machine), so no
  # run of this row can touch it
  mkdir -p "$work/stubbin"
  for tool in find xargs rm du df; do
    printf '#!/bin/sh\necho "$0" >> "%s/stub.log"\nexit 0\n' "$work" > "$work/stubbin/$tool"
    chmod +x "$work/stubbin/$tool"
  done
  : > "$work/stub.log"
  out=$(PATH="$work/stubbin:$PATH" CARAT_TOOLS_TEST=1 CACHE_PRUNE_MOUNTINFO="$work/mounts/strict" sh "$root/tools/cache_prune.sh" / 7 2>&1)
  st=$?
  same "the root is refused" 1 "$st"
  matches "the refusal says it is the root" '^cache-prune: refused: / is the root of the machine, nothing was removed$' "$out"
  same "the refusal of the root looked for no object and removed none" 0 "$(grep -c . "$work/stub.log")"
}

# prune_compile CACHE PROGRAM: compiles PROGRAM with Spinel's development flags
# into the cache CACHE and leaves the numbers of its unit line, "units=N hit=H
# miss=M", as the words units, hit, and miss.
prune_compile() {
  line=$(PATH="${PREFIX:-$root/tmp/.toolchain}/bin:$PATH" SPINEL_CACHE_DIR="$1" spinel "$2" -O 0 --incremental --cache-stats -o "$work/warm/out" 2>&1 | grep -E '^spinel: cache: units=' | head -n 1)
  units=$(printf '%s\n' "$line" | sed -n 's/.* units=\([0-9]*\) .*/\1/p')
  hit=$(printf '%s\n' "$line" | sed -n 's/.* hit=\([0-9]*\) .*/\1/p')
  miss=$(printf '%s\n' "$line" | sed -n 's/.* miss=\([0-9]*\) .*/\1/p')
}

# group_prune_warm: after a prune at N, a compile that was warm misses no unit
# it hit before: a hit refreshes the access time of its object, so a prune
# keeps every unit a compile read within N days and removes those no compile
# read, which the next compile of them misses (a cache that went idle for
# longer than N turns cold, as it must); the design records the same on the
# development builds of the editor and of the test runner, measured on a copy
# of the shared cache whose every object was ten days old.
group_prune_warm() {
  prune_mounts
  rm -rf "$work/warm"
  mkdir -p "$work/warm"
  c="$work/warm/cache"
  printf 'puts [1, 2, 3].map { |x| x * 2 }.sum\n' > "$work/warm/p.rb"
  printf 'h = { "a" => 1, "b" => 2 }\nputs h.keys.join(",")\nputs h.values.map { |v| v + 1 }.inspect\n' > "$work/warm/q.rb"
  prune_compile "$c" "$work/warm/p.rb"
  pu=$units
  same "the first compile of a program is cold" "$pu 0 $pu" "$units $hit $miss"
  prune_compile "$c" "$work/warm/q.rb"
  qu=$units
  same "the second program shares some units and has some of its own" yes "$([ "$qu" -gt 0 ] && [ "$miss" -gt 0 ] && [ "$miss" -lt "$qu" ] && echo yes || echo no)"
  qown=$miss
  all=$(find "$c/objects" -type f -name '*.o' | wc -l | tr -d ' ')
  find "$c/objects" -type f -name '*.o' -exec touch -a -m -d "@$(( $(date +%s) - 10 * 86400 ))" {} +
  # a warm compile of the first program refreshes the units it reads
  prune_compile "$c" "$work/warm/p.rb"
  same "a warm compile of the first program hits every unit" "$pu $pu 0" "$units $hit $miss"
  prune_run strict "$c" 7
  same "the prune passes" 0 "$st"
  matches "the prune removed the objects of the other program, no compile read them in 10 days" "^cache-prune: removed $qown objects not read in 7 days\$" "$out"
  same "the objects the compile read are all that is left" "$pu" "$(find "$c/objects" -type f -name '*.o' | wc -l | tr -d ' ')"
  prune_compile "$c" "$work/warm/p.rb"
  same "after the prune the warm compile misses no unit it hit before" "$pu $pu 0" "$units $hit $miss"
  prune_compile "$c" "$work/warm/q.rb"
  same "the units no compile read in 10 days are compiled again" "$qu $((qu - qown)) $qown" "$units $hit $miss"
  same "the cache held every unit of both programs before" "$((pu + qown))" "$all"
  # the design records the same for the compiles of the editor and the runner
  d=$(design_file)
  [ -n "$d" ] || { same "the design of the change is found" yes no; return; }
  sec=$(section "$d" "Prune figures")
  lines() { printf '%s\n' "$sec" | grep -c -E "$1"; }
  same "the figures name the pin and the machine" 1 "$(lines '^- pin: Spinel d6d4a5f0, four cores, [0-9]+ GB$')"
  same "the figures name the cache they were measured on" 1 "$(lines '^- cache: a copy of the shared cache, every object set to 10 days since its last read, then read by a warm dev-build and a warm test-build, then pruned$')"
  nn=$(section "$d" "Cache figures" | sed -n 's/^- N: \([0-9]*\)$/\1/p')
  same "the prune is at the N of the cache figures" 1 "$(lines "^- prune: N $nn, removed [0-9]+ objects\$")"
  same "the figures hold the cache before and after" 2 "$(lines '^- (before|after): [0-9]+ KiB in [0-9]+ objects, free [0-9]+ KiB$')"
  bo=$(printf '%s\n' "$sec" | sed -n 's/^- before: [0-9]* KiB in \([0-9]*\) objects, .*$/\1/p')
  ao=$(printf '%s\n' "$sec" | sed -n 's/^- after: [0-9]* KiB in \([0-9]*\) objects, .*$/\1/p')
  ro=$(printf '%s\n' "$sec" | sed -n 's/^- prune: N [0-9]*, removed \([0-9]*\) objects$/\1/p')
  same "the objects removed are those that went" "$(( ${bo:-0} - ${ao:-0} ))" "${ro:-x}"
  same "the prune removed something and left something" yes "$([ "${ro:-0}" -gt 0 ] && [ "${ao:-0}" -gt 0 ] && echo yes || echo no)"
  same "the compile figures before the prune are recorded" 2 "$(lines '^- before the prune: (dev-build|test-build) [0-9]+ of [0-9]+ units hit$')"
  same "the compile figures after the prune are recorded" 2 "$(lines '^- after the prune: (dev-build|test-build) [0-9]+ of [0-9]+ units hit$')"
  for b in dev-build test-build; do
    bf=$(printf '%s\n' "$sec" | sed -n "s/^- before the prune: $b \([0-9]*\) of \([0-9]*\) units hit\$/\1 \2/p")
    af=$(printf '%s\n' "$sec" | sed -n "s/^- after the prune: $b \([0-9]*\) of \([0-9]*\) units hit\$/\1 \2/p")
    hitall=$(printf '%s\n' "$bf" | awk 'NF == 2 && $1 == $2 && $2 > 0 { print "yes" }')
    same "$b hit every unit it compiled before the prune" yes "${hitall:-no}"
    same "$b missed no unit after the prune that it hit before" "$bf" "$af"
  done
  same "the figures give one reading" 1 "$(lines '^- reading: ')"
}

# group_prune_by_hand: nothing calls the prune of the compile cache but a hand:
# no step of deliver.js (Prepare included) or of tools/workflow.sh, no agent,
# command, skill, or setting under .claude, no workflow of CI, no other tools
# script, and no target of the Makefile (a stage list, a prerequisite, a
# recipe) names make cache-prune or tools/cache_prune.sh, and docs/workflow.md
# says no step of the workflow prunes the cache, which waits for the user.
group_prune_by_hand() {
  hits=$(cd "$root" && grep -r -l -E 'cache-prune|cache_prune' .claude .github tools 2> /dev/null | sort | tr '\n' ' ')
  same "only the script and its rows name the prune under .claude, .github, and tools" "tools/cache_prune.sh tools/verify_speed_test.sh " "$hits"
  for f in .claude/workflows/deliver.js tools/workflow.sh tools/workflow_guard.sh tools/gates.sh tools/agent_guard.sh tools/tools_scope.sh tools/tools_ci.sh tools/job_pool.sh .github/workflows/ci.yml .github/workflows/main.yml .claude/settings.json; do
    same "$f does not name the prune" 0 "$(grep -c -E 'cache-prune|cache_prune' "$root/$f")"
  done
  same "no agent, command, or skill names the prune" 0 "$(grep -r -c -E 'cache-prune|cache_prune' "$root/.claude/agents" "$root/.claude/commands" "$root/.claude/skills" | awk -F: '{ n += $2 } END { print n + 0 }')"
  # Prepare is the step that links the shared cache: it only links it
  prep=$(awk '/Prepare/ { on = 1 } on { print } /preflight/ && on { exit }' "$root/.claude/workflows/deliver.js")
  same "the Prepare step of deliver.js is found" yes "$([ -n "$prep" ] && echo yes || echo no)"
  same "Prepare does not prune" 0 "$(printf '%s\n' "$prep" | grep -c -i 'prune')"
  # the Makefile: the phony list and the target's own line are the only places
  mk=$(grep -v '^[[:space:]]*#' "$root/Makefile" | grep -E 'cache-prune|cache_prune')
  same "the Makefile names the prune on three lines" 3 "$(printf '%s\n' "$mk" | grep -c .)"
  same "one of them is the phony list" 1 "$(printf '%s\n' "$mk" | grep -c -E '^[.]PHONY: ')"
  same "one is the target, with no prerequisite" 1 "$(printf '%s\n' "$mk" | grep -c -x 'cache-prune:')"
  same "one is its recipe, the script on the directory and the days" 1 "$(printf '%s\n' "$mk" | grep -c -x -F -e "$(printf '\t')@sh tools/cache_prune.sh \"\$(SPINEL_CACHE_DIR)\" \"\$(CACHE_DAYS)\"")"
  for var in CHECK_STAGES FAST_STAGES PARTS; do
    same "$var does not hold the prune" 0 "$(sed -n "s/^$var *:\\{0,1\\}[?]\\{0,1\\}= //p" "$root/Makefile" | grep -c 'cache-prune')"
  done
  same "no target takes the prune as a prerequisite" 0 "$(grep -c -E '^[a-zA-Z$(][^:=]*:[^=]*[[:space:]]cache-prune' "$root/Makefile" | tr -d ' ')"
  # the documents say it
  wf=$(grep -c -E 'No step of the workflow prunes the compile cache: `make cache-prune` runs only when the user asks for it, by hand[.]' "$root/docs/workflow.md")
  same "docs/workflow.md says no step prunes the cache and the user asks for it" 1 "$wf"
}

# group_prune_docs: make help lists cache-prune and says it is run by hand, and
# the command table of docs/conventions.md has its row: the days (CACHE_DAYS),
# the access time, what makes it refuse, that it never removes the directory,
# that it is by hand, and that no step of the workflow runs it.
group_prune_docs() {
  help=$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory -C "$root" help 2> /dev/null | grep -E '^  cache-prune[[:space:]]')
  same "make help lists cache-prune" 1 "$(printf '%s\n' "$help" | grep -c .)"
  for want in 'by hand' 'CACHE_DAYS' 'access time' 'noatime' 'SPINEL_CACHE_DIR'; do
    same "the help line says $want" 1 "$([ "$(printf '%s\n' "$help" | grep -c -F -e "$want")" -ge 1 ] && echo 1 || echo 0)"
  done
  row=$(grep -F -e '| `make cache-prune` |' "$root/docs/conventions.md")
  same "docs/conventions.md has a row for make cache-prune" 1 "$(printf '%s\n' "$row" | grep -c .)"
  for want in 'by hand' 'CACHE_DAYS' 'access time' 'noatime' 'relatime' 'while a compile' 'never removes the cache directory' 'no step of the workflow' 'tools/cache_prune.sh' 'before and after'; do
    same "the row says $want" 1 "$([ "$(printf '%s\n' "$row" | grep -c -F -e "$want")" -ge 1 ] && echo 1 || echo 0)"
  done
  d=$(design_file)
  nn=$(section "$d" "Cache figures" | sed -n 's/^- N: \([0-9]*\)$/\1/p')
  same "the row names the default N of the design" 1 "$([ "$(printf '%s\n' "$row" | grep -c -F -e "default $nn")" -ge 1 ] && echo 1 || echo 0)"
  same "the variable of the help line is listed" 1 "$(env -u MAKEFLAGS -u MFLAGS -u MAKELEVEL make --no-print-directory -C "$root" help 2> /dev/null | grep -c -F -e "CACHE_DAYS=$nn")"
}
# group_prune_zombie: a compile that has ended but is not yet reaped (a zombie,
# whose environ cannot be opened) uses no cache, so it does not refuse the prune
# and prints no open error.
group_prune_zombie() {
  prune_mounts
  c="$work/zombie/cache"
  prune_stub zombie
  prune_obj zombie ab/old.o 40
  mkdir -p "$work/procbin"
  printf '%s\n' '#!/bin/sh' 'exit 0' > "$work/procbin/spinel"
  chmod +x "$work/procbin/spinel"
  rm -f "$work/zombie.pid"
  # the parent execs sleep and never waits, so its child stays a zombie
  SPINEL_CACHE_DIR="$c" sh -c '"$0" & echo $! > "$1"; exec sleep 30' "$work/procbin/spinel" "$work/zombie.pid" &
  zparent=$!
  i=0
  while ! grep -q '^State:.Z' "/proc/$(cat "$work/zombie.pid" 2> /dev/null)/status" 2> /dev/null && [ "$i" -lt 100 ]; do
    sleep 0.05
    i=$((i + 1))
  done
  matches "the ended compile is a zombie before the prune" '^State:.Z' "$(cat "/proc/$(cat "$work/zombie.pid")/status" 2> /dev/null)"
  prune_run strict "$c" 7
  kill "$zparent" 2> /dev/null
  wait "$zparent" 2> /dev/null
  same "a zombie compile does not refuse the prune" 0 "$st"
  same "a zombie compile does not print an open error" 0 "$(printf '%s\n' "$out" | grep -c 'cannot open')"
  same "the prune beside a zombie compile removed the old object" "" "$(prune_left zombie)"
}

# group_prune_failure: the prune is no success when find or rm failed: an N of
# more digits than the cutoff can hold is a usage error (status 2) that removes
# nothing, a find that fails ends the run with status 1 and no removal line, and
# an rm that fails does the same and does not say it removed the objects.
group_prune_failure() {
  prune_mounts
  prune_stub big
  prune_obj big ab/old.o 40
  prune_run strict "$work/big/cache" 6405119470038039
  same "an N of sixteen digits is refused with status 2" 2 "$st"
  same "an N of sixteen digits says no removal" 0 "$(printf '%s\n' "$out" | grep -c '^cache-prune: removed')"
  same "an N of sixteen digits removes nothing" "./ab/old.o " "$(prune_left big)"
  prune_run strict "$work/big/cache" 100000
  same "an N of six digits is refused with status 2" 2 "$st"
  prune_run strict "$work/big/cache" 99999
  same "an N of five digits passes" 0 "$st"
  # find and rm that fail, the others passing through
  realfind=$(command -v find)
  realrm=$(command -v rm)
  mkdir -p "$work/failbin"
  printf '#!/bin/sh\nfor a in "$@"; do [ "$a" = -print0 ] && exit 1; done\nexec "%s" "$@"\n' "$realfind" > "$work/failbin/find"
  chmod +x "$work/failbin/find"
  prune_stub bad
  prune_obj bad ab/old.o 40
  out=$(PATH="$work/failbin:$PATH" TMPDIR="$work" CARAT_TOOLS_TEST=1 CACHE_PRUNE_MOUNTINFO="$work/mounts/strict" sh "$root/tools/cache_prune.sh" "$work/bad/cache" 7 2>&1)
  st=$?
  same "a find that fails is refused with status 1" 1 "$st"
  same "a find that fails says no removal" 0 "$(printf '%s\n' "$out" | grep -c '^cache-prune: removed')"
  matches "a find that fails says it failed" '^cache-prune: failed: ' "$out"
  same "a find that fails leaves the object" "./ab/old.o " "$(prune_left bad)"
  rm -f "$work/failbin/find"
  printf '#!/bin/sh\nfor a in "$@"; do case $a in *.o) exit 1 ;; esac; done\nexec "%s" "$@"\n' "$realrm" > "$work/failbin/rm"
  chmod +x "$work/failbin/rm"
  out=$(PATH="$work/failbin:$PATH" TMPDIR="$work" CARAT_TOOLS_TEST=1 CACHE_PRUNE_MOUNTINFO="$work/mounts/strict" sh "$root/tools/cache_prune.sh" "$work/bad/cache" 7 2>&1)
  st=$?
  same "an rm that fails is refused with status 1" 1 "$st"
  same "an rm that fails says no removal of objects" 0 "$(printf '%s\n' "$out" | grep -c '^cache-prune: removed')"
  matches "an rm that fails says it failed" '^cache-prune: failed: ' "$out"
  same "an rm that fails leaves the object" "./ab/old.o " "$(prune_left bad)"
}

# The comment above prune_proc says what the stub is: a script whose file name
# is the command name, not a copy of sleep (a multicall coreutils refuses one).
group_prune_comment() {
  doc=$(awk '/^# prune_proc NAME/ { on = 1 } on && /^prune_proc\(\)/ { exit } on { print }' "$here/verify_speed_test.sh")
  same "the comment above prune_proc is found" yes "$([ -n "$doc" ] && echo yes || echo no)"
  same "the comment above prune_proc does not call the stub a copy of sleep" 0 "$(printf '%s\n' "$doc" | grep -c 'a copy of sl''eep')"
  matches "the comment above prune_proc says the stub is a script" 'a script' "$doc"
}

# The stub prune_proc starts ends itself: a loop that counts to a bound, never a
# loop that runs on, so an orphan left by an interrupted test goes away by itself
# and does not keep a compiler name that makes a later prune refuse.
group_prune_stub_ends() {
  prune_proc stubends
  stub=$(cat "$work/procbin/stubends" 2> /dev/null)
  prune_stop
  same "the stub script is found" yes "$([ -n "$stub" ] && echo yes || echo no)"
  same "the stub does not loop with no bound" 0 "$(printf '%s\n' "$stub" | grep -c -E 'while +(:|true)')"
  matches "the stub counts to a bound" '(-lt|-le) +[0-9]+' "$stub"
  # the bound is short: one second a step, at most a minute
  bound=$(printf '%s\n' "$stub" | sed -n 's/.*-l[te] *\([0-9][0-9]*\).*/\1/p' | sed -n '1p')
  same "the stub's bound is at most 60" yes "$([ -n "$bound" ] && [ "$bound" -le 60 ] && echo yes || echo no)"
}

# The header of tools/cache_prune.sh says what the refusal does for a compile whose
# environment cannot be read: a compile that has ended (a zombie, or gone) does
# not refuse, and the read is tried once more before the prune refuses.
group_prune_header() {
  head=$(sed -n '1,/^set -u/p' "$root/tools/cache_prune.sh")
  same "the header of cache_prune.sh is found" yes "$([ -n "$head" ] && echo yes || echo no)"
  matches "the header says an ended compile does not refuse" 'unless it has ended' "$head"
  matches "the header names a zombie" 'zombie' "$head"
  matches "the header names the one retry" 'once more|one retry|retries once' "$head"
}

# The pull request text says what the tasks say: its Testing section counts
# the tasks of tasks.md and names the last one, and names every review task by
# its ID, so a review task added after the text was written is not missing.
group_pr_text() {
  pr=""
  tasks=""
  for d in "$root/openspec/changes/verify-speed" "$root"/openspec/changes/archive/????-??-??-verify-speed; do
    [ -f "$d/pr.md" ] && { pr=$d/pr.md; tasks=$d/tasks.md; break; }
  done
  same "the pull request text is found" yes "$([ -n "$pr" ] && echo yes || echo no)"
  [ -n "$pr" ] || return
  ids=$(sed -n 's/^- \[.\] \([0-9][0-9]*\.[0-9][0-9]*\) .*/\1/p' "$tasks")
  count=$(printf '%s\n' "$ids" | wc -l | tr -d ' ')
  first=$(printf '%s\n' "$ids" | sed -n '1p')
  last=$(printf '%s\n' "$ids" | sed -n '$p')
  testing=$(section "$pr" Testing)
  matches "the Testing section counts $count tasks from $first to $last" "$count tasks from $first to $last" "$testing"
  for r in $(sed -n 's/^- \[.\] \([0-9][0-9]*\.[0-9][0-9]*\) .*\[review\].*/\1/p' "$tasks"); do
    matches "the Testing section names the review task $r" "task $r( |,|;|\\.|\$)" "$testing"
  done
}

groups=${*:-overlap-design overlap-deferred ci-tools-job ci-tools-moved ci-tools-spin ci-tools-design ci-tools-docs generators-design joint-design joint-target gone-design prune-design prune-age prune-running prune-noatime prune-bounds prune-warm prune-by-hand prune-docs prune-failure prune-zombie prune-comment prune-stub-ends prune-header pr-text}
for g in $groups; do
  case $g in
    overlap-design) group_overlap_design ;;
    overlap-deferred) group_overlap_deferred ;;
    ci-tools-job) group_ci_tools_job ;;
    ci-tools-moved) group_ci_tools_moved ;;
    ci-tools-spin) group_ci_tools_spin ;;
    ci-tools-design) group_ci_tools_design ;;
    ci-tools-docs) group_ci_tools_docs ;;
    generators-design) group_generators_design ;;
    joint-design) group_joint_design ;;
    joint-target) group_joint_target ;;
    gone-design) group_gone_design ;;
    prune-design) group_prune_design ;;
    prune-age) group_prune_age ;;
    prune-running) group_prune_running ;;
    prune-noatime) group_prune_noatime ;;
    prune-bounds) group_prune_bounds ;;
    prune-warm) group_prune_warm ;;
    prune-by-hand) group_prune_by_hand ;;
    prune-docs) group_prune_docs ;;
    prune-failure) group_prune_failure ;;
    prune-zombie) group_prune_zombie ;;
    prune-comment) group_prune_comment ;;
    prune-stub-ends) group_prune_stub_ends ;;
    prune-header) group_prune_header ;;
    pr-text) group_pr_text ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   verify speed: $g"
done
