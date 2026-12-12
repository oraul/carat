require_relative "../ports/terminal_port"
require_relative "../domain/terminal_background"
require_relative "manual_clock"

module Carat
  module Doubles
    # A terminal with a scripted queue of key bytes and captured output. A
    # read from an empty queue is a timeout, which also advances the manual
    # clock by the timeout, so waits resolve deterministically.
    class FakeTerminal < Ports::TerminalPort
      attr_reader :output #: String
      attr_accessor :rows #: Integer
      attr_accessor :cols #: Integer
      attr_writer :no_color #: bool
      attr_writer :colors #: Integer
      attr_reader :entered #: Integer
      attr_reader :left #: Integer

      # @rbs @queue: Array[String]
      # @rbs @clock: ManualClock
      # @rbs @writes: Array[String]
      # @rbs @colors: Integer
      # @rbs @no_color: bool
      # @rbs @background: String

      #: (clock: ManualClock, rows: Integer, cols: Integer) -> void
      def initialize(clock:, rows:, cols:)
        @clock = clock
        @rows = rows
        @cols = cols
        @queue = []
        @output = +""
        @writes = []
        @entered = 0
        @left = 0
        @colors = 256
        @no_color = false
        @background = Domain::TerminalBackground::UNKNOWN
      end

      # Returns false unless a test set no_color.
      #: () -> bool
      def no_color?
        @no_color
      end

      # Returns 256, the depth of most terminals.
      #: () -> Integer
      def colors
        @colors
      end

      # Returns the background a test made the terminal answer, unknown
      # until answer_background: the double is asked nothing.
      #: () -> String
      def background
        @background
      end

      # Makes the terminal answer the query with a background, as it does
      # when the reply arrives after the first frame: DARK or LIGHT.
      #: (String) -> void
      def answer_background(word)
        @background = word
        nil
      end

      #: (String) -> void
      def push(bytes)
        @queue << bytes
        nil
      end

      # The bytes of every write, in order.
      #: () -> Array[String]
      def writes
        @writes
      end

      #: () -> String
      def last_write
        @writes.empty? ? "" : @writes[@writes.length - 1]
      end

      # Returns [rows, cols].
      #: () -> Array[Integer]
      def size
        [@rows, @cols]
      end

      # Returns the next scripted read, or nil after advancing the clock by
      # timeout when nothing is scripted.
      # @rbs timeout: Float
      def read_key(timeout)
        if @queue.empty?
          @clock.advance(timeout)
          return nil
        end
        @queue.shift
      end

      #: (String) -> void
      def write(bytes)
        @output << bytes
        @writes << bytes
        nil
      end

      #: () -> void
      def enter
        @entered += 1
        nil
      end

      #: () -> void
      def leave
        @left += 1
        nil
      end
    end
  end
end
