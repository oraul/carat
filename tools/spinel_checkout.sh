#!/bin/sh
# Fetches REF of the Spinel repository into SRC and checks it out, detached
# (the checkout step of make toolchain and make spinel-header).
# Usage: sh tools/spinel_checkout.sh SRC REF
# SRC is a git repository whose origin is the Spinel repository: the Makefile
# makes it, on the one line that holds the clone address, which the no-URL
# rule allows nowhere else.
#
# SRC is shared: the workflow gives every delivery's worktree the same
# checkout, so a stage can write its configuration or its hooks, which the
# next fetch or checkout would run. The script reads no global or system git
# configuration, and refuses a SRC whose own configuration sets a key of
# RISKY_CONFIG (tools/rules.sh) or whose hooks directory holds a hook.
set -eu

if [ $# -ne 2 ]; then
  echo "usage: sh tools/spinel_checkout.sh SRC REF" >&2
  exit 2
fi
src=$1
ref=$2
here=$(cd "$(dirname "$0")" && pwd)
. "$here/rules.sh"

GIT_CONFIG_GLOBAL=/dev/null
GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM

if [ ! -d "$src/.git" ]; then
  echo "spinel_checkout: $src is no git repository; make creates it" >&2
  exit 2
fi

keys=$(git -C "$src" config --local --name-only --list 2>/dev/null | grep -i -E "$RISKY_CONFIG" | sort -u | tr '\n' ' ' || true)
if [ -n "$keys" ]; then
  echo "spinel_checkout: the configuration of $src sets ${keys% }, which runs a command or redirects origin; remove it from $src/.git/config" >&2
  exit 1
fi
hooks=
if [ -d "$src/.git/hooks" ]; then
  hooks=$(ls -A "$src/.git/hooks" | grep -v -E '[.]sample$' | tr '\n' ' ' || true)
fi
if [ -n "$hooks" ]; then
  echo "spinel_checkout: the hooks directory of $src holds ${hooks% }, which git runs on a checkout; remove it" >&2
  exit 1
fi

git -C "$src" fetch --depth 1 origin "$ref"
git -C "$src" checkout -q --detach FETCH_HEAD
