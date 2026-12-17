require_relative "../../plugin_api"
require_relative "matcher"
require_relative "safe_text"
require_relative "wrap"

module Carat
  module Plugins
    module Finder
      # The content index of the finder's grep picker: the text of the
      # listed files, read once, a slice of files at a time as the picker's
      # task asks (start, then load_slice until loading? is false), and the
      # search over it. Each file is read whole through the host's read_file,
      # FILE_ROWS being as many lines as the request's 256 KiB can hold,
      # and only when the file is small enough for that request; a file
      # that cannot be read or holds a NUL byte is skipped, and a line is
      # cut at MAX_BYTES. Loading stops at MAX_LINES stored lines or
      # READ_BUDGET bytes read.
      #
      # The query is split at spaces into terms, and a line matches when
      # it holds every term as a substring, in any order, ASCII case
      # ignored. Lines rank by more terms found as a whole word
      # (Matcher.word_start? at the start, word_end? at the end), then
      # more hits of the terms, then a shorter file path, then listing
      # order. The rows take each file's best line, in that rank order,
      # then each file's second line, and so on, up to MAX_ROWS. A search
      # checks new lines within LINE_BUDGET, less the last search's matches
      # it kept when it narrows them, which it checks again first, so a key
      # makes at most twice LINE_BUDGET line checks; the counts mark the
      # lines it left unchecked. Line text is untrusted, so a row or a
      # preview line shown goes through SafeText.of. The preview of a row is built
      # from the stored text, with no new file read.
      class Grep
        MAX_ROWS = 200
        MAX_LINES = 400_000
        MAX_BYTES = 400
        FILE_ROWS = 262_144
        READ_BUDGET = 16_777_216
        HIT_ROOM = 255
        LINE_BUDGET = 30_000
        # The states a narrowing replaced that the search keeps, so a
        # backspace takes the last few back.
        PAST = 8
        SLICE_FILES = 32
        SLICE_BYTES = 1_048_576
        MAX_MATCHES = 8
        # The cells of the list's mark before a row's path.
        MARK_WIDTH = 2
        # The cells between two columns of a row.
        GAP = 2
        ELLIPSIS = "…"
        # The code column's cells the path column leaves it when it can.
        CODE_LEAST = 16
        # The mark of a row that is not the highlighted one, the cells of
        # MARK_WIDTH; a kept row starts with it.
        BLANK = "  "
        # A row not built yet.
        UNBUILT = ""

        # @rbs @files: Array[String]
        # @rbs @file_of: Array[Integer]
        # @rbs @starts: Array[Integer]
        # @rbs @ends: Array[Integer]
        # @rbs @numbers: Array[Integer]
        # @rbs @texts: Array[String]
        # @rbs @found: Array[Integer]
        # @rbs @scanned: Integer
        # @rbs @past_terms: Array[String]
        # @rbs @past_term_ends: Array[Integer]
        # @rbs @past_found: Array[Integer]
        # @rbs @past_found_ends: Array[Integer]
        # @rbs @past_scanned: Array[Integer]
        # @rbs @checks: Integer
        # @rbs @hits: Array[Integer]
        # @rbs @terms: Array[String]
        # @rbs @capped: bool
        # @rbs @root: String
        # @rbs @listed: Array[String]
        # @rbs @next_file: Integer
        # @rbs @read_bytes: Integer
        # @rbs @marked: Integer
        # @rbs @path_width: Integer
        # @rbs @number_width: Integer
        # @rbs @rows: Array[String]
        # @rbs @rows_width: Integer
        # @rbs @rows_path: Integer
        # @rbs @rows_digits: Integer

        #: () -> void
        def initialize
          @files = Grep.no_strings
          @file_of = Grep.no_ints
          @starts = Grep.no_ints
          @ends = Grep.no_ints
          @numbers = Grep.no_ints
          @texts = Grep.no_strings
          @found = Grep.no_ints
          @scanned = 0
          @past_terms = Grep.no_strings
          @past_term_ends = Grep.no_ints
          @past_found = Grep.no_ints
          @past_found_ends = Grep.no_ints
          @past_scanned = Grep.no_ints
          @checks = 0
          @hits = Grep.no_ints
          @terms = Grep.no_strings
          @capped = false
          @root = ""
          @listed = Grep.no_strings
          @next_file = 0
          @read_bytes = 0
          @marked = -1
          @path_width = 0
          @number_width = 1
          @rows = Grep.no_strings
          @rows_width = 0
          @rows_path = 0
          @rows_digits = 0
        end

        # Sets the files to read, paths relative to root, none read yet; the
        # states a narrowing replaced, which a backspace takes back, are of the
        # files as they were and are dropped.
        #: (String, Array[String]) -> void
        def start(root, paths)
          forget
          @root = root
          @listed = paths
          @next_file = 0
          @read_bytes = 0
        end

        # Stores the lines of a file read at the path, none of a binary file,
        # and at most MAX_LINES lines in all; load_slice adds each file it
        # reads this way. The states a narrowing replaced are dropped, since
        # a file stored changes what they would find; one the store skips
        # drops none.
        #: (String, Array[String]) -> void
        def add_file(path, lines)
          return if binary?(lines)
          forget
          index = @files.length
          @files << path
          @starts << @texts.length
          @ends << lines.length
          i = 0
          while i < lines.length
            line = lines[i]
            if line.bytesize > 0
              if @texts.length >= MAX_LINES
                @capped = true
                @ends[index] = i
                return
              end
              @file_of << index
              @numbers << i + 1
              @texts << cut(line)
            end
            i += 1
          end
        end

        # Whether files are left to read: the listing is not at its end and
        # no line did not fit in MAX_LINES stored lines, nor the files read
        # hold READ_BUDGET bytes.
        #: () -> bool
        def loading?
          !@capped && @next_file < @listed.length
        end

        # Reads the next files of the listing, at most SLICE_FILES of them
        # and until the slice holds SLICE_BYTES bytes, so the editor thread
        # reads a bounded part at a time; a listing of files of empty lines
        # stores no line, so only the bytes bound the whole.
        #: (Carat::PluginApi::Host) -> void
        def load_slice(host)
          files = 0
          bytes = 0
          while loading? && files < SLICE_FILES && bytes < SLICE_BYTES
            path = @listed[@next_file]
            @next_file += 1
            files += 1
            read = host.read_file(PluginApi::Paths.join(@root, path), FILE_ROWS)
            next unless read.ok
            add_file(path, read.lines)
            size = byte_size(read.lines)
            bytes += size
            @read_bytes += size
            @capped = true if @read_bytes >= READ_BUDGET
          end
        end

        # Lists the matches of the query in at most MAX_ROWS rows, none
        # for a query with no term (empty, or only spaces). Checks at most
        # LINE_BUDGET new lines from where the search starts: a query whose
        # every old term lies inside a new term holds only lines the last
        # search matched, so it checks those again (at most LINE_BUDGET,
        # since a search keeps no more) and continues where that search
        # stopped, with the budget the kept matches leave, so a key makes
        # at most twice LINE_BUDGET line checks; any other query starts at
        # the first stored line. A search that narrows the last keeps the
        # last one's terms, matches, and scanned count first, up to PAST of
        # them, and a query whose terms are those of a kept one, as a
        # backspace makes, takes the matches of the first LINE_BUDGET lines
        # of that state back with no line checked, which is what the search
        # from the first line would find, the states above it dropped; any
        # other query drops them all.
        #: (String) -> void
        def search(query)
          terms = split_terms(query)
          kept = kept_at(terms)
          if kept >= 0
            take_back(kept, terms)
            rank
            return
          end
          narrow = narrows?(terms)
          if narrow
            keep_last unless same_terms?(@terms, terms)
          else
            forget
          end
          @terms = terms
          found = Grep.no_ints
          i = 0
          stop = 0
          rechecked = 0
          unless terms.empty?
            budget = LINE_BUDGET
            if narrow
              last = @found
              rechecked = last.length
              k = 0
              while k < last.length
                index = Matcher.index_of(last[k])
                score = line_score(@texts[index])
                found << Matcher.key(score, @files[@file_of[index]].bytesize, index) if score >= 0
                k += 1
              end
              i = @scanned
              budget = LINE_BUDGET - found.length
            end
            stop = i + budget
            stop = @texts.length if stop > @texts.length
          end
          first = i
          while i < stop
            score = line_score(@texts[i])
            found << Matcher.key(score, @files[@file_of[i]].bytesize, i) if score >= 0
            i += 1
          end
          @checks += rechecked + i - first
          @found = found
          @scanned = i
          rank
        end

        # The lines the searches of this index checked, the kept matches
        # checked again and the lines scanned, which a test reads to say that
        # a backspace checked none.
        #: () -> Integer
        def checks
          @checks
        end

        # Whether no search has run, or the query held no term.
        #: () -> bool
        def idle?
          @terms.empty?
        end

        # The rows kept by the last search.
        #: () -> Integer
        def count
          @hits.length
        end

        # The count for the title, the one `Name N/M` form of every picker:
        # "L/N", the matching lines over the stored lines; a "+" after L
        # while the search left lines unchecked, and after N a "+" when the
        # store cap cut the tree or a "…" while files are still being read.
        #: () -> String
        def counts
          more = !@terms.empty? && @scanned < @texts.length ? "+" : ""
          stored = @capped ? "#{@texts.length}+" : @texts.length.to_s
          stored = "#{@texts.length}…" if loading?
          "#{@found.length}#{more}/#{stored}"
        end

        # The row as shown after mark, the list's own prefix, in the columns
        # of a list width cells wide: the path, the line number, and the
        # line's text, safe for the terminal, two cells between the
        # columns. The path column is path_room(width) cells, the path
        # padded or cut from the left; the number is right-aligned in the
        # widest number's cells and the text has its leading blanks
        # stripped, and ends in the cut mark when it does not fit the
        # row's last cell. Every key builds a screen of rows of mostly the
        # same lines, so a row is built once for its columns and kept with
        # the blank mark: the next key gets the same string, and the
        # highlighted row, the one other mark, is built from it.
        #: (Integer, String, Integer) -> String
        def row_text(row, mark, width)
          keep_rows(width)
          i = @hits[row]
          kept = @rows[i]
          if kept.length == 0
            kept = build_row(i, width)
            @rows[i] = kept
          end
          return kept if mark == BLANK
          mark + kept[MARK_WIDTH, kept.length]
        end

        # Drops the kept rows when the list's width, or the path or number
        # column, is not the one they were built for, and makes room for a
        # row of every stored line.
        #: (Integer) -> void
        def keep_rows(width)
          room = path_room(width)
          if width != @rows_width || room != @rows_path || @number_width != @rows_digits
            @rows = Grep.no_strings
            @rows_width = width
            @rows_path = room
            @rows_digits = @number_width
          end
          while @rows.length < @texts.length
            @rows << UNBUILT
          end
        end

        # The row of the stored line i with the blank mark, in the columns
        # of a list width cells wide. It is built in place into one string:
        # the path, the number's digits, and the text are appended whole and
        # what a cut hides, the leading blanks of the text included, is taken
        # out of it, so the cut of a path or of a line, which the narrow
        # list makes of most rows, and the number allocate no string of
        # their own.
        #: (Integer, Integer) -> String
        def build_row(i, width)
          file = SafeText.of(@files[@file_of[i]])
          room = path_room(width)
          cut_path = file.length > room
          lost = cut_path ? file.length - room + 1 : 0
          text = SafeText.of(@texts[i])
          lead = Grep.blanks(text)
          room = code_room(width)
          cut = text.length - lead > room
          shown = text.length - lead
          shown = Grep.kept(text, lead, room) if cut
          hidden = text.length - lead - shown
          out = +""
          out << BLANK
          if cut_path
            out << ELLIPSIS
            out << file
            out[BLANK.length + ELLIPSIS.length, lost] = ""
          else
            out << file
          end
          blanks = path_room(width) - file.length + lost - (cut_path ? 1 : 0) + GAP + @number_width - Grep.digits(@numbers[i])
          while blanks > 0
            out << " "
            blanks -= 1
          end
          Grep.append_digits(out, @numbers[i])
          out << "  "
          start = out.length
          out << text
          out[start + lead + shown, hidden] = "" if hidden > 0
          out[start, lead] = "" if lead > 0
          out << ELLIPSIS if cut
          out
        end

        # The cells of the path column in a list width cells wide: the
        # widest path of the rows, at most a third of the list's text, and
        # less when the code would get fewer than CODE_LEAST cells, the
        # path giving way first, never under its cut mark and one cell.
        #: (Integer) -> Integer
        def path_room(width)
          room = (width - MARK_WIDTH) / 3
          left = width - MARK_WIDTH - GAP - @number_width - GAP - CODE_LEAST
          room = left if left < room
          room = 2 if room < 2
          @path_width < room ? @path_width : room
        end

        # The cells of the code column in a list width cells wide: what the
        # mark, the path, the number, and the two gaps leave, one at least.
        #: (Integer) -> Integer
        def code_room(width)
          room = width - MARK_WIDTH - path_room(width) - GAP - @number_width - GAP
          room < 1 ? 1 : room
        end

        # The column, counted from the first character after the list's
        # mark, of the cut mark the row ends in, -1 for a row whose text
        # fits.
        #: (Integer, Integer) -> Integer
        def cut_column(row, width)
          text = SafeText.of(@texts[@hits[row]])
          room = code_room(width)
          lead = Grep.blanks(text)
          return -1 if text.length - lead <= room
          width - MARK_WIDTH - code_room(width) + Grep.kept(text, lead, room)
        end

        # The characters of the row's path column that are dim: the path's
        # folder, up to and including its last "/", and the cut mark of a
        # path cut from the left; 0 for a folder of a path shown changed
        # (a control byte or invalid UTF-8) in a path that is not cut.
        #: (Integer, Integer) -> Integer
        def folder_chars(row, width)
          raw = path_at(row)
          file = SafeText.of(raw)
          folder = 0
          folder = Matcher.char_column(file, Matcher.name_start(file)) if SafeText.plain?(raw)
          room = path_room(width)
          return folder if file.length <= room
          lost = file.length - (room - 1)
          1 + (folder > lost ? folder - lost : 0)
        end

        # Appends to out the places of the row's text where the query's terms
        # lie, as pairs of a column and a length in characters counted from
        # the first character after the list's mark, at most MAX_MATCHES
        # pairs; none for a row shown changed (SafeText).
        #: (Integer, Array[Integer], Integer) -> void
        def match_columns(row, out, width)
          i = @hits[row]
          file = @files[@file_of[i]]
          text = @texts[i]
          return unless SafeText.plain?(file) && SafeText.plain?(text)
          lead = Grep.blanks(text)
          prefix = path_room(width) + GAP + @number_width + GAP
          shown = text.length - lead
          room = code_room(width)
          visible = shown > room ? Grep.kept(text, lead, room) : shown
          t = 0
          while t < @terms.length
            term = @terms[t]
            j = Matcher.find(term, text, 0)
            while j >= 0 && out.length < 2 * MAX_MATCHES
              column = Matcher.char_column(text, j) - lead
              length = Matcher.char_column(term, term.bytesize)
              length = visible - column if column + length > visible
              if length > 0
                out << prefix + column
                out << length
              end
              j = Matcher.find(term, text, j + term.bytesize)
            end
            t += 1
          end
        end

        # The index of the stored line the row shows.
        #: (Integer) -> Integer
        def line_at(row)
          @hits[row]
        end

        # The row showing the stored line, -1 when none does.
        #: (Integer) -> Integer
        def row_of(line)
          row = 0
          while row < @hits.length
            return row if @hits[row] == line
            row += 1
          end
          -1
        end

        #: (Integer) -> String
        def path_at(row)
          @files[@file_of[@hits[row]]]
        end

        # The row's path as shown, safe for the terminal.
        #: (Integer) -> String
        def shown_path(row)
          SafeText.of(path_at(row))
        end

        # The preview of the row's file from the stored text: lines enough
        # to fill height rows of the wrapping preview float (Wrap: a line
        # wider than room text cells takes more than one row), the row's
        # line in the middle, its first row on row height / 2 where the
        # lines before it fill exactly that many rows, else on the nearest
        # row above, the window moved to start at line 1 near the top and to
        # end at the file's last line near the end (the last before the
        # store cap when it cut the file), and shorter when the file is. A
        # line the store skipped for being empty shows as an empty line,
        # the empty lines at the file's end too; the row's line starts with
        # mark and every other line with other (marked_row tells its index).
        # Each line is safe and shows at most MAX_BYTES bytes, as stored,
        # less the indent the lines share: the smallest number of leading
        # spaces of a line that is not blank, hidden after mark or other, so
        # the least indented line starts on the preview's text column and
        # every other keeps its indent past it; no file is read. The indent
        # is taken over the window of height lines at the row's line less
        # half of it, and again over the window the rows fit when that
        # starts on another line; a room under 1 counts every line as one
        # row.
        #: (Integer, Integer, String, String, Integer) -> Array[String]
        def preview(row, height, mark, other, room)
          at = @hits[row]
          @marked = -1
          file = @file_of[at]
          first = @starts[file]
          stop = file + 1 < @starts.length ? @starts[file + 1] : @texts.length
          wanted = @numbers[at]
          last = @ends[file]
          top = wanted - height / 2
          top = last - height + 1 if top > last - height + 1
          top = 1 if top < 1
          indent = shared_indent(index_from(at, first, top), top, top + height, last, stop)
          fitted = window_top(at, first, stop, height, last, indent, room)
          if fitted != top
            top = fitted
            indent = shared_indent(index_from(at, first, top), top, top + height, last, stop)
          end
          j = index_from(at, first, top)
          out = Grep.no_strings
          used = 0
          n = top
          while n <= last && used < height
            if j < stop && @numbers[j] == n
              @marked = out.length if n == wanted
              text = SafeText.of(@texts[j])
              used += Wrap.rows(text, indent < text.length ? indent : text.length, room)
              out << dedented(n == wanted ? mark : other, text, indent)
              j += 1
            else
              used += 1
              out << ""
            end
            n += 1
          end
          out
        end

        # The index of the first stored line of the file, which starts at
        # index first, numbered top or more, found from the row's index at.
        #: (Integer, Integer, Integer) -> Integer
        def index_from(at, first, top)
          j = at
          j -= 1 while j > first && @numbers[j - 1] >= top
          j
        end

        # The first line of the preview window of height rows around the
        # row's line (index at, last line of the file last): the lines
        # before it as many as take at most half of height rows, then, when
        # the lines from it to the file's end leave rows free, more lines
        # above while they fit, so the window ends on the last line.
        #: (Integer, Integer, Integer, Integer, Integer, Integer, Integer) -> Integer
        def window_top(at, first, stop, height, last, indent, room)
          wanted = @numbers[at]
          half = height / 2
          before = 0
          top = wanted
          while top > 1
            used = line_rows(at, first, stop, top - 1, indent, room)
            break if before + used > half
            before += used
            top -= 1
          end
          total = before + line_rows(at, first, stop, wanted, indent, room)
          n = wanted + 1
          while n <= last && total < height
            total += line_rows(at, first, stop, n, indent, room)
            n += 1
          end
          return top if n <= last || total >= height
          while top > 1
            used = line_rows(at, first, stop, top - 1, indent, room)
            break if total + used > height
            total += used
            top -= 1
          end
          top
        end

        # The rows the line numbered n of the row's file takes in the
        # preview, less the indent it hides: 1 for a line the store skipped.
        #: (Integer, Integer, Integer, Integer, Integer, Integer) -> Integer
        def line_rows(at, first, stop, n, indent, room)
          k = at
          if @numbers[at] > n
            k -= 1 while k >= first && @numbers[k] > n
          else
            k += 1 while k < stop && @numbers[k] < n
          end
          return 1 if k < first || k >= stop || @numbers[k] != n
          text = SafeText.of(@texts[k])
          Wrap.rows(text, indent < text.length ? indent : text.length, room)
        end

        # The smallest number of leading spaces over the lines that are not
        # blank among the stored lines from the index j on that a preview
        # shows: those numbered from top up to, not including, bound and no
        # later than last, stop the end of the file's lines; 0 when none is
        # not blank. A line the store skipped is empty and does not count.
        #: (Integer, Integer, Integer, Integer, Integer) -> Integer
        def shared_indent(j, top, bound, last, stop)
          indent = -1
          n = top
          while n < bound && n <= last && j < stop
            if @numbers[j] == n
              text = SafeText.of(@texts[j])
              lead = Grep.blanks(text)
              indent = lead if lead < text.length && (indent < 0 || lead < indent)
              j += 1
            end
            n += 1
          end
          indent < 0 ? 0 : indent
        end

        # The line of a preview: lead, then the text without its first
        # indent spaces, a blank text cut to the spaces it has. The line is
        # built whole and the hidden spaces taken out of it in place, so a
        # preview line is one string, hidden indent or none.
        #: (String, String, Integer) -> String
        def dedented(lead, text, indent)
          line = lead + text
          cut = indent < text.length ? indent : text.length
          line[lead.length, cut] = "" if cut > 0
          line
        end

        # The index, among the lines of the last preview, of the row's line
        # that it marked.
        #: () -> Integer
        def marked_row
          @marked
        end

        # The 1-based line number of the row in its file.
        #: (Integer) -> Integer
        def number_at(row)
          @numbers[@hits[row]]
        end

        # The 0-based column, in characters, of the first byte of the
        # first hit of the query's first term in the row, ASCII case
        # ignored.
        #: (Integer) -> Integer
        def column_at(row)
          return 0 if @terms.empty?
          text = @texts[@hits[row]]
          j = Matcher.find(@terms[0], text, 0)
          return 0 if j < 0
          text.byteslice(0, j).to_s.length
        end

        # An empty list the compiler types as strings.
        #: () -> Array[String]
        def self.no_strings
          out = [""]
          out.clear
          out
        end

        # The decimal digits of a line number, without the String to_s makes.
        #: (Integer) -> Integer
        def self.digits(n)
          count = 1
          while n >= 10
            n /= 10
            count += 1
          end
          count
        end

        # Appends the decimal digits of n, at least 0, to out in place: its
        # digits as zeros, each then set to its value, with no String of
        # n.to_s. setbyte counts bytes, as bytesize does, since out may hold
        # the multi-byte cut mark of a path.
        #: (String, Integer) -> void
        def self.append_digits(out, n)
          start = out.bytesize
          count = Grep.digits(n)
          at = 0
          while at < count
            out << "0"
            at += 1
          end
          at = count - 1
          while at >= 0
            out.setbyte(start + at, 48 + n % 10)
            n /= 10
            at -= 1
          end
        end

        # The spaces a text starts with.
        #: (String) -> Integer
        def self.blanks(text)
          n = 0
          while text.getbyte(n).to_i == 0x20
            n += 1
          end
          n
        end

        # The characters of a line that is cut to room cells, after lead
        # characters of leading blanks, that stay before the cut mark: one
        # cell less than the room, the blanks the cut leaves at their end
        # dropped, so the mark follows the last kept character.
        #: (String, Integer, Integer) -> Integer
        def self.kept(text, lead, room)
          n = room - 1
          n -= 1 while n > 0 && text[lead + n - 1] == " "
          n
        end

        # An empty list the compiler types as integers.
        #: () -> Array[Integer]
        def self.no_ints
          out = [0]
          out.clear
          out
        end

        private

        # Whether two lists of terms are the same terms in the same order.
        #: (Array[String], Array[String]) -> bool
        def same_terms?(a, b)
          return false if a.length != b.length
          t = 0
          while t < a.length
            return false if a[t] != b[t]
            t += 1
          end
          true
        end

        # The index of the kept state whose terms are these, the latest
        # first; -1 when none, and for no terms.
        #: (Array[String]) -> Integer
        def kept_at(terms)
          return -1 if terms.empty?
          k = @past_scanned.length - 1
          while k >= 0
            return k if kept_terms?(k, terms)
            k -= 1
          end
          -1
        end

        # Whether the kept state k holds these terms. The kept states are
        # flat: the terms of every state one after the other, @past_term_ends
        # holding where each state's end, and the matches the same way, so
        # no list of lists is kept (Spinel pins none of integers).
        #: (Integer, Array[String]) -> bool
        def kept_terms?(k, terms)
          first = k == 0 ? 0 : @past_term_ends[k - 1]
          return false if @past_term_ends[k] - first != terms.length
          t = 0
          while t < terms.length
            return false if @past_terms[first + t] != terms[t]
            t += 1
          end
          true
        end

        # Keeps the last search's terms, matches, and scanned count before a
        # narrowing replaces them, the oldest dropped at PAST.
        #: () -> void
        def keep_last
          drop_oldest if @past_scanned.length >= PAST
          @past_terms.concat(@terms)
          @past_term_ends << @past_terms.length
          @past_found.concat(@found)
          @past_found_ends << @past_found.length
          @past_scanned << @scanned
        end

        # Drops the oldest kept state, the others' ends moved down.
        #: () -> void
        def drop_oldest
          terms_off = @past_term_ends[0]
          found_off = @past_found_ends[0]
          @past_terms = @past_terms[terms_off, @past_terms.length - terms_off].to_a
          @past_found = @past_found[found_off, @past_found.length - found_off].to_a
          ends = Grep.no_ints
          found_ends = Grep.no_ints
          scanned = Grep.no_ints
          k = 1
          while k < @past_scanned.length
            ends << @past_term_ends[k] - terms_off
            found_ends << @past_found_ends[k] - found_off
            scanned << @past_scanned[k]
            k += 1
          end
          @past_term_ends = ends
          @past_found_ends = found_ends
          @past_scanned = scanned
        end

        # Makes the kept state k the last search's, its terms those given,
        # which equal its own, and drops it with every state above it. A
        # search that narrowed went on past the first LINE_BUDGET lines, and
        # a search from nothing for the same terms stops there, so the
        # matches taken back are those of the first lines a search from
        # nothing checks, their order and their number what it finds (the
        # matches of a state are in line order, all of the lines it
        # scanned), and the scanned count cut to them. The matches are
        # copied into one array and the kept lists cut in place, so a
        # backspace makes the one array a search from nothing would.
        #: (Integer, Array[String]) -> void
        def take_back(k, terms)
          terms_from = k == 0 ? 0 : @past_term_ends[k - 1]
          found_from = k == 0 ? 0 : @past_found_ends[k - 1]
          stop = @past_found_ends[k]
          scanned = @past_scanned[k]
          limit = LINE_BUDGET < @texts.length ? LINE_BUDGET : @texts.length
          if scanned > limit
            stop = found_from
            stop += 1 while stop < @past_found_ends[k] && Matcher.index_of(@past_found[stop]) < limit
            scanned = limit
          end
          @terms = terms
          @found = @past_found[found_from, stop - found_from].to_a
          @scanned = scanned
          @past_terms.pop while @past_terms.length > terms_from
          @past_found.pop while @past_found.length > found_from
          @past_term_ends.pop while @past_term_ends.length > k
          @past_found_ends.pop while @past_found_ends.length > k
          @past_scanned.pop while @past_scanned.length > k
        end

        # Drops every kept state.
        #: () -> void
        def forget
          @past_terms.clear
          @past_term_ends.clear
          @past_found.clear
          @past_found_ends.clear
          @past_scanned.clear
        end

        # Takes the widest shown path and the widest line number of the
        # rows, once for each search.
        #: () -> void
        def measure
          widest = 0
          digits = 1
          r = 0
          while r < @hits.length
            n = SafeText.of(@files[@file_of[@hits[r]]]).length
            widest = n if n > widest
            d = Grep.digits(@numbers[@hits[r]])
            digits = d if d > digits
            r += 1
          end
          @path_width = widest
          @number_width = digits
        end

        # The query's terms: its runs of bytes between spaces.
        #: (String) -> Array[String]
        def split_terms(query)
          out = Grep.no_strings
          start = 0
          i = 0
          while i <= query.bytesize
            if i == query.bytesize || query.getbyte(i).to_i == 0x20
              out << query.byteslice(start, i - start).to_s if i > start
              start = i + 1
            end
            i += 1
          end
          out
        end

        # The score of the line for the terms, -1 when one is missing: 256
        # for each term with a whole-word hit, plus the hits of all the
        # terms, at most HIT_ROOM. Allocates nothing.
        #: (String) -> Integer
        def line_score(text)
          words = 0
          hits = 0
          t = 0
          while t < @terms.length
            term = @terms[t]
            j = Matcher.find(term, text, 0)
            return -1 if j < 0
            whole = false
            while j >= 0
              hits += 1
              whole = true if !whole && Matcher.word_start?(text, j) && Matcher.word_end?(text, j + term.bytesize)
              j = Matcher.find(term, text, j + term.bytesize)
            end
            words += 1 if whole
            t += 1
          end
          words * (HIT_ROOM + 1) + (hits > HIT_ROOM ? HIT_ROOM : hits)
        end

        # Whether a search for terms can only match lines the last search
        # matched: the last had a term and each of its terms lies inside
        # one of terms, ASCII case ignored.
        #: (Array[String]) -> bool
        def narrows?(terms)
          return false if @terms.empty? || terms.empty?
          t = 0
          while t < @terms.length
            return false unless inside?(@terms[t], terms)
            t += 1
          end
          true
        end

        # Whether the term lies inside one of terms, ASCII case ignored.
        #: (String, Array[String]) -> bool
        def inside?(term, terms)
          u = 0
          while u < terms.length
            return true if Matcher.find(term, terms[u], 0) >= 0
            u += 1
          end
          false
        end

        # Fills the rows from the matches round by round: round t takes
        # the t-th best line of every file holding that many, best key
        # first, until MAX_ROWS rows. The matches are in index order, so
        # each file's are contiguous; a file keeps its MAX_ROWS best,
        # since a line ranked past that in its file is never shown.
        #: () -> void
        def rank
          hits = Grep.no_ints
          @hits = hits
          found = @found
          sorted = Grep.no_ints
          ends = Grep.no_ints
          run = Grep.no_ints
          j = 0
          while j < found.length
            file = @file_of[Matcher.index_of(found[j])]
            run.clear
            while j < found.length && @file_of[Matcher.index_of(found[j])] == file
              run << found[j]
              j += 1
            end
            run.sort!
            k = run.length > MAX_ROWS ? run.length - MAX_ROWS : 0
            while k < run.length
              sorted << run[k]
              k += 1
            end
            ends << sorted.length
          end
          active = Grep.no_ints
          r = 0
          while r < ends.length
            active << r
            r += 1
          end
          round = Grep.no_ints
          tier = 0
          while hits.length < MAX_ROWS && !active.empty?
            round.clear
            left = Grep.no_ints
            a = 0
            while a < active.length
              r = active[a]
              first = r == 0 ? 0 : ends[r - 1]
              at = ends[r] - 1 - tier
              round << sorted[at]
              left << r if at > first
              a += 1
            end
            round.sort!
            k = round.length - 1
            while k >= 0 && hits.length < MAX_ROWS
              hits << Matcher.index_of(round[k])
              k -= 1
            end
            active = left
            tier += 1
          end
          measure
        end

        # The line's first MAX_BYTES bytes, ended before a character the
        # cut would split.
        #: (String) -> String
        def cut(line)
          return line if line.bytesize <= MAX_BYTES
          lead = MAX_BYTES
          back = 0
          while back < 3 && lead > 0 && (line.getbyte(lead).to_i & 0xC0) == 0x80
            lead -= 1
            back += 1
          end
          stop = MAX_BYTES
          stop = lead if lead < MAX_BYTES && lead + SafeText.utf8_size(line.getbyte(lead).to_i) > MAX_BYTES
          line.byteslice(0, stop).to_s
        end

        # The bytes of the lines and the line breaks between them.
        #: (Array[String]) -> Integer
        def byte_size(lines)
          total = lines.length
          i = 0
          while i < lines.length
            total += lines[i].bytesize
            i += 1
          end
          total
        end

        #: (Array[String]) -> bool
        def binary?(lines)
          i = 0
          while i < lines.length
            return true if lines[i].include?("\0")
            i += 1
          end
          false
        end
      end
    end
  end
end
