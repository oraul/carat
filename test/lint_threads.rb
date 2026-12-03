require_relative "../carat/testing"
require_relative "lint"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The lint rule that keeps concurrency in the drivers
# (docs/architecture.md, Concurrency): Thread.new appears only under
# carat/drivers/, and Fiber.new only in carat/drivers/fiber_runner.rb, so the
# rest of the library is one editor thread's synchronous code. The rule reads
# the library and the executables, and a comment or a string literal is no
# call.
module LintThreadsTest
  # The problem thread_problem finds in a line of a file, "" when none. A
  # typed helper: a table value is untyped, and an untyped argument widens
  # the library method it reaches for every test (docs/spinel-notes.md).
  def self.problem(path, line)
    LintTest.thread_problem(path.to_s, line.to_s)
  end

  # The problems of every line of the library and the executables, joined
  # with a bar.
  def self.real
    found = []
    LintTest.source_files.each do |path|
      File.read(path).to_s.each_line.with_index(1) do |line, number|
        message = LintTest.thread_problem(path, line.to_s.strip)
        found << "#{path}:#{number}: #{message}" unless message.empty?
      end
    end
    found.join("|")
  end

  def self.main
    t = Carat::Testing.new("lint_threads")
    thread = "Thread.new { pump(handle, output) }"
    fiber = "fiber = Fiber.new do"
    threads_only = "Thread.new starts a thread only under carat/drivers/, the editor runs on one thread"
    fibers_only = "Fiber.new starts a fiber only in carat/drivers/fiber_runner.rb"

    # Rows are [label, [a path, a line of its code], the problem or ""].
    t.cases([
      ["Thread.new in a driver passes", ["carat/drivers/process_runner.rb", thread], ""],
      ["Thread.new in a use case is refused", ["carat/use_cases/save.rb", thread], threads_only],
      ["Thread.new in a plugin is refused", ["carat/plugins/explorer/plugin.rb", thread], threads_only],
      ["Thread.new in a double is refused", ["carat/doubles/clock.rb", thread], threads_only],
      ["Thread.new in the entities is refused when qualified", ["carat/domain/json.rb", "::Thread.new { work }"], threads_only],
      ["Thread.new in an executable is refused", ["bin/carat.rb", thread], threads_only],
      ["Thread.new in a comment is no call", ["carat/domain/json.rb", "# Thread.new starts a thread"], ""],
      ["Thread.new in a string is no call", ["carat/domain/json.rb", "STDOUT.puts \"Thread.new\""], ""],
      ["a name ending in Thread is no Thread", ["carat/domain/json.rb", "WorkThread.new(x)"], ""],
      ["Fiber.new in the fiber runner passes", ["carat/drivers/fiber_runner.rb", fiber], ""],
      ["Fiber.new in another driver is refused", ["carat/drivers/process_runner.rb", fiber], fibers_only],
      ["Fiber.new in a use case is refused", ["carat/use_cases/save.rb", fiber], fibers_only],
      ["Fiber.yield creates nothing", ["carat/use_cases/save.rb", "Fiber.yield"], ""]
    ]) do |input|
      problem(input[0], input[1])
    end

    t.assert_equal("", real, "the library and the executables start threads and fibers only where the rule allows")
    t.finish
  end
end

LintThreadsTest.main if __FILE__ == $0
