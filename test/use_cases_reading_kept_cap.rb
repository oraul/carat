require_relative "../carat/doubles/editor_harness"
require_relative "../carat/doubles/memory_files"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The views a link was followed from (markdown-reading, requirement "The
# reading view steps between links and follows them"), the scenario:
# Kept views are bounded.
# Each stays listed for <C-o> while no window shows it, but at most
# BufferList::KEPT_LIMIT of them do, the oldest leaving the list as any
# scratch buffer, so a walk back by q or a buffer switch never leaves more
# and more stale views behind.
module UseCasesReadingKeptCapTest
  # A 24 by 80 editor on c0.md, a chain of files c0.md to c11.md each
  # linking the next, c0.md shown as a reading view, the cursor on its
  # link.
  #: () -> Carat::Doubles::EditorHarness
  def self.chain
    files = Carat::Doubles::MemoryFiles.new
    n = 0
    while n < 12
      files.put("c#{n}.md", "# C#{n}\n\nSee [next](c#{n + 1}.md) now.\n")
      n += 1
    end
    h = Carat::Doubles::EditorHarness.default(files, 24, 80)
    h.open("c0.md")
    h.type("<Space>dr")
    h
  end

  # The number of listed buffers after the link of each view has been
  # followed count times, then the keys typed.
  #: (Integer, String) -> String
  def self.after(count, keys)
    h = chain
    done = 0
    while done < count
      h.type("]l")
      h.type("<CR>")
      done += 1
    end
    h.type(keys)
    h.buffer_paths.length.to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("use_cases_reading_kept_cap")

    # Rows are [label, [count, keys], expected]: the listed buffers, a file
    # for each step and the first, the view shown, and the views kept.
    t.cases([
      ["a few views followed from are all kept", [3, ""], "8"],
      ["views up to the limit are all kept", [8, ""], "18"],
      ["the oldest view past the limit leaves the list", [9, ""], "19"],
      ["the list holds no more than the limit however many follow", [10, ""], "20"],
      ["<C-o> still comes back to the newest view followed from", [10, "<C-o>"], "19"]
    ]) do |input|
      after(input[0].to_i, input[1].to_s)
    end

    t.finish
  end
end

UseCasesReadingKeptCapTest.main if __FILE__ == $0
