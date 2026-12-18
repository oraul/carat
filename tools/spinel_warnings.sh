#!/bin/sh
# Fails a build on a Spinel warning, a standard error line of the form
# "spinel: FILE:LINE:COL: warning: MESSAGE", or "spinel: warning: MESSAGE"
# for the warnings without a location (an --rbs ivar pin dropped, type
# inference that did not converge), which Spinel prints and still exits 0
# on.
#
# There is no scope: every slot --warn-widen reports ("parameter `x` of `f`
# widened to untyped", "the return of `f` widened to untyped") fails the
# build, wherever it is located and wherever its chain starts, and so does
# every --strict-rbs error ("spinel: FILE:LINE: --strict-rbs: ..."), located
# or not. The slots no signature in carat can name are named by the rule of
# classify, counted apart, and never fail a build: the ones Spinel makes
# itself, the ones of a signature that says untyped (lint holds those, each
# with its reason), and the ones born in a file bundled with the toolchain
# (a path under lib/spinel/, where the value that widened them was born: the
# builtins and the packages of the installed Spinel). A chain that starts in
# carat's code fails even when the slot is located in a bundled file.
#
# Spinel refuses the whole compile, and writes nothing, when --strict-rbs
# finds an error anywhere, so a refused compile is a failed build, named by
# its errors, and is never compiled again.
#
# RBS_WIDEN_SCOPE is read in one mode only, check --count-scope, which the
# tools tests and the measuring groups of the layer scripts use to count
# what starts in a layer: it narrows that check to the files and the
# directories (with a trailing slash) the variable lists, and a slot that
# starts elsewhere is counted and not failed. check without the flag, and
# run, never read it, whatever the environment holds (set, empty or not),
# so a script run by hand with the variable set is still the whole program.
# No make target sets it, and the Makefile refuses it.
#
# check [--count-scope] LABEL FILE...: print every failing line of the
# files once (a missing file has none), then
# "LABEL: Spinel printed N warning(s)", and exit 1 when there was one;
# print how many slots are outside the narrowed scope when --count-scope
# narrowed it; exit 0 otherwise. diagnose and diagnose-one run it on the
# log of lines they collected.
#
# run LABEL LOG WHAT -- COMMAND...: run the command, which is a compile
# (dev-build, test-build, bench-budget, build, test-one, bench, types,
# gen-config), streaming its standard error to ours, the timing lines and
# the slots of --warn-widen apart (a runner has thousands), while LOG keeps
# all of it, and passing its standard output on. Fail with "LABEL: WHAT"
# when the command fails, and with the failing slots and the summary line
# when its standard error holds a failing line; exit 0 otherwise.
#
# classes [--top N] LABEL FILE...: print the counted-apart slots of the
# files by cause, none failed and the exit 0: "LABEL: N slot(s) counted
# apart in K classes", a line "class NAME SIDE COUNT" for each of the
# classes below in that order, for each class with a slot its N files and
# N methods with most slots ("top NAME file COUNT FILE", "top NAME method
# COUNT FILE#METHOD"; N is 5 with no --top, 0 prints all of them), and
# the guard's own line "LABEL: M widened slot(s) made by Spinel and D
# declared untyped: counted apart, not failed", so the classes sum to
# M + D. The classes, by side:
#   spinel     splat (a parameter __condr or __condk), construction (a chain
#              that says by construction), no-form (a value with no typed
#              form)
#   declared   declared (the signature says untyped, with a reason)
#   toolchain  toolchain (a chain born under lib/spinel/)
#   carat      untraced-whole, untraced-pins, untraced-skip (untraced at a
#              method whose signature is whole, parameter pins only, or
#              # @rbs skip), untraced-other (untraced where the slot is no
#              def), never-bound, synth-return (the return of a synthesized
#              node), skip-return (that, of a # @rbs skip method),
#              abstract-return (that, of a method that only raises
#              NotImplementedError, its return in prose), representation
#              (typed Array[untyped] or Hash[String, untyped])
# The guard never reads a class: they come from the same classify, which
# prints a "@slot" line for each of them only when WANT_SLOTS is yes.
#
# The ratchet. tools/escape_budget.txt holds, for each root a check stage
# compiles through run (bin/carat.rb, the test runner, and its four shards),
# the count of each of the nine classes of carat's own code that classes
# names (the untraced ones, never-bound, the returns, representation), as
# rows "ROOT CLASS COUNT", only ever lowered. The root of a
# compile is the first .rb file of its command; run fails a compile of a
# root with rows when a class has more slots than its row, with a line
# "LABEL: ROOT: the class CLASS has N slot(s), over the M held in
# tools/escape_budget.txt" and a line "  FILE:LINE KIND METHOD" for each of
# the slots of that class, and says to lower the row when a class has fewer.
# The classes of Spinel's own and of the toolchain are never held, and a
# root with no row is not ratcheted. check never reads the rows.
# ESCAPE_BUDGET names another file of rows and is read only when
# CARAT_TOOLS_TEST is set too, as the tools test scripts that run the guard
# over a stub toolchain do, and make refuses it with no marker, so nothing
# else turns the ratchet off.
#
# Any other arguments: the compiler spinel-doctor runs when SPINEL names
# this file. Runs spinel with the arguments, copies its standard error
# back, appends its warning and error lines and the notes after them to
# SPINEL_WARNINGS_LOG, and exits with spinel's status, so make diagnose sees
# what spinel-doctor's --quiet output leaves out.
set -u

PATTERN='^spinel: (.*: )?warning: '
STRICT='^spinel: ([^ ]+: )?--strict-rbs: '
# what the wrapper logs: a warning, an error, and a note of a chain
LOGGED='^spinel: (.*: )?(warning|note): |^spinel: ([^ ]+: )?--strict-rbs: '

# classify FILE...: read the lines of the files and print the lines that
# fail a build, each once (a missing file has none), with the notes of a
# slot that fails, then a last line "@counts W F M D": the slots that start
# outside the scope a caller narrowed check to (0 with none), the
# --strict-rbs errors, the slots Spinel makes itself or that were born in a
# bundled file, and the slots of a signature that says untyped.
#
# A slot is counted where its chain starts: the file of the last note of
# its chain that has a location, the hop where the value was born, or the
# file of the slot itself when it has no note at all. A slot with no place
# is counted apart by the rule that names it: the splat parameters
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
  root=$(cd "$(dirname "$0")/.." 2> /dev/null && pwd)
  rootp=$(cd "$(dirname "$0")/.." 2> /dev/null && pwd -P)
  # the scope of the environment counts only in the counting mode
  scope=
  narrowed=
  if [ "${COUNT_SCOPE:-}" = yes ]; then
    scope=${RBS_WIDEN_SCOPE:-}
    narrowed=${RBS_WIDEN_SCOPE+set}
  fi
  cat_all "$@" | LC_ALL=C awk -v widen="$scope" -v narrow="$narrowed" -v root="$root" -v rootp="$rootp" -v want="${WANT_SLOTS:-}" '
    BEGIN { nw = split(widen, W, " ") }
    # a path in a file bundled with the toolchain: absolute, holding
    # lib/spinel/ outside the repository root or under its tmp/ (the
    # toolchain prefix the Makefile names); a relative path, or one in the
    # repository outside tmp/, is carat'"'"'s own code
    function bundled(p,    r, i, rs) {
      if (p !~ /^\//) return 0
      rs[1] = root
      rs[2] = rootp
      for (i = 1; i <= 2; i++) {
        r = rs[i]
        if (r == "" || r == "/") continue
        if (index(p, r "/") == 1) {
          p = substr(p, length(r) + 2)
          if (p !~ /^tmp\//) return 0
          break
        }
      }
      return p ~ /(^|\/)lib\/spinel\//
    }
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
    # where the local is a parameter of the method the note is located in
    # and the signature of that method says untyped for it with a reason
    # after the signature, the reason lint holds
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
    # the def line the slot of FILE:LINE is located at, 0 for a line that
    # holds no def (an attribute, a block, a file that is not there)
    function defat(file, line,    n) {
      n = load(file)
      if (line < 1 || line > n) return 0
      return (src[file, line] ~ /^[ \t]*def[ \t]/) ? line : 0
    }
    # the form of the signature above the def at D of FILE: skip (a # @rbs
    # skip), whole (a #: line), pins (# @rbs NAME: lines only), none
    function shapeof(file, d,    j, shape) {
      shape = "none"
      for (j = d - 1; j >= 1 && src[file, j] ~ /^[ \t]*#/; j--) {
        if (src[file, j] ~ /^[ \t]*# @rbs skip([ \t]|$)/) return "skip"
        if (src[file, j] ~ /^[ \t]*#:/) shape = "whole"
        else if (shape == "none" && src[file, j] ~ /^[ \t]*# @rbs [a-z_][A-Za-z0-9_]*:/) shape = "pins"
      }
      return shape
    }
    # whether the body of the def at D of FILE only raises
    # NotImplementedError
    function abstractat(file, d,    j, n) {
      n = nlines[file]
      for (j = d + 1; j <= n; j++) {
        if (src[file, j] ~ /^[ \t]*(#.*)?$/) continue
        return src[file, j] ~ /^[ \t]*raise NotImplementedError/
      }
      return 0
    }
    # whether the signature of the def at D of FILE says untyped with a
    # reason for the parameter NAME, or for the return when NAME is empty:
    # a #: signature with a reason after it, or a # @rbs NAME: pin that
    # holds untyped and a reason
    function declaredslot(file, d, name,    j, s, at, reason, typ, a, o, cnt, T, dd, p1, p2, c, nq, Q, k, pos, tok, t) {
      for (j = d - 1; j >= 1 && src[file, j] ~ /^[ \t]*#/; j--) {
        s = src[file, j]
        if (name != "" && s ~ ("^[ \t]*# @rbs " name ":")) {
          sub(/^[^:]*:[ \t]*/, "", s)
          at = index(s, "#")
          if (at == 0) return 0
          reason = substr(s, at + 1)
          gsub(/[ \t]/, "", reason)
          return reason != "" && substr(s, 1, at - 1) ~ /untyped/
        }
        if (s !~ /^[ \t]*#:/) continue
        sub(/^[ \t]*#:[ \t]*/, "", s)
        at = index(s, "#")
        if (at == 0) return 0
        reason = substr(s, at + 1)
        gsub(/[ \t]/, "", reason)
        if (reason == "") return 0
        typ = substr(s, 1, at - 1)
        if (name == "") {
          a = index(typ, "->")
          return a > 0 && trim(substr(typ, a + 2)) == "untyped"
        }
        dd = src[file, d]
        p1 = index(dd, "(")
        if (p1 == 0) return 0
        p2 = 0
        for (c = length(dd); c > p1; c--) if (substr(dd, c, 1) == ")") { p2 = c; break }
        if (p2 == 0) return 0
        nq = parts(substr(dd, p1 + 1, p2 - p1 - 1), Q)
        pos = 0
        for (k = 1; k <= nq; k++) {
          tok = trim(Q[k])
          sub(/^[*&]+/, "", tok)
          sub(/[ \t]*=.*$/, "", tok)
          sub(/:$/, "", tok)
          if (tok == name) { pos = k; break }
        }
        if (pos == 0) return 0
        o = index(typ, "(")
        if (o == 0) return 0
        cnt = parts(substr(typ, o + 1), T)
        if (pos > cnt) return 0
        t = trim(T[pos])
        sub(/^\?/, "", t)
        sub(/^[a-z_][A-Za-z0-9_]*:[ \t]*/, "", t)
        return t == "untyped"
      }
      return 0
    }
    # the class of a slot counted apart (docs: rbs-escapes design): the
    # slot is the head and the notes read so far
    function slotclass(    i, untraced, never, synth, repr, d, shape) {
      if (head ~ /parameter `__cond[rk]`/) return "splat"
      if (bundled(origin)) return "toolchain"
      for (i = 1; i <= nn; i++) if (nt[i] ~ /has no typed form/) return "no-form"
      if (nlocated == 0) for (i = 1; i <= nn; i++) if (nt[i] ~ /by construction/) return "construction"
      if (nn == 1 && nlocated == 1 && reasoned(nt[1])) return "declared"
      d = defat(hfile, hline)
      if (d > 0 && declaredslot(hfile, d, hname)) return "declared"
      untraced = 0
      never = 0
      synth = 0
      repr = 0
      for (i = 1; i <= nn; i++) {
        if (nt[i] ~ /untraced: no record of what widened it/) untraced = 1
        if (nt[i] ~ /never bound/) never = 1
        if (nt[i] ~ /synthesized node/) synth = 1
        if (nt[i] ~ / is (Array\[untyped\]|Hash\[String, untyped\]) /) repr = 1
      }
      shape = d > 0 ? shapeof(hfile, d) : "none"
      if (never) return "never-bound"
      if (synth && repr) return "representation"
      if (hkind == "return" && d > 0 && shape != "whole" && abstractat(hfile, d)) return "abstract-return"
      if (synth) return shape == "skip" ? "skip-return" : "synth-return"
      if (untraced) {
        if (shape == "skip") return "untraced-skip"
        if (shape == "pins") return "untraced-pins"
        if (shape == "whole") return "untraced-whole"
        return "untraced-other"
      }
      return "other"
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
      if (bundled(origin)) made = 1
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
      if (made) { mout++; if (want == "yes") printf "@slot %s %s %d %s %s\n", slotclass(), hfile, hline, hkind, hmeth; return }
      if (declared) { dout++; if (want == "yes") printf "@slot %s %s %d %s %s\n", slotclass(), hfile, hline, hkind, hmeth; return }
      if (narrow != "" && !inscope(origin, W, nw)) { wout++; return }
      print head
      for (i = 1; i <= nn; i++) print nt[i]
    }
    /^spinel: ([^ ]+: )?--strict-rbs: / {
      flush()
      if ($0 in seen) next
      seen[$0] = 1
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
        hfile = origin
        hline = head
        sub(/^spinel: [^ :]+:/, "", hline)
        sub(/:.*$/, "", hline)
        hline += 0
        nb = split(head, B, "`")
        hkind = (head ~ /: warning: parameter /) ? "param" : "return"
        hname = (hkind == "param") ? B[2] : ""
        hmeth = (hkind == "param") ? B[4] : B[2]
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
    END { flush(); printf "@counts %d %d %d %d\n", wout, sfail, mout, dout }'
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
# and their summary, and the count of what a narrowed scope leaves out;
# returns 1 when something failed. With STREAMED yes, the lines of the
# compile were streamed as it ran, but the slots of --warn-widen, which are
# printed only here, with their notes.
say() {
  lines=$(printf '%s\n' "$2" | grep -v '^@counts \|^@slot ' | grep -v '^$')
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
  if [ "${w:-0}" -gt 0 ]; then
    echo "$1: $w widened slot(s) outside the scope a caller narrowed check to: counted, not failed" >&2
  fi
  m=$(field "$2" 3)
  d=$(field "$2" 4)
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

# classes_table LABEL TOP REPORT: the table of a classify report that
# carries the slots counted apart (WANT_SLOTS=yes): each class of the fixed
# list with its side and count, the TOP files and the TOP methods of each
# class with a slot (0 prints them all), and the guard's own line last.
classes_table() {
  printf '%s\n' "$3" | LC_ALL=C awk -v label="$1" -v top="$2" '
    BEGIN {
      n = split("splat construction no-form declared toolchain untraced-whole untraced-pins untraced-skip untraced-other never-bound synth-return skip-return abstract-return representation", C, " ")
      split("spinel spinel spinel declared toolchain carat carat carat carat carat carat carat carat carat", S, " ")
      for (i = 1; i <= n; i++) side[C[i]] = S[i]
    }
    # the keys of one class and kind in order of count, largest first,
    # then name
    function listed(cls, kind,    k, m, i, j, t, order, cnt) {
      m = 0
      for (k in per) {
        split(k, K, SUBSEP)
        if (K[1] == cls && K[2] == kind) { order[++m] = K[3]; cnt[K[3]] = per[k] }
      }
      for (i = 2; i <= m; i++) {
        t = order[i]
        for (j = i - 1; j >= 1 && (cnt[order[j]] < cnt[t] || (cnt[order[j]] == cnt[t] && order[j] > t)); j--) order[j + 1] = order[j]
        order[j + 1] = t
      }
      if (top > 0 && m > top) m = top
      for (i = 1; i <= m; i++) printf "top %s %s %d %s\n", cls, kind, cnt[order[i]], order[i]
    }
    /^@slot / {
      total++
      count[$2]++
      per[$2, "file", $3]++
      per[$2, "method", $3 "#" $6]++
      next
    }
    /^@counts / { made = $4; declared = $5 }
    END {
      printf "%s: %d slot(s) counted apart in %d classes\n", label, total, n
      for (i = 1; i <= n; i++) printf "class %s %s %d\n", C[i], side[C[i]], count[C[i]]
      for (i = 1; i <= n; i++) if (count[C[i]] > 0) { listed(C[i], "file"); listed(C[i], "method") }
      printf "%s: %d widened slot(s) made by Spinel and %d declared untyped: counted apart, not failed\n", label, made, declared
    }'
}

# compile_root COMMAND...: the root of a compile, the first argument of the
# command after its program that is a .rb file and no flag; empty with none.
compile_root() {
  shift
  for a in "$@"; do
    case $a in
      -*) ;;
      *.rb) echo "$a"; return 0 ;;
    esac
  done
}

# budget_file: the file of the held counts, tools/escape_budget.txt beside
# this script, or the file ESCAPE_BUDGET names when CARAT_TOOLS_TEST is set,
# which only the tools tests do (a stub toolchain's slots are no measure of
# the editor's): no target of the Makefile and no workflow sets either, and
# the Makefile refuses ESCAPE_BUDGET with no marker.
budget_file() {
  if [ -n "${CARAT_TOOLS_TEST:-}" ]; then
    echo "${ESCAPE_BUDGET:-$(dirname "$0")/escape_budget.txt}"
  else
    echo "$(dirname "$0")/escape_budget.txt"
  fi
}

# held_root ROOT: whether tools/escape_budget.txt holds a row of the root.
held_root() {
  [ -n "$1" ] && [ -f "$(budget_file)" ] && grep -q "^$1 " "$(budget_file)"
}

# ratchet LABEL ROOT REPORT: compare the slots of each class of carat's own
# code in a classify report that carries them (WANT_SLOTS=yes) with the row
# of the root in tools/escape_budget.txt; print what is over or under, and
# return 1 when a class is over.
ratchet() {
  printf '%s\n' "$3" | LC_ALL=C awk -v label="$1" -v root="$2" -v budget="$(budget_file)" '
    BEGIN {
      n = split("untraced-whole untraced-pins untraced-skip untraced-other never-bound synth-return skip-return abstract-return representation", C, " ")
      while ((getline row < budget) > 0) {
        if (row ~ /^#/) continue
        split(row, F, " ")
        if (F[1] == root) held[F[2]] = F[3] + 0
      }
      close(budget)
    }
    /^@slot / { found[$2]++; slots[$2] = slots[$2] sprintf("  %s:%d %s %s\n", $3, $4, $5, $6) }
    END {
      bad = 0
      for (i = 1; i <= n; i++) {
        c = C[i]
        if (found[c] > held[c]) {
          printf "%s: %s: the class %s has %d slot(s), over the %d held in tools/escape_budget.txt\n", label, root, c, found[c], held[c]
          printf "%s", slots[c]
          bad = 1
        } else if (found[c] < held[c]) {
          printf "%s: %s: the class %s has %d slot(s), under the %d held: lower its row in tools/escape_budget.txt to %d\n", label, root, c, found[c], held[c], found[c]
        }
      }
      exit bad
    }'
}

COUNT_SCOPE=no
if [ "${1:-}" = check ]; then
  shift
  if [ "${1:-}" = --count-scope ]; then
    COUNT_SCOPE=yes
    shift
  fi
  if [ $# -lt 2 ]; then
    echo "usage: sh tools/spinel_warnings.sh check [--count-scope] LABEL FILE..." >&2
    exit 2
  fi
  label=$1
  shift
  # each once: spinel-doctor compiles a root more than once
  report=$(classify "$@")
  say "$label" "$report" no
  exit $?
fi

if [ "${1:-}" = classes ]; then
  shift
  top=5
  if [ "${1:-}" = --top ]; then
    top=${2:-}
    shift 2
  fi
  case $top in '' | *[!0-9]*) top= ;; esac
  if [ -z "$top" ] || [ $# -lt 2 ]; then
    echo "usage: sh tools/spinel_warnings.sh classes [--top N] LABEL FILE..." >&2
    exit 2
  fi
  label=$1
  shift
  WANT_SLOTS=yes
  report=$(classify "$@")
  classes_table "$label" "$top" "$report"
  exit 0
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
  if [ "$status" != 0 ]; then
    # Spinel refuses the whole compile for a --strict-rbs error, anywhere:
    # the errors are the failure, which the summary names
    report=$(classify "$log")
    if [ "$(field "$report" 2)" != 0 ]; then
      say "$label" "$report" yes
      exit 1
    fi
    echo "$label: $what" >&2
    exit 1
  fi
  root=$(compile_root "$@")
  WANT_SLOTS=
  if held_root "$root"; then WANT_SLOTS=yes; fi
  report=$(classify "$log")
  say "$label" "$report" yes
  verdict=$?
  if [ "$WANT_SLOTS" = yes ]; then
    ratchet "$label" "$root" "$report" >&2 || verdict=1
  fi
  exit $verdict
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

spinel "$@" 2> "$err"
status=$?
cat "$err" >&2
grep -E "$LOGGED" "$err" >> "$SPINEL_WARNINGS_LOG"
exit $status
