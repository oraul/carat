require_relative "language_session"
require_relative "../domain/definition_request"
require_relative "../domain/json"
require_relative "../domain/mode"
require_relative "../domain/editor_state"
require_relative "../domain/file_uri"

module Carat
  module Adapters
    # The definition requests of the language gateway: the ask gd and the
    # peek key record (Domain::DefinitionRequest) is sent as
    # textDocument/definition when the layout window, its buffer, the
    # cursor, and normal mode are still where it was made and the
    # buffer's server advertised definitionProvider; one request in
    # flight, cancelled by a newer ask or when unanswered
    # LanguageSession::ANSWER_LIMIT seconds after it was sent. Only an
    # answer to the latest ask is read, its file targets percent decoded
    # (Domain::FileUri), bounded, untrusted, and marked arrived.
    class DefinitionClient
      # Adds one Location or LocationLink whose URI is a file's and whose
      # start is two non-negative integers; anything else is skipped.
      #: (Domain::DefinitionRequest, untyped) -> void # a JSON value of a language server's message is mixed
      def self.add_target(ask, item)
        return nil unless item.is_a?(Hash)
        uri = Json.field(item, "targetUri")
        range = Json.field(item, "targetSelectionRange")
        unless uri.is_a?(String)
          uri = Json.field(item, "uri")
          range = Json.field(item, "range")
        end
        return nil unless uri.is_a?(String) && range.is_a?(Hash)
        start = Json.field(range, "start")
        return nil unless start.is_a?(Hash)
        line = Json.field(start, "line")
        character = Json.field(start, "character")
        return nil unless line.is_a?(Integer) && character.is_a?(Integer) && line.to_i >= 0 && character.to_i >= 0
        path = Domain::FileUri.path_of(uri.to_s)
        ask.add_target(path, line.to_i, character.to_i) unless path.empty?
        nil
      end

      # Keeps the file targets of a definition answer, a Location, a list
      # of Locations, or a list of LocationLinks, at most
      # DefinitionRequest::LIMIT, marked arrived; an error, a null, or an
      # answer to an ask a newer one replaced keeps none, the stale one
      # unmarked.
      #: (Domain::DefinitionRequest, untyped) -> void # a JSON value of a language server's message is mixed
      def self.keep_definition(ask, result)
        ask.sent_id = 0
        return nil unless ask.sent == ask.want
        ask.clear_targets
        if result.is_a?(Array)
          i = 0
          while i < result.length && i < Domain::DefinitionRequest::LIMIT * 4 && ask.target_count < Domain::DefinitionRequest::LIMIT
            add_target(ask, Json.element(result, i))
            i += 1
          end
        else
          add_target(ask, result)
        end
        ask.arrived = true
        nil
      end

      # @rbs @session: LanguageSession
      # @rbs @clock: Ports::ClockPort
      # @rbs @definition: Domain::DefinitionRequest

      #: (session: LanguageSession) -> void
      def initialize(session:)
        @session = session
        @clock = session.clock
        @definition = session.definition
      end

      # Sends the definition ask once it is due; see send_definition.
      #: (Domain::EditorState) -> void
      def poll(state)
        send_definition(state)
      end

      # Whether a definition ask is not yet sent or a request is in flight.
      #: () -> bool
      def waiting?
        @definition.waiting?
      end

      # Notes the language of a server whose capabilities offer definition.
      #: (Domain::LanguageServer, untyped) -> void # a JSON value of a language server's message is mixed
      def offer(server, caps)
        defines = Json.field(caps, "definitionProvider")
        @definition.languages << server.language if (defines == true || defines.is_a?(Hash)) && !@definition.offers?(server.language)
        nil
      end

      # Reads the answer to the definition request in flight, true when id is
      # that request, sent to this server's language.
      #: (Domain::LanguageServer, untyped, untyped) -> bool # a JSON value of a language server's message is mixed
      def settled?(server, id, result)
        return false unless @definition.sent_id != 0 && id == @definition.sent_id && server.language == @definition.language
        DefinitionClient.keep_definition(@definition, result)
        true
      end

      private

      # Sends the latest definition ask once, when the layout window, its
      # buffer, the cursor, and normal mode are still where it was made and
      # the buffer's server offers definitions; a newer ask cancels the
      # request in flight, and so does an answer overdue.
      #: (Domain::EditorState) -> void
      def send_definition(state)
        ask = @definition
        return unless ask.waiting?
        if ask.sent_id != 0
          if ask.sent == ask.want
            cancel_definition if @clock.now > ask.deadline
            return
          end
          cancel_definition
        end
        return if ask.sent == ask.want
        ask.sent = ask.want
        window = state.tab.layout_window
        buffer = window.buffer
        cursor = window.cursor
        return unless state.mode == Domain::Mode::NORMAL && ask.at?(window.id, buffer.id, cursor.row, cursor.col)
        server = @session.opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.offers?(server.language) || path.empty?
        params = @session.position_params(path, cursor.row, buffer.line(cursor.row)[0, cursor.col].to_s)
        ask.language = server.language
        ask.deadline = @clock.now + LanguageSession::ANSWER_LIMIT
        ask.sent_id = @session.request(server, "textDocument/definition", params)
      end

      # Cancels the definition request in flight, whose answer is then
      # dropped.
      #: () -> void
      def cancel_definition
        ask = @definition
        ask.sent_id = @session.cancel_request(ask.language, ask.sent_id)
      end

    end
  end
end
