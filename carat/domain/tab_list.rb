require_relative "window"
require_relative "tab_page"
require_relative "buffer"

module Carat
  module Domain
    # The tab pages of the editor in order, which one is current, the one
    # current before it (the last accessed, -1 for none), and the id the
    # next window to enter a tab page receives. Every window gets
    # its id once, here, and keeps it for as long as the editor runs. The
    # tab list also keeps the cursors of the windows inside their text:
    # the buffer feed reports every closed transaction with its first
    # changed row, and the cursors on or below it are clamped. A Struct
    # record: mutable, with a reader and a writer per member.
    class TabList < Struct.new(:pages, :tab_index, :last_index, :next_window_id, keyword_init: true)
      # @rbs @pages: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @tab_index: Integer
      # @rbs @last_index: Integer
      # @rbs @next_window_id: Integer

      # One tab page with the first window, which gets the first id. The
      # list is stored through the writer, so it takes the pinned type.
      #: (window: Window) -> void
      def initialize(window:)
        super()
        self.pages = []
        self.next_window_id = 1
        adopt(window)
        pages << TabPage.new(window: window)
        self.tab_index = 0
        self.last_index = -1
      end

      # ------------------------------------------------------- current view

      #: () -> TabPage
      def tab
        tab_at(tab_index)
      end

      #: () -> Window
      def window
        tab.window
      end

      # --------------------------------------------------------- tab pages

      #: (Integer) -> TabPage
      def tab_at(index)
        pages[index]
      end

      #: () -> Integer
      def tab_count
        pages.length
      end

      # Inserts a tab page after the current one and makes it current.
      #: (TabPage) -> void
      def add_tab(page)
        adopt(page.window)
        pages.insert(tab_index + 1, page)
        self.last_index = tab_index
        self.tab_index = tab_index + 1
      end

      # Removes the tab page at index. When it was the current one, the one
      # after it becomes current, or the one before it when it was last, as
      # Neovim's alt_tabpage picks; otherwise the current one stays current.
      # Closing the current or the last accessed tab page leaves none last
      # accessed, as Vim's pointer to a freed tab page is no longer valid.
      #: (Integer) -> void
      def remove_tab(index)
        pages.delete_at(index)
        if index == last_index || index == tab_index
          self.last_index = -1
        elsif index < last_index
          self.last_index = last_index - 1
        end
        self.tab_index = tab_index - 1 if index < tab_index
        self.tab_index = pages.length - 1 if tab_index > pages.length - 1
      end

      # Goes to tab page number n (1-based) when it exists; with 0, to the
      # next one, wrapping. Returns whether the current tab page changed.
      #: (Integer) -> bool
      def next_tab(n)
        if n == 0
          visit((tab_index + 1) % pages.length)
          return true
        end
        return false if n > pages.length
        visit(n - 1)
        true
      end

      # Goes n tab pages back, wrapping; 0 counts as 1.
      #: (Integer) -> void
      def previous_tab(n)
        steps = n > 0 ? n : 1
        visit((tab_index - steps) % pages.length)
      end

      # Makes the tab page at index current, the one it leaves the last
      # accessed, as every tab page switch of the user does.
      #: (Integer) -> void
      def visit(index)
        self.last_index = tab_index unless index == tab_index
        self.tab_index = index
      end

      # Goes back to the last accessed tab page, as g<Tab> does; nothing
      # when there is none.
      #: () -> void
      def last_accessed_tab
        return if last_index < 0 || last_index >= pages.length || last_index == tab_index
        visit(last_index)
      end

      # ------------------------------------------------------------ windows

      # Gives a window that has none the next window id, which it keeps
      # for as long as the editor runs; no other window ever gets it.
      #: (Window) -> void
      def adopt(target)
        return unless target.id == 0
        target.id = next_window_id
        self.next_window_id = next_window_id + 1
      end

      # The index of the tab page holding the window with the id, or -1.
      #: (Integer) -> Integer
      def window_tab(id)
        t = 0
        while t < pages.length
          return t if tab_at(t).layout.leaf_of(id) >= 0
          t += 1
        end
        -1
      end

      # The index of the tab page holding the float with the window id, or
      # -1.
      #: (Integer) -> Integer
      def float_tab(id)
        t = 0
        while t < pages.length
          return t if tab_at(t).floats.index_of(id) >= 0
          t += 1
        end
        -1
      end

      # The number of windows over every tab page.
      #: () -> Integer
      def total_windows
        total = 0
        t = 0
        while t < pages.length
          total += tab_at(t).window_count
          t += 1
        end
        total
      end

      # Whether some window of some tab page shows the buffer, a hidden
      # slot's window included.
      #: (Buffer) -> bool
      def shown?(target)
        t = 0
        while t < pages.length
          layout = tab_at(t).layout
          ids = layout.leaves
          i = 0
          while i < ids.length
            return true if layout.window_at(ids[i]).buffer.equal?(target)
            i += 1
          end
          return true if tab_at(t).keeps?(target)
          t += 1
        end
        false
      end

      # Lets go of every hidden slot window over the buffer, in every tab
      # page, dropping its folds; how many there were.
      #: (Buffer) -> Integer
      def drop_kept(target)
        dropped = 0
        t = 0
        while t < pages.length
          page = tab_at(t)
          i = 0
          while i < TabPage::SLOT_COUNT
            slot = page.slot_at(i)
            if slot.keeps?(target)
              slot.view_window.drop_folds
              slot.clear
              dropped += 1
            end
            i += 1
          end
          t += 1
        end
        dropped
      end

      # How many windows of every tab page show the buffer.
      #: (Buffer) -> Integer
      def windows_showing(target)
        total = 0
        t = 0
        while t < pages.length
          layout = tab_at(t).layout
          ids = layout.leaves
          i = 0
          while i < ids.length
            total += 1 if layout.window_at(ids[i]).buffer.equal?(target)
            i += 1
          end
          t += 1
        end
        total
      end

      # Makes the first window showing the buffer current, and its tab
      # page, walking the tab pages in order; false when none shows it.
      #: (Buffer) -> bool
      def focus_buffer(target)
        t = 0
        while t < pages.length
          page = tab_at(t)
          ids = page.layout.leaves
          i = 0
          while i < ids.length
            if page.layout.window_at(ids[i]).buffer.equal?(target)
              visit(t)
              page.focus(ids[i])
              return true
            end
            i += 1
          end
          t += 1
        end
        false
      end

      # The first modified file buffer a window shows: the current
      # window's, then the current tab page's in layout order, then those
      # of the other tab pages in order. Nil when none.
      #: () -> Buffer?
      def modified_in_windows
        own = window.buffer
        return own if own.unsaved?
        found = modified_in_page(tab_index)
        return found unless found.nil?
        t = 0
        while t < pages.length
          if t != tab_index
            found = modified_in_page(t)
            return found unless found.nil?
          end
          t += 1
        end
        nil
      end

      # Keeps the cursor of every window showing the buffer with the id
      # inside its text after a change from row on: a cursor on or below
      # that row moves onto the last line and the line's last character
      # when it is past them, and a scroll position past the end returns
      # to the top. Cursors above the row stay, since their lines did not
      # change. A log buffer (Buffer#head) is followed: a change that put
      # rows at its end moves the cursor that was on its last row to the
      # new last row (follow_tail), removed and inserted being the rows
      # the change took out and put in; one that dropped the oldest rows
      # moves the cursor and the first shown row up by them (shift_up). The
      # floats of every tab page are walked with its layout. The buffer
      # feed calls it for every closed transaction.
      #: (Integer, Integer, Integer, Integer) -> void
      def clamp_cursors(buffer_id, row, removed, inserted)
        t = 0
        while t < pages.length
          page = tab_at(t)
          layout = page.layout
          ids = layout.leaves
          i = 0
          while i < ids.length
            clamp_if_shown(layout.window_at(ids[i]), buffer_id, row, removed, inserted)
            i += 1
          end
          floats = page.floats
          i = 0
          while i < floats.count
            clamp_if_shown(floats.at(i).window, buffer_id, row, removed, inserted)
            i += 1
          end
          t += 1
        end
      end

      private

      # Clamps the window's cursor when it shows the buffer with the id
      # and its cursor is on or below the changed row; a window showing a
      # log follows its tail instead when the change reached its end.
      #: (Window, Integer, Integer, Integer, Integer) -> void
      def clamp_if_shown(window, buffer_id, row, removed, inserted)
        target = window.buffer
        return unless target.id == buffer_id
        if on_tail?(window, target, row, removed, inserted)
          follow_tail(window, target)
        elsif trimmed?(target, row, removed, inserted)
          shift_up(window, target, removed)
        elsif window.cursor.row >= row
          clamp_window(window, target)
        end
      end

      # Whether the window shows a log whose cursor was on the buffer's
      # last row before the change and the change put rows at the end,
      # removed and inserted being the rows it took out and put in. A
      # cursor that was not on the last row stays (the view is paused).
      #: (Window, Buffer, Integer, Integer, Integer) -> bool
      def on_tail?(window, target, row, removed, inserted)
        return false unless target.head.shown?
        before = target.line_count - inserted + removed - 1
        inserted > 0 && row + removed > before && window.cursor.row == before
      end

      # Whether the change dropped the oldest rows of a log: the rows at its
      # start were taken out and none put in.
      #: (Buffer, Integer, Integer, Integer) -> bool
      def trimmed?(target, row, removed, inserted)
        target.head.shown? && row == 0 && removed > 0 && inserted == 0
      end

      # Moves the cursor and the first shown row up by the rows dropped
      # from a log's start, to row 0 at least, so the text under the cursor
      # stays where it is.
      #: (Window, Buffer, Integer) -> void
      def shift_up(window, target, dropped)
        cursor = window.cursor
        cursor.row = cursor.row > dropped ? cursor.row - dropped : 0
        window.top = window.top > dropped ? window.top - dropped : 0
        max = target.line(cursor.row).length
        max = max > 0 ? max - 1 : 0
        cursor.col = max if cursor.col > max
      end

      # Puts the cursor on the last row, its column kept inside the line.
      #: (Window, Buffer) -> void
      def follow_tail(window, target)
        cursor = window.cursor
        cursor.row = target.line_count - 1
        max = target.line(cursor.row).length
        max = max > 0 ? max - 1 : 0
        cursor.col = max if cursor.col > max
      end

      #: (Integer) -> Buffer?
      def modified_in_page(index)
        layout = tab_at(index).layout
        ids = layout.leaves
        i = 0
        while i < ids.length
          candidate = layout.window_at(ids[i]).buffer
          return candidate if candidate.unsaved?
          i += 1
        end
        nil
      end

      #: (Window, Buffer) -> void
      def clamp_window(current, target)
        cursor = current.cursor
        last = target.line_count - 1
        cursor.row = last if cursor.row > last
        max = target.line(cursor.row).length
        max = max > 0 ? max - 1 : 0
        cursor.col = max if cursor.col > max
        current.top = 0 if current.top > last
      end
    end
  end
end
