require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The failure notification is raised once per task until :tasks is opened,
# a task being told by its label (docs/design.md section 8): a failure of
# another task is told too, a second failure of the same task is not.
#
# Scenario: A failure of another task raises its own notification.
# Scenario: Another failure of a task already told raises none.
# Scenario: Opening the tasks lets that task be told again.
module AdaptersTaskFailurePertaskTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_task_failure_pertask")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.default(files, 10, 40)
    h.open("a.txt")
    controller = h.assembly.controller
    state = h.assembly.state
    notices = h.assembly.notices
    while controller.pump(state)
    end
    shown = notices.count

    # Scenario: A failure of another task raises its own notification.
    h.tasks.fail_with("Format buffer failed: no formatter")
    controller.pump(state)
    h.tasks.fail_with("Open file failed: no such file")
    controller.pump(state)
    t.assert_equal([shown + 2, "Open file failed: no such file"], [notices.count, notices.text_at(shown + 1)], "the failure of a second task is told")

    # Scenario: Another failure of a task already told raises none.
    h.tasks.fail_with("Format buffer failed: timed out")
    controller.pump(state)
    t.assert_equal(shown + 2, notices.count, "a second failure of a task already told raises none")

    # Scenario: Opening the tasks lets that task be told again.
    controller.tasks_opened
    h.tasks.fail_with("Format buffer failed: timed out")
    controller.pump(state)
    t.assert_equal([shown + 3, "Format buffer failed: timed out"], [notices.count, notices.text_at(shown + 2)], "a task is told again once the tasks were opened")

    t.finish
  end
end

AdaptersTaskFailurePertaskTest.main if __FILE__ == $0
