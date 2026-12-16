require_relative "../carat/domain/running_task"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainRunningTaskTest
  # A running task's readers carry names no other class of the program
  # shares, so a call through a list of tasks resolves (a shared name
  # leaves it unresolved, and a build fails on it: docs/spinel-notes.md).
  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_running_task")

    task = Carat::Domain::RunningTask.new(id: 3, owner: "editor", task_label: "idle work", submitted_at: 4.0)
    t.assert_equal([3, "editor", "idle work", 4.0], [task.id, task.owner, task.task_label, task.submitted_at], "a running task names its id, owner, label, and submit time")
    t.assert_equal(2.5, task.age(6.5), "age is the time since the submit")

    t.finish
  end
end

DomainRunningTaskTest.main if __FILE__ == $0
