require_relative "../carat/domain/keymap"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainKeymapAltLtTest
  D = Carat::Domain

  # Binds x to the key sequence in notation and answers whether the stored
  # text parses back to the codes of the sequence, as a replay parses it.
  # A typed helper: a table value is untyped (docs/spinel-notes.md).
  #: (String) -> bool
  def self.replays(text)
    config = D::Config.new
    config.read(".caratrc", "keymap.normal x #{text}\n", true)
    keymap = D::Keymap.new
    keymap.add_checked(config, D::Keymap.no_actions)
    stored = keymap.lookup(:normal, D::KeyNotation.parse("x", " ").codes).value
    D::KeyNotation.parse(stored, " ").codes == D::KeyNotation.parse(text, " ").codes
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_keymap_alt_lt")

    # Scenario "A sequence with an Alt of less-than is stored as it replays".
    # A key-sequence value is stored spelled from its codes; the spelling
    # must parse back to the same codes, or the replay reports Bad mapping.
    t.table([
      ["an Alt of less-than replays", "<A-<>", true],
      ["an Alt of a letter replays", "<A-j>", true],
      ["an Alt of a period replays", "<A-.>", true],
      ["a plain sequence replays", ":w<CR>", true],
      ["an Alt of less-than between keys replays", "a<A-<>b", true]
    ]) do |text|
      replays(text.to_s)
    end

    t.finish
  end
end

DomainKeymapAltLtTest.main if __FILE__ == $0
