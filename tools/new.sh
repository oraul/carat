#!/bin/sh
# The generators behind make new-use-case, new-action, new-ex-command,
# new-test, and new-plugin: each writes the file of one kind in the shape
# of its golden example in docs/examples.md, with its inline RBS
# signatures, and wires it into every place the checks read, so the tree
# compiles and passes lint and the tests at once and the author fills in
# the behavior. Shell and awk only; no Ruby interpreter runs. Every name,
# file, and anchor line is checked before anything is written, so a refusal
# leaves the tree as it was.
#
# Usage: sh tools/new.sh KIND ARGS
#   use-case NAME GROUP [DIR]  carat/use_cases/[DIR/]NAME.rb, its require in
#                              carat.rb, an entry in map group GROUP
#   action NAME ACTION [GROUP] carat/use_cases/actions/NAME_handler.rb for the
#                              action ACTION, its requires and registration,
#                              its docs/actions.md row, an entry in GROUP
#                              (Dispatch and key handling)
#   ex-command NAME SPEC [GROUP]
#                              carat/use_cases/ex/NAME_command_handler.rb for
#                              the Vim name SPEC (sor[t]), its requires and
#                              registration, its docs/compatibility.md row,
#                              an entry in GROUP (Ex commands and files)
#   test NAME GROUP            test/NAME.rb with a table, its snapshot, its
#                              lines of the shard of test/runner with the
#                              fewest tests (tools/shards.sh pick), its row
#                              of tools/load_budget.txt, and an entry in GROUP
#   plugin NAME [GROUP]        carat/plugins/NAME/plugin.rb, its
#                              config/plugins.caratrc and enabled lines, its
#                              docs/actions.md row, an entry in GROUP, or in a
#                              group of its own in the Plugins layer when none
#                              is named; make new-plugin then runs make
#                              gen-config
#
# GROUP is the name of a context group of docs/codebase-map.md, the text of
# its ### heading, as "Window tests"; quote it.
# NAME is snake_case. NEW_ROOT names the tree to write into (default this
# repository); tools/tools_test.sh points it at a copy.
set -u

here=$(cd "$(dirname "$0")" && pwd)
root=${NEW_ROOT:-$(cd "$here/.." && pwd)}
cd "$root" || exit 2
MAP=docs/codebase-map.md
ASSEMBLY=carat/adapters/editor_assembly.rb
BUDGET=tools/load_budget.txt

die() {
  echo "new: $*" >&2
  exit 2
}

usage() {
  sed -n '/^# Usage:/,/^# NAME is/p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

# camel NAME: snake_case to CamelCase.
camel() {
  printf '%s\n' "$1" | awk -F_ '{ for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2); print "" }'
}

check_name() {
  printf '%s\n' "$1" | grep -q -E '^[a-z][a-z0-9]*(_[a-z0-9]+)*$' ||
    die "NAME must be snake_case, as split_window: '$1'"
}

absent() {
  [ ! -e "$1" ] || die "$1 exists; pick another NAME"
}

# anchor FILE TEXT: FILE has a line containing TEXT, the place an insertion
# goes next to.
anchor() {
  grep -q -F -- "$2" "$1" || die "$1 has no line containing '$2' to insert next to; update tools/new.sh"
}

# group_last GROUP: the line number of the last entry of the map group
# GROUP, the last "- " line before the next heading; nothing when it has none.
group_last() {
  GROUP=$1 awk 'BEGIN { head = "### " ENVIRON["GROUP"] }
    $0 == head { on = 1; next }
    on && /^#/ { exit }
    on && /^- / { n = NR }
    END { if (n) print n }' "$MAP"
}

check_group() {
  grep -q -x -F -- "### $1" "$MAP" || die "$MAP has no group $1; GROUP is the text of a ### heading"
  [ -n "$(group_last "$1")" ] || die "group $1 of $MAP has no entry to add after"
}

# put_after FILE LINE TEXT: TEXT as the line after line LINE (0: first).
put_after() {
  AT=$2 TEXT=$3 awk 'BEGIN { at = ENVIRON["AT"] + 0; text = ENVIRON["TEXT"] }
    NR == 1 && at == 0 { print text }
    { print }
    NR == at { print text }' "$1" > "$1.new" && mv "$1.new" "$1"
}

# before FILE ANCHOR TEXT: TEXT before the first line containing ANCHOR.
before() {
  n=$(grep -n -F -- "$2" "$1" | head -1 | cut -d: -f1)
  put_after "$1" $((n - 1)) "$3"
}

# after FILE ANCHOR TEXT: TEXT after the last line containing ANCHOR.
after() {
  n=$(grep -n -F -- "$2" "$1" | tail -1 | cut -d: -f1)
  put_after "$1" "$n" "$3"
}

# sorted FILE REGEX KEY TEXT: TEXT before the first line matching REGEX
# whose first double-quoted string sorts after KEY, else after the last.
sorted() {
  n=$(RE=$2 KEY=$3 LC_ALL=C awk 'BEGIN { re = ENVIRON["RE"]; key = ENVIRON["KEY"] }
    $0 ~ re { split($0, q, "\""); last = NR; if (!first && q[2] > key) first = NR }
    END { print first ? first - 1 : last }' "$1")
  put_after "$1" "$n" "$4"
}

# map_file GROUP PATH [NAMES]: an entry for PATH after the last entry of the
# group, with the class NAMES (code spans) after a colon.
map_file() {
  n=$(group_last "$1")
  [ -n "$n" ] || die "group $1 of $MAP has no entry to add after"
  put_after "$MAP" "$n" "- \`$2\`${3:+: $3}"
}

# layer_end LAYER: the line number of the heading that ends the layer LAYER,
# the next "## " line; nothing when the layer is absent or the last one.
layer_end() {
  LAYER=$1 awk 'BEGIN { head = "## " ENVIRON["LAYER"] }
    $0 == head { on = 1; next }
    on && /^## / { print NR; exit }' "$MAP"
}

# fill NAME=VALUE...: standard input with each @NAME@ replaced.
fill() {
  script=""
  for pair in "$@"; do
    script="$script s|@${pair%%=*}@|${pair#*=}|g;"
  done
  sed "$script"
}

# ------------------------------------------------------------------ kinds

use_case() {
  name=$1 group=$2 dir=${3:-}
  check_name "$name"
  check_group "$group"
  [ -z "$dir" ] || check_name "$dir"
  path=carat/use_cases/${dir:+$dir/}$name.rb
  absent "$path"
  anchor carat.rb 'require_relative "carat/use_cases/actions/action_handler"'
  class=$(camel "$name")
  up=../ outcome=outcome
  [ -z "$dir" ] || { up=../../ outcome=../outcome; }
  mkdir -p "$(dirname "$path")" && fill CLASS="$class" UP="$up" OUTCOME="$outcome" > "$path" <<'EOF' || die "cannot write $path"
require_relative "@UP@domain/editor_state"
require_relative "@UP@domain/command"
require_relative "@OUTCOME@"

module Carat
  module UseCases
    # TODO: what @CLASS@ does, in the editor's terms: the keys or command
    # that run it and the state it leaves. A collaborator is a required
    # keyword of initialize with a reader, as SplitWindow's are.
    class @CLASS@
      #: (Domain::EditorState, Domain::Command) -> Outcome
      def call(state, command)
        Outcome.none
      end
    end
  end
end
EOF
  before carat.rb 'require_relative "carat/use_cases/actions/action_handler"' "require_relative \"${path%.rb}\""
  map_file "$group" "$path" "\`$class\`"
  echo "wrote $path; required it in carat.rb; listed it in group $group of $MAP"
  echo "next: build it in EditorAssembly and hand it to the handler that calls it; test it (make new-test)"
}

action() {
  name=$1 action=$2 group=${3:-Dispatch and key handling}
  check_name "$name"
  check_group "$group"
  printf '%s\n' "$action" | grep -q -E '^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$' ||
    die "ACTION must be dotted snake_case, as window.equalize: '$action'"
  case "$action" in plugin.*) die "a plugin action is declared in its manifest (make new-plugin)" ;; esac
  ! grep -q -F "\`$action\`" docs/actions.md || die "docs/actions.md already lists $action"
  path=carat/use_cases/actions/${name}_handler.rb
  absent "$path"
  anchor carat.rb 'require_relative "carat/use_cases/actions/plugin_action_handler"'
  anchor "$ASSEMBLY" 'require_relative "../use_cases/actions/plugin_action_handler"'
  anchor "$ASSEMBLY" 'UseCases::PluginActionHandler.register(@actions'
  anchor docs/actions.md '## Implemented'
  class=$(camel "$name")Handler
  mkdir -p "$(dirname "$path")" && fill CLASS="$class" ACTION="$action" > "$path" <<'EOF' || die "cannot write $path"
require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../outcome"
require_relative "action_handler"
require_relative "action_table"

module Carat
  module UseCases
    # TODO: what @ACTION@ does. A handler that runs a use case takes it as
    # a required keyword, as TabHandler does, and register passes it on.
    class @CLASS@ < ActionHandler
      #: () -> void
      def initialize
        super(kind: :action, repeat: false)
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::Command
      def call(state, command)
        Outcome.success("Not implemented: @ACTION@")
      end

      #: (ActionTable) -> void
      def self.register(table)
        table.register("@ACTION@", @CLASS@.new, "TODO: short description")
      end
    end
  end
end
EOF
  before carat.rb 'require_relative "carat/use_cases/actions/plugin_action_handler"' "require_relative \"${path%.rb}\""
  before "$ASSEMBLY" 'require_relative "../use_cases/actions/plugin_action_handler"' "require_relative \"../use_cases/actions/${name}_handler\""
  before "$ASSEMBLY" 'UseCases::PluginActionHandler.register(@actions' "        UseCases::$class.register(@actions)"
  n=$(awk '/^## Implemented/ { on = 1; next } on && /^## / { exit } on && /^\| `/ { n = NR } END { print n }' docs/actions.md)
  put_after docs/actions.md "$n" "| \`$action\` | normal | TODO: the effect |"
  map_file "$group" "$path" "\`$class\`"
  echo "wrote $path; required and registered it; listed $action in docs/actions.md and the handler in group $group of $MAP"
  echo "next: bind it with keymap.<mode> <keys> $action in config/default.caratrc and run make gen-config; fill in its docs/actions.md row; write the behavior and its test"
}

ex_command() {
  name=$1 spec=$2 group=${3:-Ex commands and files}
  check_name "$name"
  check_group "$group"
  printf '%s\n' "$spec" | grep -q -E '^[a-z]+(\[[a-z]+\])?$' ||
    die "SPEC must be a Vim name, as sor[t] or new: '$spec'"
  full=$(printf '%s' "$spec" | tr -d '[]')
  ! grep -q -E "\`:$full( |\`|\[)|\`:$(printf '%s' "$spec" | sed 's/\[.*//')\[" docs/compatibility.md ||
    die "docs/compatibility.md already lists :$spec"
  path=carat/use_cases/ex/${name}_command_handler.rb
  absent "$path"
  anchor carat.rb 'require_relative "carat/use_cases/ex/plugin_command_handler"'
  anchor "$ASSEMBLY" 'require_relative "../use_cases/ex/plugin_command_handler"'
  anchor "$ASSEMBLY" 'UseCases::PluginCommandHandler.register(@commands'
  anchor docs/compatibility.md '| unknown |'
  class=$(camel "$name")CommandHandler
  mkdir -p "$(dirname "$path")" && fill CLASS="$class" SPEC="$spec" FULL="$full" > "$path" <<'EOF' || die "cannot write $path"
require_relative "../../domain/editor_state"
require_relative "../outcome"
require_relative "ex_handler"
require_relative "ex_table"

module Carat
  module UseCases
    # TODO: what :@FULL@ does and the messages it reports, as Neovim does.
    class @CLASS@ < ExHandler
      #: (spec: String) -> void
      def initialize(spec:)
        super(spec: spec)
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::ExCommand
      def call(state, command)
        Outcome.success("Not implemented: :@FULL@")
      end

      # Registers :@FULL@ in the order of docs/compatibility.md, which is
      # its precedence, with the description the command palette shows; a
      # handler that runs a use case takes it as a required keyword here and
      # in initialize.
      #: (ExTable) -> void
      def self.register(table)
        table.register(@CLASS@.new(spec: "@SPEC@"), "TODO: short description")
      end
    end
  end
end
EOF
  before carat.rb 'require_relative "carat/use_cases/ex/plugin_command_handler"' "require_relative \"${path%.rb}\""
  before "$ASSEMBLY" 'require_relative "../use_cases/ex/plugin_command_handler"' "require_relative \"../use_cases/ex/${name}_command_handler\""
  before "$ASSEMBLY" 'UseCases::PluginCommandHandler.register(@commands' "        UseCases::$class.register(@commands)"
  before docs/compatibility.md '| unknown |' "| \`:$spec\` | TODO: the behavior | \`Not implemented: :$full\` | \`use_cases_ex\` |"
  map_file "$group" "$path" "\`$class\`"
  echo "wrote $path; required and registered it last before the plugin commands; added its docs/compatibility.md row before unknown; listed it in group $group of $MAP"
  echo "next: move its registration and its row to Vim's precedence when another command shares its abbreviation; write the behavior and a table-driven test"
}

# budget_row PATH: the row of the program PATH in the budget file, the
# figure of files it loads now, after the last row that sorts before it.
budget_row() {
  n=$(LOAD_BUDGET_ROOT="$root" sh "$here/load_budget.sh" count "$1") || die "cannot count the files $1 loads"
  ROW="$1 $n" LC_ALL=C awk 'BEGIN { row = ENVIRON["ROW"]; split(row, r, " ") }
    /^#/ { print; next }
    !done && $1 > r[1] { print row; done = 1 }
    { print }
    END { if (!done) print row }' "$BUDGET" > "$BUDGET.new" && mv "$BUDGET.new" "$BUDGET"
}

test_program() {
  name=$1 group=$2
  check_name "$name"
  check_group "$group"
  path=test/$name.rb
  absent "$path"
  absent "$path.expected"
  ! SHARDS_ROOT="$root" sh "$here/shards.sh" list | awk -v n="$name" '$2 == n { found = 1 } END { exit !found }' || die "a shard of test/runner already runs $name"
  [ -f "$BUDGET" ] || die "$BUDGET does not exist; update tools/new.sh"
  ! grep -q "^$path " "$BUDGET" || die "$BUDGET already has a row for $path"
  shard=$(SHARDS_ROOT="$root" sh "$here/shards.sh" pick) || die "test/runner holds no shard to add $name to"
  anchor "$shard" 'require_relative "../'
  anchor "$shard" 'when "'
  module=$(camel "$name")Test
  mkdir -p "$(dirname "$path")" && fill MODULE="$module" NAME="$name" > "$path" <<'EOF' || die "cannot write $path"
require_relative "../carat/testing"

# A test requires only the files of the names it uses, as carat/domain/buffer
# for Domain::Buffer, never carat.rb or carat/test_support.rb: Spinel analyzes
# every method of every file a program loads, so the analysis follows them,
# and tools/load_budget.txt holds this program's figure of files, which it
# only ever tightens (docs/conventions.md).
#
# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module @MODULE@
  # A typed helper: a table value is untyped, and an untyped argument
  # widens the library method it reaches for every test, so the block
  # converts it before the call (docs/spinel-notes.md).
  #: (String) -> Integer
  def self.length_of(text)
    text.to_s.length
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("@NAME@")

    # Rows are [label, input, expected]. TODO: the rows of the behavior
    # under test; then make snapshots and review the diff.
    t.table([
      ["an empty line has no characters", "", 0],
      ["a word counts its characters", "abc", 3]
    ]) do |text|
      length_of(text.to_s)
    end

    t.finish
  end
end

@MODULE@.main if __FILE__ == $0
EOF
  fill NAME="$name" > "$path.expected" <<'EOF'
ok   an empty line has no characters
ok   a word counts its characters
@NAME@: 2 passed, 0 failed
EOF
  sorted "$shard" '^require_relative "\.\./' "../$name" "require_relative \"../$name\""
  sorted "$shard" '^ *when "' "$name" "    when \"$name\" then $module.main"
  budget_row "$path"
  map_file "$group" "$path"
  echo "wrote $path and its snapshot; added its lines of $shard and its row of $BUDGET; listed it in group $group of $MAP"
  echo "next: replace the rows, require the files the names you use need and run sh tools/load_budget.sh check (tighten the row to the figure it prints), run make test-one T=$path, then make snapshots and review the diff"
}

# entry_uses_add GROUP: GROUP in the "Uses:" line of the Entry points group
# in sorted order, unless it is there: the generated plugin registry lives in
# that group and requires the plugin, an edge lint reads.
entry_uses_add() {
  GROUP=$1 LC_ALL=C awk 'BEGIN { g = ENVIRON["GROUP"] }
    $0 == "### Entry points" { on = 1 }
    on && /^Uses: / {
      on = 0
      n = split(substr($0, 7), names, ", ")
      out = ""
      done = 0
      for (i = 1; i <= n; i++) {
        if (names[i] == g) done = 1
        if (!done && names[i] > g) { out = out (out == "" ? "" : ", ") g; done = 1 }
        out = out (out == "" ? "" : ", ") names[i]
      }
      if (!done) out = out (out == "" ? "" : ", ") g
      print "Uses: " out
      next
    }
    { print }' "$MAP" > "$MAP.new" && mv "$MAP.new" "$MAP"
}

plugin() {
  name=$1 group=${2:-}
  check_name "$name"
  class=$(camel "$name")
  if [ -n "$group" ]; then
    check_group "$group"
  else
    group="$class plugin"
    ! grep -q -x -F -- "### $group" "$MAP" || die "$MAP already has the group $group; name it as GROUP or pick another NAME"
    [ -n "$(layer_end Plugins)" ] || die "$MAP has no layer Plugins followed by another layer to put the group in"
  fi
  awk '$0 == "### Entry points" { on = 1; next } on && /^#/ { exit } on && /^Uses: / { found = 1 } END { exit !found }' "$MAP" ||
    die "$MAP has no Uses: line under Entry points to name the plugin's group in"
  dir=carat/plugins/$name
  path=$dir/plugin.rb
  absent "$dir"
  ! grep -q -E "^plugin\.$name( |\.)" config/plugins.caratrc config/default.caratrc ||
    die "config/ already names plugin.$name"
  anchor config/plugins.caratrc 'plugin.'
  anchor config/default.caratrc 'plugin.'
  anchor docs/actions.md '## Plugins'
  mkdir -p "$(dirname "$path")" && fill CLASS="$class" NAME="$name" > "$path" <<'EOF' || die "cannot write $path"
require_relative "../../plugin_api"

module Carat
  module Plugins
    module @CLASS@
      # TODO: what the plugin adds, in the editor's terms. It requires only
      # the plugin API and files in its own directory (docs/plugins.md).
      class Plugin < Carat::PluginApi::Plugin
        NAME = "@NAME@"
        RUN = "plugin.@NAME@.run"

        # @rbs @host: Carat::PluginApi::Host?

        #: () -> void
        def initialize
          @host = nil
        end

        # Returns the manifest: default bindings and options are
        # configuration lines here, so the user's configuration wins.
        #: () -> Carat::PluginApi::Manifest
        def manifest
          Carat::PluginApi::Manifest.new(name: NAME, version: "0.1.0", api_version: Carat::PluginApi::VERSION, actions: { "plugin.@NAME@.run" => "TODO: what the action does" }, commands: {}, bindings: [], events: [], options: [], option_types: {}, filetypes: [])
        end

        # Called once, on the plugin's first trigger, never at startup: the
        # first run of an action it declares (a key bound to it included),
        # of an ex command it declares, or the first buffer of a filetype it
        # declares; with none of those, the first idle after the first
        # frame. Events arrive only from then on, so read here the state
        # the plugin needs (host.read_buffer(0) and the like) instead of
        # waiting for an event that came before (docs/plugins.md).
        #: (Carat::PluginApi::Host) -> void
        def activate(host)
          @host = host
        end

        #: () -> void
        def deactivate
          @host = nil
        end

        #: (String, Carat::PluginApi::Context) -> void
        def on_action(name, context)
          host = @host
          return if host.nil?
          host.message("Not implemented: #{name}", false) if name == RUN
          nil
        end
      end
    end
  end
end
EOF
  after config/plugins.caratrc 'plugin.' "plugin.$name $name/plugin Carat::Plugins::$class::Plugin"
  n=$(grep -n '^plugin\.' config/default.caratrc | tail -1 | cut -d: -f1)
  put_after config/default.caratrc "$n" "plugin.$name.enabled true"
  n=$(awk '/^## Plugins/ { on = 1; next } on && /^## / { exit } on && /^\| `/ { n = NR } END { print n }' docs/actions.md)
  [ -n "$n" ] || n=$(grep -n '^## Plugins' docs/actions.md | cut -d: -f1)
  put_after docs/actions.md "$n" "| \`plugin.$name.run\` | \`$name\` | none | TODO: the effect |"
  if grep -q -x -F -- "### $group" "$MAP"; then
    map_file "$group" "$path" "\`$class::Plugin\`"
  else
    n=$(layer_end Plugins)
    put_after "$MAP" $((n - 1)) "### $group

Belongs: TODO: what the plugin adds.

Stays out: anything outside its own directory but the plugin API.

Uses: Plugin contract

Rules: \`docs/architecture.md\`, Plugins.

- \`$path\`: \`$class::Plugin\`
"
  fi
  entry_uses_add "$group"
  echo "wrote $path; listed it in config/plugins.caratrc, enabled it in config/default.caratrc, added plugin.$name.run to docs/actions.md, listed it in group $group of $MAP and in the Uses: line of Entry points"
  echo "next: make gen-config (make new-plugin runs it); declare bindings and options in the manifest and write the Belongs: and Stays out: lines of its group; test it (make new-test)"
}

[ $# -ge 2 ] || usage
kind=$1
shift
case "$kind" in
  use-case) [ $# -ge 2 ] || usage; use_case "$@" ;;
  action) [ $# -ge 2 ] || usage; action "$@" ;;
  ex-command) [ $# -ge 2 ] || usage; ex_command "$@" ;;
  test) [ $# -ge 2 ] || usage; test_program "$@" ;;
  plugin) plugin "$@" ;;
  *) usage ;;
esac
