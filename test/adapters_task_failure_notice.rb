require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A background task that failed raises one error notification (docs/design.md
# section 8): the port's failure text at the error level, kept in the
# messages, once until :tasks is opened, and never twice with the same text.
#
# Scenario: A failed task raises one error notification kept in the messages.
# Scenario: Failures after it raise none until the tasks are opened.
# Scenario: Opening the tasks lets the next failure through, never the same text.
# Scenario: The notification text carries no control character.
module AdaptersTaskFailureNoticeTest
  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_task_failure_notice")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.default(files, 10, 40)
    h.open("a.txt")
    controller = h.assembly.controller
    state = h.assembly.state
    notices = h.assembly.notices
    history = h.assembly.message_history
    error = Carat::Domain::MessageHistory::ERROR
    while controller.pump(state)
    end
    shown = notices.count
    kept = history.count

    # Scenario: A failed task raises one error notification kept in the messages.
    t.assert_equal([shown, kept], [notices.count, history.count], "a pump with no failure raises nothing")
    h.tasks.fail_with("Format buffer failed: no formatter")
    t.assert_true(controller.pump(state), "a failure changes what the screen shows")
    t.assert_equal([shown + 1, "Format buffer failed: no formatter", error, kept + 1], [notices.count, notices.text_at(shown), notices.level_at(shown), history.count], "the failure is one error notification, kept in the messages")
    while controller.pump(state)
    end
    t.assert_equal([shown + 1, kept + 1], [notices.count, history.count], "the notification is raised once")

    # Scenario: Failures after it raise none until the tasks are opened.
    h.tasks.fail_with("Format buffer failed: disk full")
    controller.pump(state)
    t.assert_equal([shown + 1, kept + 1], [notices.count, history.count], "another failure of that task raises none before the tasks are opened")

    # Scenario: Opening the tasks lets the next failure through, never the same text.
    notices.reopen_failures
    h.tasks.fail_with("Format buffer failed: no formatter")
    controller.pump(state)
    t.assert_equal([shown + 1, kept + 1], [notices.count, history.count], "the text just told is never told twice")
    h.tasks.fail_with("A background task failed: disk full")
    t.assert_true(controller.pump(state), "a failure after the tasks were opened changes the screen")
    t.assert_equal([shown + 2, "A background task failed: disk full", error, kept + 2], [notices.count, notices.text_at(shown + 1), notices.level_at(shown + 1), history.count], "a failure with another text is told once the tasks were opened")

    # Scenario: The notification text carries no control character.
    notices.reopen_failures
    h.tasks.fail_with("Odd\e]0;t\a failed: a\tb")
    controller.pump(state)
    t.assert_equal([shown + 3, "Odd]0;t failed: a b"], [notices.count, notices.text_at(shown + 2)], "the text is cleaned of control characters before it is shown")

    t.finish
  end
end

AdaptersTaskFailureNoticeTest.main if __FILE__ == $0
