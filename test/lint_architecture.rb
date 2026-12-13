require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rules that tie the code to docs/architecture.md: the port table
# is found by the heading named Ports, with no section number, so a section
# that moves breaks nothing; and a plugin names no Ports:: either, since the
# plugin API is the one thing it may name.
module LintArchitectureTest
  # The rows port_rows reads from a text, as "Port:method,method" joined with
  # a bar. A typed helper: a table value is untyped, and an untyped argument
  # widens the library method it reaches for every test
  # (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.rows(text)
    out = []
    LintTest.port_rows(text.to_s).each do |row|
      names = []
      i = 1
      while i < row.length
        names << Carat::Json.element(row, i).to_s
        i += 1
      end
      out << "#{Carat::Json.element(row, 0)}:#{names.join(",")}"
    end
    out.join("|")
  end

  # The problems of a made-up port set against the rows a text gives, joined
  # with a bar.
  #: (untyped) -> String # a table value is mixed
  def self.problems(text)
    ports = [["ClockPort", "now", "sleep"], ["FilePort", "read", "write"], ["SignalPort", "install"]]
    LintTest.port_problems(ports, LintTest.port_rows(text.to_s)).join("|")
  end

  # Whether the plugin rule refuses a line of code, as "refused" or "".
  #: (untyped) -> String # a table value is mixed
  def self.plugin(line)
    LintTest.plugin_reference?(line.to_s) ? "refused" : ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint_architecture")
    head = "| Port | Methods |\n| --- | --- |\n"
    clock = "| `ClockPort` | `now`, `sleep(seconds)` returning `Time` |\n"
    file = "| `FilePort` | `read(path)` (at most `limit` bytes), `gone` |\n"

    # Rows are [label, a document text, "Port:methods" rows joined with a bar].
    t.table([
      ["a table under a heading named Ports is read", "## Ports\n\n#{head}#{clock}#{file}\n## Next\n\n| `SignalPort` | `install` |\n", "ClockPort:now,sleep|FilePort:read,gone"],
      ["a heading named Ports at the end of the text", "# Doc\n\n## Ports\n\n#{head}#{clock}", "ClockPort:now,sleep"],
      ["a table under another heading is not read", "## Adapters\n\n#{head}#{clock}", ""],
      ["a table after the Ports section is not read", "## Ports\n\n#{head}#{clock}\n## Drivers\n\n#{file}", "ClockPort:now,sleep"],
      ["a heading that only starts with Ports is not the section", "## Ports and drivers\n\n#{head}#{clock}", ""],
      ["a nested heading stays inside the section", "## Ports\n\n#{head}#{clock}\n### The table\n\n#{file}", "ClockPort:now,sleep|FilePort:read,gone"]
    ]) do |text|
      rows(text)
    end

    # Rows are [label, a document text, the problems joined with a bar].
    t.table([
      ["a missing method, an extra one, and a missing row", "## Ports\n\n#{head}#{clock}#{file}", "FilePort#write is missing from the Ports table of docs/architecture.md|the Ports table of docs/architecture.md names FilePort#gone, which FilePort does not define|the Ports table of docs/architecture.md has no row for SignalPort"],
      ["no Ports section at all", "## Adapters\n\n#{head}#{clock}", "the Ports table of docs/architecture.md has no row for ClockPort|the Ports table of docs/architecture.md has no row for FilePort|the Ports table of docs/architecture.md has no row for SignalPort"]
    ]) do |text|
      problems(text)
    end

    # Rows are [label, a line of a plugin file, "refused" or ""].
    t.table([
      ["a plugin naming Ports::", "port = Ports::FilePort.new", "refused"],
      ["a plugin naming Ports:: inside a qualified name", "port = Carat::Ports::ClockPort.new", "refused"],
      ["a plugin naming Ports:: in a comment", "# Ports:: in a comment", ""],
      ["a plugin naming the plugin API", "host = Carat::PluginApi::Host.new", ""],
      ["a plugin naming Domain::", "buffer = Domain::Buffer.new", "refused"]
    ]) do |line|
      plugin(line)
    end

    t.finish
  end
end

LintArchitectureTest.main if __FILE__ == $0
