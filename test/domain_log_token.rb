require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The token the log's token search reads (containers, requirement "The
# token keys search the whole token of the log"): the run of ASCII
# letters, digits, and . : / _ - the cell under the cursor stands in,
# with brackets and quotes left out of it, read from the source line, so a
# request id is one token and `client.rb:88:in` is one; a cell that is no
# token cell names none.
module DomainLogTokenTest
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"
  ID = "0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38"
  FRAME = "#{RID} app/services/payment_gateway/client.rb:88:in 'PaymentGateway::Client#post'"
  PATH = "app/services/payment_gateway/client.rb:88:in"

  # The token at the cell, "token@first cell" or "" for none.
  #: (String, Integer) -> String
  def self.token(text, col)
    found = Carat::Domain::ContainerListener::LogToken.find(text, col)
    found.found? ? "#{found.text}@#{found.from}" : ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_token")

    # Rows are [label, [text, col], "token@first cell" or "" for none].
    t.cases([
      ["a request id is one token from its first cell", [FRAME, 1], "#{ID}@1"],
      ["a request id is one token from its middle", [FRAME, 20], "#{ID}@1"],
      ["a request id is one token from its last cell", [FRAME, 36], "#{ID}@1"],
      ["the opening bracket names no token", [FRAME, 0], ""],
      ["the closing bracket names no token", [FRAME, 37], ""],
      ["the blank after the id names no token", [FRAME, 38], ""],
      ["a frame is the path and the line in one", [FRAME, 60], "#{PATH}@39"],
      ["the first cell of a frame", [FRAME, 39], "#{PATH}@39"],
      ["the last cell of a frame", [FRAME, 39 + PATH.length - 1], "#{PATH}@39"],
      ["the quote after a frame names no token", [FRAME, 39 + PATH.length + 1], ""],
      ["a name inside quotes is read without them", [FRAME, 95], "PaymentGateway::Client@85"],
      ["a quoted token loses its quotes", ["\"client.rb:88\"", 3], "client.rb:88@1"],
      ["a parenthesised token loses its parentheses", ["(client.rb:88)", 3], "client.rb:88@1"],
      ["a token with an underscore and a dash", ["pg_wal-sender", 4], "pg_wal-sender@0"],
      ["a token that is the whole line", ["abc", 1], "abc@0"],
      ["a one cell token", ["a b c", 2], "b@2"],
      ["a blank names no token", ["a  b", 1], ""],
      ["a column past the line names no token", ["abc", 3], ""],
      ["a negative column names no token", ["abc", -1], ""],
      ["an empty line names no token", ["", 0], ""],
      ["a cell after a wide character counts code points", ["é app/a.rb:7", 4], "app/a.rb:7@2"],
      ["a wide character names no token", ["é app/a.rb:7", 0], ""],
      ["a token after a wide character starts at its code point", ["日本 ok-1", 3], "ok-1@3"]
    ]) do |row|
      token(row[0].to_s, row[1].to_i)
    end

    # A token at the end of a long line is found.
    long = ("x" * 4000) + " lib/z.rb:5"
    t.assert_equal("lib/z.rb:5@4001", token(long, 4005), "a token at the end of a long line is found")

    t.finish
  end
end

DomainLogTokenTest.main if __FILE__ == $0
