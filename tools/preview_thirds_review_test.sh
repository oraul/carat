#!/bin/sh
# Tests the wording of the review findings of the preview-thirds change: its plugin-host delta spec
# modifies the footer requirement so that the scenario "The plugin API is 2.21", which the main spec
# reads as 2.23, reads 2.24 beside the added "The plugin API is 2.24". It reads the change's delta spec,
# open or archived. It pins the wording by design, red before the text is fixed.
# Usage: sh tools/preview_thirds_review_test.sh [GROUP...]   with no group, every group runs; groups: spec
# Run from the repository root.
set -u
fail=0

# delta: the change's plugin-host delta spec, open or archived; nothing when there is none.
delta() {
  for f in openspec/changes/preview-thirds/specs/plugin-host/spec.md openspec/changes/archive/*-preview-thirds/specs/plugin-host/spec.md; do
    [ -f "$f" ] && { cat "$f"; return 0; }
  done
  return 0
}

# says WHERE TEXT HAYSTACK: HAYSTACK says TEXT.
says() {
  case $3 in
    *"$2"*) ;;
    *) echo "fail: $1 does not say: $2"; fail=1 ;;
  esac
}

# unsays WHERE TEXT HAYSTACK: HAYSTACK no longer says TEXT.
unsays() {
  case $3 in
    *"$2"*) echo "fail: $1 still says: $2"; fail=1 ;;
  esac
}

# group_spec: the delta spec modifies the footer requirement, whose version scenario then says 2.24 and
# no longer 2.23, since the main spec's scenario would contradict the added 2.24 one.
group_spec() {
  whole=$(delta)
  says "the plugin-host delta spec" "## MODIFIED Requirements" "$whole"
  says "the plugin-host delta spec" "### Requirement: A plugin gives its float a footer" "$whole"
  says "the modified version scenario" "- **THEN** it is 2.24, which holds 2.21's footer, 2.22's diff groups, 2.23's \`side_width\`, and 2.24's \`FloatFrame#step\`, and a plugin written against an older 2.x still loads" "$whole"
  unsays "the plugin-host delta spec" "it is 2.23" "$whole"
}

groups=${*:-spec}
for g in $groups; do
  case $g in
    spec) group_spec ;;
    *) echo "unknown group: $g"; exit 2 ;;
  esac
done
if [ "$fail" -eq 0 ]; then echo "ok   preview thirds review: $groups"; fi
exit "$fail"
