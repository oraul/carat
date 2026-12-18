require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The level of a container's log line (containers, requirement "A log
# line's level has a mark and a tone"): the word ERROR, FATAL, WARN,
# WARNING, INFO, or DEBUG as a whole word in the first 80 bytes of the
# line, ASCII case ignored; a line with none takes the level of the line
# before it; the word's start and end are where the tones begin and end.
module DomainLogLevelTest
  L = Carat::Domain::ContainerListener::LogLevel
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"

  # The level of a text after a line of the level before, through typed
  # values.
  #: (String, Integer) -> Integer
  def self.level(text, before)
    L.of(text.to_s, before.to_i)
  end

  # The start and the end of the level word of a text, -1 and -1 for none.
  #: (String) -> Array[Integer]
  def self.word(text)
    at = L.word_start(text.to_s)
    [at, at < 0 ? -1 : L.word_end(text.to_s, at)]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_level")

    # Rows are [label, [text, the level before], level]: 0 none, 1 DEBUG,
    # 2 INFO, 3 WARN, 4 ERROR.
    t.cases([
      ["a Rails error line", ["E, [2026-12-09T08:14:12.704916 #1] ERROR -- : boom", 0], 4],
      ["a Rails warn line", ["W, [2026-12-09T08:14:09.015532 #1]  WARN -- : slow", 0], 3],
      ["a Rails info line", ["I, [2026-12-09T08:14:12.706102 #1]  INFO -- : done", 0], 2],
      ["a Rails debug line", ["D, [2026-12-09T08:14:12.706102 #1] DEBUG -- : sql", 0], 1],
      ["a JSON line", ["{\"time\":\"2026-12-09T08:14:13.020Z\",\"level\":\"WARN\",\"msg\":\"retry\"}", 0], 3],
      ["a logfmt line in lower case", ["time=2026-12-09T08:14:13Z level=error msg=boom", 0], 4],
      ["FATAL is an error", ["FATAL: out of memory", 0], 4],
      ["WARNING is a warn", ["warning: deprecated", 0], 3],
      ["the ASCII case is ignored", ["Info: ready", 0], 2],
      ["a line with no level word takes the line before it", ["  app/models/user.rb:12:in 'save'", 4], 4],
      ["a line with no level word and no line before is none", ["plain text", 0], 0],
      ["a level word wins over the line before", ["INFO: back", 4], 2],
      ["the first level word of the line wins", ["WARN retry after ERROR", 0], 3],
      ["a part of a longer word is no level word", ["ERRORS were found and INFORMATION too", 2], 2],
      ["an underscore joins a word", ["ERROR_CODE=5 DEBUG_MODE", 3], 3],
      ["a word ends at a punctuation mark", ["[ERROR] boom", 0], 4],
      ["the word at the 80th byte is found", ["x" * 75 + " WARN rest", 0], 3],
      ["a word past the 80th byte is not", ["x" * 79 + " WARN rest", 2], 2],
      ["a word cut by the 80th byte is not", ["x" * 77 + " ERRORS", 1], 1],
      ["an empty line takes the line before it", ["", 3], 3]
    ]) do |input|
      level(input[0].to_s, input[1].to_i)
    end

    # Rows are [label, text, [start, end]] of the level word, byte offsets.
    t.table([
      ["the word of a Rails line", "E, [2026-12-09T08:14:12.704916 #1] ERROR -- : boom", [35, 40]],
      ["the word of a line that starts with it", "WARN retry", [0, 4]],
      ["the word of a JSON line", "{\"level\":\"WARNING\"}", [10, 17]],
      ["no word", "plain text", [-1, -1]],
      ["a word at the 80th byte", "x" * 75 + " INFO rest", [76, 80]]
    ]) do |text|
      word(text.to_s)
    end

    # A request id is a bracketed 8-4-4-4-12 hex, found from a byte.
    t.table([
      ["the id at the start", RID + " rest", 0],
      ["the id after text", "E, [x] ERROR -- : " + RID, 18],
      ["an id in capitals", "[0B7E4D19-3A2C-4F81-B6E5-D29C7A0F1E38]", 0],
      ["a short id is none", "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e3]", -1],
      ["a non hex id is none", "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e3g]", -1],
      ["a bracket with no id is none", "[ERROR] [a-b]", -1]
    ]) do |text|
      L.request_at(text.to_s, 0, text.to_s.bytesize)
    end

    t.finish
  end
end

DomainLogLevelTest.main if __FILE__ == $0
