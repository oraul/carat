#!/bin/sh
# The guard of the contributor profile, which the contributor and planner
# agents run: an allowlist of the commands they need. A PreToolUse hook in
# the frontmatter of each of their files under .claude/agents/ runs the
# copy at origin's main, fetched from origin's address, the one the hook
# line pins (any other is refused), into a new temporary bare repository
# with no global or system configuration, every object hashed on arrival,
# then removed (never read from the project's objects, configuration, or
# local ref origin/main, all of which branch code can write), with the
# profile and the tool call's JSON on stdin, and refuses the call on any
# status but 0; the guard exits 2 with the reason on stderr to refuse and
# 0 to allow.
#
# The hook line pins origin by digest, naming no address: it accepts
# remote.origin.url, .git stripped, only when its git blob id is the one
# it lists, that of the repository's address in its https form, computed
# as printf %s FORM | git hash-object --stdin, and recomputed when the
# repository moves. The ssh and scp forms are refused, since the ssh
# client's own configuration, which no pinned git environment reaches,
# chooses the host they reach.
#
# Usage: sh tools/agent_guard.sh contributor < HOOK-JSON
#
# A Bash command is read as the shell reads it: words with their quotes
# and escapes removed, operators (; && || | &), redirections (none from
# /dev/tcp or /dev/udp), and comments, which end at the line break with no
# continuation. Refused outright, since the guard cannot know what they run:
# $ in any form (variables, substitutions, ANSI-C quoting), backquotes,
# parentheses, here-documents, unquoted * ? [ ] { }, a ~ leading a word or
# right after = or : in a word that starts NAME=, a command named by a
# path, and an assignment before a command other than BASE before
# tools/gates.sh and the pinned git configuration before git. Every simple
# command must then match a form of the profile; every word with a parent
# step (..) as a path segment is refused.
#
# The forms: ls cat head tail wc grep diff cmp sort (the short options of
# SORT_FLAGS, -k, and -t) uniq (one file at most) cut tr nl comm basename
# dirname realpath readlink stat du pwd echo printf (no leading option)
# true; date with its read options, -d, -r, and a +FORMAT operand only;
# find without -exec -execdir -ok -okdir -delete -fprint -fprint0 -fprintf
# -fls; sed -n with a line-number print script; cd to the project or a
# worktree tmp/.NAME; git, after GIT_CONFIG_GLOBAL=/dev/null and
# GIT_CONFIG_NOSYSTEM=1 at most, with the global options -C (the project or
# a worktree tmp/.NAME),
# -c core.hooksPath=/dev/null, -c user.name=X, -c user.email=Y,
# --no-replace-objects (which only stops git following refs/replace), and
# --no-pager, and the verbs status log show diff rev-parse merge-base
# ls-files ls-tree cat-file blame describe shortlog rev-list grep show-ref
# for-each-ref name-rev (none with a prefix of --output, --ext-diff,
# --textconv, --filters, --upload-pack, --receive-pack, --exec, or
# --open-files-in-pager, nor grep with a short option cluster holding O),
# branch with listing options, remote -v, remote get-url origin, remote
# set-head origin main, fetch -q --prune origin with no refspec (not while
# origin is a local repository, local_origin), ls-remote origin with
# listing options and branch names, worktree add, remove, list, and prune
# of a worktree tmp/.NAME, checkout -q --detach origin/main inside one
# (-C), add mv rm restore, and merge origin/main, and commit with any
# message but a commit whose subject is over 72 characters (the subject
# is the first paragraph of the first -m message or of the first -F file,
# its lines joined with spaces as git log --format=%s joins them; a file
# that does not exist passes, and a -F file is refused after a cd of the
# line (relative) or a write of the line (a redirect, cp, mv, touch, rm,
# git mv, git rm, git restore, git merge, git checkout, make, sh, openspec,
# npx: a script or a target may write any file, so its call counts), since
# the guard reads it before the line runs);
# make -s -k [-C tmp/.NAME] TARGET with the variables of MAKE_VARS, no
# shell character in a value; npx of the Makefile's OPENSPEC_PACKAGE alone
# (the bare openspec command is refused: PATH may name any installation);
# mkdir rm touch chmod; cp and mv with no t, T, or S in a short option
# cluster (they name a target directory or a suffix);
# [BASE=REV] sh tools/gates.sh GATE... or pr-body FILE (never sh of
# workflow.sh tdd, by any path, refused by its own reason: only the
# workflow starts tdd); never git push and
# never a pull request create tool or API, and never ruby irb gem bundle
# bundler rake python python3, refused by name (Ruby runs through Spinel
# and make alone). A tmp/.NAME that exists is a worktree only when it is a
# linked worktree of the project (worktree). A git call is refused when the
# hook reports a working directory other than the project or a worktree
# tmp/.NAME (the toolchain clone tmp/.spinel).
#
# Every call is refused while .git/config sets a RISKY_CONFIG key or a
# fetch refspec other than a clone's, while the hooks directory holds a
# hook but a sample, while a submodule's configuration (under the common
# directory's modules folder) sets such a key or its hooks directory holds
# one, and while one of LOCAL_FILES stands untracked at the top of the
# project.
#
# A Skill call is admitted when its skill name is one of SKILLS, the
# openspec-* skills under .claude/skills/, and refused with no name, a name
# holding a path, or any other name (update-config, a plugin's skill).
#
# A write target (a redirection's target, a path argument of mkdir rm cp
# mv touch chmod, a file tool's path) has no parent step, and its real
# path, links followed, lies in the project, outside .git/, and names no
# local settings file of Claude Code (LOCAL_SETTINGS) nor its .claude
# directory, written or real, and is not the merger's message file
# build/workflow/NAME/message, written or real, nor build/workflow/NAME,
# build/workflow, or the build of a worktree above it, nor tmp or tmp/.deliver-NAME
# above those (message_file). A link
# target whose parent step follows a missing directory is refused, since the
# write resolves it lexically. After a cd to a worktree, or when the call
# starts in a directory other than the project (the hook reports it), a
# relative write target is refused: the shell writes it under that
# directory.
#
# The guard stops an agent that text in the tree led astray; the
# contributor edits the scripts and the Makefile it runs, so for it the
# reviews and branch protection stand behind it.
set -u

profile=${1:-}
project=${CLAUDE_PROJECT_DIR:-$(pwd)}
# The skills the agents run through the Skill tool, the openspec-* skills
# under .claude/skills/ (a tools/guard_lows_test.sh case keeps the two
# equal): a list here, in the copy at origin's main, since the branch can
# add a skill directory.
SKILLS='openspec-apply-change openspec-archive-change openspec-explore openspec-propose openspec-sync-specs openspec-update-change'
MAKE_VARS='T S FILE TESTS SCENARIOS BASE_METRICS ALLOC_BUDGET ANALYSIS_ROUNDS DIAGNOSE_SKIP CARAT_BIN TEST_OPT NAME GROUP DIR ACTION SPEC'
# The local files Claude Code reads beside the tracked ones: its settings
# (permissions and hooks), its servers, and its instructions, none of them
# reviewed. A write of one can turn the hooks off, so the next agent runs
# unguarded: the guard admits no write of one, anywhere in the project,
# nor of the .claude directory itself (a mv onto it or into it).
# LOCAL_FILES are the three at the top of the project, where the guard
# refuses every call while one stands untracked.
LOCAL_SETTINGS='(^|/)(\.claude(/+\.)*/*|\.claude/+(\./+)*settings\.local\.json|\.mcp\.json|CLAUDE\.local\.md)$'
LOCAL_FILES='.claude/settings.local.json .mcp.json CLAUDE.local.md'
# The fetch refspec a clone sets, the one under which origin/main is
# origin's main.
DEFAULT_FETCH='+refs/heads/*:refs/remotes/origin/*'

refuse() {
  echo "agent_guard: refused for the $profile profile: $*. Each profile runs only the commands its agent needs, listed in tools/agent_guard.sh: search with the Grep or Read tool, put text that names a refused form into a file with the Write tool, and leave the push to the workflow's runner." >&2
  exit 2
}

case "$profile" in contributor) ;; *) refuse "no such profile" ;; esac

# The first JSON string field KEY of the input with its escapes undone; an
# escaped newline becomes the character \001, which lex reads as the shell
# reads a line break: inside single quotes a character of the word, at the
# end of a comment its end, after a backslash elsewhere a line continuation
# dropped with it, and otherwise the end of a command. A raw \001 becomes
# "?". An escaped carriage return, backspace, or form feed becomes "?"
# too, since the shell reads each as a character of the word, not a blank;
# a raw carriage return, JSON whitespace between fields, a blank. A \u
# escape of a printable ASCII character is that character, any other one
# "?", which the lexer refuses outside quotes.
field() {
  tr '\n\r\001' '  ?' | K="$1" awk '
    BEGIN { HEX = "0123456789abcdef"; NL = "\001" }
    {
      if (!match($0, "\"" ENVIRON["K"] "\"[ \t]*:[ \t]*\"")) exit
      s = substr($0, RSTART + RLENGTH)
      out = ""
      n = length(s)
      for (i = 1; i <= n; i++) {
        c = substr(s, i, 1)
        if (c == "\"") break
        if (c == "\\") {
          i++
          c = substr(s, i, 1)
          if (c == "n") c = NL
          else if (c == "t") c = " "
          else if (c == "r" || c == "b" || c == "f") c = "?"
          else if (c == "u") {
            h = tolower(substr(s, i + 1, 4))
            i += 4
            c = "?"
            if (h ~ /^00[0-7][0-9a-f]$/) {
              v = (index(HEX, substr(h, 3, 1)) - 1) * 16 + index(HEX, substr(h, 4, 1)) - 1
              if (v == 10) c = NL
              else if (v == 9) c = " "
              else if (v >= 32 && v < 127) c = sprintf("%c", v)
            }
          }
        }
        out = out c
      }
      print out
      exit
    }'
}

# lex: the command's tokens, one a line: W and a word with its quotes and
# escapes removed, O and an operator, R and w (a write), r (a read), or d
# (a descriptor copy, or a write when its target is not a descriptor)
# before the redirection's target word, or E and the reason to refuse. A
# line break (\001 from field) is a ";" between commands and stays the
# character \001 inside quotes, where a ";" is only itself; a backslash
# before it outside single quotes joins the lines, and it ends
# a comment, where a backslash escapes nothing. Only a bare digit run, no
# quote or backslash in it, is the descriptor before a redirection.
lex() {
  awk '
    function fail(why) { print "E" why; exit }
    function flush() { if (inw) print "W" w; w = ""; inw = 0; lit = 0 }
    {
      NL = "\001"
      s = $0; n = length(s); w = ""; inw = 0; lit = 0; q = ""
      for (i = 1; i <= n; i++) {
        c = substr(s, i, 1)
        d = substr(s, i + 1, 1)
        if (q == "\047") { if (c == "\047") q = ""; else w = w c; continue }
        if (q == "\"") {
          if (c == "\"") { q = ""; continue }
          if (c == "$" || c == "`") fail("a $ expansion or a command substitution inside double quotes")
          if (c == "\\" && d == NL) { i++; continue }
          if (c == "\\" && i < n && index("\"\\$`", d)) { i++; w = w d; continue }
          w = w c
          continue
        }
        if (c == "\\" && d == NL) { i++; continue }
        if (c == "\047" || c == "\"") { q = c; inw = 1; lit = 1; continue }
        if (c == "\\") { if (i < n) { i++; w = w d }; inw = 1; lit = 1; continue }
        if (c == "$") fail("a $ expansion: a variable, a substitution, or ANSI-C quoting")
        if (c == "`") fail("a command substitution")
        if (c == "(" || c == ")") fail("a subshell, a group, or a process substitution")
        if (index("*?[]{}", c)) fail("an unquoted glob or brace character " c)
        if (c == "~" && !inw) fail("a ~ expansion")
        if (c == "~" && w ~ /^[A-Za-z_][A-Za-z0-9_]*[=]/ && substr(w, length(w), 1) ~ /[=:]/) fail("a ~ expansion after = or : in an assignment-like word")
        if (c == "#" && !inw) { while (i < n && substr(s, i + 1, 1) != NL) i++; continue }
        if (c == " ") { flush(); continue }
        if (c == ";" || c == NL) { flush(); print "O;"; continue }
        if (c == "&") {
          flush()
          if (d == "&") { print "O&&"; i++ }
          else if (d == ">") { i++; if (substr(s, i + 1, 1) == ">") i++; print "Rw" }
          else print "O&"
          continue
        }
        if (c == "|") {
          flush()
          if (d == "|") { print "O||"; i++ }
          else { if (d == "&") i++; print "O|" }
          continue
        }
        if (c == "<" || c == ">") {
          if (inw && !lit && w ~ /^[0-9]+$/) { w = ""; inw = 0 } else flush()
          if (c == "<" && d == "<") fail("a here-document or a here-string")
          if (d == "&") { i++; print "Rd"; continue }
          if (d == ">" || d == "|") i++
          print (c == "<" && d != ">") ? "Rr" : "Rw"
          continue
        }
        w = w c
        inw = 1
      }
      if (q != "") fail("an unterminated quote")
      flush()
    }'
}

# real_path PATH: sets real to PATH, relative to the project, with a final
# link followed and its nearest existing directory resolved (pwd -P); a link
# chain longer than eight or a dangling link on the way is refused.
real_path() {
  real=$1
  case "$real" in /*) ;; *) real="$project/$real" ;; esac
  while :; do
    case "$real" in
      ?*/) real=${real%/} ;;
      ?*/.) real=${real%/.} ;;
      *) break ;;
    esac
  done
  hops=0
  while [ -L "$real" ]; do
    hops=$((hops + 1))
    [ $hops -le 8 ] || refuse "a chain of links: $1"
    target=$(readlink -- "$real")
    case "$target" in
      /*) real=$target ;;
      *) real="$(dirname -- "$real")/$target" ;;
    esac
  done
  up=$(dirname -- "$real")
  rest=$(basename -- "$real")
  while [ ! -d "$up" ]; do
    [ ! -L "$up" ] || refuse "a path through a dangling link: $1${for_write:+, so the write of $for_write is refused until the link is removed}"
    rest="$(basename -- "$up")/$rest"
    up=$(dirname -- "$up")
  done
  # A parent step after a missing directory stays unresolved here but
  # resolves lexically when the file is written, past any link before it.
  case "/$rest/" in */../*) refuse "a parent step after a missing directory: $1" ;; esac
  real="$(cd -P -- "$up" && pwd -P)/$rest"
  case "$real" in //*) real=${real#/} ;; esac
}

for_write=""
real_path "$project"
project_real=$real
# Set, as the reason, by a cd to a worktree or by a reported working
# directory other than the project: a relative write target is then refused.
away=""

# matches TEXT REGEX: TEXT, one line, matches the extended REGEX.
matches() {
  case "$1" in *"
"*) return 1 ;; esac
  printf '%s\n' "$1" | grep -q -E -- "$2"
}

# relative PATH: PATH without the project's prefix, as written or real.
relative() {
  rel=${1#"$project"/}
  rel=${rel#"$project_real"/}
  rel=${rel#./}
}

parent_step() {
  case "/$1/" in */../*) refuse "a parent step (..) in $1" ;; esac
}

# The rule every word of every command obeys.
word_rules() {
  parent_step "$1"
}

# local_settings PATH WORD: PATH, WORD's written or real path relative to
# the project, is not a local settings file nor the .claude directory.
local_settings() {
  ! matches "$1" "$LOCAL_SETTINGS" || settings_write "$2"
}
# message_file PATH WORD: PATH, WORD's written or real path relative to the
# project, is not the merger's message file build/workflow/NAME/message
# (under a worktree tmp/.deliver-NAME, or at the top of one that is the
# project), which the merge reads after the merger's guard has compared it
# with the archived pr.md: no agent of this profile, of this delivery or
# another running at the same time, may change it in between.
message_file() {
  flat=$(printf '%s' "$1" | sed -e ':a' -e 's#/\./#/#' -e 'ta' -e 's#//*#/#g' -e 's#/\.$##' -e 's#/$##')
  ! matches "$flat" '(^|/)build/workflow/[^/]+/message$' ||
    refuse "a write of $2, the merger's message file, which the merge reads after the merger's guard has compared it with the archived pr.md"
  # Nor the directories above it, build/workflow/NAME, build/workflow, and
  # build of a worktree (the project's own build is refused by
  # write_target): an rm -r then a mv of another directory onto
  # build/workflow/NAME swaps the message file in as well.
  ! matches "$flat" '^(build/workflow(/[^/]+)?|tmp/[.]deliver-[^/]+/build(/workflow(/[^/]+)?)?)$' ||
    refuse "a write of $2, a parent directory of the merger's message file, which a removal and a move could swap for another holding a message the merger's guard never compared"
  # Nor the directory of a worktree, tmp/.deliver-NAME, nor tmp: a tree
  # prepared elsewhere and moved onto either would hold the same swap one
  # level up. A worktree goes only through git worktree remove.
  ! matches "$flat" '^tmp(/[.]deliver-[^/]+)?$' ||
    refuse "a write of $2, the directory of a worktree or tmp, the ancestor of the merger's message file, which a removal and a move could swap for another tree holding a message the merger's guard never compared: remove a worktree with git worktree remove"
}
settings_write() {
  refuse "a write of $1, a local settings file of Claude Code or its .claude directory, which can turn the hooks off for the next agent"
}

# write_target PATH KIND: KIND is redirect, command, or file. Only a
# redirection may name /dev/null: as the operand of rm, mv, or cp it
# would replace the device node.
write_target() {
  if [ "$2" = redirect ] && [ "$1" = /dev/null ]; then return 0; fi
  parent_step "$1"
  case "$1" in
    /*) ;;
    *) [ -z "$away" ] || refuse "a relative write target $away, which the shell writes under that directory while the guard judges it against the project: give an absolute path or use git -C and make -C: $1" ;;
  esac
  relative "$1"
  local_settings "$rel" "$1"
  message_file "$rel" "$1"
  real_path "$1"
  case "$real" in
    "$project_real"/*) ;;
    *) refuse "a write outside the project: $1" ;;
  esac
  rel=${real#"$project_real"/}
  local_settings "$rel" "$1"
  message_file "$rel" "$1"
  # The real path of each of LOCAL_FILES, for a link on the way to it (a
  # linked .claude) that neither the written nor the real name shows. While
  # .claude is a dangling link they cannot be resolved, so every write is
  # refused, with the write and the cause named (the link's target, made in
  # the same call, would hold the settings file).
  held=$real
  for_write=$1
  for f in $LOCAL_FILES; do
    real_path "$f"
    [ "$real" != "$held" ] || settings_write "$1"
  done
  for_write=""
  real=$held
  case "/$rel/" in */.git/*) refuse "a write under .git, whose hooks and configuration run commands: $1" ;; esac
  [ "$rel" != build ] || refuse "a write of the build directory itself, which holds the toolchain cache every worktree links: $1"
}

# The addresses of a hosted origin, the copy of tools/rules.sh's (a case of
# tools/tools_backlog_test.sh keeps the two equal).
HOSTED_ORIGIN_RE='^((https?|ssh|git)://[^/]|[A-Za-z0-9._-]+@[A-Za-z0-9.-]+:[^/])'

# Whether origin's url, as git resolves it with its lines joined, is set
# and names no hosted repository: a path, file:, or a remote helper's
# X::. Branch code run by the checks can point remote.origin.url at a
# repository it built, whose main a fetch would make origin/main, bringing
# its own gates and the guard the hooks read from it. An unset url fails
# any fetch anyway.
local_origin() {
  origin_url=$(git -C "$project_dir" remote get-url origin 2>/dev/null | tr -d '\n')
  [ -n "$origin_url" ] && ! matches "$origin_url" "$HOSTED_ORIGIN_RE"
}

# worktree_name PATH: PATH is named tmp/.NAME, as a worktree of the
# project is; git worktree add and remove need no more, since git adds
# over no repository and removes only a worktree it lists.
worktree_name() {
  relative "$1"
  matches "$rel" '^tmp/[.][A-Za-z0-9_-]+$' || return 1
  case "$rel" in tmp/.toolchain|tmp/.spinel) return 1 ;; esac
}

# worktree PATH: PATH is a worktree tmp/.NAME of the project, where git and
# make may run. When it exists it must be a directory, not a link, whose
# .git file, not a link, names a worktree record of the project's own
# repository that names it back, so it shares the project's configuration
# and hooks, which the checks below judge: a repository branch code
# planted at tmp/.NAME would run its own. A path absent when the guard
# judges is admitted, so one call can add a worktree and use it.
worktree() {
  worktree_name "$1" || return 1
  at=$project_real/$rel
  [ -e "$at" ] || [ -L "$at" ] || return 0
  [ -d "$at" ] && [ ! -L "$at" ] && [ -f "$at/.git" ] && [ ! -L "$at/.git" ] || return 1
  common=$common_real
  [ -n "$common" ] || return 1
  record=$(sed -n '1s/^gitdir: //p' "$at/.git")
  matches "${record#"$common"/worktrees/}" '^[A-Za-z0-9_-][A-Za-z0-9._-]*$' && [ "$record" != "${record#"$common"/worktrees/}" ] || return 1
  [ ! -L "$record" ] && [ "$(cat "$record/gitdir" 2>/dev/null)" = "$at/.git" ] && [ "$(cat "$record/commondir" 2>/dev/null)" = ../.. ]
}

# project_or_worktree PATH: PATH is the project or a worktree tmp/.NAME.
project_or_worktree() {
  case "$1" in
    "$project"|"$project_real"|.) return 0 ;;
  esac
  worktree "$1"
}

# options_in LIST WORD...: every WORD is one of LIST.
options_in() {
  list=" $1 "
  shift
  for a in "$@"; do
    case "$list" in *" $a "*) ;; *) return 1 ;; esac
  done
}

# The longest commit subject, in characters, the way tools/workflow.sh
# counts a branch's subjects (awk's length).
SUBJECT_LIMIT=72

# subject_judge SUBJECT: refuses a commit subject over SUBJECT_LIMIT.
subject_judge() {
  len=$(printf '%s\n' "$1" | awk '{ print length }')
  [ "$len" -le "$SUBJECT_LIMIT" ] || refuse "a commit subject of $len characters, over the limit of $SUBJECT_LIMIT: shorten it and commit again"
}

# subject_of_message MESSAGE: judges a -m value by its first paragraph, as
# git log --format=%s does and tools/workflow.sh counts: the lines up to the
# first blank line, each stripped of its trailing spaces and tabs, joined
# with single spaces. The lexer keeps a line break inside quotes as the
# character \001, so the lines are cut at \001: a body after a blank line
# never counts, and a ";" belongs to the subject, judged whole. Leading
# blank lines (\001, spaces, tabs) are dropped first, as git does and
# subject_of_file does, so the subject starts at the first line that is not
# blank, its own leading spaces still counting.
subject_of_message() {
  lb=$(printf '\001')
  tab=$(printf '\t')
  rest=$1
  while :; do
    # a blank line: spaces and tabs up to a \001, dropped with it
    pad=${rest%%[!" $tab"]*}
    case "${rest#"$pad"}" in
      "$lb"*) rest=${rest#"$pad"}; rest=${rest#?} ;;
      *) break ;;
    esac
  done
  subject=
  sep=
  while :; do
    line=${rest%%"$lb"*}
    line=${line%"${line##*[!" $tab"]}"}
    subject="$subject$sep$line"
    sep=" "
    case "$rest" in *"$lb"*) rest=${rest#*"$lb"} ;; *) break ;; esac
    # the paragraph ends at a blank line or at the end of the message
    pad=${rest%%[!" $tab"]*}
    case "${rest#"$pad"}" in "$lb"* | "") break ;; esac
  done
  subject_judge "$subject"
}

# subject_of_file FILE: judges the first paragraph of FILE, its lines
# joined as subject_of_message does, after its leading blank lines, in the
# -C worktree when given, else in the project. A relative FILE after a cd
# of the line is refused, since git would read it in the directory cd
# chose, which an operator before it (a pipe, ||) may not even have
# changed. A FILE after a write of the line (a redirect but to /dev/null,
# cp, mv, touch, rm, git mv, git rm, git restore, git merge, git checkout,
# git worktree add, make, sh, openspec, npx) is refused too, since the
# file is read now, before that write runs, and its old content would be
# judged. A file that does not exist, one that is not a readable regular
# file, and standard input pass: git fails on a missing file itself, and a
# pipe cannot be read twice.
subject_of_file() {
  [ "$1" != - ] || return 0
  [ -z "$wrote" ] || refuse "git commit -F with a file written earlier on the line, which the guard reads before that write runs: write the file in a call of its own, then commit: $1"
  path=$1
  case "$path" in
    /*) ;;
    *)
      [ -z "$moved" ] || refuse "git commit -F with a relative path after a cd, which the guard cannot read: give the file as an absolute path or commit with git -C tmp/.NAME instead of a cd: $path"
      case "${wt:-.}" in /*) path="$wt/$path" ;; *) path="$project/${wt:-.}/$path" ;; esac ;;
  esac
  { [ -f "$path" ] && [ -r "$path" ]; } || return 0
  first=$(awk '/^[ \t\r]*$/ { if (n) exit; next } { sub(/[ \t\r]+$/, ""); s = n ? s " " $0 : $0; n = 1 } END { print s }' "$path" 2> /dev/null) || return 0
  subject_judge "$first"
}

# blank_message VALUE: true when a -m value is only spaces, tabs, and line
# breaks (the lexer's \001), which git drops as it joins the -m paragraphs.
blank_message() {
  case "$1" in
    *[!" $(printf '\t\001')"]*) return 1 ;;
  esac
  return 0
}

# commit_form WORD...: the words of git commit after its verb. The first
# message option decides: -m VALUE, -mVALUE, --message=VALUE, --message
# VALUE (any prefix of --message), a cluster of short options ending in m
# (-qm, -am), and for a file -F FILE, -FFILE, --file=FILE, --file FILE
# (from --fil on). A blank -m is skipped, since git drops it and takes the
# next -m as the subject. Later message options are the body and the
# trailer. Words after -- are paths.
commit_form() {
  while [ $# -gt 0 ]; do
    a=$1
    shift
    case "$a" in
      --) return 0 ;;
      --?*)
        name=${a#--}
        val=""
        has=""
        case "$name" in *=*) val=${name#*=}; has=1; name=${name%%=*} ;; esac
        kind=""
        if [ -n "$name" ]; then
          case message in "$name"*) kind=m ;; esac
          case file in "$name"*) [ ${#name} -ge 3 ] && kind=f ;; esac
        fi
        [ -n "$kind" ] || continue
        if [ -z "$has" ]; then
          [ $# -gt 0 ] || return 0
          val=$1
          shift
        fi
        if [ "$kind" = m ] && blank_message "$val"; then continue; fi
        if [ "$kind" = m ]; then subject_of_message "$val"; else subject_of_file "$val"; fi
        return 0 ;;
      -?*)
        rest=${a#-}
        while [ -n "$rest" ]; do
          ch=${rest%"${rest#?}"}
          rest=${rest#?}
          case "$ch" in
            m|F)
              if [ -z "$rest" ]; then
                [ $# -gt 0 ] || return 0
                rest=$1
                shift
              fi
              if [ "$ch" = m ] && blank_message "$rest"; then rest=""; continue; fi
              if [ "$ch" = m ]; then subject_of_message "$rest"; else subject_of_file "$rest"; fi
              return 0 ;;
            C|c|t)
              [ -n "$rest" ] || { [ $# -eq 0 ] || shift; }
              rest="" ;;
            S|u) rest="" ;;
          esac
        done ;;
    esac
  done
}

git_form() {
  shift
  wt=""
  while [ $# -gt 0 ]; do
    case "$1" in
      -C)
        [ $# -ge 2 ] || refuse "git -C without a path"
        project_or_worktree "$2" || refuse "git -C other than the project or a worktree tmp/.NAME, since a repository elsewhere brings its own configuration: $2"
        wt=$2
        shift 2 ;;
      -c)
        [ $# -ge 2 ] || refuse "git -c without a value"
        case "$2" in
          user.name=*|user.email=*|core.hooksPath=/dev/null) ;;
          *) refuse "a git configuration override: -c $2" ;;
        esac
        shift 2 ;;
      --no-pager|-P|--no-replace-objects) shift ;;
      -*) refuse "the git option $1" ;;
      *) break ;;
    esac
  done
  [ $# -gt 0 ] || refuse "git without a command"
  [ -z "$hook_cwd" ] || project_or_worktree "$hook_cwd" ||
    refuse "git from the working directory $hook_cwd, which is neither the project nor a worktree tmp/.NAME: a git call there acts on a repository the project does not own"
  verb=$1
  shift
  case "$verb" in
    status|log|show|diff|rev-parse|merge-base|ls-files|ls-tree|cat-file|blame|describe|shortlog|rev-list|grep|show-ref|for-each-ref|name-rev)
      for a in "$@"; do
        case "$a" in
          --?*)
            name=${a#--}
            name=${name%%=*}
            for bad in output ext-diff textconv filters upload-pack receive-pack exec open-files-in-pager; do
              case "$bad" in "$name"*) refuse "git $verb $a, a prefix of --$bad, which writes or runs a command" ;; esac
              case "$name" in "$bad"*) refuse "git $verb $a, which writes or runs a command" ;; esac
            done ;;
          -*O*) [ "$verb" != grep ] || refuse "git grep $a, whose -O runs a command" ;;
        esac
      done ;;
    branch)
      options_in "--show-current --list -a --all -r --remotes -v -vv" "$@" || refuse "git branch other than a listing" ;;
    remote)
      case "$*" in
        -v|"get-url origin"|"set-head origin main") ;;
        *) refuse "git remote other than -v, get-url origin, and set-head origin main" ;;
      esac ;;
    fetch)
      options_in "-q --quiet --prune -p origin" "$@" || refuse "git fetch other than of origin without a refspec"
      local_origin && refuse "git fetch while origin is \"$origin_url\", a local repository or a remote helper, not a hosted one" ;;
    ls-remote)
      remote=""
      for a in "$@"; do
        case "$a" in
          --heads|--tags|-h|-t|-q|--quiet|--exit-code|--refs) ;;
          -*) refuse "git ls-remote $a" ;;
          *)
            if [ -z "$remote" ]; then
              [ "$a" = origin ] || refuse "git ls-remote of other than origin: $a"
              remote=1
            else
              matches "$a" '^[A-Za-z0-9._/-]+$' || refuse "git ls-remote of other than branch names: $a"
            fi ;;
        esac
      done ;;
    worktree)
      sub=${1:-}
      [ $# -eq 0 ] || shift
      case "$sub" in
        add)
          paths=0
          for a in "$@"; do
            case "$a" in
              --detach|-f|--force|-q|--quiet) ;;
              -*) refuse "git worktree add $a" ;;
              *)
                paths=$((paths + 1))
                if [ $paths -eq 1 ]; then worktree_name "$a" || refuse "a worktree outside tmp/.NAME: $a"
                elif [ "$a" != origin/main ] || [ $paths -gt 2 ]; then refuse "a worktree of other than origin/main: $a"
                fi ;;
            esac
          done
          [ $paths -ge 1 ] || refuse "git worktree add without a path"
          wrote_now=1 ;;
        remove)
          paths=0
          for a in "$@"; do
            case "$a" in
              -f|--force) ;;
              -*) refuse "git worktree remove $a" ;;
              *) paths=$((paths + 1)); worktree_name "$a" || refuse "a worktree outside tmp/.NAME: $a" ;;
            esac
          done
          [ $paths -eq 1 ] || refuse "git worktree remove of other than one worktree" ;;
        list) options_in "--porcelain -v" "$@" || refuse "git worktree list $*" ;;
        prune) options_in "-n -v" "$@" || refuse "git worktree prune $*" ;;
        *) refuse "git worktree $sub" ;;
      esac ;;
    checkout)
      [ -n "$wt" ] && worktree "$wt" || refuse "git checkout outside a worktree tmp/.NAME"
      wrote_now=1
      options_in "-q --quiet --detach -f --force origin/main" "$@" || refuse "git checkout other than of origin/main"
      case " $* " in *" origin/main "*) ;; *) refuse "git checkout other than of origin/main" ;; esac ;;
    merge)
      while [ $# -gt 0 ]; do
        case "$1" in
          -q|--quiet|--no-edit|--no-ff|--abort|--continue|origin/main) shift ;;
          -m) [ $# -ge 2 ] || refuse "git merge -m without a message"; shift 2 ;;
          *) refuse "git merge other than of origin/main: $1" ;;
        esac
      done
      wrote_now=1 ;;
    commit) commit_form "$@" ;;
    mv|rm|restore) wrote_now=1 ;;
    add) ;;
    *) refuse "git $verb is not a command of this profile" ;;
  esac
}

# make_var NAME VALUE: a variable the profile may set, with a value no
# recipe can read as shell syntax.
make_var() {
  matches "$2" '^[]A-Za-z0-9._/ ,:+=@%[-]*$' || refuse "a shell character in the make variable $1"
  case " $MAKE_VARS " in *" $1 "*) ;; *) refuse "the make variable $1" ;; esac
}

make_form() {
  shift
  while [ $# -gt 0 ]; do
    case "$1" in
      -s|-k) ;;
      -C) [ $# -ge 2 ] && worktree "$2" || refuse "make -C outside a worktree tmp/.NAME"; shift ;;
      -*) refuse "the make option $1" ;;
      *=*) make_var "${1%%=*}" "${1#*=}" ;;
      *) matches "$1" '^[a-z][a-z0-9-]*$' || refuse "the make target $1" ;;
    esac
    shift
  done
}

# gates_form: gate names, or pr-body and the one file it reads, after
# BASE alone.
gates_form() {
  [ $# -gt 0 ] || refuse "tools/gates.sh without a gate"
  if [ "$1" = pr-body ]; then
    [ $# -eq 2 ] || refuse "tools/gates.sh pr-body other than with one file"
  else
    for a in "$@"; do
      matches "$a" '^[a-z][a-z-]*$' || refuse "tools/gates.sh with other than gate names: $a"
    done
  fi
  for e in $envs; do
    [ "$e" = BASE ] || refuse "an assignment of $e before tools/gates.sh"
  done
}

script_form() {
  [ $# -ge 2 ] || refuse "sh without a script"
  case "$2" in -*) refuse "a shell option: sh $2" ;; esac
  relative "$2"
  script=$rel
  [ -z "$envs" ] || [ "$script" = tools/gates.sh ] || refuse "an assignment before $2"
  shift 2
  case "$script" in
    tools/gates.sh) gates_form "$@" ;;
    *)
      # tdd by any path to workflow.sh: the workflow's detached run is the
      # one proof, and a second run clobbers its files
      [ "${script##*/}:${1:-}" != workflow.sh:tdd ] || refuse "sh $script tdd: only the workflow starts tdd, detached, never the contributor, since a second run clobbers the workflow's own"
      refuse "the script $script is not one this profile runs" ;;
  esac
}

# files_form: mkdir rm cp mv touch chmod, every argument but a short
# option a write target.
files_form() {
  cmd=$1
  shift
  ends=""
  for a in "$@"; do
    if [ -z "$ends" ]; then
      case "$a" in
        --) ends=1; continue ;;
        -[A-Za-z]*)
          matches "$a" '^-[A-Za-z]+$' || refuse "the $cmd option $a"
          case "$cmd:$a" in
            cp:-*[tTS]*|mv:-*[tTS]*) refuse "the $cmd option $a, whose t, T, or S names a target directory or a suffix the guard does not judge as a write target" ;;
          esac
          continue ;;
        -*) refuse "the $cmd option $a" ;;
      esac
    fi
    write_target "$a" command
    case "$cmd" in cp|mv|touch|rm) wrote_now=1 ;; esac
  done
}

# sort_form: sort with short options of SORT_FLAGS and -k -t with their
# values only, since GNU sort clusters short options (-uo FILE) and takes
# a long option by any unambiguous prefix (--outp, --compress-prog).
SORT_FLAGS=bdfghiMnRrsuVzcCm
sort_form() {
  shift
  value=""
  ends=""
  for a in "$@"; do
    if [ -n "$value" ]; then value=""; continue; fi
    [ -z "$ends" ] || continue
    case "$a" in
      --) ends=1 ;;
      -) ;;
      --*) refuse "the sort option $a, since a long option can write a file or run a command" ;;
      -*)
        rest=${a#-}
        while [ -n "$rest" ]; do
          ch=${rest%"${rest#?}"}
          rest=${rest#?}
          case "$ch" in
            k|t) [ -n "$rest" ] || value=1; rest="" ;;
            *)
              case "$SORT_FLAGS" in
                *"$ch"*) ;;
                *) refuse "the sort option -$ch in $a; sort takes only -$SORT_FLAGS, -k, and -t" ;;
              esac ;;
          esac
        done ;;
    esac
  done
}

# uniq_form: uniq with at most one operand, `-` and the words after `--`
# included, since a second operand is the file uniq writes. A short option
# ending in f, s, or w (-f, -s, -w, -cf) takes the next word as its value.
uniq_form() {
  shift
  n=0
  ends=""
  value=""
  for a in "$@"; do
    if [ -n "$value" ]; then value=""; continue; fi
    if [ -z "$ends" ]; then
      case "$a" in
        --) ends=1; continue ;;
        -) ;;
        -[fsw]|-[A-Za-z]*[fsw]) value=1; continue ;;
        -*) continue ;;
      esac
    fi
    n=$((n + 1))
  done
  [ $n -le 1 ] || refuse "uniq with a second operand, which uniq writes as its output file"
}

# date_form: date with its read options, -d and -r with their values, and
# a +FORMAT operand only, since -s, --set (or any prefix of it, which GNU
# date takes), and a date operand set the clock.
date_form() {
  shift
  value=""
  for a in "$@"; do
    if [ -n "$value" ]; then value=""; continue; fi
    case "$a" in
      -u|--utc|--universal|-R|--rfc-email|-I|-Idate|-Ihours|-Iminutes|-Iseconds|-Ins|--iso-8601|--iso-8601=date|--iso-8601=hours|--iso-8601=minutes|--iso-8601=seconds|--iso-8601=ns|--rfc-3339=date|--rfc-3339=seconds|--rfc-3339=ns|--date=*|--reference=*|+*) ;;
      -d|-r) value=1 ;;
      *) refuse "date $a, which can set the clock; date takes only its read options, -d, -r, and a +FORMAT operand" ;;
    esac
  done
  [ -z "$value" ] || refuse "date -d or -r without its value"
}

# judge WORD...: one simple command, its assignments first.
judge() {
  [ $# -gt 0 ] || return 0
  envs=""
  while [ $# -gt 0 ]; do
    case "$1" in
      BASE=*) matches "${1#*=}" '^[A-Za-z0-9._/~^-]+$' || refuse "a BASE other than a revision" ;;
      GIT_CONFIG_GLOBAL=*) [ "${1#*=}" = /dev/null ] || refuse "a GIT_CONFIG_GLOBAL other than /dev/null" ;;
      GIT_CONFIG_NOSYSTEM=*) [ "${1#*=}" = 1 ] || refuse "a GIT_CONFIG_NOSYSTEM other than 1" ;;
      [A-Za-z_]*=*)
        case "${1%%=*}" in
          *[!A-Za-z0-9_]*) break ;;
          *) refuse "an assignment of ${1%%=*} before a command" ;;
        esac ;;
      *) break ;;
    esac
    envs="$envs ${1%%=*}"
    word_rules "$1"
    shift
  done
  [ $# -gt 0 ] || refuse "an assignment without a command"
  case "$1" in */*) refuse "a command named by a path: $1" ;; esac
  case "$1:$envs" in
    sh:*|*:) ;;
    git:*) for e in $envs; do case "$e" in GIT_CONFIG_GLOBAL|GIT_CONFIG_NOSYSTEM) ;; *) refuse "an assignment of $e before git" ;; esac; done ;;
    *) refuse "an assignment before $1" ;;
  esac
  case "$1" in
    ls|cat|head|tail|wc|grep|diff|cmp|cut|tr|nl|comm|basename|dirname|realpath|readlink|stat|du|pwd|echo|true) ;;
    date) date_form "$@" ;;
    printf)
      case "${2:-}" in -*) refuse "printf with the option ${2}, since -v assigns a variable whose subscript runs a command" ;; esac ;;
    sort) sort_form "$@" ;;
    uniq) uniq_form "$@" ;;
    find)
      for a in "$@"; do
        case "$a" in -exec|-execdir|-ok|-okdir|-delete|-fprint|-fprint0|-fprintf|-fls) refuse "find $a, which writes or runs a command" ;; esac
      done ;;
    sed)
      [ $# -ge 3 ] && [ "$2" = -n ] && matches "$3" '^([0-9]+|[$])(,([0-9]+|[$]))?p$' ||
        refuse "sed other than sed -n with a line-number print script"
      shift 3
      for a in "$@"; do case "$a" in -*) refuse "the sed option $a" ;; esac; done ;;
    cd)
      [ $# -eq 2 ] && project_or_worktree "$2" || refuse "cd other than to the project or a worktree tmp/.NAME: ${2:-}"
      moved=1
      case "$2" in "$project"|"$project_real"|.) ;; *) away="after a cd to a worktree" ;; esac ;;
    git) git_form "$@" ;;
    make) make_form "$@"; wrote_now=1 ;;
    sh) script_form "$@"; wrote_now=1 ;;
    mkdir|rm|cp|mv|touch|chmod) files_form "$@" ;;
    openspec) refuse "the bare openspec command, which resolves through PATH to whatever installation exists, outside the version pin: run npx with the Makefile's OPENSPEC_PACKAGE instead" ;;
    npx)
      pkg=${2:-}
      case "$pkg" in -y|--yes) pkg=${3:-} ;; esac
      case "$pkg" in @fission-ai/openspec@2.1.1) ;; *) refuse "npx of other than the Makefile's OPENSPEC_PACKAGE" ;; esac
      wrote_now=1 ;;
    ruby|irb|gem|bundle|bundler|rake|python|python3) refuse "$1 is CRuby or another interpreter, which carat never runs: its Ruby 4 builds and tests through Spinel only, behind make (make build, make test, make test-one T=test/NAME.rb), as CLAUDE.md says" ;;
    *) refuse "$1 is not a command of this profile" ;;
  esac
  for w in "$@"; do
    word_rules "$w"
  done
}

# redirect KIND TARGET
redirect() {
  word_rules "$2"
  case "$1" in
    r) case "$2" in /dev/tcp/*|/dev/udp/*) refuse "an input redirection from $2, which bash opens as a network connection" ;; esac ;;
    d) matches "$2" '^([0-9]+|-)$' || { write_target "$2" redirect; [ "$2" = /dev/null ] || wrote_now=1; } ;;
    *) write_target "$2" redirect; [ "$2" = /dev/null ] || wrote_now=1 ;;
  esac
}

# Repository configuration keys that run a command or redirect origin or
# the files git reads: a copy of RISKY_CONFIG in tools/rules.sh, which this
# script, read from main as a string, cannot source (a tools/tools_test.sh
# case keeps the two equal). While the project's .git/config sets one,
# which branch code run by the checks can write, every call is refused, so
# no git command an agent runs starts a command the branch chose.
RISKY_CONFIG='^(core\.(fsmonitor|hookspath|sshcommand|gitproxy|pager|editor|askpass|alternaterefscommand|worktree)|diff\.external|pager\..+|diff\..+\.(textconv|command)|filter\..+|merge\..+\.driver|sequence\.editor|credential\..+|gpg\..+|uploadpack\..+|url\..+\.(insteadof|pushinsteadof)|remote\.origin\.(pushurl|uploadpack|receivepack|proxy|vcs)|http\..+|protocol\..+|include\..+|includeif\..+|extensions\.worktreeconfig|submodule\..+\.update|submodule\.recurse|trailer\..+\.(cmd|command))$'
# The guard's git reads no global or system configuration, which branch
# code can write too (a global insteadOf would answer for a fake origin).
GIT_CONFIG_GLOBAL=/dev/null
GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM
project_dir=${CLAUDE_PROJECT_DIR:-.}
git_common=$(git -C "$project_dir" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
# The common directory's physical path, resolved here once for every
# worktree check of the call.
common_real=""
[ -z "$git_common" ] || common_real=$(cd "$git_common" 2>/dev/null && pwd -P)
risky=$(git -C "$project_dir" config --local --name-only --list 2>/dev/null | grep -i -E "$RISKY_CONFIG" | sort -u | tr '\n' ' ')
[ -z "$risky" ] || refuse "every call while the repository configuration sets ${risky% }, which runs a command or redirects origin"
# A populated submodule keeps its own configuration and hooks under the
# common directory's modules folder (nested ones under their parent's), and
# git reads them as it reads the project's: any key of RISKY_CONFIG there,
# or a hook but a sample, refuses every call too.
# git submodule add writes core.worktree into a module's configuration,
# pointing at its checkout inside the project: that key alone is admitted
# when it resolves there (outside .git), and refused otherwise.
top_real=$project_real
modules=${git_common:+$git_common/modules}
if [ -n "$modules" ] && [ -d "$modules" ]; then
  mod_risky=$(find "$modules" -type f -name config -not -path '*/refs/*' -not -path '*/objects/*' | while IFS= read -r f; do
    w=$(git config --file "$f" --get core.worktree 2>/dev/null)
    [ -z "$w" ] || w=$(cd "$(dirname "$f")" && cd "$w" 2>/dev/null && pwd -P)
    drop='^$'
    case "$w" in "$top_real"/.git|"$top_real"/.git/*) ;; "$top_real"/*) drop='^core[.]worktree$' ;; esac
    k=$(git config --file "$f" --name-only --list 2>/dev/null | grep -i -E "$RISKY_CONFIG" | grep -v -i -E "$drop" | sort -u | tr '\n' ' ')
    [ -z "$k" ] || printf '%s in %s; ' "${k% }" "${f#"$git_common"/}"
  done)
  [ -z "$mod_risky" ] || refuse "every call while a submodule's configuration sets ${mod_risky%; }, which runs a command or redirects origin"
  mod_hooks=$(find "$modules" -type d -name hooks -not -path '*/refs/*' -not -path '*/objects/*' | while IFS= read -r d; do
    h=$(ls -A "$d" | grep -v -E "[.]sample\$" | tr '\n' ' ')
    [ -z "$h" ] || printf '%s in %s; ' "${h% }" "${d#"$git_common"/}"
  done)
  [ -z "$mod_hooks" ] || refuse "every call while a submodule's hooks directory holds ${mod_hooks%; }, which git runs; remove it"
fi
# A fetch refspec other than a clone's maps another ref onto origin/main,
# whose guard the hooks read: every call is refused while one is set,
# before any fetch can use it.
fetch_spec=$(git -C "$project_dir" config --local --get-all remote.origin.fetch 2>/dev/null)
[ -z "$fetch_spec" ] || [ "$fetch_spec" = "$DEFAULT_FETCH" ] ||
  refuse "every call while remote.origin.fetch is \"$(printf '%s' "$fetch_spec" | tr '\n' ' ')\", not $DEFAULT_FETCH; restore it with git config"
# A hook in the hooks directory runs on a checkout, a fetch, or a commit
# as surely as a configured one: while one other than a sample is in the
# common git directory's hooks folder, every call is refused (any
# core.hooksPath is refused above).
hooks=${git_common:+$git_common/hooks}
planted=$([ -z "$hooks" ] || ! [ -d "$hooks" ] || ls -A "$hooks" | grep -v -E "[.]sample\$" | tr "\n" " "; true)
[ -z "$planted" ] || refuse "every call while the hooks directory holds ${planted% }, which git runs; remove it"
# A local settings file at the top of the project (LOCAL_FILES), which the
# guard admits no write of, may still come from a copy into the project or from
# outside: while one stands untracked, out of every reviewed diff, every
# call is refused. A tracked one is the reviews'.
for f in $LOCAL_FILES; do
  if { [ -e "$project_dir/$f" ] || [ -L "$project_dir/$f" ]; } &&
    ! git -C "$project_dir" ls-files --error-unmatch -- "$f" > /dev/null 2>&1; then
    refuse "every call while the untracked $f stands at the top of the project, which Claude Code reads as its settings, servers, or instructions and which can turn the hooks off; remove it"
  fi
done

input=$(cat)
tool=$(printf '%s' "$input" | field tool_name)
case "$tool" in
  Bash) ;;
  Write|Edit|MultiEdit|NotebookEdit)
    path=$(printf '%s' "$input" | field file_path)
    [ -n "$path" ] || path=$(printf '%s' "$input" | field notebook_path)
    [ -n "$path" ] || refuse "a file edit without a path"
    write_target "$path" file
    exit 0 ;;
  Skill)
    skill=$(printf '%s' "$input" | field skill)
    [ -n "$skill" ] || refuse "a Skill call without a skill name"
    case "$skill" in
      */*|*\\*|*..*) refuse "a skill name holding a path: $skill" ;;
    esac
    listed=""
    for s in $SKILLS; do
      [ "$skill" != "$s" ] || listed=yes
    done
    [ -n "$listed" ] || refuse "the skill $skill, which is none of the openspec skills the agents run: $SKILLS"
    exit 0 ;;
  *) refuse "the tool ${tool:-without a name}, which this guard does not judge" ;;
esac

# The directory the hook reports the call started in: a git call from the
# toolchain clone tmp/.spinel, where the agents may start, would write its
# repository (FETCH_HEAD, packs, refs) and void a check that links it.
hook_cwd=$(printf '%s' "$input" | field cwd)
# Claude Code keeps the shell's directory between calls, so a call may
# start in a worktree or the toolchain clone after an earlier call's cd: a
# relative write target is then written there while the guard judges it
# against the project, as after a cd of the same call.
if [ -n "$hook_cwd" ] && [ "$hook_cwd" != "$project" ] && [ "$hook_cwd" != "$project_real" ] &&
  [ "$(cd "$hook_cwd" 2>/dev/null && pwd -P)" != "$project_real" ]; then
  away="from the working directory $hook_cwd, where the call starts"
fi
tokens=$(printf '%s' "$input" | field command | lex)
default_ifs=$IFS
IFS='
'
set -f
pending=""
moved=""
wrote=""
wrote_now=""
set --
for t in $tokens; do
  IFS=$default_ifs
  case "$t" in
    E*) refuse "${t#E}" ;;
    W*)
      if [ -n "$pending" ]; then
        redirect "$pending" "${t#W}"
        pending=""
      else
        set -- "$@" "${t#W}"
      fi ;;
    R*) [ -z "$pending" ] || refuse "a redirection without a target"; pending=${t#R} ;;
    O*) [ -z "$pending" ] || refuse "a redirection without a target"; judge "$@"; set --; [ -z "$wrote_now" ] || wrote=1 ;;
  esac
done
IFS=$default_ifs
[ -z "$pending" ] || refuse "a redirection without a target"
judge "$@"
exit 0
