require_relative "../carat/domain/keymap"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainKeymapLeaderTest
  D = Carat::Domain

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_keymap_leader")

    # The leader is exactly one key, as its message says: a word that
    # spells two keys is reported with its file and line and skipped, so
    # the leader stays what it was; one key in notation goes in.
    two = D::Config.new
    two.read(".caratrc", "keymap.leader ab\nkeymap.leader <Space><Space>\n", true)
    D::Keymap.new.add_checked(two, D::Keymap.no_actions)
    t.assert_equal([".caratrc:1: keymap.leader takes one key", ".caratrc:2: keymap.leader takes one key"], two.report, "a leader of two keys is reported with its file and line")
    t.assert_equal("\\", two.leader, "a leader of two keys leaves the default leader")

    one = D::Config.new
    one.read(".caratrc", "keymap.leader ab\nkeymap.leader <C-x>\n", true)
    D::Keymap.new.add_checked(one, D::Keymap.no_actions)
    t.assert_equal([[".caratrc:1: keymap.leader takes one key"], "<C-x>"], [one.report, one.leader], "a good leader line after a refused one is the leader")

    t.finish
  end
end

DomainKeymapLeaderTest.main if __FILE__ == $0
