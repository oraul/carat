require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rules that read docs/codebase-map.md as a table of contents: a
# layer heading, then a context group heading under it, then the names of
# the classes and files of the group. Each group has a boundary (what
# belongs, what stays out) and a "Uses:" line; an entry lists code spans
# only, so no class has a description; a class name that more than one
# file declares is qualified.
module LintMapTest
  # The groups map_groups reads from a text, one per line of the answer, as
  # "layer/group/belongs/stays out/uses/entry count". A row is read with its
  # own [] and to_s, never through Carat::Json.element: that call widened the
  # ex use case's receiver in test/use_cases_ex.rb to poly, and make diagnose
  # failed on 248 unresolved calls (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.groups(text)
    out = []
    LintTest.map_groups(text.to_s).each do |row|
      out << "#{row[0]}/#{row[1]}/#{row[2]}/#{row[3]}/#{row[4]}/#{row.length - LintTest::MAP_ENTRY_FROM}"
    end
    out.join("|")
  end

  # The problems of a text against the class names declared in several files
  # (Plugin and Command here), joined with a bar.
  #: (untyped) -> String # a table value is mixed
  def self.problems(text)
    LintTest.map_layout_problems(text.to_s, ["Plugin", "Command"]).join("|")
  end

  # The class names that more than one of the made-up files declares, joined
  # with a comma.
  #: (untyped, untyped, untyped) -> String # a table value is mixed
  def self.colliding(first, second, third)
    LintTest.colliding_class_names([first.to_s, second.to_s, third.to_s]).join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_map")
    group = "### Edits\n\nBelongs: the buffer and its edits.\n\nStays out: drawing.\n\nUses: Positions\n\n"
    kept = "## Domain\n\n#{group}- `carat/domain/buffer.rb`: `Buffer`, `LineSplice`\n"

    # Rows are [label, a document text, the groups as "layer/group/belongs/
    # stays out/uses/entry count" joined with a bar].
    t.table([
      ["a group under a layer is read", "# Map\n\nWords.\n\n#{kept}", "Domain/Edits/the buffer and its edits./drawing./Positions/1"],
      ["two layers with a group each", "#{kept}\n## Ports\n\n### Clock\n\nBelongs: time.\n\nStays out: files.\n\nUses: none\n\n- `carat/ports/clock_port.rb`: `ClockPort`\n- `test/doubles/clock.rb`\n", "Domain/Edits/the buffer and its edits./drawing./Positions/1|Ports/Clock/time./files./none/2"],
      ["a group with no lines is empty", "## Domain\n\n### Edits\n", "Domain/Edits////0"],
      ["the delivered changes are no layer", "#{kept}\n## Delivered changes\n\n### Not a group\n\n- `x`\n", "Domain/Edits/the buffer and its edits./drawing./Positions/1"],
      ["a group before any layer has none", "### Edits\n\n- `carat/domain/buffer.rb`\n", "/Edits////1"]
    ]) do |text|
      groups(text)
    end

    # Rows are [label, a document text, the problems joined with a bar].
    t.table([
      ["a group with a boundary and a Uses line passes", kept, ""],
      ["a group with no boundary description is refused", "## Domain\n\n### Edits\n\nUses: none\n\n- `carat/domain/buffer.rb`: `Buffer`\n", "Edits has no boundary description, Belongs: and Stays out:"],
      ["a group with only what belongs is refused", "## Domain\n\n### Edits\n\nBelongs: edits.\n\nUses: none\n", "Edits has no boundary description, Belongs: and Stays out:"],
      ["a group with no Uses line is refused", "## Domain\n\n### Edits\n\nBelongs: edits.\n\nStays out: drawing.\n\n- `carat/domain/buffer.rb`: `Buffer`\n", "Edits has no Uses: line"],
      ["a group with neither is refused twice", "## Domain\n\n### Edits\n\n- `carat/domain/buffer.rb`\n", "Edits has no boundary description, Belongs: and Stays out:|Edits has no Uses: line"],
      ["a class description is refused", "## Domain\n\n#{group}- `carat/domain/buffer.rb`: `Buffer`, the text of a file\n", "Edits: `- `carat/domain/buffer.rb`: `Buffer`, the text of a file` describes a class, an entry lists code spans only"],
      ["a description after the file is refused", "## Domain\n\n#{group}- `carat/domain/buffer.rb` holds the text\n", "Edits: `- `carat/domain/buffer.rb` holds the text` describes a class, an entry lists code spans only"],
      ["an entry with no code span is refused", "## Domain\n\n#{group}- the buffer\n", "Edits: `- the buffer` describes a class, an entry lists code spans only"],
      ["a colliding name is refused unless qualified", "## Plugins\n\n#{group}- `carat/plugin_api.rb`: `Plugin`, `Explorer::Plugin`\n- `carat/domain/command.rb`: `PluginApi::Command`, `Command`\n", "Edits: `Plugin` is declared in more than one file, so qualify it, as Owner::Plugin|Edits: `Command` is declared in more than one file, so qualify it, as Owner::Command"],
      ["files that are not classes are accepted", "## Tools\n\n#{group}- `tools/gates.sh`\n- `.claude/agents/contributor.md`\n- `docs/design.md`\n- `config/default.caratrc`\n- `test/lint.rb`, `test/lint.rb.expected`\n- `Makefile`\n", ""],
      ["a group under no layer is refused", "### Edits\n\nBelongs: edits.\n\nStays out: drawing.\n\nUses: none\n", "Edits is under no layer"],
      ["an entry under a layer with no group is refused", "## Domain\n\n- `carat/domain/buffer.rb`\n", "the entries under Domain are in no group"],
      ["a group named twice is refused", "## Domain\n\n#{group}## Ports\n\n#{group}", "Edits is a group of Domain and of Ports"]
    ]) do |text|
      problems(text)
    end

    # Rows are [label, the three file texts, the colliding names joined with a
    # comma].
    t.cases([
      ["a class declared in two files collides", ["module A\n  class Plugin\n  end\n  class Tree\n  end\nend\n", "module B\n  class Plugin < Base\n  end\nend\n", "class Other\nend\n"], "Plugin"],
      ["a class declared twice in one file does not", ["class Plugin\nend\nclass Plugin\nend\n", "class Other\nend\n", "module Plugin\nend\n"], ""],
      ["a module of the same name is no class", ["module Command\nend\n", "class Command\nend\n", "module Command\nend\n"], ""],
      ["a record class counts", ["class Command < Data.define(:id)\nend\n", "  class Command\n  end\n", "class Tree\nend\n"], "Command"]
    ]) do |files|
      colliding(files[0], files[1], files[2])
    end

    t.finish
  end
end

LintMapTest.main if __FILE__ == $0
