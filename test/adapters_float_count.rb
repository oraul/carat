require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A language server is an untrusted process: it may write a number of any
# size, and Json.parse turns "1e999" into Infinity. The counts the gateway
# reads (a diagnostic's line and character, the type of a message) and the
# percent of a progress report take the integer part of a float, so a float
# that is not a number an integer holds (Infinity, 1e30) reads as 0 and
# never reaches Float#to_i.
module AdaptersFloatCountTest
  G = Carat::Adapters::JsonRpcLanguageGateway

  # The count the gateway reads at "line" of an object parsed from text.
  def self.count_of(text)
    G.server_count(Carat::Domain::Json.parse(text), "line")
  end

  # The percent the gateway reads from a report parsed from text.
  def self.percent_of(text)
    G.percent_given(Carat::Domain::Json.parse(text))
  end

  def self.main
    t = Carat::Testing.new("adapters_float_count")

    t.assert_equal(7, count_of("{\"line\":7.0}"), "a float that fits reads as its integer part")
    t.assert_equal(2147483646, count_of("{\"line\":2147483646.0}"), "the largest float below the bound reads as it is")
    t.assert_equal(0, count_of("{\"line\":1e999}"), "an infinite float reads as 0")
    t.assert_equal(0, count_of("{\"line\":-1e999}"), "a negative infinite float reads as 0")
    t.assert_equal(0, count_of("{\"line\":1e30}"), "a float past the bound reads as 0")
    t.assert_equal(0, count_of("{\"line\":2147483647.0}"), "a float at the bound reads as 0")
    t.assert_equal(50, percent_of("{\"percentage\":50.5}"), "a float percent reads as its integer part")
    t.assert_equal(0, percent_of("{\"percentage\":1e999}"), "an infinite percent reads as 0")
    t.assert_equal(0, percent_of("{\"percentage\":1e30}"), "a percent past the bound reads as 0")
    t.assert_equal(-1, percent_of("{\"other\":1}"), "a report with no percent gives -1")

    t.finish
  end
end

AdaptersFloatCountTest.main if __FILE__ == $0
