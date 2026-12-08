require_relative "pacer"
require_relative "control_text"
require_relative "display_width"
require_relative "docs_surface"
require_relative "docs_text"
require_relative "highlight"
require_relative "link_target"
require_relative "reading_state"
require_relative "utf8"

module Carat
  module Domain
    # Markdown from a program (a language server's documentation) or a
    # file (the reading view) as rows with their markup spans, the text
    # untrusted: at most raw_limit bytes are read (RAW_LIMIT for
    # documentation, READING_RAW_LIMIT for a file), escape sequences and
    # controls dropped (ControlText), and at most row_limit rows kept
    # (ROW_LIMIT or READING_ROW_LIMIT). A fence line toggles code, whose
    # lines keep their text, indented by two spaces on the reading
    # surface and not at all in a float (code_indent), and carry the
    # fence's language and block number (the reading surface draws them as
    # a band, wrap's band); any other line loses its block markers
    # (quote levels read as a bar each, at most NEST_LIMIT of them, as is
    # the indentation; heading markers; a list marker reads as a bullet; a
    # thematic break as a rule, the three drawn from the icon set, plain
    # ASCII for "ascii") and its inline markup (backticks, emphasis at word
    # boundaries, a link or an image as its text, a backslash escape as its
    # character). A table (a header row, a separator row, and the rows
    # holding a pipe after it) is drawn by parse at the figure width as
    # aligned columns, in borders from the icon set on a float and with
    # no frame on the reading surface (fitted to the measure or the figure
    # width by fit_widths), its cells wrapped when it is wider, so wrap
    # leaves its rows whole; one the width cannot draw is a record per
    # body row, never its source lines. The lines of a
    # paragraph, and those of a quote at one depth and indentation, flow
    # into one row until a blank line, another block, or a line ending
    # in two spaces, and a wrapped row's prefix starts each of its
    # continuation rows.
    # parse keeps a span (Highlight group) for each heading, strong and
    # emphasized run, code span, link text, and fenced row; wrap cuts
    # them with the rows. gather joins a file's lines up to the raw cap.
    # Runs of blank rows read as one, none leads or trails (but for the
    # two rows the reading surface keeps above a later level-one and a
    # level-two heading), and a row wider than the width wraps at its last
    # space after text, or on a character boundary when it has none, never
    # inside its prefix. One pass over the bytes, nothing recursive, so
    # nesting costs nothing beyond its cap. What the reading surface
    # draws differently from a float is told at the method that draws it.
    module MarkdownText
      RAW_LIMIT = 16_384
      ROW_LIMIT = 100
      NEST_LIMIT = 4
      BULLET = "• "
      BAR = "│ "
      RULE = "────────────────────"
      ASCII_BULLET = "* "
      ASCII_BAR = "| "
      ASCII_RULE = "--------------------"
      READING_RAW_LIMIT = 262_144
      READING_ROW_LIMIT = 10_000
      # The most bytes of a source the reading view formats in one step when
      # it is rebuilt: about a frame of work; a larger one is formatted in
      # slices.
      REBUILD_INLINE_BYTES = 32_768
      PUNCTUATION = '!"#$%&\'()*+,-./:;<=>?@[\\]^_`{|}~'
      SYNTAX_LIMIT = 32
      BOX = ["┌", "┬", "┐", "├", "┼", "┤", "└", "┴", "┘", "─", "│"]
      ASCII_BOX = ["+", "+", "+", "+", "+", "+", "+", "+", "+", "-", "|"]
      BOX_TOP = 0
      BOX_MIDDLE = 3
      BOX_BOTTOM = 6
      BOX_LINE = 9
      BOX_SIDE = 10
      ALIGN_LEFT = 0
      ALIGN_CENTER = 1
      ALIGN_RIGHT = 2
      CELL_MIN = 2
      COLUMN_GAP = 3
      RECORD_GAP = 2
      RHYTHM_EVERY = 5
      RHYTHM_MIN = 10
      WORD_MAX = 24
      WRAP_MIN = 20
      MARKER_INDENT = 16
      CODE_INDENT = 2
      BAND_LEAD = 2
      LABEL_GAP = 2
      HANG_LIMIT = 24
      WRAP_WINDOW = 16
      WRAP_MARK = "↪"
      ASCII_WRAP_MARK = ">"
      NO_LABEL = "code"
      DIAGRAM = "mermaid"
      DIAGRAM_LABEL = "diagram · not drawn"
      ASCII_DIAGRAM_LABEL = "diagram - not drawn"
      READING_MARKS = ["•", "◦", "○", "✓"]
      ASCII_READING_MARKS = ["*", "-", "o", "x"]
      QUOTE_INDENT = 3
      CALLOUT_TAGS = ["NOTE", "TIP", "IMPORTANT", "WARNING", "CAUTION"]
      CALLOUT_WORDS = ["Note", "Tip", "Important", "Warning", "Caution"]
      CALLOUT_WARNING = 3
      WARNING_MARK = "▲"
      ASCII_WARNING_MARK = "!"
      READING_RULE = "──────"
      ASCII_READING_RULE = "------"
      IMAGE_WORD = "image"

      # The text read into rows, with their spans, at most row_limit of
      # them, read from at most raw_limit bytes, its markers those of the
      # icon set; the rows of a table are drawn at the surface's figure
      # width, the others not yet wrapped. The reading surface adds its
      # own look as it reads: a heading takes its tone and the blank rows
      # around it, so the rows above a heading of the reading surface may
      # be two where the others have one.
      #: (String, String, Integer, Integer, DocsSurface) -> DocsText
      def self.parse(text, set, raw_limit, row_limit, surface)
        parse_paced(text, set, raw_limit, row_limit, surface, Pacer::NONE)
      end

      # parse that calls pacer's lap once per source line it reads, so the
      # caller may stop it between two lines (a rebuild of the reading view
      # in slices); the rows are those of parse.
      #: (String, String, Integer, Integer, DocsSurface, Pacer) -> DocsText
      def self.parse_paced(text, set, raw_limit, row_limit, surface, pacer)
        raw = text.bytesize > raw_limit ? text.byteslice(0, raw_limit).to_s : text
        body = ControlText.without_sequences(raw)
        doc = DocsText.new
        doc.ascii = set == "ascii"
        state = ReadingState.new(reading: surface.reading?, text: body, measure: surface.measure)
        indent = code_indent(surface)
        code = false
        syntax = ""
        fenced = 0
        gap = false
        flow = -1
        flow_cols = 0
        lineno = 0
        len = body.bytesize
        start = 0
        while start <= len && doc.count < row_limit
          pacer.lap
          found = body.byteindex("\n", Utf8.boundary(body, start))
          stop = found.nil? ? len : found.to_i
          line = ControlText.line(body.byteslice(start, stop - start).to_s, raw_limit)
          state.at = start
          state.line = lineno
          doc.line_at = lineno
          lineno += 1
          start = stop + 1
          if state.reading && state.at == 0 && line.rstrip == "---"
            after = front_matter(body, start, doc, set, raw_limit, state)
            if after >= 0
              start = after
              lineno = newlines(body, 0, after)
              gap = true
              flow = -1
              next
            end
          end
          if fence?(line)
            code = !code
            doc.note_fence_close(state.line) unless code
            flow = -1
            state.callout = false
            state.last = 0
            gap = true if state.reading && doc.count > 0
            if code
              fenced += 1
              syntax = fence_syntax(line)
              note_fence(line, doc, state)
            end
            next
          end
          if state.reading && !code && note_defined?(line, state)
            flow = -1
            state.item_column = 0
            gap = doc.count > 0
            next
          end
          if !code && line.include?("|")
            after = table(body, start, line, doc, set, raw_limit, row_limit, surface, gap)
            if after >= 0
              start = after
              lineno = state.line + newlines(body, state.at, after)
              gap = state.reading
              flow = -1
              state.item_column = 0
              state.callout = false
              state.last = 0
              next
            end
          end
          key = code ? -1 : flow_key(line)
          if key >= 0 && key == flow && !gap
            piece = inline(line.byteslice(marker_end(line), line.bytesize).to_s, flow_cols + 1, doc, doc.count - 1, state.reading).rstrip
            unless piece.empty?
              doc.append_to_last(" " + piece)
              doc.note_flow(doc.count - 1, flow_cols + 1, state.line)
              flow_cols += 1 + char_count(piece)
            end
            flow = line.end_with?("  ") ? -1 : key
            next
          end
          head = state.reading && !code ? reading_heading(line) : 0
          dash = state.reading && !code && reading_rule?(line)
          kind = state.reading && !code && head == 0 && !dash ? block_kind(line, state) : 0
          blanks = gap ? 1 : 0
          blanks = 1 if kind > 0 && state.last > 0 && state.last != ReadingState::BLOCK_HEAD3 && kind != state.last
          above = dash ? 1 : heading_rows_above(head, state.titled)
          blanks = above if doc.count > 0 && above > blanks
          at = doc.count + blanks
          state.prefix = ""
          row = code ? (" " * indent) + line.rstrip : block(line, doc, at, set, raw_limit, state).rstrip
          if row.strip.empty?
            doc.drop_spans(at)
            gap = true if doc.count > 0 && (code || state.last != ReadingState::BLOCK_HEAD3)
            flow = -1
            next
          end
          blanks.times { doc.add_row("", "", 0) }
          gap = (head > 0 && head != 3) || dash
          state.last = head == 3 ? ReadingState::BLOCK_HEAD3 : kind
          state.titled = true if head == 1
          flow = key >= 0 && !line.end_with?("  ") ? key : -1
          flow_cols = char_count(row) if flow >= 0
          if code
            doc.add_row(row, syntax, fenced)
            doc.set_prefix(doc.count - 1, " " * indent) if indent > 0
            doc.add_span(at, indent, char_count(row), Highlight::MARKUP_RAW_BLOCK) unless surface.band
          else
            doc.add_row(row, "", 0)
            doc.set_prefix(doc.count - 1, state.prefix) unless state.prefix.empty?
            doc.mark_heading(doc.count - 1, head) if head > 0
          end
        end
        add_notes(doc, state, set, raw_limit, row_limit) if state.reading
        doc
      end

      # Records for the fenced block the fence line opens, in the document:
      # its indent, the cells before the text of the list item it stands in,
      # and the source line of the fence line. On the reading surface a
      # fence indented at least 2 spaces while a top-level list item is open
      # (state.item_column, which blank lines leave and any other unindented
      # line, a fence, a table, or a footnote definition clears) belongs to
      # that item; any other block has neither, and ends the item.
      #: (String, DocsText, ReadingState) -> void
      def self.note_fence(line, doc, state)
        indent = 0
        indent += 1 while line.getbyte(indent).to_i == 0x20
        if state.reading && state.item_column > 0 && indent >= 2
          doc.note_fence(indent, state.item_column, state.line)
        else
          doc.note_fence(0, 0, state.line)
          state.item_column = 0
        end
      end

      # The number of line feeds in the bytes [from, to) of the body, to
      # clipped at its end: the source lines parse skips when a table or
      # the front matter reads several at once.
      #: (String, Integer, Integer) -> Integer
      def self.newlines(body, from, to)
        stop = to > body.bytesize ? body.bytesize : to
        count = 0
        i = from
        while i < stop
          count += 1 if body.getbyte(i).to_i == 0x0A
          i += 1
        end
        count
      end

      # The byte after the front matter whose opening line, the first line
      # of the body, ends before byte start: the lines up to the next "---"
      # or "..." line. Adds to the document its one row, "⋯ front matter ·
      # N lines" in the minor heading group (N the lines between the two
      # delimiters; "..." and "-" for the plain icon set), and, when the
      # block names a title and the rest of the file holds no level-one
      # heading, a blank row and the title in the title group (state is
      # then titled). -1, nothing added, when no closing line follows.
      #: (String, Integer, DocsText, String, Integer, ReadingState) -> Integer
      def self.front_matter(body, start, doc, set, raw_limit, state)
        len = body.bytesize
        close = -1
        pos = start
        while pos <= len && close < 0
          stop = line_end(body, pos)
          text = body.byteslice(pos, stop - pos).to_s.rstrip
          close = pos if text == "---" || text == "..."
          pos = stop + 1
        end
        return -1 if close < 0
        lines = 0
        i = start
        while i < close
          lines += 1 if body.getbyte(i).to_i == 0x0A
          i += 1
        end
        after = line_end(body, close) + 1
        word = lines == 1 ? "line" : "lines"
        row = set == "ascii" ? "... front matter - #{lines} #{word}" : "⋯ front matter · #{lines} #{word}"
        doc.add_span(doc.count, 0, char_count(row), Highlight::MARKUP_MINOR)
        doc.add_row(row, "", 0)
        title = front_title(body, start, close)
        if !title.empty? && !level_one?(body, after)
          doc.line_at = front_title_line(body, start, close)
          doc.add_row("", "", 0)
          doc.add_span(doc.count, 0, raw_limit, Highlight::MARKUP_TITLE)
          doc.add_row(title, "", 0)
          doc.mark_heading(doc.count - 1, 1)
          state.titled = true
        end
        after
      end

      # The value of the "title:" key among the lines of body from byte
      # start up to byte stop, its surrounding quotes dropped, "" for none.
      #: (String, Integer, Integer) -> String
      def self.front_title(body, start, stop)
        pos = start
        while pos < stop
          end_at = line_end(body, pos)
          line = body.byteslice(pos, end_at - pos).to_s
          if line.start_with?("title:")
            value = line.byteslice(6, line.bytesize - 6).to_s.strip
            n = value.bytesize
            if n >= 2 && (value.getbyte(0).to_i == 0x22 || value.getbyte(0).to_i == 0x27) && value.getbyte(n - 1).to_i == value.getbyte(0).to_i
              value = value.byteslice(1, n - 2).to_s
            end
            return value
          end
          pos = end_at + 1
        end
        ""
      end

      # The source line of the "title:" key among the lines of body from
      # byte start up to byte stop, the first line after the opening
      # delimiter being line 1: 0 for none.
      #: (String, Integer, Integer) -> Integer
      def self.front_title_line(body, start, stop)
        pos = start
        at = 1
        while pos < stop
          end_at = line_end(body, pos)
          return at if body.byteslice(pos, end_at - pos).to_s.start_with?("title:")
          pos = end_at + 1
          at += 1
        end
        0
      end

      # Whether the body from byte start holds a level-one heading outside
      # fenced code.
      #: (String, Integer) -> bool
      def self.level_one?(body, start)
        len = body.bytesize
        code = false
        pos = start
        while pos <= len
          stop = line_end(body, pos)
          line = body.byteslice(pos, stop - pos).to_s
          if fence?(line)
            code = !code
          elsif !code && reading_heading(line) == 1
            return true
          end
          pos = stop + 1
        end
        false
      end

      # Whether the line defines a footnote, "[^name]: text" after at most
      # three spaces, and when it does records the name and the text (on
      # one line) in the state, to be drawn at the end of the page.
      #: (String, ReadingState) -> bool
      def self.note_defined?(line, state)
        len = line.bytesize
        i = 0
        i += 1 while i < 3 && line.getbyte(i).to_i == 0x20
        return false unless line.getbyte(i).to_i == 0x5B && line.getbyte(i + 1).to_i == 0x5E
        close = note_close(line, i)
        return false if close < 0 || line.getbyte(close + 1).to_i != 0x3A
        state.note_names << line.byteslice(i + 2, close - i - 2).to_s
        state.note_texts << line.byteslice(close + 2, len - close - 2).to_s.strip
        state.note_lines << state.line
        true
      end

      # The byte of the bracket that ends the footnote name opened by the
      # "[^" at byte i of the text, -1 when no name of at least one byte
      # with no space, control, or bracket in it is closed.
      #: (String, Integer) -> Integer
      def self.note_close(text, i)
        len = text.bytesize
        j = i + 2
        while j < len
          b = text.getbyte(j).to_i
          return (j > i + 2 ? j : -1) if b == 0x5D
          return -1 if b <= 0x20 || b == 0x5B || b == 0x7F
          j += 1
        end
        -1
      end

      # Adds the notes of the page to the end of the document: a blank row,
      # the rule, then a row for each note, its number and text in the minor
      # heading group, the number its prefix. The notes come in the order
      # of their numbers, which the first use of a name gave, the notes no
      # reference names (numbered here, in the order the file defines them)
      # after the others, a reference with no note having no row. Nothing
      # is added past row_limit.
      #: (DocsText, ReadingState, String, Integer, Integer) -> void
      def self.add_notes(doc, state, set, raw_limit, row_limit)
        return if state.note_names.empty?
        i = 0
        while i < state.note_names.length
          doc.note_number(state.note_names[i])
          i += 1
        end
        return if doc.count + 3 > row_limit
        doc.line_at = state.note_lines[0]
        doc.add_row("", "", 0) if doc.count > 0
        doc.add_row(reading_rule("", doc, doc.count, set, state), "", 0)
        n = 0
        while n < doc.notes.length && doc.count < row_limit
          found = state.note_names.index(doc.notes[n])
          unless found.nil?
            at = doc.count
            doc.line_at = state.note_lines[found]
            mark = doc.note_mark(n + 1) + " "
            doc.add_span(at, 0, raw_limit, Highlight::MARKUP_MINOR)
            doc.add_link(at, 0, char_count(mark) - 1, -(n + 1), "")
            text = mark + inline(state.note_texts[found], char_count(mark), doc, at, true)
            doc.add_row(text.rstrip, "", 0)
            doc.set_prefix(at, mark)
          end
          n += 1
        end
      end

      # The flow key of a line outside code: its quote depth, capped at
      # NEST_LIMIT, and its indentation level, as one number, so that a
      # line with the key of the paragraph or quote row before it joins
      # that row; -1 for a line that takes no part in a flow (blank or a
      # bare quote marker, a thematic break, a heading, a list item, or a
      # line whose text is indented four or more spaces, inside a quote
      # or not, an indented code block or a verbatim example, which keeps
      # its rows). A flowing line's indentation is under four spaces, so
      # its level is 0 or 1 and needs no cap.
      #: (String) -> Integer
      def self.flow_key(line)
        scan = markers(line)
        indent = marker_indent(scan)
        return -1 if indent >= 4
        i = marker_stop(scan)
        len = line.bytesize
        return -1 if i >= len
        rest = line.byteslice(i, len - i).to_s
        return -1 if rule?(rest) || heading?(rest) || item?(rest)
        marker_depth(scan) * 2 + indent / 2
      end

      # The byte after a line's leading spaces and quote markers, each
      # marker's spaces included: where its text starts, as block and
      # flow_key read it.
      #: (String) -> Integer
      def self.marker_end(line)
        marker_stop(markers(line))
      end

      # A line's leading spaces and quote markers read once, for
      # flow_key, marker_end, and block: under four leading spaces, each
      # ">" and the spaces after it, the text's indentation being the
      # spaces after the last marker less the one the marker takes, and
      # the scan ending after a marker followed by four or more (an
      # indented code line in the quote, whose next ">" is text); with no
      # marker the indentation is the leading spaces, and four or more
      # read no marker (an indented code line). The byte after the scan,
      # the depth capped at NEST_LIMIT, and the indentation capped at
      # MARKER_INDENT - 1 packed in one Integer, read by marker_stop,
      # marker_depth, and marker_indent, so no line allocates.
      #: (String) -> Integer
      def self.markers(line)
        len = line.bytesize
        i = 0
        i += 1 while i < len && line.getbyte(i).to_i == 0x20
        indent = i
        depth = 0
        while indent < 4 && i < len && line.getbyte(i).to_i == 0x3E
          depth += 1
          i += 1
          from = i
          i += 1 while i < len && line.getbyte(i).to_i == 0x20
          indent = i > from ? i - from - 1 : 0
        end
        depth = NEST_LIMIT if depth > NEST_LIMIT
        indent = MARKER_INDENT - 1 if indent >= MARKER_INDENT
        (i * (NEST_LIMIT + 1) + depth) * MARKER_INDENT + indent
      end

      # The byte after the scan of markers.
      #: (Integer) -> Integer
      def self.marker_stop(scan)
        scan / MARKER_INDENT / (NEST_LIMIT + 1)
      end

      # The quote depth of the scan of markers, at most NEST_LIMIT.
      #: (Integer) -> Integer
      def self.marker_depth(scan)
        scan / MARKER_INDENT % (NEST_LIMIT + 1)
      end

      # The spaces the text is indented by in the scan of markers, at
      # most MARKER_INDENT - 1.
      #: (Integer) -> Integer
      def self.marker_indent(scan)
        scan % MARKER_INDENT
      end

      # Whether the text opens a list item: a -, *, or + and a space, or
      # digits and a . or ) and a space.
      #: (String) -> bool
      def self.item?(text)
        mark = text.getbyte(0).to_i
        return text.getbyte(1).to_i == 0x20 if mark == 0x2D || mark == 0x2A || mark == 0x2B
        i = 0
        i += 1 while i < 9 && text.getbyte(i).to_i >= 0x30 && text.getbyte(i).to_i <= 0x39
        return false if i == 0
        stop = text.getbyte(i).to_i
        (stop == 0x2E || stop == 0x29) && text.getbyte(i + 1).to_i == 0x20
      end

      # Whether a line after a table's rows opens another block, which
      # ends the table: after its leading spaces a quote marker, a
      # heading, a list item, or a fence.
      #: (String) -> bool
      def self.opens_block?(line)
        rest = line.lstrip
        rest.getbyte(0).to_i == 0x3E || heading?(rest) || item?(rest) || fence?(line)
      end

      # The rows of a parsed text wrapped at width cells, their spans cut
      # with them, at most row_limit rows and no empty one at the end, the
      # prefixes those of the icon set; prose wraps at the surface's
      # measure, a table's rows (figure rows) are left whole within its
      # figure width, and on a surface with a band each fenced block is
      # drawn as a band (band), and on the reading surface the rows are placed in the page
      # (place).
      #: (DocsText, String, Integer, DocsSurface) -> DocsText
      def self.wrap(doc, set, row_limit, surface)
        wrap_paced(doc, set, row_limit, surface, Pacer::NONE)
      end

      # wrap that calls pacer's lap once per row it wraps, so the caller may
      # stop it between two rows; the rows are those of wrap.
      #: (DocsText, String, Integer, DocsSurface, Pacer) -> DocsText
      def self.wrap_paced(doc, set, row_limit, surface, pacer)
        out = DocsText.new
        row = 0
        while row < doc.count && out.count < row_limit
          pacer.lap
          first = out.count
          out.line_at = doc.source(row)
          if surface.band && doc.block(row) > 0
            row = band(doc, row, surface, out, set, row_limit)
            out.mark_figures(first)
          elsif doc.figure?(row)
            wrapped(doc, row, surface.figure, out, set, row_limit)
            out.mark_figures(first)
            row += 1
          else
            wrapped(doc, row, surface.measure, out, set, row_limit)
            row += 1
          end
        end
        out.trim
        place(out, surface) if surface.reading?
        out
      end

      # Moves the rows of a reading page into it: each prose row starts at
      # the surface's margin, each run of figure rows starts where its
      # widest row says (DocsSurface#figure_start) and a run that holds a
      # band at the band's start (DocsSurface#band_start), a blank row
      # staying empty. The spans move with their rows, all in one
      # DocsText#shift_rows.
      #: (DocsText, DocsSurface) -> void
      def self.place(out, surface)
        starts = Array.new(out.count, 0)
        row = 0
        while row < out.count
          if out.figure?(row)
            last = row
            widest = 0
            banded = false
            while last < out.count && out.figure?(last)
              cells = DisplayWidth.text_width(out.line(last), 0)
              widest = cells if cells > widest
              banded = true if out.block(last) > 0
              last += 1
            end
            start = banded ? surface.band_start : surface.figure_start(widest)
            while row < last
              starts[row] = start unless out.line(row).empty?
              row += 1
            end
          else
            starts[row] = surface.margin unless out.line(row).empty?
            row += 1
          end
        end
        out.shift_rows(starts)
      end

      # Draws the fenced block whose first row is row into out as a band: a
      # row for each code row, a blank row of the band for a blank line
      # inside the block, and a fill row above and one below it (band_pad),
      # drawn from the lines of the opening and the closing fence (the last
      # code row's line for a block no fence closes). Every band runs from
      # the surface's band_start to its band_end, whatever its widest code
      # row, which the reading page, keeping the rows of a band where they
      # stand (place), hangs BAND_LEAD cells into the margin when the margin
      # has them; the code starts BAND_LEAD cells in (at the prose column on
      # a page of 80 columns or more) and its room is the band's cells less
      # those and the BAND_HANG that stay empty at its end, a row wider than
      # it wrapping. A block in a list item starts on the item's text column
      # (DocsText#fence_column), 2 cells right of its band's start, its band
      # and its room that much narrower. The label of the block (band_label)
      # goes on its first row. No row is added past row_limit. Returns the
      # row after the block.
      #: (DocsText, Integer, DocsSurface, DocsText, String, Integer) -> Integer
      def self.band(doc, row, surface, out, set, row_limit)
        fenced = doc.block(row)
        last = row
        r = row
        while r < doc.count && (doc.block(r) == fenced || (doc.block(r) == 0 && doc.line(r).empty?))
          last = r if doc.block(r) == fenced
          r += 1
        end
        start = surface.band_start_at(doc.fence_column(fenced))
        stop = surface.band_end
        lead = surface.margin < DocsSurface::MIN_MARGIN ? 0 : BAND_LEAD
        width = stop - start + 1
        room = width - lead - DocsSurface::BAND_HANG
        room = 1 if room < 1
        inset = start - surface.band_start
        label = band_label(doc, row, set)
        out.line_at = doc.fence_open(fenced)
        band_pad(doc, row, width, inset, out, row_limit)
        r = row
        while r <= last && out.count < row_limit
          out.line_at = doc.source(r)
          band_line(doc, r, room, lead, width, inset, r == row ? label : "", out, set, row_limit)
          r += 1
        end
        out.line_at = doc.fence_close(fenced) >= 0 ? doc.fence_close(fenced) : doc.source(last)
        band_pad(doc, row, width, inset, out, row_limit)
        last + 1
      end

      # Adds one fill row of the band whose first row is row: inset spaces
      # and width spaces under a raise span over the width, no label and no
      # mark, counted against row_limit.
      #: (DocsText, Integer, Integer, Integer, DocsText, Integer) -> void
      def self.band_pad(doc, row, width, inset, out, row_limit)
        return if out.count >= row_limit
        piece = " " * (inset + width)
        at = out.add_row(piece, doc.syntax(row), doc.block(row))
        out.add_span(at, inset, inset + width, Highlight::MARKUP_RAISE)
      end

      # The columns a fenced row's code is indented by on the surface: the
      # reading surface keeps CODE_INDENT (its band draws the code from the
      # margin), a documentation float none, its code on the prose column
      # and marked by its fill (docs/design.md section 9, the float inset).
      #: (DocsSurface) -> Integer
      def self.code_indent(surface)
        surface.reading? ? CODE_INDENT : 0
      end

      # The label of the fenced block whose first row is row: for a
      # mermaid fence DIAGRAM_LABEL, whatever a highlighter did (a
      # diagram is not drawn, and its source is never highlighted); for
      # another block none when a highlighter tokenized it, else its
      # fence's name, or NO_LABEL for a fence that names none.
      #: (DocsText, Integer, String) -> String
      def self.band_label(doc, row, set)
        name = doc.syntax(row)
        return (set == "ascii" ? ASCII_DIAGRAM_LABEL : DIAGRAM_LABEL) if name == DIAGRAM
        return "" if doc.lit?(doc.block(row))
        name.empty? ? NO_LABEL : name
      end

      # Adds the row of the document past its two-column indent, and past
      # the indent of its block's fence line (DocsText#fence_strip) up to
      # that many spaces, to out as rows of the band, each after inset
      # spaces, the cells before a list item's band: the code cut into
      # pieces of at most room cells, each after a lead of lead spaces (the
      # cells of the band left of the margin) or, on a piece after the
      # first, the mark of a wrapped row and a space, which take the lead's
      # cells and, when it has fewer than BAND_LEAD, the first of the code's
      # room, and then the hang (the smaller of the row's indent,
      # HANG_LIMIT, and half the room), the piece then holding that much
      # less code; padded with spaces to the band's width, a raise span over
      # the whole row and the piece's tokens over it. A piece ends after the
      # last space or one of , ( . (wrap_break?) that follows some code and
      # lies within the last WRAP_WINDOW cells of its room, else on a
      # character boundary at the room's end; the spaces after a break open
      # no piece. The label, when there is one and the first piece leaves
      # LABEL_GAP cells between its code and it, ends where the code's room
      # ends, in the label group; a blank row is one blank row of the band.
      #: (DocsText, Integer, Integer, Integer, Integer, Integer, String, DocsText, String, Integer) -> void
      def self.band_line(doc, row, room, lead, width, inset, label, out, set, row_limit)
        text = doc.line(row)
        syntax = doc.syntax(row)
        fenced = doc.block(row)
        mark = set == "ascii" ? ASCII_WRAP_MARK : WRAP_MARK
        tag = DisplayWidth.text_width(label, 0)
        len = text.bytesize
        i = len < CODE_INDENT ? len : CODE_INDENT
        strip = doc.fence_strip(fenced)
        while strip > 0 && i < len && text.getbyte(i).to_i == 0x20
          i += 1
          strip -= 1
        end
        col = i
        indent = 0
        indent += 1 while i + indent < len && text.getbyte(i + indent).to_i == 0x20
        hang = indent
        hang = HANG_LIMIT if hang > HANG_LIMIT
        hang = room / 2 if hang > room / 2
        first = true
        while out.count < row_limit
          lead_cells = first ? lead : (lead > BAND_LEAD ? lead : BAND_LEAD)
          shift = first ? 0 : hang
          cap = first ? room : room - (lead_cells - lead) - hang
          cap = 1 if cap < 1
          used = 0
          stop = i
          stop_col = col
          seen = false
          broke = false
          brk_stop = i
          brk_col = col
          brk_used = 0
          while stop < len
            size = Utf8.size_at(text, stop, len)
            code = Utf8.code_at(text, stop, size)
            cells = DisplayWidth.control?(code) ? 1 : DisplayWidth.of(code)
            break if used + cells > cap && stop > i
            used += cells
            stop += size
            stop_col += 1
            seen = true if code != 0x20
            if seen && wrap_break?(code) && used + WRAP_WINDOW > cap
              broke = true
              brk_stop = stop
              brk_col = stop_col
              brk_used = used
            end
          end
          if stop < len && broke
            stop = brk_stop
            stop_col = brk_col
            used = brk_used
          else
            broke = false
          end
          piece = +""
          piece << " " * inset
          if first
            piece << " " * lead
          else
            piece << " " * (lead_cells - BAND_LEAD)
            piece << mark
            piece << " " * (1 + hang)
          end
          piece << text.byteslice(i, stop - i).to_s
          lead_chars = inset + lead_cells + shift + stop_col - col
          space = room - tag - used
          tagged = first && tag > 0 && stop >= len && space >= LABEL_GAP
          if tagged
            piece << " " * space
            piece << label
            after = width - lead - room
            piece << " " * after if after > 0
          else
            fill = width - lead_cells - shift - used
            piece << " " * fill if fill > 0
          end
          at = out.add_row(piece, syntax, fenced)
          out.add_span(at, inset, char_count(piece), Highlight::MARKUP_RAISE)
          out.copy_spans_in(doc, row, col, stop_col, at, inset + lead_cells + shift, Highlight::BAND_LAYER)
          out.add_span(at, inset + lead_cells - BAND_LEAD, inset + lead_cells - BAND_LEAD + 1, Highlight::MARKUP_BAND_LABEL) unless first
          out.add_span(at, lead_chars + space, lead_chars + space + tag, Highlight::MARKUP_BAND_LABEL) if tagged
          return if stop >= len
          first = false
          if broke
            while stop < len && text.getbyte(stop).to_i == 0x20
              stop += 1
              stop_col += 1
            end
          end
          i = stop
          col = stop_col
        end
      end

      # Whether a character ends a piece of a wrapped code row after
      # itself: a space, a comma, an opening parenthesis, or a full stop.
      #: (Integer) -> bool
      def self.wrap_break?(code)
        code == 0x20 || code == 0x2C || code == 0x28 || code == 0x2E
      end

      # The lines joined by newlines, at most limit bytes of them: a line
      # longer than the room left is read only up to it, cut back to a
      # character boundary, and nothing after it is read, so a huge line
      # costs no more than the reader reads.
      #: (Array[String], Integer) -> String
      def self.gather(lines, limit)
        out = +""
        row = 0
        while row < lines.length && out.bytesize < limit
          out << "\n" if row > 0
          line = lines[row]
          room = limit - out.bytesize
          if line.bytesize > room
            cut = room
            cut -= 1 while cut > 0 && (line.getbyte(cut).to_i & 0xC0) == 0x80
            out << line.byteslice(0, cut).to_s
            return out
          end
          out << line
          row += 1
        end
        out
      end

      # The byte after the table whose header is line and whose separator
      # row starts at byte start of body, its rows drawn into the document
      # at the surface's figure width, after a blank row when gap is set;
      # -1, nothing added, when the next line is no separator row of as
      # many cells as the header. Its rows are the lines holding a pipe
      # after the separator up to one that opens another block, at most
      # row_limit of them counted with the header, and no row is added
      # past row_limit. A table the width cannot give each column CELL_MIN
      # cells (table_room), on a float, or that fit_widths cannot fit, on
      # the reading surface, is drawn as records (draw_records).
      # Each cell is read into its own row of a scratch document, its
      # marks kept as spans on the reading surface and dropped on a float.
      #: (String, Integer, String, DocsText, String, Integer, Integer, DocsSurface, bool) -> Integer
      def self.table(body, start, line, doc, set, raw_limit, row_limit, surface, gap)
        len = body.bytesize
        return -1 if start > len
        stop = line_end(body, start)
        aligns = alignments(ControlText.line(body.byteslice(start, stop - start).to_s, raw_limit))
        cols = aligns.length
        return -1 if cols == 0
        head = split_cells(line)
        return -1 unless head.length == cols
        reading = surface.reading?
        cells = DocsText.new
        cells.notes = doc.notes
        cells.ascii = doc.ascii
        add_cells(head, cols, cells, reading)
        rows = 1
        start = stop + 1
        while start <= len && rows < row_limit
          stop = line_end(body, start)
          text = ControlText.line(body.byteslice(start, stop - start).to_s, raw_limit)
          break if !text.include?("|") || opens_block?(text)
          add_cells(split_cells(text), cols, cells, reading)
          rows += 1
          start = stop + 1
        end
        doc.add_row("", "", 0) if (gap || (reading && doc.count > 0)) && doc.count < row_limit
        first = doc.count
        draw_table(cells, aligns, rows, doc, set, row_limit, surface)
        doc.mark_figures(first)
        start
      end

      # The cells the columns of a table of cols columns of a float share
      # within width cells: the width less the frame (3 cells a column and
      # 1).
      #: (Integer, Integer) -> Integer
      def self.table_room(cols, width)
        width - 3 * cols - 1
      end

      # The byte of the line feed ending the line that starts at byte
      # start of body, or the body's end.
      #: (String, Integer) -> Integer
      def self.line_end(body, start)
        found = body.byteindex("\n", Utf8.boundary(body, start))
        found.nil? ? body.bytesize : found.to_i
      end

      # The cells of a table line, each stripped: cut at every pipe not
      # escaped as "\|", one leading and one trailing pipe dropped. Each
      # cell is one slice of the line, taken at the pipe that ends it; a
      # pipe or a backslash is never a byte of a multi-byte character, so
      # the scan steps by byte.
      #: (String) -> Array[String]
      def self.split_cells(line)
        out = Array.new(0, "")
        text = line.strip
        len = text.bytesize
        i = len > 0 && text.getbyte(0).to_i == 0x7C ? 1 : 0
        from = i
        tail = true
        while i < len
          b = text.getbyte(i).to_i
          if b == 0x7C
            out << text.byteslice(from, i - from).to_s.strip
            i += 1
            from = i
            tail = false
          else
            i += b == 0x5C && text.getbyte(i + 1).to_i == 0x7C ? 2 : 1
            tail = true
          end
        end
        out << text.byteslice(from, len - from).to_s.strip if tail
        out
      end

      # The alignment of each cell of a separator row: ALIGN_LEFT for ---
      # or :--, ALIGN_CENTER for :-:, ALIGN_RIGHT for --:; none when the
      # line is no separator row, which holds a pipe and a hyphen and
      # nothing but spaces, pipes, colons, and hyphens, each cell hyphens
      # with an optional colon at either end.
      #: (String) -> Array[Integer]
      def self.alignments(line)
        out = Array.new(0, 0)
        return out unless line.include?("|") && line.include?("-")
        i = 0
        while i < line.bytesize
          b = line.getbyte(i).to_i
          return out unless b == 0x20 || b == 0x7C || b == 0x3A || b == 0x2D
          i += 1
        end
        cells = split_cells(line)
        c = 0
        while c < cells.length
          cell = cells[c]
          n = cell.bytesize
          left = n > 0 && cell.getbyte(0).to_i == 0x3A
          right = n > 1 && cell.getbyte(n - 1).to_i == 0x3A
          from = left ? 1 : 0
          to = right ? n - 1 : n
          return Array.new(0, 0) unless dashes?(cell, from, to)
          out << (left && right ? ALIGN_CENTER : (right ? ALIGN_RIGHT : ALIGN_LEFT))
          c += 1
        end
        out
      end

      # Whether the bytes [from, to) of the text are one or more hyphens
      # and nothing else.
      #: (String, Integer, Integer) -> bool
      def self.dashes?(text, from, to)
        return false unless to > from
        i = from
        while i < to
          return false unless text.getbyte(i).to_i == 0x2D
          i += 1
        end
        true
      end

      # Adds cols cells of a table row to cells, one row each, their inline
      # markup read out and its spans kept when reading is set and dropped
      # otherwise, a short row padded with empty cells and a long one cut.
      #: (Array[String], Integer, DocsText, bool) -> void
      def self.add_cells(row, cols, cells, reading)
        c = 0
        while c < cols
          at = cells.count
          text = c < row.length ? inline(row[c], 0, cells, at, reading) : ""
          cells.drop_spans(at) unless reading
          cells.add_row(text, "", 0)
          c += 1
        end
      end

      # Adds a table's rows, cols cells each in cells, to the document at
      # the surface's figure width, while the document is under row_limit
      # rows. On a float the top border, the header, a rule under it when
      # body rows follow, the body, and the bottom border, from the icon
      # set; on the reading surface no frame, at the widths fit_widths
      # gives (draw_plain); a table that cannot fit as records
      # (draw_records) on both.
      #: (DocsText, Array[Integer], Integer, DocsText, String, Integer, DocsSurface) -> void
      def self.draw_table(cells, aligns, rows, doc, set, row_limit, surface)
        cols = aligns.length
        base = doc.line_at
        if surface.reading?
          widths = fit_widths(cells, cols, rows, surface)
          if widths.empty?
            draw_records(cells, cols, rows, doc, row_limit, surface, base)
          else
            draw_plain(cells, aligns, widths, rows, doc, set, row_limit, base)
          end
          return
        end
        room = table_room(cols, surface.figure)
        if room < CELL_MIN * cols
          draw_records(cells, cols, rows, doc, row_limit, surface, base)
          return
        end
        widths = column_widths(cells, cols, room)
        box = box(set)
        doc.add_row(border(widths, box, BOX_TOP), "", 0) if doc.count < row_limit
        r = 0
        while r < rows && doc.count < row_limit
          draw_row(cells, r * cols, aligns, widths, doc, box, row_limit)
          doc.add_row(border(widths, box, BOX_MIDDLE), "", 0) if r == 0 && rows > 1 && doc.count < row_limit
          r += 1
        end
        doc.add_row(border(widths, box, BOX_BOTTOM), "", 0) if doc.count < row_limit
      end

      # Adds a table that cannot fit as records: each body row a record of
      # one row per cell (draw_record_cell), the header of the cell in the
      # minor heading group on the reading surface, padded to the widest
      # header plus RECORD_GAP cells, then the value wrapped at the rest of
      # the measure and hanging at the value column, one blank row
      # between records. The header column keeps CELL_MIN cells for the
      # values, a longer header wrapping. A table with no body row shows
      # its headers, one a row.
      #: (DocsText, Integer, Integer, DocsText, Integer, DocsSurface, Integer) -> void
      def self.draw_records(cells, cols, rows, doc, row_limit, surface, base)
        width = surface.measure
        reading = surface.reading?
        label = 0
        c = 0
        while c < cols
          cell = DisplayWidth.text_width(cells.line(c), 0)
          label = cell if cell > label
          c += 1
        end
        label = width - RECORD_GAP - CELL_MIN if label > width - RECORD_GAP - CELL_MIN
        label = 1 if label < 1
        value = width - label - RECORD_GAP
        value = 1 if value < 1
        if rows == 1
          doc.line_at = base
          c = 0
          while c < cols
            draw_record_cell(cells, c, -1, width, 0, doc, row_limit, reading)
            c += 1
          end
          return
        end
        r = 1
        while r < rows && doc.count < row_limit
          doc.line_at = table_line(base, r)
          doc.add_row("", "", 0) if r > 1 && doc.count < row_limit
          c = 0
          while c < cols
            draw_record_cell(cells, c, r * cols + c, label, value, doc, row_limit, reading)
            c += 1
          end
          r += 1
        end
      end

      # Adds the rows of one cell of a record: its header, the cell of
      # index head of cells, wrapped at label cells and padded to them, and
      # the value, the cell of index value_index (none when it is -1),
      # wrapped at value cells, RECORD_GAP cells after it, as many rows as
      # the taller of the two, the marks of each moved to its place and the
      # header's cells under the minor heading group when reading is set,
      # while the document is under row_limit rows.
      #: (DocsText, Integer, Integer, Integer, Integer, DocsText, Integer, bool) -> void
      def self.draw_record_cell(cells, head, value_index, label, value, doc, row_limit, reading)
        pieces = DocsText.new
        cell_lines(cells, head, label, row_limit, pieces)
        names = pieces.count
        cell_lines(cells, value_index, value, row_limit, pieces) if value_index >= 0
        height = pieces.count - names
        height = names if names > height
        line = 0
        while line < height && doc.count < row_limit
          at = doc.add_row("", "", 0)
          out = +""
          if line < names
            piece = pieces.line(line)
            size = char_count(piece)
            doc.add_span(at, 0, size, Highlight::MARKUP_MINOR) if reading
            doc.copy_spans(pieces, line, 0, size, at, 0)
            out << padded(piece, label, ALIGN_LEFT)
          else
            out << " " * label
          end
          if names + line < pieces.count && value_index >= 0
            out << " " * RECORD_GAP
            piece = pieces.line(names + line)
            doc.copy_spans(pieces, names + line, 0, char_count(piece), at, char_count(out))
            out << piece
          end
          doc.texts[at] = out.rstrip
          line += 1
        end
      end

      # Adds a table of the reading surface: no frame, the header's cells
      # in the table head group, one rule of the icon set's line glyph in
      # the mark group as wide as the table under the header, then the
      # body, the columns COLUMN_GAP cells apart, while the document is
      # under row_limit rows. The body breathes (rhythm_gap?): a blank row
      # between its rows when one of them wraps, else one after every
      # RHYTHM_EVERY rows of a body of more than RHYTHM_MIN rows, never
      # after the last.
      #: (DocsText, Array[Integer], Array[Integer], Integer, DocsText, String, Integer, Integer) -> void
      def self.draw_plain(cells, aligns, widths, rows, doc, set, row_limit, base)
        cols = aligns.length
        tall = tall_body?(cells, widths, rows)
        r = 0
        while r < rows && doc.count < row_limit
          doc.line_at = table_line(base, r)
          draw_plain_row(cells, r * cols, r == 0, aligns, widths, doc, row_limit)
          if r == 0 && doc.count < row_limit
            total = COLUMN_GAP * (cols - 1)
            c = 0
            while c < cols
              total += widths[c]
              c += 1
            end
            doc.line_at = base + 1
            at = doc.add_row(box(set)[BOX_LINE] * total, "", 0)
            doc.add_span(at, 0, total, Highlight::MARKUP_MARK)
          end
          doc.line_at = table_line(base, r + 1)
          doc.add_row("", "", 0) if rhythm_gap?(r, rows, tall) && doc.count < row_limit
          r += 1
        end
      end

      # The source line of row r of a table whose header is on line base, r
      # 0 the header: its separator row stands between it and the body.
      #: (Integer, Integer) -> Integer
      def self.table_line(base, r)
        r == 0 ? base : base + r + 1
      end

      # Whether some body cell is wider than its column, so its row wraps.
      #: (DocsText, Array[Integer], Integer) -> bool
      def self.tall_body?(cells, widths, rows)
        cols = widths.length
        r = 1
        while r < rows
          c = 0
          while c < cols
            return true if DisplayWidth.text_width(cells.line(r * cols + c), 0) > widths[c]
            c += 1
          end
          r += 1
        end
        false
      end

      # Whether a blank row follows row r (0 the header) of a table of
      # rows rows: after a body row but the last when some row wraps, else
      # after every RHYTHM_EVERY body rows of a body of more than
      # RHYTHM_MIN rows.
      #: (Integer, Integer, bool) -> bool
      def self.rhythm_gap?(r, rows, tall)
        return false if r == 0 || r >= rows - 1
        return true if tall
        rows - 1 > RHYTHM_MIN && r % RHYTHM_EVERY == 0
      end

      # The text width of each of the cols columns: its widest cell, at
      # least CELL_MIN; when the table would be wider than room cells,
      # the columns are capped at the widest cap that fits (shrink_widths).
      #: (DocsText, Integer, Integer) -> Array[Integer]
      def self.column_widths(cells, cols, room)
        shrink_widths(natural_widths(cells, cols), room)
      end

      # The widest cell of each of the cols columns, at least CELL_MIN.
      #: (DocsText, Integer) -> Array[Integer]
      def self.natural_widths(cells, cols)
        natural = Array.new(cols, CELL_MIN)
        i = 0
        while i < cells.count
          cell_width = DisplayWidth.text_width(cells.line(i), 0)
          natural[i % cols] = cell_width if cell_width > natural[i % cols]
          i += 1
        end
        natural
      end

      # The natural widths when they fit room cells; else each capped at
      # the widest cap that fits, the room left going a cell each to the
      # capped columns in order, so the widest columns give way first.
      #: (Array[Integer], Integer) -> Array[Integer]
      def self.shrink_widths(natural, room)
        cols = natural.length
        widest = CELL_MIN
        c = 0
        while c < cols
          widest = natural[c] if natural[c] > widest
          c += 1
        end
        return natural if capped_sum(natural, widest) <= room
        low = CELL_MIN
        high = widest
        while low < high
          mid = (low + high + 1) / 2
          if capped_sum(natural, mid) <= room
            low = mid
          else
            high = mid - 1
          end
        end
        out = Array.new(cols, 0)
        left = room
        c = 0
        while c < cols
          out[c] = natural[c] < low ? natural[c] : low
          left -= out[c]
          c += 1
        end
        c = 0
        while c < cols && left > 0
          if natural[c] > out[c]
            out[c] += 1
            left -= 1
          end
          c += 1
        end
        out
      end

      # The column widths of a table of the reading surface, or none when
      # it is better drawn as records. A column whose body cells hold no
      # space and are at most WORD_MAX cells is fixed: as wide as its widest
      # body cell or its header's longest word, at least CELL_MIN, never
      # wrapped. Every other column is flexible. The table is tried at the
      # measure, then at the figure width (fit_at); a table with no body
      # row has no fixed column.
      #: (DocsText, Integer, Integer, DocsSurface) -> Array[Integer]
      def self.fit_widths(cells, cols, rows, surface)
        fixed = Array.new(cols, false)
        base = Array.new(cols, CELL_MIN)
        c = 0
        while rows > 1 && c < cols
          ok = true
          widest = 0
          r = 1
          while r < rows && ok
            text = cells.line(r * cols + c)
            cell = DisplayWidth.text_width(text, 0)
            ok = false if cell > WORD_MAX || text.include?(" ")
            widest = cell if cell > widest
            r += 1
          end
          if ok
            word = longest_word(cells.line(c))
            fixed[c] = true
            base[c] = widest > word ? widest : word
            base[c] = CELL_MIN if base[c] < CELL_MIN
          end
          c += 1
        end
        natural = natural_widths(cells, cols)
        got = fit_at(fixed, base, natural, surface.measure)
        return got if !got.empty? || surface.figure <= surface.measure
        fit_at(fixed, base, natural, surface.figure)
      end

      # The widths of a table within w cells, none when it does not fit:
      # the fixed columns as they are, the flexible ones sharing the rest
      # (shrink_widths), accepted when each flexible column that wraps keeps
      # WRAP_MIN cells.
      #: (Array[bool], Array[Integer], Array[Integer], Integer) -> Array[Integer]
      def self.fit_at(fixed, base, natural, w)
        cols = fixed.length
        room = w - COLUMN_GAP * (cols - 1)
        flex = Array.new(0, 0)
        used = 0
        c = 0
        while c < cols
          if fixed[c]
            used += base[c]
          else
            flex << natural[c]
          end
          c += 1
        end
        return Array.new(0, 0) if room - used < CELL_MIN * flex.length
        shrunk = shrink_widths(flex, room - used)
        out = Array.new(cols, 0)
        k = 0
        c = 0
        while c < cols
          if fixed[c]
            out[c] = base[c]
          else
            return Array.new(0, 0) if shrunk[k] < flex[k] && shrunk[k] < WRAP_MIN
            out[c] = shrunk[k]
            k += 1
          end
          c += 1
        end
        out
      end

      # The cells of the longest word of the text, a word ending at a
      # space.
      #: (String) -> Integer
      def self.longest_word(text)
        best = 0
        word = 0
        len = text.bytesize
        i = 0
        while i < len
          size = Utf8.size_at(text, i, len)
          if text.getbyte(i).to_i == 0x20
            best = word if word > best
            word = 0
          else
            word += DisplayWidth.of(Utf8.code_at(text, i, size))
          end
          i += size
        end
        word > best ? word : best
      end

      # The sum of the widths, each capped at cap.
      #: (Array[Integer], Integer) -> Integer
      def self.capped_sum(widths, cap)
        total = 0
        i = 0
        while i < widths.length
          total += widths[i] < cap ? widths[i] : cap
          i += 1
        end
        total
      end

      # Cuts the cells of one table row, from index first of cells, into
      # pieces of their columns' widths (cell_lines), added to pieces, and
      # adds to starts the index in pieces of each column's first piece and
      # then the count; returns the row's height, the most pieces a cell
      # wrapped to.
      #: (DocsText, Integer, Array[Integer], Integer, DocsText, Array[Integer]) -> Integer
      def self.row_pieces(cells, first, widths, limit, pieces, starts)
        height = 1
        c = 0
        while c < widths.length
          starts << pieces.count
          cell_lines(cells, first + c, widths[c], limit, pieces)
          height = pieces.count - starts[c] if pieces.count - starts[c] > height
          c += 1
        end
        starts << pieces.count
        height
      end

      # Adds the lines of one framed table row, its cells from index first
      # of cells: as many as its tallest cell wraps to, each cell aligned
      # in its column and blank below its last piece, while the document is
      # under row_limit rows.
      #: (DocsText, Integer, Array[Integer], Array[Integer], DocsText, Array[String], Integer) -> void
      def self.draw_row(cells, first, aligns, widths, doc, box, row_limit)
        cols = aligns.length
        pieces = DocsText.new
        starts = Array.new(0, 0)
        height = row_pieces(cells, first, widths, row_limit, pieces, starts)
        side = box[BOX_SIDE]
        line = 0
        while line < height && doc.count < row_limit
          out = +""
          out << side
          c = 0
          while c < cols
            at = starts[c] + line
            out << " "
            out << padded(at < starts[c + 1] ? pieces.line(at) : "", widths[c], aligns[c])
            out << " "
            out << side
            c += 1
          end
          doc.add_row(out, "", 0)
          line += 1
        end
      end

      # Adds the lines of one table row of the reading surface, its cells
      # from index first of cells: as many as its tallest cell wraps to,
      # each cell aligned in its column, the columns COLUMN_GAP cells apart
      # and the line trimmed at its right, the marks of each piece moved
      # to its place and, for the header, the table head group under
      # them, while the document is under row_limit rows.
      #: (DocsText, Integer, bool, Array[Integer], Array[Integer], DocsText, Integer) -> void
      def self.draw_plain_row(cells, first, header, aligns, widths, doc, row_limit)
        cols = aligns.length
        pieces = DocsText.new
        starts = Array.new(0, 0)
        height = row_pieces(cells, first, widths, row_limit, pieces, starts)
        line = 0
        while line < height && doc.count < row_limit
          at = doc.add_row("", "", 0)
          out = +""
          c = 0
          while c < cols
            out << " " * COLUMN_GAP if c > 0
            index = starts[c] + line
            if index < starts[c + 1]
              piece = pieces.line(index)
              gap = widths[c] - DisplayWidth.text_width(piece, 0)
              gap = 0 if gap < 0
              col = char_count(out) + pad_left(gap, aligns[c])
              size = char_count(piece)
              doc.add_span(at, col, col + size, Highlight::MARKUP_TABLE_HEAD) if header
              doc.copy_spans(pieces, index, 0, size, at, col)
              out << padded(piece, widths[c], aligns[c])
            else
              out << " " * widths[c]
            end
            c += 1
          end
          doc.texts[at] = out.rstrip
          line += 1
        end
      end

      # Adds to out, as rows, the text of row index of cells cut into
      # pieces of at most width cells (cut_piece), at most limit of them,
      # the row's spans cut with them, the spaces a cut leaves at the start
      # of the next piece dropped; one empty piece for an empty text.
      #: (DocsText, Integer, Integer, Integer, DocsText) -> void
      def self.cell_lines(cells, index, width, limit, out)
        text = cells.line(index)
        len = text.bytesize
        added = 0
        start = 0
        start_col = 0
        end_col = 0
        while start < len && added < limit
          cut = cut_piece(text, start, start_col, 0, width, 0)
          if cut[0] >= len
            end_col = cut[1]
            break
          end
          at = out.add_row(text.byteslice(start, cut[0] - start).to_s.rstrip, "", 0)
          out.copy_spans(cells, index, start_col, cut[1], at, 0)
          added += 1
          start = cut[2]
          start_col = cut[3]
          while start < len && text.getbyte(start).to_i == 0x20
            start += 1
            start_col += 1
          end
        end
        return unless added == 0 || (start < len && added < limit)
        at = out.add_row(text.byteslice(start, len - start).to_s, "", 0)
        out.copy_spans(cells, index, start_col, end_col, at, 0)
      end

      # Where the piece of the text that starts at byte start, column
      # start_col, is cut when used cells are already taken and it may
      # hold width cells: its first character is always kept, and when
      # the next does not fit the piece ends at the last space after
      # text (a space inside the first prefix bytes, or before any text
      # of the piece, is no break) or, with none, before that character.
      # Returns the byte and the column the piece ends at, then the byte
      # and the column the next piece starts at, which are the first two
      # again but for a cut at a space, whose own cell the next piece
      # leaves out; a piece that holds the rest of the text ends at its
      # length. cell_lines and wrapped both cut with it.
      #: (String, Integer, Integer, Integer, Integer, Integer) -> Array[Integer]
      def self.cut_piece(text, start, start_col, used, width, prefix)
        len = text.bytesize
        space = -1
        space_col = -1
        seen = false
        i = start
        col = start_col
        while i < len
          size = Utf8.size_at(text, i, len)
          step = DisplayWidth.of(Utf8.code_at(text, i, size))
          if used + step > width && i > start
            return [space, space_col, space + 1, space_col + 1] if space > start
            return [i, col, i, col]
          end
          if text.getbyte(i).to_i == 0x20
            if seen
              space = i
              space_col = col
            end
          elsif i >= prefix
            seen = true
          end
          used += step
          i += size
          col += 1
        end
        [len, col, len, col]
      end

      # The piece padded with spaces to width cells by its alignment, a
      # centered piece's odd cell on its right.
      #: (String, Integer, Integer) -> String
      def self.padded(piece, width, align)
        gap = width - DisplayWidth.text_width(piece, 0)
        gap = 0 if gap < 0
        left = pad_left(gap, align)
        out = +""
        out << " " * left
        out << piece
        out << " " * (gap - left)
        out
      end

      # The cells of gap spare cells that go before a piece: all of them
      # for ALIGN_RIGHT, half for ALIGN_CENTER, none for ALIGN_LEFT.
      #: (Integer, Integer) -> Integer
      def self.pad_left(gap, align)
        return gap if align == ALIGN_RIGHT
        return gap / 2 if align == ALIGN_CENTER
        0
      end

      # A border line of a table whose columns are widths wide: the left
      # corner or tee at index at of the box, the joint after it between
      # columns, the right one after that, the horizontal line between.
      #: (Array[Integer], Array[String], Integer) -> String
      def self.border(widths, box, at)
        out = +""
        out << box[at]
        c = 0
        while c < widths.length
          out << box[at + 1] if c > 0
          (widths[c] + 2).times { out << box[BOX_LINE] }
          c += 1
        end
        out << box[at + 2]
        out
      end

      # The table border pieces of the icon set: plain for "ascii", else
      # BOX.
      #: (String) -> Array[String]
      def self.box(set)
        set == "ascii" ? ASCII_BOX : BOX
      end

      # The language a fence's info string names: its first word, at most
      # SYNTAX_LIMIT bytes of ASCII, "" for none.
      #: (String) -> String
      def self.fence_syntax(line)
        len = line.bytesize
        i = 0
        i += 1 while i < len && line.getbyte(i).to_i == 0x20
        mark = line.getbyte(i).to_i
        i += 1 while i < len && line.getbyte(i).to_i == mark
        i += 1 while i < len && line.getbyte(i).to_i == 0x20
        from = i
        while i < len && i - from < SYNTAX_LIMIT
          b = line.getbyte(i).to_i
          break if b <= 0x20 || b >= 0x7F
          i += 1
        end
        line.byteslice(from, i - from).to_s
      end

      # The number of characters of a text.
      #: (String) -> Integer
      def self.char_count(text)
        len = text.bytesize
        i = 0
        n = 0
        while i < len
          i += Utf8.size_at(text, i, len)
          n += 1
        end
        n
      end

      # Whether the line opens or closes fenced code: at most three spaces,
      # then three backticks or tildes.
      #: (String) -> bool
      def self.fence?(line)
        i = 0
        i += 1 while i < 3 && line.getbyte(i).to_i == 0x20
        mark = line.getbyte(i).to_i
        return false unless mark == 0x60 || mark == 0x7E
        line.getbyte(i + 1).to_i == mark && line.getbyte(i + 2).to_i == mark
      end

      # A line outside code with its block markers read and its inline
      # markup taken out, its spans added to the document's row at, its
      # markers those of the icon set; a heading's span reaches the end of
      # a line of at most raw_limit bytes, in the group of its level on the
      # reading surface (heading_group) and in @markup.heading on a float.
      # On the reading surface a list item is drawn by reading_item, and a
      # line that is no item and is indented under two cells closes the
      # open items.
      #: (String, DocsText, Integer, String, Integer, ReadingState) -> String
      def self.block(line, doc, at, set, raw_limit, state)
        len = line.bytesize
        scan = markers(line)
        i = marker_stop(scan)
        depth = marker_depth(scan)
        rest = line.byteslice(i, len - i).to_s
        item = state.reading && item?(rest) && !rule?(rest)
        state.callout = false if depth == 0
        if state.reading && marker_indent(scan) < 2 && !item
          state.close_lists
          state.item_column = 0 unless rest.empty?
        end
        return reading_item(rest, scan, doc, at, set, raw_limit, state) if item
        indent = marker_indent(scan) / 2
        indent = NEST_LIMIT if indent > NEST_LIMIT
        out = +""
        out << quote_lead(depth, set, state.reading)
        indent.times { out << "  " }
        state.prefix = out + ""
        if rule?(rest)
          return out + reading_rule(out, doc, at, set, state) if state.reading
          out << rule(set)
          return out
        end
        offset = char_count(out)
        level = state.reading && marker_indent(scan) >= 4 ? 0 : heading_level(rest)
        rest = heading_text(rest, level)
        kind = state.reading && depth > 0 && level == 0 ? callout_kind(rest) : -1
        state.callout = true if kind >= 0
        doc.add_span(at, offset, offset + raw_limit, Highlight::MARKUP_QUOTE) if state.reading && depth > 0 && !state.callout
        doc.add_span(at, offset, offset + raw_limit, heading_group(level, state)) if level > 0
        return out + callout(rest, kind, offset, doc, at, set, state) if kind >= 0
        mark = rest.getbyte(0).to_i
        if !state.reading && (mark == 0x2D || mark == 0x2A || mark == 0x2B) && rest.getbyte(1).to_i == 0x20
          out << bullet(set)
          state.prefix = out + ""
          offset += 2
          rest = rest.byteslice(2, rest.bytesize - 2).to_s
        end
        out << inline(rest, offset, doc, at, state.reading)
        out
      end

      # The start of a row inside depth quotes: a bar from the icon set for
      # each, on a float; on the reading surface QUOTE_INDENT cells of
      # spaces for each and no bar.
      #: (Integer, String, bool) -> String
      def self.quote_lead(depth, set, reading)
        out = +""
        if reading
          (QUOTE_INDENT * depth).times { out << " " }
        else
          depth.times { out << bar(set) }
        end
        out
      end

      # The kind of the callout the text of a quote opens, the index in
      # CALLOUT_TAGS of its bracket tag ("[!NOTE]", in any case, then a
      # space or the end), -1 for any other text.
      #: (String) -> Integer
      def self.callout_kind(text)
        return -1 unless text.getbyte(0).to_i == 0x5B && text.getbyte(1).to_i == 0x21
        close = text.byteindex("]", Utf8.boundary(text, 2))
        return -1 if close.nil?
        stop = close.to_i
        return -1 unless text.bytesize == stop + 1 || text.getbyte(stop + 1).to_i == 0x20
        tag = text.byteslice(2, stop - 2).to_s.upcase
        CALLOUT_TAGS.include?(tag) ? CALLOUT_TAGS.index(tag).to_i : -1
      end

      # The kind of block the reading line opens (ReadingState::BLOCK_TEXT,
      # BLOCK_LIST, BLOCK_QUOTE, or BLOCK_CALLOUT), read as block reads it:
      # a list item, or a line indented two cells or more while a list is
      # open, is a list; inside a quote a callout's tag or a callout's later
      # line is a callout, any other line a quote; the rest is text.
      #: (String, ReadingState) -> Integer
      def self.block_kind(line, state)
        scan = markers(line)
        stop = marker_stop(scan)
        rest = line.byteslice(stop, line.bytesize - stop).to_s
        depth = marker_depth(scan)
        return ReadingState::BLOCK_LIST if item?(rest) && !rule?(rest)
        return ReadingState::BLOCK_LIST if depth == 0 && marker_indent(scan) >= 2 && !state.indents.empty?
        if depth > 0
          return ReadingState::BLOCK_CALLOUT if state.callout || callout_kind(rest) >= 0
          return ReadingState::BLOCK_QUOTE
        end
        ReadingState::BLOCK_TEXT
      end

      # The row of a callout of the kind: its bracket tag dropped for the
      # kind's word in @markup.heading.minor, a warning or a caution
      # putting the warning mark in the warning tone before it, then the
      # text after the tag. The row's spans are added to the document's row
      # at, from column offset.
      #: (String, Integer, Integer, DocsText, Integer, String, ReadingState) -> String
      def self.callout(text, kind, offset, doc, at, set, state)
        out = +""
        col = offset
        if kind >= CALLOUT_WARNING
          out << (set == "ascii" ? ASCII_WARNING_MARK : WARNING_MARK)
          out << " "
          doc.add_span(at, col, col + 1, Highlight::DIAGNOSTIC_WARN)
          col += 2
        end
        word = CALLOUT_WORDS[kind]
        doc.add_span(at, col, col + word.length, Highlight::MARKUP_MINOR)
        out << word
        col += word.length
        tail = text.byteslice(text.byteindex("]", Utf8.boundary(text, 2)).to_i + 1, text.bytesize).to_s.strip
        unless tail.empty?
          out << " "
          out << inline(tail, col + 1, doc, at, state.reading)
        end
        out
      end

      # The row of a list item on the reading surface, its text read from
      # rest and its spans added to the document's row at: its quote bars,
      # 3 cells for each open level (at most 3 levels in), then its mark
      # and two spaces (a bullet, its level's glyph in @markup.mark; a
      # task, an open one in @markup.mark or a done one and its text in
      # @markup.heading.minor) or its number and delimiter in
      # @markup.heading.minor, left-padded to the widest number of its list
      # (ordered_width) and followed by one space. The cells before the
      # text are kept in state.prefix, for a wrapped row to hang under.
      #: (String, Integer, DocsText, Integer, String, Integer, ReadingState) -> String
      def self.reading_item(rest, scan, doc, at, set, raw_limit, state)
        depth = marker_depth(scan)
        spaces = marker_indent(scan)
        level = state.enter(spaces)
        lead = quote_lead(depth, set, true)
        (3 * (level > 3 ? 3 : level)).times { lead << " " }
        lead_cols = char_count(lead)
        doc.add_span(at, lead_cols, lead_cols + raw_limit, Highlight::MARKUP_QUOTE) if depth > 0 && !state.callout
        prefix = +""
        prefix << lead
        body = ""
        if rest.getbyte(0).to_i >= 0x30 && rest.getbyte(0).to_i <= 0x39
          digits = number_digits(rest)
          width = ordered_width(state, level, spaces, depth, digits)
          prefix << " " * (width - digits)
          prefix << rest.byteslice(0, digits + 1).to_s
          prefix << " "
          body = rest.byteslice(digits + 2, rest.bytesize - digits - 2).to_s
          from = lead_cols + width - digits
          doc.add_span(at, from, from + digits + 1, Highlight::MARKUP_MINOR)
        else
          body = rest.byteslice(2, rest.bytesize - 2).to_s
          task = task_state(body)
          body = body.byteslice(4, body.bytesize - 4).to_s if task > 0
          kind = level > 0 ? 1 : 0
          kind = task + 1 if task > 0
          prefix << reading_mark(set, kind)
          prefix << "  "
          if kind == 3
            doc.add_span(at, lead_cols, lead_cols + raw_limit, Highlight::MARKUP_MINOR)
          else
            doc.add_span(at, lead_cols, lead_cols + 1, Highlight::MARKUP_MARK)
          end
        end
        state.prefix = prefix
        state.item_column = char_count(prefix) if level == 0
        prefix + inline(body, char_count(prefix), doc, at, true)
      end

      # Whether the text of a bullet item opens a task: 1 for "[ ]", 2 for
      # "[x]" or "[X]", each followed by a space or the end, else 0.
      #: (String) -> Integer
      def self.task_state(body)
        return 0 unless body.getbyte(0).to_i == 0x5B && body.getbyte(2).to_i == 0x5D
        return 0 unless body.bytesize == 3 || body.getbyte(3).to_i == 0x20
        mark = body.getbyte(1).to_i
        return 1 if mark == 0x20
        mark == 0x78 || mark == 0x58 ? 2 : 0
      end

      # The mark of the icon set the reading surface draws for a kind of
      # item: 0 a bullet, 1 a nested bullet, 2 an open task, 3 a done task.
      #: (String, Integer) -> String
      def self.reading_mark(set, kind)
        set == "ascii" ? ASCII_READING_MARKS[kind] : READING_MARKS[kind]
      end

      # The digits an ordered item's number starts with, at most 9.
      #: (String) -> Integer
      def self.number_digits(text)
        i = 0
        i += 1 while i < 9 && text.getbyte(i).to_i >= 0x30 && text.getbyte(i).to_i <= 0x39
        i
      end

      # The digits of the widest number among the ordered items of the list
      # that the item on the line starting at state.at, at level, belongs
      # to; own is that item's. The text after the line is scanned once for
      # the list, up to the first line that ends it (a line of another
      # quote depth, a bullet at the item's indentation, an item or other
      # text less deep than it), and the answer kept per level for the
      # items until then, so a long list costs one pass, not one for each
      # item.
      #: (ReadingState, Integer, Integer, Integer, Integer) -> Integer
      def self.ordered_width(state, level, spaces, depth, own)
        return state.digits[level] if state.at < state.stops[level]
        body = state.text
        len = body.bytesize
        widest = own
        pos = line_end(body, state.at) + 1
        while pos <= len
          stop = line_end(body, pos)
          line = body.byteslice(pos, stop - pos).to_s
          scan = markers(line)
          break unless marker_depth(scan) == depth
          rest = line.byteslice(marker_stop(scan), line.bytesize - marker_stop(scan)).to_s
          unless rest.strip.empty?
            indent = marker_indent(scan)
            if item?(rest)
              break if indent < spaces
              if indent == spaces
                break unless rest.getbyte(0).to_i >= 0x30 && rest.getbyte(0).to_i <= 0x39
                widest = number_digits(rest) if number_digits(rest) > widest
              end
            else
              break if indent <= spaces
            end
          end
          pos = stop + 1
        end
        state.stops[level] = pos
        state.digits[level] = widest
        widest
      end

      # Whether a reading line is a thematic break: after its quote markers,
      # a rule, its text indented under four cells.
      #: (String) -> bool
      def self.reading_rule?(line)
        scan = markers(line)
        return false if marker_indent(scan) >= 4
        stop = marker_stop(scan)
        rule?(line.byteslice(stop, line.bytesize - stop).to_s)
      end

      # The cells of a thematic break on the reading surface after the lead
      # (the quote indentation of the row): spaces to centre READING_RULE in
      # the measure, then the rule of the icon set, its span in the mark
      # group added to the document's row at.
      #: (String, DocsText, Integer, String, ReadingState) -> String
      def self.reading_rule(lead, doc, at, set, state)
        pad = (state.measure - 6) / 2 - char_count(lead)
        pad = 0 if pad < 0
        col = char_count(lead) + pad
        doc.add_span(at, col, col + 6, Highlight::MARKUP_MARK)
        (" " * pad) + (set == "ascii" ? ASCII_READING_RULE : READING_RULE)
      end

      # The level of the heading a reading line opens, 1 to 6, 0 for none:
      # a line indented four or more cells is code, whatever it starts
      # with.
      #: (String) -> Integer
      def self.reading_heading(line)
        scan = markers(line)
        return 0 if marker_indent(scan) >= 4
        stop = marker_stop(scan)
        heading_level(line.byteslice(stop, line.bytesize - stop).to_s)
      end

      # The blank rows a heading of the level needs above it, before any
      # row but the first: two for a later level-one heading (titled says
      # the title was drawn) and a level-two heading, one for the other
      # headings, none for a line that is no heading.
      #: (Integer, bool) -> Integer
      def self.heading_rows_above(level, titled)
        return 0 if level == 0
        return 2 if level == 2 || (level == 1 && titled)
        1
      end

      # The highlight group of a heading of the level: @markup.heading on
      # a float, on the reading surface the title's for the first level-one
      # heading, @markup.heading for the other level-one to level-three
      # headings, and the minor group for the rest.
      #: (Integer, ReadingState) -> Integer
      def self.heading_group(level, state)
        return Highlight::MARKUP_HEADING unless state.reading
        return Highlight::MARKUP_TITLE if level == 1 && !state.titled
        level <= 3 ? Highlight::MARKUP_HEADING : Highlight::MARKUP_MINOR
      end

      # Whether the text is a thematic break: three or more of one of -, *,
      # or _ and nothing else but spaces.
      #: (String) -> bool
      def self.rule?(text)
        mark = text.getbyte(0).to_i
        return false unless mark == 0x2D || mark == 0x2A || mark == 0x5F
        count = 0
        i = 0
        while i < text.bytesize
          b = text.getbyte(i).to_i
          if b == mark
            count += 1
          elsif b != 0x20
            return false
          end
          i += 1
        end
        count >= 3
      end

      # The level of the heading the text opens, 1 to 6, 0 for none: one
      # to six markers, then a space or nothing.
      #: (String) -> Integer
      def self.heading_level(text)
        len = text.bytesize
        i = 0
        i += 1 while i < len && i < 7 && text.getbyte(i).to_i == 0x23
        return 0 if i == 0 || i > 6
        i == len || text.getbyte(i).to_i == 0x20 ? i : 0
      end

      # Whether the text is a heading.
      #: (String) -> bool
      def self.heading?(text)
        heading_level(text) > 0
      end

      # The text after a heading's markers and the space after them, the
      # text itself when its level is 0.
      #: (String, Integer) -> String
      def self.heading_text(text, level)
        return text if level == 0
        len = text.bytesize
        return "" if level >= len
        text.byteslice(level + 1, len - level - 1).to_s
      end

      # The text without its inline markup. A link's or an image's text is
      # gathered apart from its opening bracket until "](" ends it and its
      # target is skipped to ")"; another bracket, a "]" not followed by
      # "(", or the end gives the bracket back, so every byte is read once.
      # The spans of its code spans, strong and emphasized runs, and link
      # texts are added to the document's row at, the text starting at
      # column offset; a run left open has none. A code span keeps every
      # byte between its backticks, markers, brackets, and backslashes
      # included. On the reading surface (reading) a code span is drawn in
      # the raise group and a ~~struck~~ run, its tildes dropped, in the
      # strike group, and an image is the word image in the mark group, two
      # spaces, and its alt text in the quote group; a float keeps the raw
      # group, reads the tildes as text, and draws an image as a link.
      #: (String, Integer, DocsText, Integer, bool) -> String
      def self.inline(text, offset, doc, at, reading)
        out = +""
        link = +""
        open = false
        closes = true
        col = offset
        link_cols = 0
        code_from = -1
        strong_from = -1
        italic_from = -1
        strike_from = -1
        bang = false
        image = false
        code_group = reading ? Highlight::MARKUP_RAISE : Highlight::MARKUP_RAW
        len = text.bytesize
        i = 0
        while i < len
          b = text.getbyte(i).to_i
          target = open ? link : out
          if code_from >= 0 && b != 0x60
            size = b < 0x80 ? 1 : Utf8.size_at(text, i, len)
            out << text.byteslice(i, size).to_s
            col += 1
            i += size
          elsif b == 0x5C && i + 1 < len && PUNCTUATION.include?(text.byteslice(i + 1, 1).to_s)
            target << text.byteslice(i + 1, 1).to_s
            if open
              link_cols += 1
            else
              col += 1
            end
            i += 2
          elsif b == 0x60
            unless open
              if code_from < 0
                code_from = col unless i + 1 >= len || text.byteindex("`", Utf8.boundary(text, i + 1)).nil?
              else
                doc.add_span(at, code_from, col, code_group)
                code_from = -1
              end
            end
            i += 1
          elsif b == 0x21 && text.getbyte(i + 1).to_i == 0x5B
            bang = true
            i += 1
          elsif b == 0x5B
            note = reading && !open ? note_close(text, i) : -1
            if note >= 0 && text.getbyte(i + 1).to_i == 0x5E
              name = text.byteslice(i + 2, note - i - 2).to_s
              number = doc.note_number(name)
              mark = doc.note_mark(number)
              doc.add_span(at, col, col + char_count(mark), Highlight::MARKUP_MINOR)
              doc.add_link(at, col, col + char_count(mark), number, name)
              out << mark
              col += char_count(mark)
              i = note + 1
            else
              if open
                out << "["
                out << link
                col += 1 + link_cols
              end
              link = +""
              link_cols = 0
              open = true
              image = reading && bang
              bang = false
              i += 1
            end
          elsif b == 0x5D && open && text.getbyte(i + 1).to_i == 0x28 && closes
            found = LinkTarget.close(text, Utf8.boundary(text, i + 2))
            open = false
            if found < 0
              closes = false
              out << "["
              out << link
              out << "]"
              col += 2 + link_cols
              i += 1
            elsif image
              doc.add_span(at, col, col + IMAGE_WORD.length, Highlight::MARKUP_MARK)
              out << IMAGE_WORD
              out << "  "
              col += IMAGE_WORD.length + 2
              doc.add_span(at, col, col + link_cols, Highlight::MARKUP_QUOTE)
              out << link
              col += link_cols
              i = found + 1
            else
              doc.add_span(at, col, col + link_cols, Highlight::MARKUP_LINK)
              doc.add_link(at, col, col + link_cols, 0, LinkTarget.of(text.byteslice(i + 2, found - i - 2).to_s)) if reading
              out << link
              col += link_cols
              i = found + 1
            end
          elsif b == 0x5D && open
            out << "["
            out << link
            out << "]"
            col += 2 + link_cols
            open = false
            i += 1
          elsif b == 0x2A || b == 0x5F
            size = text.getbyte(i + 1).to_i == b ? 2 : 1
            if !emphasis?(text, i, size)
              target << text.byteslice(i, size).to_s
              if open
                link_cols += size
              else
                col += size
              end
            elsif !open && size == 2
              if strong_from < 0
                strong_from = col
              else
                doc.add_span(at, strong_from, col, Highlight::MARKUP_STRONG)
                strong_from = -1
              end
            elsif !open
              if italic_from < 0
                italic_from = col
              else
                doc.add_span(at, italic_from, col, Highlight::MARKUP_ITALIC)
                italic_from = -1
              end
            end
            i += size
          elsif reading && b == 0x7E && text.getbyte(i + 1).to_i == 0x7E
            if !emphasis?(text, i, 2)
              target << "~~"
              if open
                link_cols += 2
              else
                col += 2
              end
            elsif !open
              if strike_from < 0
                strike_from = col
              else
                doc.add_span(at, strike_from, col, Highlight::MARKUP_STRIKE)
                strike_from = -1
              end
            end
            i += 2
          else
            size = b < 0x80 ? 1 : Utf8.size_at(text, i, len)
            target << text.byteslice(i, size).to_s
            if open
              link_cols += 1
            else
              col += 1
            end
            i += size
          end
        end
        if open
          out << "["
          out << link
        end
        out
      end

      # Whether the marker of size bytes at i opens emphasis (no word
      # character before it, no space after it) or closes it (no space
      # before it, no word character after it), so a marker inside a word
      # (file_name) or between spaces (a * b) is kept.
      #: (String, Integer, Integer) -> bool
      def self.emphasis?(text, i, size)
        before = i > 0 ? text.getbyte(i - 1).to_i : 0x20
        after = i + size < text.bytesize ? text.getbyte(i + size).to_i : 0x20
        (!word?(before) && after != 0x20) || (before != 0x20 && !word?(after))
      end

      # Whether the byte belongs to a word: an ASCII letter or digit, or a
      # byte of a character outside ASCII.
      #: (Integer) -> bool
      def self.word?(b)
        (b >= 0x30 && b <= 0x39) || (b >= 0x41 && b <= 0x5A) || (b >= 0x61 && b <= 0x7A) || b >= 0x80
      end

      # The list bullet of the icon set: plain for "ascii", else BULLET.
      #: (String) -> String
      def self.bullet(set)
        set == "ascii" ? ASCII_BULLET : BULLET
      end

      # The quote bar of the icon set: plain for "ascii", else BAR.
      #: (String) -> String
      def self.bar(set)
        set == "ascii" ? ASCII_BAR : BAR
      end

      # The thematic-break rule of the icon set: plain for "ascii", else
      # RULE.
      #: (String) -> String
      def self.rule(set)
        set == "ascii" ? ASCII_RULE : RULE
      end

      # The prefix the continuation rows of a wrapped row start with, from
      # the prefix the row was read with: its spaces and the bars of the
      # icon set kept and every other cell (a bullet, a task mark, a number
      # and its delimiter) read as a space, so the text hangs under its
      # first word.
      #: (String, String) -> String
      def self.hang(prefix, set)
        bar = bar(set)
        mark = bar.byteslice(0, bar.bytesize - 1).to_s
        out = +""
        len = prefix.bytesize
        i = 0
        while i < len
          size = Utf8.size_at(prefix, i, len)
          glyph = prefix.byteslice(i, size).to_s
          if glyph == " " || glyph == mark
            out << glyph
          else
            out << " " * DisplayWidth.of(Utf8.code_at(prefix, i, size))
          end
          i += size
        end
        out
      end

      # The rows with the document's row added, wrapped at width cells:
      # at its last space before the width that follows text of the
      # segment, or on a character boundary when it has none, each piece
      # with the row's spans cut to it. The row's prefix (DocsText#prefix,
      # recorded when parse read the row: its spaces, bars, and bullet or
      # mark, a code block's indent) is not text, so a code indent, a
      # bullet, or a bar is never left alone on a row; outside fenced code
      # each piece after the first starts with the prefix as hang gives
      # it, while that takes less than half the width. A row with no
      # prefix, a plain row whose text looks like one included, hangs
      # under nothing. The pieces are added to out, which wrapped changes
      # and does not return.
      #: (DocsText, Integer, Integer, DocsText, String, Integer) -> void
      def self.wrapped(doc, row, width, out, set, row_limit)
        text = doc.line(row)
        syntax = doc.syntax(row)
        fenced = doc.block(row)
        len = text.bytesize
        if len == 0
          out.line_at = doc.source(row)
          out.add_row(text, syntax, fenced)
          return
        end
        given = doc.prefix(row)
        prefix = given.bytesize
        hanging = fenced == 0 ? hang(given, set) : ""
        hang_cells = DisplayWidth.text_width(hanging, 0)
        if hang_cells * 2 >= width
          hanging = ""
          hang_cells = 0
        end
        hang_chars = char_count(hanging)
        start = 0
        start_col = 0
        while start < len
          cut = cut_piece(text, start, start_col, start > 0 ? hang_cells : 0, width, prefix)
          hung = start > 0 && !hanging.empty?
          last = cut[0] >= len
          piece = text.byteslice(start, cut[0] - start).to_s
          piece = piece.rstrip unless last
          out.line_at = doc.source_at(row, start_col)
          at = out.add_row(hung ? hanging + piece : piece, syntax, fenced)
          out.mark_heading(at, doc.level(row)) if start == 0 && doc.heading?(row)
          out.copy_spans(doc, row, start_col, cut[1], at, hung ? hang_chars : 0)
          return if last || out.count >= row_limit
          start = cut[2]
          start_col = cut[3]
        end
      end
    end
  end
end
