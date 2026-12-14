require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The surface FormatDocs formats for, reading or float: the whole editor
# over MemoryFiles, FormatDocs called as ToggleReading, ShowHover, and
# ShowCompletionDocs call it.
module UseCasesDocsSurfaceTest
  D = Carat::Domain
  CODE = "Text.\n\n```ruby\nx = 1\n```"
  TABLE = "| a | b |\n|---|---|\n| 1 | 2 |"

  # A 24 by 80 editor on notes.md holding text.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.session(text)
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", text)
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("notes.md")
    h
  end

  # The rows FormatDocs gives text for the surface, joined with "|",
  # under the documentation caps.
  #: (Carat::Doubles::EditorHarness, String, Carat::Domain::DocsSurface) -> String
  def self.rows(h, text, surface)
    docs = h.assembly.format_docs.call(h.state, text, D::MarkdownText::RAW_LIMIT, D::MarkdownText::ROW_LIMIT, surface, Carat::Domain::Pacer::NONE)
    docs.texts.join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_docs_surface")
    h = session("# Notes\n")

    # The surface names which of the two it is, and carries a layout.
    float = D::DocsSurface.float(40)
    reading = D::DocsSurface.reading(40, true)
    t.assert_equal([false, 40, 0, 40, true], [float.reading?, float.measure, float.margin, float.figure, reading.reading?], "the float surface is not the reading surface and holds its width as the measure and the figure, no margin")

    # The float surface keeps its code flush and bordered tables.
    t.assert_equal("Text.||x = 1", rows(h, CODE, float), "the float surface draws fenced code flush with the prose")
    bordered = "┌────┬────┐|│ a  │ b  │|├────┼────┤|│ 1  │ 2  │|└────┴────┘"
    t.assert_equal(bordered, rows(h, TABLE, float), "the float surface draws a table in borders from the icon set")

    # The reading surface is another one: it draws the code as the view does.
    t.assert_equal(true, rows(h, CODE, reading) != rows(h, CODE, float), "the reading surface draws fenced code its own way")

    # ToggleReading asks for the reading surface: a file at the raw cap is
    # formatted in the toggle, which submits no task.
    big = session("word " * (D::MarkdownText::READING_RAW_LIMIT / 5) + "\n")
    before = big.tasks.running.length
    big.type("<Space>dr")
    t.assert_equal([0, 0, true], [before, big.tasks.running.length, big.buffer.scratch?], "toggling a file of 262,144 bytes formats at once and the port's running list stays empty")

    t.finish
  end
end

UseCasesDocsSurfaceTest.main if __FILE__ == $0
