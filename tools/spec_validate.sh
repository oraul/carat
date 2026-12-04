#!/bin/sh
# make spec-validate: strict OpenSpec validation of every change and spec,
# then of each active change as its archive would leave the specs. Each
# change is archived in a copy of openspec/ under build/spec-preview/NAME/
# and the copy validated strictly, so a spec that only the archive's merge
# makes invalid (a modified requirement over OpenSpec's length limit, which
# the change's own validation does not check) fails before the reviews, not
# at the package step. The real openspec/ is never written;
# build/spec-preview is emptied once per run, and the preview of every
# failed change is kept in its own directory for reading. A symbolic link
# under openspec/, which cp -R keeps and the preview's archive would write
# through to a file outside the copy, fails the run before any validation.
#
# Usage: sh tools/spec_validate.sh (from the top of the work tree)
# Environment: the command is npx of OpenSpec at the exact version
# OPENSPEC_PACKAGE of the Makefile in the current directory pins, never a
# tag the registry moves; the script holds no copy of the version.
# OPENSPEC_CMD names another command only when OPENSPEC_STUB is
# tools-test, which the tools test sets for its stub; anywhere else a
# value left in the environment is ignored with a word, so a leftover
# value never runs by accident in place of the pinned command. The marker
# protects against a leftover value only, not one planted with its marker
# beside it: whoever can set both variables of the environment can run a
# command, as whoever can set PATH can.
set -u

export OPENSPEC_TELEMETRY=0
openspec=
if [ -n "${OPENSPEC_CMD:-}" ]; then
  if [ "${OPENSPEC_STUB:-}" = tools-test ]; then
    openspec=$OPENSPEC_CMD
  else
    echo "spec-validate: OPENSPEC_CMD is ignored outside the tools test; the pinned command runs" >&2
  fi
fi
if [ -z "$openspec" ]; then
  package=$(sed -n 's/^OPENSPEC_PACKAGE := //p' Makefile 2> /dev/null | head -n 1)
  case "$package" in
    *[!A-Za-z0-9@/.-]* | @fission-ai/openspec@*[!0-9.]*) package= ;;
    @fission-ai/openspec@[0-9]*.[0-9]*.[0-9]*) ;;
    *) package= ;;
  esac
  if [ -z "$package" ]; then
    echo "spec-validate: no OPENSPEC_PACKAGE line in Makefile naming OpenSpec at an exact version; run it from the top of the work tree" >&2
    exit 1
  fi
  openspec="npx -y $package"
fi
previews=$(pwd)/build/spec-preview
failed=0

links=$(find openspec -type l | sort | tr '\n' ' ')
if [ -n "$links" ]; then
  echo "spec-validate: openspec/ holds the symbolic link(s) ${links% }, through which the preview's archive would write outside build/spec-preview; remove them"
  exit 1
fi
rm -rf "$previews"
$openspec validate --all --strict --no-interactive || failed=1
for dir in openspec/changes/*/; do
  name=$(basename "$dir")
  [ -d "$dir" ] && [ "$name" != archive ] || continue
  preview=$previews/$name
  mkdir -p "$preview"
  cp -R openspec "$preview/openspec"
  set -- archive "$name" -y
  ! grep -q -E '^skip_specs:[[:space:]]*true' "$dir.openspec.yaml" 2>/dev/null || set -- "$@" --skip-specs
  if (cd "$preview" && $openspec "$@" > archive.log 2>&1 &&
    $openspec validate --all --strict --no-interactive); then
    echo "spec-validate: $name as archived passes strict validation"
  else
    cat "$preview/archive.log"
    echo "spec-validate: the specs that archiving $name leaves fail strict validation; the preview is in build/spec-preview/$name"
    failed=1
  fi
done
exit $failed
