require_relative "../carat/domain/completion_docs"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The documentation record of a completion answer: a candidate asked to
# resolve, and the text a resolve answer holds for it.
module DomainCompletionDocsTest
  D = Carat::Domain

  # A record holding three candidates: one to resolve, one with its
  # documentation held, one more to resolve.
  #: () -> Carat::Domain::CompletionDocs
  def self.sample
    docs = D::CompletionDocs.new
    docs.add("", D::CompletionDocs::TO_RESOLVE)
    docs.add("held", D::CompletionDocs::HELD)
    docs.add("", D::CompletionDocs::TO_RESOLVE)
    docs
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_completion_docs")

    docs = sample
    docs.asked(0)
    t.assert_equal([false, D::CompletionDocs::ASKED, 0], [docs.to_resolve?(0), docs.known[0], docs.sent_index], "an asked candidate is no more to resolve and is the one in flight")
    t.assert_equal(true, docs.to_resolve?(2), "another candidate is still to resolve")
    docs.asked(9)
    docs.asked(-1)
    t.assert_equal([0, 3], [docs.sent_index, docs.known.length], "a candidate out of the answer is not asked")

    docs.resolve_text(0, "Ends the block.")
    t.assert_equal(["Ends the block.", D::CompletionDocs::HELD, true], [docs.text_at(0), docs.known[0], docs.arrived], "a resolved text is held and marked arrived")

    docs = sample
    docs.asked(2)
    docs.resolve_text(2, "")
    t.assert_equal(["", D::CompletionDocs::HELD, false], [docs.text_at(2), docs.known[2], docs.arrived], "an empty resolved text is held for good and marks nothing arrived")

    docs = sample
    docs.resolve_text(7, "lost")
    docs.resolve_text(-1, "lost")
    t.assert_equal([false, ["", "held", ""]], [docs.arrived, docs.texts], "a text for a candidate out of the answer is dropped")

    t.finish
  end
end

DomainCompletionDocsTest.main if __FILE__ == $0
