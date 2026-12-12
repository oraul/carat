require_relative "language_session"
require_relative "../domain/signature_request"
require_relative "../domain/json"
require_relative "../domain/mode"
require_relative "../domain/utf8"
require_relative "../domain/editor_state"

module Carat
  module Adapters
    # The signature requests of the language gateway: the ask insert mode
    # records while it follows a call (Domain::SignatureRequest) is sent as
    # textDocument/signatureHelp once no newer ask was recorded for
    # LanguageSession::DEBOUNCE seconds, when the cursor is still where it
    # was asked and the server advertised signatureHelpProvider; one
    # request in flight, cancelled by a newer ask or when unanswered
    # LanguageSession::ANSWER_LIMIT seconds after it was sent. An answer
    # is read only for the request in flight and only when no newer ask
    # was recorded since it was sent, its active signature cut around its
    # active parameter and kept cleaned and bounded, and marked arrived.
    class SignatureClient
      # The value as an index into a list of count items, -1 when it is
      # no integer within the list.
      #: (untyped, Integer) -> Integer # a JSON value of a language server's message is mixed
      def self.index_in(value, count)
        return -1 unless value.is_a?(Integer)
        number = value.to_i
        number >= 0 && number < count ? number : -1
      end

      # The byte offset of the string label of parameter index in the
      # signature's text, searched after the opening parenthesis and after
      # the labels of the parameters before it, so a parameter named like
      # the method or like an earlier one is found in its own place; -1
      # when it is not there.
      #: (String, untyped, Integer, String) -> Integer # a JSON value of a language server's message is mixed
      def self.label_offset(text, parameters, index, label)
        open = text.byteindex("(")
        from = open.nil? ? 0 : open.to_i + 1
        k = 0
        while k < index
          earlier = Json.field(Json.element(parameters, k), "label")
          if earlier.is_a?(String) && !earlier.to_s.empty? && from <= text.bytesize
            at = text.byteindex(earlier.to_s, Domain::Utf8.boundary(text, from))
            from = at.to_i + earlier.to_s.bytesize unless at.nil?
          end
          k += 1
        end
        return -1 if from > text.bytesize
        found = text.byteindex(label, Domain::Utf8.boundary(text, from))
        found.nil? ? -1 : found.to_i
      end

      # Keeps the signature answer for the request in flight, unless a
      # newer ask was recorded after it was sent: the active signature's
      # label cut around its active parameter, "" for an error, null, or
      # no signature, marked arrived.
      #: (Domain::SignatureRequest, untyped) -> void # a JSON value of a language server's message is mixed
      def self.keep_signature(ask, result)
        ask.sent_id = 0
        return nil if ask.sent != ask.want
        signatures = Json.field(result, "signatures")
        unless signatures.is_a?(Array) && !signatures.empty?
          ask.keep("", "", "")
          return nil
        end
        active = index_in(Json.field(result, "activeSignature"), signatures.length)
        chosen = Json.element(signatures, active < 0 ? 0 : active)
        label = Json.field(chosen, "label")
        unless label.is_a?(String)
          ask.keep("", "", "")
          return nil
        end
        text = label.to_s
        parameters = Json.field(chosen, "parameters")
        count = parameters.is_a?(Array) ? parameters.length : 0
        wanted = chosen.key?("activeParameter") ? Json.field(chosen, "activeParameter") : Json.field(result, "activeParameter")
        index = index_in(wanted.nil? ? 0 : wanted, count)
        part = index < 0 ? nil : Json.element(parameters, index)
        part = Json.field(part, "label") if part.is_a?(Hash)
        from = -1
        to = -1
        if part.is_a?(String) && !part.to_s.empty?
          found = label_offset(text, parameters, index, part.to_s)
          if found >= 0
            from = found
            to = from + part.to_s.bytesize
          end
        elsif part.is_a?(Array) && part.length == 2
          first = Json.element(part, 0)
          last = Json.element(part, 1)
          if first.is_a?(Integer) && last.is_a?(Integer)
            from = Domain::Utf8.offset_of_units(text, first.to_i)
            to = Domain::Utf8.offset_of_units(text, last.to_i)
            from = -1 if to < from
          end
        end
        if from < 0 || to < 0
          ask.keep(text, "", "")
        else
          ask.keep(text.byteslice(0, from).to_s, text.byteslice(from, to - from).to_s, text.byteslice(to, text.bytesize - to).to_s)
        end
        nil
      end

      # @rbs @session: LanguageSession
      # @rbs @clock: Ports::ClockPort
      # @rbs @signature: Domain::SignatureRequest

      #: (session: LanguageSession) -> void
      def initialize(session:)
        @session = session
        @clock = session.clock
        @signature = session.signature
      end

      # Sends the signature help ask once it is due; see send_signature.
      #: (Domain::EditorState) -> void
      def poll(state)
        send_signature(state)
      end

      # Whether a signature help ask is not yet sent or a request is in flight.
      #: () -> bool
      def waiting?
        @signature.waiting?
      end

      # Notes the language of a server whose capabilities offer signature help.
      #: (Domain::LanguageServer, untyped) -> void # a JSON value of a language server's message is mixed
      def offer(server, caps)
        helps = Json.field(caps, "signatureHelpProvider")
        @signature.languages << server.language if helps.is_a?(Hash) && !@signature.helps?(server.language)
        nil
      end

      # Reads the answer to the signature help request in flight, true when id
      # is that request, sent to this server's language.
      #: (Domain::LanguageServer, untyped, untyped) -> bool # a JSON value of a language server's message is mixed
      def settled?(server, id, result)
        return false unless @signature.sent_id != 0 && id == @signature.sent_id && server.language == @signature.language
        SignatureClient.keep_signature(@signature, result)
        true
      end

      private

      # Sends the latest signature ask once no newer ask was recorded for
      # LanguageSession::DEBOUNCE seconds, when insert mode, the layout window,
      # its buffer, the row, and the cursor column are still where it was asked
      # and the buffer's server gives signature help; a newer ask cancels the
      # request in flight, a stopped one is handled at once, and an answer
      # overdue is cancelled at its deadline.
      #: (Domain::EditorState) -> void
      def send_signature(state)
        ask = @signature
        return unless ask.waiting?
        now = @clock.now
        if ask.want != ask.seen
          ask.seen = ask.want
          ask.due = now + LanguageSession::DEBOUNCE
          cancel_signature
          ask.sent = ask.want unless ask.active?
          return
        end
        if ask.sent_id != 0
          cancel_signature if now > ask.deadline
          return
        end
        return if now < ask.due
        ask.sent = ask.want
        window = state.tab.layout_window
        buffer = window.buffer
        cursor = window.cursor
        return unless state.mode == Domain::Mode::INSERT && ask.at?(window.id, buffer.id, cursor.row, cursor.col)
        server = @session.opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.helps?(server.language) || path.empty?
        params = @session.position_params(path, cursor.row, buffer.line(cursor.row)[0, cursor.col].to_s)
        ask.language = server.language
        ask.deadline = now + LanguageSession::ANSWER_LIMIT
        ask.sent_id = @session.request(server, "textDocument/signatureHelp", params)
      end

      # Cancels the signature request in flight, whose answer is then
      # dropped.
      #: () -> void
      def cancel_signature
        ask = @signature
        ask.sent_id = @session.cancel_request(ask.language, ask.sent_id)
      end

    end
  end
end
