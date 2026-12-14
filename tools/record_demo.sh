#!/bin/sh
# Records the demo of README.md, docs/media/demo.gif: carat opening on a
# copy of its own repository, the file explorer with a folder expanded, a
# Ruby file opened from it, a popup of the real ruby-lsp (the hover
# documentation of a constant and a completion), and the file finder with a
# file found by typing part of its name, driven by scripted keys and fixed
# pauses, so it can be recorded again after a change of the look.
#
# Usage: sh tools/record_demo.sh [OUT]   OUT defaults to docs/media/demo.gif
#   DEMO_LSP_WAIT=SECONDS   the time ruby-lsp gets to index the copy before
#       the popups (default 20); the wait is cut from the recording, so the
#       popups show at once
#   DEMO_CAST=FILE   keeps the asciicast of the recording at FILE
#
# By hand only, never in a test, a make target, a stage, or CI: the language
# server in the demo is the user's own ruby-lsp, run on the machine's CRuby
# outside this repository and started by carat itself as its configured Ruby
# language server (language.ruby.lsp); carat needs no Ruby interpreter to
# build or to run. The script refuses, with "refused:" and a reason on the
# standard error, exit status 1, and records nothing, when ruby-lsp or agg
# is not on the PATH or build/bin/carat is not built (make build). It
# starts no other process than carat, its language server, and a tmux
# server of its own, which it ends.
#
# How: the repository's HEAD is copied to a directory named carat, in a
# home directory of its own, on a branch named main, so no frame shows a
# user name, a host name, or a path but the repository's own. carat runs
# in a tmux pane of 110 by 32 cells with the default theme; the script
# sends the keys, and every 0.2 seconds takes the pane as text with its
# colors. Each change of the pane is one event of an asciicast, its time
# counted by the script, not read from the clock, so the pauses are fixed;
# agg renders the cast to a GIF with a palette of the theme. A GIF over its
# budget of 4,194,304 bytes is shrunk by ffmpeg when it is on the PATH.
set -u

refuse() {
  echo "refused: $1" >&2
  exit 1
}

case $0 in
  */*) here=${0%/*} ;;
  *) here=. ;;
esac
root=$(cd "$here/.." && pwd) || refuse "the repository root is not found"

# The refusals come first and read nothing but the PATH and the file system,
# so a machine without the tools records nothing.
command -v ruby-lsp > /dev/null 2>&1 ||
  refuse "ruby-lsp is not on the PATH: the demo shows the real ruby-lsp popup, so nothing is recorded without it"
command -v agg > /dev/null 2>&1 ||
  refuse "the renderer agg is not on the PATH, so no GIF can be made from the recording"
[ -x "$root/build/bin/carat" ] ||
  refuse "build/bin/carat is not built: run make build first"
for tool in tmux git tar sed awk cmp mktemp sleep head wc tr cp mkdir id uname env; do
  command -v "$tool" > /dev/null 2>&1 || refuse "$tool is not on the PATH"
done

out=${1:-docs/media/demo.gif}
case $out in
  /*) ;;
  *) out=$root/$out ;;
esac

COLS=110
ROWS=32
TICK=0.2
PER_SECOND=5
BUDGET=4194304
LSP_WAIT=${DEMO_LSP_WAIT:-20}
FONT="DejaVu Sans Mono"
# The background and text of carat-dark, then the 16 colors of a terminal
# palette in its warm tones, for the cells that name no color of their own.
THEME="1f1c19,ded6ca,1f1c19,c8604f,7fa65a,d9a441,6f9bbd,a58cbf,6fb3b0,ded6ca,55493f,e07a6a,95bb70,e8b95a,88b1d2,bba3d2,88c8c5,f3ece2"

work=$(mktemp -d "${TMPDIR:-/tmp}/carat-demo.XXXXXX") || refuse "no temporary directory"
sock=carat-demo-$$
sess=demo
home=$work/home
proj=$home/carat

tm() {
  tmux -L "$sock" "$@"
}

# cleanup: quits carat, which ends its language server, waits for the pane
# to close, ends the tmux server, and removes the directory.
cleanup() {
  if tm has-session -t "$sess" > /dev/null 2>&1; then
    tm send-keys -t "$sess" Escape > /dev/null 2>&1
    tm send-keys -t "$sess" ':qa!' Enter > /dev/null 2>&1
    i=0
    while [ "$i" -lt 20 ] && tm has-session -t "$sess" > /dev/null 2>&1; do
      sleep 0.25
      i=$((i + 1))
    done
    tm kill-server > /dev/null 2>&1
  fi
  rm -rf "$work"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# The copy of the repository: HEAD only, on a branch named main, in a
# directory named carat, with a user file that trusts it, so carat starts
# the language server on its own.
mkdir -p "$proj" "$home/.config/carat" || refuse "cannot make the demo directory"
git -C "$root" archive HEAD | tar -x -C "$proj"
[ -f "$proj/Makefile" ] || refuse "cannot copy the repository"
printf 'language.trusted_roots ~/carat\n' > "$home/.config/carat/caratrc"
(
  cd "$proj" &&
    export HOME="$home" GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=carat GIT_AUTHOR_EMAIL= GIT_COMMITTER_NAME=carat GIT_COMMITTER_EMAIL= &&
    git init -q -b main &&
    git add -A &&
    git -c commit.gpgsign=false commit -q -m demo
) > /dev/null 2>&1 || refuse "cannot make the demo repository"

cat > "$work/tmux.conf" << CONF
set -g status off
set -g escape-time 0
set -g history-limit 100
set -g default-terminal xterm-256color
CONF

unset TMUX
tm -f "$work/tmux.conf" new-session -d -s "$sess" -x "$COLS" -y "$ROWS" -c "$proj" \
  "exec env -u NO_COLOR HOME='$home' TERM=xterm-256color COLORTERM=truecolor LC_ALL=C.UTF-8 '$root/build/bin/carat'" ||
  refuse "tmux cannot start carat"

# The recording: ms is the virtual clock, in milliseconds, moved by tick
# only; esc is the escape character a frame is written with.
ms=0
esc=$(printf '\033')
: > "$work/events"
rm -f "$work/last"

# emit: the pane in $work/now (32 rows, then the cursor's column, row, and
# visibility) as one event of the cast: clear the screen, draw the rows,
# put the cursor back.
emit() {
  set -- $(sed -n 33p "$work/now")
  col=$1 row=$2 shown=$3
  body=$(sed -n 1,32p "$work/now" |
    sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e "s/$esc/\\\\u001b/g" |
    awk '{ printf "%s%s", (NR > 1 ? "\\r\\n" : ""), $0 }')
  if [ "$shown" = 1 ]; then cursor='\u001b[?25h'; else cursor='\u001b[?25l'; fi
  printf '[%d.%03d, "o", "\\u001b[0m\\u001b[H\\u001b[2J%s\\u001b[0m\\u001b[%d;%dH%s"]\n' \
    $((ms / 1000)) $((ms % 1000)) "$body" $((row + 1)) $((col + 1)) "$cursor" >> "$work/events"
}

# snap: takes the pane, and writes an event when it is not the last one.
snap() {
  tm capture-pane -p -e -N -t "$sess" > "$work/now" 2> /dev/null || return 0
  tm display-message -p -t "$sess" '#{cursor_x} #{cursor_y} #{cursor_flag}' >> "$work/now" 2> /dev/null
  if [ ! -f "$work/last" ] || ! cmp -s "$work/now" "$work/last"; then
    emit
    cp "$work/now" "$work/last"
  fi
}

tick() {
  sleep "$TICK"
  ms=$((ms + 200))
  snap
}

# hold SECONDS: stands still for whole seconds, the pane taken every tick.
hold() {
  n=$(($1 * PER_SECOND))
  while [ "$n" -gt 0 ]; do
    tick
    n=$((n - 1))
  done
}

# settle SECONDS: waits and records nothing, the clock not moving, so a
# server's indexing is cut from the demo.
settle() {
  sleep "$1"
  snap
}

# press KEY...: each a tmux key name (Enter, Escape, Space, C-p), one tick
# after each.
press() {
  for k in "$@"; do
    tm send-keys -t "$sess" "$k"
    tick
  done
}

# typed TEXT: the characters one by one, one tick after each, as a person
# types.
typed() {
  s=$1
  while [ -n "$s" ]; do
    c=${s%"${s#?}"}
    s=${s#?}
    tm send-keys -t "$sess" -l -- "$c"
    tick
  done
}

# The script of the demo, in the order of the user's request.
snap
# 1. carat opens on the project: the start screen.
hold 4
# 2. The leader key, paused so the hint lists the groups, then the
#    explorer.
press Space
hold 2
press e
hold 2
# 3. A folder expanded, then the folder below it, and a Ruby file opened
#    from the tree.
typed gg
typed /carat
press Enter
press l
hold 2
typed /domain
press Enter
press l
hold 2
typed /trusted_roots
press Enter
hold 1
press l
hold 2
press C-w
press l
hold 1
# 4. The popup of ruby-lsp: the server starts with the file and indexes
#    the copy while the recording waits, then the hover documentation of
#    a constant, then a completion.
settle "$LSP_WAIT"
typed /RootWord.root
press Enter
hold 1
press K
hold 6
press Escape
hold 1
press o
typed Root
hold 4
press Escape
press Escape
typed u
hold 1
# 5. The file finder, and a file found by typing part of its name.
press C-p
hold 2
typed explorer
hold 3
press Enter
hold 4

# The cast: the header, then the events.
cast=$work/demo.cast
printf '{"version": 2, "width": %d, "height": %d, "env": {"TERM": "xterm-256color"}}\n' "$COLS" "$ROWS" > "$cast"
cat "$work/events" >> "$cast"
[ -n "${DEMO_CAST:-}" ] && cp "$cast" "$DEMO_CAST"

# No frame shows a user name, a host name, or a path of this machine, and
# the text of the frames passes the scanner of forbidden text.
for word in "$HOME" "$root" "$work" "$(id -un)" "$(uname -n)"; do
  case $word in
    ??????*) ;;
    *) continue ;;
  esac
  ! grep -q -F -e "$word" "$cast" || refuse "a frame shows a path or a name of this machine"
done
sh "$root/tools/scan_text.sh" "$cast" > /dev/null || refuse "a frame holds text the rules forbid; sh tools/scan_text.sh shows where"

gif=$work/demo.gif
agg --theme "$THEME" --font-family "$FONT" --font-size 14 --fps-cap 10 \
  --idle-time-limit 10 --last-frame-duration 3 "$cast" "$gif" > "$work/agg.log" 2>&1 ||
  {
    cat "$work/agg.log" >&2
    refuse "agg failed"
  }
[ "$(head -c 6 "$gif")" = GIF89a ] || refuse "agg wrote no GIF89a file"

size=$(wc -c < "$gif")
size=$((size))
if [ "$size" -gt "$BUDGET" ]; then
  command -v ffmpeg > /dev/null 2>&1 ||
    refuse "the GIF is $size bytes, over $BUDGET, and ffmpeg is not on the PATH to shrink it"
  ffmpeg -v error -y -i "$gif" \
    -vf "fps=8,scale=iw*3/4:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=none" \
    "$work/small.gif" || refuse "ffmpeg failed to shrink the GIF"
  gif=$work/small.gif
  size=$(wc -c < "$gif")
  size=$((size))
  [ "$size" -le "$BUDGET" ] || refuse "the GIF is $size bytes, over $BUDGET, after ffmpeg"
fi

mkdir -p "${out%/*}" || refuse "cannot make the directory of $out"
cp "$gif" "$out" || refuse "cannot write $out"
echo "recorded: $out, $size bytes, $((ms / 1000)) seconds"
