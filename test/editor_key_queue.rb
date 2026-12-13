require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The keys a binding queues: a key sequence bound in a keymap is put at the
# front of the keys still to handle, whichever path ran the binding: a typed
# key (step), the completion layer (complete), or a timeout. HandleKey
# queues them in place, so no caller assigns a queue it passes. When the
# keys waiting stop matching, whether a key broke them or timeoutlen ended
# the wait, the longest bound prefix fires and the keys after it are queued
# again, a timeout's binding followed as a typed key is.
module EditorKeyQueueTest
  # A 12 by 40 editor on "a.txt" holding five lines, with the ascii icons,
  # the configuration lines as the user file, and a source offering
  # file_name, filter, and final.
  #: (untyped) -> Carat::Doubles::EditorHarness # a table value is mixed
  def self.editor(lines)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "fi_a\nb\nc\nd\ne\n")
    config = Carat::Doubles::FixedConfig.with_user("option.icons ascii\n" + lines.to_s)
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 12, cols: 40, plugins: [])
    h.completions.add("file_name", "variable", "String", "")
    h.completions.add("filter", "function", "Array", "")
    h.completions.add("final", "keyword", "", "")
    h.open("a.txt")
    h
  end

  # What keys left in the editor with the configuration lines, after waits
  # timeoutlen passes: the cursor row and column, the selected label of the
  # completion popup ("" when none shows), and the mode.
  #: (untyped, untyped, untyped) -> Array[untyped] # a table value is mixed
  def self.after(lines, keys, waits)
    h = editor(lines)
    h.type(keys.to_s)
    i = 0
    while i < waits.to_i
      h.wait
      i += 1
    end
    menu = h.assembly.completion_menu
    [h.state.cursor.row, h.state.cursor.col, menu.showing? ? menu.chosen.label : "", h.mode]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_key_queue")

    # Scenario "A timeout at broken keys fires the bound prefix".
    # Rows are [label, [configuration lines, keys, timeouts], [row, column,
    # selected label, mode]].
    t.cases([
      ["a typed key queues its sequence", ["keymap.normal gx jj\n", "gx", 0], [2, 0, "", :normal]],
      ["a sequence queues another sequence", ["keymap.normal gx jj\nkeymap.normal gy gxgx\n", "gy", 0], [4, 0, "", :normal]],
      ["a sequence queued after keys already waiting runs before them", ["keymap.normal gx jj\n", "gxj", 0], [3, 0, "", :normal]],
      ["a timeout queues its sequence", ["keymap.normal a jj\nkeymap.normal ab G\n", "a", 1], [2, 0, "", :normal]],
      ["a timeout's sequence queues another sequence", ["keymap.normal a gx\nkeymap.normal ab G\nkeymap.normal gx jj\n", "a", 1], [2, 0, "", :normal]],
      ["a sequence of the completion layer is queued", ["keymap.completion <C-j> <C-n><C-n>\n", "ifi<C-j>", 0], [0, 2, "file_name", :insert]],
      ["a sequence of the completion layer runs before the keys after it", ["keymap.completion <C-j> <C-n>\n", "ifi<C-j><C-j>", 0], [0, 2, "file_name", :insert]],
      ["a timeout at keys that bind nothing fires the bound prefix, the popup it closes is followed, and the key after it is replayed", ["keymap.insert <C-q> completion.close\nkeymap.insert <C-q><Down><Down> mode.normal\n", "ifi<C-q><Down>", 1], [1, 1, "", :insert]]
    ]) do |input|
      after(input[0], input[1], input[2])
    end

    t.finish
  end
end

EditorKeyQueueTest.main if __FILE__ == $0
