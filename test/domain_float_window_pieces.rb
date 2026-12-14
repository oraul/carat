require_relative "../carat/domain/float_wrap"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A float that does not wrap never builds pieces, so making one allocates
# no array for them: the pieces and their key of every fresh float are the
# one shared empty pair, and FloatWrap gives a wrapping float its own pair
# when it builds the float's rows first, never writing into the shared one.
# The palette and the command-line popup make a float a key.
#
# Scenario: A fresh float holds no piece arrays of its own.
# Scenario: A wrapping float builds its own pieces on its first paint.
module DomainFloatWindowPiecesTest
  D = Carat::Domain

  #: (String) -> Carat::Domain::FloatWindow
  def self.float(text)
    buffer = D::Buffer.new(lines: [text], path: nil, line_ending: "\n")
    window = D::Window.new(buffer: buffer)
    window.top = 0
    window.width = 12
    window.height = 3
    spec = D::FloatSpec.new(anchor: "editor", row: 0, col: 0, height: 3, width: 12, border: true, title: "", z: 50)
    D::FloatWindow.new(window: window, spec: spec)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_float_window_pieces")
    cache = D::LineCache.new

    # Scenario: A fresh float holds no piece arrays of its own.
    a = float("abcdefghijklmnopqrstuvwxyz")
    b = float("x")
    t.assert_equal([true, true, 0, 0], [a.pieces.equal?(b.pieces), a.piece_key.equal?(b.piece_key), a.pieces.length, a.piece_key.length], "Two fresh floats share one empty pair of piece arrays")

    # Scenario: A wrapping float builds its own pieces on its first paint.
    a.wrap = true
    built = D::FloatWrap.pieces(a, cache, 8)
    t.assert_equal([true, 0, 0], [built.length >= 2 * D::FloatWrap::STRIDE, b.pieces.length, b.piece_key.length], "A wrapping float's first build wraps the line and leaves the other float's pair empty")
    t.assert_equal([false, 7, 0, 0], [a.pieces.equal?(b.pieces), a.piece_key.length, float("y").pieces.length, float("y").piece_key.length], "The built float holds its own pair and the next fresh float the empty one")
    again = D::FloatWrap.pieces(a, cache, 8)
    t.assert_equal(true, again.equal?(built), "A second paint of the same float builds nothing")

    t.finish
  end
end

DomainFloatWindowPiecesTest.main if __FILE__ == $0
