require_relative "language_session"
require_relative "symbol_outline"
require_relative "../domain/symbol_request"
require_relative "../domain/json"
require_relative "../domain/editor_state"

module Carat
  module Adapters
    # The symbol requests of the language gateway: while a winbar shows,
    # the layout window's buffer is sent as textDocument/documentSymbol
    # once per text when its server advertised documentSymbolProvider
    # (Domain::SymbolRequest); one request in flight, cancelled when
    # unanswered LanguageSession::ANSWER_LIMIT seconds after it was sent.
    # Only its answer is read, by SymbolOutline.
    class SymbolClient
      # @rbs @session: LanguageSession
      # @rbs @clock: Ports::ClockPort
      # @rbs @symbols: Domain::SymbolRequest

      #: (session: LanguageSession) -> void
      def initialize(session:)
        @session = session
        @clock = session.clock
        @symbols = session.symbols
      end

      # Sends the document symbols ask once it is due; see send_symbols.
      #: (Domain::EditorState) -> void
      def poll(state)
        send_symbols(state)
      end

      # Whether a document symbols ask is not yet sent or a request is in
      # flight.
      #: () -> bool
      def waiting?
        @symbols.waiting?
      end

      # Notes the language of a server whose capabilities offer document
      # symbols.
      #: (Domain::LanguageServer, untyped) -> void # a JSON value of a language server's message is mixed
      def offer(server, caps)
        outlines = Json.field(caps, "documentSymbolProvider")
        @symbols.languages << server.language if (outlines == true || outlines.is_a?(Hash)) && !@symbols.offers?(server.language)
      end

      # Reads the answer to the document symbols request in flight, true when id
      # is that request, sent to this server's language.
      #: (Domain::LanguageServer, untyped, untyped) -> bool # a JSON value of a language server's message is mixed
      def settled?(server, id, result)
        return false unless @symbols.sent_id != 0 && id == @symbols.sent_id && server.language == @symbols.language
        outlined(result)
        true
      end

      private

      # Asks for the symbols of the layout window's buffer while a winbar
      # shows, once per text, when its running server offers them: a
      # request in flight is only cancelled at its deadline, so a text
      # changed meanwhile is asked at the next tick after the answer.
      #: (Domain::EditorState) -> void
      def send_symbols(state)
        ask = @symbols
        if ask.sent_id != 0
          cancel_symbols if @clock.now > ask.deadline
          return
        end
        tab = state.tab
        return unless tab.winbar?(state.options.breadcrumbs) && tab.layout_window.winbar
        buffer = tab.layout_window.buffer
        return if ask.asked?(buffer.id, buffer.changes, buffer.closed_count)
        server = @session.opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.offers?(server.language) || path.empty?
        ask.ask(buffer.id, buffer.changes, buffer.closed_count)
        ask.language = server.language
        ask.deadline = @clock.now + LanguageSession::ANSWER_LIMIT
        ask.sent_id = @session.request(server, "textDocument/documentSymbol", { "textDocument" => { "uri" => @session.uri_of(path) } })
      end

      # Cancels the symbol request in flight, whose answer is then dropped.
      #: () -> void
      def cancel_symbols
        ask = @symbols
        ask.sent_id = @session.cancel_request(ask.language, ask.sent_id)
      end

      # Keeps the symbols of the answer for the buffer asked.
      #: (untyped) -> void # a JSON value of a language server's message is mixed
      def outlined(result)
        @symbols.sent_id = 0
        SymbolOutline.read(result, @symbols)
      end
    end
  end
end
