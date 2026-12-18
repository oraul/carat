require_relative "../carat/domain/key_notation"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainKeysTest
  K = Carat::Domain::Key
  N = Carat::Domain::KeyNotation

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_keys")

    # Parsing: rows are [label, notation, expected codes], leader " ".
    t.table([
      ["plain characters", "abc", [97, 98, 99]],
      ["sequence with named keys", ":w<CR>", [58, 119, 13]],
      ["escape", "<Esc>", [27]],
      ["case-insensitive name", "<esc>", [27]],
      # Scenario: Control and Alt keys (the control and alt rows)
      ["control key", "<C-r>", [18]],
      ["control uppercase letter", "<C-R>", [18]],
      ["control bracket", "<C-[>", [27]],
      ["control caret and control 6", "<C-^><C-6>", [30, 30]],
      ["two control keys in one word", "<C-w><C-h>", [23, 8]],
      ["alt key", "<A-x>", [120 | K::ALT]],
      ["meta spelling", "<M-x>", [120 | K::ALT]],
      ["leader expands", "<leader>w", [32, 119]],
      ["space", "<Space>", [32]],
      ["tab and backspace", "<Tab><BS>", [9, 127]],
      ["arrows", "<Up><Down><Left><Right>", [K::UP, K::DOWN, K::LEFT, K::RIGHT]],
      ["home end del", "<Home><End><Del>", [K::HOME, K::END_KEY, K::DELETE]],
      ["page keys and insert", "<PageUp><PageDown><Insert>", [K::PAGE_UP, K::PAGE_DOWN, K::INSERT]],
      ["control page keys", "<C-PageDown><c-pageup>", [K::CTRL_PAGE_DOWN, K::CTRL_PAGE_UP]],
      ["Ctrl and Shift arrows decode to their own keys: notation", "<S-Left><s-right><C-Left><c-RIGHT>", [K::SHIFT_LEFT, K::SHIFT_RIGHT, K::CTRL_LEFT, K::CTRL_RIGHT]],
      ["Shift-Tab decodes to its own key: parse", "<S-Tab><s-tab>", [K::SHIFT_TAB, K::SHIFT_TAB]],
      ["function keys", "<F1><F12>", [K::F1, K::F12]],
      ["lt and bar", "<lt><Bar>", [60, 124]],
      ["unicode character", "é", [233]],
      ["empty", "", []]
    ]) { |text| N.parse(text, " ").codes }

    # Scenario: Malformed notation is an error
    bad = N.parse("<Nope>", " ")
    t.assert_equal(false, bad.ok?, "malformed notation is not ok")
    t.assert_equal("unknown key <Nope>", bad.error, "malformed notation names the key")
    t.assert_equal([], bad.codes, "malformed notation yields no codes")
    unclosed = N.parse("<C-", " ")
    t.assert_equal([60, 67, 45], unclosed.codes, "an unclosed bracket is the less-than character itself")
    no_leader = N.parse("<leader>", "")
    t.assert_equal(false, no_leader.ok?, "leader with no leader configured is an error")
    nested = N.parse("<leader>x", "<Space>")
    t.assert_equal([32, 120], nested.codes, "leader written in notation")

    # Formatting: rows are [label, code, expected notation].
    t.table([
      ["up", K::UP, "<Up>"],
      ["control page down", K::CTRL_PAGE_DOWN, "<C-PageDown>"],
      ["control page up", K::CTRL_PAGE_UP, "<C-PageUp>"],
      ["shift left", K::SHIFT_LEFT, "<S-Left>"],
      ["Shift-Tab decodes to its own key: notation", K::SHIFT_TAB, "<S-Tab>"],
      ["ctrl right", K::CTRL_RIGHT, "<C-Right>"],
      ["enter", 13, "<CR>"],
      ["escape", 27, "<Esc>"],
      ["control c", 3, "<C-c>"],
      ["letter", 97, "a"],
      ["space", 32, "<Space>"],
      ["less than", 60, "<lt>"],
      ["alt x", 120 | K::ALT, "<A-x>"],
      ["nul", 0, "<C-@>"],
      ["control caret", 30, "<C-^>"],
      ["control backslash", 28, "<C-\\>"],
      ["delete", K::DELETE, "<Del>"],
      ["insert", K::INSERT, "<Insert>"],
      ["an unknown code", K::UNKNOWN, "<Unknown>"],
      ["f5", K::F5, "<F5>"]
    ]) { |code| N.format(code.to_i) }

    t.table([
      ["letter is printable", 97, true],
      ["space is printable", 32, true],
      ["unicode is printable", 0x65E5, true],
      ["control is not printable", 3, false],
      ["backspace is not printable", 127, false],
      ["special is not printable", K::UP, false],
      ["alt is not printable", 120 | K::ALT, false]
    ]) { |code| K.printable?(code.to_i) }

    t.assert_equal(120, K.base(120 | K::ALT), "base strips the alt flag")
    t.assert_equal(true, K.alt?(120 | K::ALT), "alt? sees the flag")
    t.assert_equal("日", K.char(0x65E5), "char encodes a code point")
    t.assert_equal([K::LEFT, K::LEFT, K::RIGHT, K::RIGHT, K::UP, 97], [K.unmodified(K::SHIFT_LEFT), K.unmodified(K::CTRL_LEFT), K.unmodified(K::SHIFT_RIGHT), K.unmodified(K::CTRL_RIGHT), K.unmodified(K::UP), K.unmodified(97)], "unmodified maps the four modified arrows and leaves the rest")

    # KeyNotation.caret, the palette's keys: a control character as "^"
    # and its letter, every other code as format spells it.
    t.table([
      ["Ctrl-W is ^W", 23, "^W"],
      ["Ctrl-@ is ^@", 0, "^@"],
      ["Ctrl-_ is ^_", 31, "^_"],
      ["a named control keeps its name", K::CR, "<CR>"],
      ["Esc keeps its name", K::ESC, "<Esc>"],
      ["a letter is itself", 97, "a"],
      ["F1 keeps its name", K::F1, "<F1>"]
    ]) { |code| N.caret(code.to_i) }
    t.finish
  end
end

DomainKeysTest.main if __FILE__ == $0
