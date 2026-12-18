require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The whole editor over the shipped registry: a Dockerfile or a
# Containerfile is highlighted by the dockerfile plugin, with the lines of
# a continuation and a here-document colored from the state above, `gc`
# comments with #, and the docs and the spec name the filetype.
module EditorDockerfileTest
  D = Carat::Domain
  H = D::Highlight
  SPEC = "### Requirement: Dockerfile and Containerfile are their own file type"

  DOCKERFILE = "# base\nFROM ubuntu AS build\nRUN apt-get update && \\\n    apt-get install -y x\nENV P=\"$HOME/bin\"\nRUN <<EOF\necho FROM\nEOF\nCMD [\"a\"]\n"

  # The highlighted parts of a frame row: consecutive cells of one syntax
  # group as "Group:text", the normal text, the gutter, and the chrome
  # left out.
  #: (Carat::Doubles::EditorHarness, Integer) -> String
  def self.spans(h, row)
    frame = h.frame
    words = []
    text = +""
    group = -1
    col = 0
    while col < frame.cols
      hl = H.base(frame.hl_at(row, col))
      hl = -1 unless H.token?(hl)
      if hl != group
        words << "#{H.name_of(group)}:#{text}" if group >= 0
        text = +""
        group = hl
      end
      text << frame.code_at(row, col) if group >= 0 && frame.width_at(row, col) > 0
      col += 1
    end
    words << "#{H.name_of(group)}:#{text}" if group >= 0
    words.join(" ")
  end

  # The spans of the first rows, one string a row.
  #: (Carat::Doubles::EditorHarness, Integer) -> Array[String]
  def self.rows(h, count)
    out = []
    i = 0
    while i < count
      out << spans(h, i)
      i += 1
    end
    out
  end

  # An editor over the shipped registry and the files, 14 rows of 60.
  #: (Carat::Doubles::MemoryFiles, Array[untyped]) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.editor(files, plugins)
    Carat::Doubles::EditorHarness.with_plugins(files, 14, 60, plugins)
  end

  # The text of the file, "" when it does not exist.
  #: (String) -> String
  def self.read(path)
    File.exist?(path) ? File.read(path) : ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_dockerfile")

    files = Carat::Doubles::MemoryFiles.new
    files.put("Dockerfile", DOCKERFILE)
    files.put("web.Containerfile", "FROM a\n")
    files.put("Containerfile.dev", "FROM a\n")
    files.put("app.dockerfile", "run b\n")
    files.put("build.sh", "FROM a\n")
    files.put("a.rb", "def go\n")

    # Scenario "The tokenizer colors a line of each kind".
    # Scenario "A continuation and a here-document carry their state".
    h = editor(files, Carat::Plugins::Registry.all)
    h.open("Dockerfile")
    t.assert_equal("dockerfile", h.buffer.filetype, "a Dockerfile is of the dockerfile filetype")
    t.assert_equal(true, h.plugins.active?("dockerfile"), "the plugin activates on its first buffer")
    t.assert_equal([
      "Comment:# base",
      "Keyword:FROM Keyword:AS",
      "Keyword:RUN SpecialChar:\\",
      "",
      "Keyword:ENV String:\" Identifier:$HOME String:/bin\"",
      "Keyword:RUN Delimiter:<<EOF",
      "String:echo FROM",
      "Delimiter:EOF",
      "Keyword:CMD String:\"a\""
    ], rows(h, 9), "the instructions, comment, strings, variables, continuation, and here-document are colored")

    # Scenario "The names are detected as dockerfile".
    t.table([
      ["Containerfile.dev", "Containerfile.dev", ["dockerfile", "Keyword:FROM"]],
      ["web.Containerfile has no rule of its own", "web.Containerfile", ["", ""]],
      ["app.dockerfile", "app.dockerfile", ["dockerfile", "Keyword:run"]]
    ]) do |name|
      other = editor(files, Carat::Plugins::Registry.all)
      other.open(name.to_s)
      [other.buffer.filetype, spans(other, 0)]
    end

    # An edit in the opener recolors the here-document below it: without
    # its <<, the next rows are lines of code again.
    h.type("6Gf<x")
    t.assert_equal(["Keyword:RUN", "", "", "Keyword:CMD String:\"a\""], rows(h, 9)[5, 4], "the rows of a here-document that was not opened are code")

    # :set filetype chooses it, and :set ft? shows it.
    h = editor(files, Carat::Plugins::Registry.all)
    h.open("build.sh")
    t.assert_equal("", spans(h, 0), "a shell script is plain")
    h.type(":set ft=dockerfile<CR>")
    t.assert_equal(["Keyword:FROM", "dockerfile"], [spans(h, 0), h.buffer.filetype], ":set ft=dockerfile highlights the buffer")
    h.type(":set ft?<CR>")
    t.assert_equal("  filetype=dockerfile", h.message, ":set ft? shows it")

    # The marker of gc is #.
    t.assert_equal(["#", true], [D::Comments.marker_for("dockerfile"), D::Comments::MARKERS.key?("dockerfile")], "the comment marker has a row of its own")
    h = editor(files, Carat::Plugins::Registry.all)
    h.open("Containerfile.dev")
    h.type("gcc")
    t.assert_equal(["# FROM a"], h.lines[0, 1], "gcc comments a line with #")
    h.type("gcc")
    t.assert_equal(["FROM a"], h.lines[0, 1], "and uncomments it")

    # The plugin disabled in the configuration leaves a Dockerfile plain.
    config = Carat::Doubles::FixedConfig.with("plugin.dockerfile.enabled false\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 8, cols: 40, plugins: [Carat::Plugins::Dockerfile::Plugin.new])
    h.open("Containerfile.dev")
    t.assert_equal("", spans(h, 0), "the dockerfile plugin disabled in the configuration leaves it plain")

    # The registry holds it and the shipped defaults enable it.
    t.assert_equal(true, Carat::Plugins::Registry::NAMES.include?("dockerfile"), "the registry holds the dockerfile plugin")
    t.assert_equal(true, read("config/default.caratrc").include?("plugin.dockerfile.enabled true"), "the shipped defaults enable it")

    # The docs and the spec name the filetype.
    compat = read("docs/compatibility.md")
    t.assert_equal([true, true, true, true], [
      compat.include?("the built-in `dockerfile` plugin"),
      compat.include?("`Containerfile.dev`"),
      compat.include?("`:set filetype=dockerfile`"),
      compat.include?("`#` for ruby and dockerfile")
    ], "docs/compatibility.md names the plugin, the names, the :set form, and the marker")
    t.assert_equal(true, read("docs/plugins.md").include?("`carat/plugins/dockerfile/`"), "docs/plugins.md names the tokenizer plugin")
    spec = read("openspec/specs/syntax-highlighting/spec.md") + read("openspec/changes/containers/specs/syntax-highlighting/spec.md")
    t.assert_equal(true, spec.include?(SPEC), "the syntax-highlighting spec has the requirement of the dockerfile type")

    t.finish
  end
end

EditorDockerfileTest.main if __FILE__ == $0
