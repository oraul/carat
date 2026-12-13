require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A bare Host answers a failed TextResponse for an option and the working
# directory, as it does for an icon, instead of raising: the readers of
# those answers stay resolved when several hosts override them.
module UseCasesPluginHostBaseTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_plugin_host_base")

    host = Carat::PluginApi::Host.new
    option = host.option("width")
    t.assert_equal([false, ""], [option.ok, option.text], "a bare host answers a failed text for an option")
    directory = host.working_directory
    t.assert_equal([false, ""], [directory.ok, directory.text], "a bare host answers a failed text for the working directory")

    t.finish
  end
end

UseCasesPluginHostBaseTest.main if __FILE__ == $0
