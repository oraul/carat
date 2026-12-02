module Carat
  module Domain
    # What owns a program job: it hears each line of the job's output, in
    # order, as it is read, and, once, how the job ended. Both are called
    # on the editor thread, between keys. A line is raw text of at most
    # 64 KiB, with its control characters, so the owner cleans it before it
    # draws it. A subclass keeps what it needs in its own instance
    # variables.
    class JobListener
      # Takes one line of output, without its line break.
      # @rbs text: String
      def line(text)
      end

      # Takes the end of the job: the exit status, 128 and the signal's
      # number for a child a signal ended, or -1 when it never started, and
      # the reason it did not start ("" when it did).
      # @rbs status: Integer
      # @rbs failure: String
      def ended(status, failure)
      end
    end
  end
end
