require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The box queries of the float key: only FloatPainter knows the offsets of
# a box within a STRIDE group, so the frame presenter asks it the number of
# boxes, a box's rows and columns, and whether a box meets rows. The key of
# a float and a notification is the painter's own.
module AdaptersFloatBoxesTest
  D = Carat::Domain
  P = Carat::Adapters::FloatPainter
  ROWS = 8
  COLS = 30

  # The key a painter builds for one bordered float at rows 3 to 6 and one
  # notification at rows 0 to 2.
  #: () -> Array[Integer]
  def self.key
    notices = D::Notices.new(message_history: D::MessageHistory.new)
    notices.add("saved", D::MessageHistory::WARNING, 0.0)
    painter = P.new(cache: D::LineCache.new, notices: notices)
    painter.configure(D::Options.new)
    spec = D::FloatSpec.new(anchor: "editor", row: 3, col: 1, height: 2, width: 8, border: true, title: "T", z: 50)
    window = D::Window.new(buffer: D::Buffer.new(lines: ["one", "two"], path: nil, line_ending: "\n"))
    box = D::FloatWindow.new(window: window, spec: spec)
    box.place(0, 0, ROWS, COLS, true)
    floats = D::FloatLayer.new
    floats.add(box, false)
    painter.build_key(floats, ROWS, COLS, 0)
    painter.key
  end

  # Each box of a key as its top, bottom, left, and right, flat.
  #: (Array[Integer]) -> Array[Integer]
  def self.boxes(key)
    out = []
    n = 0
    while n < P.box_count(key)
      out << P.box_top(key, n)
      out << P.box_bottom(key, n)
      out << P.box_left(key, n)
      out << P.box_right(key, n)
      n += 1
    end
    out
  end

  # Whether the key's boxes meet the rows from top to the row before
  # bottom, for each pair given.
  #: (Array[Integer], Array[Integer]) -> Array[untyped] # the rows read are mixed
  def self.covered(key, pairs)
    out = []
    i = 0
    while i + 1 < pairs.length
      out << P.covers?(key, pairs[i], pairs[i + 1])
      i += 2
    end
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_float_boxes")

    k = key
    t.assert_equal([2, 0, 0], [P.box_count(k), P.box_count([]), P.box_count(Array.new(0, 0))], "the float key counts its boxes by STRIDE: a float and a notification, and an empty key")
    t.assert_equal([3, 7, 1, 13, 0, 3, 20, 29], boxes(k), "each box answers its top, the row after it, its left, and the column after it")
    t.assert_equal([true, true, true, false, true], covered(k, [0, 1, 3, 4, 2, 4, 7, 8, 6, 9]), "covers? tells whether a box meets the rows: the notification's row, the float's first row, both boxes, below, the float's last row")

    t.finish
  end
end

AdaptersFloatBoxesTest.main if __FILE__ == $0
