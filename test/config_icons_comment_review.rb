require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The comment above option.icons in config/default.caratrc and in its
# mirror says the ascii set draws the progress spinner, not a bar.
module ConfigIconsCommentReviewTest
  # The text of the comment lines above the first line of a text that
  # starts with option.icons, joined by a space.
  #: (String) -> String
  def self.comment_above(text)
    lines = text.split("\n")
    i = 0
    while i < lines.length
      if lines[i].strip.start_with?("option.icons ")
        out = []
        j = i - 1
        while j >= 0 && lines[j].strip.start_with?("#")
          out << lines[j].strip
          j -= 1
        end
        return out.reverse.join(" ")
      end
      i += 1
    end
    ""
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("config_icons_comment_review")
    file = comment_above(File.read("config/default.caratrc"))
    mirror = comment_above(Carat::Domain::DEFAULT_CARATRC)
    source = comment_above(File.read("carat/domain/default_config.rb"))

    t.assert_true(file.include?("ascii"), "the comment above option.icons is found")
    t.assert_true(file.include?("progress spinner") && !file.include?("progress bar"), "config/default.caratrc says progress spinner")
    t.assert_equal(file, mirror, "the compiled mirror holds the same comment")
    t.assert_true(source.include?("progress spinner") && !source.include?("progress bar"), "default_config.rb says progress spinner")

    t.finish
  end
end

ConfigIconsCommentReviewTest.main if __FILE__ == $0
