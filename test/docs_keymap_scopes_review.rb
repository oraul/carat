require_relative "../carat/testing"

# The test is this module's main. A shard of test/runner runs it by name
# with the other tests of its program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The configuration paragraph of docs/architecture.md lists the scopes of a
# configuration line: each keymap scope the editor binds in (keymap.pick,
# keymap.reading, and keymap.logs of the log view) is named in it.
module DocsKeymapScopesReviewTest
  # The line of a text that holds a needle, or an empty string.
  #: (String, String) -> String
  def self.line_with(text, needle)
    text.split("\n").each do |line|
      return line if line.include?(needle)
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("docs_keymap_scopes_review")
    line = line_with(File.read("docs/architecture.md"), "The scopes are `option.<name>`")

    t.assert_true(line.include?("`keymap.pick`") && line.include?("`keymap.reading`"), "the scope list names keymap.pick and keymap.reading")
    t.assert_true(line.include?("`keymap.logs`"), "the scope list names keymap.logs of the log view")

    t.finish
  end
end

DocsKeymapScopesReviewTest.main if __FILE__ == $0
