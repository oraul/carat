require_relative "../carat/testing"
require_relative "editor_palette_filter_allocs"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The allocation check of the palette filter takes the least cost of a few
# tries that no collection spoiled. When a collection ran during every try
# the figure is -1, which the check fails, so a spoiled run never passes
# with nothing measured.
#
# Scenario: The least cost skips the tries a collection spoiled.
# Scenario: Every try spoiled gives -1, not a number that passes.
module EditorPaletteFilterLeastTest
  LEAST = EditorPaletteFilterAllocsTest

  #: () -> void
  def self.main
    t = Carat::Testing.new("editor_palette_filter_least")

    # Scenario: The least cost skips the tries a collection spoiled.
    t.assert_equal(3, LEAST.least_of([5, -1, 3, -1, 9]), "the least of the clean tries is taken")
    t.assert_equal(0, LEAST.least_of([-1, 0, 7]), "a clean try of no bytes counts")

    # Scenario: Every try spoiled gives -1, not a number that passes.
    t.assert_equal(-1, LEAST.least_of([-1, -1, -1, -1, -1]), "five spoiled tries measure nothing")
    t.assert_equal(-1, LEAST.least_of([]), "no try measures nothing")

    t.finish
  end
end

EditorPaletteFilterLeastTest.main if __FILE__ == $0
