require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A background the terminal reports after the first frame is a change of
# the screen: the pump that read it returns true, so the main loop renders
# and the screen presenter repaints in the reported variant, with no key
# and no resize.
module AdaptersInputControllerBackgroundTest
  # Pumps until a turn reports nothing changed, at most 20 turns; true
  # when one did, false when every turn reported a change.
  #: (Carat::Adapters::InputController, Carat::Domain::EditorState) -> bool
  def self.settle(controller, state)
    turns = 0
    while turns < 20
      return true unless controller.pump(state)
      turns += 1
    end
    false
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_input_controller_background")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.default(files, 10, 40)
    h.open("a.txt")
    controller = h.assembly.controller
    state = h.assembly.state

    t.assert_true(settle(controller, state), "the pump is idle once nothing changes")
    h.terminal.answer_background(Carat::Domain::TerminalBackground::LIGHT)
    t.assert_true(controller.pump(state), "an answer that arrives after the first frame makes the pump report a change")
    t.assert_true(settle(controller, state), "the same answer, seen again, changes nothing")

    # The idle task goes to the port as its own kind: the private submit
    # that handed it over as the base task is gone at the pinned Spinel.
    t.assert_equal(false, Carat::Adapters::InputController.private_method_defined?(:submit), "no private submit hands the idle task to the port as its base")

    t.finish
  end
end

AdaptersInputControllerBackgroundTest.main if __FILE__ == $0
