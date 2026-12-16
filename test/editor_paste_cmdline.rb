require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A bracketed paste into the command line is one search and one prompt
# update: the pasted characters are gathered and put once, at the end of the
# read, and what is left is what typing the same characters leaves.
module EditorPasteCmdlineTest
  ROOT = "/p"

  # A test plugin that keeps its host and records every change of its live
  # prompt: one entry per search the prompt's follower runs.
  class Live < Carat::PluginApi::Plugin
    attr_reader :changes #: Array[String]

    # @rbs @link: Carat::PluginApi::Host?

    #: () -> void
    def initialize
      @link = nil
      @changes = []
    end

    #: () -> Carat::PluginApi::Manifest
    def manifest
      Carat::PluginApi::Manifest.new(name: "live", version: "1.0.0", api_version: "2.0", actions: {}, commands: {}, bindings: [], events: [], options: [], option_types: {}, filetypes: [])
    end

    #: (Carat::PluginApi::Host) -> void
    def activate(host)
      @link = host
    end

    #: (Carat::PluginApi::Input) -> void
    def on_prompt_change(input)
      @changes << "#{input.id} #{input.text}"
    end

    # The host as never nil.
    #: () -> Carat::PluginApi::Host
    def host
      h = @link
      h.nil? ? Carat::PluginApi::Host.new : h
    end
  end

  #: (String) -> Carat::Doubles::EditorHarness
  def self.editor(text)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", text)
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 10, cols: 60, plugins: [])
    h.open("a.txt")
    h
  end

  # An editor with the test plugin, a live prompt open.
  #: (Live) -> Carat::Doubles::EditorHarness
  def self.live_editor(plugin)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "abcd\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 10, cols: 60, plugins: [plugin])
    h.open("a.txt")
    h.plugins.activate("live")
    plugin.host.live_prompt("live", "> ", "", [])
    h
  end

  # The files the pickers search.
  #: () -> Carat::Doubles::MemoryFiles
  def self.disk
    files = Carat::Doubles::MemoryFiles.new
    files.move_to(ROOT)
    files.put("docs/guide.md", "guide\nTodo: write\n")
    files.put("lib/alpha.rb", "def alpha\n  puts 'hello'\nend")
    files.put("lib/beta.rb", "a = 1\r\nhello world\r\n")
    files.put("lib/helper.rb", "hello again\n")
    files
  end

  #: (Carat::Doubles::MemoryFiles) -> Carat::Doubles::EditorHarness
  def self.picker_editor(files)
    h = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.defaults, rows: 24, cols: 80, plugins: [Carat::Plugins::Finder::Plugin.new])
    h.open("docs/guide.md")
    h
  end

  # Each float of the current tab page as its title, "|", and its lines.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.floats(h)
    layer = h.state.tab.floats
    out = []
    i = 0
    while i < layer.count
      f = layer.at(i)
      out << "#{f.spec.title}|#{f.window.buffer.lines.join("\n")}"
      i += 1
    end
    out
  end

  # What the command line, the cursor, and the search highlight hold, as one
  # string.
  #: (Carat::Doubles::EditorHarness) -> String
  def self.shown(h)
    last = h.assembly.last_search
    "#{h.state.cmdline}|#{h.state.cmdline_position}|#{h.cursor.join(",")}|#{last.preview_row},#{last.preview_col},#{last.preview_end}|#{h.message_row.rstrip}"
  end

  #: (Carat::Doubles::EditorHarness) -> Integer
  def self.stamp(h)
    h.assembly.last_search.stamp
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_paste_cmdline")
    text = "xx\nabc abc\nzzabcd\n"

    # The / prompt: one preview for the paste, one per typed key.
    typed = editor(text)
    typed.type("/")
    before = stamp(typed)
    typed.type("abc")
    typing = stamp(typed) - before
    pasted = editor(text)
    pasted.type("/")
    before = stamp(pasted)
    pasted.raw("\e[200~abc\e[201~")
    t.assert_equal(1, stamp(pasted) - before, "a paste of three characters into the / prompt previews the search once")
    t.assert_equal(3, typing, "typing the same three characters previews the search after every key")
    t.assert_equal(shown(typed), shown(pasted), "the paste ends with the text, cursor, and highlight typing gives")
    last = pasted.assembly.last_search
    t.assert_equal([1, 0, 3], [last.preview_row, last.preview_col, last.preview_end], "and the preview stands on the first match")

    # Keys sent with no paste marks are keys: each one searches.
    plain = editor(text)
    plain.type("/")
    before = stamp(plain)
    plain.raw("abc")
    t.assert_equal(3, stamp(plain) - before, "three keys in one read with no paste marks search after every key")
    t.assert_equal(shown(typed), shown(plain), "and end as typing does")

    # A paste in the middle of the line goes at the cursor.
    typed = editor(text)
    typed.type("/ad<Left>bc")
    pasted = editor(text)
    pasted.type("/ad<Left>")
    before = stamp(pasted)
    pasted.raw("\e[200~bc\e[201~")
    t.assert_equal(1, stamp(pasted) - before, "a paste in the middle of the line previews the search once")
    t.assert_equal(shown(typed), shown(pasted), "and puts the text at the cursor as typing does")
    t.assert_equal("abcd", pasted.state.cmdline, "the line is the text around the cursor")
    t.assert_equal(3, pasted.state.cmdline_position, "the cursor stands after the pasted text")

    # A pasted newline, tab, or Escape is dropped: a paste never runs the command.
    h = editor(text)
    h.type(":")
    h.raw("\e[200~a\tb\rc\nd\ee\e[201~")
    t.assert_equal([:cmdline, "abcde", 5], [h.mode, h.state.cmdline, h.state.cmdline_position], "a pasted tab, newline, and Escape are dropped and the command line stays open")

    # A paste over two reads: each read's text is put at the end of the read.
    h = editor(text)
    h.type("/")
    h.raw("\e[200~ab")
    t.assert_equal("ab", h.state.cmdline, "the first read's text is put when the read ends")
    h.raw("c\e[201~")
    t.assert_equal("abc", h.state.cmdline, "and the second read's goes on after it")
    t.assert_equal(shown(typed_abc(text)), shown(h), "the paste over two reads ends as typing does")

    # An empty paste puts nothing.
    h = editor(text)
    h.type("/a")
    before = stamp(h)
    h.raw("\e[200~\e[201~")
    t.assert_equal([before, "a"], [stamp(h), h.state.cmdline], "an empty paste changes nothing and searches nothing")

    # A live prompt: one change for the paste, one per typed key.
    plugin = Live.new
    h = live_editor(plugin)
    h.type("abc")
    t.assert_equal(["live a", "live ab", "live abc"], plugin.changes, "typing into a live prompt delivers each changed text")
    plugin = Live.new
    h = live_editor(plugin)
    h.raw("\e[200~abc\e[201~")
    t.assert_equal(["live abc"], plugin.changes, "a paste into a live prompt delivers one change")
    t.assert_equal(["abc|3|> abc"], ["#{h.state.cmdline}|#{h.state.cmdline_position}|#{h.message_row.rstrip}"], "and the prompt shows the pasted text")
    plugin = Live.new
    h = live_editor(plugin)
    h.type("ad<Left>")
    h.raw("\e[200~bc\e[201~")
    t.assert_equal(["live a", "live ad", "live abcd"], plugin.changes, "a paste in the middle of a live prompt's text delivers one change")

    # The pickers: the paste ends with the floats typing gives, and the
    # prompt text and cursor.
    typed = picker_editor(disk)
    typed.type("<Space>fghello")
    pasted = picker_editor(disk)
    pasted.type("<Space>fg")
    pasted.raw("\e[200~hello\e[201~")
    t.assert_equal(floats(typed), floats(pasted), "a paste into the grep picker ends with the floats typing gives")
    t.assert_equal(true, floats(pasted)[0].include?("Grep 3/"), "and the picker searched the pasted text")
    t.assert_equal([typed.state.cmdline, typed.state.cmdline_position], [pasted.state.cmdline, pasted.state.cmdline_position], "the grep picker's prompt text and cursor are those of typing")
    pasted.type("<BS>")
    typed.type("<BS>")
    t.assert_equal(floats(typed), floats(pasted), "a backspace after the paste gives what a backspace after typing gives")
    typed = picker_editor(disk)
    typed.type("<Space>ffalpha")
    pasted = picker_editor(disk)
    pasted.type("<Space>ff")
    pasted.raw("\e[200~alpha\e[201~")
    t.assert_equal(floats(typed), floats(pasted), "a paste into the file picker ends with the floats typing gives")

    t.finish
  end

  # What typing abc into the / prompt leaves.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.typed_abc(text)
    h = editor(text)
    h.type("/abc")
    h
  end
end

EditorPasteCmdlineTest.main if __FILE__ == $0
