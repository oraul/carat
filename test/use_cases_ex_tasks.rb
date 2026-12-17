require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/fake_containers"
require_relative "../carat/doubles/fake_language_services"
require_relative "../carat/doubles/fake_processes"
require_relative "../carat/doubles/manual_async"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# :tasks shows the port's report as a listing like :messages (docs/design.md
# section 8): several rows with the hit-enter prompt, one row on the message
# row, and nothing at all as `No background tasks`; :tasks clear forgets the
# failures and the slowest step; opening :tasks lets the next failure raise
# its notification again.
#
# Scenario: With nothing to list :tasks says so on the message row.
# Scenario: Several rows are a listing that the history does not keep.
# Scenario: One row shows on the message row.
# Scenario: :tasks clear forgets the report and shows nothing.
# Scenario: Another argument is refused and clears nothing.
# Scenario: :tasks is an ex command with a description.
# Scenario: Opening :tasks lets the next failure raise its notification.
# Scenario: The text of the report is cleaned of control characters.
module UseCasesExTasksTest
  #: () -> Carat::Doubles::EditorHarness
  def self.editor
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.default(files, 12, 60)
    h.open("a.txt")
    h.state.message_history.clear
    h
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_ex_tasks")

    # Scenario: With nothing to list :tasks says so on the message row.
    h = editor
    h.type(":tasks<CR>")
    t.assert_equal("No background tasks", h.message_row.strip, "nothing to list reads No background tasks on the message row")

    # Scenario: Several rows are a listing that the history does not keep.
    h = editor
    listing = "Failed        Format buffer   2 min  no formatter\nSlowest step  Build index    212 ms"
    h.tasks.report_with(listing)
    kept = h.state.message_history.count
    h.type(":tasks<CR>")
    t.assert_equal([listing, true, kept], [h.state.message, h.state.list_message?, h.state.message_history.count], "the rows are the message, a listing with the hit-enter prompt, and the output is not kept")

    # Scenario: One row shows on the message row.
    h = editor
    h.tasks.report_with("Slowest step  Build index  212 ms")
    h.type(":tasks<CR>")
    t.assert_equal(["Slowest step  Build index  212 ms", false], [h.message_row.strip, h.state.list_message?], "one row is no listing")

    # Scenario: :tasks clear forgets the report and shows nothing.
    h = editor
    h.tasks.report_with("Failed  Job  1.0 s  broke")
    h.type(":tasks clear<CR>")
    t.assert_equal([1, "", ""], [h.tasks.cleared, h.state.message, h.message_row.strip], ":tasks clear asks the port to forget and shows nothing")
    h.type(":tasks<CR>")
    t.assert_equal("No background tasks", h.message_row.strip, "after the clear there is nothing to list")

    # Scenario: Another argument is refused and clears nothing.
    h = editor
    h.type(":tasks all<CR>")
    t.assert_equal([0, "✖ E475: Invalid argument: all"], [h.tasks.cleared, h.message_row.strip], "an argument but clear is refused")

    # Scenario: :tasks is an ex command with a description.
    t.assert_equal("Show the background tasks", h.assembly.commands.describe("tasks"), "the palette lists :tasks with its description")

    # Scenario: Opening :tasks lets the next failure raise its notification.
    h = editor
    notices = h.assembly.notices
    shown = notices.count
    h.tasks.fail_with("Format buffer failed: no formatter")
    h.wait
    t.assert_equal(shown + 1, notices.count, "a failure raises one notification")
    h.tasks.fail_with("Format buffer failed: disk full")
    h.wait
    t.assert_equal(shown + 1, notices.count, "a second failure of the same task raises none before :tasks is opened")
    h.type(":tasks<CR>")
    h.tasks.fail_with("Format buffer failed: disk full")
    h.wait
    t.assert_equal([shown + 2, "Format buffer failed: disk full"], [notices.count, notices.text_at(shown + 1)], "after :tasks is opened a failure of that task raises its notification again")

    # Scenario: The text of the report is cleaned of control characters.
    h = editor
    h.tasks.report_with("Failed  Job\e]0;t\a  1.0 s  a\tb\nRunning  Fetch  0.4 s  git")
    h.type(":tasks<CR>")
    t.assert_equal("Failed  Job]0;t  1.0 s  a b\nRunning  Fetch  0.4 s  git", h.state.message, "a control character of a cell is dropped and a tab is a space")

    t.finish
  end
end

UseCasesExTasksTest.main if __FILE__ == $0
