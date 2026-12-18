require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The text of a container's log filter (containers, requirement "The record
# filter keeps whole records of the log"): one literal, ASCII smartcase (an
# ASCII capital makes it case-sensitive), found by a byte scan; the scan of
# a line is charged its bytes times the text's length to the search budget.
module DomainLogFilterTest
  F = Carat::Domain::ContainerListener::LogFilter
  RID = "0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38"

  # Whether the line holds the text under the smartcase of the text.
  #: (String, String) -> bool
  def self.holds(text, pattern)
    F.found?(text, pattern, F.folded?(pattern))
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_filter")
    line = "E, [2026-12-09T08:14:12 #1] ERROR -- : [#{RID}] timeout (ord-48213.1)"

    # Scenario "The text is smartcase and literal": a dot is a dot, brackets
    # are literal, a lowercase text finds either case, and a capital makes it
    # case-sensitive.
    # Rows are [label, [text, pattern], whether the text holds the pattern].
    t.cases([
      ["a literal inside the line is found", [line, "timeout"], true],
      ["a request id is found whole", [line, RID], true],
      ["an id's first block alone is found", [line, "0b7e4d19"], true],
      ["a dot is a dot and no wildcard", [line, "ord-48213x1"], false],
      ["a dot of the line is found as a dot", [line, "48213.1"], true],
      ["brackets are literal", [line, "[#{RID}]"], true],
      ["a lowercase pattern finds an upper case word", [line, "error"], true],
      ["a capital makes the pattern case-sensitive and finds its case", [line, "ERROR"], true],
      ["a capital pattern does not find another case", [line, "Error"], false],
      ["a lowercase pattern finds a mixed case word", ["Timeout Error", "timeout error"], true],
      ["a capital in the middle makes it sensitive", ["timeout error", "timeOut"], false],
      ["a pattern longer than the line is not found", ["ab", "abc"], false],
      ["a pattern at the very end is found", ["xxabc", "abc"], true],
      ["a pattern at the very start is found", ["abcxx", "abc"], true],
      ["an empty line holds no text", ["", "a"], false],
      ["the empty text is held by every line", ["abc", ""], true],
      ["a non-ASCII byte is compared as it is", ["caf\u00e9 au lait", "caf\u00e9"], true],
      ["a non-ASCII capital is not folded", ["CAF\u00c9", "caf\u00e9"], false]
    ]) do |pair|
      holds(pair[0].to_s, pair[1].to_s)
    end

    # Rows are [label, text, whether it is folded (has no ASCII capital)].
    t.table([
      ["a lowercase text is folded", "error", true],
      ["a text with a capital is not", "Error", false],
      ["a digit and a symbol fold", "0b7e-4d19:88", true],
      ["a capital anywhere unfolds it", "request-ID", false],
      ["the empty text is folded", "", true],
      ["a non-ASCII capital does not unfold it", "caf\u00c9", true]
    ]) do |text|
      F.folded?(text.to_s)
    end

    # Rows are [label, [line, text], units charged]: the line's bytes times
    # the text's bytes, at least one a byte of the line.
    t.cases([
      ["a scan costs the line's bytes times the text's", ["abcdefghij", "abc"], 30],
      ["an empty text costs a unit a byte", ["abcdefghij", ""], 10],
      ["an empty line costs nothing", ["", "abc"], 0],
      ["a 4096 byte line and a 16 byte text", ["x" * 4096, "y" * 16], 65_536]
    ]) do |pair|
      F.cost(pair[0].to_s, pair[1].to_s)
    end

    t.finish
  end
end

DomainLogFilterTest.main if __FILE__ == $0
