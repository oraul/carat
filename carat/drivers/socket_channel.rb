require "socket"
require_relative "../domain/rpc_framer"
require_relative "fiber_runner"

module Carat
  module Drivers
    # A socket as a channel of framed messages for the tasks of the fiber
    # runner, the probe for a debugger's channel: the frames are the
    # language server's (headers, then Content-Length bytes of body), cut by
    # RpcFramer. A read parks the task on the runner's wait_readable until
    # the socket can be read, and a write that would block parks on the
    # runner's wait_writable and tries again, so neither stops the editor
    # thread. Called only from tasks of the runner, on the editor thread. What
    # the peer sends is untrusted: a header or body over the framer's limits
    # refuses the stream.
    class SocketChannel
      # The most bytes one read takes from the socket.
      READ_CHUNK = 16384

      # @rbs @runner: FiberRunner
      # @rbs @io: IO
      # @rbs @framer: Domain::RpcFramer
      # @rbs @ended: bool

      #: (runner: FiberRunner, io: IO) -> void
      def initialize(runner:, io:)
        @runner = runner
        @io = io
        @framer = Domain::RpcFramer.new
        @ended = false
      end

      # Whether the peer broke a frame limit; nothing more is read.
      #: () -> bool
      def refused?
        @framer.refused?
      end

      # The next whole body, parked while the socket has no more to give, or
      # nil at the end of file, on a refused stream, or on a socket that
      # cannot be read.
      #: () -> String?
      def read_frame
        while true
          body = @framer.next_body
          return body.force_encoding(Encoding::UTF_8) unless body.nil?
          return nil if @ended || @framer.refused?
          chunk = read_chunk
          if chunk.nil?
            @ended = true
          elsif chunk.is_a?(String)
            @framer.feed(chunk)
          else
            @runner.wait_readable(@io)
          end
        end
      end

      # Writes the body as one frame, parking the task while the socket is
      # full. The bytes of the frame written, -1 when the socket cannot be
      # written, or is full outside a task, which cannot park.
      #: (String) -> Integer
      def write_frame(body)
        bytes = Domain::RpcFramer.frame(body)
        written = 0
        while written < bytes.bytesize
          count = write_part(bytes.byteslice(written, bytes.bytesize - written).to_s)
          return -1 if count < 0
          if count == 0
            return -1 unless @runner.in_task?
            @runner.wait_writable(@io)
          else
            written += count
          end
        end
        written
      end

      # Closes the socket; a second close changes nothing.
      #: () -> void
      def close
        @io.close unless @io.closed?
        nil
      end

      private

      # One read: the bytes, :wait_readable when none are there yet, nil at
      # the end of file or when the socket cannot be read.
      #: () -> untyped # bytes, :wait_readable, or nil
      def read_chunk
        begin
          @io.read_nonblock(READ_CHUNK, exception: false)
        rescue StandardError
          nil
        end
      end

      # One write: how many bytes went, 0 when the socket is full, -1 when
      # it cannot be written.
      #: (String) -> Integer
      def write_part(bytes)
        sent = @io.write_nonblock(bytes, exception: false)
        return sent.to_i if sent.is_a?(Integer)
        sent == :wait_writable ? 0 : -1
      rescue StandardError
        -1
      end
    end
  end
end
