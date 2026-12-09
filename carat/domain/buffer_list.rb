require_relative "../plugin_api"
require_relative "position"
require_relative "buffer"
require_relative "buffer_feed"
require_relative "options"
require_relative "tab_list"

module Carat
  module Domain
    # The buffers in order, listed or not (an unlisted buffer is one a
    # jump left: loaded, with its number, but with no tab), the id the
    # next buffer to enter the list receives, and the buffer feed, where
    # the list records buffers opening and closing and every buffer its
    # renames and closed transactions, for the plugin host. It holds the
    # keep or release policy: a file buffer stays listed, hidden when no
    # window shows it, until :bd deletes it, as Neovim keeps it with
    # 'hidden' on, so no edit is lost and the buffer keeps its number; a
    # scratch buffer leaves as soon as no window shows it. The feed
    # reports closed transactions to the tab list, which keeps the cursors
    # inside the text. It also keeps the recent files: the path of every
    # file buffer a window started showing, most recent first, at most
    # RECENT_LIMIT, kept after the buffer leaves the list, for the
    # finder's recent picker. A path is kept absolute, resolved against
    # `base`, the working directory the last opened file was named in, so
    # it names the same file after the directory changes; with no base it
    # is kept as given. restore_recent adds the paths an earlier run kept.
    # A Struct record: mutable, with a reader and a writer per member.
    class BufferList < Struct.new(:tabs, :buffers, :next_id, :feed, :recent, :base, keyword_init: true)
      # The number of the buffer the editor starts with, listed first.
      STARTUP_ID = 1
      # The most paths the recent files keep.
      RECENT_LIMIT = 100
      # The most views a link was followed from that stay listed, with no
      # window showing them, for <C-o>.
      KEPT_LIMIT = 8

      # @rbs @tabs: TabList
      # @rbs @buffers: Array[untyped]
      # @rbs @next_id: Integer
      # @rbs @feed: BufferFeed
      # @rbs @recent: Array[String]
      # @rbs @base: String

      # An empty list over the tab list. The list is stored through the
      # writer, so it takes the pinned type.
      #: (tabs: TabList) -> void
      def initialize(tabs:)
        super()
        self.tabs = tabs
        self.buffers = []
        self.next_id = 1
        self.feed = BufferFeed.new
        self.recent = [""]
        recent.clear
        self.base = ""
        feed.tabs = tabs
      end

      #: (Integer) -> Buffer
      def buffer_at(index)
        buffers[index]
      end

      #: () -> Integer
      def count
        buffers.length
      end

      # The position of a buffer in the list by identity, or -1. Identity,
      # not value: two unnamed empty buffers are equal by value.
      #: (Buffer) -> Integer
      def index_of(target)
        i = 0
        while i < buffers.length
          return i if buffer_at(i).equal?(target)
          i += 1
        end
        -1
      end

      # The buffer with that path, listed or not, or nil.
      #: (String) -> Buffer?
      def for_path(path)
        i = 0
        while i < buffers.length
          candidate = buffer_at(i)
          return candidate if candidate.path == path
          i += 1
        end
        nil
      end

      # The buffer with the id, listed or not, or nil.
      #: (Integer) -> Buffer?
      def with_id(id)
        i = 0
        while i < buffers.length
          candidate = buffer_at(i)
          return candidate if candidate.id == id
          i += 1
        end
        nil
      end

      # The scratch buffer a plugin owns with that title, or nil.
      #: (String, String) -> Buffer?
      def scratch_for(owner, title)
        i = 0
        while i < buffers.length
          candidate = buffer_at(i)
          return candidate if candidate.owner == owner && candidate.title == title
          i += 1
        end
        nil
      end

      # The first modified buffer in the list, or nil. A scratch buffer is
      # never unsaved work, however its lines changed.
      #: () -> Buffer?
      def modified_buffer
        i = 0
        while i < buffers.length
          candidate = buffer_at(i)
          return candidate if candidate.modified? && !candidate.scratch?
          i += 1
        end
        nil
      end

      # The first modified file buffer in Neovim's check_changed_any
      # order: the current buffer, those of the current tab page's
      # windows, those of the other tab pages, then the list. Nil when
      # none.
      #: () -> Buffer?
      def first_unsaved
        shown = tabs.modified_in_windows
        return shown unless shown.nil?
        modified_buffer
      end

      # The first listed file buffer, nil when the list holds none.
      #: () -> Buffer?
      def first_file
        i = 0
        while i < buffers.length
          return buffer_at(i) unless buffer_at(i).tabless?
          i += 1
        end
        nil
      end

      # The last listed file buffer, nil when the list holds none.
      #: () -> Buffer?
      def last_file
        i = buffers.length - 1
        while i >= 0
          return buffer_at(i) unless buffer_at(i).tabless?
          i -= 1
        end
        nil
      end

      # Shows target to the user: focuses the first window that shows it,
      # in its tab page, or shows it in the current window.
      #: (Buffer) -> void
      def bring(target)
        return if tabs.window.buffer.equal?(target)
        load(target) unless tabs.focus_buffer(target)
      end

      # The listed file buffer steps places after target, or before it
      # when steps is negative, wrapping and skipping tabless buffers;
      # target itself for 0 when it is a file buffer, else the next one.
      # The file buffers' places in the list are gathered once and
      # indexed modulo their count from the target's place. Nil when the
      # list holds no file buffer, as Neovim's do_buffer answers E85.
      #: (Buffer, Integer) -> Buffer?
      def step_from(target, steps)
        files = file_indices
        return nil if files.empty?
        at = index_of(target)
        at = 0 if at < 0
        before = files_before(files, at)
        count = steps >= 0 ? steps : -steps
        offset = steps >= 0 ? count : -count
        offset = (count > 0 ? count : 1) - 1 if steps >= 0 && buffer_at(at).tabless?
        n = files.length
        buffer_at(files[((before + offset) % n + n) % n])
      end

      # The listed file buffer of the number-th tab (1-based) of the tab
      # row, in list order; nil when the row has fewer tabs.
      #: (Integer) -> Buffer?
      def file_at(number)
        left = number
        i = 0
        while i < buffers.length
          unless buffer_at(i).tabless?
            left -= 1
            return buffer_at(i) if left == 0
          end
          i += 1
        end
        nil
      end

      # How many file buffers have a tab, scratch and unlisted ones left out.
      #: () -> Integer
      def file_count
        total = 0
        i = 0
        while i < buffers.length
          total += 1 unless buffer_at(i).tabless?
          i += 1
        end
        total
      end

      # Whether the top row of buffer tabs shows under showtabline: never
      # at 0, from two tabbed file buffers or two tab pages at 1, always
      # at 2.
      #: (Integer, Integer) -> bool
      def tab_row?(tab_count, showtabline)
        return false if showtabline == Options::SHOWTABLINE_NEVER
        return true if showtabline == Options::SHOWTABLINE_ALWAYS
        tab_count > 1 || file_count > 1
      end

      # The listed file buffer after target in the list, or the last one
      # before it, which :bd shows in place of target; nil when target is
      # the only one.
      #: (Buffer) -> Buffer?
      def replacement_for(target)
        index = index_of(target)
        i = index + 1
        while i < buffers.length
          return buffer_at(i) unless buffer_at(i).tabless?
          i += 1
        end
        i = index - 1
        while i >= 0
          return buffer_at(i) unless buffer_at(i).tabless?
          i -= 1
        end
        nil
      end

      # The first modified buffer no window shows, or nil.
      #: () -> Buffer?
      def hidden_modified
        i = 0
        while i < buffers.length
          candidate = buffer_at(i)
          return candidate if candidate.modified? && !candidate.scratch? && !tabs.shown?(candidate)
          i += 1
        end
        nil
      end

      # Lists a buffer that is not listed yet, or lists again one a jump
      # left unlisted. A buffer entering the list for the first time
      # receives the next id, which it keeps for as long as the editor
      # runs, also after leaving the list.
      #: (Buffer) -> void
      def add(target)
        target.listed = true
        return if index_of(target) >= 0
        if target.id == 0
          target.id = next_id
          self.next_id = next_id + 1
        end
        buffers << target
        target.feed = feed
        feed.note("open", target.id, target.path_text, "")
      end

      # The listed file buffers' paths in list order, as :ls shows them:
      # scratch, unlisted, and unnamed buffers left out.
      #: () -> Array[String]
      def file_paths
        out = [""]
        out.clear
        i = 0
        while i < buffers.length
          candidate = buffer_at(i)
          out << candidate.path_text unless candidate.tabless? || candidate.path_text.empty?
          i += 1
        end
        out
      end

      #: (Buffer) -> void
      def remove(target)
        index = index_of(target)
        return if index < 0
        buffers.delete_at(index)
        feed.note("close", target.id, target.path_text, "")
      end

      # Lets go of a buffer a window stopped showing: a scratch buffer no
      # window shows leaves the list unless it is kept (a reading view a
      # link was followed from); a file buffer stays, hidden.
      #: (Buffer) -> void
      def release(target)
        remove(target) if target.scratch? && !target.kept && !tabs.shown?(target)
      end

      # Lets the oldest kept scratch buffers no window shows go until at
      # most KEPT_LIMIT of them are kept: a view a link was followed from
      # waits for <C-o>, but one never come back to must not stay listed
      # with its old rows for ever.
      #: () -> void
      def trim_kept
        count = 0
        i = 0
        while i < buffers.length
          count += 1 if buffer_at(i).kept
          i += 1
        end
        i = 0
        while count > KEPT_LIMIT && i < buffers.length
          candidate = buffer_at(i)
          if candidate.kept && !tabs.shown?(candidate)
            candidate.kept = false
            count -= 1
            release(candidate)
          else
            i += 1
          end
        end
      end

      # Shows a buffer in the current window, listing it if needed, with
      # the cursor where a window last left it. The buffer the window
      # showed remembers the cursor and stays listed, unless it is a
      # scratch buffer no window shows. A buffer never listed takes the
      # number of an unnamed, empty, unmodified buffer only this window
      # shows, which leaves the list first, as Neovim reuses it. The buffer
      # left becomes the window's alternate buffer, unless it had no
      # number or gave its number to target.
      #: (Buffer) -> void
      def load(target)
        current = tabs.window
        old = current.buffer
        return if old.equal?(target)
        remember(current)
        if target.id == 0 && reusable?(old)
          remove(old)
          target.id = old.id
        elsif old.id != 0
          current.alternate = old.id
        end
        add(target)
        current.show(target)
        note_recent(target)
        restore(current)
        release(old)
      end

      # The window's alternate buffer while the list holds it, else nil.
      #: (Window) -> Buffer?
      def alternate_of(window)
        id = window.alternate
        return nil if id == 0
        with_id(id)
      end

      # Shows target in the current window as a buffer switch: the
      # window's jump list records the position left, then load shows it.
      # Nothing is recorded when the window shows target already, when the
      # buffer left has no number, or when it is the empty startup buffer
      # whose number a new target takes.
      #: (Buffer) -> void
      def enter(target)
        current = tabs.window
        old = current.buffer
        return if old.equal?(target)
        current.jumps.push(old.id, current.cursor.row, current.cursor.col) unless old.id == 0 || (target.id == 0 && reusable?(old))
        load(target)
      end

      # A jump's tab rule (option.jumptab replace), once the jump showed
      # target, which had no tab: target takes the tab of left, the buffer
      # the jump left, at its place in the list, and left goes unlisted,
      # still loaded. Nothing changes when left is target, has no tab, or
      # is still shown by a window, when target is a scratch buffer, which
      # never has a tab, or when either is not in the list (an empty
      # buffer the target reused). The jumps
      # refuse a modified left with E37 before they walk, so left is never
      # modified here.
      #: (Buffer, Buffer) -> void
      def hand_tab(left, target)
        return if left.equal?(target) || target.scratch? || left.tabless? || tabs.shown?(left)
        from = index_of(left)
        at = index_of(target)
        return if from < 0 || at < 0
        buffers.delete_at(at)
        from -= 1 if at < from
        buffers.insert(from, target)
        left.listed = false
      end

      # Removes window id from the tab page at index, closing the tab page
      # when it was the last window there, and lets go of the buffer it
      # showed, and of its hidden slots' views when the tab page went. The
      # caller has checked that another window exists somewhere.
      #: (Integer, Integer) -> void
      def close_window(index, id)
        tab = tabs.tab_at(index)
        layout = tab.layout
        remember(layout.window_at(id))
        layout.window_at(id).drop_folds
        shown = layout.window_at(id).buffer
        last = layout.leaf_count <= 1
        kept = kept_buffers(tab)
        kept.clear unless last
        if last
          drop_slot_folds(tab)
          tabs.remove_tab(index)
        else
          taker = layout.close(id)
          tab.current = layout.first_leaf(taker) if id == tab.current
          tab.previous = -1 if tab.previous == id
        end
        release(shown)
        release_all(kept)
      end

      # Drops the folds of the hidden view window of every kept slot of
      # page, so the buffer no longer tracks them.
      #: (TabPage) -> void
      def drop_slot_folds(page)
        i = 0
        while i < TabPage::SLOT_COUNT
          slot = page.slot_at(i)
          slot.view_window.drop_folds if slot.kept?
          i += 1
        end
      end

      # Removes the tab page at index and lets go of every buffer its
      # windows showed, its hidden slots' included. The caller has checked
      # that another tab page exists.
      #: (Integer) -> void
      def close_tab(index)
        page = tabs.tab_at(index)
        layout = page.layout
        ids = layout.leaves
        held = []
        i = 0
        while i < ids.length
          remember(layout.window_at(ids[i]))
          layout.window_at(ids[i]).drop_folds
          held << layout.window_at(ids[i]).buffer
          i += 1
        end
        held.concat(kept_buffers(page))
        drop_slot_folds(page)
        tabs.remove_tab(index)
        release_all(held)
      end

      # Closes every window that shows target in every tab page but the
      # current window, a tab page closing with its last window; the walk
      # starts over after each close, since a tab page may go. A file
      # window that is the last of its tab page beside side windows stays,
      # so no tab page is left with only side windows.
      #: (Buffer) -> void
      def close_windows_of(target)
        closed = true
        while closed
          closed = false
          t = 0
          while t < tabs.tab_count && !closed
            layout = tabs.tab_at(t).layout
            ids = layout.leaves
            i = 0
            while i < ids.length && !closed
              current = t == tabs.tab_index && ids[i] == tabs.tab.current
              if !current && !lone_file_window?(tabs.tab_at(t)) && layout.window_at(ids[i]).buffer.equal?(target)
                close_window(t, ids[i])
                closed = true
              end
              i += 1
            end
            t += 1
          end
        end
      end

      # Closes the tab of target, as :bd and the buffer tab rule of :q do:
      # every window of every tab page that shows target shows other,
      # which is listed, each window remembering its cursor in target and
      # taking the one other remembers; then target leaves the list.
      #: (Buffer, Buffer) -> void
      def withdraw(target, other)
        add(other)
        t = 0
        while t < tabs.tab_count
          layout = tabs.tab_at(t).layout
          ids = layout.leaves
          i = 0
          while i < ids.length
            window = layout.window_at(ids[i])
            if window.buffer.equal?(target)
              remember(window)
              window.show(other)
              note_recent(other)
              restore(window)
            end
            i += 1
          end
          t += 1
        end
        remove(target)
      end

      # The startup buffer leaves once a file opens in another window or
      # tab page: while buffer STARTUP_ID is listed and still unnamed,
      # empty, and unmodified, every window showing it shows opened, a
      # file buffer, and it leaves the list. A file opened over it in its
      # own window took its number already, so nothing is left to do.
      #: (Buffer) -> void
      def retire_startup(opened)
        return if opened.path.nil? || opened.scratch?
        startup = with_id(STARTUP_ID)
        return if startup.nil? || startup.equal?(opened) || startup.tabless? || !blank?(startup)
        withdraw(startup, opened)
      end

      # Adds the paths an earlier run kept after the recent files this run
      # already holds, each once, up to RECENT_LIMIT in all.
      #: (Array[String]) -> void
      def restore_recent(paths)
        i = 0
        while i < paths.length && recent.length < RECENT_LIMIT
          path = PluginApi::Paths.normalize(paths[i].to_s)
          recent << path unless recent.include?(path)
          i += 1
        end
      end

      # Whether the tab page holds one file window beside side windows.
      #: (TabPage) -> bool
      def lone_file_window?(page)
        page.file_window_count == 1 && page.layout.leaf_count > 1
      end

      private

      # The places in the list of the file buffers, in order.
      #: () -> Array[Integer]
      def file_indices
        out = [0]
        out.clear
        i = 0
        while i < buffers.length
          out << i unless buffer_at(i).tabless?
          i += 1
        end
        out
      end

      # How many of the places are before the place at: the position among
      # them of the first file buffer from at on.
      #: (Array[Integer], Integer) -> Integer
      def files_before(places, at)
        total = 0
        while total < places.length && places[total] < at
          total += 1
        end
        total
      end

      # The buffers the hidden slots of page keep, one per kept slot.
      #: (TabPage) -> Array[Buffer]
      def kept_buffers(page)
        out = [Buffer.from_text("", nil)]
        out.clear
        i = 0
        while i < TabPage::SLOT_COUNT
          slot = page.slot_at(i)
          out << slot.view_window.buffer if slot.kept?
          i += 1
        end
        out
      end

      # Lets go of each of the buffers, as release does of one.
      #: (Array[Buffer]) -> void
      def release_all(held)
        i = 0
        while i < held.length
          release(held[i])
          i += 1
        end
      end

      # Moves the file buffer's path, absolute when there is a base, to the
      # top of the recent files, the oldest dropped past RECENT_LIMIT; a
      # scratch or unnamed buffer is never recorded, and a path already
      # first costs one comparison.
      #: (Buffer) -> void
      def note_recent(target)
        path = target.path_text
        return if path.empty? || target.scratch?
        path = PluginApi::Paths.absolute(base, path) unless base.empty?
        list = recent
        return if !list.empty? && list[0] == path
        at = list.index(path)
        list.delete_at(at) unless at.nil?
        list.unshift(path)
        list.pop while list.length > RECENT_LIMIT
      end

      # Records where the window's cursor is in the buffer it shows.
      #: (Window) -> void
      def remember(window)
        cursor = window.cursor
        window.buffer.last_cursor = Position.new(row: cursor.row, col: cursor.col)
      end

      # Puts the window's cursor where its buffer remembers, inside the
      # text: on the last line at most and on the line's last character.
      #: (Window) -> void
      def restore(window)
        target = window.buffer
        spot = target.last_cursor
        row = spot.row
        last = target.line_count - 1
        row = last if row > last
        max = target.line(row).length - 1
        max = 0 if max < 0
        col = spot.col > max ? max : spot.col
        window.cursor.move_to(row, col)
      end

      # Whether old is the unnamed, empty, unmodified file buffer of one
      # window, which a file opened over it replaces under its number.
      #: (Buffer) -> bool
      def reusable?(old)
        old.id != 0 && blank?(old) && tabs.windows_showing(old) <= 1
      end

      # Whether the buffer is an unnamed, empty, unmodified file buffer.
      #: (Buffer) -> bool
      def blank?(target)
        return false if !target.path.nil? || target.scratch? || target.modified?
        target.line_count == 1 && target.line(0).empty?
      end
    end
  end
end
