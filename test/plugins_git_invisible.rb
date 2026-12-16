require_relative "../carat/plugins/explorer/git_state"
require_relative "../carat/plugins/git/safe_text"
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
  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_git_invisible")

    # Scenario "An invisible format character shows as a space".
    t.table([
      ["a soft hyphen", "\u{00AD}", "a b"],
      ["a word joiner", "\u{2060}", "a b"],
      ["a function application mark", "\u{2061}", "a b"],
      ["an invisible plus", "\u{2064}", "a b"],
      ["a reserved code point between the invisible operators", "\u{2065}", "a b"],
      ["an inhibit symmetric swapping mark", "\u{206A}", "a b"],
      ["a nominal digit shapes mark", "\u{206F}", "a b"],
      ["an interlinear annotation anchor", "\u{FFF9}", "a b"],
      ["an interlinear annotation terminator", "\u{FFFB}", "a b"],
      ["the first tag character", "\u{E0000}", "a b"],
      ["the tag space", "\u{E0020}", "a b"],
      ["the last tag character", "\u{E007F}", "a b"],
      ["a zero-width space", "\u{200B}", "a b"],
      ["a right-to-left override", "\u{202E}", "a b"],
      ["the byte order mark", "\u{FEFF}", "a b"]
    ]) do |char|
      Carat::Plugins::Git::SafeText.of("a#{char.to_s}b")
    end
    t.table([
      ["a letter", "e", "aeb"],
      ["a plain space", " ", "a b"],
      ["a section sign", "\u{00A7}", "a\u{00A7}b"],
      ["a registered sign", "\u{00AE}", "a\u{00AE}b"],
      ["a hyphen", "\u{2010}", "a\u{2010}b"],
      ["a superscript zero after the invisible operators", "\u{2070}", "a\u{2070}b"],
      ["the object replacement character", "\u{FFFC}", "a\u{FFFC}b"],
      ["the replacement character", "\u{FFFD}", "a\u{FFFD}b"],
      ["the first code point after the tag block", "\u{E0080}", "a\u{E0080}b"]
    ]) do |char|
      Carat::Plugins::Git::SafeText.of("a#{char.to_s}b")
    end
    t.table([
      ["a soft hyphen", "\u{00AD}", true],
      ["a word joiner", "\u{2060}", true],
      ["a function application mark", "\u{2061}", true],
      ["an invisible plus", "\u{2064}", true],
      ["a reserved code point between the invisible operators", "\u{2065}", true],
      ["an inhibit symmetric swapping mark", "\u{206A}", true],
      ["a nominal digit shapes mark", "\u{206F}", true],
      ["an interlinear annotation anchor", "\u{FFF9}", true],
      ["an interlinear annotation terminator", "\u{FFFB}", true],
      ["the first tag character", "\u{E0000}", true],
      ["the tag space", "\u{E0020}", true],
      ["the last tag character", "\u{E007F}", true],
      ["a zero-width space", "\u{200B}", true],
      ["a right-to-left override", "\u{202E}", true],
      ["the byte order mark", "\u{FEFF}", true]
    ]) do |char|
      Carat::Plugins::Explorer::GitState.odd_code?(char.to_s.ord)
    end
    t.table([
      ["a letter", "e", false],
      ["a plain space", " ", false],
      ["a section sign", "\u{00A7}", false],
      ["a registered sign", "\u{00AE}", false],
      ["a hyphen", "\u{2010}", false],
      ["a superscript zero after the invisible operators", "\u{2070}", false],
      ["the object replacement character", "\u{FFFC}", false],
      ["the replacement character", "\u{FFFD}", false],
      ["the first code point after the tag block", "\u{E0080}", false]
    ]) do |char|
      Carat::Plugins::Explorer::GitState.odd_code?(char.to_s.ord)
    end

    t.finish
  end
end

PluginsGitInvisibleTest.main if __FILE__ == $0
