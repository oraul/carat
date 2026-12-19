require_relative "../carat/testing"

# A test requires only the files of the names it uses, as carat/domain/buffer
# for Domain::Buffer, never carat.rb or carat/test_support.rb: Spinel analyzes
# every method of every file a program loads, so the analysis follows them,
# and tools/load_budget.txt holds this program's figure of files, which it
# only ever tightens (docs/conventions.md).
#
# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The code map lists every nested class of the files containers-log-grep
# touched: LogFilter, LogPlace, and LogToken of the container listener, and
# LogRestart, ActHandler, LogHandler, and OpenHandler of the container
# requests.
module DocsLogGrepMapReviewTest
  # The line of the map that lists a file, "" for none.
  #: (String, String) -> String
  def self.entry(map, path)
    map.split("\n").each do |line|
      return line if line.start_with?("- `#{path}`:")
    end
    ""
  end

  # The nested names of a line the line does not list, joined by a comma.
  #: (String, String, Array[String]) -> String
  def self.missing(line, outer, names)
    out = []
    names.each do |name|
      out << name unless line.include?("`#{outer}::#{name}`")
    end
    out.join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_log_grep_map_review")
    map = File.read("docs/codebase-map.md")

    listener = entry(map, "carat/domain/container_listener.rb")
    t.assert_equal("", missing(listener, "ContainerListener", ["LogFilter", "LogPlace", "LogToken"]), "the map lists the filter, the place, and the token of the container listener")
    t.assert_equal("", missing(listener, "ContainerListener", ["LogWrap", "LogLevel", "LogHead", "PanelHead", "LogPage", "LogViews"]), "the map still lists the classes it listed")

    requests = entry(map, "carat/use_cases/plugins/container_requests.rb")
    t.assert_equal("", missing(requests, "ContainerRequests", ["LogRestart", "ActHandler", "LogHandler", "OpenHandler"]), "the map lists the restart and the handlers of the container requests")

    t.finish
  end
end

DocsLogGrepMapReviewTest.main if __FILE__ == $0
