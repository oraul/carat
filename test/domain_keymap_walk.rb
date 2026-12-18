require_relative "../carat/domain/keymap"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainKeymapWalkTest
  D = Carat::Domain

  #: (String) -> Array[Integer]
  def self.codes(text)
    D::KeyNotation.parse(text, " ").codes
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_keymap_walk")

    # Reading a mode nothing is bound in leaves the keymap as it was: a
    # lookup, a node, a none line, and a plugin's binding check insert no
    # empty root for the mode.
    keymap = D::Keymap.new
    keymap.add_lines(["keymap.normal x plugin.a.b", "keymap.normal xy plugin.a.c"], " ", "probe")
    t.assert_equal(["normal"], keymap.roots.keys, "binding in normal mode makes the one root")
    seen = [keymap.lookup(:insert, codes("x")).kind, keymap.lookup(:visual, []).kind, keymap.node_at(:visual, codes("x")).leaf?]
    t.assert_equal([[:none, :none, true], ["normal"]], [seen, keymap.roots.keys], "a lookup and a node in an unbound mode insert no root")
    keymap.add_lines(["keymap.cmdline q none", "keymap.visual q plugin.a.d"], " ", "other")
    t.assert_equal(["normal", "visual"], keymap.roots.keys, "a none line makes no root and a binding makes its own")

    # The walk still answers what it did: a match with a longer binding
    # under it, a prefix, and nothing.
    t.assert_equal([:match_prefix, :match, :none], [keymap.lookup(:normal, codes("x")).kind, keymap.lookup(:normal, codes("xy")).kind, keymap.lookup(:normal, codes("xz")).kind], "the lookups of bound keys are as before")
    keymap.add_lines(["keymap.normal x none"], " ", "probe")
    t.assert_equal([:prefix, :match], [keymap.lookup(:normal, codes("x")).kind, keymap.lookup(:normal, codes("xy")).kind], "unbinding the shorter keys leaves the longer binding and its prefix")

    t.finish
  end
end

DomainKeymapWalkTest.main if __FILE__ == $0
