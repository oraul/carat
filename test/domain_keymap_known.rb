require_relative "../carat/domain/keymap"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainKeymapKnownTest
  D = Carat::Domain

  #: (String) -> Array[Integer]
  def self.codes(text)
    D::KeyNotation.parse(text, " ").codes
  end

  # The configuration of text read as a trusted file, with a Space leader.
  #: (String) -> Carat::Domain::Config
  def self.project(text)
    config = D::Config.new
    config.read(".caratrc", text + "keymap.leader <Space>\n", true)
    config
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_keymap_known")

    # Scenario "An unknown pick action is unbound".
    # A keymap.pick or keymap.reading line binds only when its action
    # passes the check add_checked makes, so a line reported as an unknown
    # action is not bound as well; key sequences and known actions bind.
    known = D::Keymap.no_actions
    known["definition.choose"] = true
    known["docs.toggle_reading"] = true
    config = project("keymap.pick o definition.choose\nkeymap.pick zq foo.bar\nkeymap.pick <leader>x :w<CR>\nkeymap.reading q docs.toggle_reading\nkeymap.reading zq foo.bar\n")
    pick = D::Keymap.new
    pick.add_scoped(config, D::Keymap::PICK, known)
    reading = D::Keymap.new
    reading.add_scoped(config, D::Keymap::READING, known)
    t.assert_equal([:match, :none, :match], [pick.lookup(:normal, codes("o")).kind, pick.lookup(:normal, codes("zq")).kind, pick.lookup(:normal, codes(" x")).kind], "a pick list's keymap binds the known action and the sequence, not the unknown action")
    t.assert_equal([:match, :none, :none], [reading.lookup(:normal, codes("q")).kind, reading.lookup(:normal, codes("zq")).kind, reading.lookup(:normal, codes("o")).kind], "a reading view's keymap binds its own lines the same way")

    # A later line wins and none removes a binding, as in the editor's.
    later = project("keymap.pick o definition.choose\nkeymap.pick o none\nkeymap.pick p definition.choose\nkeymap.pick p foo.bar\n")
    rebound = D::Keymap.new
    rebound.add_scoped(later, D::Keymap::PICK, known)
    t.assert_equal([:none, :match], [rebound.lookup(:normal, codes("o")).kind, rebound.lookup(:normal, codes("p")).kind], "a none line unbinds and a refused later line leaves the earlier binding")

    t.finish
  end
end

DomainKeymapKnownTest.main if __FILE__ == $0
