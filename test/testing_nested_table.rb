require_relative "../carat/test_support"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# Testing#table and Testing#cases on one instance, one run inside the block
# of the other: the outer row is still checked against its own expected
# value and under its own label once the inner table has run.
module TestingNestedTableTest
  # A typed helper: a table value is untyped, and an untyped argument
  # widens the library method it reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> Integer # a table value is mixed
  def self.ten(value)
    value.to_i * 10
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("testing_nested_table")

    # Rows are [label, input, expected]. Each block runs an inner table of
    # its own before it returns the outer actual value.
    t.table([
      ["a cases run inside a table row keeps the outer row", 4, 40]
    ]) do |n|
      t.cases([["the inner cases row", [5], 50]]) do |input|
        ten(input[0])
      end
      ten(n)
    end

    t.cases([
      ["a table run inside a cases row keeps the outer row", [6], 60]
    ]) do |input|
      t.table([["the inner table row", 7, 70]]) do |n|
        ten(n)
      end
      ten(input[0])
    end

    t.finish
  end
end

TestingNestedTableTest.main if __FILE__ == $0
