require_relative "../carat/domain/container_listener"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The scan of a log line for request ids (containers, requirement "A log
# line's level has a mark and a tone"): the scan of a row stops at the
# row's end, so a long line that wraps into many rows costs each row its
# own bytes, not the rest of the line; an id that starts at or past the
# row's end is the next row's.
module DomainLogScanTest
  L = Carat::Domain::ContainerListener::LogLevel
  RID = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a0f1e38]"

  # The id search of a text from a byte up to a stop, through typed values.
  #: (String, Integer, Integer) -> Integer
  def self.at(text, from, stop)
    L.request_at(text.to_s, from.to_i, stop.to_i)
  end

  # The tokens of the row of the source at the offset and the length, as
  # text, "" for none.
  #: (String, Integer, Integer) -> String
  def self.row_tokens(source, offset, size)
    row = source.byteslice(offset, size).to_s
    line = L.tones(source, row, offset, -1, -1, 0)
    line.tokens.join(" ")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_log_scan")
    text = "E, [x] ERROR -- : " + RID + " rest"

    # Rows are [label, [from, stop], start of the id found or -1].
    t.cases([
      ["an id that starts before the stop is found", [0, 19], 18],
      ["an id that starts at the stop is the next row's", [0, 18], -1],
      ["an id that starts past the stop is the next row's", [0, 5], -1],
      ["a stop at the end of the text finds the id", [0, text.bytesize], 18],
      ["a stop of zero finds none", [0, 0], -1],
      ["the search starts at its from", [19, text.bytesize], -1]
    ]) do |range|
      at(text, range[0].to_i, range[1].to_i)
    end

    # A line of 108 bytes with an id at 50 to 88, in rows of 40, 40, and 28
    # bytes: the id is clipped to each row it crosses, and the first row,
    # whose own bytes hold none, has none.
    source = "a" * 50 + RID + "b" * 20
    t.cases([
      ["the row before the id has no token", [0, 40], ""],
      ["the row that holds the id's start has its head", [40, 40], "10 30 127"],
      ["the row that holds the id's end has its tail", [80, 28], "0 8 127"]
    ]) do |range|
      row_tokens(source, range[0].to_i, range[1].to_i)
    end
    plain = "c" * 4096
    t.cases([
      ["a 4096 byte line with no id has no token in its last row", [4056, 40], ""]
    ]) do |range|
      row_tokens(plain, range[0].to_i, range[1].to_i)
    end

    t.finish
  end
end

DomainLogScanTest.main if __FILE__ == $0
