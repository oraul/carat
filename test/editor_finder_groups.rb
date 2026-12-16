require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The finder resolves the groups it styles its rows with in activate and
# checks each answer: a host that refuses their names leaves the
# highlighted row with the selection fill alone, never a span in group 0.
module EditorFinderGroupsTest
  API = Carat::PluginApi

  # A host double over a fixed list of files: it answers what the finder
  # asks to open and move through the file picker, refuses the names
  # PmenuMarkSel and PmenuLabelSel when told to, and, like the real host,
  # fails a style_float whose span has no float group. It records each
  # style_float as the selected row and its spans.
  class FakeHost < Carat::PluginApi::Host
    attr_reader :styles #: Array[String]
    attr_reader :failures #: Array[String]

    # @rbs @refuse: bool
    # @rbs @next: Integer

    #: (bool) -> void
    def initialize(refuse)
      @refuse = refuse
      @styles = []
      @failures = []
      @next = 10
    end

    # Returns a TextResponse with the project's path.
    #: () -> Carat::PluginApi::TextResponse
    def working_directory
      API::TextResponse.success("/p")
    end

    # Returns a TextResponse with the option's value.
    # @rbs name: String
    def option(name)
      API::TextResponse.success("")
    end

    # Returns a Response whose lines are three paths with no folder.
    #: (String, Array[String]) -> Carat::PluginApi::Response
    def list_files(root, ignore)
      API::Response.listing(["guide.md", "alpha.rb", "beta.rb"])
    end

    # Returns a Response.
    #: (String, String, String, Array[String]) -> Carat::PluginApi::Response
    def live_prompt(id, text, initial, bindings)
      API::Response.success("", 0)
    end

    # Returns a Response.
    #: (Integer) -> Carat::PluginApi::Response
    def float_prompt(window)
      API::Response.success("", 0)
    end

    # Returns a Response.
    #: (Integer, String) -> Carat::PluginApi::Response
    def set_float_footer(window, text)
      API::Response.success("", 0)
    end

    # Returns a FloatFrame.
    #: (bool) -> Carat::PluginApi::FloatFrame
    def float_frame(border)
      API::FloatFrame.success(1, 1, 1, 1)
    end

    # Returns a WindowResponse with the next window id.
    #: (Carat::PluginApi::FloatOptions, Array[String]) -> Carat::PluginApi::WindowResponse
    def open_float(options, lines)
      @next += 1
      API::WindowResponse.success("", @next)
    end

    # Returns a Response.
    #: (Integer, Array[String], String) -> Carat::PluginApi::Response
    def set_float_lines(window, lines, title)
      API::Response.success("", 0)
    end

    # Returns a Response.
    #: (Integer) -> Carat::PluginApi::Response
    def close_float(window)
      API::Response.success("", 0)
    end

    # Returns a Response.
    #: (String, bool) -> Carat::PluginApi::Response
    def message(text, error)
      API::Response.success("", 0)
    end

    # Returns a Response whose number is the group's id, 0 and a failure for
    # a name the double refuses.
    #: (String) -> Carat::PluginApi::Response
    def syntax_group(name)
      if @refuse && (name == "PmenuMarkSel" || name == "PmenuLabelSel")
        return API::Response.failure("No highlight group named #{name}")
      end
      API::Response.success("", name == "PmenuMarkSel" ? 65 : (name == "PmenuLabelSel" ? 66 : 55))
    end

    # Returns a Response, failed with "No float group 0" for a span in
    # group 0.
    #: (Integer, Integer, Array[Integer]) -> Carat::PluginApi::Response
    def style_float(window, selected, spans)
      @styles << "#{selected} #{spans.join(",")}"
      i = 3
      while i < spans.length
        if spans[i] == 0
          @failures << "No float group 0"
          return API::Response.failure("No float group 0")
        end
        i += 4
      end
      API::Response.success("", 0)
    end
  end

  # The context of an action: no buffer, nothing under the cursor.
  #: () -> Carat::PluginApi::Context
  def self.context
    API::Context.new(count: 1, register: "", buffer: 1, window: 1, path: "", row: 0, col: 0)
  end

  # A finder over the double, opened and moved once with the next key.
  #: (bool) -> EditorFinderGroupsTest::FakeHost
  def self.opened(refuse)
    host = FakeHost.new(refuse)
    plugin = Carat::Plugins::Finder::Plugin.new
    plugin.activate(host)
    plugin.on_action("plugin.finder.open", context)
    plugin.on_action("plugin.finder.next", context)
    host
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_finder_groups")

    # Scenario: A host that accepts the group names gets the row's spans.
    host = opened(false)
    t.assert_equal(["1 1,0,1,65,1,2,8,66", "2 2,0,1,65,2,2,8,66"], [host.styles[0], host.styles[1]], "A host that accepts the group names gets the row's spans: the bar in PmenuMarkSel and the label in PmenuLabelSel, on the highlighted row, after the open and after the move")

    # Scenario: A host that refuses the group names leaves the selection fill alone.
    host = opened(true)
    t.assert_equal([[], ["1 ", "2 "]], [host.failures, host.styles], "A host that refuses the group names leaves the selection fill alone: the highlighted row is styled with no span, each style_float succeeds, and no request names group 0")

    t.finish
  end
end

EditorFinderGroupsTest.main if __FILE__ == $0
