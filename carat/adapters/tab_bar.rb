require_relative "../domain/editor_state"
require_relative "../domain/buffer_list"
require_relative "../domain/frame"
require_relative "../domain/highlight"
require_relative "../domain/display_width"
require_relative "../domain/icons"
require_relative "../domain/messages"
require_relative "../domain/container_listener"

module Carat
  module Adapters
    # Paints the top row of buffer tabs: one tab per listed file buffer in
    # list order, a space, the last segment of its path or [No Name],
    # a space, the modified icon or a space (one cell either way), and a
    # space, so the label starts on column 1 and the mark of a 10-cell
    # name sits on column 12 with column 13 free, and two tabs stand two
    # blank cells apart, with no file icon, the tab of the current window's buffer (the
    # file window's while a sidebar has focus, the file a reading view
    # shows while one is current) selected in TabLineSel,
    # bold on the editor's background, so the bold and the background
    # carry the selection and no glyph or accent fill separates two
    # tabs; scratch and unlisted buffers get none, but a scratch buffer
    # marked tabbed (a container's logs) gets one named by its title, with no
    # icon. While another listed
    # file has the same last segment, the folder holding the file and its
    # slash stand dim before the name ("a/x.rb" beside "b/x.rb").
    # The row starts at the editor's first column, after a left sidebar,
    # whose width above it holds the project and branch (paint_head).
    # From two tab pages their numbers stand at the right end, " 1  2 ",
    # the current one bold in TabLineName and the others in TabLine, and
    # the tabs use the columns before them. Under 16 colors and NO_COLOR
    # (bare=) the row has no fill: the selected tab and page number stay
    # bold and every other name is in Normal. Tabs that do not fit are
    # counted, " <N " before the run shown and " N> " after it; the run
    # starts as early as keeping the current tab in it allows. Names are written from the byte after the path's last slash
    # and every width is counted, so a row costs no object per frame.
    class TabBar
      MARK_CELLS = 1
      # The cells of a tab besides its name and mark: the leading space,
      # the one after the name, and the one after the mark.
      FRAME_CELLS = 3
      HEAD_DOT = "·"
      HEAD_ASCII_DOT = "-"
      # The keys of a log tab's head row, each hint a key and its label: the
      # filter's while a filter is on, else the page's.
      LOG_KEYS = ["&", "/", "]e", "⏎", "?"]
      LOG_LABELS = ["filter", "search", "error", "open", "keys"]
      LOG_FILTER_KEYS = ["Esc", "n N", "⏎", "?"]
      LOG_FILTER_LABELS = ["clear", "match", "open", "keys"]
      LOG_FILTER_MARK = "&"
      # The dim mark after the state of a log tab's head row while a restart runs.
      HEAD_WORKING = "…"

      attr_reader :buffers #: Domain::BufferList
      attr_reader :bare #: bool

      # @rbs @bare: bool

      #: (buffers: Domain::BufferList) -> void
      def initialize(buffers:)
        @buffers = buffers
        @bare = false
      end

      # Draws the row with no fill and Normal for every name but the
      # selected ones, as 16 colors and NO_COLOR ask.
      #: (bool) -> void
      def bare=(value)
        @bare = value
      end

      # Whether the row shows under showtabline with tab_count tab pages,
      # as BufferList#tab_row? says.
      #: (Integer, Integer) -> bool
      def showing?(tab_count, showtabline)
        @buffers.tab_row?(tab_count, showtabline)
      end

      # Paints row 0 of a frame cols wide from column start, the editor's
      # first column, leaving the cells before it to the caller.
      #: (Domain::Frame, Domain::EditorState, Integer, Integer) -> void
      def paint(frame, state, start, cols)
        start = cols if start > cols
        start = 0 if start < 0
        frame.blank(0, start, cols)
        frame.fill(0, start, cols, Domain::Highlight::TAB_LINE_FILL) unless @bare
        quiet = quiet_group
        right = paint_pages(frame, state, start, cols)
        room_width = right - start
        set = state.options.icons
        current = selected_buffer(state)
        list = @buffers
        count = list.count
        last = count - 1
        while last >= 0 && list.buffer_at(last).tabless?
          last -= 1
        end
        return if last < 0
        first = 0
        while list.buffer_at(first).tabless?
          first += 1
        end
        if span_width(first, last) > room_width
          files = list.file_count
          # Room for both counts, " <N " and " N> ", at the widest N
          # put_digits_within may write.
          room = room_width - 2 * (Domain::Frame.digits(files) + 3)
          anchor = list.index_of(current)
          anchor = first if anchor < 0 || current.tabless?
          while first < anchor && span_width(first, anchor) > room
            first = next_file(first)
          end
          last = anchor
          following = next_file(last)
          while following < count && span_width(first, following) <= room
            last = following
            following = next_file(last)
          end
        end
        x = start
        hidden = files_between(0, first)
        if hidden > 0
          x = frame.put_within(0, x, " <", quiet, right)
          x = frame.put_digits_within(0, x, hidden, quiet, right)
          x = frame.put_within(0, x, " ", quiet, right)
        end
        i = first
        while i <= last
          buffer = list.buffer_at(i)
          x = paint_tab(frame, x, right, buffer, buffer.equal?(current), set) unless buffer.tabless?
          i += 1
        end
        hidden = files_between(last + 1, count)
        return if hidden <= 0
        x = frame.put_within(0, x, " ", quiet, right)
        x = frame.put_digits_within(0, x, hidden, quiet, right)
        frame.put_within(0, x, "> ", quiet, right)
      end

      # Paints a sidebar's head on a row over the cells [from, to): a
      # space, the project (the last segment of the base directory,
      # bright, SidebarProject), a dot (faint, SidebarDot), and the branch
      # (dim, SidebarBranch) when there is one, in the sidebar's layer. set
      # is the icon set: ascii draws a hyphen for the dot.
      #: (Domain::Frame, Integer, Integer, Integer, String, String) -> void
      def paint_head(frame, row, from, to, branch, set)
        frame.blank(row, from, to)
        path = @buffers.base
        slash = path.byterindex("/")
        name = slash.nil? ? 0 : slash + 1
        name = 0 if name >= path.bytesize
        x = frame.put_from(row, from + 1, path, name, Domain::Highlight::SIDEBAR_PROJECT, to)
        unless branch.empty?
          if !path.empty?
            x = frame.put_within(row, x, " ", Domain::Highlight::NORMAL, to)
            x = frame.put_within(row, x, set == "ascii" ? HEAD_ASCII_DOT : HEAD_DOT, Domain::Highlight::SIDEBAR_DOT, to)
            x = frame.put_within(row, x, " ", Domain::Highlight::NORMAL, to)
          end
          frame.put_within(row, x, branch, Domain::Highlight::SIDEBAR_BRANCH, to)
        end
        frame.lift(row, from, to, Domain::Highlight::SIDEBAR_LAYER)
      end

      # Paints the header of a slot with views over the cells [from, to):
      # each title between spaces, the shown one bright (SidebarProject)
      # and the others dim (SidebarBranch), with no fill, on the sidebar's
      # layer when lifted (a sidebar, not the panel). The titles are the
      # strings the slot holds, so nothing is allocated. flush starts the
      # first title at from itself, with no space before it, so a panel's
      # title stands on the column of its rows.
      #: (Domain::Frame, Integer, Integer, Integer, Array[String], String, bool, bool) -> void
      def paint_views(frame, row, from, to, views, shown, lifted, flush)
        frame.blank(row, from, to)
        c = from
        k = 0
        while k < views.length && c < to
          hl = views[k] == shown ? Domain::Highlight::SIDEBAR_PROJECT : Domain::Highlight::SIDEBAR_BRANCH
          c = frame.put_within(row, c, " ", hl, to) unless flush && k == 0
          c = frame.put_within(row, c, views[k], hl, to)
          c = frame.put_within(row, c, " ", hl, to)
          k += 1
        end
        frame.lift(row, from, to, Domain::Highlight::SIDEBAR_LAYER) if lifted
      end

      # Paints the header of a list panel over the cells [from, to): the
      # title bright at from + 1, the count dim two cells after it, and the
      # hints of its head right-aligned to the last text cell, to - 2, a key
      # in the text colour and its label dim, one cell between them and two
      # between hints. Whole hints drop from the right, the last one kept,
      # when they do not fit after the count, and none when even the last
      # does not. On the sidebar's layer when lifted. Nothing is allocated:
      # the texts are the head's own strings.
      #: (Domain::Frame, Integer, Integer, Integer, String, Domain::ContainerListener::PanelHead, bool) -> void
      def paint_panel_head(frame, row, from, to, title, head, lifted)
        frame.blank(row, from, to)
        x = frame.put_within(row, from + 1, title, Domain::Highlight::SIDEBAR_PROJECT, to)
        x = frame.put_within(row, x + 2, head.tally, Domain::Highlight::SIDEBAR_BRANCH, to) unless head.tally.empty?
        last = head.hint_keys.length - 1
        kept = last
        while kept >= 0
          total = head.hint_cells[last].to_i
          i = 0
          while i < kept
            total += head.hint_cells[i].to_i + 2
            i += 1
          end
          if to - 1 - total >= x + 2
            c = to - 1 - total
            i = 0
            while i <= kept
              n = i == kept ? last : i
              c = paint_panel_hint(frame, row, c, to, head.hint_keys[n].to_s, head.hint_labels[n].to_s)
              c += 2
              i += 1
            end
            break
          end
          kept -= 1
        end
        frame.lift(row, from, to, Domain::Highlight::SIDEBAR_LAYER) if lifted
      end

      # Paints the head row of a log tab over the cells [from, to): the
      # name (title) bold at from + 1, two cells, the container's state in
      # its tone (a dim … right after it while a restart runs), two cells, the filter readout when a filter is on (`&`
      # dim, a cell, the text, two cells, the sources shown over the sources
      # kept dim), two cells, the follow state dim (a paused view then the
      # faint `·` and the count of new lines dim), and the keys
      # right-aligned to the last text cell (paint_log_keys). On the
      # sidebar's layer, and nothing is allocated: the texts are the head's
      # own strings.
      #: (Domain::Frame, Integer, Integer, Integer, String, Domain::ContainerListener::LogHead) -> void
      def paint_log_head(frame, row, from, to, title, head)
        frame.blank(row, from, to)
        x = frame.put_within(row, from + 1, title, Domain::Highlight::MARKUP_STRONG, to)
        x = frame.put_within(row, x + 2, head.state, state_group(head.state), to)
        x = frame.put_within(row, x, HEAD_WORKING, Domain::Highlight::SIDEBAR_BRANCH, to) if head.working
        if head.filtering?
          x = frame.put_within(row, x + 2, LOG_FILTER_MARK, Domain::Highlight::SIDEBAR_BRANCH, to)
          x = frame.put_within(row, x + 1, head.filter, Domain::Highlight::SIDEBAR_PROJECT, to)
          x = frame.put_within(row, x + 2, head.counts, Domain::Highlight::SIDEBAR_BRANCH, to)
        end
        x = frame.put_within(row, x + 2, head.follow, Domain::Highlight::SIDEBAR_BRANCH, to)
        if head.counting?
          x = frame.put_within(row, x + 1, HEAD_DOT, Domain::Highlight::SIDEBAR_DOT, to)
          x = frame.put_within(row, x + 1, head.news, Domain::Highlight::SIDEBAR_BRANCH, to)
        end
        if head.filtering?
          paint_log_keys(frame, row, x + 2, to, LOG_FILTER_KEYS, LOG_FILTER_LABELS)
        else
          paint_log_keys(frame, row, x + 2, to, LOG_KEYS, LOG_LABELS)
        end
        frame.lift(row, from, to, Domain::Highlight::SIDEBAR_LAYER)
      end

      private

      # One hint of a panel head at the column: the key in the text colour,
      # a cell, and its label dim; returns the column after it.
      #: (Domain::Frame, Integer, Integer, Integer, String, String) -> Integer
      def paint_panel_hint(frame, row, col, to, key, label)
        c = frame.put_within(row, col, key, Domain::Highlight::SIDEBAR_PROJECT, to)
        return c if label.empty?
        frame.put_within(row, c + 1, label, Domain::Highlight::SIDEBAR_BRANCH, to)
      end

      # The hints of a log head row right-aligned to the last text cell, to - 2,
      # a key in the text colour and its label dim, one cell between them and
      # two between hints; hints that do not fit before col, the first cell
      # free, drop from the left, the last, the keys' help, kept, and none
      # when it does not fit either. Nothing is allocated.
      #: (Domain::Frame, Integer, Integer, Integer, Array[String], Array[String]) -> void
      def paint_log_keys(frame, row, col, to, keys, labels)
        first = 0
        while first < keys.length
          width = 0
          i = first
          while i < keys.length
            width += keys[i].to_s.length + 1 + labels[i].to_s.length
            width += 2 if i > first
            i += 1
          end
          if to - 1 - width >= col
            c = to - 1 - width
            i = first
            while i < keys.length
              c = frame.put_within(row, c, keys[i].to_s, Domain::Highlight::SIDEBAR_PROJECT, to)
              c = frame.put_within(row, c + 1, labels[i].to_s, Domain::Highlight::SIDEBAR_BRANCH, to)
              c += 2
              i += 1
            end
            return
          end
          first += 1
        end
      end

      # The group of a container's state in a head row: restarting in the
      # warning yellow, exited faint, every other state dim.
      #: (String) -> Integer
      def state_group(state)
        return Domain::Highlight::MESSAGE_WARNING if state == "restarting"
        return Domain::Highlight::SIDEBAR_DOT if state == "exited"
        Domain::Highlight::SIDEBAR_BRANCH
      end

      # The tab-page numbers at the right end from two tab pages, not
      # before column from; returns the column where they start, cols
      # without them.
      #: (Domain::Frame, Domain::EditorState, Integer, Integer) -> Integer
      def paint_pages(frame, state, from, cols)
        tabs = state.tabs
        pages = tabs.tab_count
        return cols if pages < 2
        width = 0
        t = 0
        while t < pages
          width += Domain::Frame.digits(t + 1) + 2
          t += 1
        end
        start = cols - width
        start = from if start < from
        x = start
        t = 0
        while t < pages
          hl = t == tabs.tab_index ? current_page_group : quiet_group
          x = frame.put_within(0, x, " ", hl, cols)
          x = frame.put_digits_within(0, x, t + 1, hl, cols)
          x = frame.put_within(0, x, " ", hl, cols)
          t += 1
        end
        start
      end

      #: (Domain::Frame, Integer, Integer, Domain::Buffer, bool, String) -> Integer
      def paint_tab(frame, x, limit, buffer, selected, set)
        hl = selected ? Domain::Highlight::TAB_LINE_SELECTED : quiet_group
        x = frame.put_within(0, x, " ", hl, limit)
        path = buffer.path
        if buffer.tabbed
          x = frame.put_within(0, x, buffer.title, hl, limit)
        elsif path.nil?
          x = frame.put_within(0, x, Domain::Messages::NO_NAME, hl, limit)
        elsif shares_name?(buffer)
          x = paint_parent_and_name(frame, x, limit, buffer, path, hl, selected)
        else
          x = frame.put_from(0, x, path, buffer.name_start, hl, limit)
        end
        x = frame.put_within(0, x, " ", hl, limit)
        x = frame.put_within(0, x, buffer.modified? ? mark(set) : " ", hl, limit)
        frame.put_within(0, x, " ", hl, limit)
      end

      # Writes the folder holding the file, with its slash, dim, then the
      # name in hl; the folder is MsgDim on the selected tab's background
      # and TabLine on the others', hl itself when bare. Returns the
      # column after it.
      #: (Domain::Frame, Integer, Integer, Domain::Buffer, String, Integer, bool) -> Integer
      def paint_parent_and_name(frame, x, limit, buffer, path, hl, selected)
        dim = hl
        unless @bare
          dim = selected ? Domain::Highlight::MESSAGE_DIM : Domain::Highlight::TAB_LINE
        end
        from = buffer.parent_start
        named = x + Domain::DisplayWidth.text_width(path, from) - Domain::DisplayWidth.text_width(path, buffer.name_start)
        stop = frame.put_from(0, x, path, from, dim, limit)
        frame.fill(0, named, stop, hl)
        stop
      end

      # Whether another file tab has the last segment of this buffer's
      # path, so two tabs would read alike without their folders. Compared
      # by bytes, nothing allocated.
      #: (Domain::Buffer) -> bool
      def shares_name?(buffer)
        path = buffer.path
        return false if path.nil?
        start = buffer.name_start
        list = @buffers
        count = list.count
        i = 0
        while i < count
          other = list.buffer_at(i)
          i += 1
          next if other.tabless? || other.equal?(buffer)
          return true if same_name?(path, start, other)
        end
        false
      end

      # Whether the last segment of other's path is the bytes of path from
      # start on.
      #: (String, Integer, Domain::Buffer) -> bool
      def same_name?(path, start, other)
        theirs = other.path
        return false if theirs.nil?
        from = other.name_start
        size = path.bytesize - start
        return false if theirs.bytesize - from != size
        k = 0
        while k < size
          return false if path.getbyte(start + k) != theirs.getbyte(from + k)
          k += 1
        end
        true
      end

      # The modified mark of the set, the ascii set's when the set's glyph
      # is wider than the one cell a mark takes.
      #: (String) -> String
      def mark(set)
        glyph = Domain::Icons.glyph("modified", set)
        Domain::DisplayWidth.text_width(glyph, 0) == 1 ? glyph : Domain::Icons.glyph("modified", "ascii")
      end

      # The buffer whose tab is selected: the current window's, the file a
      # reading view shows when that is one, or, while
      # a sidebar has focus, the one of the window it opens files in, so
      # the file's tab stays marked; the sidebar's own buffer when no
      # such window exists, which has no tab. A focused float is the
      # current window. Nothing is allocated unless the sidebar's
      # previous window is lost.
      #: (Domain::EditorState) -> Domain::Buffer
      def selected_buffer(state)
        buffer = state.window.buffer
        return source_of(buffer) if buffer.reading?
        return buffer unless buffer.tabless?
        page = state.tab
        return buffer if page.floats.focused? || !page.side_window?(page.current)
        leaf = page.editing_leaf
        leaf < 0 ? buffer : page.layout.window_at(leaf).buffer
      end

      # The listed buffer whose path a reading view's title names after
      # its prefix, the view itself when the list holds none. Compared by
      # bytes, nothing allocated.
      #: (Domain::Buffer) -> Domain::Buffer
      def source_of(view)
        title = view.title
        from = Domain::Buffer::READING_TITLE.bytesize
        size = title.bytesize - from
        list = @buffers
        i = 0
        while i < list.count
          file = list.buffer_at(i)
          i += 1
          path = file.path
          next if path.nil? || path.bytesize != size
          k = 0
          k += 1 while k < size && path.getbyte(k) == title.getbyte(from + k)
          return file if k == size
        end
        view
      end

      # The group of an unselected name: TabLine, or Normal when bare.
      #: () -> Integer
      def quiet_group
        @bare ? Domain::Highlight::NORMAL : Domain::Highlight::TAB_LINE
      end

      # The group of the current tab page's number: bold TabLineName, or
      # TabLineSel, also bold, when bare.
      #: () -> Integer
      def current_page_group
        @bare ? Domain::Highlight::TAB_LINE_SELECTED : Domain::Highlight::TAB_LINE_NAME
      end

      # The cells of one tab, its mark one cell whether modified or not,
      # its folder included while another tab has its name.
      #: (Domain::Buffer) -> Integer
      def tab_width(buffer)
        path = buffer.path
        name = Domain::Messages::NO_NAME.length
        name = Domain::DisplayWidth.text_width(buffer.title, 0) if buffer.tabbed
        unless path.nil?
          from = shares_name?(buffer) ? buffer.parent_start : buffer.name_start
          name = Domain::DisplayWidth.text_width(path, from)
        end
        name + MARK_CELLS + FRAME_CELLS
      end

      # The cells of the file tabs from list position from to position to.
      #: (Integer, Integer) -> Integer
      def span_width(from, to)
        list = @buffers
        total = 0
        i = from
        while i <= to && i < list.count
          buffer = list.buffer_at(i)
          total += tab_width(buffer) unless buffer.tabless?
          i += 1
        end
        total
      end

      # The list position of the next file buffer after i, the list's
      # count when there is none.
      #: (Integer) -> Integer
      def next_file(i)
        list = @buffers
        j = i + 1
        while j < list.count && list.buffer_at(j).tabless?
          j += 1
        end
        j
      end

      # How many file buffers stand from list position from up to, not
      # including, position to.
      #: (Integer, Integer) -> Integer
      def files_between(from, to)
        list = @buffers
        total = 0
        i = from
        while i < to && i < list.count
          total += 1 unless list.buffer_at(i).tabless?
          i += 1
        end
        total
      end
    end
  end
end
