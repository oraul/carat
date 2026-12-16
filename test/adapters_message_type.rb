require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The type of a window/showMessage notification is an integer by the
# language server protocol, but a server may write it as a float (1.0): the
# non-negative count read at a key takes both, so the level of the message
# stays the one the old comparison gave.
module AdaptersMessageTypeTest
  G = Carat::Adapters::JsonRpcLanguageGateway

  # The count the gateway reads at "type" of a message holding an integer.
  #: (Integer) -> Integer
  def self.of_integer(value)
    G.server_count({ "type" => value }, "type")
  end

  # The same for a float.
  #: (Float) -> Integer
  def self.of_float(value)
    G.server_count({ "type" => value }, "type")
  end

  # The same for a text.
  #: (String) -> Integer
  def self.of_text(value)
    G.server_count({ "type" => value }, "type")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_message_type")

    t.assert_equal(1, of_integer(1), "an integer type is read as it is")
    t.assert_equal(0, of_integer(-4), "a negative integer reads as 0")
    t.assert_equal([1, 2], [of_float(1.0), of_float(2.0)], "a float type reads as the integer it holds, as the old comparison did")
    t.assert_equal(0, of_float(-3.0), "a negative float reads as 0")
    t.assert_equal(0, of_text("1"), "a text is no count")
    t.assert_equal(0, G.server_count({ "other" => 1 }, "type"), "a missing key reads as 0")

    t.finish
  end
end

AdaptersMessageTypeTest.main if __FILE__ == $0
