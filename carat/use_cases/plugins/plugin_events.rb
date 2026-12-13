require_relative "../../plugin_api"
require_relative "../../domain/editor_state"
require_relative "../../domain/buffer_list"
require_relative "../../domain/tab_list"
require_relative "../../domain/buffer"
require_relative "../../domain/buffer_feed"
require_relative "../../domain/mode"
require_relative "../concerns/guarded"
require_relative "plugin_registry"
require_relative "pending_event"

module Carat
  module UseCases
    # Delivers events to the plugins. Buffer events come from the buffer
    # list's feed (opens, closes, renames, and closed
    # transactions), saves from SaveFile, resizes from the render, and
    # cursor_move, mode_change, and window_focus from comparing the state
    # after a key with the last snapshot. Events are queued, never
    # delivered from inside a plugin call: flush delivers them once no
    # plugin call is in progress, in rounds, each to every enabled
    # subscriber except the plugin whose request caused it, and what a
    # round's deliveries cause forms the next round, up to MAX_ROUNDS.
    class PluginEvents
      include Guarded

      MAX_ROUNDS = 8
      private_constant :MAX_ROUNDS

      attr_reader :state #: Domain::EditorState
      attr_reader :buffers #: Domain::BufferList
      attr_reader :tabs #: Domain::TabList

      # @rbs @registry: PluginRegistry
      # @rbs @queue: Array[untyped] # a list of program objects behind a typed reader
      # @rbs @round: Array[untyped] # the round being delivered, behind a typed reader
      # @rbs @announced: Hash[String, String]
      # @rbs @flushing: bool
      # @rbs @last_buffer: Integer
      # @rbs @last_row: Integer
      # @rbs @last_col: Integer
      # @rbs @last_mode: Symbol
      # @rbs @last_tab: Integer
      # @rbs @last_window: Integer
      # @rbs @last_rows: Integer
      # @rbs @last_cols: Integer
      # @rbs @quit_sent: bool

      # What the feed recorded before the host existed, the empty buffer
      # the editor starts with, is forgotten: no plugin saw it open.
      #: (state: Domain::EditorState, buffers: Domain::BufferList, tabs: Domain::TabList, registry: PluginRegistry) -> void
      def initialize(state:, buffers:, tabs:, registry:)
        @state = state
        @buffers = buffers
        @tabs = tabs
        @registry = registry
        @queue = []
        @round = []
        @announced = {}
        @flushing = false
        @last_buffer = 0
        @last_row = 0
        @last_col = 0
        @last_mode = Domain::Mode::NORMAL
        @last_tab = 0
        @last_window = 0
        @last_rows = 0
        @last_cols = 0
        @quit_sent = false
        buffers.feed.clear
        snapshot
      end

      # Delivers what is queued, unless a plugin call or another flush is
      # in progress: the outermost call delivers.
      #: () -> void
      def flush
        return nil if @flushing || @registry.busy?
        @flushing = true
        rounds = 0
        while true
          collect
          break if @queue.empty?
          if rounds >= MAX_ROUNDS
            @queue = []
            @buffers.feed.clear
            @state.show("Plugin events dropped after #{MAX_ROUNDS} rounds", true)
            break
          end
          n = @queue.length
          @round = @queue
          @queue = []
          i = 0
          while i < n
            deliver(round_at(i))
            i += 1
          end
          rounds += 1
        end
        @flushing = false
        nil
      end

      # Delivers the buffer events of the key, then compares the state
      # with the snapshot of the previous call: cursor_move, mode_change,
      # window_focus, and quit, after which every enabled plugin is
      # deactivated. The snapshot is taken after delivery.
      #: () -> void
      def observe
        flush
        state = @state
        cursor = state.cursor
        buffer = state.buffer
        same = buffer.id == @last_buffer
        queue("cursor_move", buffer, cursor.row, cursor.col, "", "") if !same || cursor.row != @last_row || cursor.col != @last_col
        queue("mode_change", buffer, cursor.row, cursor.col, Domain::Mode.name_of(state.mode), "") if state.mode != @last_mode
        queue("window_focus", buffer, cursor.row, cursor.col, "", "") if @tabs.tab_index != @last_tab || state.window.id != @last_window
        snapshot
        flush
        return unless state.quit && !@quit_sent
        @quit_sent = true
        queue("quit", buffer, cursor.row, cursor.col, "", "")
        flush
        @registry.deactivate_all
      end

      # A buffer was written: queued after what the feed holds, with the
      # plugin whose request wrote it as its cause.
      #: (Domain::Buffer) -> void
      def saved(buffer)
        collect
        row = 0
        col = 0
        if buffer.equal?(@state.buffer)
          row = @state.cursor.row
          col = @state.cursor.col
        end
        queue("buffer_save", buffer, row, col, "", @registry.cause)
        nil
      end

      # A job of the host's git requests ended, the push or the pull, which
      # can change what git tells of the repository, the ahead and behind
      # counts of its branch and the text of a file at HEAD: queued as
      # git_change for the current buffer, with no plugin as its cause, so
      # a plugin that shows such a thing asks git again.
      #: () -> void
      def repository_changed
        collect
        queue("git_change", @state.buffer, @state.cursor.row, @state.cursor.col, "", "")
        nil
      end

      # The editor was drawn at a size: queues resize when it changed.
      #: (Integer, Integer) -> void
      def resized(rows, cols)
        @registry.resized(rows, cols)
        return nil if rows == @last_rows && cols == @last_cols
        @last_rows = rows
        @last_cols = cols
        @queue << PendingEvent.new(event: PluginApi::Event.new(name: "resize", buffer: 0, window: 0, path: "", row: rows, col: cols, detail: "", removed: 0, inserted: 0), cause: "")
        nil
      end

      private

      # The concern's reader.
      #: () -> PluginRegistry
      def registry
        @registry
      end

      # The reader of the round being delivered: it takes only the index, so
      # no list is handed to a method, which would widen it for every caller.
      #: (Integer) -> PendingEvent
      def round_at(i)
        @round[i]
      end

      # Moves the feed's notices into the queue as events. A close is
      # delivered only for a buffer whose open was.
      #: () -> void
      def collect
        feed = @buffers.feed
        n = feed.count
        i = 0
        while i < n
          notice = feed.notice_at(i)
          key = notice.buffer_id.to_s
          case notice.kind
          when "open"
            @announced[key] = notice.path
            enqueue(notice, "buffer_open")
          when "close"
            if @announced.key?(key)
              @announced.delete(key)
              enqueue(notice, "buffer_close")
            end
          when "rename"
            enqueue(notice, "buffer_rename")
          else
            enqueue(notice, "buffer_change")
          end
          i += 1
        end
        feed.clear
      end

      #: (Domain::BufferNotice, String) -> void
      def enqueue(notice, name)
        row = notice.row
        col = 0
        current = @state.buffer
        if !notice.change? && current.id == notice.buffer_id
          row = @state.cursor.row
          col = @state.cursor.col
        end
        event = PluginApi::Event.new(name: name, buffer: notice.buffer_id, window: @state.window.id, path: notice.path.dup, row: row, col: col, detail: notice.detail.dup, removed: notice.removed, inserted: notice.inserted)
        @queue << PendingEvent.new(event: event, cause: notice.cause)
        nil
      end

      # Queues an event of the editor's own unless no active plugin
      # subscribes to it, so a key builds no event nobody would receive.
      #: (String, Domain::Buffer, Integer, Integer, String, String) -> void
      def queue(name, buffer, row, col, detail, cause)
        return nil unless wanted?(name)
        event = PluginApi::Event.new(name: name, buffer: buffer.id, window: @state.window.id, path: buffer.path_text.dup, row: row, col: col, detail: detail, removed: 0, inserted: 0)
        @queue << PendingEvent.new(event: event, cause: cause)
        nil
      end

      #: (String) -> bool
      def wanted?(name)
        i = 0
        while i < @registry.count
          entry = @registry.entry(i)
          return true if entry.enabled && entry.active && entry.subscribed?(name)
          i += 1
        end
        false
      end

      # Delivers one event to every active subscriber but its cause, in
      # registration order; a plugin not yet activated hears nothing and
      # reads the state it needs in its activate.
      #: (PendingEvent) -> void
      def deliver(pending)
        event = pending.event
        i = 0
        while i < @registry.count
          entry = @registry.entry(i)
          if entry.enabled && entry.active && entry.subscribed?(event.name) && pending.for?(entry.name)
            guarded(entry) { entry.plugin.on_event(event) }
          end
          i += 1
        end
      end

      #: () -> void
      def snapshot
        state = @state
        @last_buffer = state.buffer.id
        @last_row = state.cursor.row
        @last_col = state.cursor.col
        @last_mode = state.mode
        @last_tab = @tabs.tab_index
        @last_window = state.window.id
      end
    end
  end
end
