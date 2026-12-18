require_relative "../carat/plugins/dockerfile/plugin"
require_relative "../carat/plugins/ruby/plugin"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The syntax plugins resolve their group names through the host when they
# are activated, and the tokens they then make carry the host's ids: the
# ids the host answers are handed to the tokenizer as one list of Integers,
# which Spinel refuses when the answers' numbers are not typed Integer
# (docs/spinel-notes.md).
module PluginsSyntaxActivateTest
  # A host that answers every group name with 100 and the index of the
  # name, counted from its first request.
  class FakeHost < Carat::PluginApi::Host
    # @rbs @asked: Integer

    #: () -> void
    def initialize
      @asked = 0
    end

    # Returns a Response whose number is the id of the group.
    #: (String) -> Carat::PluginApi::Response
    def syntax_group(name)
      @asked += 1
      Carat::PluginApi::Response.success("", 99 + @asked)
    end
  end

  # The host as the registry hands it to a plugin, typed as the base
  # class: a subclass handed whole to activate meets the base class the
  # registry passes and widens the parameter of every activate.
  #: () -> Carat::PluginApi::Host
  def self.host
    FakeHost.new
  end

  # The id of the first token of the text after the plugin resolved its
  # groups through the host, -1 for none.
  #: (Carat::PluginApi::Plugin, String) -> Integer
  def self.first_id(plugin, text)
    plugin.activate(host)
    tokens = Array.new(0, 0)
    plugin.tokenize("", text, 0, tokens)
    tokens.length >= 3 ? tokens[2] : -1
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_syntax_activate")

    t.assert_equal(100, first_id(Carat::Plugins::Ruby::Plugin.new, "# note"), "a Ruby comment carries the first id the host gave")
    t.assert_equal(100, first_id(Carat::Plugins::Dockerfile::Plugin.new, "# note"), "a Dockerfile comment carries the first id the host gave")

    t.finish
  end
end

PluginsSyntaxActivateTest.main if __FILE__ == $0
