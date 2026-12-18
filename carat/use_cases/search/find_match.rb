require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../../domain/registers"
require_relative "../../domain/history"
require_relative "../../domain/last_search"
require_relative "../../domain/last_substitute"
require_relative "../../domain/delimited_pattern"
require_relative "../../domain/search_prompt"
require_relative "../../domain/vim_pattern"
require_relative "../../domain/search"
require_relative "../../domain/search_budget"
require_relative "../../domain/search_hit"
require_relative "../../domain/motions"
require_relative "../../domain/utf8"
require_relative "../../domain/container_listener"

module Carat
  module UseCases
    # Where a search command lands, from the cursor: "/" and "?" with the
    # pattern the prompt gave as the command's argument (the last pattern
    # when it is empty), "n" and "N" with the last pattern in its
    # direction or the other, and "*", "#", "g*", and "g#" with the
    # keyword under or after the cursor, which becomes the last pattern
    # and a history entry. In a container's log tab "token_forward" and
    # "token_backward" (the log tab's * and #) take instead the whole token
    # under the cursor, read from its source line. A new pattern is remembered with its direction
    # in the last search and the "/" register even when it is not found;
    # one that does not compile is not. The hit carries the message to
    # show: the pattern with its prompt character, the wrap message, or
    # the error. Every search runs under one budget, so no pattern can
    # hold the editor.
    class FindMatch
      # @rbs @last_search: Domain::LastSearch
      # @rbs @registers: Domain::Registers
      # @rbs @search_history: Domain::History
      # @rbs @last_substitute: Domain::LastSubstitute
      # @rbs @logs: Domain::ContainerListener::LogViews
      # @rbs @budget: Domain::SearchBudget

      #: (last_search: Domain::LastSearch, registers: Domain::Registers, search_history: Domain::History, last_substitute: Domain::LastSubstitute, logs: Domain::ContainerListener::LogViews) -> void
      def initialize(last_search:, registers:, search_history:, last_substitute:, logs:)
        @last_search = last_search
        @registers = registers
        @search_history = search_history
        @last_substitute = last_substitute
        @logs = logs
        @budget = Domain::SearchBudget.new(left: Domain::SearchBudget::SEARCH)
      end

      #: (Domain::EditorState, Domain::Command) -> Domain::SearchHit
      def call(state, command)
        count = command.count
        case command.action
        when "search.forward" then typed(state, command.char, true, count)
        when "search.backward" then typed(state, command.char, false, count)
        when "search.next" then again(state, true, count)
        when "search.previous" then again(state, false, count)
        when "search.word_forward" then word(state, true, true, count)
        when "search.word_backward" then word(state, false, true, count)
        when "search.partial_word_forward" then word(state, true, false, count)
        when "search.partial_word_backward" then word(state, false, false, count)
        when "search.token_forward" then token(state, true, count)
        when "search.token_backward" then token(state, false, count)
        else refuse(state, "Not implemented: #{command.action}")
        end
      end

      private

      #: (Domain::EditorState, String) -> Domain::SearchHit
      def refuse(state, message)
        cursor = state.cursor
        Domain::SearchHit.refused(cursor.row, cursor.col, message)
      end

      # "/" or "?" with what was typed at the prompt.
      #: (Domain::EditorState, String, bool, Integer) -> Domain::SearchHit
      def typed(state, text, forward, count)
        cut = Domain::DelimitedPattern.typed(text, forward)
        source = cut.pattern
        offset = cut.rest
        return refuse(state, "Not implemented: search offset #{offset}") unless offset.empty?
        if source.empty?
          return refuse(state, Domain::Search::NO_PREVIOUS) unless @last_search.any?
          source = @last_search.pattern
        end
        options = state.options
        memory = @last_substitute
        compiled = Domain::VimPattern.compile_search(source, options.ignorecase, options.smartcase, memory.previous, memory.previous_kept)
        return refuse(state, compiled.error) unless compiled.ok?
        remember(compiled, forward)
        cursor = state.cursor
        run(state, compiled, forward, count, cursor.row, cursor.col)
      end

      # "n" (same) and "N" (reversed): the last pattern again.
      #: (Domain::EditorState, bool, Integer) -> Domain::SearchHit
      def again(state, same, count)
        last = @last_search
        return refuse(state, Domain::Search::NO_PREVIOUS) unless last.any?
        compiled = last.compiled
        return refuse(state, compiled.error) unless compiled.ok?
        last.show
        cursor = state.cursor
        run(state, compiled, same ? last.forward : !last.forward, count, cursor.row, cursor.col)
      end

      # "*", "#", "g*", and "g#": the keyword under or after the cursor,
      # as a whole word when whole is set, or the non-blank text there
      # when the line has no keyword after the cursor. smartcase does not
      # apply, as in Vim.
      #: (Domain::EditorState, bool, bool, Integer) -> Domain::SearchHit
      def word(state, forward, whole, count)
        cursor = state.cursor
        line = state.current_line
        codes = Domain::Utf8.codes(line)
        n = codes.length
        start = cursor.col
        start += 1 while start < n && !keyword?(codes[start])
        keyword = start < n
        unless keyword
          start = cursor.col
          start += 1 while start < n && blank?(codes[start])
          return refuse(state, Domain::Search::NO_STRING) if start >= n
        end
        if start == cursor.col
          start -= 1 while start > 0 && same_kind?(codes[start - 1], keyword)
        end
        stop = start
        stop += 1 while stop < n && same_kind?(codes[stop], keyword)
        text = Domain::VimPattern.escape(line[start, stop - start].to_s)
        text = "\\<#{text}\\>" if whole && keyword
        compiled = Domain::VimPattern.compile(text, state.options.ignorecase, false)
        return refuse(state, compiled.error) unless compiled.ok?
        remember(compiled, forward)
        @search_history.add(text)
        run(state, compiled, forward, count, cursor.row, start)
      end

      # "*" and "#" of a container's log tab: the whole token under the cursor
      # (LogToken, read from the cursor's source line, so a token a wrap split
      # over rows is whole) as a literal, with a word boundary at each end that
      # is a keyword character, so an id is not found inside a longer one. The
      # search starts at the token's first cell, as "*" does. A cell that is no
      # token cell is refused. Outside a log it is the word search.
      #: (Domain::EditorState, bool, Integer) -> Domain::SearchHit
      def token(state, forward, count)
        buffer = state.buffer
        return word(state, forward, true, count) unless buffer.logged
        page = @logs.page_of(buffer.id)
        cursor = state.cursor
        source = page.source_at(cursor.row)
        row = page.row_of(source)
        col = cursor.col
        while row < cursor.row
          col += buffer.line(row).length
          row += 1
        end
        found = Domain::ContainerListener::LogToken.find(page.texts[source].to_s, col)
        return refuse(state, Domain::Search::NO_TOKEN) unless found.found?
        text = Domain::VimPattern.escape(found.text)
        text = "\\<#{text}" if keyword?(found.text.getbyte(0).to_i)
        text = "#{text}\\>" if keyword?(found.text.getbyte(found.text.bytesize - 1).to_i)
        compiled = Domain::VimPattern.compile(text, state.options.ignorecase, false)
        return refuse(state, compiled.error) unless compiled.ok?
        remember(compiled, forward)
        @search_history.add(text)
        start_row = page.row_of(source)
        start_col = found.from
        while page.continued?(start_row + 1) && start_col >= buffer.line(start_row).length
          start_col -= buffer.line(start_row).length
          start_row += 1
        end
        run(state, compiled, forward, count, start_row, start_col)
      end

      #: (Integer) -> bool
      def keyword?(code)
        Domain::Motions.code_class(code, false) == 2
      end

      #: (Integer) -> bool
      def blank?(code)
        code == 32 || code == 9
      end

      # Whether a code point continues the text being taken: a keyword
      # character for a keyword, a non-blank one that is not a keyword
      # character otherwise.
      #: (Integer, bool) -> bool
      def same_kind?(code, keyword)
        keyword ? keyword?(code) : !blank?(code) && !keyword?(code)
      end

      #: (Domain::SearchPattern, bool) -> void
      def remember(compiled, forward)
        @last_search.remember(compiled, forward)
        @registers.search = compiled.source
      end

      #: (Domain::EditorState, Domain::SearchPattern, bool, Integer, Integer, Integer) -> Domain::SearchHit
      def run(state, compiled, forward, count, row, col)
        budget = @budget
        budget.reset(Domain::SearchBudget::SEARCH)
        hit = Domain::Search.find(state.buffer, compiled, row, col, forward, count, budget)
        case hit.status
        when :found
          hit.message = hit.wrapped ? (forward ? Domain::Search::BOTTOM : Domain::Search::TOP) : "#{Domain::SearchPrompt.prefix_of(forward)}#{compiled.source}"
        when :stopped
          hit.message = Domain::Search::STOPPED
        else
          hit.message = "E486: Pattern not found: #{compiled.source}"
        end
        hit
      end
    end
  end
end
