require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module AdaptersIdleTasksTest
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\nthree\n")
    h = Carat::Doubles::EditorHarness.default(files, 10, 40)
    h.open("a.txt")
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_idle_tasks")

    # An idle read submits the idle work to the async port as one task, which
    # the port runs, parking between its slices (the services' poll, the four
    # arrived answers, the notices, then the plugins' first idle).
    h = editor
    h.wait
    t.assert_equal([1, 6], [h.tasks.submitted, h.tasks.passes], "an idle read submits the idle work, which passes between its slices")
    h.wait
    t.assert_equal([2, 12], [h.tasks.submitted, h.tasks.passes], "each idle read submits it again once the last one ended")

    # A read that holds a key submits none: the idle work never runs while a
    # key waits.
    h.type("j")
    t.assert_equal([2, 12], [h.tasks.submitted, h.tasks.passes], "a key read submits no idle work")

    # An idle task that served nothing leaves the screen as it was: the
    # redraw is asked by the task's result, not by its ending.
    state = h.assembly.state
    changed = h.assembly.controller.pump(state)
    t.assert_equal([3, false], [h.tasks.submitted, changed], "an idle task that served nothing draws nothing")

    # An idle task that served something draws: a notice whose time came is
    # dropped by the task, and the pump says the screen changed.
    h = editor
    state = h.assembly.state
    h.assembly.notices.add("saved", Carat::Domain::MessageHistory::INFO, h.clock.now)
    h.clock.advance(1000.0)
    changed = h.assembly.controller.pump(state)
    t.assert_equal([1, 0, true], [h.tasks.submitted, h.assembly.notices.count, changed], "an idle task that served a notice's expiry draws")

    t.finish
  end
end

AdaptersIdleTasksTest.main if __FILE__ == $0
