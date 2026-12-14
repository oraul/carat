require_relative "../carat/domain/keymap"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainKeymapValuesTest
  D = Carat::Domain

  #: (String) -> Array[Integer]
  def self.codes(text)
    D::KeyNotation.parse(text, " ").codes
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_keymap_values")

    # Scenario "A sequence with an unknown name is reported at load".
    # Scenario "A sequence with the leader is expanded".
    # A value that is no action name is a key sequence to replay: it is
    # parsed with the leader when the line is applied, an unknown name is
    # reported with the file and line at load, and the sequence is stored
    # with <leader> expanded, so the replay needs no leader of its own.
    config = D::Config.new
    config.read(".caratrc", "keymap.leader <Space>\nkeymap.normal x <leader>w\nkeymap.normal y <Nope>w\nkeymap.normal z :w<CR>\nkeymap.normal u <leader>s<leader>w\n", true)
    keymap = D::Keymap.new
    keymap.add_checked(config, D::Keymap.no_actions)
    t.assert_equal([".caratrc:3: unknown key <Nope>"], config.report, "a key sequence with an unknown name is reported with its file and line at load")
    t.assert_equal([:none, "<Space>w", ":w<CR>", "<Space>s<Space>w"], [keymap.lookup(:normal, codes("y")).kind, keymap.lookup(:normal, codes("x")).value, keymap.lookup(:normal, codes("z")).value, keymap.lookup(:normal, codes("u")).value], "the bad line is not bound and a good sequence is stored with <leader> expanded")

    # A plugin's line is checked the same way, and none still unbinds.
    plugin = D::Keymap.new
    plugin.add_lines(["keymap.normal x <leader>a", "keymap.normal y <Nope>", "keymap.normal x none"], " ", "probe")
    t.assert_equal(["keymap.normal y <Nope>: unknown key <Nope>"], plugin.errors, "a plugin's key sequence with an unknown name is an error of its line")
    t.assert_equal(:none, plugin.lookup(:normal, codes("x")).kind, "none removes the binding of a sequence")

    t.finish
  end
end

DomainKeymapValuesTest.main if __FILE__ == $0
