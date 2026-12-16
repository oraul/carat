require_relative "../ports/process_port"
require_relative "../ports/file_port"
require_relative "../ports/clock_port"
require_relative "../domain/completion_request"
require_relative "../domain/hover_request"
require_relative "../domain/definition_request"
require_relative "../domain/signature_request"
require_relative "../domain/symbol_request"
require_relative "../domain/language_server"
require_relative "../domain/file_uri"
require_relative "../domain/path_policy"
require_relative "../domain/rpc_framer"
require_relative "../domain/json"
require_relative "../domain/utf8"
require_relative "../plugin_api"
require_relative "../domain/buffer"

module Carat
  module Adapters
    # What the language gateway and its request clients (CompletionClient,
    # HoverClient, DefinitionClient, SignatureClient, SymbolClient) share:
    # the servers it runs (servers, kept in the order they started), the
    # transport to them (request, notify, deliver, cancel_request, and
    # crash for one whose input broke), the document URIs and positions
    # a request names (uri_of, position_params, the working directory
    # read once, and whether a path lies inside it), the one limit on how
    # long a request waits for its answer, and the five asks the clients
    # keep (the records the editor reads), so a server that ends is
    # forgotten by every ask at once (forget_server).
    class LanguageSession
      # How long a request waits for its answer, in seconds, before it is
      # cancelled.
      ANSWER_LIMIT = 2.0
      # How long a wanted completion or signature waits for no newer want.
      DEBOUNCE = 0.1
      # How long a picked candidate's documentation waits for no newer pick.
      SETTLE = 0.1

      # @rbs @servers: Array[untyped] # program objects behind a typed reader
      # @rbs @root: String
      # @rbs @escaped: Hash[String, bool]

      attr_reader :servers #: Array[untyped] # a list of program objects behind a typed reader
      attr_reader :processes #: Ports::ProcessPort
      attr_reader :files #: Ports::FilePort
      attr_reader :clock #: Ports::ClockPort
      attr_reader :completion #: Domain::CompletionRequest
      attr_reader :hover #: Domain::HoverRequest
      attr_reader :definition #: Domain::DefinitionRequest
      attr_reader :signature #: Domain::SignatureRequest
      attr_reader :symbols #: Domain::SymbolRequest

      #: (processes: Ports::ProcessPort, files: Ports::FilePort, clock: Ports::ClockPort, completion: Domain::CompletionRequest, hover: Domain::HoverRequest, definition: Domain::DefinitionRequest, signature: Domain::SignatureRequest, symbols: Domain::SymbolRequest) -> void
      def initialize(processes:, files:, clock:, completion:, hover:, definition:, signature:, symbols:)
        @processes = processes
        @files = files
        @clock = clock
        @completion = completion
        @hover = hover
        @definition = definition
        @signature = signature
        @symbols = symbols
        @servers = []
        @root = ""
        @escaped = { "" => true }
        @escaped.clear
      end

      # The server at an index, typed: the list is Array[untyped].
      #: (Integer) -> Domain::LanguageServer
      def server_at(index)
        @servers[index]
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

      # The document and position params of a request at the end of the
      # prefix, the line's text before the cursor on row, the column
      # counted in UTF-16 units.
      #: (String, Integer, String) -> Hash[String, untyped] # a JSON object's values are of several types
      def position_params(path, row, prefix)
        { "textDocument" => { "uri" => uri_of(path) }, "position" => { "line" => row, "character" => Domain::Utf8.utf16_length(prefix) } }
      end

      # Sends $/cancelRequest for the id to the language's server;
      # nothing for id 0 or no server. Answers 0, the id of no request in
      # flight, for the caller to store.
      #: (String, Integer) -> Integer
      def cancel_request(language, id)
        return 0 if id == 0
        server = server_for(language)
        notify(server, "$/cancelRequest", { "id" => id }) unless server.nil?
        0
      end

      # The file URI of a path, made absolute against the working
      # directory with its . and .. segments resolved, so one file has one
      # URI (Domain::FileUri writes it).
      #: (String) -> String
      def uri_of(path)
        Domain::FileUri.uri_of(PluginApi::Paths.absolute(working_dir, path))
      end

      # The working directory, read once: nothing changes it while the
      # editor runs (there is no :cd).
      #: () -> String
      def working_dir
        @root = @files.cwd if @root.empty?
        @root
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

      # Sends a request and answers its id, 0 when the server takes no
      # input or the write crashed it: a request never sent is not in
      # flight, so no ask waits on it.
      #: (Domain::LanguageServer, String, untyped) -> Integer # a JSON value of a language server's message is mixed
      def request(server, name, params)
        id = server.take_id
        value = { "jsonrpc" => "2.0", "id" => id, "method" => name }
        value["params"] = params unless params.nil?
        deliver(server, Json.generate(value))
        server.handle == 0 ? 0 : id
      end

      #: (Domain::LanguageServer, String, untyped) -> void # a JSON value of a language server's message is mixed
      def notify(server, name, params)
        value = { "jsonrpc" => "2.0", "method" => name }
        value["params"] = params unless params.nil?
        deliver(server, Json.generate(value))
        nil
      end

      # Writes one message, the JSON text of its object; a server whose
      # input is broken has crashed.
      #: (Domain::LanguageServer, String) -> void
      def deliver(server, body)
        return if server.handle == 0
        crash(server) unless @processes.write(server.handle, Domain::RpcFramer.frame(body))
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

      # A server that runs no more answers no request kind more: each ask
      # drops its language, and a request in flight to it is forgotten
      # (the completion's resolvers and the resolve in flight too).
      #: (Domain::LanguageServer) -> void
      def forget_server(server)
        language = server.language
        completion.languages.delete(language)
        completion.resolvers.delete(language)
        if completion.language == language
          completion.sent_id = 0
          completion.docs.sent_id = 0
        end
        hover.languages.delete(language)
        hover.sent_id = 0 if hover.language == language
        definition.languages.delete(language)
        definition.sent_id = 0 if definition.language == language
        signature.languages.delete(language)
        signature.sent_id = 0 if signature.language == language
        symbols.languages.delete(language)
        symbols.forget if symbols.language == language
        nil
      end

      private

      # Whether an absolute path, with every link resolved, lies under the
      # working directory resolved. Only the answer outside is kept, per
      # path: a link out of the project stays out, and the idle tick stays
      # off the disk for it; an answer inside is asked again at each call,
      # since a file may be replaced by a link later (sync_buffer asks
      # again before it sends a change or a save). A path that exists but
      # whose links, or whose working directory's, cannot be resolved is
      # taken as outside; one nothing is at yet is judged by its name
      # alone and asked again.
      #: (String) -> bool
      def resolved_inside?(absolute)
        return false if @escaped.key?(absolute)
        real = ""
        root = ""
        begin
          real = @files.real_path(absolute)
          root = @files.real_path(working_dir)
        rescue StandardError
          return !@files.stat(absolute).exists
        end
        return true if Domain::PathPolicy.inside?(root, real)
        @escaped[absolute] = true
        false
      end
    end
  end
end
