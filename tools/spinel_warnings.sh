#!/bin/sh
# Fails a build on a Spinel warning, a standard error line of the form
# "spinel: FILE:LINE:COL: warning: MESSAGE", or "spinel: warning: MESSAGE"
# for the warnings without a location (an --rbs ivar pin dropped, type
# inference that did not converge), which Spinel prints and still exits 0
# on.
#
# Two kinds of line are scoped, so a layer is held clean while the rest is
# still being typed. A slot --warn-widen reports ("parameter `x` of `f`
# widened to untyped", "the return of `f` widened to untyped") fails the
# build when its chain starts in the widening scope, the files and the
# directories (with a trailing slash) that RBS_WIDEN_SCOPE lists: it starts
# where the value that widened it was born, the file of the last note of the
# chain that has a location, wherever the slot itself is; the notes, the
# chain back to that value, print with it. A slot that starts outside the
# scope is counted and printed as outside, though it is located inside. The
# slots Spinel makes itself, and the ones of a signature that says untyped,
# have no place a layer can type: they are named by the rule of classify,
# counted apart, and never fail a build. A --strict-rbs error
# ("spinel: FILE:LINE: --strict-rbs: ...") fails the build when it is
# located in RBS_STRICT_SCOPE, and so does one with no place. One outside
# its scope is counted and printed, never failed; an empty scope fails
# nothing. The scopes are variables of the Makefile.
#
# Spinel refuses the whole compile, and writes nothing, when --strict-rbs
# finds an error anywhere. When the command of run, or the compile of the
# wrapper, carries --strict-rbs, fails, and every error it printed is
# outside the scope, the compile is made again without that flag, so an
# error of a layer not yet typed does not stop a build; one inside the
# scope fails it with no second compile.
#
# check LABEL FILE...: print every failing line of the files once (a
# missing file has none), then "LABEL: Spinel printed N warning(s)", and
# exit 1 when there was one; print how many slots and errors are outside
# the scopes when there are some; exit 0 otherwise. diagnose and
# diagnose-one run it on the log of lines they collected.
#
# run LABEL LOG WHAT -- COMMAND...: run the command, which is a compile
# (dev-build, test-build, bench-budget, build, test-one, bench, types,
# gen-config), streaming its standard error to ours, the timing lines and
# the slots of --warn-widen apart (a runner has thousands), while LOG keeps
# all of it, and passing its standard output on. Fail with "LABEL: WHAT"
# when the command fails, and with the failing slots and the summary line
# when its standard error holds a failing line; exit 0 otherwise.
#
# Any other arguments: the compiler spinel-doctor runs when SPINEL names
# this file. Runs spinel with the arguments, copies its standard error
# back, appends its warning and error lines and the notes after them to
# SPINEL_WARNINGS_LOG, and exits with spinel's status, so make diagnose sees
# what spinel-doctor's --quiet output leaves out. A root whose compile
# --strict-rbs refused is not asked for it again by the later legs of the
# same log.
set -u

PATTERN='^spinel: (.*: )?warning: '
STRICT='^spinel: ([^ ]+: )?--strict-rbs: '
# what the wrapper logs: a warning, an error, and a note of a chain
LOGGED='^spinel: (.*: )?(warning|note): |^spinel: ([^ ]+: )?--strict-rbs: '

# classify FILE...: read the lines of the files and print the lines that
# fail a build, each once (a missing file has none), with the notes of a
# slot that fails, then a last line "@counts W S F M D": the slots that
# start outside the widening scope, the --strict-rbs errors outside the
# strict scope, the errors that fail, the slots Spinel makes itself, and the
# slots of a signature that says untyped.
#
# A slot is counted where its chain starts: the file of the last note of
# its chain that has a location, the hop where the value was born, or the
# file of the slot itself when it has no note at all. A slot with no place
# is left out of the scope by the rule that names it: the splat parameters
# Spinel adds (__condr, __condk), a chain of notes with no location that
# says it is by construction, never bound, or a synthesized node, a chain
# that ends at a value Spinel gives no typed form (an array of objects), all
# of them Spinel's own, and a chain that only says "untraced", which is what
# Spinel says of an untyped a signature declares (lint holds those, each
# with its reason). A chain with one note, located, that passes a local on
# untraced counts as declared when the local is a parameter of the method
# the note is located in and the signature of that method in the source
# says untyped for it with a reason (a value of any JSON type, a parsed
# manifest): the guard reads the signature, so a parameter with no reasoned
# untyped still fails where its chain starts.
# The same slot printed with another chain is another slot.
classify() {
  cat_all "$@" | LC_ALL=C awk -v widen="${RBS_WIDEN_SCOPE:-}" -v strict="${RBS_STRICT_SCOPE:-}" '
    BEGIN { nw = split(widen, W, " "); ns = split(strict, S, " ") }
    function inscope(p, list, n,    i, s) {
      sub(/^\.\//, "", p)
      for (i = 1; i <= n; i++) {
        s = list[i]
        sub(/^\.\//, "", s)
        if (p == s) return 1
        if (s ~ /\/$/ && index(p, s) == 1) return 1
      }
      return 0
    }
    # the file of a located line: "spinel: FILE:LINE:COL: ..."
    function placed(line,    p) {
      p = substr(line, 9)
      sub(/:[0-9]+:[0-9]+: .*$/, "", p)
      return p
    }
    # the text of TEXT with its blanks at the ends cut
    function trim(t) {
      sub(/^[ \t]+/, "", t)
      sub(/[ \t]+$/, "", t)
      return t
    }
    # the lines of FILE, read once; the count
    function load(file,    ln, n) {
      if (file in nlines) return nlines[file]
      n = 0
      while ((getline ln < file) > 0) src[file, ++n] = ln
      close(file)
      nlines[file] = n
      return n
    }
    # the pieces of TEXT cut at its commas at depth 1 (a comma inside
    # brackets, parens, braces, or quotes does not cut), in OUT; the count
    function parts(text, out,    c, ch, depth, cnt, cur, qt) {
      cnt = 0
      cur = ""
      depth = 0
      qt = ""
      split("", out)
      for (c = 1; c <= length(text); c++) {
        ch = substr(text, c, 1)
        if (qt != "") {
          if (ch == "\\") { cur = cur ch substr(text, ++c, 1); continue }
          if (ch == qt) qt = ""
        } else if (ch == "\"" || ch == "\047") qt = ch
        else if (ch == "(" || ch == "[" || ch == "{") depth++
        else if (ch == ")" || ch == "]" || ch == "}") { if (depth == 0) break; depth-- }
        else if (ch == "," && depth == 0) { out[++cnt] = cur; cur = ""; continue }
        cur = cur ch
      }
      out[++cnt] = cur
      return cnt
    }
    # a note that passes a local on untraced (or as the transient of that),
    # where the local is a parameter of the method the note is located in and
    # the signature of that method says untyped for it with a reason after
    # the signature, the reason lint holds
    function reasoned(note,    rest, at, tail, q, name, desc, loc, P, file, line, n, i, d, p1, p2, c, text, Q, nq, k, pos, tok, j, s, typ, reason, o, T, cnt, t) {
      rest = substr(note, 9)
      at = index(rest, ": note: passed `")
      if (at == 0) return 0
      loc = substr(rest, 1, at - 1)
      tail = substr(rest, at + 16)
      q = index(tail, "`")
      if (q == 0) return 0
      name = substr(tail, 1, q - 1)
      desc = substr(tail, q + 1)
      if (desc !~ /^ is untyped -- untraced from here/ && desc !~ /^ is [^;]+; on round [0-9]+ of inference it was still untyped and the slot kept that \(a transient\)$/) return 0
      if (split(loc, P, ":") != 3) return 0
      file = P[1]
      line = P[2] + 0
      n = load(file)
      if (line < 1 || line > n) return 0
      for (i = line; i >= 1; i--) if (src[file, i] ~ /^[ \t]*def[ \t]/) break
      if (i < 1) return 0
      d = src[file, i]
      p1 = index(d, "(")
      if (p1 == 0) return 0
      p2 = 0
      for (c = length(d); c > p1; c--) if (substr(d, c, 1) == ")") { p2 = c; break }
      if (p2 == 0) return 0
      nq = parts(substr(d, p1 + 1, p2 - p1 - 1), Q)
      pos = 0
      for (k = 1; k <= nq; k++) {
        tok = trim(Q[k])
        sub(/^[*&]+/, "", tok)
        sub(/[ \t]*=.*$/, "", tok)
        sub(/:$/, "", tok)
        if (tok == name) { pos = k; break }
      }
      if (pos == 0) return 0
      j = i - 1
      while (j >= 1 && src[file, j] ~ /^[ \t]*#/ && src[file, j] !~ /^[ \t]*#:/) j--
      if (j < 1 || src[file, j] !~ /^[ \t]*#:/) return 0
      s = src[file, j]
      sub(/^[ \t]*#:[ \t]*/, "", s)
      at = index(s, "#")
      if (at == 0) return 0
      reason = substr(s, at + 1)
      gsub(/[ \t]/, "", reason)
      if (reason == "") return 0
      typ = substr(s, 1, at - 1)
      o = index(typ, "(")
      if (o == 0) return 0
      cnt = parts(substr(typ, o + 1), T)
      if (pos > cnt) return 0
      t = trim(T[pos])
      sub(/^\?/, "", t)
      sub(/^[a-z_][A-Za-z0-9_]*:[ \t]*/, "", t)
      return t == "untyped"
    }
    # the slot read so far is complete: settle it
    function flush(    made, declared, key, i) {
      if (!open) return
      open = 0
      key = head
      for (i = 1; i <= nn; i++) key = key "\n" nt[i]
      if (key in seen) return
      seen[key] = 1
      made = 0
      declared = 0
      if (head ~ /parameter `__cond[rk]`/) made = 1
      for (i = 1; i <= nn; i++) if (nt[i] ~ /has no typed form/) made = 1
      if (!made && nn > 0 && nlocated == 0) {
        for (i = 1; i <= nn; i++) if (nt[i] ~ /by construction|never bound|synthesized node/) made = 1
        if (!made) {
          declared = 1
          for (i = 1; i <= nn; i++) if (nt[i] !~ /untraced: no record of what widened it/) declared = 0
        }
      } else if (!made && nn == 1 && nlocated == 1 && reasoned(nt[1])) {
        declared = 1
      }
      if (made) { mout++; return }
      if (declared) { dout++; return }
      if (!inscope(origin, W, nw)) { wout++; return }
      print head
      for (i = 1; i <= nn; i++) print nt[i]
    }
    /^spinel: ([^ ]+: )?--strict-rbs: / {
      flush()
      if ($0 in seen) next
      seen[$0] = 1
      rest = substr($0, 9)
      if (rest !~ /^--strict-rbs: /) {
        loc = rest
        sub(/: --strict-rbs: .*$/, "", loc)
        sub(/:[0-9]+$/, "", loc)
        if (!inscope(loc, S, ns)) { sout++; next }
      }
      sfail++
      print
      next
    }
    /^spinel: (.*: )?warning: / {
      flush()
      if ($0 ~ /^spinel: [^ :]+:[0-9]+:[0-9]+: warning: .*widened to untyped/) {
        open = 1
        head = $0
        origin = placed($0)
        nn = 0
        nlocated = 0
        next
      }
      if ($0 in seen) next
      seen[$0] = 1
      print
      next
    }
    /^spinel: ([^ :]+:[0-9]+:[0-9]+: )?note: / {
      if (open) {
        nt[++nn] = $0
        if ($0 ~ /^spinel: [^ :]+:[0-9]+:[0-9]+: note: /) { origin = placed($0); nlocated++ }
      }
      next
    }
    { flush() }
    END { flush(); printf "@counts %d %d %d %d %d\n", wout, sout, sfail, mout, dout }'
}

# The files named, one after the other; one that cannot be read adds none.
cat_all() {
  for f in "$@"; do cat "$f" 2> /dev/null; done
}

# field REPORT N: the Nth number of the counts line of a classify report.
field() {
  printf '%s\n' "$1" | sed -n 's/^@counts //p' | cut -d' ' -f"$2"
}

# The line that says how many warnings a build printed.
summary() {
  echo "$1: Spinel printed $2 warning(s) that fail a build (docs/spinel-notes.md)" >&2
}

# say LABEL REPORT STREAMED: print what the report holds, the failing lines
# and their summary, and the count of what is outside the scopes; returns 1
# when something failed. With STREAMED yes, the lines of the compile were
# streamed as it ran, but the slots of --warn-widen, which are printed only
# here, with their notes.
say() {
  lines=$(printf '%s\n' "$2" | grep -v '^@counts ' | grep -v '^$')
  if [ -n "$lines" ]; then
    count=$(printf '%s\n' "$lines" | grep -c -E "$PATTERN|$STRICT")
    shown=$lines
    if [ "$3" = yes ]; then
      shown=$(printf '%s\n' "$lines" | awk '
        /^spinel: [^ :]+:[0-9]+:[0-9]+: warning: .*widened to untyped/ { on = 1; print; next }
        /^spinel: ([^ :]+:[0-9]+:[0-9]+: )?note: / { if (on) print; next }
        { on = 0 }')
    fi
    [ -n "$shown" ] && printf '%s\n' "$shown" >&2
    summary "$1" "$count"
  fi
  w=$(field "$2" 1)
  s=$(field "$2" 2)
  if [ "$((${w:-0} + ${s:-0}))" -gt 0 ]; then
    echo "$1: ${w:-0} widened slot(s) and ${s:-0} --strict-rbs error(s) outside the scope: counted, not failed" >&2
  fi
  m=$(field "$2" 4)
  d=$(field "$2" 5)
  if [ "$((${m:-0} + ${d:-0}))" -gt 0 ]; then
    echo "$1: ${m:-0} widened slot(s) made by Spinel and ${d:-0} declared untyped: counted apart, not failed" >&2
  fi
  [ -z "$lines" ]
}

# What of a compile's standard error we show while it runs.
stream() {
  grep -v '^spinel-timing' | awk '
    /^spinel: [^ :]+:[0-9]+:[0-9]+: warning: .*widened to untyped/ { skip = 1; next }
    /^spinel: ([^ :]+:[0-9]+:[0-9]+: )?note: / { if (skip) next }
    { skip = 0; print }'
}

# has_strict ARG...: whether --strict-rbs is one of the arguments.
has_strict() {
  for a in "$@"; do
    [ "$a" = --strict-rbs ] && return 0
  done
  return 1
}

# refused REPORT: whether the compile was refused for --strict-rbs errors,
# all of them outside the scope.
refused() {
  [ "$(field "$1" 3)" = 0 ] && [ "$(field "$1" 2)" -gt 0 ]
}

# attempt LOG COMMAND...: run the command as run does, set status.
attempt() {
  alog=$1
  shift
  # The command's standard error goes down a pipe to tee, which keeps the
  # log, and to the filter, which drops what we do not show. Its status
  # comes out on descriptor 4, the one the substitution reads, and its
  # standard output goes on through descriptor 3.
  exec 3>&1
  status=$({ { "$@" 2>&1 1>&3 3>&- 4>&-; echo "$?" >&4; } | tee "$alog" | stream >&2; } 4>&1)
  exec 3>&-
}

# attempt_plain LOG COMMAND...: attempt, without the command's --strict-rbs.
attempt_plain() {
  alog=$1
  shift
  n=$#
  while [ "$n" -gt 0 ]; do
    a=$1
    shift
    n=$((n - 1))
    [ "$a" = --strict-rbs ] || set -- "$@" "$a"
  done
  attempt "$alog" "$@"
}

if [ "${1:-}" = check ]; then
  if [ $# -lt 3 ]; then
    echo "usage: sh tools/spinel_warnings.sh check LABEL FILE..." >&2
    exit 2
  fi
  label=$2
  shift 2
  # each once: spinel-doctor compiles a root more than once
  report=$(classify "$@")
  say "$label" "$report" no
  exit $?
fi

if [ "${1:-}" = run ]; then
  if [ $# -lt 6 ] || [ "$5" != -- ]; then
    echo "usage: sh tools/spinel_warnings.sh run LABEL LOG WHAT -- COMMAND..." >&2
    exit 2
  fi
  label=$2
  log=$3
  what=$4
  shift 5
  mkdir -p "$(dirname "$log")"
  attempt "$log" "$@"
  report=
  if [ "$status" != 0 ] && has_strict "$@"; then
    report=$(classify "$log")
    if refused "$report"; then
      echo "$label: --strict-rbs refused the compile: $(field "$report" 2) error(s) outside the scope, compiling again without it" >&2
      # the errors of the first compile go on at the end of the log, which
      # then holds the report of the second
      grep -v '^spinel-timing' "$log" > "$log.refused"
      attempt_plain "$log" "$@"
      cat "$log.refused" >> "$log"
      rm -f "$log.refused"
    fi
  fi
  if [ "$status" != 0 ]; then
    # an error inside the scope is the failure, which the summary names
    if [ -n "$report" ] && [ "$(field "$report" 3)" != 0 ]; then
      say "$label" "$report" yes
      exit 1
    fi
    echo "$label: $what" >&2
    exit 1
  fi
  report=$(classify "$log")
  say "$label" "$report" yes
  exit $?
fi

if [ -z "${SPINEL_WARNINGS_LOG:-}" ]; then
  echo "spinel_warnings: SPINEL_WARNINGS_LOG names no log for the warnings of spinel $*" >&2
  exit 2
fi
err=$(mktemp "${TMPDIR:-/tmp}/carat-spinel.XXXXXX") || exit 2
# The file goes on every exit; INT and TERM exit, through the EXIT trap,
# since a signal trap that only removed it would let the script run on.
trap 'rm -f "$err"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# the root of the compile: its first argument that names a Ruby file
root=
for a in "$@"; do
  case $a in *.rb) root=$a; break ;; esac
done
marker="spinel-guard: strict-rbs refused for $root"

# plain_spinel ARG...: spinel without the --strict-rbs among the arguments.
plain_spinel() {
  n=$#
  while [ "$n" -gt 0 ]; do
    a=$1
    shift
    n=$((n - 1))
    [ "$a" = --strict-rbs ] || set -- "$@" "$a"
  done
  spinel "$@" 2> "$err"
  status=$?
}

if has_strict "$@" && grep -q -x -F "$marker" "$SPINEL_WARNINGS_LOG" 2> /dev/null; then
  plain_spinel "$@"
else
  spinel "$@" 2> "$err"
  status=$?
  if [ "$status" -ne 0 ] && has_strict "$@" && refused "$(classify "$err")"; then
    cat "$err" >&2
    grep -E "$LOGGED" "$err" >> "$SPINEL_WARNINGS_LOG"
    echo "$marker" >> "$SPINEL_WARNINGS_LOG"
    plain_spinel "$@"
  fi
fi
cat "$err" >&2
grep -E "$LOGGED" "$err" >> "$SPINEL_WARNINGS_LOG"
exit $status
