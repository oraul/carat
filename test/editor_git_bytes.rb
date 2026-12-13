require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A file name holding bytes that are not UTF-8: the host fails a program
# task whole on such output, so the panel shows the host's message as its
# one row in place of the list, never the raw bytes, and the rows of an
# earlier list are gone, so no key acts on a file of it. SafeText shows a
# name that does reach a row with each such byte as "?".
module EditorGitBytesTest
  SAFE = "git -c protocol.ext.allow=never -c core.fsmonitor=false"
  TOPLEVEL = "#{SAFE} --no-optional-locks rev-parse --show-toplevel"
  STATUS = "#{SAFE} -C /project --no-optional-locks status --porcelain -z --untracked-files=all"
  MESSAGE = "git answered bytes that are not UTF-8"

  # A trusted editor over a.txt in a repository at /project whose status is
  # the text.
  #: (String) -> Carat::Doubles::EditorHarness
  def self.repository(status)
    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\n")
    config = Carat::Doubles::FixedConfig.with_user("language.trusted_roots /project\nplugin.git.width 40\n")
    h = Carat::Doubles::EditorHarness.new(files: files, config: config, rows: 24, cols: 80, plugins: [Carat::Plugins::Git::Plugin.new])
    h.processes.install("git")
    h.processes.script(TOPLEVEL, "/project\n")
    h.processes.script(STATUS, status)
    h.open("a.txt")
    h
  end

  # The lines of the panel's buffer, [] when it is not listed.
  #: (Carat::Doubles::EditorHarness) -> Array[String]
  def self.panel_lines(h)
    s = h.assembly.buffers
    i = 0
    while i < s.count
      b = s.buffer_at(i)
      return b.lines if b.title == "git"
      i += 1
    end
    [""].drop(1)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_git_bytes")

    # Scenario "A name that is not UTF-8 shows safe".
    h = repository(" M a.txt\0?? a\xFFb\0")
    h.type(" gs")
    h.wait
    t.assert_equal([MESSAGE], panel_lines(h), "a status holding a name that is not UTF-8 shows the host's message as the panel's one row")
    t.assert_equal(true, h.message.include?("not UTF-8"), "and the message row says so")
    t.assert_equal(true, panel_lines(h).join("").valid_encoding?, "no raw byte reaches the panel")

    # Scenario "A list is replaced by the message and no key acts on it".
    h = repository(" M a.txt\0")
    h.type(" gs")
    h.wait
    h.processes.script(STATUS, " M a.txt\0?? a\xFFb\0")
    h.type("R")
    h.wait
    t.assert_equal([MESSAGE], panel_lines(h), "a refresh that meets such a name replaces the list by the message")
    before = h.processes.captured.length
    h.type("s")
    h.type("u")
    h.type("<CR>")
    h.wait
    t.assert_equal([before, 2], [h.processes.captured.length, h.window_count], "s, u, and Enter on the message row run no git and open nothing")

    # The sanitizer shows an invalid byte as a question mark.
    t.assert_equal("a?b", Carat::Plugins::Git::SafeText.of("a\xFFb"), "a byte that is not UTF-8 is shown as a question mark")

    t.finish
  end
end

EditorGitBytesTest.main if __FILE__ == $0
