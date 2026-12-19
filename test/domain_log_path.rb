require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The place a container's log line names (containers, requirement "The
# open keys open the code a log line names"): the path and the line of a
# path:line in a source line, the token under the cursor first, else the
# first path:line of the line. A path has an extension with a letter in it
# or a slash in it, so a time (08:14:12) and a version (2.7.1:3) are none;
# a line is at least 1 and at most 9 digits; what follows the line (:in,
# :5) is not part of the place.
module DomainLogPathTest
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"
  FRAME = "#{RID} app/services/payment_gateway/client.rb:88:in 'PaymentGateway::Client#post'"
  TWO = "from a/one.rb:3 then b/two.rb:9:in 'x'"

  # The place the line names at the column, "path:line", "" for none.
  #: (String, Integer) -> String
  def self.place(text, col)
    found = Carat::Domain::ContainerListener::LogPlace.find(text, col)
    found.found? ? "#{found.path}:#{found.line}" : ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_path")

    # Rows are [label, [text, col], "path:line" or "" for none].
    t.cases([
      ["the token under the cursor names its path and line", [FRAME, 60], "app/services/payment_gateway/client.rb:88"],
      ["the cursor on the path's first character", [FRAME, 39], "app/services/payment_gateway/client.rb:88"],
      ["the cursor on the in after the line", [FRAME, 81], "app/services/payment_gateway/client.rb:88"],
      ["the cursor on the request id takes the first place of the line", [FRAME, 0], "app/services/payment_gateway/client.rb:88"],
      ["the cursor on a quote takes the first place of the line", [FRAME, 84], "app/services/payment_gateway/client.rb:88"],
      ["the cursor on a name with no line takes the first place of the line", [FRAME, 95], "app/services/payment_gateway/client.rb:88"],
      ["the cursor past the line takes the first place of the line", [FRAME, 500], "app/services/payment_gateway/client.rb:88"],
      ["the cursor on the second place takes the second", [TWO, 24], "b/two.rb:9"],
      ["the cursor on the first place takes the first", [TWO, 7], "a/one.rb:3"],
      ["the cursor on the word between takes the first", [TWO, 17], "a/one.rb:3"],
      ["a column after the line is dropped", ["lib/foo.rb:12:5", 3], "lib/foo.rb:12"],
      ["an absolute path is read as it stands", ["from /usr/lib/ruby/foo.rb:3:in 'x'", 10], "/usr/lib/ruby/foo.rb:3"],
      ["a dot slash path keeps its dot slash", ["at ./app/a.rb:7", 5], "./app/a.rb:7"],
      ["a quoted path is read without its quote", ["\"app/a.rb:7\"", 3], "app/a.rb:7"],
      ["a parenthesised path is read without its parenthesis", ["(app/a.rb:7)", 3], "app/a.rb:7"],
      ["a path with a slash and no extension is a path", ["bin/rails:12", 2], "bin/rails:12"],
      ["a name with an extension and no slash is a path", ["main.go:41", 0], "main.go:41"],
      ["a time is no path", ["E, [2026-12-09T08:14:12.704916 #1] ERROR -- : boom", 8], ""],
      ["a version is no path", ["ruby 3.4.1:5 ready", 6], ""],
      ["a name with no extension and no slash is no path", ["Makefile:3", 0], ""],
      ["a colon before words is no line", ["within 1000ms: POST /v2/charges attempt=3/3):", 14], ""],
      ["a path with no line is none", ["see app/a.rb for it", 5], ""],
      ["a path and a colon with no digit is none", ["app/a.rb:x", 3], ""],
      ["line zero is none", ["app/a.rb:0", 3], ""],
      ["ten digits are none", ["app/a.rb:1234567890", 3], ""],
      ["nine digits are a line", ["app/a.rb:123456789", 3], "app/a.rb:123456789"],
      ["two colons are no line", ["PaymentGateway::Client", 4], ""],
      ["an empty line is none", ["", 0], ""],
      ["a negative column takes the first place of the line", ["x app/a.rb:7", -1], "app/a.rb:7"]
    ]) do |row|
      place(row[0].to_s, row[1].to_i)
    end

    # A place at the end of a line as long as the page keeps one is found.
    long = ("x" * 4000) + " lib/z.rb:5"
    t.assert_equal("lib/z.rb:5", place(long, 0), "a place at the end of a long line is found")

    t.finish
  end
end

DomainLogPathTest.main if __FILE__ == $0
