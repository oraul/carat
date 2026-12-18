require "io/console"
require_relative "../ports/terminal_port"
require_relative "../ports/clock_port"
require_relative "../domain/color_depth"
require_relative "../domain/terminal_background"

module Carat
  module Drivers
    # The real terminal: window size through io/console, byte reads with
    # IO.select and readpartial so no bytes hide in a stdio buffer, and
    # flushed writes. Raw mode is entered by bin/carat.rb around the loop.
    # The color depth comes from COLORTERM and TERM and the wish for no
    # color from NO_COLOR, read once here: the drivers are the only place
    # the environment is read. The first read after entering asks the
    # terminal for its background (OSC 11), so the query goes out in raw
    # mode after the first frame, and waits for no answer; the answer,
    # untrusted input, arrives among the key bytes, and the reads take it
    # out (Domain::TerminalBackground) until one has come. The age of the
    # held start of an answer is the injected clock's, as FiberRunner's.
    class AnsiTerminal < Ports::TerminalPort
      # @rbs @input: IO
      # @rbs @clock: Ports::ClockPort
      # @rbs @output: IO
      # @rbs @colors: Integer
      # @rbs @no_color: bool
      # @rbs @asking: bool
      # @rbs @background: String
      # @rbs @awaiting: bool
      # @rbs @reply: String
      # @rbs @held_at: Float

      # How long the start of a reply is held before a read with no wait
      # takes it as cut short: the main loop's tick waits, then reads with
      # no wait, and an early tick is no timeout.
      REPLY_SECONDS = 0.2

      #: (input: IO, output: IO, clock: Ports::ClockPort) -> void
      def initialize(input:, output:, clock:)
        @input = input
        @clock = clock
        @output = output
        @colors = Domain::ColorDepth.detect(environment("COLORTERM"), environment("TERM"))
        @no_color = !environment("NO_COLOR").empty?
        @asking = false
        @background = Domain::TerminalBackground::UNKNOWN
        @awaiting = false
        @reply = ""
        @held_at = 0.0
      end

      # Returns true when NO_COLOR was set and not empty when the driver
      # was made.
      #: () -> bool
      def no_color?
        @no_color
      end

      # Returns the color depth decided when the driver was made.
      #: () -> Integer
      def colors
        @colors
      end

      # Returns "dark" or "light" once the terminal answered the query
      # with a color, "" before that, with no answer, or a malformed one.
      #: () -> String
      def background
        @background
      end

      # Returns [rows, cols], falling back to 24 by 80 when the terminal
      # reports no size.
      #: () -> Array[Integer]
      def size
        s = @output.winsize
        rows = s[0]
        cols = s[1]
        rows = 24 if rows <= 0
        cols = 80 if cols <= 0
        [rows, cols]
      end

      # Returns the key bytes of one read, or nil on timeout, at the end
      # of input, or when the read held only the terminal's answer. The
      # first read after enter sends the query first. While the answer is
      # awaited, a read that times out drops the held start of an answer
      # as cut short and ends the awaiting, so the rest of an answer
      # delayed past the timeout arrives as keys. A read that waited no time
      # is a timeout only once REPLY_SECONDS have passed since the last piece
      # of the held start came.
      #: (Float) -> String?
      def read_key(timeout)
        ask_background if @asking
        bytes = read_bytes(timeout)
        return bytes unless @awaiting
        if bytes.nil?
          finish_reply(Domain::TerminalBackground::UNKNOWN) if timed_out?(timeout)
          return nil
        end
        data = @reply.empty? ? bytes : @reply + bytes
        @reply = ""
        keys = take_reply(data)
        @held_at = now unless @reply.empty?
        return nil if keys.empty?
        keys
      end

      #: (String) -> void
      def write(bytes)
        @output.write(bytes)
        @output.flush
      end

      # Readies the query for the background, which the next read sends.
      #: () -> void
      def enter
        @output.flush
        @asking = true
      end

      #: () -> void
      def leave
        @output.flush
      end

      private

      # Sends the query and starts taking the answer out of the reads.
      #: () -> void
      def ask_background
        @asking = false
        @awaiting = true
        write(Domain::TerminalBackground::QUERY)
      end

      # The bytes of one read, nil on timeout or end of input.
      #: (Float) -> String?
      def read_bytes(timeout)
        ready = IO.select([@input], nil, nil, timeout)
        return nil if ready.nil?
        begin
          @input.readpartial(4096)
        rescue EOFError
          nil
        end
      end

      # Whether a read that found nothing ends the held start of a reply: one
      # is held, and the read waited its timeout or the start is old.
      #: (Float) -> bool
      def timed_out?(timeout)
        return false if @reply.empty?
        timeout > 0.0 || now - @held_at >= REPLY_SECONDS
      end

      #: () -> Float
      def now
        @clock.now
      end

      # The bytes of data without the answer in them. An answer not yet
      # ended is held for the next read; one found ends the awaiting.
      #: (String) -> String
      def take_reply(data)
        start = data.byteindex(Domain::TerminalBackground::INTRODUCER)
        return data if start.nil?
        before = data.byteslice(0, start).to_s
        rest = data.byteslice(start, data.bytesize - start).to_s
        taken = Domain::TerminalBackground.reply_size(rest)
        if taken == 0
          @reply = rest
          return before
        end
        finish_reply(Domain::TerminalBackground.parse(rest.byteslice(0, taken).to_s))
        before + rest.byteslice(taken, rest.bytesize - taken).to_s
      end

      # Records the background an answer named and stops awaiting one.
      #: (String) -> void
      def finish_reply(background)
        @background = background
        @awaiting = false
        @reply = ""
      end

      # The value of an environment variable, "" when it is unset.
      #: (String) -> String
      def environment(name)
        value = ENV[name]
        value.nil? ? "" : value
      end
    end
  end
end
