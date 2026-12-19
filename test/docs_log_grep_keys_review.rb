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
# The row of follow_container_logs in docs/plugins.md lists the keys of the
# log buffer's keymap: every key of the keymap.logs lines of
# config/default.caratrc is named in it.
module DocsLogGrepKeysReviewTest
  # The line of a text that starts with a prefix, or an empty string.
  #: (String, String) -> String
  def self.line_starting(text, prefix)
    text.split("\n").each do |line|
      return line if line.start_with?(prefix)
    end
    ""
  end

  # The keys of the keymap.logs lines of the configuration, in order.
  #: (String) -> Array[String]
  def self.log_keys(config)
    keys = []
    config.split("\n").each do |line|
      next unless line.start_with?("keymap.logs ")
      key = line.split(" ")[1].to_s
      key = key[1, key.length - 2].to_s if key.length > 2 && key.start_with?("\"")
      keys << key
    end
    keys
  end

  # The keys the row does not name between backticks, joined by a space.
  #: (String, Array[String]) -> String
  def self.missing(row, keys)
    out = []
    keys.each do |key|
      out << key unless row.include?("`#{key}`")
    end
    out.join(" ")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_log_grep_keys_review")
    keys = log_keys(File.read("config/default.caratrc"))
    row = line_starting(File.read("docs/plugins.md"), "| `follow_container_logs(id, place)` |")

    t.assert_true(keys.length >= 20, "the configuration binds the keys of the log tab")
    t.assert_equal("", missing(row, keys), "the row names every key of the keymap.logs lines")
    t.assert_true(row.include?("`config/default.caratrc`"), "the row points to the lines of the configuration")

    t.finish
  end
end

DocsLogGrepKeysReviewTest.main if __FILE__ == $0
