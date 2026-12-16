require_relative "../domain/completion_request"
require_relative "../domain/buffer"

module Carat
  module Ports
    # Where completion candidates come from, as the core sees it. It never
    # waits: a source answers what it holds now, and a source that asks a
    # server answers that server's answer for the word, or records the
    # word in its request for the services to send and answers nothing.
    # The strings it gives are untrusted; the menu cleans them.
    class CompletionPort
      # Answers whether the source can give candidates for the buffer;
      # false lets a typed key cost nothing more.
      #: (Domain::Buffer) -> bool
      def ready?(buffer)
        raise NotImplementedError, "CompletionPort#ready?"
      end

      # Answers the Domain::CompletionList of candidates the source holds
      # for the word that starts at col on row of the buffer.
      #: (Domain::Buffer, Integer, Integer) -> Domain::CompletionList
      def candidates(buffer, row, col)
        raise NotImplementedError, "CompletionPort#candidates"
      end

      # Answers the documentation the source holds for the candidate at
      # index of list, a Domain::CompletionList it answered, "" when it
      # holds none yet; a source that asks a server records the candidate
      # as picked, for the services to resolve once the pick settles. The
      # text is untrusted markdown.
      #: (Domain::CompletionList, Integer) -> String
      def documentation(list, index)
        raise NotImplementedError, "CompletionPort#documentation"
      end

      # Answers the Domain::CompletionRequest the source shares with the
      # language services, which send its wanted word and keep the answer;
      # a source that answers at once holds one nobody fills.
      #: () -> Domain::CompletionRequest
      def shared_request
        raise NotImplementedError, "CompletionPort#shared_request"
      end
    end
  end
end
