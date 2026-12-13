require_relative "../ports/process_port"
require_relative "../ports/message_queue_port"
require_relative "../domain/rpc_framer"
require_relative "../domain/service_message"

module Carat
  module Drivers
    # Starts language servers with Process.spawn, stdin and stdout on
    # IO.pipe pairs and stderr on the null device, and runs these threads,
    # the only ones Carat starts, in three kinds. Two per language server
    # child: a reader that frames the child's output with
    # Domain::RpcFramer and pushes each body on the message queue, then
    # "exit" at the end of the output or "overflow" when the framer
    # refuses it; and a writer that takes queued bytes off an outbox, so
    # a child that stops reading never blocks the editor thread, and
    # closes the outbox when a write fails, after which write answers
    # false. The third kind is one escalate thread per cancelled job, which
    # waits for the child's reaping at most STOP_SECONDS and then kills it.
    # The Process.detach waiters are Ruby's own threads, one per child that
    # stop, capture, end_capture, or begin_job hands to
    # Process.detach, each reaping its child and keeping its exit status.
    # stop signals TERM to the child's own pid, then
    # Process.detach reaps it (Spinel compiles no Process.wait(pid) or
    # WNOHANG); a child that has not ended STOP_SECONDS later, one that
    # ignores both its end of input and TERM, is killed, so it never
    # outlives the editor. The constructor traps PIPE so a write to a
    # child that ended answers EPIPE, which write_bytes rescues, instead
    # of ending Carat at the default action: stop TERMs a child its
    # writer may still be writing to. A handler, unlike IGNORE, resets to the default in
    # the spawned children, so their own writes to a closed pipe still end
    # them. capture runs a short command on the
    # editor thread instead: the same spawn without a shell, its output read
    # with IO.select until it ends, CAPTURE_LIMIT bytes are kept, or
    # CAPTURE_SECONDS pass, when the child is killed and timed_out? says
    # so until the next capture. begin_capture starts the same child for a
    # task that reads its output on the async port, and end_capture closes
    # that output and reaps the child, killed first when asked. begin_job
    # starts a child with no deadline, its output and error output on one
    # pipe, job_status reads its exit status, and end_job closes the output,
    # a cancelled child getting TERM and KILL STOP_SECONDS later.
    class ProcessRunner < Ports::ProcessPort
      READ_SIZE = 65_536
      CAPTURE_LIMIT = 65_536
      CAPTURE_SECONDS = 2.0
      # How long stop waits for a child to end on TERM before KILL.
      STOP_SECONDS = 0.5

      # @rbs @messages: Ports::MessageQueuePort
      # @rbs @pids: Array[Integer]
      # @rbs @outboxes: Array[untyped] # an outbox holds strings and the nil that ends it
      # @rbs @open: Array[bool]
      # @rbs @timed_out: bool
      # @rbs @outputs: Array[IO]
      # @rbs @children: Array[Integer]
      # @rbs @job_outputs: Array[IO]
      # @rbs @job_pids: Array[Integer]
      # @rbs @job_waiters: Array[Thread]

      #: (messages: Ports::MessageQueuePort) -> void
      def initialize(messages:)
        @messages = messages
        @pids = []
        @outboxes = []
        @open = []
        @timed_out = false
        @outputs = []
        @children = []
        @job_outputs = []
        @job_pids = []
        @job_waiters = []
        Signal.trap("PIPE") { nil }
      end

      # Starts the command; its handle is its place in the lists plus one.
      #: (Array[String]) -> Integer
      def spawn(argv)
        return 0 if argv.empty?
        input_read, input_write = IO.pipe
        output_read, output_write = IO.pipe
        pid = start(argv, input_read, output_write)
        input_read.close
        output_write.close
        if pid == 0
          input_write.close
          output_read.close
          return 0
        end
        outbox = Queue.new
        @pids << pid
        @outboxes << outbox
        @open << true
        handle = @pids.length
        read_output(handle, output_read)
        write_input(input_write, outbox)
        handle
      end

      # @rbs handle: Integer
      # @rbs bytes: String
      def write(handle, bytes)
        return false unless open?(handle)
        post(handle, bytes)
      end

      # Closes the child's input once its queue is written and ends the
      # child itself: TERM goes to its own pid, never a group, before the
      # detach reaps it, so the number cannot yet belong to another
      # process. KILL follows when the detach thread has not reaped it
      # STOP_SECONDS later and is still waiting just before the signal;
      # the one window left is the child being reaped, and its number
      # taken again, between that last look and the signal. A closed
      # handle is never signalled again.
      #: (Integer) -> void
      def stop(handle)
        return unless open?(handle)
        pid = @pids[handle - 1]
        @open[handle - 1] = false
        post(handle, nil)
        terminate(pid)
        waiter = Process.detach(pid)
        kill(pid) if waiter.join(STOP_SECONDS).nil? && waiter.alive?
      end

      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def capture(argv, environment)
        @timed_out = false
        return nil if argv.empty?
        output_read, output_write = IO.pipe
        pid = start_quiet(argv, environment, output_write)
        output_write.close
        if pid == 0
          output_read.close
          return nil
        end
        text = collect(output_read, Process.clock_gettime(Process::CLOCK_MONOTONIC) + CAPTURE_SECONDS)
        output_read.close
        if text.nil?
          kill(pid)
          @timed_out = true
        end
        Process.detach(pid)
        text
      end

      # The read end of the child's output, which the task reads without
      # blocking, or nil when the command cannot start.
      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def begin_capture(argv, environment)
        return nil if argv.empty?
        output_read, output_write = IO.pipe
        pid = start_quiet(argv, environment, output_write)
        output_write.close
        if pid == 0
          output_read.close
          return nil
        end
        @outputs << output_read
        @children << pid
        output_read
      end

      # Closes the output and reaps its child, killed first when asked.
      # @rbs output: IO
      # @rbs kill: bool
      def end_capture(output, kill)
        at = 0
        at += 1 while at < @outputs.length && !@outputs[at].equal?(output)
        return if at >= @outputs.length
        pid = @children[at]
        @outputs.delete_at(at)
        @children.delete_at(at)
        output.close unless output.closed?
        kill(pid) if kill
        Process.detach(pid)
        nil
      end

      # The read end of the output, standard and error together, of a child
      # started as a job, which a task reads without blocking, or nil when
      # the command cannot start. Process.detach reaps the child when it
      # ends and keeps its status for job_status.
      # @rbs argv: Array[String]
      # @rbs environment: Hash[String, String]
      def begin_job(argv, environment)
        return nil if argv.empty?
        output_read, output_write = IO.pipe
        pid = start_merged(argv, environment, output_write)
        output_write.close
        if pid == 0
          output_read.close
          return nil
        end
        @job_outputs << output_read
        @job_pids << pid
        @job_waiters << Process.detach(pid)
        output_read
      end

      # The child's exit status, 128 and the signal's number when a signal
      # ended it, -1 while it runs.
      # @rbs output: IO
      def job_status(output)
        at = job_at(output)
        return -1 if at < 0
        waiter = waiter_at(at)
        return -1 if waiter.alive?
        status = waiter.value
        return 128 + status.termsig.to_i if status.signaled?
        status.exitstatus.to_i
      end

      # Closes the output and forgets the job. A cancelled job that still
      # runs gets TERM at once and, from a thread that waits for its reaping
      # at most STOP_SECONDS, KILL, so the editor thread never waits.
      # @rbs output: IO
      # @rbs cancel: bool
      def end_job(output, cancel)
        at = job_at(output)
        return if at < 0
        pid = @job_pids[at]
        waiter = waiter_at(at)
        @job_outputs.delete_at(at)
        @job_pids.delete_at(at)
        @job_waiters.delete_at(at)
        output.close unless output.closed?
        return unless cancel && waiter.alive?
        terminate(pid)
        Thread.new { escalate(pid, waiter) }
        nil
      end

      # Whether the program starts: the file a name with a slash gives is an
      # executable file, any other name has an absolute PATH entry holding an
      # executable file of it (program_path); a bool.
      # @rbs name: String
      def installed?(name)
        return File.file?(name) && File.executable?(name) if name.include?("/")
        !program_path(name).empty?
      end

      # Whether the last capture was killed at the deadline; a bool.
      # @rbs skip
      def timed_out?
        @timed_out
      end

      private

      # The place of the job's output in the lists, -1 when it is none.
      #: (IO) -> Integer
      def job_at(output)
        at = 0
        while at < @job_outputs.length
          return at if @job_outputs[at].equal?(output)
          at += 1
        end
        -1
      end

      # The thread that reaps the job at a place of the lists.
      #: (Integer) -> Thread
      def waiter_at(at)
        @job_waiters[at]
      end

      # The thread of a cancelled job: KILL when the child has not ended
      # STOP_SECONDS after its TERM, the same window stop leaves.
      #: (Integer, Thread) -> void
      def escalate(pid, waiter)
        kill(pid) if waiter.join(STOP_SECONDS).nil? && waiter.alive?
      end

      # The variables a child's environment is changed by: each as given,
      # and a name that starts with a minus (Ports::ProcessPort) removed
      # from the environment the child inherits, as a nil value does for
      # Process.spawn.
      #: (Hash[String, String]) -> Hash[String, untyped] # a nil value unsets a variable, the others are strings
      def child_environment(environment)
        changed = {}
        environment.each do |name, value|
          if name.start_with?("-")
            changed[name.byteslice(1, name.bytesize - 1).to_s] = nil
          else
            changed[name] = value
          end
        end
        changed
      end

      # The child's pid with no input, its standard and error output on the
      # one pipe, the variables added to its environment, or 0 when the
      # command cannot start.
      #: (Array[String], Hash[String, String], IO) -> Integer
      def start_merged(argv, environment, output)
        program = program_path(argv[0])
        return 0 if program.empty?
        Process.spawn(child_environment(environment), [program, program], *argv.drop(1), in: File::NULL, out: output, err: output)
      rescue SystemCallError
        0
      end

      # The child's pid with no input and no error output, the variables
      # added to its environment, or 0 when the command cannot start.
      #: (Array[String], Hash[String, String], IO) -> Integer
      def start_quiet(argv, environment, output)
        program = program_path(argv[0])
        return 0 if program.empty?
        Process.spawn(child_environment(environment), [program, program], *argv.drop(1), in: File::NULL, out: output, err: File::NULL)
      rescue SystemCallError
        0
      end

      # The absolute path of the first executable file the name has in a
      # directory of the PATH that is itself absolute, "" when there is
      # none. Process.spawn searches every entry, a relative or empty one
      # being the working directory, which is a project's, so a project's
      # own git or ruby-lsp would run; a name with a slash is used as given.
      #: (String) -> String
      def program_path(name)
        return name if name.include?("/")
        ENV["PATH"].to_s.split(":").each do |directory|
          next unless directory.start_with?("/")
          candidate = "#{directory}/#{name}"
          return candidate if File.file?(candidate) && File.executable?(candidate)
        end
        ""
      end

      # The output until it ends, at most CAPTURE_LIMIT bytes of it cut
      # before a character, or nil when the deadline passes first. It
      # reads past the limit so the byte at the limit shows whether the
      # cut splits a character.
      #: (IO, Float) -> String?
      def collect(output, deadline)
        text = +""
        while text.bytesize <= CAPTURE_LIMIT
          left = deadline - Process.clock_gettime(Process::CLOCK_MONOTONIC)
          return nil if left <= 0
          ready = IO.select([output], nil, nil, left)
          return nil if ready.nil?
          chunk = read_chunk(output)
          break if chunk.nil?
          text << chunk
        end
        text.bytesize > CAPTURE_LIMIT ? text.byteslice(0, cut_point(text)).to_s : text
      end

      # The byte offset at or below CAPTURE_LIMIT where text can be cut
      # without splitting a UTF-8 character: back past the continuation
      # bytes (0x80 to 0xBF) at the limit, at most three, the most a
      # character holds after its lead byte, so a cut of valid text stays
      # valid and a cut of other bytes stays near the limit.
      #: (String) -> Integer
      def cut_point(text)
        at = CAPTURE_LIMIT
        steps = 0
        while steps < 3 && at > 0 && (text.getbyte(at).to_i & 0xC0) == 0x80
          at -= 1
          steps += 1
        end
        at
      end

      #: (Integer) -> void
      def kill(pid)
        Process.kill("KILL", pid)
      rescue SystemCallError
        nil
      end

      # Asks a child to end; a pid of 0 or below, which names a group, is
      # never signalled, and a child already gone is ignored.
      #: (Integer) -> void
      def terminate(pid)
        return if pid <= 0
        Process.kill("TERM", pid)
      rescue SystemCallError
        nil
      end

      #: (Integer) -> bool
      def open?(handle)
        handle > 0 && handle <= @open.length && @open[handle - 1]
      end

      # The child's pid, or 0 when the command cannot start.
      #: (Array[String], IO, IO) -> Integer
      def start(argv, input, output)
        program = program_path(argv[0])
        return 0 if program.empty?
        Process.spawn([program, program], *argv.drop(1), in: input, out: output, err: File::NULL)
      rescue SystemCallError
        0
      end

      #: (Integer, IO) -> void
      def read_output(handle, output)
        Thread.new { pump(handle, output) }
      end

      # The queue is the spawning thread's own local, handed to the writer
      # thread through the block: the thread never reads @outboxes, which
      # spawn appends to. Spinel pins no Queue type, so the parameter is
      # inferred from that one call.
      # @rbs skip
      def write_input(input, outbox)
        Thread.new { drain(input, outbox) }
      end

      # The reader thread: frames the output until it ends or is refused.
      #: (Integer, IO) -> void
      def pump(handle, output)
        framer = Domain::RpcFramer.new
        kind = "exit"
        while true
          chunk = read_chunk(output)
          break if chunk.nil?
          framer.feed(chunk)
          body = framer.next_body
          until body.nil?
            @messages.push(Domain::ServiceMessage.new(handle: handle, kind: "body", text: body))
            body = framer.next_body
          end
          if framer.refused?
            kind = "overflow"
            break
          end
        end
        output.close
        @messages.push(Domain::ServiceMessage.new(handle: handle, kind: kind, text: ""))
        nil
      end

      # The next bytes of the output as UTF-8, or nil at its end.
      #: (IO) -> String?
      def read_chunk(output)
        output.readpartial(READ_SIZE).force_encoding(Encoding::UTF_8)
      rescue EOFError, IOError, SystemCallError
        nil
      end

      # Queues bytes, or the nil that ends the writer, on an outbox;
      # false when the writer closed it after a failed write.
      #: (Integer, String?) -> bool
      def post(handle, bytes)
        outbox = @outboxes[handle - 1]
        return false if outbox.closed?
        outbox.push(bytes)
        true
      rescue ClosedQueueError
        false
      end

      # The writer thread: writes the outbox until a nil or a broken pipe,
      # then closes the child's input; a broken pipe closes the outbox
      # too, so write answers false from then on.
      # @rbs skip
      def drain(input, outbox)
        while true
          item = outbox.pop
          break if item.nil?
          next if write_bytes(input, item.to_s)
          outbox.close
          break
        end
        input.close
        nil
      end

      #: (IO, String) -> bool
      def write_bytes(input, bytes)
        input.write(bytes)
        input.flush
        true
      rescue IOError, SystemCallError
        false
      end
    end
  end
end
