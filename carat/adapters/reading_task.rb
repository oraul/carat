require_relative "../domain/async_task"
require_relative "../domain/buffer"
require_relative "../domain/docs_text"
require_relative "../domain/editor_state"
require_relative "../domain/markdown_text"
require_relative "../domain/pacer"
require_relative "../ports/async_port"
require_relative "../use_cases/docs/format_reading"
require_relative "reading_pacer"

module Carat
  module Adapters
    # One rebuild of a reading view as a task of the async port: after the
    # delay it waits at the port's sleep (the pause of a resize, none for a
    # write), it gathers the source's lines, formats them for the width of
    # the window that showed the view, parking at the port's pass between
    # slices (ReadingPacer) when the text is over
    # MarkdownText::REBUILD_INLINE_BYTES, so the keys are read between two
    # slices and the old rows stay on screen.
    # apply swaps the new rows into the same view on the editor thread and
    # puts each window that shows it on the row drawn from the source line
    # its cursor was on, its screen row kept where the view allows; it
    # changes nothing when no window shows the view any more.
    class ReadingTask < Domain::AsyncTask
      # @rbs @state: Domain::EditorState
      # @rbs @tasks: Ports::AsyncPort
      # @rbs @format_reading: UseCases::FormatReading
      # @rbs @view: Domain::Buffer
      # @rbs @source: Domain::Buffer
      # @rbs @width: Integer
      # @rbs @delay: Float
      # @rbs @docs: Domain::DocsText?
      # @rbs @saved: Integer
      # @rbs @done: bool

      # The reading view the task rebuilds.
      attr_reader :view #: Domain::Buffer
      # The width of the window the task formats for.
      attr_reader :width #: Integer
      # The seconds the task waits before it formats, 0.0 for none.
      attr_reader :delay #: Float
      # Whether the task ended and its result was applied or dropped.
      attr_reader :done #: bool

      #: (state: Domain::EditorState, tasks: Ports::AsyncPort, format_reading: UseCases::FormatReading, view: Domain::Buffer, source: Domain::Buffer, width: Integer, delay: Float) -> void
      def initialize(state:, tasks:, format_reading:, view:, source:, width:, delay:)
        @state = state
        @tasks = tasks
        @format_reading = format_reading
        @view = view
        @source = source
        @width = width
        @delay = delay
        @docs = nil
        @saved = 0
        @done = false
      end

      #: () -> String
      def owner
        "editor"
      end

      #: () -> String
      def label
        "rebuild reading view"
      end

      # Waits out the delay, then formats the source's lines as they stand
      # now: a text over MarkdownText::REBUILD_INLINE_BYTES in slices, the
      # task parking at the port's pass every so many source lines, rows
      # wrapped, and rows tokenized, a smaller one in one step.
      #: () -> String
      def run
        @tasks.sleep(@delay) if @delay > 0.0
        @saved = @source.saved_change
        text = Domain::MarkdownText.gather(@source.lines, Domain::MarkdownText::READING_RAW_LIMIT)
        pacer = Domain::Pacer::NONE
        if text.bytesize > Domain::MarkdownText::REBUILD_INLINE_BYTES
          @tasks.pass
          pacer = ReadingPacer.new(tasks: @tasks)
        end
        @docs = @format_reading.call(@state, text, @width, pacer)
        ""
      end

      # Swaps the rows into the view when a window still shows it.
      #: (String) -> void
      def apply(result)
        @done = true
        docs = @docs
        return if docs.nil?
        tabs = @state.tabs
        return unless tabs.shown?(@view)
        windows = [@state.window]
        windows.clear
        offsets = [0]
        offsets.clear
        lines = [0]
        lines.clear
        t = 0
        while t < tabs.tab_count
          layout = tabs.tab_at(t).layout
          id = 0
          while id < layout.node_count
            if layout.node(id).leaf?
              window = layout.window_at(id)
              if window.buffer.equal?(@view)
                row = window.cursor.row
                windows << window
                offsets << row - window.top
                lines << (row < @view.sources.length ? @view.sources[row] : 0)
              end
            end
            id += 1
          end
          t += 1
        end
        @view.show_docs(docs, @width, @saved)
        i = 0
        while i < windows.length
          row = docs.row_of_line(lines[i])
          windows[i].cursor.move_to(row, 0)
          windows[i].scroll_top_to(row - offsets[i], @view.line_count)
          i += 1
        end
      end
    end
  end
end
