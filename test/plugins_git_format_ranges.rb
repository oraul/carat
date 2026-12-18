require_relative "../carat/plugins/explorer/git_state"
require_relative "../carat/plugins/git/safe_text"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# SafeText of the git plugin shows each invisible format character as a
# space, and the explorer's GitState.odd_code? finds the same characters,
# so a name holding one cannot pass for the name without it. Besides the
# characters both held, the Mongolian vowel separator (U+180E), the
# prepended concatenation marks (U+0600 to U+0605, U+06DD, U+070F, U+08E2),
# and the musical format controls (U+1D173 to U+1D17A) count as invisible.
# Both answer the same for every code point of the table.
module PluginsGitFormatRangesTest
  CASES = [
    ["the Mongolian vowel separator", "\u{180E}", true],
    ["the first prepended concatenation mark", "\u{0600}", true],
    ["the last prepended concatenation mark of the Arabic block", "\u{0605}", true],
    ["the Arabic end of ayah", "\u{06DD}", true],
    ["the Syriac abbreviation mark", "\u{070F}", true],
    ["the Arabic disputed end of ayah", "\u{08E2}", true],
    ["the first musical format control", "\u{1D173}", true],
    ["the last musical format control", "\u{1D17A}", true],
    ["a letter", "e", false],
    ["an Arabic comma", "\u{060C}", false],
    ["the character before the Mongolian vowel separator", "\u{180D}", false],
    ["the character after the Mongolian vowel separator", "\u{180F}", false],
    ["the Syriac letter after the abbreviation mark", "\u{0710}", false],
    ["the Arabic small high tah after the disputed end of ayah", "\u{08E3}", false],
    ["the musical symbol before the format controls", "\u{1D172}", false],
    ["the musical symbol after the format controls", "\u{1D17B}", false]
  ]

  #: () -> void
  def self.main
    t = Carat::Testing.new("plugins_git_format_ranges")

    # Scenario "An invisible format character shows as a space".
    CASES.each do |row|
      char = row[1].to_s
      shown = row[2] == true ? "a b" : "a#{char}b"
      t.assert_equal(shown, Carat::Plugins::Git::SafeText.of("a#{char}b"), "the panel shows #{row[0]} as #{row[2] == true ? "a space" : "itself"}")
      t.assert_equal(row[2], Carat::Plugins::Explorer::GitState.odd_code?(char.ord), "the explorer #{row[2] == true ? "finds" : "does not find"} #{row[0]}")
    end

    t.finish
  end
end

PluginsGitFormatRangesTest.main if __FILE__ == $0
