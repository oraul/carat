require_relative "language_session"
require_relative "../domain/completion_request"
require_relative "../domain/completion_list"
require_relative "../domain/completion_item"
require_relative "../domain/completion_docs"
require_relative "../domain/fuzzy_match"
require_relative "../domain/markdown_text"
require_relative "../domain/json"
require_relative "../domain/mode"
require_relative "../domain/utf8"
require_relative "../domain/editor_state"

module Carat
  module Adapters
    # The completion requests of the language gateway: the wanted word of
    # the completion source (Domain::CompletionRequest) is sent as
    # textDocument/completion once no other word was wanted for
    # LanguageSession::DEBOUNCE seconds, after the document sync; a
    # request for a word no longer wanted, or unanswered
    # LanguageSession::ANSWER_LIMIT seconds past its deadline, is
    # cancelled, and an answer to no request in flight is dropped. An
    # answer is bounded and cleaned (at most CompletionList::LIMIT items
    # through CompletionItem.from_source) and marked arrived for the
    # popup; the server's items are kept beside it, and so is each item's
    # documentation (Domain::CompletionDocs), cut to
    # MarkdownText::RAW_LIMIT bytes, untrusted. The candidate the popup
    # picks is sent as completionItem/resolve once no other was picked
    # for LanguageSession::SETTLE seconds, when its server resolves.
    class CompletionClient
      # The menu kind of each LSP CompletionItemKind, by number: interface,
      # enum, and struct read as class; value and enum member as constant.
      KIND_NAMES = ["text", "text", "method", "function", "constructor", "field", "variable", "class", "class", "module", "property", "text", "constant", "class", "keyword", "snippet", "text", "text", "text", "text", "constant", "constant", "class", "text", "text", "text"]

      # @rbs @session: LanguageSession
      # @rbs @clock: Ports::ClockPort
      # @rbs @completion: Domain::CompletionRequest
      # @rbs @items: Array[untyped] # program objects behind a typed reader

      #: (session: LanguageSession) -> void
      def initialize(session:)
        @session = session
        @clock = session.clock
        @completion = session.completion
        @items = []
      end

      # Sends the wanted word's completion request and the picked
      # candidate's resolve once they are due; see complete and resolve.
      #: (Domain::EditorState) -> void
      def poll(state)
        complete(state)
        resolve
      end

      # Whether a wanted completion or a picked candidate's documentation
      # is not yet sent, or a request of either is in flight.
      #: () -> bool
      def waiting?
        @completion.waiting? || @completion.docs.waiting?
      end

      # Notes the language of a server whose capabilities offer
      # completion, and whether it resolves a candidate's documentation.
      #: (Domain::LanguageServer, untyped) -> void # a JSON value of a language server's message is mixed
      def offer(server, caps)
        provider = Json.field(caps, "completionProvider")
        @completion.languages << server.language if provider.is_a?(Hash) && !@completion.completes?(server.language)
        @completion.resolvers << server.language if provider.is_a?(Hash) && Json.field(provider, "resolveProvider") == true && !@completion.resolvers.include?(server.language)
        nil
      end

      private

      # The new text of a text edit whose range (or whose insert range,
      # under an insert and replace edit) starts at the line and unit
      # given, nil for any other edit.
      #: (untyped, Integer, Integer) -> untyped # a JSON value of a language server's message is mixed
      def edit_text(edit, row, units)
        return nil unless edit.is_a?(Hash)
        range = Json.field(edit, "range")
        range = Json.field(edit, "insert") unless range.is_a?(Hash)
        return nil unless range.is_a?(Hash)
        start = Json.field(range, "start")
        return nil unless start.is_a?(Hash)
        line = Json.field(start, "line")
        character = Json.field(start, "character")
        return nil unless line.is_a?(Integer) && character.is_a?(Integer) && line.to_i == row && character.to_i == units
        Json.field(edit, "newText")
      end

      # A completion item as a candidate, nil without a string label. Its
      # text is its text edit's new text only when the edit's range starts
      # where the word on row starts, at UTF-16 unit units, else its
      # insert text, else its label.
      #: (untyped, Integer, Integer) -> Domain::CompletionItem? # a JSON value of a language server's message is mixed
      def candidate_of(item, row, units)
        return nil unless item.is_a?(Hash)
        label = Json.field(item, "label")
        return nil unless label.is_a?(String)
        number = Json.field(item, "kind")
        kind = number.is_a?(Integer) && number.to_i > 0 && number.to_i < KIND_NAMES.length ? KIND_NAMES[number.to_i].to_s : "text"
        detail = Json.field(item, "detail")
        text = edit_text(Json.field(item, "textEdit"), row, units)
        text = Json.field(item, "insertText") unless text.is_a?(String)
        Domain::CompletionItem.from_source(label.to_s, kind, detail.is_a?(String) ? detail.to_s : "", text.is_a?(String) ? text.to_s : "")
      end

      # The documentation of a server's item: a string or a markup
      # content's value, cut to MarkdownText::RAW_LIMIT bytes; "" for none.
      #: (untyped) -> String # a JSON value of a language server's message is mixed
      def document_of(item)
        return "" unless item.is_a?(Hash)
        value = Json.field(item, "documentation")
        value = Json.field(value, "value") if value.is_a?(Hash)
        return "" unless value.is_a?(String)
        text = value.to_s
        Domain::Utf8.cut(text, Domain::MarkdownText::RAW_LIMIT)
      end

      # Keeps a completion answer for the word it was sent for: at most
      # CompletionList::LIMIT items with a string label, each cleaned and
      # bounded, the server's item and its documentation beside each; an
      # error or another value is an empty answer. The resolve request in
      # flight is for the answer replaced, so it is cancelled.
      #: (untyped) -> void # a JSON value of a language server's message is mixed
      def completed(result)
        ask = @completion
        docs = ask.docs
        cancel_resolve
        docs.clear
        @items.clear
        resolves = @completion.resolvers.include?(ask.language)
        items = result.is_a?(Hash) ? Json.field(result, "items") : result
        list = Domain::CompletionList.new
        if items.is_a?(Array)
          items.each do |item|
            break if list.count >= Domain::CompletionList::LIMIT
            candidate = candidate_of(item, ask.row, ask.units)
            next if candidate.nil?
            list.add(candidate)
            @items << item
            text = document_of(item)
            docs.add(text, text.empty? && resolves ? Domain::CompletionDocs::TO_RESOLVE : Domain::CompletionDocs::HELD)
          end
        end
        ask.list = list
        ask.incomplete = result.is_a?(Hash) && Json.field(result, "isIncomplete") == true
        ask.answered = ask.sent
        ask.sent_id = 0
        ask.arrived = true
      end

      # Keeps the documentation of a resolve answer for the candidate it was
      # sent for, marked arrived when there is any; an error or another
      # value holds none.
      #: (untyped) -> void # a JSON value of a language server's message is mixed
      def resolved(result)
        docs = @completion.docs
        index = docs.sent_index
        docs.sent_id = 0
        docs.resolve_text(index, document_of(result))
      end

      public

      # Reads the answer to the completion request or the resolve request
      # in flight, true when id is either, sent to this server's language.
      #: (Domain::LanguageServer, untyped, untyped) -> bool # a JSON value of a language server's message is mixed
      def settled?(server, id, result)
        return false unless server.language == @completion.language
        if @completion.sent_id != 0 && id == @completion.sent_id
          completed(result)
          true
        elsif @completion.docs.sent_id != 0 && id == @completion.docs.sent_id
          resolved(result)
          true
        else
          false
        end
      end

      private

      # Sends the wanted word's completion request once no other word was wanted
      # for LanguageSession::DEBOUNCE seconds, when the current buffer, row, and
      # mode still hold the word, the cursor ends a word of at least one byte
      # that starts at the wanted column, and its server completes; a newer want
      # cancels the request in flight, and so does an answer overdue.
      #: (Domain::EditorState) -> void
      def complete(state)
        ask = @completion
        return unless ask.waiting?
        now = @clock.now
        if ask.want != ask.seen
          ask.seen = ask.want
          ask.due = now + LanguageSession::DEBOUNCE
          cancel_completion
          return
        end
        if ask.sent_id != 0
          cancel_completion if now > ask.due + LanguageSession::ANSWER_LIMIT
          return
        end
        return if now < ask.due
        ask.sent = ask.want
        buffer = state.buffer
        cursor = state.cursor
        return unless state.mode == Domain::Mode::INSERT && buffer.id == ask.buffer_id && cursor.row == ask.row && cursor.col > ask.col
        head = buffer.line(cursor.row)[0, cursor.col].to_s
        typed = Domain::FuzzyMatch.typed_before(head, head.length)
        return if typed.empty? || cursor.col - typed.length != ask.col
        server = @session.opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.completes?(server.language) || path.empty?
        params = @session.position_params(path, cursor.row, head)
        params["context"] = { "triggerKind" => 1 }
        ask.word = typed
        ask.units = Domain::Utf8.utf16_length(head[0, ask.col].to_s)
        drop_resolves unless ask.language == server.language
        ask.language = server.language
        ask.sent_id = @session.request(server, "textDocument/completion", params)
      end

      # Cancels the completion request in flight, whose answer is then
      # dropped.
      #: () -> void
      def cancel_completion
        ask = @completion
        ask.sent_id = @session.cancel_request(ask.language, ask.sent_id)
      end

      # Sends the picked candidate's completionItem/resolve once no other was
      # picked for LanguageSession::SETTLE seconds, when its documentation is
      # still to resolve, no resolve is in flight, and the answer's server runs
      # and resolves; the candidate is then asked, never sent again for this
      # answer. A request unanswered LanguageSession::ANSWER_LIMIT seconds after
      # it was sent is cancelled, whatever is picked meanwhile; a new pick waits
      # for the one in flight.
      #: () -> void
      def resolve
        docs = @completion.docs
        return unless docs.waiting?
        now = @clock.now
        cancel_resolve if docs.sent_id != 0 && now > docs.deadline
        if docs.want != docs.seen
          docs.seen = docs.want
          docs.due = now + LanguageSession::SETTLE
          return
        end
        return if docs.sent_id != 0
        return if now < docs.due
        docs.sent = docs.want
        index = docs.index
        return unless docs.to_resolve?(index) && index < @items.length
        server = @session.running_server(@completion.language)
        return if server.nil? || !@completion.resolvers.include?(server.language)
        docs.asked(index)
        docs.deadline = now + LanguageSession::ANSWER_LIMIT
        docs.sent_id = @session.request(server, "completionItem/resolve", @items[index])
      end

      # Drops what the language of the last completion answer holds, for
      # another language's request: the resolve in flight is cancelled to
      # its own server, and the items and documentation kept for the answer
      # go, so no raw item of one server is ever sent to another.
      #: () -> void
      def drop_resolves
        cancel_resolve
        @completion.docs.clear
        @items.clear
        nil
      end

      # Cancels the resolve request in flight, whose answer is then dropped.
      #: () -> void
      def cancel_resolve
        docs = @completion.docs
        docs.sent_id = @session.cancel_request(@completion.language, docs.sent_id)
      end

    end
  end
end
