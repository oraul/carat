require_relative "../carat/domain/buffer_feed"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# BufferFeed#clear is declared to answer nothing: a method ending on the
# array it stores would hand that array to its caller, which makes Spinel
# keep the array boxed and refuse its pinned element type
# (docs/spinel-notes.md).
module DomainBufferFeedVoidTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_buffer_feed_void")

    feed = Carat::Domain::BufferFeed.new
    feed.note("open", 1, "a.txt", "")
    feed.note("close", 1, "a.txt", "")
    t.assert_equal(2, feed.count, "two notices are recorded")
    t.assert_equal(true, feed.clear.nil?, "clearing the feed answers nothing")
    t.assert_equal(0, feed.count, "a clear drops every notice")

    t.finish
  end
end

DomainBufferFeedVoidTest.main if __FILE__ == $0
