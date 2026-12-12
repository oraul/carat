module Carat
  # The test harness. Each test/*.rb program builds a Testing instance, runs
  # its checks, and calls finish, which prints a summary and exits non-zero on
  # failure. Output is deterministic so spin can diff it against the committed
  # .expected snapshot. No reflection, no autodiscovery.
  class Testing
    # @rbs @name: String
    # @rbs @passed: Integer
    # @rbs @failed: Integer
    # @rbs @out: IO
    # @rbs @table_row: Array[untyped] # the row of the table being run, genuinely mixed

    #: (String) -> void
    def initialize(name)
      @name = name
      @passed = 0
      @failed = 0
      @out = STDOUT
      @table_row = []
    end

    #: (untyped, untyped, String) -> void # a test table's rows are genuinely mixed
    def assert_equal(expected, actual, label)
      if expected == actual
        pass(label)
      else
        fail(label, "expected #{expected.inspect}, got #{actual.inspect}")
      end
    end

    #: (untyped, String) -> void # a test table's rows are genuinely mixed
    def assert_true(value, label)
      value ? pass(label) : fail(label, "expected true, got #{value.inspect}")
    end

    #: (Class, String) -> void
    def assert_raises(error_class, label)
      begin
        yield
      rescue StandardError => e
        if e.is_a?(error_class)
          pass(label)
        else
          fail(label, "expected #{error_class}, got #{e.class}: #{e.message}")
        end
        return
      end
      fail(label, "expected #{error_class}, nothing raised")
    end

    # Runs a table: each row is [label, input, expected]; the block maps an
    # input to an actual value. The row is held in @table_row and read
    # through the typed readers cell and list, which take no array, since a
    # `[]` on an untyped receiver costs a rebuild of Spinel's position map
    # per call from 2440954d1 on and an array a reader takes widens it for
    # every test (docs/spinel-notes.md). The label and the expected value
    # are read before the block runs, so a table or cases run inside the
    # block, which leaves its own last row in @table_row, does not change
    # them.
    #: (Array[Array[untyped]]) -> void # a test table's rows are genuinely mixed
    def table(rows)
      rows.each do |row|
        @table_row = row
        label = cell(0)
        expected = cell(2)
        actual = yield(cell(1))
        assert_equal(expected, actual, label)
      end
      nil
    end

    # Runs a table whose every input is an array literal: as table, the block
    # getting the input typed as an array, so the block's `input[i]` reads are
    # on a typed receiver. The signature is trusted, so a table with any other
    # input uses table.
    #: (Array[Array[untyped]]) -> void # a test table's rows are genuinely mixed
    def cases(rows)
      rows.each do |row|
        @table_row = row
        label = cell(0)
        expected = cell(2)
        actual = yield(list(1))
        assert_equal(expected, actual, label)
      end
      nil
    end

    #: () -> void
    def finish
      @out.puts "#{@name}: #{@passed} passed, #{@failed} failed"
      exit(@failed == 0 ? 0 : 1)
    end

    private

    #: (Integer) -> Array[untyped] # a test table's rows are genuinely mixed
    def list(index)
      @table_row[index]
    end

    #: (Integer) -> untyped # a test table's rows are genuinely mixed
    def cell(index)
      @table_row[index]
    end

    #: (String) -> void
    def pass(label)
      @passed += 1
      @out.puts "ok   #{label}"
    end

    #: (String, String) -> void
    def fail(label, reason)
      @failed += 1
      @out.puts "FAIL #{label}: #{reason}"
    end
  end
end
