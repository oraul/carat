#!/bin/sh
# Tests the upstream requests of the change compile-root-cause: each cause of
# the slow compile that only Spinel can remove has an entry in
# docs/deferred.md with its reduced reproducer and its figures at the
# pin, and the entry is written to be offered to Spinel's maintainers with the
# figures (carat never pins a fork or an older Spinel).
# Usage: sh tools/upstream_requests_test.sh [GROUP...]   with no group, every group runs;
# groups: entries probes patches
# Run from the repository root or anywhere: it finds the repository from its own path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
fail=0
DEFERRED=${UPSTREAM_DEFERRED:-$repo/docs/deferred.md}

# same NAME WANT GOT: report a difference between two texts.
same() {
  if [ "$2" != "$3" ]; then
    echo "fail: $1"
    printf 'wanted: %s\n' "$2"
    printf 'got:    %s\n' "$3"
    fail=1
  fi
}

# count TEXT PATTERN: the lines of the text the extended pattern matches.
count() {
  printf '%s\n' "$1" | grep -c -E -e "$2"
}

# entry CODE: the lines of the entry of docs/deferred.md whose heading
# ends in (CODE), its heading line first, up to the next heading.
entry() {
  awk -v c="($1)" '
    /^## / { on = (substr($0, length($0) - length(c) + 1) == c) }
    on { print }' "$DEFERRED"
}

# bullet TEXT LABEL: the text of the bullet "- LABEL: ..." of an entry.
bullet() {
  printf '%s\n' "$1" | sed -n "s/^- $2: //p" | head -n 1
}

# check_entry CODE: the entry has its heading once, the fields of every entry
# of the file, a reproducer, the probe that runs it (its group, its ratio at
# 26bc71e3, the pin of the bump, and the band the ratio must stay in), its figures
# at d6d4a5f0, at 22c7b3d3, and at 26bc71e3, and what carat gains.
check_entry() {
  code=$1
  text=$(entry "$code")
  same "the file holds one entry whose heading ends in ($code)" 1 "$(count "$text" '^## ')"
  title=$(printf '%s\n' "$text" | sed -n 's/^## //p' | head -n 1)
  same "($code) the Heading bullet repeats the heading" "$title" "$(bullet "$text" Heading)"
  for label in From Source Where 'Accepted when' Entry; do
    same "($code) the entry has the bullet $label" 1 "$(count "$text" "^- $label: .{20,}")"
  done
  for label in Reproducer 'Figures at d6d4a5f0' 'Figures at 22c7b3d3' 'Figures at 26bc71e3' Gain; do
    same "($code) the entry has the bullet $label" 1 "$(count "$text" "^- $label: .{40,}")"
  done
  probe=$(bullet "$text" Probe)
  same "($code) the Probe bullet names its group, its ratio, and its band" 1 "$(printf '%s\n' "$probe" | grep -c -E '^group upstream-[a-z]+ of tools/spinel_pin_test[.]sh, ratio [0-9][0-9.]* at 26bc71e3 [(]band [0-9][0-9.]* to [0-9][0-9.]*[)]')"
  same "($code) the figures say seconds" 1 "$(count "$(bullet "$text" 'Figures at d6d4a5f0')" '[0-9] s')"
}

# group_entries: the causes only Spinel can remove, the missing cache of the
# analysis between runs (U1, since --incremental caches only the C units) and
# the regression of the analysis passes between the pin and the commit the
# bump named (U2, its first bad commit and its per-pass table), each have an
# entry with their reduced probe and their figures at d6d4a5f0.
group_entries() {
  check_entry U1
  fig=$(bullet "$(entry U1)" 'Figures at d6d4a5f0')
  case $fig in
    *--incremental*) ;;
    *) echo "fail: (U1) the figures do not say they were taken with --incremental"; fail=1 ;;
  esac
  check_entry U2
  text=$(entry U2)
  same "(U2) the entry names the first bad commit" 1 "$(count "$text" '^- First bad commit: 6e15c4cf[0-9a-f]* ')"
  same "(U2) the table's head" 1 "$(count "$text" '^[|] pass [|] d6d4a5f0 ms [|] 5d4a2888 ms [|] times [|]$')"
  num='[0-9][0-9]*([.][0-9]+)?'
  same "(U2) the table has the six passes" 6 "$(count "$text" "^[|] (infer_param_types_settle|infer_write_types|analysis_fixpoint|an_late_widen|an_method_backstops|an_cls_facts) [|] $num [|] $num [|] $num [|]\$")"
}

# probe_groups: the group each entry of the deferred list names in its Probe
# bullet, one "CODE GROUP" per line, the code the one its heading ends in.
probe_groups() {
  awk '
    /^## / { code = ""; if (match($0, /[(][US][0-9]+[)]$/)) code = substr($0, RSTART + 1, RLENGTH - 2) }
    code != "" && /^- Probe: group / { g = $4; sub(/,$/, "", g); print code, g }' "$DEFERRED"
}

# group_probes: each entry's probe runs as a group of tools/spinel_pin_test.sh
# (a function of its own, a row of its case, its name in the header's list of
# the upstream groups, a row of tools/tools_test.sh), the group fails while its
# entry is missing, and fails when the ratio it measures is outside the band
# the entry records (a Spinel that fixed the cost, or made it worse, shows).
group_probes() {
  pin="$repo/tools/spinel_pin_test.sh"
  pairs=$(probe_groups)
  same "the deferred list names the probes of U1 and U2" 2 "$(printf '%s\n' "$pairs" | grep -c -E '^U[12] upstream-')"
  work=$(mktemp -d "${TMPDIR:-/tmp}/carat-upstream-requests-test.XXXXXX")
  trap 'rm -rf "$work"' EXIT
  : > "$work/empty.md"
  printf '%s\n' "$pairs" > "$work/pairs"
  while read -r code g; do
    [ -n "$g" ] || continue
    fn=$(printf '%s' "$g" | tr - _)
    same "$g: the pin test has its function" 1 "$(grep -c -E "^group_$fn[(][)] [{]" "$pin")"
    same "$g: the case of the pin test runs it" 1 "$(grep -c -F -- "    $g) group_$fn ;;" "$pin")"
    same "$g: the header lists it among the upstream groups" 1 "$(grep -E '^# upstream groups: ' "$pin" | grep -c -E "(^| )$g( |$)")"
    same "$g: tools/tools_test.sh runs it" 1 "$(grep -c -F -- "sh tools/spinel_pin_test.sh $g' _ " "$repo/tools/tools_test.sh")"
    out=$(cd "$repo" && UPSTREAM_DEFERRED="$work/empty.md" sh "$pin" "$g" 2>&1)
    status=$?
    same "$g: it fails when the deferred list holds no entry" 1 "$status"
    same "$g: it says which entry is missing" 1 "$(printf '%s\n' "$out" | grep -c -F -- "holds no entry whose heading ends in ($code)")"
  done < "$work/pairs"
  # a band the measured ratio cannot be in fails the group, whatever Spinel does
  if command -v spinel > /dev/null 2>&1 && command -v spin > /dev/null 2>&1; then
    sed 's/ratio [0-9.]* at 26bc71e3 (band [0-9.]* to [0-9.]*)/ratio 50 at 26bc71e3 (band 40 to 60)/' "$DEFERRED" > "$work/band.md"
    out=$(cd "$repo" && UPSTREAM_DEFERRED="$work/band.md" sh "$pin" upstream-cache 2>&1)
    same "upstream-cache fails outside its band" 1 "$?"
    same "upstream-cache names the band" 1 "$(printf '%s\n' "$out" | grep -c -F -- 'outside the band 40 to 60')"
  fi
}

# group_patches: the entries S1 to S5 are written to be offered to Spinel's
# maintainers with the figures: each has its reduced reproducer, its figures at
# d6d4a5f0 and at 3f2edb3f (a scratch tree, diagnosis only, never a pin), the
# file and line it changes at both, what carat gains in seconds, and the names
# the request turns on.
group_patches() {
  for pair in 'S1 cls_value_sg_accessor_any sga_index comp_add_sg_reader' 'S2 local_write_handed_on class_value_escapes parent' 'S3 keyword_init cplan_aref_builds Array.String' 'S4 an_settle_seed_boxes box_held dependency' 'S5 cf_solve compute_reachable soundness'; do
    set -- $pair
    code=$1
    shift
    check_entry "$code"
    text=$(entry "$code")
    same "($code) the entry has the figures at 3f2edb3f" 1 "$(count "$text" '^- Figures at 3f2edb3f: .{40,}')"
    same "($code) the entry names its sites at both pins" 1 "$([ "$(count "$text" '^- Site: src/[a-z_]+[.]c:[0-9]+ at 26bc71e3 holds `[^`]+`, at 22c7b3d3 src/[a-z_]+[.]c:[0-9]+, at 3f2edb3f src/[a-z_]+[.]c:[0-9]+: .{10,}')" -ge 1 ] && echo 1 || echo 0)"
    same "($code) the gain says seconds" 1 "$(count "$(bullet "$text" Gain)" '[0-9] s')"
    for word in "$@"; do
      same "($code) the entry names $word" 1 "$([ "$(count "$text" "$word")" -ge 1 ] && echo 1 || echo 0)"
    done
  done
  text=$(entry S5)
  same "(S5) the entry says 14 sites set reachable later" 1 "$([ "$(count "$text" '14 sites')" -ge 1 ] && echo 1 || echo 0)"
  same "(S5) the entry says it is a design discussion" 1 "$([ "$(count "$text" 'design discussion')" -ge 1 ] && echo 1 || echo 0)"
  text=$(entry S3)
  same "(S3) the reproducer names the keyword_init Struct, its zero-argument initialize, and the boxed two-argument []" 1 "$(count "$(bullet "$text" Reproducer)" 'keyword_init.*zero-argument.*two-argument')"
}

groups=${*:-entries probes patches}
for g in $groups; do
  case $g in
    entries) group_entries ;;
    probes) group_probes ;;
    patches) group_patches ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done

if [ "$fail" -ne 0 ]; then
  exit 1
fi
for g in $groups; do
  echo "ok   upstream requests: $g"
done
