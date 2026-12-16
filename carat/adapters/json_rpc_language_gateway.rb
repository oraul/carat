require_relative "../ports/language_service_port"
require_relative "../ports/clock_port"
require_relative "../domain/notices"
require_relative "../domain/control_text"
require_relative "language_session"
require_relative "completion_client"
require_relative "hover_client"
require_relative "definition_client"
require_relative "signature_client"
require_relative "symbol_client"
require_relative "../domain/mode"
require_relative "../domain/json"
require_relative "../domain/trusted_roots"
require_relative "../domain/line_delta"
require_relative "../domain/buffer_list"
require_relative "../domain/service_message"
require_relative "../domain/status_slots"
require_relative "../ports/message_queue_port"

module Carat
  module Adapters
    # The language server client: speaks JSON-RPC to one server per language
    # through the process port and reads what the servers' reader threads
    # queued, only when the editor is idle (InputController's tick), so a key
    # never waits on a server or pays for one. A server starts for the current
    # buffer's file type when language.<type>.lsp names a command (or a
    # language.<type>.lsp.root line whose root covers the working directory
    # names one, words_of) and the working directory is under a trusted root
    # (trusted?), since a server such as ruby-lsp runs the project's own code;
    # in any other directory the lsp slot reads untrusted until :LspStart. Once
    # a server answered initialize it is told about each buffer of its file type
    # with a path under the working directory (inside_root?): didOpen, didChange
    # when the buffer's change counters moved (by the textDocumentSync kind its
    # initialize result announced: under 2 one ranged change from the lines last
    # sent, under 1 the whole text, under any other kind none), didSave after
    # SaveFile wrote it (a save made while it started, after its didOpen), and
    # didClose when the buffer is gone. Its output is untrusted: a body that is
    # not a JSON object is dropped, at most DRAIN_LIMIT messages are read per
    # tick, and the name and every diagnostic message are stripped of control
    # characters and capped (Domain::ControlText). A publish for a document the
    # server was told is open (any other is dropped) is handed at the next idle
    # tick to the buffers of its file, which draw it as signs and the cursor
    # line's message, and the current buffer's counts go to the bar's
    # diagnostics slot. A server whose initialize failed is stopped as crashed.
    # Each request kind is its own collaborator over the shared LanguageSession
    # and is polled, offered the capabilities of a server that initialized, and
    # handed the answers to its request in turn: CompletionClient (completion
    # and resolve), HoverClient, DefinitionClient, SignatureClient, and
    # SymbolClient.
    class JsonRpcLanguageGateway < Ports::LanguageServicePort
      DRAIN_LIMIT = 64
      NAME_LIMIT = 32
      MESSAGE_LIMIT = 500
      NOTICE_LIMIT = 200
      DIAGNOSTIC_LIMIT = 1000
      METHOD_NOT_FOUND = -32_601
      # What follows language.<type>.lsp in the key of a root's command.
      ROOT_SUFFIX = ".root"
      # Server requests answered with a null result; any other gets
      # METHOD_NOT_FOUND.
      NULL_REQUESTS = ["window/workDoneProgress/create", "client/registerCapability", "client/unregisterCapability"]
      # The textDocumentSync kinds a server announces: the whole text of a
      # changed document, or the range that changed.
      SYNC_FULL = 1
      SYNC_INCREMENTAL = 2
      # @rbs @session: LanguageSession
      # @rbs @servers: Array[untyped] # program objects behind a typed reader
      # @rbs @completions: CompletionClient
      # @rbs @hovers: HoverClient
      # @rbs @definitions: DefinitionClient
      # @rbs @signatures: SignatureClient
      # @rbs @outlines: SymbolClient
      # @rbs @refused: Array[String]
      # @rbs @saves: Array[Integer]
      # @rbs @trust: Symbol
      # @rbs @languages: Array[String]
      # @rbs @heads: Array[String]
      # @rbs @published: Array[String]
      # @rbs @followed: String

      attr_reader :processes #: Ports::ProcessPort
      attr_reader :messages #: Ports::MessageQueuePort
      attr_reader :files #: Ports::FilePort
      attr_reader :buffers #: Domain::BufferList
      attr_reader :config #: Domain::Config
      attr_reader :slots #: Domain::StatusSlots
      attr_reader :clock #: Ports::ClockPort
      attr_reader :session #: LanguageSession
      attr_reader :completions #: CompletionClient
      attr_reader :hovers #: HoverClient
      attr_reader :definitions #: DefinitionClient
      attr_reader :signatures #: SignatureClient
      attr_reader :outlines #: SymbolClient
      attr_reader :notices #: Domain::Notices

      #: (processes: Ports::ProcessPort, messages: Ports::MessageQueuePort, files: Ports::FilePort, buffers: Domain::BufferList, config: Domain::Config, slots: Domain::StatusSlots, clock: Ports::ClockPort, notices: Domain::Notices, session: LanguageSession, completions: CompletionClient, hovers: HoverClient, definitions: DefinitionClient, signatures: SignatureClient, outlines: SymbolClient) -> void
      def initialize(processes:, messages:, files:, buffers:, config:, slots:, clock:, notices:, session:, completions:, hovers:, definitions:, signatures:, outlines:)
        @notices = notices
        @processes = processes
        @messages = messages
        @files = files
        @buffers = buffers
        @config = config
        @slots = slots
        @clock = clock
        @session = session
        @servers = session.servers
        @completions = completions
        @hovers = hovers
        @definitions = definitions
        @signatures = signatures
        @outlines = outlines
        @refused = []
        @saves = []
        @trust = :unknown
        @languages = [""]
        @languages.clear
        @heads = [""]
        @heads.clear
        @published = []
        @followed = ""
      end

      #: (Domain::EditorState) -> bool
      def poll(state)
        changed = drain
        draw_published(state.options.icons)
        changed = @slots.count_diagnostics(state.buffer.diagnostics) || changed
        language = state.buffer.filetype
        current = @session.server_for(language)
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
          server = @session.server_at(i)
          sync(server) if server.running?
          i += 1
        end
        settle_saves
        @completions.poll(state)
        @hovers.poll(state)
        @definitions.poll(state)
        @signatures.poll(state)
        @outlines.poll(state)
        return hold(language) || changed if held
        show(current) || changed
      end

      # Starts the current buffer's server when none runs for its
      # language, in any directory: the explicit start an untrusted
      # directory waits for. A server that crashed or was stopped (handle
      # 0) runs no more: its entry is dropped and a new one launched.
      # Answers the message to show, "" when a server starts or already
      # runs.
      #: (Domain::EditorState) -> String
      def start(state)
        language = state.buffer.filetype
        return no_server unless command?(language)
        server = @session.server_for(language)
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

      # Answers whether a request kind is owed a tick: a wanted completion
      # or documentation, a hover, definition, signature, or symbols ask
      # not yet sent, or a request in flight.
      #: () -> bool
      def waiting?
        @completions.waiting? || @hovers.waiting? || @definitions.waiting? || @signatures.waiting? || @outlines.waiting?
      end

      #: (Domain::Buffer) -> void
      def saved(buffer)
        @saves << buffer.id unless @saves.include?(buffer.id)
        nil
      end

      #: (Domain::EditorState) -> String
      def restart(state)
        stop
        i = 0
        while i < @servers.length
          clear_shown(@session.server_at(i).language)
          i += 1
        end
        @servers.clear
        @refused.clear
        language = state.buffer.filetype
        return no_server unless command?(language)
        started(language, launch(language))
      end

      # Stops every server that runs: each forgets its asks, is sent
      # shutdown and exit, and has its process stopped through the process
      # port (which ends it with TERM); the bar then follows the first
      # server listed, if any.
      #: () -> void
      def stop
        i = 0
        while i < @servers.length
          server = @session.server_at(i)
          i += 1
          next if server.handle == 0
          @session.forget_server(server)
          @session.request(server, "shutdown", nil)
          @session.notify(server, "exit", nil)
          @processes.stop(server.handle)
          server.handle = 0
          server.state = :stopped
        end
        show(@servers.empty? ? nil : @session.server_at(0))
      end

      # The diagnostics a server published for a path, in its order.
      #: (String) -> Domain::DiagnosticList
      def diagnostics(path)
        listed(@session.uri_of(path))
      end

      # The asks the clients keep, the records the editor reads, as the
      # session holds them.
      #: () -> Domain::CompletionRequest
      def completion
        @session.completion
      end

      #: () -> Domain::HoverRequest
      def hover
        @session.hover
      end

      #: () -> Domain::DefinitionRequest
      def definition
        @session.definition
      end

      #: () -> Domain::SignatureRequest
      def signature
        @session.signature
      end

      #: () -> Domain::SymbolRequest
      def symbols
        @session.symbols
      end

      # The server of a language, or nil.
      #: (String) -> Domain::LanguageServer?
      def server_for(language)
        @session.server_for(language)
      end

      # What a server's JSON value holds, read into typed values before any
      # typed method sees it. They are class methods, public: Spinel gives a
      # private method an entry that an untyped argument widens, and a JSON
      # value is genuinely mixed.

      # The string at a key of an object, "" for anything else.
      #: (untyped, String) -> String # a JSON value of a language server's message is mixed
      def self.server_text(object, key)
        value = Json.field(object, key)
        value.is_a?(String) ? value.to_s : ""
      end

      # The non-negative integer at a key of an object, the integer part of
      # a float that is in range (whole_part), 0 for anything else.
      #: (untyped, String) -> Integer # a JSON value of a language server's message is mixed
      def self.server_count(object, key)
        value = Json.field(object, key)
        return [value.to_i, 0].max if value.is_a?(Integer)
        value.is_a?(Float) ? [whole_part(value.to_f), 0].max : 0
      end

      # The percent of a progress report, 0 to 100, -1 when it gives none. A
      # Float reads as an Integer does: 100 from 100.0 up (Infinity, 1e30
      # too), 0 from 0.0 down, its integer part between; a NaN fails both
      # comparisons and whole_part reads it as 0.
      #: (untyped) -> Integer # a JSON value of a language server's message is mixed
      def self.percent_given(report)
        percent = Json.field(report, "percentage")
        return bounded_to(percent.to_i, 0, 100) if percent.is_a?(Integer)
        return -1 unless percent.is_a?(Float)
        value = percent.to_f
        return 100 if value >= 100.0
        return 0 if value <= 0.0
        bounded_to(whole_part(value), 0, 100)
      end

      # The integer part of a float a server wrote, only when it lies between
      # the bounds of a 32-bit integer; 0 for any other (Infinity from 1e999,
      # 1e30, a NaN), which never reaches Float#to_i. The comparisons alone
      # decide, as a NaN fails them.
      #: (Float) -> Integer
      def self.whole_part(value)
        return 0 unless value < 2147483647.0
        return 0 unless value > -2147483648.0
        value.to_i
      end

      # Whether the lines a document's server was last sent equal the
      # buffer's, compared in place: nothing is copied. A class method,
      # public, as the ones above: the domain keeps the sent lines in a hash
      # Spinel reads untyped, so each is converted where it is compared.
      #: (Domain::LanguageServer, String, Array[String]) -> bool
      def self.sent_unchanged?(server, uri, lines)
        sent = server.texts[uri]
        return false unless sent.is_a?(Array)
        return false if sent.length != lines.length
        i = 0
        while i < sent.length
          return false if sent[i].to_s != lines[i]
          i += 1
        end
        true
      end

      #: (Integer, Integer, Integer) -> Integer
      def self.bounded_to(value, low, high)
        return low if value < low
        return high if value > high
        value
      end

      # The textDocumentSync kind a server announced in its capabilities: a
      # number, or the options object's change; 0 (none) for anything else.
      #: (untyped) -> Integer # a JSON value of a language server's message is mixed
      def self.sync_kind_of(caps)
        value = Json.field(caps, "textDocumentSync")
        change = value.is_a?(Hash) ? Json.field(value, "change") : value
        change.is_a?(Integer) ? change.to_i : 0
      end

      # The body that answers a server's request with the id it gave, a
      # null result for the requests in NULL_REQUESTS and METHOD_NOT_FOUND
      # for any other; "" when the id is neither a number nor a string.
      #: (String, untyped) -> String # a JSON value of a language server's message is mixed
      def self.reply_body(name, id)
        return "" unless id.is_a?(Integer) || id.is_a?(String)
        if NULL_REQUESTS.include?(name)
          Json.generate({ "jsonrpc" => "2.0", "id" => id, "result" => nil })
        else
          Json.generate({ "jsonrpc" => "2.0", "id" => id, "error" => { "code" => METHOD_NOT_FOUND, "message" => "not supported" } })
        end
      end

      # The diagnostics of a publish, at most DIAGNOSTIC_LIMIT, the ones that
      # are not objects with a start left out.
      #: (untyped) -> Domain::DiagnosticList # a JSON value of a language server's message is mixed
      def self.diagnostics_of(list)
        values = Domain::DiagnosticList.new
        return values unless list.is_a?(Array)
        list.each do |item|
          break if values.count >= DIAGNOSTIC_LIMIT
          next unless item.is_a?(Hash)
          start = Json.field(Json.field(item, "range"), "start")
          next unless start.is_a?(Hash)
          severity = Json.field(item, "severity")
          values.add(Domain::Diagnostic.new(row: server_count(start, "line"), col: server_count(start, "character"), severity: severity.is_a?(Integer) ? bounded_to(severity.to_i, 1, 4) : 1, message: Domain::ControlText.line(server_text(item, "message"), MESSAGE_LIMIT)))
        end
        values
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
          list = @session.server_at(i).diagnostics[uri]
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
          if @session.server_at(i).language == language
            @servers.delete_at(i)
            return
          end
          i += 1
        end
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
        server.init_id = @session.request(server, "initialize", initialize_params)
        server
      end

      #: () -> Hash[String, untyped] # a JSON object's values are of several types
      def initialize_params
        root = @session.uri_of(@session.working_dir)
        sync = { "didSave" => true, "dynamicRegistration" => false }
        item = { "snippetSupport" => false, "documentationFormat" => ["markdown", "plaintext"], "resolveSupport" => { "properties" => ["documentation"] } }
        completion = { "completionItem" => item, "contextSupport" => true }
        hover = { "contentFormat" => ["markdown", "plaintext"], "dynamicRegistration" => false }
        signature_help = { "signatureInformation" => { "parameterInformation" => { "labelOffsetSupport" => true }, "activeParameterSupport" => true }, "dynamicRegistration" => false }
        document = { "synchronization" => sync, "publishDiagnostics" => { "relatedInformation" => false }, "completion" => completion, "hover" => hover, "definition" => { "linkSupport" => true, "dynamicRegistration" => false }, "signatureHelp" => signature_help, "documentSymbol" => { "hierarchicalDocumentSymbolSupport" => true, "dynamicRegistration" => false } }
        capabilities = { "textDocument" => document, "window" => { "workDoneProgress" => true } }
        { "processId" => nil, "clientInfo" => { "name" => "carat" }, "rootUri" => root, "capabilities" => capabilities, "workspaceFolders" => [{ "uri" => root, "name" => File.basename(@session.working_dir) }] }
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
          message = queued_message
          break if message.nil?
          handle(message)
          count += 1
        end
        count > 0
      end

      # The oldest message of the queue, nil when there is none.
      #: () -> Domain::ServiceMessage?
      def queued_message
        message = @messages.pop
        return message if message.is_a?(Domain::ServiceMessage)
        nil
      end

      #: (Domain::ServiceMessage) -> void
      def handle(message)
        server = by_handle(message.handle)
        return nil if server.nil?
        if message.body?
          receive(server, message.text)
        else
          @session.crash(server)
        end
        nil
      end

      #: (Integer) -> Domain::LanguageServer?
      def by_handle(handle)
        return nil if handle == 0
        i = 0
        while i < @servers.length
          return @session.server_at(i) if @session.server_at(i).handle == handle
          i += 1
        end
        nil
      end

      # One message of a server: a request it made is answered, a
      # notification is shown or kept, the answer to initialize makes the
      # server ready, and any other answer goes to the ask that waits for
      # it. The JSON values are read into typed ones here and by the class
      # methods, so no private method takes one.
      #: (Domain::LanguageServer, String) -> void
      def receive(server, text)
        value = parse(text)
        return nil unless value.is_a?(Hash)
        name = Json.field(value, "method")
        id = Json.field(value, "id")
        if name.is_a?(String)
          if value.key?("id")
            body = JsonRpcLanguageGateway.reply_body(name.to_s, id)
            @session.deliver(server, body) unless body.empty?
          else
            params = Json.field(value, "params")
            method = name.to_s
            if method == "$/progress"
              report = Json.field(params, "value")
              if report.is_a?(Hash)
                progress(server, JsonRpcLanguageGateway.server_text(report, "kind"), JsonRpcLanguageGateway.percent_given(report), JsonRpcLanguageGateway.server_text(report, "title"), JsonRpcLanguageGateway.server_text(report, "message"))
              end
            elsif method == "textDocument/publishDiagnostics"
              list = Json.field(params, "diagnostics")
              if Json.field(params, "uri").is_a?(String) && list.is_a?(Array)
                uri = JsonRpcLanguageGateway.server_text(params, "uri")
                if server.versions.key?(uri)
                  published(server, uri, JsonRpcLanguageGateway.diagnostics_of(list))
                end
              end
            elsif method == "window/showMessage"
              shown(JsonRpcLanguageGateway.server_count(params, "type"), JsonRpcLanguageGateway.server_text(params, "message"))
            end
          end
        elsif id == server.init_id && server.state == :starting
          result = Json.field(value, "result")
          if value.key?("error") || !result.is_a?(Hash)
            @session.crash(server)
          else
            caps = Json.field(result, "capabilities")
            adopt(server, JsonRpcLanguageGateway.server_text(Json.field(result, "serverInfo"), "name"), JsonRpcLanguageGateway.sync_kind_of(caps))
            @completions.offer(server, caps)
            @hovers.offer(server, caps)
            @definitions.offer(server, caps)
            @signatures.offer(server, caps)
            @outlines.offer(server, caps)
            ready(server)
          end
        else
          result = value.key?("error") ? nil : Json.field(value, "result")
          @completions.settled?(server, id, result) || @hovers.settled?(server, id, result) || @definitions.settled?(server, id, result) || @signatures.settled?(server, id, result) || @outlines.settled?(server, id, result)
        end
        nil
      end

      # The JSON value of a body, or nil when it is not JSON.
      #: (String) -> untyped # a JSON value of a language server's message is mixed
      def parse(text)
        Json.parse(text)
      rescue Json::Error
        nil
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
          uri = @session.uri_of(path)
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

      # The initialize result of a server: its name, stripped, and the
      # textDocumentSync kind it announced.
      #: (Domain::LanguageServer, String, Integer) -> void
      def adopt(server, name, kind)
        stripped = Domain::ControlText.strip(name, NAME_LIMIT)
        server.name = stripped unless stripped.empty?
        server.sync_kind = kind
        nil
      end

      # The server answered initialize and every request kind took what it
      # offers: it is ready, and told so.
      #: (Domain::LanguageServer) -> void
      def ready(server)
        server.state = :ready
        @session.notify(server, "initialized", {})
        nil
      end

      # A server's message as a notification: type 1 an error, 2 a
      # warning, anything else information; its text on one line without
      # escape sequences, cut to NOTICE_LIMIT bytes.
      #: (Integer, String) -> void
      def shown(type, message)
        text = Domain::ControlText.plain(message, NOTICE_LIMIT).strip
        return nil if text.empty?
        level = Domain::MessageHistory::INFO
        level = Domain::MessageHistory::ERROR if type == 1
        level = Domain::MessageHistory::WARNING if type == 2
        @notices.add(text, level, @clock.now)
        nil
      end

      # A work-done progress report: begin and end count the reports that
      # run, and the percent (-1 for none) is the last one given. The bar
      # shows only the reports of the server it follows (show).
      #: (Domain::LanguageServer, String, Integer, String, String) -> void
      def progress(server, kind, given, title, message)
        return nil unless server.running?
        @slots.set_progress(kind == "begin" ? title : "", message, given, @clock.now) if kind != "end" && server.language == @followed
        if kind == "begin"
          server.tasks = server.tasks + 1
          server.percent = 0
        elsif kind == "end"
          server.tasks = server.tasks - 1 if server.tasks > 0
        end
        server.percent = given if given >= 0
        server.state = server.tasks > 0 ? :indexing : :ready
        nil
      end

      # Keeps a file's diagnostics as values, replacing its earlier ones.
      # receive calls it only for a document the server was told is open
      # (its versions, which a didClose forgets), before it builds the
      # list, so a server cannot make the editor build or keep diagnostics
      # for any number of URIs.
      #: (Domain::LanguageServer, String, Domain::DiagnosticList) -> void
      def published(server, uri, values)
        server.diagnostics[uri] = values
        @published << uri unless @published.include?(uri)
        nil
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
          @session.notify(server, "textDocument/didClose", { "textDocument" => { "uri" => uri } })
          server.forget(uri)
        end
      end

      # Tells the server about one buffer: didOpen at first sight, then
      # didChange when it changed, and didSave after a write, the first
      # sync included, so a save made while the server started follows
      # its didOpen. A buffer outside the working directory is never
      # opened, so no document notification names it; a request made in
      # it still names its URI. A document sent whose file has become a
      # link out of the working directory gets no change or save: it is
      # closed instead.
      #: (Domain::LanguageServer, Domain::Buffer) -> void
      def sync_buffer(server, buffer)
        path = buffer.path_text
        return if path.empty?
        uri = @session.uri_of(path)
        version = server.versions[uri]
        return if version.nil? && !@session.inside_root?(path)
        changed = !version.nil? && (server.changes[uri] != buffer.changes || server.closed[uri] != buffer.closed_count)
        saved = @saves.include?(buffer.id)
        # A document sent whose file is now a link out of the project is
        # not marked seen: the sweep of the tick closes it.
        return if !version.nil? && (changed || saved) && !@session.inside_root?(path)
        server.seen[uri] = server.tick
        if version.nil?
          remember(server, uri, buffer, 1)
          @session.notify(server, "textDocument/didOpen", { "textDocument" => { "uri" => uri, "languageId" => server.language, "version" => 1, "text" => buffer.to_text } })
        elsif changed
          send_change(server, uri, buffer, version.to_i)
        end
        @session.notify(server, "textDocument/didSave", { "textDocument" => { "uri" => uri } }) if saved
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
        server = @session.server_for(buffer.filetype)
        !server.nil? && server.state == :starting
      end

      # Sends a changed buffer by the server's sync kind: the whole text
      # under SYNC_FULL; under SYNC_INCREMENTAL one ranged change from the
      # lines last sent, the whole text when the line ending changed (the
      # lines may be the same then), or nothing when the text is the same
      # again (the version kept); no didChange under any other kind. The
      # counters are stored each time.
      #: (Domain::LanguageServer, String, Domain::Buffer, Integer) -> void
      def send_change(server, uri, buffer, version)
        change = content_changes(server, uri, buffer)
        if change.empty?
          remember(server, uri, buffer, version)
          return
        end
        remember(server, uri, buffer, version + 1)
        @session.notify(server, "textDocument/didChange", { "textDocument" => { "uri" => uri, "version" => version + 1 }, "contentChanges" => [change] })
      end

      # The one content change that brings the server's copy of a document
      # to the buffer's text by the sync kind, an empty hash for none.
      #: (Domain::LanguageServer, String, Domain::Buffer) -> Hash[String, untyped] # a JSON object's values are of several types
      def content_changes(server, uri, buffer)
        kind = server.sync_kind
        change = {}
        if kind == SYNC_FULL
          change["text"] = buffer.to_text
          return change
        end
        return change if kind != SYNC_INCREMENTAL || !server.texts.key?(uri)
        if server.endings[uri] != buffer.line_ending
          change["text"] = buffer.to_text
          return change
        end
        return change if self.class.sent_unchanged?(server, uri, buffer.lines)
        Domain::LineDelta.change(sent_lines(server, uri), buffer.lines, buffer.line_ending)
      end

      # The lines a document's server was last sent, as strings: the
      # domain keeps them in a hash Spinel reads untyped.
      #: (Domain::LanguageServer, String) -> Array[String]
      def sent_lines(server, uri)
        sent = server.texts[uri]
        out = []
        return out unless sent.is_a?(Array)
        i = 0
        while i < sent.length
          out << sent[i].to_s
          i += 1
        end
        out
      end

      # Stores what a document's server was sent: the version, the
      # buffer's change counters, and under incremental sync a copy of its
      # line array (the strings shared, since a line is never changed in
      # place) and its line ending.
      #: (Domain::LanguageServer, String, Domain::Buffer, Integer) -> void
      def remember(server, uri, buffer, version)
        server.versions[uri] = version
        server.changes[uri] = buffer.changes
        server.closed[uri] = buffer.closed_count
        return unless server.sync_kind == SYNC_INCREMENTAL
        server.texts[uri] = buffer.lines.dup
        server.endings[uri] = buffer.line_ending
      end
    end
  end
end
