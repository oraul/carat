require_relative "mode"
require_relative "options"
require_relative "selection"
require_relative "block_insert"
require_relative "tab_list"
require_relative "message_history"
require_relative "cursor"

module Carat
  module Domain
    # The current view the use cases and the presenter share: the tab list,
    # through which the current tab page, window, buffer, cursor, and visual
    # selection are reached, the mode, the options, the command line with
    # its cursor (cmdline_after, read as cmdline_position), the message and
    # the message history of those shown, which the editor assembly builds,
    # the quit flag, and the repetition a blockwise insert owes when insert
    # mode is left, and the size of the screen in rows and columns, 0 before
    # the first render, whether the depth step of a modal float is drawn
    # (colors on, at 24 bits or 256 colors; the assembly sets it when it
    # opens), and how many :normal commands are running keys (normal_depth),
    # 0 outside them. The rest of the editor's state lives in focused
    # records the composition root hands to the use cases that need them:
    # the buffer list, the input state, the registers, the last find, and
    # the plugins' segments and prompt. A Struct record: mutable, with a
    # reader and a writer per member.
    class EditorState < Struct.new(:tabs, :mode, :options, :cmdline, :cmdline_after, :message, :message_error, :message_history, :quit, :block_insert, :screen_rows, :screen_cols, :depth_step, :normal_depth, keyword_init: true)
      # @rbs @tabs: TabList
      # @rbs @mode: Symbol
      # @rbs @options: Options
      # @rbs @cmdline: String
      # @rbs @cmdline_after: Integer
      # @rbs @message: String
      # @rbs @message_error: bool
      # @rbs @message_history: MessageHistory
      # @rbs @quit: bool
      # @rbs @block_insert: BlockInsert
      # @rbs @screen_rows: Integer
      # @rbs @screen_cols: Integer
      # @rbs @depth_step: bool
      # @rbs @normal_depth: Integer

      #: (tabs: TabList, options: Options, message_history: MessageHistory) -> void
      def initialize(tabs:, options:, message_history:)
        super()
        self.tabs = tabs
        self.mode = Mode::NORMAL
        self.options = options
        self.cmdline = ""
        self.cmdline_after = 0
        self.message = ""
        self.message_error = false
        self.message_history = message_history
        self.quit = false
        self.block_insert = BlockInsert.new
        self.screen_rows = 0
        self.screen_cols = 0
        self.depth_step = true
        self.normal_depth = 0
      end

      # Puts a new text in the command line, every prompt's, with the
      # cursor after its last character.
      #: (String) -> void
      def replace_cmdline(text)
        self.cmdline = text
        self.cmdline_after = 0
      end

      # The cursor of the command line as a character index into cmdline,
      # 0 to its length. It is kept as the characters after it
      # (cmdline_after), so a text set without replace_cmdline has the
      # cursor at its end.
      #: () -> Integer
      def cmdline_position
        after = cmdline_after
        n = cmdline.length
        after > n ? 0 : n - after
      end

      # Moves the cursor of the command line to a character index of the
      # text it holds now, which the caller has just set.
      #: (Integer) -> void
      def cmdline_position=(position)
        self.cmdline_after = cmdline.length - position
      end

      # Records the size of the screen.
      #: (Integer, Integer) -> void
      def resize(rows, cols)
        self.screen_rows = rows
        self.screen_cols = cols
      end

      # ------------------------------------------------------- current view

      #: () -> TabPage
      def tab
        tabs.tab
      end

      #: () -> Window
      def window
        tab.window
      end

      #: () -> Buffer
      def buffer
        window.buffer
      end

      #: () -> Cursor
      def cursor
        window.cursor
      end

      #: () -> String
      def current_line
        buffer.line(cursor.row)
      end

      # The largest column the cursor may occupy on a row in the current
      # mode: past the last character in insert mode and on the end of
      # the line in the visual modes, where it selects the line break, on
      # the last character otherwise.
      #: (Integer) -> Integer
      def max_col(row)
        len = buffer.line(row).length
        return len if mode == Mode::INSERT || Mode.visual?(mode)
        len > 0 ? len - 1 : 0
      end

      # col moved back to the largest column the cursor may occupy on row
      # in the current mode, as max_col gives it.
      #: (Integer, Integer) -> Integer
      def clamp_col(row, col)
        max = max_col(row)
        col > max ? max : col
      end

      # ---------------------------------------------------------- selection

      # The visual selection of the current window: its anchor, its cursor,
      # the kind the mode gives, and whether "$" set the wanted column to
      # the line end. Outside the visual modes the kind is :none.
      #: () -> Selection
      def selection
        Selection.new(anchor: window.anchor, head: cursor.position, kind: Mode.visual_kind(mode), to_end: cursor.want_col < 0)
      end

      # Leaves visual mode: the selection is stored on the window for
      # "gv", the mode returns to normal, and the cursor moves onto the
      # last character when it rested on the end of the line. Returns the
      # selection that was left.
      #: () -> Selection
      def end_visual
        current = selection
        window.last_selection = current
        self.mode = Mode::NORMAL
        c = cursor
        max = max_col(c.row)
        c.col = max if c.col > max
        current
      end

      # ----------------------------------------------------------- messages

      # Shows a message, an error when error, and keeps it in the history
      # when it is one line or an error, which is kept whole: a text of
      # several lines that is not an error is a listing.
      #: (String, bool) -> void
      def show(text, error)
        self.message = text
        self.message_error = error
        message_history.add(text) if error || !text.include?("\n")
      end

      # Shows command output the history does not keep, as :messages.
      #: (String) -> void
      def show_output(text)
        self.message = text
        self.message_error = false
      end

      # Whether the message has several lines, shown over the bottom rows
      # until a key dismisses it.
      #: () -> bool
      def list_message?
        !message.empty? && message.include?("\n")
      end

      #: () -> void
      def clear_message
        self.message = ""
        self.message_error = false
      end
    end
  end
end
