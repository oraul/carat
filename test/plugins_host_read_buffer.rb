require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The base Host answers a request no host overrides with a failure rather
# than raising: a raising method with no return signature joins its nil
# into the return of every override, and the plugins that read the answer
# of read_buffer make Spinel drop the seeds of their signed methods and run
# the passes of its fixpoint again (docs/spinel-notes.md).
module PluginsHostReadBufferTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_host_read_buffer")

    view = Carat::PluginApi::Host.new.read_buffer(0)
    t.assert_equal(false, view.ok, "the base host answers a failure for read_buffer")
    t.assert_equal(true, view.message.include?("Host#read_buffer"), "its message names Host#read_buffer")
    t.assert_equal([0, "", 0, 0, false], [view.buffer, view.path, view.row, view.col, view.modified], "the missing view is empty")
    t.assert_equal(0, view.lines.length, "the missing view has no lines")

    t.finish
  end
end

PluginsHostReadBufferTest.main if __FILE__ == $0
