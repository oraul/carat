require_relative "buffer"
require_relative "range_hit"
require_relative "search"
require_relative "search_budget"
require_relative "vim_pattern"

module Carat
  module Domain
    # What an ex range reads a pattern address with, "/pat/" forward and
    # "?pat?" backward: the buffer it searches, the last search pattern an
    # empty one stands for, the case options and the last replacement
    # string the pattern is compiled under, as a search compiles it, and
    # the search work budget it pays from, shared by every pattern of the
    # range. enabled is false for a range read with no search to spend, so
    # a pattern is refused as not implemented. A Data value.
    class RangeFinder < Data.define(:buffer, :last_source, :ignorecase, :smartcase, :previous, :previous_kept, :budget, :enabled)
      # @rbs @buffer: Buffer
      # @rbs @last_source: String
      # @rbs @ignorecase: bool
      # @rbs @smartcase: bool
      # @rbs @previous: String
      # @rbs @previous_kept: bool
      # @rbs @budget: SearchBudget
      # @rbs @enabled: bool

      # The finder of a range read with no search: it holds an empty
      # buffer it never reads.
      OFF = RangeFinder.new(buffer: Buffer.new(lines: [""], path: nil, line_ending: "\n"), last_source: "", ignorecase: false, smartcase: false, previous: "", previous_kept: false, budget: SearchBudget.new(left: 0), enabled: false)

      # The line of the first match of source ("" for the last search
      # pattern), looking forward from the line after cursor (a 1-based
      # line, 0 above the first) or backward from the line before it,
      # round the end of the buffer, the cursor line last. Its refusal is
      # E35 with no last pattern, the pattern's own error, E486 with no
      # match, and E363 when the budget ran out.
      #: (String, Integer, bool) -> RangeHit
      def find(source, cursor, forward)
        text = source.empty? ? last_source : source
        return RangeHit.refused(Search::NO_PREVIOUS) if text.empty?
        compiled = VimPattern.compile_search(text, ignorecase, smartcase, previous, previous_kept)
        return RangeHit.refused(compiled.error) unless compiled.ok?
        from = cursor
        from = cursor > 0 ? cursor - 2 : -1 unless forward
        row = Search.row_matching(buffer, compiled, from, forward, budget)
        return RangeHit.refused(Search::STOPPED) if budget.stopped
        return RangeHit.refused("E486: Pattern not found: #{text}") if row < 0
        RangeHit.new(line: row + 1, error: "")
      end
    end
  end
end
