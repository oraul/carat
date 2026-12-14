require_relative "../carat/domain/keymap"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainKeymapScopesTest
  D = Carat::Domain

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_keymap_scopes")

    # Scenario "A plugin's keymap.pick line is reported".
    # Only the configuration's lines bind in the scopes of a pick list and
    # a reading view, so a plugin's keymap.pick or keymap.reading line is
    # reported as keymap.leader is, and its keymap.normal line still binds.
    plugin = D::Keymap.new
    plugin.add_lines(["keymap.pick x plugin.probe.go", "keymap.reading y plugin.probe.go", "keymap.normal z plugin.probe.go"], " ", "probe")
    expected = ["keymap.pick x plugin.probe.go: a plugin cannot set keymap.pick", "keymap.reading y plugin.probe.go: a plugin cannot set keymap.reading"]
    t.assert_equal(expected, plugin.errors, "a plugin's keymap.pick and keymap.reading lines are refused with their line")
    codes = D::KeyNotation.parse("z", " ").codes
    t.assert_equal([:match, "plugin.probe.go"], [plugin.lookup(:normal, codes).kind, plugin.lookup(:normal, codes).value], "a plugin's keymap.normal line still binds")

    # The configuration's own lines (owner "") are checked as before.
    own = D::Keymap.new
    own.add_lines(["keymap.pick x plugin.probe.go", "keymap.reading y plugin.probe.go"], " ", "")
    t.assert_equal([], own.errors, "the configuration's keymap.pick and keymap.reading lines are not refused")

    t.finish
  end
end

DomainKeymapScopesTest.main if __FILE__ == $0
