require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The git plugin's SafeText shows each invisible format character as a
# space, and the explorer's GitState.odd_code? finds the same characters,
# so two file names that differ only by one look different, or are marked:
# the soft hyphen, the word joiner and the invisible operators (U+2060 to
# U+206F), the interlinear annotation marks (U+FFF9 to U+FFFB), and the
# tag characters (U+E0000 to U+E007F), besides the ones both already held.
# Both answer the same for every code point of the table.
module PluginsGitInvisibleTest
  # Each row: a name and a character; HIDDEN holds the invisible ones, SHOWN the visible ones next to them.
  HIDDEN = [
    ["a soft hyphen", "\u{00AD}"],
    ["a word joiner", "\u{2060}"],
    ["a function application mark", "\u{2061}"],
    ["an invisible plus", "\u{2064}"],
    ["a reserved code point between the invisible operators", "\u{2065}"],
    ["an inhibit symmetric swapping mark", "\u{206A}"],
    ["a nominal digit shapes mark", "\u{206F}"],
    ["an interlinear annotation anchor", "\u{FFF9}"],
    ["an interlinear annotation terminator", "\u{FFFB}"],
    ["the tag space", "\u{E0020}"],
    ["the first tag character", "\u{E0000}"],
    ["the last tag character", "\u{E007F}"],
    ["a zero-width space already held", "\u{200B}"],
    ["a right-to-left override already held", "\u{202E}"],
    ["the byte order mark already held", "\u{FEFF}"]
  ]
  SHOWN = [
    ["a letter", "e"],
    ["a plain space", " "],
    ["a section sign next to the soft hyphen", "\u{00A7}"],
    ["a registered sign", "\u{00AE}"],
    ["a hyphen", "\u{2010}"],
    ["a superscript zero after the invisible operators", "\u{2070}"],
    ["the object replacement character", "\u{FFFC}"],
    ["the replacement character", "\u{FFFD}"],
    ["the first code point after the tag block", "\u{E0080}"]
  ]

  def self.main
    t = Carat::Testing.new("plugins_git_invisible")

    # Scenario "An invisible format character shows as a space".
    HIDDEN.each do |row|
      char = row[1].to_s
      t.assert_equal(["a b", true], [Carat::Plugins::Git::SafeText.of("a#{char}b"), Carat::Plugins::Explorer::GitState.odd_code?(char.ord)], "#{row[0]} is blanked by the panel and found by the explorer")
    end
    SHOWN.each do |row|
      char = row[1].to_s
      t.assert_equal(["a#{char}b", false], [Carat::Plugins::Git::SafeText.of("a#{char}b"), Carat::Plugins::Explorer::GitState.odd_code?(char.ord)], "#{row[0]} is kept by both")
    end

    # The explorer shows each such character as ?, and marks the row.
    t.assert_equal(["a?b", true], [Carat::Plugins::Explorer::GitState.shown("a\u{2060}b"), Carat::Plugins::Explorer::GitState.odd?("a\u{2060}b")], "a path with a word joiner is marked and shown with a question mark")

    t.finish
  end
end

PluginsGitInvisibleTest.main if __FILE__ == $0
