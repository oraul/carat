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
# The api_version paragraph of docs/plugins.md says who makes the request of
# version 2.28: the & prompt of a log tab is the host's own (LogHandler and
# the plugin host call the request), the containers plugin has no call of it,
# and a plugin may call it for its own log buffers.
module DocsLogGrepPluginsReviewTest
  # The line of a text that starts with a prefix, or an empty string.
  #: (String, String) -> String
  def self.line_starting(text, prefix)
    text.split("\n").each do |line|
      return line if line.start_with?(prefix)
    end
    ""
  end

  # The sentence of the paragraph that starts with a prefix, up to its
  # period, or an empty string.
  #: (String, String) -> String
  def self.sentence(paragraph, prefix)
    from = paragraph.index(prefix)
    return "" if from.nil?
    rest = paragraph[from, paragraph.length - from].to_s
    to = rest.index(". ")
    return rest if to.nil?
    rest[0, to].to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_log_grep_plugins_review")
    paragraph = line_starting(File.read("docs/plugins.md"), "- `api_version`:")
    said = sentence(paragraph, "Version 2.28 adds")

    t.assert_true(said.include?("`filter_container_logs`"), "the paragraph names the request of version 2.28")
    t.assert_true(!said.include?("containers plugin"), "the paragraph does not say the containers plugin uses the request")
    t.assert_true(said.include?("host's") && said.include?("`&` prompt"), "the paragraph says the host's own & prompt makes the request")
    t.assert_true(said.include?("a plugin may call it for its own log buffers"), "the paragraph says a plugin may call it for its own log buffers")

    t.finish
  end
end

DocsLogGrepPluginsReviewTest.main if __FILE__ == $0
