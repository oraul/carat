require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The themes section of docs/compatibility.md states the number of UI
# groups the editor knows (Highlight::SYNTAX_FIRST) and names each group
# added after TabLineName, StartSparkle and Shadow the last.
module DocsThemeGroupsReviewTest
  H = Carat::Domain::Highlight

  # The line of a text that holds a needle, or an empty string.
  #: (String, String) -> String
  def self.line_with(text, needle)
    text.split("\n").each do |line|
      return line if line.include?(needle)
    end
    ""
  end

  # The names, joined by a comma, of the groups from first up to last that
  # a line does not hold.
  #: (String, Integer, Integer) -> String
  def self.missing(line, first, last)
    out = []
    i = first
    while i <= last
      name = H::NAMES[i].to_s
      out << name unless line.include?("`#{name}`")
      i += 1
    end
    out.join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_theme_groups_review")
    doc = File.read("docs/compatibility.md")
    line = line_with(doc, "The editor knows")

    t.assert_true(line.include?("The editor knows #{H::SYNTAX_FIRST} UI groups"), "the count is the number of UI groups")
    t.assert_equal("", missing(line, H::DIAGNOSTIC_UNDERLINE, H::SHADOW), "every group from DiagnosticUnderline to Shadow is named")
    t.assert_true(line.include?("`StartGemLeft` and `StartGemRight`") && line.include?("`SidebarProject`, `SidebarDot`, and `SidebarBranch`"), "the gem's two seams and the sidebar head's three groups are named together")

    t.finish
  end
end

DocsThemeGroupsReviewTest.main if __FILE__ == $0
