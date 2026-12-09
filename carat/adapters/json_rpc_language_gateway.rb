require_relative "../ports/language_service_port"
require_relative "../ports/clock_port"
require_relative "../domain/completion_request"
require_relative "../domain/hover_request"
require_relative "../domain/definition_request"
require_relative "../domain/signature_request"
require_relative "../domain/notices"
require_relative "../domain/control_text"
require_relative "../domain/symbol_request"
require_relative "symbol_outline"
require_relative "../domain/markdown_text"
require_relative "../domain/completion_list"
require_relative "../domain/completion_item"
require_relative "../domain/mode"
require_relative "../domain/fuzzy_match"
require_relative "../domain/trusted_roots"
require_relative "../domain/root_word"
require_relative "../domain/path_policy"
require_relative "../domain/utf8"
require_relative "../plugin_api"

module Carat
  module Adapters
    # The language server client: speaks JSON-RPC to one server per
    # language through the process port and reads what the servers' reader
    # threads queued, only when the editor is idle (InputController's tick),
    # so a key never waits on a server or pays for one. A server starts for
    # the current buffer's file type when language.<type>.lsp names a
    # command (or a language.<type>.lsp.root line whose root covers the
    # working directory names one, words_of) and the working directory is
    # under a trusted root (trusted?),
    # since a server such as ruby-lsp runs the project's own code; in any
    # other directory the lsp slot reads untrusted until :LspStart. Once a
    # server answered initialize it is told about each buffer of its file
    # type with a path under the working directory (inside_root?):
    # didOpen, didChange when the buffer's change
    # counters moved (by the textDocumentSync kind its initialize result
    # announced: under 2 one ranged change from the lines last sent,
    # under 1 the whole text, under any other kind none), didSave after
    # SaveFile wrote it (a save made while it started, after its
    # didOpen), and didClose when the buffer is gone. Its output is untrusted: a body
    # that is not a JSON object is dropped, at most DRAIN_LIMIT messages are
    # read per tick, and the name and every diagnostic message are stripped
    # of control characters and capped (Domain::ControlText). A publish for
    # a document the server was told is open (any other is dropped) is
    # handed at the next idle tick to the buffers of its file, which draw
    # it as signs and the cursor line's message, and the current buffer's
    # counts go to the bar's diagnostics slot. A server whose initialize
    # failed is stopped as crashed. The completion source's wanted word
    # (Domain::CompletionRequest) is sent as textDocument/completion once
    # no other word was wanted for DEBOUNCE seconds, after the document
    # sync; a request for a word no longer wanted, or unanswered
    # ANSWER_LIMIT seconds past its deadline, is cancelled, and an answer
    # to no request in flight is dropped. An answer is bounded and cleaned
    # (at most CompletionList::LIMIT items through
    # CompletionItem.from_source) and marked arrived for the popup; the
    # server's items are kept beside it, and so is each item's
    # documentation (Domain::CompletionDocs), cut to DOCUMENT_LIMIT bytes,
    # untrusted. The candidate the popup picks is sent as
    # completionItem/resolve once no other was picked for SETTLE seconds,
    # when its server advertised resolveProvider and its documentation was
    # neither in the answer nor asked for: one request per candidate of an
    # answer, one in flight, cancelled when unanswered ANSWER_LIMIT
    # seconds past its deadline or when a new answer comes; only the
    # answer to the request in flight is read, and its documentation is
    # marked arrived for the float. The hover ask K records
    # (Domain::HoverRequest) is sent as textDocument/hover at the next
    # idle tick when the cursor is still where K was typed and the
    # server advertised hoverProvider, one request in flight, cancelled by
    # a newer ask or when unanswered ANSWER_LIMIT seconds after it was
    # sent; only the answer to it is read, its contents joined into one
    # markdown text of at most PART_LIMIT parts and
    # MarkdownText::RAW_LIMIT bytes, untrusted, and marked arrived. The
    # definition ask gd and the peek key record
    # (Domain::DefinitionRequest) is sent as textDocument/definition on
    # the same terms when the server advertised definitionProvider; only
    # an answer to the latest ask is read, its file targets percent
    # decoded, bounded, untrusted, and marked arrived. The
    # signature ask insert mode records while it follows a call
    # (Domain::SignatureRequest) is sent as textDocument/signatureHelp
    # once no newer ask was recorded for DEBOUNCE seconds, when the cursor
    # is still where it was asked and the server advertised
    # signatureHelpProvider, one request in flight, cancelled by a newer
    # ask or when unanswered ANSWER_LIMIT seconds after it was sent; an
    # answer is read only for the request in flight and only when no newer
    # ask was recorded since it was sent, its active signature cut around
    # its active parameter and kept cleaned and bounded, and marked
    # arrived. While a winbar shows, the layout window's buffer is sent
    # as textDocument/documentSymbol once per text when its server
    # advertised documentSymbolProvider (Domain::SymbolRequest), one
    # request in flight, cancelled when unanswered ANSWER_LIMIT seconds
    # after it was sent; only its answer is read, by SymbolOutline.
    class JsonRpcLanguageGateway < Ports::LanguageServicePort
      DRAIN_LIMIT = 64
      NAME_LIMIT = 32
      MESSAGE_LIMIT = 500
      NOTICE_LIMIT = 200
      DIAGNOSTIC_LIMIT = 1000
      METHOD_NOT_FOUND = -32_601
      FILE_SCHEME = "file:"
      # What follows language.<type>.lsp in the key of a root's command.
      ROOT_SUFFIX = ".root"
      # Server requests answered with a null result; any other gets
      # METHOD_NOT_FOUND.
      NULL_REQUESTS = ["window/workDoneProgress/create", "client/registerCapability", "client/unregisterCapability"]
      DEBOUNCE = 0.1
      ANSWER_LIMIT = 2.0
      SETTLE = 0.1
      DOCUMENT_LIMIT = 16_384
      PART_LIMIT = 16
      PATH_LIMIT = 4096
      # The menu kind of each LSP CompletionItemKind, by number: interface,
      # enum, and struct read as class; value and enum member as constant.
      KIND_NAMES = ["text", "text", "method", "function", "constructor", "field", "variable", "class", "class", "module", "property", "text", "constant", "class", "keyword", "snippet", "text", "text", "text", "text", "constant", "constant", "class", "text", "text", "text"]

      # @rbs @servers: Array[untyped]
      # @rbs @refused: Array[String]
      # @rbs @saves: Array[Integer]
      # @rbs @root: String
      # @rbs @trust: Symbol
      # @rbs @languages: Array[String]
      # @rbs @heads: Array[String]
      # @rbs @published: Array[String]
      # @rbs @items: Array[untyped]
      # @rbs @resolvers: Array[String]
      # @rbs @followed: String
      # @rbs @inside: Array[String]
      # @rbs @escaped: Array[String]

      attr_reader :processes #: Ports::ProcessPort
      attr_reader :messages #: Ports::MessageQueuePort
      attr_reader :files #: Ports::FilePort
      attr_reader :buffers #: Domain::BufferList
      attr_reader :config #: Domain::Config
      attr_reader :slots #: Domain::StatusSlots
      attr_reader :completion #: Domain::CompletionRequest
      attr_reader :clock #: Ports::ClockPort
      attr_reader :hover #: Domain::HoverRequest
      attr_reader :definition #: Domain::DefinitionRequest
      attr_reader :signature #: Domain::SignatureRequest
      attr_reader :symbols #: Domain::SymbolRequest
      attr_reader :notices #: Domain::Notices

      #: (processes: Ports::ProcessPort, messages: Ports::MessageQueuePort, files: Ports::FilePort, buffers: Domain::BufferList, config: Domain::Config, slots: Domain::StatusSlots, completion: Domain::CompletionRequest, clock: Ports::ClockPort, hover: Domain::HoverRequest, definition: Domain::DefinitionRequest, signature: Domain::SignatureRequest, symbols: Domain::SymbolRequest, notices: Domain::Notices) -> void
      def initialize(processes:, messages:, files:, buffers:, config:, slots:, completion:, clock:, hover:, definition:, signature:, symbols:, notices:)
        @notices = notices
        @symbols = symbols
        @hover = hover
        @definition = definition
        @signature = signature
        @processes = processes
        @messages = messages
        @files = files
        @buffers = buffers
        @config = config
        @slots = slots
        @completion = completion
        @clock = clock
        @servers = []
        @refused = []
        @saves = []
        @root = ""
        @trust = :unknown
        @languages = [""]
        @languages.clear
        @heads = [""]
        @heads.clear
        @published = []
        @items = []
        @resolvers = [""]
        @resolvers.clear
        @followed = ""
        @inside = [""]
        @inside.clear
        @escaped = [""]
        @escaped.clear
      end

      # @rbs state: Domain::EditorState
      def poll(state)
        changed = drain
        draw_published(state.options.icons)
        changed = @slots.count_diagnostics(state.buffer.diagnostics) || changed
        language = state.buffer.filetype
        current = server_for(language)
        held = false
        if current.nil? && command?(language) && !@refused.include?(language)
          if trusted?
            current = launch(language)
          else
            held = true
          end
        end
        i = 0
        while i < @servers.length
          server = server_at(i)
          sync(server) if server.running?
          i += 1
        end
        settle_saves
        complete(state)
        resolve
        send_hover(state)
        send_definition(state)
        send_signature(state)
        send_symbols(state)
        return hold(language) || changed if held
        show(current) || changed
      end

      # Starts the current buffer's server when none runs for its
      # language, in any directory: the explicit start an untrusted
      # directory waits for. A server that crashed or was stopped (handle
      # 0) runs no more: its entry is dropped and a new one launched.
      # Answers the message to show, "" when a server starts or already
      # runs.
      # @rbs state: Domain::EditorState
      def start(state)
        language = state.buffer.filetype
        return no_server unless command?(language)
        server = server_for(language)
        if !server.nil? && server.handle == 0
          forget(language)
          clear_shown(language)
          server = nil
        end
        if server.nil?
          @refused.delete(language)
          server = launch(language)
        end
        started(language, server)
      end

      # Answers whether a wanted completion, a picked candidate's
      # documentation, a hover ask, or a signature ask is not yet sent or a
      # request is in flight, a symbol request included.
      # @rbs skip
      def waiting?
        @completion.waiting? || @completion.docs.waiting? || @hover.waiting? || @definition.waiting? || @signature.waiting? || @symbols.waiting?
      end

      #: (Domain::Buffer) -> void
      def saved(buffer)
        @saves << buffer.id unless @saves.include?(buffer.id)
      end

      # @rbs state: Domain::EditorState
      def restart(state)
        stop
        i = 0
        while i < @servers.length
          clear_shown(server_at(i).language)
          i += 1
        end
        @servers.clear
        @refused.clear
        language = state.buffer.filetype
        return no_server unless command?(language)
        started(language, launch(language))
      end

      #: () -> void
      def stop
        i = 0
        while i < @servers.length
          server = server_at(i)
          i += 1
          next if server.handle == 0
          forget_server(server)
          request(server, "shutdown", nil)
          notify(server, "exit", nil)
          @processes.stop(server.handle)
          server.handle = 0
          server.state = :stopped
        end
        show(@servers.empty? ? nil : server_at(0))
      end

      # The diagnostics a server published for a path, in its order.
      #: (String) -> Domain::DiagnosticList
      def diagnostics(path)
        listed(uri_of(path))
      end

      # The server of a language, or nil.
      #: (String) -> Domain::LanguageServer?
      def server_for(language)
        i = 0
        while i < @servers.length
          return server_at(i) if server_at(i).language == language
          i += 1
        end
        nil
      end

      private

      # Empties the slot of a buffer no server serves and answers why.
      #: () -> String
      def no_server
        show(nil)
        "No language server for this buffer"
      end

      # Shows the server start or restart launched and answers the message
      # to show, "" when it runs.
      #: (String, Domain::LanguageServer?) -> String
      def started(language, server)
        show(server)
        server.nil? ? "Cannot start #{words_of(language).join(" ")}" : ""
      end

      # The diagnostics a server published for a URI, an empty list for
      # none.
      #: (String) -> Domain::DiagnosticList
      def listed(uri)
        i = 0
        while i < @servers.length
          list = server_at(i).diagnostics[uri]
          return list unless list.nil?
          i += 1
        end
        Domain::DiagnosticList.new
      end

      # Drops a language's server entry, which runs no more.
      #: (String) -> void
      def forget(language)
        i = 0
        while i < @servers.length
          if server_at(i).language == language
            @servers.delete_at(i)
            return
          end
          i += 1
        end
      end

      # The server at an index, typed: the list is Array[untyped].
      #: (Integer) -> Domain::LanguageServer
      def server_at(index)
        @servers[index]
      end

      #: (String) -> bool
      def command?(language)
        !language.empty? && !head_of(language).empty?
      end

      # The program of a language's server command, "" for none, settled
      # on the first ask and kept, since neither the directory nor the
      # configuration changes: an idle tick without a server, which asks
      # it and shows its name, reads no configuration line.
      #: (String) -> String
      def head_of(language)
        at = @languages.index(language)
        return @heads[at.to_i].to_s unless at.nil?
        head = words_of(language)[0].to_s
        @languages << language
        @heads << head
        head
      end

      # The command of a language's server: the words after the root of
      # the last language.<type>.lsp.root line whose root covers the
      # working directory, else the words of language.<type>.lsp. The
      # words go to the process port as the argv, no shell.
      #: (String) -> Array[String]
      def words_of(language)
        key = "language.#{language}.lsp"
        rooted = root_line(key)
        return rooted.words.drop(1) unless rooted.nil?
        line = @config.last(key)
        line.nil? ? [] : line.words
      end

      # The last line of the key plus .root whose root covers the working
      # directory, or nil. The key is compared in place, so a
      # configuration with no root line allocates nothing here.
      #: (String) -> Domain::RcLine?
      def root_line(key)
        size = key.bytesize + ROOT_SUFFIX.bytesize
        i = @config.count - 1
        while i >= 0
          line = @config.line_at(i)
          i -= 1
          name = line.key
          next unless name.bytesize == size && name.start_with?(key) && name.end_with?(ROOT_SUFFIX)
          return line if Domain::TrustedRoots.under?(line.words[0].to_s, @files.cwd, @files.home)
        end
        nil
      end

      # Whether servers may start on their own in the working directory:
      # it is, or is under, a root of language.trusted_roots, which only
      # the defaults and the user file set. A root is an absolute path or
      # ~/ under the home directory; any other word is no root. The answer
      # is kept, since neither the directory nor the configuration changes.
      #: () -> bool
      def trusted?
        @trust = (Domain::TrustedRoots.cover?(@config, @files.cwd, @files.home) ? :trusted : :untrusted) if @trust == :unknown
        @trust == :trusted
      end

      # Shows a language's server as waiting for an explicit start in an
      # untrusted directory; answers whether the slot changed.
      #: (String) -> bool
      def hold(language)
        name = Domain::ControlText.strip(File.basename(head_of(language)), NAME_LIMIT)
        @slots.set_lsp(name, :untrusted, 0)
      end

      # Starts a language's server and sends initialize; nil when the
      # command cannot start, remembered until a restart.
      #: (String) -> Domain::LanguageServer?
      def launch(language)
        words = words_of(language)
        handle = @processes.spawn(words)
        if handle == 0
          @refused << language
          return nil
        end
        name = Domain::ControlText.strip(File.basename(words[0]), NAME_LIMIT)
        server = Domain::LanguageServer.new(language: language, words: words, name: name, handle: handle)
        @servers << server
        server.init_id = request(server, "initialize", initialize_params)
        server
      end

      #: () -> Hash[String, untyped]
      def initialize_params
        root = uri_of(working_dir)
        sync = { "didSave" => true, "dynamicRegistration" => false }
        item = { "snippetSupport" => false, "documentationFormat" => ["markdown", "plaintext"], "resolveSupport" => { "properties" => ["documentation"] } }
        completion = { "completionItem" => item, "contextSupport" => true }
        hover = { "contentFormat" => ["markdown", "plaintext"], "dynamicRegistration" => false }
        signature_help = { "signatureInformation" => { "parameterInformation" => { "labelOffsetSupport" => true }, "activeParameterSupport" => true }, "dynamicRegistration" => false }
        document = { "synchronization" => sync, "publishDiagnostics" => { "relatedInformation" => false }, "completion" => completion, "hover" => hover, "definition" => { "linkSupport" => true, "dynamicRegistration" => false }, "signatureHelp" => signature_help, "documentSymbol" => { "hierarchicalDocumentSymbolSupport" => true, "dynamicRegistration" => false } }
        capabilities = { "textDocument" => document, "window" => { "workDoneProgress" => true } }
        { "processId" => nil, "clientInfo" => { "name" => "carat" }, "rootUri" => root, "capabilities" => capabilities, "workspaceFolders" => [{ "uri" => root, "name" => File.basename(working_dir) }] }
      end

      # Shows a server on the bar, or empties the slot for nil; answers
      # whether the slot changed.
      #: (Domain::LanguageServer?) -> bool
      def show(server)
        @followed = server.nil? ? "" : server.language
        @slots.clear_progress(@clock.now) if server.nil? || server.state != :indexing
        return @slots.set_lsp("", :none, 0) if server.nil?
        @slots.set_lsp(server.name, server.state, server.percent)
      end

      # Handles at most DRAIN_LIMIT queued messages; answers whether any.
      #: () -> bool
      def drain
        count = 0
        while count < DRAIN_LIMIT
          message = @messages.pop
          break if message.nil?
          handle(message)
          count += 1
        end
        count > 0
      end

      #: (Domain::ServiceMessage) -> void
      def handle(message)
        server = by_handle(message.handle)
        return if server.nil?
        if message.body?
          receive(server, message.text)
        else
          crash(server)
        end
      end

      #: (Integer) -> Domain::LanguageServer?
      def by_handle(handle)
        return nil if handle == 0
        i = 0
        while i < @servers.length
          return server_at(i) if server_at(i).handle == handle
          i += 1
        end
        nil
      end

      # The server ended without being stopped, or its output broke a
      # limit: its process is stopped and the bar names the restart.
      #: (Domain::LanguageServer) -> void
      def crash(server)
        forget_server(server)
        @processes.stop(server.handle)
        server.handle = 0
        server.state = :crashed
        server.tasks = 0
      end

      #: (Domain::LanguageServer, String) -> void
      def receive(server, text)
        value = parse(text)
        return unless value.is_a?(Hash)
        name = Json.field(value, "method")
        if name.is_a?(String)
          if value.key?("id")
            answer(server, name.to_s, Json.field(value, "id"))
          else
            notified(server, name.to_s, Json.field(value, "params"))
          end
        elsif Json.field(value, "id") == server.init_id && server.state == :starting
          result = Json.field(value, "result")
          if value.key?("error") || !result.is_a?(Hash)
            crash(server)
          else
            initialized(server, result)
          end
        elsif @completion.sent_id != 0 && Json.field(value, "id") == @completion.sent_id && server.language == @completion.language
          completed(value.key?("error") ? nil : Json.field(value, "result"))
        elsif @completion.docs.sent_id != 0 && Json.field(value, "id") == @completion.docs.sent_id && server.language == @completion.language
          resolved(value.key?("error") ? nil : Json.field(value, "result"))
        elsif @hover.sent_id != 0 && Json.field(value, "id") == @hover.sent_id && server.language == @hover.language
          hovered(value.key?("error") ? nil : Json.field(value, "result"))
        elsif @definition.sent_id != 0 && Json.field(value, "id") == @definition.sent_id && server.language == @definition.language
          defined(value.key?("error") ? nil : Json.field(value, "result"))
        elsif @signature.sent_id != 0 && Json.field(value, "id") == @signature.sent_id && server.language == @signature.language
          signed(value.key?("error") ? nil : Json.field(value, "result"))
        elsif @symbols.sent_id != 0 && Json.field(value, "id") == @symbols.sent_id && server.language == @symbols.language
          outlined(value.key?("error") ? nil : Json.field(value, "result"))
        end
      end

      # The JSON value of a body, or nil when it is not JSON.
      #: (String) -> untyped
      def parse(text)
        Json.parse(text)
      rescue Json::Error
        nil
      end

      # The initialize result: the server's name, ready, and initialized.
      #: (Domain::LanguageServer, untyped) -> void
      def initialized(server, result)
        info = Json.field(result, "serverInfo")
        name = Json.field(info, "name")
        if name.is_a?(String)
          stripped = Domain::ControlText.strip(name.to_s, NAME_LIMIT)
          server.name = stripped unless stripped.empty?
        end
        caps = Json.field(result, "capabilities")
        server.sync_kind = sync_kind_of(Json.field(caps, "textDocumentSync"))
        provider = Json.field(caps, "completionProvider")
        @completion.languages << server.language if provider.is_a?(Hash) && !@completion.completes?(server.language)
        @resolvers << server.language if provider.is_a?(Hash) && Json.field(provider, "resolveProvider") == true && !@resolvers.include?(server.language)
        hovers = Json.field(caps, "hoverProvider")
        @hover.languages << server.language if (hovers == true || hovers.is_a?(Hash)) && !@hover.hovers?(server.language)
        defines = Json.field(caps, "definitionProvider")
        @definition.languages << server.language if (defines == true || defines.is_a?(Hash)) && !@definition.offers?(server.language)
        helps = Json.field(caps, "signatureHelpProvider")
        @signature.languages << server.language if helps.is_a?(Hash) && !@signature.helps?(server.language)
        outlines = Json.field(caps, "documentSymbolProvider")
        @symbols.languages << server.language if (outlines == true || outlines.is_a?(Hash)) && !@symbols.offers?(server.language)
        server.state = :ready
        notify(server, "initialized", {})
      end

      # The textDocumentSync kind a server announced: a number, or the
      # options object's change; 0 (none) for anything else.
      #: (untyped) -> Integer
      def sync_kind_of(value)
        change = value.is_a?(Hash) ? Json.field(value, "change") : value
        change.is_a?(Integer) ? change.to_i : 0
      end

      # A server that runs no more answers no request kind more: each ask
      # drops its language, and a request in flight to it is forgotten.
      #: (Domain::LanguageServer) -> void
      def forget_server(server)
        language = server.language
        forget_completion(server)
        @hover.languages.delete(language)
        @hover.sent_id = 0 if @hover.language == language
        @definition.languages.delete(language)
        @definition.sent_id = 0 if @definition.language == language
        @signature.languages.delete(language)
        @signature.sent_id = 0 if @signature.language == language
        @symbols.languages.delete(language)
        @symbols.forget if @symbols.language == language
      end

      # The completion part of forget_server: the resolvers and the
      # resolve in flight are completion's own.
      #: (Domain::LanguageServer) -> void
      def forget_completion(server)
        ask = @completion
        ask.languages.delete(server.language)
        @resolvers.delete(server.language)
        return unless ask.language == server.language
        ask.sent_id = 0
        ask.docs.sent_id = 0
      end

      # Sends the wanted word's completion request once no other word was
      # wanted for DEBOUNCE seconds, when the current buffer, row, and mode
      # still hold the word, the cursor ends a word of at least one byte
      # that starts at the wanted column, and its server completes; a newer want cancels
      # the request in flight, and so does an answer overdue.
      #: (Domain::EditorState) -> void
      def complete(state)
        ask = @completion
        return unless ask.waiting?
        now = @clock.now
        if ask.want != ask.seen
          ask.seen = ask.want
          ask.due = now + DEBOUNCE
          cancel
          return
        end
        if ask.sent_id != 0
          cancel if now > ask.due + ANSWER_LIMIT
          return
        end
        return if now < ask.due
        ask.sent = ask.want
        buffer = state.buffer
        cursor = state.cursor
        return unless state.mode == Domain::Mode::INSERT && buffer.id == ask.buffer_id && cursor.row == ask.row && cursor.col > ask.col
        line = buffer.line(cursor.row)[0, cursor.col].to_s
        start = Domain::FuzzyMatch.word_start(line)
        typed = line.byteslice(start, line.bytesize - start).to_s
        return if typed.empty? || cursor.col - typed.length != ask.col
        server = opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.completes?(server.language) || path.empty?
        params = position_params(path, buffer, cursor)
        params["context"] = { "triggerKind" => 1 }
        ask.word = typed
        drop_resolves unless ask.language == server.language
        ask.language = server.language
        ask.sent_id = request(server, "textDocument/completion", params)
      end

      # Cancels the completion request in flight, whose answer is then
      # dropped.
      #: () -> void
      def cancel
        ask = @completion
        cancel_request(ask.language, ask.sent_id)
        ask.sent_id = 0
      end

      # Keeps a completion answer for the word it was sent for: at most
      # CompletionList::LIMIT items with a string label, each cleaned and
      # bounded, the server's item and its documentation beside each; an
      # error or another value is an empty answer. The resolve request in
      # flight is for the answer replaced, so it is cancelled.
      #: (untyped) -> void
      def completed(result)
        ask = @completion
        docs = ask.docs
        cancel_resolve
        docs.clear
        @items.clear
        resolves = @resolvers.include?(ask.language)
        items = result.is_a?(Hash) ? Json.field(result, "items") : result
        list = Domain::CompletionList.new
        if items.is_a?(Array)
          items.each do |item|
            break if list.count >= Domain::CompletionList::LIMIT
            candidate = candidate_of(item)
            next if candidate.nil?
            list.add(candidate)
            @items << item
            text = document_of(item)
            docs.add(text, text.empty? && resolves ? Domain::CompletionDocs::TO_RESOLVE : Domain::CompletionDocs::HELD)
          end
        end
        ask.list = list
        ask.answered = ask.sent
        ask.sent_id = 0
        ask.arrived = true
      end

      # Sends the picked candidate's completionItem/resolve once no other
      # was picked for SETTLE seconds, when its documentation is still to
      # resolve, no resolve is in flight, and the answer's server runs and
      # resolves; the candidate is then asked, never sent again for this
      # answer. A request unanswered ANSWER_LIMIT seconds after it was
      # sent is cancelled, whatever is picked meanwhile; a new pick waits
      # for the one in flight.
      #: () -> void
      def resolve
        docs = @completion.docs
        return unless docs.waiting?
        now = @clock.now
        cancel_resolve if docs.sent_id != 0 && now > docs.deadline
        if docs.want != docs.seen
          docs.seen = docs.want
          docs.due = now + SETTLE
          return
        end
        return if docs.sent_id != 0
        return if now < docs.due
        docs.sent = docs.want
        index = docs.index
        return unless docs.to_resolve?(index) && index < @items.length
        server = running_server(@completion.language)
        return if server.nil? || !@resolvers.include?(server.language)
        docs.known[index] = Domain::CompletionDocs::ASKED
        docs.sent_index = index
        docs.deadline = now + ANSWER_LIMIT
        docs.sent_id = request(server, "completionItem/resolve", @items[index])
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
      end

      # Cancels the resolve request in flight, whose answer is then dropped.
      #: () -> void
      def cancel_resolve
        docs = @completion.docs
        cancel_request(@completion.language, docs.sent_id)
        docs.sent_id = 0
      end

      # Keeps the documentation of a resolve answer for the candidate it was
      # sent for, marked arrived when there is any; an error or another
      # value holds none.
      #: (untyped) -> void
      def resolved(result)
        docs = @completion.docs
        index = docs.sent_index
        docs.sent_id = 0
        return if index < 0 || index >= docs.texts.length
        text = document_of(result)
        docs.texts[index] = text
        docs.known[index] = Domain::CompletionDocs::HELD
        docs.arrived = true unless text.empty?
      end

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
        server = opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.offers?(server.language) || path.empty?
        params = position_params(path, buffer, cursor)
        ask.language = server.language
        ask.deadline = @clock.now + ANSWER_LIMIT
        ask.sent_id = request(server, "textDocument/definition", params)
      end

      # Cancels the definition request in flight, whose answer is then
      # dropped.
      #: () -> void
      def cancel_definition
        ask = @definition
        cancel_request(ask.language, ask.sent_id)
        ask.sent_id = 0
      end

      # Keeps the file targets of a definition answer, a Location, a list
      # of Locations, or a list of LocationLinks, at most
      # DefinitionRequest::LIMIT, marked arrived; an error, a null, or an
      # answer to an ask a newer one replaced keeps none, the stale one
      # unmarked.
      #: (untyped) -> void
      def defined(result)
        ask = @definition
        ask.sent_id = 0
        return unless ask.sent == ask.want
        ask.clear_targets
        if result.is_a?(Array)
          i = 0
          while i < result.length && i < Domain::DefinitionRequest::LIMIT * 4 && ask.target_count < Domain::DefinitionRequest::LIMIT
            add_target(Json.element(result, i))
            i += 1
          end
        else
          add_target(result)
        end
        ask.arrived = true
      end

      # Adds one Location or LocationLink whose URI is a file's and whose
      # start is two non-negative integers; anything else is skipped.
      #: (untyped) -> void
      def add_target(item)
        return unless item.is_a?(Hash)
        uri = Json.field(item, "targetUri")
        range = Json.field(item, "targetSelectionRange")
        unless uri.is_a?(String)
          uri = Json.field(item, "uri")
          range = Json.field(item, "range")
        end
        return unless uri.is_a?(String) && range.is_a?(Hash)
        start = Json.field(range, "start")
        return unless start.is_a?(Hash)
        line = Json.field(start, "line")
        character = Json.field(start, "character")
        return unless line.is_a?(Integer) && character.is_a?(Integer) && line.to_i >= 0 && character.to_i >= 0
        path = path_of(uri.to_s)
        @definition.add_target(path, line.to_i, character.to_i) unless path.empty?
      end

      # The absolute path of a file URI, percent escapes decoded; "" for
      # another scheme, a malformed escape or UTF-8 sequence, a byte not
      # ASCII, a path not absolute, one holding a control character (a
      # raw byte or a decoded escape below 0x20 or DEL, NUL among them) or
      # a . or .. segment (RootWord's rule, so no path reads as inside the
      # project while it leaves it), or one over PATH_LIMIT bytes.
      #: (String) -> String
      def path_of(uri)
        prefix = "#{FILE_SCHEME}//"
        n = uri.bytesize
        return "" unless uri.start_with?(prefix) && n <= PATH_LIMIT * 3
        out = +""
        i = prefix.bytesize
        while i < n
          b = uri.getbyte(i).to_i
          return "" if b < 0x20 || b == 0x7F || b >= 0x80
          if b != 37
            out << b.chr
            i += 1
            next
          end
          value = escaped(uri, i)
          return "" if value <= 0
          if value < 0x80
            return "" if value < 0x20 || value == 0x7F
            out << value.chr
            i += 3
            next
          end
          size = value >= 0xF8 ? 0 : value >= 0xF0 ? 4 : value >= 0xE0 ? 3 : value >= 0xC0 ? 2 : 0
          return "" if size == 0
          code = value & (size == 2 ? 0x1F : size == 3 ? 0x0F : 0x07)
          k = 1
          while k < size
            next_value = escaped(uri, i + 3 * k)
            return "" if next_value < 0x80 || next_value > 0xBF
            code = (code << 6) | (next_value & 0x3F)
            k += 1
          end
          return "" if code > 0x10FFFF || (code >= 0xD800 && code <= 0xDFFF) || code < (size == 2 ? 0x80 : size == 3 ? 0x800 : 0x10000)
          out << [code].pack("U")
          i += 3 * size
        end
        return "" unless out.start_with?("/") && out.bytesize <= PATH_LIMIT && Domain::RootWord.root?(out)
        out
      end

      # The byte a percent escape at i stands for, -1 when there is none.
      #: (String, Integer) -> Integer
      def escaped(uri, i)
        return -1 if i + 2 >= uri.bytesize
        return -1 unless uri.getbyte(i).to_i == 37
        high = hex_value(uri.getbyte(i + 1).to_i)
        low = hex_value(uri.getbyte(i + 2).to_i)
        return -1 if high < 0 || low < 0
        high * 16 + low
      end

      # The value of a hexadecimal digit's byte, -1 for another byte.
      #: (Integer) -> Integer
      def hex_value(b)
        return b - 48 if b >= 48 && b <= 57
        return b - 55 if b >= 65 && b <= 70
        return b - 87 if b >= 97 && b <= 102
        -1
      end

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
        return if ask.sent == ask.want
        ask.sent = ask.want
        window = state.tab.layout_window
        buffer = window.buffer
        cursor = window.cursor
        return unless state.mode == Domain::Mode::NORMAL && ask.at?(window.id, buffer.id, cursor.row, cursor.col)
        server = opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.hovers?(server.language) || path.empty?
        params = position_params(path, buffer, cursor)
        ask.language = server.language
        ask.deadline = @clock.now + ANSWER_LIMIT
        ask.sent_id = request(server, "textDocument/hover", params)
      end

      # Cancels the hover request in flight, whose answer is then dropped.
      #: () -> void
      def cancel_hover
        ask = @hover
        cancel_request(ask.language, ask.sent_id)
        ask.sent_id = 0
      end

      # Keeps the hover answer's contents as one markdown text, "" for an
      # error or none, marked arrived.
      #: (untyped) -> void
      def hovered(result)
        ask = @hover
        ask.sent_id = 0
        ask.text = hover_text(Json.field(result, "contents"))
        ask.arrived = true
      end

      # The markdown of hover contents: a markup content, a marked string,
      # or a list of at most PART_LIMIT marked strings joined by blank
      # lines, cut to MarkdownText::RAW_LIMIT bytes as it grows.
      #: (untyped) -> String
      def hover_text(contents)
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
        out.bytesize > limit ? out.byteslice(0, limit).to_s : out
      end

      # One part's markdown, at most limit bytes: a string, a markup
      # content's value (a plaintext one as a fenced block, plain_block),
      # or a language and value pair as a fenced block whose language is
      # stripped of controls; "" for anything else.
      #: (untyped, Integer) -> String
      def markdown_of(part, limit)
        text = ""
        if part.is_a?(String)
          text = part.to_s
        elsif part.is_a?(Hash) && Json.field(part, "value").is_a?(String)
          text = Json.field(part, "value").to_s
          language = Json.field(part, "language")
          text = "```" + Domain::ControlText.strip(language.to_s, NAME_LIMIT) + "\n" + text + "\n```" if language.is_a?(String)
          text = plain_block(text) if !language.is_a?(String) && Json.field(part, "kind") == "plaintext"
        end
        return text if text.bytesize <= limit
        text.byteslice(0, limit).to_s
      end

      # A plain text as a fenced block, so no markup of it is read; a line
      # of the text that would close the fence is indented out of it.
      #: (String) -> String
      def plain_block(text)
        out = +"```\n"
        text.split("\n").each do |line|
          out << "    " if Domain::MarkdownText.fence?(line)
          out << line << "\n"
        end
        out << "```"
        out
      end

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
        server = opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.offers?(server.language) || path.empty?
        ask.ask(buffer.id, buffer.changes, buffer.closed_count)
        ask.language = server.language
        ask.deadline = @clock.now + ANSWER_LIMIT
        ask.sent_id = request(server, "textDocument/documentSymbol", { "textDocument" => { "uri" => uri_of(path) } })
      end

      # Cancels the symbol request in flight, whose answer is then dropped.
      #: () -> void
      def cancel_symbols
        ask = @symbols
        cancel_request(ask.language, ask.sent_id)
        ask.sent_id = 0
      end

      # Keeps the symbols of the answer for the buffer asked.
      #: (untyped) -> void
      def outlined(result)
        @symbols.sent_id = 0
        SymbolOutline.read(result, @symbols)
      end

      # Sends the latest signature ask once no newer ask was recorded for
      # DEBOUNCE seconds, when insert mode, the layout window, its buffer,
      # the row, and the cursor column are still where it was asked and the
      # buffer's server gives signature help; a newer ask cancels the
      # request in flight, a stopped one is handled at once, and an answer
      # overdue is cancelled at its deadline.
      #: (Domain::EditorState) -> void
      def send_signature(state)
        ask = @signature
        return unless ask.waiting?
        now = @clock.now
        if ask.want != ask.seen
          ask.seen = ask.want
          ask.due = now + DEBOUNCE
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
        server = opened_server(buffer)
        path = buffer.path_text
        return if server.nil? || !ask.helps?(server.language) || path.empty?
        params = position_params(path, buffer, cursor)
        ask.language = server.language
        ask.deadline = now + ANSWER_LIMIT
        ask.sent_id = request(server, "textDocument/signatureHelp", params)
      end

      # Cancels the signature request in flight, whose answer is then
      # dropped.
      #: () -> void
      def cancel_signature
        ask = @signature
        cancel_request(ask.language, ask.sent_id)
        ask.sent_id = 0
      end

      # Sends $/cancelRequest for the id to the running server of the
      # language; nothing for id 0 or no server.
      #: (String, Integer) -> void
      def cancel_request(language, id)
        return if id == 0
        server = server_for(language)
        notify(server, "$/cancelRequest", { "id" => id }) unless server.nil?
      end

      # The running server of the language, nil when none runs.
      #: (String) -> Domain::LanguageServer?
      def running_server(language)
        server = server_for(language)
        return nil if server.nil? || !server.running?
        server
      end

      # The running server of the buffer's file type, nil unless it was
      # sent the buffer's document: a request names only a document the
      # server knows (its versions).
      #: (Domain::Buffer) -> Domain::LanguageServer?
      def opened_server(buffer)
        server = running_server(buffer.filetype)
        path = buffer.path_text
        return nil if server.nil? || path.empty? || !server.versions.key?(uri_of(path))
        server
      end

      # The document and cursor position params of a request at the
      # cursor of the buffer at path, the column counted in UTF-16 units.
      #: (String, Domain::Buffer, Domain::Cursor) -> Hash[String, untyped]
      def position_params(path, buffer, cursor)
        line = buffer.line(cursor.row)[0, cursor.col].to_s
        { "textDocument" => { "uri" => uri_of(path) }, "position" => { "line" => cursor.row, "character" => Domain::Utf8.utf16_length(line) } }
      end

      # Keeps the signature answer for the request in flight, unless a
      # newer ask was recorded after it was sent: the active signature's
      # label cut around its active parameter, "" for an error, null, or
      # no signature, marked arrived.
      #: (untyped) -> void
      def signed(result)
        ask = @signature
        ask.sent_id = 0
        return if ask.sent != ask.want
        signatures = Json.field(result, "signatures")
        unless signatures.is_a?(Array) && !signatures.empty?
          ask.keep("", "", "")
          return
        end
        active = index_in(Json.field(result, "activeSignature"), signatures.length)
        chosen = Json.element(signatures, active < 0 ? 0 : active)
        label = Json.field(chosen, "label")
        unless label.is_a?(String)
          ask.keep("", "", "")
          return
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
        elsif part.is_a?(Array) && part.length == 2 && Json.element(part, 0).is_a?(Integer) && Json.element(part, 1).is_a?(Integer)
          from = utf16_offset(text, Json.element(part, 0).to_i)
          to = utf16_offset(text, Json.element(part, 1).to_i)
          from = -1 if to < from
        end
        if from < 0 || to < 0
          ask.keep(text, "", "")
        else
          ask.keep(text.byteslice(0, from).to_s, text.byteslice(from, to - from).to_s, text.byteslice(to, text.bytesize - to).to_s)
        end
      end

      # The byte offset of the string label of parameter index in the
      # signature's text, searched after the opening parenthesis and after
      # the labels of the parameters before it, so a parameter named like
      # the method or like an earlier one is found in its own place; -1
      # when it is not there.
      #: (String, untyped, Integer, String) -> Integer
      def label_offset(text, parameters, index, label)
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

      # The value as an index into a list of count items, -1 when it is
      # no integer within the list.
      #: (untyped, Integer) -> Integer
      def index_in(value, count)
        return -1 unless value.is_a?(Integer)
        number = value.to_i
        number >= 0 && number < count ? number : -1
      end

      # The byte offset of the UTF-16 code unit offset units in the text,
      # -1 when it is negative, past the text, or inside a character.
      #: (String, Integer) -> Integer
      def utf16_offset(text, units)
        return -1 if units < 0
        count = 0
        i = 0
        while i < text.bytesize
          b = text.getbyte(i).to_i
          if (b & 0xC0) != 0x80
            return i if count == units
            return -1 if count > units
            count += b >= 0xF0 ? 2 : 1
          end
          i += 1
        end
        count == units ? i : -1
      end

      # The documentation of a server's item: a string or a markup
      # content's value, cut to DOCUMENT_LIMIT bytes; "" for none.
      #: (untyped) -> String
      def document_of(item)
        return "" unless item.is_a?(Hash)
        value = Json.field(item, "documentation")
        value = Json.field(value, "value") if value.is_a?(Hash)
        return "" unless value.is_a?(String)
        text = value.to_s
        text.bytesize > DOCUMENT_LIMIT ? text.byteslice(0, DOCUMENT_LIMIT).to_s : text
      end

      # A completion item as a candidate, nil without a string label.
      #: (untyped) -> Domain::CompletionItem?
      def candidate_of(item)
        return nil unless item.is_a?(Hash)
        label = Json.field(item, "label")
        return nil unless label.is_a?(String)
        number = Json.field(item, "kind")
        kind = number.is_a?(Integer) && number.to_i > 0 && number.to_i < KIND_NAMES.length ? KIND_NAMES[number.to_i].to_s : "text"
        detail = Json.field(item, "detail")
        edit = Json.field(item, "textEdit")
        text = Json.field(edit, "newText")
        text = Json.field(item, "insertText") unless text.is_a?(String)
        Domain::CompletionItem.from_source(label.to_s, kind, detail.is_a?(String) ? detail.to_s : "", text.is_a?(String) ? text.to_s : "")
      end


      # Answers a server's request, so a server waiting on it goes on.
      #: (Domain::LanguageServer, String, untyped) -> void
      def answer(server, name, id)
        return unless id.is_a?(Integer) || id.is_a?(String)
        if NULL_REQUESTS.include?(name)
          deliver(server, { "jsonrpc" => "2.0", "id" => id, "result" => nil })
        else
          deliver(server, { "jsonrpc" => "2.0", "id" => id, "error" => { "code" => METHOD_NOT_FOUND, "message" => "not supported" } })
        end
      end

      #: (Domain::LanguageServer, String, untyped) -> void
      def notified(server, name, params)
        return unless params.is_a?(Hash)
        if name == "$/progress"
          progress(server, Json.field(params, "value"))
        elsif name == "textDocument/publishDiagnostics"
          published(server, Json.field(params, "uri"), Json.field(params, "diagnostics"))
        elsif name == "window/showMessage"
          shown(Json.field(params, "type"), Json.field(params, "message"))
        end
      end

      # A server's message as a notification: type 1 an error, 2 a
      # warning, anything else information; its text on one line without
      # escape sequences, cut to NOTICE_LIMIT bytes.
      #: (untyped, untyped) -> void
      def shown(type, message)
        return unless message.is_a?(String)
        text = Domain::ControlText.plain(message.to_s, NOTICE_LIMIT).strip
        return if text.empty?
        level = Domain::MessageHistory::INFO
        level = Domain::MessageHistory::ERROR if type == 1
        level = Domain::MessageHistory::WARNING if type == 2
        @notices.add(text, level, @clock.now)
      end

      # A work-done progress report: begin and end count the reports that
      # run, and the percent is the last one given. The bar shows only the
      # reports of the server it follows (show).
      #: (Domain::LanguageServer, untyped) -> void
      def progress(server, value)
        return unless value.is_a?(Hash) && server.running?
        kind = Json.field(value, "kind")
        percent = Json.field(value, "percentage")
        title = Json.field(value, "title")
        message = Json.field(value, "message")
        given = percent.is_a?(Integer) || percent.is_a?(Float) ? bounded(percent.to_i, 0, 100) : -1
        @slots.set_progress(kind == "begin" && title.is_a?(String) ? title.to_s : "", message.is_a?(String) ? message.to_s : "", given, @clock.now) if kind != "end" && server.language == @followed
        if kind == "begin"
          server.tasks = server.tasks + 1
          server.percent = 0
        elsif kind == "end"
          server.tasks = server.tasks - 1 if server.tasks > 0
        end
        server.percent = given if given >= 0
        server.state = server.tasks > 0 ? :indexing : :ready
      end

      # Keeps a file's diagnostics as values, replacing its earlier ones,
      # only for a document the server was told is open (its versions,
      # which a didClose forgets), so a server cannot make the editor keep
      # diagnostics for any number of URIs.
      #: (Domain::LanguageServer, untyped, untyped) -> void
      def published(server, uri, list)
        return unless uri.is_a?(String) && list.is_a?(Array)
        return unless server.versions.key?(uri.to_s)
        values = Domain::DiagnosticList.new
        list.each do |item|
          break if values.count >= DIAGNOSTIC_LIMIT
          diagnostic = diagnostic_of(item)
          values.add(diagnostic) unless diagnostic.nil?
        end
        server.diagnostics[uri.to_s] = values
        @published << uri.to_s unless @published.include?(uri.to_s)
      end

      # Hands each file published since the last tick to the buffers whose
      # path makes its URI, the signs in the glyphs of the icon set icons;
      # an empty list clears them (Buffer#set_diagnostics).
      #: (String) -> void
      def draw_published(icons)
        return if @published.empty?
        glyphs = [Domain::Icons.glyph("error", icons), Domain::Icons.glyph("warning", icons), Domain::Icons.glyph("info", icons), Domain::Icons.glyph("hint", icons)]
        i = 0
        while i < @buffers.count
          buffer = @buffers.buffer_at(i)
          i += 1
          path = buffer.path_text
          next if path.empty?
          uri = uri_of(path)
          next unless @published.include?(uri)
          buffer.set_diagnostics(listed(uri), glyphs)
        end
        @published.clear
        nil
      end

      # Removes the drawn diagnostics of a file type's buffers, whose server
      # is gone.
      #: (String) -> void
      def clear_shown(language)
        i = 0
        while i < @buffers.count
          buffer = @buffers.buffer_at(i)
          buffer.clear_diagnostics if buffer.filetype == language && !buffer.diagnostics.empty?
          i += 1
        end
      end

      #: (untyped) -> Domain::Diagnostic?
      def diagnostic_of(item)
        return nil unless item.is_a?(Hash)
        range = Json.field(item, "range")
        start = Json.field(range, "start")
        return nil unless start.is_a?(Hash)
        severity = Json.field(item, "severity")
        message = Json.field(item, "message")
        Domain::Diagnostic.new(row: count_of(Json.field(start, "line")), col: count_of(Json.field(start, "character")), severity: severity.is_a?(Integer) ? bounded(severity.to_i, 1, 4) : 1, message: message.is_a?(String) ? Domain::ControlText.line(message.to_s, MESSAGE_LIMIT) : "")
      end

      #: (Integer, Integer, Integer) -> Integer
      def bounded(value, low, high)
        return low if value < low
        return high if value > high
        value
      end

      # A non-negative integer from a JSON value, 0 for anything else.
      #: (untyped) -> Integer
      def count_of(value)
        value.is_a?(Integer) ? [value.to_i, 0].max : 0
      end

      # Tells a running server about the buffers of its file type.
      #: (Domain::LanguageServer) -> void
      def sync(server)
        server.tick = server.tick + 1
        i = 0
        while i < @buffers.count
          buffer = @buffers.buffer_at(i)
          sync_buffer(server, buffer) if buffer.filetype == server.language
          i += 1
        end
        server.versions.keys.each do |uri|
          next if server.seen[uri] == server.tick
          notify(server, "textDocument/didClose", { "textDocument" => { "uri" => uri } })
          server.forget(uri)
        end
      end

      # Tells the server about one buffer: didOpen at first sight, then
      # didChange when it changed, and didSave after a write, the first
      # sync included, so a save made while the server started follows
      # its didOpen. A buffer outside the working directory is never
      # opened, so no document notification names it; a request made in
      # it still names its URI.
      #: (Domain::LanguageServer, Domain::Buffer) -> void
      def sync_buffer(server, buffer)
        path = buffer.path_text
        return if path.empty?
        uri = uri_of(path)
        version = server.versions[uri]
        return if version.nil? && !inside_root?(path)
        server.seen[uri] = server.tick
        if version.nil?
          remember(server, uri, buffer, 1)
          notify(server, "textDocument/didOpen", { "textDocument" => { "uri" => uri, "languageId" => server.language, "version" => 1, "text" => buffer.to_text } })
        elsif server.changes[uri] != buffer.changes || server.closed[uri] != buffer.closed_count
          send_change(server, uri, buffer, version.to_i)
        end
        notify(server, "textDocument/didSave", { "textDocument" => { "uri" => uri } }) if @saves.include?(buffer.id)
      end

      # Whether a buffer's path, made absolute against the working
      # directory with its . and .. segments resolved, lies under the
      # working directory: the root the server is given (rootUri), which
      # is under a trusted root whenever a server started on its own, and
      # then whether the file, with every link resolved, lies under the
      # resolved working directory, so a link out of the project is never
      # opened on the server (resolved_inside?).
      #: (String) -> bool
      def inside_root?(path)
        absolute = PluginApi::Paths.absolute(working_dir, path)
        return false unless Domain::PathPolicy.inside?(working_dir, absolute)
        resolved_inside?(absolute)
      end

      # Whether an absolute path, with every link resolved, lies under the
      # working directory resolved. The answer is kept per path, since an
      # unopened buffer is checked again at every tick and the idle tick
      # stays off the disk; a path nothing is at yet is judged by its
      # name alone and asked again.
      #: (String) -> bool
      def resolved_inside?(absolute)
        return true if @inside.include?(absolute)
        return false if @escaped.include?(absolute)
        real = ""
        root = ""
        begin
          real = @files.real_path(absolute)
          root = @files.real_path(working_dir)
        rescue StandardError
          return true
        end
        if Domain::PathPolicy.inside?(root, real)
          @inside << absolute
          true
        else
          @escaped << absolute
          false
        end
      end

      # The working directory, read once: nothing changes it while the
      # editor runs (there is no :cd).
      #: () -> String
      def working_dir
        @root = @files.cwd if @root.empty?
        @root
      end

      # Forgets the saves of the idle tick once the running servers were
      # told: a save of a buffer whose server still starts is kept for
      # that server's first sync; one of a buffer gone, or with no server
      # or one that ended, is dropped.
      #: () -> void
      def settle_saves
        i = @saves.length - 1
        while i >= 0
          @saves.delete_at(i) unless awaited?(@saves[i])
          i -= 1
        end
      end

      # Whether the buffer with the id has a server that still starts.
      #: (Integer) -> bool
      def awaited?(id)
        buffer = @buffers.with_id(id)
        return false if buffer.nil?
        server = server_for(buffer.filetype)
        !server.nil? && server.state == :starting
      end

      # Sends a changed buffer by the server's sync kind: the whole text
      # under 1; under 2 one ranged change from the lines last sent, or
      # nothing when the text is the same again (the version kept); no
      # didChange under any other kind. The counters are stored each time.
      #: (Domain::LanguageServer, String, Domain::Buffer, Integer) -> void
      def send_change(server, uri, buffer, version)
        kind = server.sync_kind
        sent = server.texts[uri]
        if kind == 1
          remember(server, uri, buffer, version + 1)
          notify(server, "textDocument/didChange", { "textDocument" => { "uri" => uri, "version" => version + 1 }, "contentChanges" => [{ "text" => buffer.to_text }] })
        elsif kind == 2 && !sent.nil? && sent != buffer.lines
          remember(server, uri, buffer, version + 1)
          notify(server, "textDocument/didChange", { "textDocument" => { "uri" => uri, "version" => version + 1 }, "contentChanges" => [ranged_change(sent, buffer.lines, buffer.line_ending)] })
        else
          remember(server, uri, buffer, version)
        end
      end

      # Stores what a document's server was sent: the version, the
      # buffer's change counters, and under incremental sync a copy of its
      # line array (the strings shared, since a line is never changed in
      # place).
      #: (Domain::LanguageServer, String, Domain::Buffer, Integer) -> void
      def remember(server, uri, buffer, version)
        server.versions[uri] = version
        server.changes[uri] = buffer.changes
        server.closed[uri] = buffer.closed_count
        server.texts[uri] = buffer.lines.dup if server.sync_kind == 2
      end

      # The one content change that turns the lines sent into the lines
      # now: the span between the common leading and trailing lines,
      # narrowed within its first and last lines to the bytes that differ
      # (on character boundaries, never overlapping), in zero-based lines
      # and UTF-16 characters. A span of whole lines starts and ends at
      # character 0; the end may be the line after the last, which the
      # text's final line ending makes valid.
      #: (Array[String], Array[String], String) -> Hash[String, untyped]
      def ranged_change(sent, lines, ending)
        limit = [sent.length, lines.length].min
        top = 0
        top += 1 while top < limit && sent[top] == lines[top]
        bottom = 0
        bottom += 1 while bottom < limit - top && sent[sent.length - 1 - bottom] == lines[lines.length - 1 - bottom]
        sent_end = sent.length - bottom
        lines_end = lines.length - bottom
        text = lines[top...lines_end].to_a.join(ending)
        if sent_end == top || lines_end == top
          text += ending if lines_end > top
          return content_change(top, 0, sent_end, 0, text)
        end
        first = sent[top].to_s
        last = sent[sent_end - 1].to_s
        head = shared_head(first, lines[top].to_s)
        tail = shared_tail(last, lines[lines_end - 1].to_s)
        tail = [tail, first.bytesize - head].min if sent_end - top == 1
        tail = [tail, lines[top].to_s.bytesize - head].min if lines_end - top == 1
        tail -= 1 while tail > 0 && continuation?(last, last.bytesize - tail)
        content_change(top, Domain::Utf8.utf16_length(first.byteslice(0, head).to_s), sent_end - 1, Domain::Utf8.utf16_length(last.byteslice(0, last.bytesize - tail).to_s), text.byteslice(head, text.bytesize - head - tail).to_s)
      end

      # The bytes two lines share at their start, backed off to a
      # character boundary.
      #: (String, String) -> Integer
      def shared_head(left, right)
        limit = [left.bytesize, right.bytesize].min
        count = 0
        count += 1 while count < limit && left.getbyte(count) == right.getbyte(count)
        count -= 1 while count > 0 && (continuation?(left, count) || continuation?(right, count))
        count
      end

      # The bytes two lines share at their end.
      #: (String, String) -> Integer
      def shared_tail(left, right)
        limit = [left.bytesize, right.bytesize].min
        count = 0
        count += 1 while count < limit && left.getbyte(left.bytesize - 1 - count) == right.getbyte(right.bytesize - 1 - count)
        count
      end

      # Whether the byte at index is inside a character, a UTF-8
      # continuation byte.
      #: (String, Integer) -> bool
      def continuation?(text, index)
        index < text.bytesize && (text.getbyte(index).to_i & 0xC0) == 0x80
      end

      # A content change replacing the range between two positions.
      #: (Integer, Integer, Integer, Integer, String) -> Hash[String, untyped]
      def content_change(start_line, start_character, end_line, end_character, text)
        { "range" => { "start" => { "line" => start_line, "character" => start_character }, "end" => { "line" => end_line, "character" => end_character } }, "text" => text }
      end

      # The file URI of a path, made absolute against the working
      # directory with its . and .. segments resolved, so one file has one
      # URI, every byte but unreserved ones and slashes escaped. The
      # protocol names documents by file URIs; the scheme and the slashes
      # are joined here, so no link appears in the source.
      #: (String) -> String
      def uri_of(path)
        absolute = PluginApi::Paths.absolute(working_dir, path)
        out = +FILE_SCHEME
        out << "//"
        i = 0
        while i < absolute.bytesize
          b = absolute.getbyte(i).to_i
          if unreserved?(b)
            out << b.chr
          else
            out << format("%%%02X", b)
          end
          i += 1
        end
        out
      end

      #: (Integer) -> bool
      def unreserved?(b)
        (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 45 || b == 46 || b == 95 || b == 126 || b == 47
      end

      # Sends a request and answers its id, 0 when the server takes no
      # input or the write crashed it: a request never sent is not in
      # flight, so no ask waits on it.
      #: (Domain::LanguageServer, String, untyped) -> Integer
      def request(server, name, params)
        id = server.take_id
        value = { "jsonrpc" => "2.0", "id" => id, "method" => name }
        value["params"] = params unless params.nil?
        deliver(server, value)
        server.handle == 0 ? 0 : id
      end

      #: (Domain::LanguageServer, String, untyped) -> void
      def notify(server, name, params)
        value = { "jsonrpc" => "2.0", "method" => name }
        value["params"] = params unless params.nil?
        deliver(server, value)
      end

      # Writes one message; a server whose input is broken has crashed.
      #: (Domain::LanguageServer, Hash[String, untyped]) -> void
      def deliver(server, value)
        return if server.handle == 0
        crash(server) unless @processes.write(server.handle, Domain::RpcFramer.frame(Json.generate(value)))
      end
    end
  end
end
