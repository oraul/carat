require_relative "language_session"
require_relative "../domain/hover_request"
require_relative "../domain/markdown_text"
require_relative "../domain/control_text"
require_relative "../domain/json"
require_relative "../domain/mode"
require_relative "../domain/utf8"
require_relative "../domain/editor_state"

module Carat
  module Adapters
    # The hover requests of the language gateway: the latest hover ask K
    # records (Domain::HoverRequest) is sent as textDocument/hover when the
    # layout window, its buffer, the cursor, and normal mode are still
    # where it was made and the buffer's server advertised hoverProvider;
    # one request in flight, cancelled by a newer ask or when unanswered
    # LanguageSession::ANSWER_LIMIT seconds after it was sent. Only the
    # answer to it is read, its contents joined into one markdown text of
    # at most PART_LIMIT parts and MarkdownText::RAW_LIMIT bytes,
    # untrusted, and marked arrived.
    class HoverClient
      PART_LIMIT = 16
      NAME_LIMIT = 32

      # A plain text as a fenced block, so no markup of it is read; a line
      # of the text that would close the fence is indented out of it.
      #: (String) -> String
      def self.plain_block(text)
        out = +"```\n"
        text.split("\n").each do |line|
          out << "    " if Domain::MarkdownText.fence?(line)
          out << line << "\n"
        end
        out << "```"
        out
      end

      # One part's markdown, at most limit bytes: a string, a markup
      # content's value (a plaintext one as a fenced block, plain_block),
      # or a language and value pair as a fenced block whose language is
      # stripped of controls; "" for anything else.
      #: (untyped, Integer) -> String # a JSON value of a language server's message is mixed
      def self.markdown_of(part, limit)
        text = ""
        value = part.is_a?(Hash) ? Json.field(part, "value") : nil
        if part.is_a?(String)
          text = part.to_s
        elsif value.is_a?(String)
          text = value.to_s
          language = Json.field(part, "language")
          text = "```" + Domain::ControlText.strip(language.to_s, NAME_LIMIT) + "\n" + text + "\n```" if language.is_a?(String)
          text = plain_block(text) if !language.is_a?(String) && Json.field(part, "kind") == "plaintext"
        end
        Domain::Utf8.cut(text, limit)
      end

      # The markdown of hover contents: a markup content, a marked string,
      # or a list of at most PART_LIMIT marked strings joined by blank
      # lines, cut to MarkdownText::RAW_LIMIT bytes as it grows.
      #: (untyped) -> String # a JSON value of a language server's message is mixed
      def self.hover_text(contents)
        limit = Domain::MarkdownText::RAW_LIMIT
        return markdown_of(contents, limit) unless contents.is_a?(Array)
        out = +""
        count = contents.length
        count = PART_LIMIT if count > PART_LIMIT
        i = 0
        while i < count && out.bytesize < limit
          piece = markdown_of(Json.element(contents, i), limit - out.bytesize)
          i += 1
          next if piece.strip.empty?
          out << "\n\n" unless out.empty?
          out << piece
        end
        out.bytesize > limit ? Domain::Utf8.cut(out, limit) : out
      end

      # Keeps the hover answer's contents as one markdown text, "" for an
      # error or none, marked arrived.
      #: (Domain::HoverRequest, untyped) -> void # a JSON value of a language server's message is mixed
      def self.keep_hover(ask, result)
        ask.sent_id = 0
        ask.text = hover_text(Json.field(result, "contents"))
        ask.arrived = true
        nil
      end

      # @rbs @session: LanguageSession
      # @rbs @clock: Ports::ClockPort
      # @rbs @hover: Domain::HoverRequest

      #: (session: LanguageSession) -> void
      def initialize(session:)
        @session = session
        @clock = session.clock
        @hover = session.hover
      end

      # Sends the hover ask once it is due; see send_hover.
      #: (Domain::EditorState) -> void
      def poll(state)
        send_hover(state)
      end

      # Whether a hover ask is not yet sent or a request is in flight.
      #: () -> bool
      def waiting?
        @hover.waiting?
      end

      # Notes the language of a server whose capabilities offer hover.
      #: (Domain::LanguageServer, untyped) -> void # a JSON value of a language server's message is mixed
      def offer(server, caps)
        hovers = Json.field(caps, "hoverProvider")
        @hover.languages << server.language if (hovers == true || hovers.is_a?(Hash)) && !@hover.hovers?(server.language)
        nil
      end

      # Reads the answer to the hover request in flight, true when id is
      # that request, sent to this server's language.
      #: (Domain::LanguageServer, untyped, untyped) -> bool # a JSON value of a language server's message is mixed
      def settled?(server, id, result)
        return false unless @hover.sent_id != 0 && id == @hover.sent_id && server.language == @hover.language
        HoverClient.keep_hover(@hover, result)
        true
      end

      private

      # Sends the latest hover ask once, when the layout window, its
      # buffer, the cursor, and normal mode are still where K was typed
      # and the buffer's server hovers; a newer ask cancels the request in
      # flight, and so does an answer overdue.
      #: (Domain::EditorState) -> void
      def send_hover(state)
        ask = @hover
        return unless ask.waiting?
        if ask.sent_id != 0
          if ask.sent == ask.want
            cancel_hover if @clock.now > ask.deadline
            return
          end
          cancel_hover
        end
        ask.sent = ask.want
        window = state.tab.layout_window
        buffer = window.buffer
        cursor = window.cursor
        return unless state.mode == Domain::Mode::NORMAL && ask.at?(window.id, buffer.id, cursor.row, cursor.col)
        server = @session.opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.hovers?(server.language) || path.empty?
        params = @session.position_params(path, cursor.row, buffer.line(cursor.row)[0, cursor.col].to_s)
        ask.language = server.language
        ask.deadline = @clock.now + LanguageSession::ANSWER_LIMIT
        ask.sent_id = @session.request(server, "textDocument/hover", params)
      end

      # Cancels the hover request in flight, whose answer is then dropped.
      #: () -> void
      def cancel_hover
        ask = @hover
        ask.sent_id = @session.cancel_request(ask.language, ask.sent_id)
      end

    end
  end
end
