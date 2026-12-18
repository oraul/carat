require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The archived proposal of containers-log-view is true to what the delivery
# touched: docs/architecture.md, edited by finding 9.4 to name keymap.logs,
# is not on its list of unchanged docs, and its Impact section names it.
module DocsLogProposalReviewTest
  # The text of a proposal from a heading to the next heading, or "".
  #: (String, String) -> String
  def self.section(text, heading)
    out = ""
    inside = false
    text.split("\n").each do |line|
      if line.start_with?("## ")
        inside = line == heading
      elsif inside
        out += line + "\n"
      end
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_log_proposal_review")
    text = File.read("openspec/changes/archive/2026-12-18-containers-log-view/proposal.md")
    unchanged = section(text, "## Docs left unchanged")
    impact = section(text, "## Impact")

    t.assert_true(unchanged.include?("docs/compatibility.md"), "the unchanged list still names the compatibility doc")
    t.assert_true(!unchanged.include?("docs/architecture.md"), "the unchanged list does not name docs/architecture.md")
    t.assert_true(impact.include?("docs/architecture.md"), "the impact section names docs/architecture.md")

    t.finish
  end
end

DocsLogProposalReviewTest.main if __FILE__ == $0
