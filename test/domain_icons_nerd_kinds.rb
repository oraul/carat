require_relative "../carat/domain/display_width"
require_relative "../carat/domain/icons"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Scenario "The nerd kinds each have their own glyph": the nerd method,
# function, and constructor kinds stop sharing one code point.
module DomainIconsNerdKindsTest
  D = Carat::Domain
  I = Carat::Domain::Icons

  # The code point of a nerd glyph, 0 for an empty or unknown one.
  #: (String) -> Integer
  def self.code_of(name)
    codes = I.glyph(name, "nerd").codepoints
    codes.empty? ? 0 : codes[0]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_icons_nerd_kinds")
    own = ["kind_method", "kind_function", "kind_constructor"]
    kinds = I::NAMES.select { |name| name.start_with?("kind_") }

    # Rows are [label, name, [one code point, in the nf-cod range, one cell]].
    t.table(own.map { |name| ["the nerd #{name} is one code point in the nf-cod range, one cell wide", name, [1, true, 1]] }) do |name|
      glyph = I.glyph(name.to_s, "nerd")
      code = code_of(name.to_s)
      [glyph.codepoints.length, code >= 0xEA60 && code <= 0xEBEB, D::DisplayWidth.of(code)]
    end

    # Rows are [label, name, the names holding its nerd glyph].
    t.table(own.map { |name| ["the nerd #{name} glyph is held by #{name} alone", name, [name]] }) do |name|
      kinds.select { |other| I.glyph(other, "nerd") == I.glyph(name.to_s, "nerd") }
    end

    # The kinds the set already drew keep their glyphs.
    t.table([
      ["the nerd method kind keeps U+EA8C", "kind_method", 0xEA8C],
      ["the nerd text kind keeps U+EA93", "kind_text", 0xEA93],
      ["the nerd class kind keeps U+EB5B", "kind_class", 0xEB5B],
      ["the nerd constant kind keeps U+EB5D", "kind_constant", 0xEB5D]
    ]) do |name|
      code_of(name.to_s)
    end

    t.assert_equal(kinds.length, kinds.map { |name| I.glyph(name, "nerd") }.uniq.length, "the twelve nerd kinds are twelve different glyphs")

    t.finish
  end
end

DomainIconsNerdKindsTest.main if __FILE__ == $0
