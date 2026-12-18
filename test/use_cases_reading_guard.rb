require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The edit guard of the reading view (markdown-reading, requirement "The
# reading view cannot be edited"): the whole editor over MemoryFiles, every
# edit key, ex command, and plugin edit leaving the view's text as it was
# and showing one dim message, the guard sitting in the editing path
# itself, and the keys that only look at text moving as they do everywhere
# else.
module UseCasesReadingGuardTest
  A = Carat::PluginApi
  D = Carat::Domain

  # The message a refused edit shows, the leader drawn as the key hints
  # draw it.
  REFUSED = "reading view · ␣dr to edit"

  # A document whose view has text rows to edit: a title, two paragraphs,
  # and a list.
  DOC = "# Guide\n\nRead **the** guide today.\n\nSecond paragraph of text here.\n\n- one\n- two\n"

  # A test plugin that applies one replacement to a buffer in an edit
  # request made from the test.
  class Editor < Carat::PluginApi::Plugin
    # @rbs @host: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @host = nil
    end

    # Returns the manifest.
    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(
        name: "guardedit", version: "1.0.0", api_version: "2.0",
        actions: { "plugin.guardedit.noop" => "Do nothing" },
        commands: {},
        bindings: [],
        events: [], options: [], option_types: {}, filetypes: []
      )
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @host = host
    end

    # The host as never nil, for a request made outside a command.
    #: () -> Carat::PluginApi::Host
    def link
      h = @host
      h.nil? ? Carat::PluginApi::Host.new : h
    end

    #: (String, Carat::PluginApi::Context) -> void
    def on_action(name, context)
    end
  end

  # A 24 by 80 editor on notes.md holding text, the reading view shown with
  # the cursor on the row that holds the word, no message left.
  #: (String, String) -> Carat::Doubles::EditorHarness
  def self.reading_on(text, word)
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", text)
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("notes.md")
    h.type("<Space>dr")
    h.type("#{row_with(h, word) + 1}G")
    h
  end

  # The first row of the current buffer that holds the word, 0 for none.
  #: (Carat::Doubles::EditorHarness, String) -> Integer
  def self.row_with(h, word)
    rows = h.lines
    i = 0
    while i < rows.length
      return i if rows[i].include?(word)
      i += 1
    end
    0
  end

  # What typing the keys in a reading view over DOC leaves: whether the
  # text is as it was, the mode, the message, and whether it is an error.
  #: (String) -> Array[untyped] # the rows read are mixed
  def self.after_keys(keys)
    h = reading_on(DOC, "guide today")
    before = h.lines.join("|")
    h.type(keys)
    [h.lines.join("|") == before, h.mode.name, h.message, h.state.message_error]
  end

  # The same of an ex command line typed in a reading view over DOC.
  #: (String) -> Array[untyped] # the rows read are mixed
  def self.after_ex(command)
    after_keys(":" + command + "<CR>")
  end

  # A document of many one-line paragraphs, for the keys that scroll.
  #: () -> String
  def self.long_doc
    text = +"# Long\n\n"
    n = 0
    while n < 60
      text << "paragraph " + n.to_s + " of the long text\n\n"
      n += 1
    end
    text
  end

  # Types every key list in a fresh reading view over DOC and asserts it is
  # refused: the text as it was, normal mode, the dim message.
  #: (Carat::Testing, Array[String], String, bool) -> void
  def self.assert_refused(t, list, label, ex)
    i = 0
    while i < list.length
      keys = list[i]
      outcome = ex ? after_ex(keys) : after_keys(keys)
      t.assert_equal([true, "normal", REFUSED, false], outcome, "#{label} #{keys} leaves the text, stays in normal mode, and shows the dim message")
      i += 1
    end
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_guard")

    # Every edit key leaves the text as it was and shows the one dim
    # message, in normal mode.
    # markdown-reading, scenario "An edit key shows one dim message".
    assert_refused(t, ["x", "dd", "dw", "cw", "D", "s", "rx", "p", "P", "J", "u", "<C-r>", ".", ">>", "<<", "~", "gUU", "gcc", "&", "g&"], "the edit key", false)

    # An entry into insert mode other than i, a, and o of the reading
    # keymap is refused, and the editor stays in normal mode.
    # markdown-reading, scenario "An insert entry stays in normal mode".
    assert_refused(t, ["I", "A", "O", "S", "C", "cc", "cj"], "the insert entry", false)

    # A selection and its edit.
    # markdown-reading, scenario "A visual edit".
    assert_refused(t, ["Vd", "vlc", "vld", "Vj>", "vlJ", "vlrx", "vl~", "vlU", "vlp"], "the visual edit", false)

    # An ex command is refused in the editing path, whichever command.
    # markdown-reading, scenario "An ex command and a plugin edit".
    assert_refused(t, ["s/guide/book/", "%s/the/The/g", "d", "normal x", "normal dd", "g/guide/d", "m0", "t.", ">", "j"], "the ex command", true)

    # A plugin's edit request on the view is refused with the message, and
    # a direct edit of the buffer leaves its lines alone.
    editor = Editor.new
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", DOC)
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [editor])
    h.open("notes.md")
    h.plugins.activate("guardedit")
    h.type("<Space>dr")
    before = h.lines.join("|")
    r = editor.link.edit_buffer(0, [A::Edit.new(from_row: 0, from_col: 0, to_row: 0, to_col: 1, text: "X")])
    t.assert_equal([false, REFUSED, true], [r.ok, r.message, h.lines.join("|") == before], "a plugin's edit request on the view is refused with the message and changes nothing")
    view = h.buffer
    view.set_lines(0, 1, ["z"])
    view.insert(D::Position.new(row: 0, col: 0), "z")
    view.delete(D::Range.charwise(D::Position.new(row: 0, col: 0), D::Position.new(row: 0, col: 1)))
    t.assert_equal([true, true, REFUSED], [h.lines.join("|") == before, view.refused, view.locked], "the buffer refuses every primitive and says why")

    # The keys that only look at text move as they do everywhere else, and
    # show no refusal.
    # markdown-reading, scenario "Motions are not edits".
    long = reading_on(long_doc, "Long")
    last = long.lines.length - 1
    long.type("j")
    t.assert_equal([1, ""], [long.cursor[0], long.message], "j moves down a row")
    long.type("jk")
    t.assert_equal([1, ""], [long.cursor[0], long.message], "k moves back up")
    long.type("G")
    t.assert_equal([last, ""], [long.cursor[0], long.message], "G goes to the last row")
    long.type("gg")
    t.assert_equal([0, ""], [long.cursor[0], long.message], "gg goes to the first row")
    long.type("<C-d>")
    down = long.cursor[0]
    t.assert_equal([true, ""], [down > 5, long.message], "<C-d> scrolls down")
    long.type("<C-u>")
    t.assert_equal([true, ""], [long.cursor[0] < down && long.cursor[0] > 0, long.message], "<C-u> scrolls back up")
    here = long.cursor[0]
    long.type("yy")
    t.assert_equal([here, ""], [long.cursor[0], long.message], "a yank is no edit and shows no refusal")

    # A buffer that is no reading view is edited as before, and the view's
    # source is as it was after the view refused its edits.
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", DOC)
    plain = Carat::Doubles::EditorHarness.default(files, 24, 80)
    plain.open("notes.md")
    plain.type("x")
    t.assert_equal([" Guide", false], [plain.lines[0], plain.buffer.locked?], "a source buffer is edited as ever and is not locked")
    plain.type("u<Space>dr")
    plain.type("dd<Space>dr")
    t.assert_equal(["notes.md", DOC.chomp], [plain.buffer.path, plain.lines.join("\n")], "the source is as it was after the view refused its edits")

    t.finish
  end
end

UseCasesReadingGuardTest.main if __FILE__ == $0
