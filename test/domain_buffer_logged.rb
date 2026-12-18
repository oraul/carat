require_relative "../carat/domain/buffer"
require_relative "../carat/domain/container_listener"
require_relative "../carat/domain/options"
require_relative "../carat/domain/window"
require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The log state a buffer no longer holds (containers, requirement "A log
# line wraps and is never cut" and "A plugin's list panel has a head row"):
# Buffer carries the bools logged and paneled beside tabbed, which the domain
# asks (a log's gutter, its match count), and the head, the page, and the
# panel of a buffer are kept per buffer id in the LogViews store beside the
# log classes of ContainerListener, a store that no domain test loads.
module DomainBufferLoggedTest
  D = Carat::Domain
  C = Carat::Domain::ContainerListener

  # A scratch buffer with the flags a log or a panel sets.
  #: (bool, bool) -> Carat::Domain::Buffer
  def self.scratch(logged, paneled)
    buffer = D::Buffer.new(lines: ["a"], path: nil, line_ending: "\n")
    buffer.owner = "containers"
    buffer.logged = logged
    buffer.paneled = paneled
    buffer
  end

  # The words the store answers for a buffer id after keeping a log and a
  # panel for 7: head and page shown, panel shown, and the shared ones for
  # any other id.
  #: (Integer) -> String
  def self.kept(id)
    views = C::LogViews.new
    views.keep_log(7, C::LogHead.new(kind: "logs", state: "running", follow: "following"), C::LogPage.new(width: 40))
    views.panel_for(7).set("3", ["q close"])
    "#{views.head_of(id).shown?} #{views.page_of(id).shown?} #{views.panel_of(id).shown?}"
  end

  # The words the store answers for 7 once the id is forgotten.
  #: () -> String
  def self.forgotten
    views = C::LogViews.new
    views.keep_log(7, C::LogHead.new(kind: "logs", state: "running", follow: "following"), C::LogPage.new(width: 40))
    views.panel_for(7).set("3", ["q close"])
    views.forget(7)
    "#{views.head_of(7).shown?} #{views.page_of(7).shown?} #{views.panel_of(7).shown?} #{views.log_ids.length} #{views.panel_ids.length}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_buffer_logged")
    options = D::Options.new

    t.assert_equal([false, false, false], [scratch(false, false).logged, scratch(false, false).paneled, scratch(false, false).counted?], "a buffer is no log and no panel until it is marked, and counts no match")
    t.assert_equal([true, true], [scratch(true, false).counted?, scratch(true, false).logged], "a log counts its matches, as a reading view does")
    t.assert_equal([true, false], [scratch(true, false).tabless?, scratch(false, true).counted?], "a log is tabless until the host marks it tabbed, and a panel counts no match")

    log = D::Window.new(buffer: scratch(true, false))
    plain = D::Window.new(buffer: scratch(false, false))
    t.assert_equal([2, true, 0, false], [log.gutter_width(options), log.sign_column?, plain.gutter_width(options), plain.sign_column?], "a window showing a log has the two cells of the log gutter and its mark column")
    log.width = 40
    t.assert_equal([37, 37], [log.text_width(options), D::Window.log_text_width(40)], "a log's text stops one cell before its edge")

    t.assert_equal(["true true true", "false false false"], [kept(7), kept(8)], "the store answers a kept log's head and page, and the shared empty ones for another id")
    t.assert_equal("false false false 0 0", forgotten(), "a forgotten id answers the shared empty head, page, and panel")
    t.assert_equal([true, true, true], [C::LogViews.new.panel_for(3).shown? == false, C::LogViews.new.head_of(3).equal?(C::LogViews::NO_HEAD), C::LogViews.new.panel_of(3).equal?(C::LogViews::NO_PANEL)], "the store hands the shared ones out for an id it never kept")

    t.finish
  end
end

DomainBufferLoggedTest.main if __FILE__ == $0
