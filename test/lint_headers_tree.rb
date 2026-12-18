require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The real tree against the header rule test/lint_headers.rb pins on made-up
# texts: every class under carat/ has a header comment, the three classes of
# carat/domain/json.rb among them, and the ProcessRunner header names every
# thread the driver starts. The test runs from the repository root, as make
# runs it.
module LintHeadersTreeTest
  # The comment lines above the first line of a text that starts with the
  # given words, joined with a newline, or "" when the line has no comment.
  #: (String, String) -> String
  def self.header_of(text, words)
    lines = text.lines
    at = 0
    while at < lines.length
      return header_above(lines, at) if lines[at].to_s.strip.start_with?(words)
      at += 1
    end
    ""
  end

  # The run of comment lines that ends just above the line at the index.
  #: (Array[String], Integer) -> String
  def self.header_above(lines, at)
    found = []
    i = at - 1
    while i >= 0 && lines[i].to_s.strip.start_with?("#")
      found.unshift(lines[i].to_s.strip)
      i -= 1
    end
    found.join("\n")
  end

  # The headerless classes of the tree, as path:line: class NAME ..., joined
  # with a bar.
  #: () -> String
  def self.headerless
    found = []
    Dir.glob("carat/**/*.rb").sort.each do |path|
      LintTest.header_problems(File.read(path).to_s).each { |problem| found << "#{path}:#{problem}" }
    end
    found.join("|")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_headers_tree")
    t.assert_equal("", headerless, "every class under carat/ has a header comment")

    json = File.read("carat/domain/json.rb").to_s
    ["class Error", "class Parser", "class Writer"].each do |words|
      t.assert_equal(true, header_of(json, words).length > 0, "#{words} of carat/domain/json.rb has a header")
    end

    runner = File.read("carat/drivers/process_runner.rb").to_s
    header = header_of(runner, "class ProcessRunner")
    t.assert_equal(true, header.include?("reader"), "the ProcessRunner header names the reader thread")
    t.assert_equal(true, header.include?("writer"), "the ProcessRunner header names the writer thread")
    t.assert_equal(true, header.include?("escalate thread"), "the ProcessRunner header names the escalate thread")
    t.assert_equal(true, header.include?("Process.detach waiters"), "the ProcessRunner header names the Process.detach waiters")
    t.assert_equal(false, header.include?("the only threads Carat starts"), "the ProcessRunner header no longer claims two threads are all")
    t.finish
  end
end

LintHeadersTreeTest.main if __FILE__ == $0
