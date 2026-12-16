require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The rebuild of the reading view (markdown-reading, requirement "The
# reading view rebuilds on write and on resize without waiting for a key"):
# the whole editor over MemoryFiles and ManualAsync, the view rebuilt after
# a :w of its source and after a resize, a newer rebuild cancelling an older
# one, a large source formatted in slices, and a view left cancelling its
# task.
module UseCasesReadingRebuildTest
  SOURCE = [
    "# Notes", "",
    "First paragraph is long enough to wrap when the window is narrow, with many words in it so that it runs past the measure.", "",
    "- item one", "- item two", "",
    "closing paragraph"
  ].join("\n") + "\n"

  # A source of 2000 short paragraphs, well over the bytes a rebuild
  # formats in one step.
  #: () -> String
  def self.big_source
    out = []
    i = 0
    while i < 2000
      out << "Paragraph #{i} of a long document with a few more words in it."
      out << ""
      i += 1
    end
    out.join("\n") + "\n"
  end

  # A 24 by 80 editor on notes.md holding text.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.session(text)
    files = Carat::Doubles::MemoryFiles.new
    files.put("notes.md", text)
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("notes.md")
    h
  end

  # The reading view's buffer, whichever window shows it.
  #: (Carat::Doubles::EditorHarness) -> Carat::Domain::Buffer
  def self.view_of(h)
    list = h.assembly.buffers
    i = 0
    while i < list.count
      return list.buffer_at(i) if list.buffer_at(i).reading?
      i += 1
    end
    h.buffer
  end

  #: (Carat::Doubles::EditorHarness) -> String
  def self.view_text(h)
    view_of(h).lines.join("|")
  end

  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.widest(h)
    rows = view_of(h).lines
    most = 0
    i = 0
    while i < rows.length
      most = rows[i].length if rows[i].length > most
      i += 1
    end
    most
  end

  # The first row of the current buffer that holds the word.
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

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_rebuild")

    # The source split: the view in one window, the source in the other,
    # the cursor of the view on "item two". An edit of the source changes
    # nothing in the view, however long it waits; the :w rebuilds it, the
    # old text standing until the port ran its task, and the view's cursor
    # stays on the row of the same source line.
    # markdown-reading, scenario "A write rebuilds the view".
    # markdown-reading, scenario "An edit alone rebuilds nothing".
    h = session(SOURCE)
    h.type("<C-w>v<Space>dr")
    h.type("#{row_with(h, "item two") + 1}G")
    h.type("<C-w>w")
    h.type("A tail<Esc>")
    h.wait
    h.wait
    t.assert_equal(false, view_text(h).include?("tail"), "an edit of the source rebuilds nothing before :w")
    h.type(":w<CR>")
    t.assert_equal(false, view_text(h).include?("tail"), "the old rows stand until the port ran the task")
    h.wait
    t.assert_equal(true, view_text(h).include?("Notes tail"), "a :w of the source rebuilds the view")
    shown = ""
    windows = h.windows
    i = 0
    while i < windows.length
      shown = view_of(h).lines[windows[i][5].to_i] if windows[i][4] == ""
      i += 1
    end
    t.assert_equal(true, shown.include?("item two"), "the cursor of the view stays on the row of its source line")

    # A key rebuilds nothing: no reading task waits at the port after keys.
    # markdown-reading, scenario "An edit alone rebuilds nothing".
    h = session(SOURCE)
    h.type("<Space>dr")
    h.type("jjkkj")
    t.assert_equal(0, h.tasks.pending, "no keystroke submits a rebuild")

    # A resize, then a newer one before the pause has passed: one task
    # waits, the older one cancelled; the old rows stand until it ran;
    # then the view is wrapped at the second width and the cursor stands on
    # the row of its source line.
    # markdown-reading, scenario "A resize is debounced and a newer one wins".
    # markdown-reading, scenario "The cursor keeps its line".
    h = session(SOURCE)
    h.type("<Space>dr")
    h.type("#{row_with(h, "item two") + 1}G")
    before = view_text(h)
    wide = widest(h)
    at = h.cursor[0]
    sent = h.tasks.submitted
    h.resize(24, 60)
    t.assert_equal([1, before], [h.tasks.running.length, view_text(h)], "a resize submits one task and leaves the old rows")
    h.resize(24, 50)
    t.assert_equal([1, 2], [h.tasks.running.length, h.tasks.submitted - sent], "a newer resize cancels the older task")
    h.wait
    t.assert_equal([true, true], [wide > 48, widest(h) <= 48], "the view is wrapped at the second width")
    t.assert_equal([true, true], [h.lines[h.cursor[0]].include?("item two"), h.cursor[0] != at], "the cursor stays on its source line's row")

    # A resize back to the width the view holds leaves nothing to do.
    h = session(SOURCE)
    h.type("<Space>dr")
    h.resize(24, 60)
    h.resize(24, 80)
    t.assert_equal(0, h.tasks.running.length, "a resize back to the built width cancels the pending task")

    # Slices: a source of more than the inline bytes parks at the port's
    # pass, a small one runs with none.
    # markdown-reading, scenario "A large source is formatted in slices".
    h = session(big_source)
    h.type("<Space>dr")
    rows = view_of(h).lines.length
    h.resize(24, 60)
    passed = h.tasks.passes
    h.tasks.tick(0.0)
    t.assert_equal(true, h.tasks.passes - passed > 1, "a large rebuild parks at pass between slices")
    t.assert_equal(true, view_of(h).lines.length > rows, "and its result is applied")
    h = session(SOURCE)
    h.type("<Space>dr")
    h.resize(24, 60)
    passed = h.tasks.passes
    h.tasks.tick(0.0)
    t.assert_equal(0, h.tasks.passes - passed, "a small rebuild is formatted in one step")

    # Leaving the view while its task waits cancels the task and applies
    # nothing.
    # markdown-reading, scenario "Leaving cancels".
    h = session(SOURCE)
    h.type("<Space>dr")
    h.resize(24, 60)
    h.assembly.toggle_reading.call(h.state)
    h.redraw
    t.assert_equal(0, h.tasks.running.length, "leaving the view cancels its task")
    h.tasks.tick(0.0)
    t.assert_equal([false, "notes.md"], [h.tasks.take_applied, h.buffer.path.to_s], "and nothing is applied")

    t.finish
  end
end

UseCasesReadingRebuildTest.main if __FILE__ == $0
