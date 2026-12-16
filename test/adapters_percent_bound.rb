require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The percent of a progress report is clamped to 0..100 whatever its JSON
# spelling: a language server, an untrusted process, may write 1000, 1000.0,
# or 1e30, and the same value reads the same from an Integer and from a
# Float, a huge one (Infinity from 1e999 too) as 100 and a very negative one
# as 0, never as 0 for a big positive one.
module AdaptersPercentBoundTest
  G = Carat::Adapters::JsonRpcLanguageGateway

  # The percent the gateway reads from a report parsed from text.
  #: (String) -> Integer
  def self.percent_of(text)
    G.percent_given(Carat::Json.parse(text))
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_percent_bound")

    t.assert_equal(100, percent_of("{\"percentage\":1000}"), "an integer past 100 reads as 100")
    t.assert_equal(100, percent_of("{\"percentage\":150.0}"), "a float past 100 reads as 100")
    t.assert_equal(100, percent_of("{\"percentage\":100.0}"), "a float at 100 reads as 100")
    t.assert_equal(100, percent_of("{\"percentage\":1e30}"), "a float past the 32-bit bound reads as 100")
    t.assert_equal(100, percent_of("{\"percentage\":1e999}"), "an infinite float reads as 100")
    t.assert_equal(99, percent_of("{\"percentage\":99.9}"), "a float below 100 reads as its integer part")
    t.assert_equal(0, percent_of("{\"percentage\":-3}"), "a negative integer reads as 0")
    t.assert_equal(0, percent_of("{\"percentage\":-5.5}"), "a negative float reads as 0")
    t.assert_equal(0, percent_of("{\"percentage\":-1e30}"), "a negative float past the bound reads as 0")
    t.assert_equal(0, percent_of("{\"percentage\":-1e999}"), "a negative infinite float reads as 0")
    t.assert_equal(0, percent_of("{\"percentage\":0.5}"), "a float below 1 reads as 0")

    t.finish
  end
end

AdaptersPercentBoundTest.main if __FILE__ == $0
