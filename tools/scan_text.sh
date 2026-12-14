#!/bin/sh
# The one scanner of the text CLAUDE.md's hard rules forbid, with the
# patterns of tools/rules.sh: a URL (a scheme followed by :// and a host
# character, a host starting with www and a dot, or a bare host and path),
# an email address, a session id, a model name, and a secret. The only
# exceptions are the co-author trailer's address, the Spinel clone address
# on the Makefile's remote add line of the toolchain target, and an agent's
# frontmatter tier alias. Run by the content and pr-body gates
# (tools/gates.sh), the docs lint, and the pull request scan
# (tools/pr_scan.sh).
#
# Usage: sh tools/scan_text.sh [--diff] [--log RANGE] [--where NAME]
#   [FILE...]
#   Reads each FILE, or standard input, as bytes in the C locale (LC_ALL=C,
#   whatever the caller's locale, so no byte is decoded as a character and
#   an invalid one never changes a hit or crashes awk), and prints every
#   hit as "WHERE:LINE: KIND: TEXT", KIND one of url, email, session id,
#   model name, and secret, whose text is never shown (a secret shape
#   inside a shown URL or address is masked too). WHERE is NAME, else the
#   file, else stdin. A URL split where a line wraps is reported at its
#   first line. A file with a NUL byte is not read: "note: WHERE: a binary
#   file, not scanned".
#   --diff: the input is a unified diff (git diff, or git log -p of several
#   commits); only its added lines are scanned, each at its path and new
#   line number, a +++ line read as a path header only before the first
#   hunk of its file, and a binary file's diff noted, not read.
#   --log RANGE: the input is the log of RANGE in the current repository,
#   its commits' added lines against each parent (-m, so a merge's
#   resolution too), every file read as text whatever its bytes or its
#   attributes (--text), so no file hides its lines; implies --diff, exits
#   2 when git cannot read RANGE
# Exits 1 when anything matched, 2 on a usage error, a missing file, a bad
#   range, or a step of the scan that failed (with a "scan_text:" message),
#   else 0.
set -u
LC_ALL=C
export LC_ALL

here=$(cd "$(dirname "$0")" && pwd)
. "$here/rules.sh"
# The co-author trailer's address, the one email allowed.
ADDRESS=${TRAILER#*<}
ADDRESS=${ADDRESS%>*}

usage() {
  sed -n '/^# Usage:/,/^set -u/p' "$0" | sed -e '$d' -e 's/^# \{0,1\}//' >&2
  exit 2
}

diff=0
range=""
where=""
while [ $# -gt 0 ]; do
  case "$1" in
    --diff) diff=1; shift ;;
    --log) [ $# -ge 2 ] || usage; case "$2" in -*) usage ;; esac; range=$2; diff=1; shift 2 ;;
    --where) [ $# -ge 2 ] || usage; where=$2; shift 2 ;;
    --) shift; break ;;
    -?*) usage ;;
    *) break ;;
  esac
done

# die STEP: a step failed, so the text was not fully read: the scanner's own
# message and exit 2, never a clean scan, nor a hit.
die() {
  echo "scan_text: $1 failed, so the text was not fully read" >&2
  exit 2
}

work=$(mktemp -d "${TMPDIR:-/tmp}/carat-scan.XXXXXX") || die mktemp
trap 'rm -rf "$work"' EXIT
: > "$work/rows"
: > "$work/notes"
export URL_RE MODEL_PATH_RE MODEL_LINE_RE CONFIG_PATH_RE

# Rows "FLAG<TAB>WHERE:LINE<TAB>WHERE<TAB>TEXT": l for a line, j for the
# last word of a line joined to the first word of the next, kept only when
# the join is a URL and neither word is.
ROWS='
function emit(path, n, text,    last, first, joined) {
  sub(/\r$/, "", text)
  if (prev_path == path && prev_n == n - 1 && prev_text ~ /[^[:space:]]$/) {
    last = prev_text; sub(/.*[[:space:]]/, "", last)
    first = text; sub(/^[[:space:]]*([#;>*-]+|\/\/)?[[:space:]]*/, "", first); sub(/[[:space:]].*/, "", first)
    joined = last first
    if (first != "" && tolower(joined) ~ url && tolower(last) !~ url && tolower(first) !~ url)
      printf "j\t%s:%d\t%s\t%s\n", path, prev_n, path, joined
  }
  printf "l\t%s:%d\t%s\t%s\n", path, n, path, text
  prev_path = path; prev_n = n; prev_text = text
}
BEGIN { url = ENVIRON["URL_RE"] }
mode == "text" { emit(base, FNR, $0); next }
/^diff --git / { header = 1; path = $0; sub(/^diff --git "?a\/.* "?b\//, "", path); sub(/"$/, "", path); next }
header && /^\+\+\+ / { path = substr($0, 5); sub(/^"/, "", path); sub(/"$/, "", path); sub(/^b\//, "", path); next }
header && (/^Binary files / || /^GIT binary patch/) { print "note: " path ": a binary file, not scanned" > notes; next }
/^@@ / { header = 0; n = $0; sub(/^@@ -[0-9,]* \+/, "", n); sub(/[^0-9].*/, "", n); n += 0; next }
header { next }
/^\+/ { emit(path, n, substr($0, 2)); n++; next }
/^ / { n++ }
'

if [ "$diff" -eq 1 ]; then
  if [ -n "$range" ]; then
    git log -p -m -U0 --no-color --no-renames --no-ext-diff --no-textconv --text --format= "$range" -- > "$work/log" || die "git log"
    set -- "$work/log"
  fi
  for f in "$@"; do
    [ -f "$f" ] || { echo "scan_text: no file $f" >&2; exit 2; }
  done
  cat "$@" > "$work/in" || die cat
  awk -v mode=diff -v notes="$work/notes" "$ROWS" "$work/in" > "$work/rows" || die awk
else
  if [ $# -eq 0 ]; then
    cat > "$work/stdin" || die cat
    set -- "$work/stdin"
    where=${where:-stdin}
  fi
  for f in "$@"; do
    [ -f "$f" ] || { echo "scan_text: no file $f" >&2; exit 2; }
    name=${where:-$f}
    tr -d '\000' < "$f" > "$work/nonul" || die tr
    size=$(wc -c < "$f") || die wc
    kept=$(wc -c < "$work/nonul") || die wc
    if [ "$kept" -ne "$size" ]; then
      echo "note: $name: a binary file, not scanned" >> "$work/notes"
      continue
    fi
    awk -v mode=text -v base="$name" -v notes="$work/notes" "$ROWS" "$f" >> "$work/rows" || die awk
  done
fi

# One text per check: the clone line has no URL, a join row only a URL, a
# URL's user and password no address, an agent's frontmatter tier alias no
# model name, and a line outside a configuration file no bare assignment.
cut -f2 "$work/rows" > "$work/labels" || die cut
awk -v dir="$work" '
  BEGIN { FS = "\t"; line = ENVIRON["MODEL_LINE_RE"]; agents = ENVIRON["MODEL_PATH_RE"]; config = ENVIRON["CONFIG_PATH_RE"] }
  {
    text = $0; sub(/^[^\t]*\t[^\t]*\t[^\t]*\t/, "", text)
    u = text; t = text; m = text
    if ($1 == "j") { t = ""; m = "" }
    a = t; gsub(/:\/\/[^\/@[:space:]]*@/, "://", a)
    if ($3 == "Makefile" && text ~ /git -C .* remote add origin /) u = ""
    if ($3 ~ agents && text ~ line) m = ""
    c = ($3 ~ config) ? t : ""
    print u > (dir "/url"); print t > (dir "/text"); print a > (dir "/addr"); print m > (dir "/model"); print c > (dir "/config")
  }' "$work/rows" || die awk

# found KIND FILE PATTERN [GREP-OPTION]: each match as WHERE:LINE: KIND: TEXT.
found() {
  [ -s "$work/$2" ] || return 0
  grep -a -n -o ${4:+"$4"} -E -e "$3" "$work/$2" > "$work/matches"
  [ $? -le 1 ] || die grep
  awk -v kind="$1" -v address="$ADDRESS" '
    NR == FNR { label[NR] = $0; next }
    {
      n = $0; sub(/:.*/, "", n); m = $0; sub(/^[0-9]+:/, "", m)
      if (kind == "url") sub(/[.,;:]+$/, "", m)
      if (kind == "model name") { sub(/^[^A-Za-z0-9]+/, "", m); sub(/[^A-Za-z0-9]+$/, "", m) }
      if (kind == "email" && m == address) next
      print label[n] ": " kind ": " m
    }' "$work/labels" "$work/matches" || die awk
}

# found reads a file and its text, so it runs in this shell, never in a
# pipeline, where a failing step would pass unseen.
: > "$work/raw"
found url url "($URL_RE)[^][:space:]\"'<>()\`[]*" -i >> "$work/raw"
found email addr "$EMAIL_RE" >> "$work/raw"
found "session id" addr "$SESSION_RE" >> "$work/raw"
sed -E -e "s/$KEY_RE/[secret]/g" -e "s/$TOKEN_RE/\\1[secret]/g" -e 's#(://)[^/@[:space:]]*@#\1[hidden]@#g' "$work/raw" > "$work/hits" || die sed
found "model name" model "$MODEL_RE" -i >> "$work/hits"
# Only the label: a log, which CI may print, never repeats a secret.
if [ -s "$work/text" ]; then
  : > "$work/secret"
  grep -a -n -E -e "$KEY_RE|$TOKEN_RE" "$work/text" >> "$work/secret"
  [ $? -le 1 ] || die grep
  grep -a -n -i -E -e "$ASSIGN_RE" "$work/text" >> "$work/secret"
  [ $? -le 1 ] || die grep
  grep -a -n -i -E -e "$BARE_ASSIGN_RE" "$work/config" >> "$work/secret"
  [ $? -le 1 ] || die grep
  cut -d: -f1 "$work/secret" > "$work/numbers" || die cut
  sort -n -u "$work/numbers" > "$work/sorted" || die sort
  awk '
      NR == FNR { label[NR] = $0; next }
      { print label[$0] ": secret: [not shown]" }' "$work/labels" "$work/sorted" >> "$work/hits" || die awk
fi

cat "$work/notes" "$work/hits" || die cat
[ ! -s "$work/hits" ]
