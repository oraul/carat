# Checks the rules the Spinel compiler does not enforce by itself:
# the layer dependency rule, the plugin rule (a plugin requires only
# carat/plugin_api.rb and its own directory; the generated registry may
# require any plugin), forbidden constructs, hard-coded bindings, Vim
# messages spelled in a second file, defs replacing a reader, and the
# coverage of docs/codebase-map.md.
# Prints every violation; the snapshot is the empty report.
require_relative "../carat/testing"
require_relative "../carat/domain/json"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module LintTest
  # The rank of each layer: a file may name or require only its own rank or
  # a lower one. The plugin API sits in the innermost ring beside the
  # entities; ports rank below the use cases that depend on them; the
  # doubles and the drivers both sit at the edge and never name each other.
  LAYER_RANK = {
    "domain" => 0,
    "plugin_api" => 0,
    "ports" => 1,
    "use_cases" => 2,
    "adapters" => 3,
    "doubles" => 4,
    "drivers" => 4,
    "plugins" => 9
  }

  # The namespace that names each layer in code.
  NAMESPACE_LAYER = [
    ["Domain::", "domain"],
    ["PluginApi::", "plugin_api"],
    ["Ports::", "ports"],
    ["UseCases::", "use_cases"],
    ["Adapters::", "adapters"],
    ["Doubles::", "doubles"],
    ["Drivers::", "drivers"],
    ["Plugins::", "plugins"]
  ]

  FORBIDDEN = [
    ["eval(", "eval is not compiled by Spinel"],
    ["instance_eval", "instance_eval is not compiled by Spinel"],
    ["class_eval", "class_eval is not compiled by Spinel"],
    ["method_missing", "method_missing is not compiled by Spinel"],
    ["define_method", "define_method under a runtime condition is refused by Spinel"],
    ["instance_variable_get", "computed ivar access is not compiled by Spinel"],
    ["instance_variable_set", "computed ivar access is not compiled by Spinel"],
    ["const_get", "const_get answers a boxed value of any constant; carat keeps its values typed"],
    ["IO.popen", "IO.popen is refused by Spinel; use Process.spawn with IO.pipe"],
    ["require \"json\"", "use Carat::Json, Spinel bundles no json library"],
    ["require 'json'", "use Carat::Json, Spinel bundles no json library"],
    ["Ractor", "Ractor is not available in Spinel"]
  ]

  # Spinel's bundled tmpdir package, which open3 and tempfile require, holds a
  # method whose own body makes spinel-doctor warn ("unresolved call 'delete'
  # on int receiver"), and a Spinel warning fails make diagnose
  # (docs/spinel-notes.md). No file of the library, the executables, the
  # tests, or the benchmark requires one of them.
  TMPDIR_REQUIRES = [
    ["require \"open3\"", "open3 pulls in Spinel's tmpdir package, which makes spinel-doctor warn; use Process.spawn with IO.pipe"],
    ["require \"tmpdir\"", "tmpdir makes spinel-doctor warn about its own delete on a nil suffix"],
    ["require \"tempfile\"", "tempfile pulls in Spinel's tmpdir package, which makes spinel-doctor warn"]
  ]

  # A buffer's line array changes only inside carat/domain/buffer.rb,
  # through its primitives. Anywhere else, in the library, the executables,
  # and the tests, assigning lines, assigning one of its elements, or calling
  # a mutating method on it is a violation.
  LINES_MUTATORS = ["<<", ".insert(", ".delete_at(", ".push(", ".append(", ".prepend(", ".pop", ".shift", ".unshift(", ".concat(", ".clear", ".replace(", ".slice!(", ".delete(", ".delete_if", ".keep_if", ".fill(", ".map!", ".collect!", ".select!", ".filter!", ".reject!", ".sort!", ".sort_by!", ".reverse!", ".compact!", ".flatten!", ".uniq!", ".rotate!", ".shuffle!"]

  #: (String) -> bool
  def self.assigns?(tail)
    tail.start_with?("=") && !tail.start_with?("==") && !tail.start_with?("=~")
  end

  #: (String) -> bool
  def self.lines_mutation?(stripped)
    rest = stripped
    at = rest.index(".lines")
    until at.nil?
      rest = rest[(at + 6)..-1]
      unless rest.match?(/\A[A-Za-z0-9_?!]/)
        tail = rest.lstrip
        return true if assigns?(tail)
        if tail.start_with?("[")
          close = tail.index("]")
          return true if !close.nil? && assigns?(tail[(close + 1)..-1].lstrip)
        end
        LINES_MUTATORS.each { |m| return true if tail.start_with?(m) }
      end
      at = rest.index(".lines")
    end
    false
  end

  # A plugin names nothing of the editor's layers, even without requiring
  # it: the namespaces of the entities, ports, use cases, adapters, drivers,
  # and doubles are refused outside comments.
  PLUGIN_REFERENCES = ["Domain::", "Ports::", "UseCases::", "Adapters::", "Drivers::", "Doubles::"]

  #: (untyped) -> bool # a table value is mixed
  def self.plugin_reference?(stripped)
    return false if stripped.start_with?("#")
    PLUGIN_REFERENCES.each { |name| return true if stripped.include?(name) }
    false
  end

  # The editor never knows which container tool runs: no use case, plugin,
  # or value (the domain, the use cases, the plugins, and the plugin API)
  # names docker, podman, or nerdctl in code, the adapter that builds the
  # command line being the one place that does. A comment is not code, and
  # a longer word (dockerfile, DOCKER_HOST) is another name. The reason for
  # a refused line, or "".
  #: (String, untyped) -> String # a table value is mixed
  def self.tool_name_problem(path, stripped)
    layer = layer_of(path)
    return "" unless layer == "domain" || layer == "use_cases" || layer == "plugins" || layer == "plugin_api"
    code = stripped.split(" #")[0].to_s.downcase
    return "" unless code.match?(/(\A|[^a-z0-9_])(docker|podman|nerdctl)(\z|[^a-z0-9_])/)
    name = "docker"
    name = "podman" if code.include?("podman")
    name = "nerdctl" if code.include?("nerdctl")
    "names the container tool #{name}; the editor never knows which tool runs"
  end

  # A concern (a module under carat/<layer>/concerns/) holds behavior only:
  # no instance variables, no constructor, no extend, no included hook, and
  # no define_method; the reason for a refused line, or "".
  #: (untyped) -> String # a table value is mixed
  def self.concern_problem(stripped)
    return "" if stripped.start_with?("#")
    return "a concern has no instance variables" if stripped.match?(/(^|[^A-Za-z0-9_"])@[a-z_]/)
    return "a concern has no constructor" if stripped.start_with?("def initialize")
    return "a concern does not extend" if stripped.start_with?("extend ")
    return "a concern has no included hook" if stripped.include?("included do")
    return "a concern does not define methods at run time" if stripped.include?("define_method")
    ""
  end

  # The names of the methods a class body in text defines, from the line
  # opening the class to the end of its indentation level.
  #: (String, String) -> Array[String]
  def self.defs_of(text, opener)
    names = []
    inside = false
    indent = 0
    text.each_line do |line|
      if !inside && line.strip.start_with?(opener)
        inside = true
        indent = line[/\A */].length
        next
      end
      next unless inside
      break if line.strip == "end" && line[/\A */].length == indent
      stripped = line.strip
      if stripped.start_with?("def ") && line[/\A */].length == indent + 2
        names << stripped.sub("def ", "").split("(")[0].strip
      end
    end
    names
  end

  #: (String) -> String
  def self.layer_of(path)
    return "plugin_api" if path == "carat/plugin_api.rb"
    parts = path.split("/")
    return nil unless parts[0] == "carat" && parts.length > 2
    parts[1]
  end

  # The code of a line: string literals emptied and a trailing comment
  # dropped, so a namespace inside a string or a comment is not a reference.
  #: (untyped) -> String # a table value is mixed
  def self.code_of(line)
    text = line.to_s
    out = +""
    quote = ""
    i = 0
    while i < text.length
      ch = text[i, 1]
      if quote.empty?
        break if ch == "#"
        quote = ch if ch == "\"" || ch == "'"
        out << ch
      elsif ch == "\\"
        i += 1
      elsif ch == quote
        quote = ""
        out << ch
      end
      i += 1
    end
    out
  end

  # Why a line of code in a file of the layer names a layer it may not, or
  # "": a lower layer naming a higher one, the doubles and the drivers
  # naming each other, and the plugin API naming any layer.
  #: (String, String) -> String
  def self.reference_problem(from_layer, code)
    return "" unless LAYER_RANK.key?(from_layer) && from_layer != "plugins"
    NAMESPACE_LAYER.each do |namespace, layer|
      next unless code.include?(namespace)
      next if layer == from_layer
      return "the plugin API names no layer" if from_layer == "plugin_api"
      return "#{from_layer} may not name #{layer} (outer layer)" if LAYER_RANK[layer] > LAYER_RANK[from_layer]
      return "#{from_layer} may not name #{layer} (the doubles and the drivers stay apart)" if LAYER_RANK[layer] == 4 && LAYER_RANK[from_layer] == 4
    end
    ""
  end

  # The calls whose offset argument Spinel refuses on a continuation byte.
  BOUNDARY_CALLS = [".byteindex(", ".byterindex("]

  # The arguments of a call at its top level, from index start of code,
  # which is just past the call's opening parenthesis, up to its closing
  # one; code is read to its end when the call does not close on the line.
  #: (String, Integer) -> Array[String]
  def self.call_arguments(code, start)
    args = []
    piece = +""
    depth = 0
    i = start
    while i < code.length
      ch = code[i, 1]
      if ch == "(" || ch == "[" || ch == "{"
        depth += 1
      elsif ch == ")" || ch == "]" || ch == "}"
        break if depth == 0
        depth -= 1
      elsif ch == "," && depth == 0
        args << piece
        piece = +""
        i += 1
        next
      end
      piece << ch
      i += 1
    end
    args << piece unless args.empty? && piece.strip.empty?
    args
  end

  # Why a line of code gives byteindex or byterindex an offset that does
  # not come from Utf8.boundary, or "": Spinel raises IndexError for an
  # offset on a continuation byte, in text valid or not, and Utf8.boundary
  # skips them (docs/spinel-notes.md). A needle alone, which searches from
  # the start, is allowed. Only a call that closes on the line is read.
  #: (untyped) -> String # a table value is mixed
  def self.boundary_problem(line)
    code = code_of(line.to_s.strip)
    BOUNDARY_CALLS.each do |opener|
      from = 0
      while true
        at = code.index(opener, from)
        break if at.nil?
        from = at + opener.length
        args = call_arguments(code, from)
        next if args.length < 2
        offset = args[1].to_s.strip
        next if offset.start_with?("Utf8.boundary(") || offset.start_with?("Domain::Utf8.boundary(")
        return "byteindex and byterindex take an offset only through Utf8.boundary, which skips a continuation byte"
      end
    end
    ""
  end

  # Whether a line of code calls Position.sure, the removed helper, written
  # with parentheses, with a space, with a block, or with nothing after it: a
  # name that only ends in Position, CursorPosition, is no such call, so the
  # match starts at a character that is no part of an identifier, and a name
  # that only starts with sure, Position.surely, is no such call either.
  #: (String) -> bool
  def self.sure_call?(code)
    pattern = "Position.sure"
    at = code.index(pattern)
    until at.nil?
      before = at > 0 ? code[at - 1, 1].to_s : ""
      after = code[at + pattern.length, 1].to_s
      return true unless before.match?(/[A-Za-z0-9_]/) || after.match?(/[A-Za-z0-9_?!]/)
      at = code.index(pattern, at + 1)
    end
    false
  end

  # Why a line of code is a call of a helper the pinned Spinel no longer
  # needs, or "": public_class_method, since a method nothing in the program
  # names is dropped with no warning, with the call or without it, so the
  # call keeps nothing; and Position.sure, since a nullable local keeps its
  # type after a nil check and widens nothing (docs/spinel-notes.md).
  #: (untyped) -> String # a table value is mixed
  def self.class_method_problem(line)
    code = code_of(line.to_s.strip)
    return "Position.sure is gone: a nullable local keeps its type after a nil check and widens nothing, so read the value itself" if sure_call?(code)
    return "" unless code.start_with?("public_class_method ") || code.start_with?("public_class_method(")
    "public_class_method keeps nothing: Spinel drops an unnamed method with no warning, with or without it"
  end

  # The type a line of carat/ code signs, "" when it signs none: what follows
  # `#:` on a signature line or a trailing one of an attr_*, and what follows
  # `# @rbs` on a pin or a parameter line. The reason of an untyped is a
  # second `#` after it, which Spinel reads as an ordinary comment
  # (docs/spinel-notes.md).
  #: (String) -> String
  def self.signed_text(stripped)
    return stripped[2, stripped.length].to_s if stripped.start_with?("#:")
    return stripped[7, stripped.length].to_s if stripped.start_with?("# @rbs ")
    if stripped.start_with?("attr_")
      at = stripped.index(" #: ")
      return at.nil? ? "" : stripped[at + 4, stripped.length].to_s
    end
    ""
  end

  # Whether a line signs an untyped: the word, in a type of its own, not the
  # part of a longer name.
  #: (String) -> bool
  def self.signs_untyped?(stripped)
    text = signed_text(stripped)
    at = text.index("#")
    type = at.nil? ? text : text[0, at].to_s
    type.split(/[^A-Za-z_]+/).include?("untyped")
  end

  # Whether a line gives the untyped it signs a reason: a `#` after the type
  # followed by a word.
  #: (String) -> bool
  def self.reasoned?(stripped)
    text = signed_text(stripped)
    at = text.index("#")
    return false if at.nil?
    !text[at + 1, text.length].to_s.strip.empty?
  end

  # Whether a line signs an untyped and gives its reason.
  #: (String) -> bool
  def self.untyped_reasoned?(line)
    stripped = line.strip
    signs_untyped?(stripped) && reasoned?(stripped)
  end

  # Why a line of carat/ code signs an untyped with no reason, or "": an
  # untyped in a signature is genuinely mixed or typed, and says which in a
  # short reason (docs/conventions.md).
  #: (String) -> String
  def self.untyped_reason_problem(line)
    stripped = line.strip
    return "" unless signs_untyped?(stripped)
    return "" if reasoned?(stripped)
    "untyped in a signature has no reason: end the line with ` # why` (docs/conventions.md)"
  end

  #: () -> Array[String]
  def self.source_files
    files = []
    files.concat(Dir.glob("carat.rb"))
    files.concat(Dir.glob("carat/**/*.rb"))
    files.concat(Dir.glob("bin/*.rb"))
    files.sort
  end

  LAYER_MODULE = {
    "domain" => "Domain",
    "ports" => "Ports",
    "use_cases" => "UseCases",
    "adapters" => "Adapters",
    "drivers" => "Drivers",
    "doubles" => "Doubles"
  }

  # Files that do not declare one class named after them, and why.
  DECLARATION_EXCEPTIONS = {
    "carat/domain/json.rb" => "Carat::Json, the shared JSON library named in the Entities section of docs/architecture.md",
    "carat/domain/default_config.rb" => "generated, a constant only"
  }

  ABBREVIATIONS = ["cls", "fwd", "bck", "bckend", "inc", "dec", "ws", "buf", "cnt", "idx", "tmp", "msg", "cmd", "num", "str", "val", "obj", "mgr", "ctx"]

  # Methods that return bool but are commands, not questions: the result
  # says whether the command did something.
  BOOL_COMMANDS = {
    "activate" => "activates a plugin on its first trigger, answering whether it is enabled and active",
    "idle" => "activates the plugins with no trigger at the first idle after the first frame, answering whether one woke",
    "wake_idle" => "activates the plugins that declare no trigger, answering whether one woke",
    "expire" => "drops the notifications whose time has come, answering whether any went",
    "pump" => "reads and handles the keys that are ready",
    "turn" => "one turn of the input controller before its failure notice, answering whether the state may have changed",
    "tell_failure" => "raises the notification of a failed task, answering whether it raised one",
    "clear_report" => "forgets the failures and the slowest step of the report, answering whether there were any",
    "crashed" => "tells a task its run raised, answering whether its owner now tells the user",
    "show" => "shows a language server on the bar, answering whether the slot changed",
    "hold" => "shows a language server waiting for :LspStart on the bar, answering whether the slot changed",
    "drain" => "handles the queued messages of the language servers, answering whether any",
    "take_served" => "answers whether a slice changed the state since the last call, and clears it",
    "set_lsp" => "sets the lsp slot, answering whether it changed",
    "count_diagnostics" => "counts a buffer's diagnostics into the diagnostics slot, answering whether a count changed",
    "read_header" => "reads a frame's headers, answering whether they are complete",
    "refuse" => "refuses a server's stream, answering false for the caller",
    "poll" => "reads what the language servers sent and tells them about the documents, answering whether the state changed and the screen should be redrawn",
    "take_applied" => "takes whether a task's result was applied since the last call, and clears it",
    "write" => "queues bytes for a child's input, answering whether the child still takes input",
    "write_bytes" => "writes to a child's input, answering whether it took them",
    "post" => "queues bytes on a child's outbox, answering whether its writer still takes them",
    "idle_work" => "submits the idle task at an idle read and ticks the port once, answering whether its slices changed the state",
    "take_bytes" => "decodes the bytes of a read and handles their keys, answering whether any key was handled",
    "take_idle" => "takes whether the idle task's slices changed the state since the last call, and clears it",
    "tick" => "moves the start screen to the frame of the clock",
    "advance" => "moves a clock-driven display (the status slots' progress clock, the start screen's frame) to the latest frame whose time has come, answering whether the frame drawn changed",
    "create_within" => "creates a file or a directory by name in a directory held by its descriptor, answering whether the directory was the root or inside it",
    "open_at" => "opens the closed fold at a row (zo), answering whether a fold holds the row",
    "close_at" => "closes the innermost open fold at a row (zc), answering whether a fold holds the row",
    "toggle_at" => "opens or closes the fold at a row (za), answering whether a fold holds the row",
    "delete_at" => "deletes the fold at a row (zd), answering whether there was one",
    "delete_fold" => "deletes a window's fold at a row (zd), answering whether there was one",
    "handle" => "handles decoded keys",
    "begin_transaction" => "opens a transaction",
    "decode_escape" => "decodes an escape sequence",
    "decode_csi" => "decodes a CSI sequence",
    "decode_paste" => "decodes pasted text",
    "decode_utf8" => "decodes a UTF-8 sequence",
    "reveal" => "expands the tree down to a path",
    "next_tab" => "moves to the next tab page",
    "add" => "adds a floating window to its layer",
    "close" => "closes a floating window",
    "close_top" => "closes the topmost floating window",
    "close_focused" => "closes the focused floating window",
    "enter" => "focuses a floating window",
    "move" => "moves a floating window",
    "focus_buffer" => "focuses the first window showing a buffer",
    "flag" => "reads a boolean option from the configuration",
    "forward_word" => "a word motion step",
    "backward_word" => "a word motion step",
    "end_word" => "a word motion step",
    "backward_word_end" => "a word motion step",
    "skip_class" => "a word motion step",
    "register" => "registers a handler",
    "register_namespace" => "registers the namespace handler"
  }

  # Files whose set_ methods are the plugin API's request names.
  SET_EXCEPTIONS = ["carat/plugin_api.rb", "carat/use_cases/plugins/plugin_link.rb"]

  # Classes under carat/doubles/ that are not doubles, and why.
  DOUBLE_EXCEPTIONS = { "EditorHarness" => "assembles the editor over the doubles; it is not one" }

  #: (String) -> String
  def self.camel(snake)
    out = +""
    snake.split("_").each { |part| out << part[0, 1].upcase << part[1, part.length - 1] }
    out
  end

  # The namespace modules a file under carat/ opens and the class or module
  # it must declare, as typed readers; a record with no base when the rule
  # does not apply.
  class Declaration < Struct.new(:namespaces, :base, keyword_init: true)
    # @rbs @namespaces: Array[String]
    # @rbs @base: String

    #: () -> LintTest::Declaration
    def self.none
      Declaration.new(namespaces: Array.new(0, ""), base: "")
    end

    #: () -> bool
    def declared?
      !base.empty?
    end
  end

  # A name and a type read from a text: an attr_reader and its trailing
  # type, or a keyword of an initialize signature and its type.
  class NamedType < Struct.new(:name, :type, keyword_init: true)
    # @rbs @name: String
    # @rbs @type: String
  end

  # The namespace modules a file under carat/ opens and the class or module
  # it must declare, or Declaration.none when the rule does not apply.
  #: (String) -> LintTest::Declaration
  def self.expected_declaration(path)
    return Declaration.none if DECLARATION_EXCEPTIONS.key?(path)
    parts = path.split("/")
    return Declaration.none unless parts[0] == "carat" && parts.length > 2
    base = camel(File.basename(path, ".rb"))
    if parts[1] == "plugins"
      return Declaration.new(namespaces: ["Carat", "Plugins"], base: base) if parts.length == 3
      return Declaration.new(namespaces: ["Carat", "Plugins", camel(parts[2])], base: base) if parts.length == 4
      return Declaration.none
    end
    return Declaration.none unless LAYER_MODULE.key?(parts[1])
    Declaration.new(namespaces: ["Carat", LAYER_MODULE[parts[1]].to_s], base: base)
  end

  # The name a class or module line declares, "" for another line.
  #: (String) -> String
  def self.declared_name(stripped)
    return "" unless stripped.start_with?("class ") || stripped.start_with?("module ")
    stripped.split(" ")[1].split("(")[0].split("<")[0].strip
  end

  # The problems of a file's declarations: the namespace modules it opens,
  # and exactly one class or module at the namespace level, named after the
  # file.
  #: (Array[String], Array[String], String) -> Array[String]
  def self.declaration_problems(lines, namespaces, expected)
    problems = []
    depth = namespaces.length
    i = 0
    while i < depth
      want = (" " * (2 * i)) + "module " + namespaces[i].to_s
      problems << "opens no module #{namespaces[0, i + 1].join("::")}" unless lines.any? { |l| l.rstrip == want }
      i += 1
    end
    declared = []
    lines.each do |l|
      indent = l.length - l.lstrip.length
      name = declared_name(l.strip)
      declared << name if !name.empty? && indent == 2 * depth
    end
    if declared.length != 1
      problems << "declares #{declared.length} classes or modules at its namespace level (#{declared.join(", ")}); one per file"
    elsif declared[0] != expected
      problems << "declares #{declared[0]} where the file name says #{expected}"
    end
    problems
  end

  # Why a class or module name declared in the file breaks a rule, or "".
  #: (String, String) -> String
  def self.class_problem(path, stripped)
    name = declared_name(stripped)
    return "" if name.empty?
    return "class and module names are CamelCase" unless name.match?(/\A[A-Z][A-Za-z0-9]*\z/)
    handler = stripped.match?(/<\s*(Carat::)?(UseCases::)?(ActionHandler|ExHandler)\b/)
    return "a handler's name ends in Handler" if handler && !name.end_with?("Handler")
    return "a port's name ends in Port" if path.start_with?("carat/ports/") && stripped.start_with?("class ") && !name.end_with?("Port")
    if path.start_with?("carat/doubles/") && stripped.start_with?("class ") && !DOUBLE_EXCEPTIONS.key?(name)
      return "a double's name starts with Fake, Memory, Manual, or Fixed" unless name.match?(/\A(Fake|Memory|Manual|Fixed)/)
    end
    if path.include?("/concerns/") && stripped.start_with?("module ") && name != "Carat" && !LAYER_MODULE.values.include?(name)
      return "a concern is named by an adjective or an -ing word" unless name.match?(/(ed|ing|able|ible)\z/)
    end
    ""
  end

  # Why a constant assignment breaks the upper snake case rule, or "".
  #: (String) -> String
  def self.constant_problem(stripped)
    return "" unless stripped.match?(/\A[A-Z][A-Za-z0-9_]* = /)
    name = stripped.split(" ")[0]
    name.match?(/\A[A-Z][A-Z0-9_]*\z/) ? "" : "constants are upper snake case"
  end

  # The method name of a def line, without self., "" for another line.
  #: (String) -> String
  def self.method_name(stripped)
    return "" unless stripped.start_with?("def ")
    rest = stripped[4, stripped.length - 4]
    rest = rest[5, rest.length - 5] if rest.start_with?("self.")
    rest.split("(")[0].split(" ")[0]
  end

  # The number of parameters of a def line.
  #: (String) -> Integer
  def self.parameter_count(stripped)
    open = stripped.index("(")
    return 0 if open.nil?
    inner = stripped[open + 1, stripped.length - open - 1].split(")")[0].to_s.strip
    inner.empty? ? 0 : inner.split(",").length
  end

  # Why a method's name breaks a rule, or "", given its def line, the return
  # type its signature names ("" when none), and the text of its file.
  #: (String, String, String, String) -> String
  def self.method_problem(path, stripped, returns, text)
    name = method_name(stripped)
    return "" if name.empty? || !name.match?(/\A[a-z_]/)
    return "method names are snake_case" unless name.match?(/\A[a-z_][a-z0-9_]*[?!=]?\z/)
    return "a predicate ends in ? instead of starting with get_, is_, or has_" if name.match?(/\A(get|is|has)_/)
    bare = name.delete("?!=")
    bare.split("_").each { |part| return "#{part} is an unclear abbreviation" if ABBREVIATIONS.include?(part) }
    return "a predicate returns bool" if name.end_with?("?") && !returns.empty? && returns != "bool"
    if returns == "bool" && !name.end_with?("?") && !BOOL_COMMANDS.key?(name)
      return "a method returning bool is a predicate ending in ?, or a command listed in BOOL_COMMANDS"
    end
    if name.end_with?("!")
      twin = name[0, name.length - 1]
      has_twin = text.include?("def #{twin}(") || text.include?("def #{twin}\n") || text.include?("def self.#{twin}(") || text.include?("def self.#{twin}\n")
      return "#{name} has no safe twin #{twin}" unless has_twin
    end
    return "a setter of one value is name=, not set_name" if name.start_with?("set_") && parameter_count(stripped) == 1 && !SET_EXCEPTIONS.include?(path)
    if stripped.start_with?("def self.") && (["build", "create", "make"].include?(name) || name.match?(/\A(new_|build_from|create_from|make_from)/))
      return "an alternate constructor is a from_ class method"
    end
    ""
  end

  # Why a constructor's parameters are not required keywords, or "".
  #: (String) -> String
  def self.constructor_problem(stripped)
    return "" unless stripped.start_with?("def initialize(")
    inner = stripped[15, stripped.length - 15].split(")")[0].to_s
    inner.split(",").each do |param|
      return "a constructor takes keyword arguments" unless param.strip.match?(/\A[a-z_][a-z0-9_]*:/)
    end
    ""
  end

  # Why a line names a member or a keyword like a predicate, or "": an
  # attribute, a Struct or Data member, or a def's keyword parameter
  # starting with get_, is_, or has_, as the method rule refuses for defs.
  #: (String) -> String
  def self.member_problem(stripped)
    reason = "a member or keyword is named for its value, not with get_, is_, or has_"
    if stripped.match?(/\Aattr_(reader|writer|accessor) /) || stripped.include?("< Struct.new(") || stripped.include?("< Data.define(")
      declared = stripped.split("#:")[0].to_s
      return reason if declared.match?(/:(get|is|has)_[a-z0-9_]/)
      return ""
    end
    return "" unless stripped.start_with?("def ")
    open = stripped.index("(")
    return "" if open.nil?
    inner = stripped[open + 1, stripped.length - open - 1].split(")")[0].to_s
    inner.split(",").each do |param|
      return reason if param.strip.match?(/\A(get|is|has)_[a-z0-9_]*:/)
    end
    ""
  end

  # ------------------------------------------------------------ records
  #
  # Every record is built with keyword arguments. A Struct record is
  # declared with keyword_init: true, so a positional call raises when it
  # runs; Data accepts both forms silently, so every construction of a
  # record, Struct or Data, is read too: its arguments start with a
  # keyword or close empty.

  # Why a line of code declaring a Struct record breaks the rule, or "".
  #: (String) -> String
  def self.struct_problem(code)
    return "" unless code.include?("< Struct.new(")
    code.include?(", keyword_init: true)") ? "" : "a Struct record is declared with keyword_init: true"
  end

  # The names of the record classes a text declares, Struct or Data.
  #: (String) -> Array[String]
  def self.record_names(text)
    names = []
    text.each_line do |line|
      stripped = line.strip
      next unless stripped.start_with?("class ")
      next unless stripped.include?("< Struct.new(") || stripped.include?("< Data.define(")
      names << declared_name(stripped)
    end
    names
  end

  # Whether the arguments of a call, the code after its opening
  # parenthesis, start with a keyword or close empty.
  #: (String) -> bool
  def self.keyword_arguments?(rest)
    rest.lstrip.match?(/\A(\)|[a-z_][a-z0-9_]*: )/)
  end

  # Why a line of code builds a record with positional arguments, or "",
  # given the record names, whether its file declares a record (where a
  # bare new( builds one), and the next line of code, which is read when
  # the arguments start there. A name that is the tail of a longer one,
  # Node in LayoutNode, is not a call of that record.
  #: (String, Array[String], bool, String) -> String
  def self.construction_problem(code, names, own, following)
    starts = []
    names.each do |name|
      pattern = name + ".new("
      at = code.index(pattern)
      until at.nil?
        before = at > 0 ? code[at - 1, 1].to_s : ""
        starts << at + pattern.length unless before.match?(/[A-Za-z0-9_]/)
        at = code.index(pattern, at + 1)
      end
    end
    if own
      at = code.index("new(")
      until at.nil?
        before = at > 0 ? code[at - 1, 1].to_s : ""
        starts << at + 4 unless before.match?(/[A-Za-z0-9_.:]/)
        at = code.index("new(", at + 1)
      end
    end
    starts.each do |from|
      rest = code[from, code.length - from].to_s
      rest = following if rest.strip.empty?
      return "a record is built with keyword arguments" unless keyword_arguments?(rest)
    end
    ""
  end

  # ------------------------------------------------------------ doubles
  #
  # The test doubles are not part of the production require graph: only
  # files under carat/doubles/ and carat/test_support.rb, the require graph
  # of test and benchmark programs, may require one.
  TEST_SUPPORT = "carat/test_support.rb"

  # Why a file may not require the target path (both relative to the
  # repository, the target with its .rb), or "".
  #: (String, String) -> String
  def self.double_require_problem(path, target)
    return "" unless target.start_with?("carat/doubles/")
    return "" if path.start_with?("carat/doubles/") || path == TEST_SUPPORT
    return "" unless path.start_with?("bin/") || path.start_with?("carat/") || path == "carat.rb"
    "only carat/doubles/ and #{TEST_SUPPORT} may require a test double"
  end

  # ------------------------------------------------------- use cases
  #
  # A use case exposes one public instance method, call, besides
  # initialize; it keeps its collaborators in instance variables with no
  # reader (reader_problems), which the shared-instance test reads from the
  # wiring ledger; every other method is private. The rule leaves out what is not a use case: the
  # handlers and their bases (input ports with call and a register
  # function), the two tables, the CommandRunner interface, Outcome,
  # records, concerns, and the plugin host under use_cases/plugins/, whose
  # request families are the adapter of PluginApi::Host by design and
  # whose registry, entries, and events move out of use_cases with the
  # host (docs/backlog/). Spinel enforces private_constant only when the
  # read runs (NameError since ae6a3602), so the lint keeps every constant
  # of a use case file private and no file outside it reading one.
  ONE_CALL_EXEMPT = [
    "carat/use_cases/actions/action_table.rb", "carat/use_cases/actions/action_handler.rb",
    "carat/use_cases/ex/ex_table.rb", "carat/use_cases/ex/ex_handler.rb", "carat/use_cases/ex/command_runner.rb",
    "carat/use_cases/outcome.rb"
  ]

  # The use-case paths whose use cases have no reader, public or private:
  # they keep their collaborators in instance variables, and the assembly
  # test reads what they were handed in the wiring ledger. Every use case
  # under carat/use_cases/ is one, the concerns apart (readerless?).
  READERLESS_DIRS = ["carat/use_cases/"]

  # The concerns, which keep their own rules: Guarded reads its registry
  # from the including class.
  READER_EXEMPT_DIRS = ["carat/use_cases/concerns/"]

  # The attr_readers and attr_accessors of a use case, each as a problem,
  # whether public or after private.
  #: (Array[String]) -> Array[String]
  def self.reader_problems(lines)
    problems = []
    lines.each do |line|
      stripped = line.to_s.strip
      next unless stripped.start_with?("attr_reader ") || stripped.start_with?("attr_accessor ")
      problems << "a use case has no reader (#{stripped.split(" ")[1]})"
    end
    problems
  end

  # Whether the path is a use case with no reader: in READERLESS_DIRS and
  # outside the concerns.
  #: (String) -> bool
  def self.readerless?(path)
    READER_EXEMPT_DIRS.each { |dir| return false if path.start_with?(dir) }
    READERLESS_DIRS.each { |dir| return true if path.start_with?(dir) }
    false
  end

  # Whether the one-call rule leaves the file out.
  #: (String, String) -> bool
  def self.one_call_exempt?(path, text)
    return true unless path.start_with?("carat/use_cases/")
    return true if path.include?("/concerns/") || path.start_with?("carat/use_cases/plugins/")
    return true if ONE_CALL_EXEMPT.include?(path)
    return true if text.include?("< Data.define(") || text.include?("< Struct.new(")
    text.include?(" < ActionHandler") || text.include?(" < ExHandler") || text.include?(" < LineCommandHandler")
  end

  # The public instance methods of a use case other than initialize and
  # call, and its public writers, each as a problem; a class method is
  # allowed, and a reader is refused by reader_problems.
  #: (Array[String]) -> Array[String]
  def self.one_call_problems(lines)
    problems = []
    hidden = false
    lines.each do |line|
      stripped = line.to_s.strip
      next if stripped.start_with?("#")
      hidden = true if stripped == "private"
      next if hidden
      if stripped.start_with?("attr_writer ") || stripped.start_with?("attr_accessor ")
        problems << "a use case has no public writer (#{stripped.split(" ")[1]})"
      elsif stripped.start_with?("def ") && !stripped.start_with?("def self.")
        name = method_name(stripped)
        problems << "a use case exposes only call; #{name} is public" unless name == "initialize" || name == "call"
      end
    end
    problems
  end

  # The constants a file assigns at the start of a line.
  #: (String) -> Array[String]
  def self.constants_of(text)
    names = []
    text.each_line do |line|
      stripped = line.to_s.strip
      names << stripped.split(" ")[0] if stripped.match?(/\A[A-Z][A-Z0-9_]* = /)
    end
    names
  end

  # The constants of a use case file missing from its private_constant
  # lines, each as a problem.
  #: (String) -> Array[String]
  def self.private_constant_problems(text)
    listed = []
    text.each_line do |line|
      stripped = line.to_s.strip
      next unless stripped.start_with?("private_constant ")
      stripped.sub("private_constant ", "").split(",").each { |name| listed << name.strip.delete_prefix(":") }
    end
    problems = []
    constants_of(text).each { |name| problems << "#{name} is not listed in a private_constant" unless listed.include?(name) }
    problems
  end

  # Whether a line of code names the constant of a class as Class::CONST,
  # with or without a namespace before the class.
  #: (String, String, String) -> bool
  def self.constant_read?(code, klass, constant)
    target = "#{klass}::#{constant}"
    at = code.index(target)
    while at
      before = at > 0 ? code[at - 1, 1] : ""
      after = code[at + target.length, 1].to_s
      return true unless before.match?(/[A-Za-z0-9_]/) || after.match?(/[A-Za-z0-9_]/)
      at = code.index(target, at + 1)
    end
    false
  end

  # The code map, docs/codebase-map.md, names every file under carat/, bin/,
  # test/, bench/, and tools/, and carat.rb, in a group; a test's snapshot
  # is covered by its test. A path the map names under those roots exists.
  MAP = "docs/codebase-map.md"
  MAP_ROOTS = ["carat", "bin", "test", "bench", "tools"]

  # The code spans of a Markdown text: what stands between pairs of
  # backticks.
  #: (String) -> Array[String]
  def self.map_spans(text)
    spans = []
    parts = text.split("`")
    i = 1
    while i < parts.length
      spans << parts[i].to_s
      i += 2
    end
    spans
  end

  # Whether a code span reads as a file path under the map's roots.
  #: (String) -> bool
  def self.map_file?(span)
    span == "carat.rb" || span.match?(/\A(carat|bin|test|bench|tools)\/[a-z0-9_.\/-]*[a-z0-9]\z/)
  end

  # The files the map must cover, sorted.
  #: () -> Array[String]
  def self.map_files
    files = ["carat.rb"]
    MAP_ROOTS.each do |root|
      Dir.glob(root + "/**/*").each { |path| files << path.to_s unless File.directory?(path) }
    end
    files.sort
  end

  # One line per file in no group and per named path that does not exist.
  #: (Array[String], Array[String]) -> Array[String]
  def self.map_problems(files, spans)
    problems = []
    files.each do |path|
      owner = path.end_with?(".rb.expected") ? path[0, path.length - ".expected".length].to_s : path
      problems << "#{path} is in no group of #{MAP}" unless spans.include?(owner)
    end
    spans.each do |span|
      next unless map_file?(span)
      problems << "#{MAP} names #{span}, which does not exist" unless files.include?(span)
    end
    problems
  end

  # The groups of a map text that name each file path, in order, per file:
  # the group of a path is where an entry line names it, so a path in prose,
  # under the delivered changes, or in a layer's entries outside a group has
  # none. A path an entry names twice in one group is in that group once.
  # (map_groups, below, reads the groups.) The answer is a flat list of
  # strings, a path then its group, one pair for each group a path is in: a
  # list of strings stays typed where a hash of lists widens to untyped.
  #: (String) -> Array[String]
  def self.map_group_pairs(text)
    pairs = []
    map_groups(text).each do |row|
      name = row[1].to_s
      next if name.empty?
      i = MAP_ENTRY_FROM
      while i < row.length
        map_spans(row[i].to_s).each do |span|
          next unless map_file?(span)
          pairs << span << name unless pair_groups(pairs, span).include?(name)
        end
        i += 1
      end
    end
    pairs
  end

  # The groups of a path in a flat list of map_group_pairs, in order.
  #: (Array[String], String) -> Array[String]
  def self.pair_groups(pairs, path)
    groups = []
    i = 0
    while i < pairs.length
      groups << pairs[i + 1].to_s if pairs[i] == path
      i += 2
    end
    groups
  end

  # The paths of a flat list of map_group_pairs, each once, in order.
  #: (Array[String]) -> Array[String]
  def self.pair_paths(pairs)
    paths = []
    i = 0
    while i < pairs.length
      paths << pairs[i].to_s unless paths.include?(pairs[i])
      i += 2
    end
    paths
  end

  # One line per file in no group, in more than one group, and per path a
  # group names that does not exist: every file sits in exactly one group of
  # the map text.
  #: (Array[String], String) -> Array[String]
  def self.map_group_problems(files, text)
    pairs = map_group_pairs(text)
    problems = map_problems(files, pair_paths(pairs))
    files.each do |path|
      next if path.end_with?(".rb.expected")
      groups = pair_groups(pairs, path)
      problems << "#{path} is in more than one group of #{MAP}: #{groups.join(", ")}" if groups.length > 1
    end
    problems
  end

  # The Ruby files whose require_relative edges the "Uses:" lines are held
  # to, sorted: carat.rb and every .rb under the roots that start programs
  # or hold them.
  #: () -> Array[String]
  def self.map_ruby_files
    files = ["carat.rb"]
    ["carat", "bin", "test", "bench"].each do |root|
      Dir.glob(root + "/**/*.rb").each { |path| files << path.to_s }
    end
    files.sort
  end

  # The files a source requires with require_relative, as paths from the
  # repository root, in order of the lines; a comment line requires nothing.
  #: (String, String) -> Array[String]
  def self.required_paths(path, source)
    found = []
    source.each_line do |raw|
      stripped = raw.strip
      next unless stripped.start_with?("require_relative ")
      target = stripped.sub("require_relative ", "").delete("\"'")
      found << File.expand_path(target, File.dirname(path)).sub(Dir.pwd + "/", "") + ".rb"
    end
    found
  end

  # The names that open a namespace: many files declare them, and none is
  # the constant of a file.
  NAMESPACE_WORDS = ["Carat", "Domain", "PluginApi", "Ports", "UseCases", "Adapters", "Doubles", "Drivers", "Plugins"]

  # The scope each layer namespace names in code (scope_of).
  QUALIFIER_SCOPE = {
    "Domain" => "domain",
    "PluginApi" => "plugin_api",
    "Ports" => "ports",
    "UseCases" => "use_cases",
    "Adapters" => "adapters",
    "Doubles" => "doubles",
    "Drivers" => "drivers"
  }

  # The scope of a file of the library, the place its bare constants are
  # looked up from: its layer, and a plugin's own directory for a plugin;
  # "" for a file at the top of carat/.
  #: (String) -> String
  def self.scope_of(path)
    return "plugin_api" if path == "carat/plugin_api.rb"
    parts = path.split("/")
    return "" unless parts[0] == "carat" && parts.length > 2
    return parts[1].to_s + "/" + parts[2].to_s if parts[1] == "plugins" && parts.length > 3
    parts[1].to_s
  end

  # The constants the files declare, as a flat list of a name and the path
  # of the file that declares it: every class and module line but the
  # namespace words and a plugin's own module, which each of its files opens.
  #: (Array[String], Array[String]) -> Array[String]
  def self.declaration_pairs(paths, sources)
    pairs = []
    paths.each_with_index do |path, at|
      parts = path.split("/")
      own_module = parts[1] == "plugins" && parts.length > 3 ? camel(parts[2].to_s) : ""
      sources[at].to_s.each_line do |raw|
        name = declared_name(raw.to_s.strip).split("::").last.to_s
        next unless name.match?(/\A[A-Z]/)
        next if NAMESPACE_WORDS.include?(name) || name == own_module
        pairs << name << path
      end
    end
    pairs
  end

  # The constants a source names, as a flat list of a qualifier and a name:
  # in its code lines, with strings and comments dropped, and in its
  # signature comments (the #: and # @rbs lines, without their reason),
  # where Spinel pins a type only when its file is loaded. The qualifier is
  # the layer namespace before the name, "" for none or for Carat; a name
  # after any other qualifier is nested in a constant and is left out.
  #: (String) -> Array[String]
  def self.mentions(text)
    found = []
    text.each_line do |raw|
      stripped = raw.to_s.strip
      code = ""
      if stripped.start_with?("#:") || stripped.start_with?("# @rbs ")
        code = stripped.split(" # ")[0].to_s
      elsif !stripped.start_with?("#")
        code = code_of(stripped)
      end
      code.split(/[^A-Za-z0-9_:]+/).each do |token|
        parts = token.split("::")
        parts.each_with_index do |name, at|
          next unless name.match?(/\A[A-Z]/) && name.match?(/[a-z]/)
          qualifier = at > 0 ? parts[at - 1].to_s : ""
          qualifier = "" if qualifier == "Carat"
          next unless qualifier.empty? || QUALIFIER_SCOPE.key?(qualifier)
          found << qualifier << name
        end
      end
    end
    found
  end

  # The files a name resolves to from a file: those declaring it in the
  # scope the qualifier names, for a bare name those declaring it in the
  # file's own scope, or the only file that declares it; none when the file
  # declares the name itself.
  #: (Array[String], String, String, String, String) -> Array[String]
  def self.homes_of(pairs, name, qualifier, scope, path)
    declared = []
    i = 0
    while i < pairs.length
      declared << pairs[i + 1].to_s if pairs[i] == name && !declared.include?(pairs[i + 1].to_s)
      i += 2
    end
    return [] if declared.include?(path)
    homes = []
    if qualifier.empty?
      declared.each { |home| homes << home if scope_of(home) == scope }
      homes = declared if homes.empty? && declared.length == 1
    else
      declared.each { |home| homes << home if scope_of(home) == QUALIFIER_SCOPE[qualifier] }
    end
    homes
  end

  # The files a file loads: itself and every file it requires, directly or
  # through another.
  #: (String, Hash[String, Array[String]]) -> Array[String]
  def self.reach_of(start, requires)
    reach = { start => 1 }
    queue = [start]
    i = 0
    while i < queue.length
      from = queue[i].to_s
      if requires.key?(from)
        requires[from].each do |link|
          target = link.to_s
          next if reach.key?(target)
          reach[target] = 1
          queue << target
        end
      end
      i += 1
    end
    queue
  end

  # One line per name a file of the library uses whose file it does not
  # require, directly or through a file it requires: it loads only because
  # carat.rb happens to put the two in order, and a program that requires
  # the file alone cannot compile it. carat.rb is the graph and names none.
  #: (Array[String], Array[String]) -> Array[String]
  def self.unrequired_problems(paths, sources)
    pairs = declaration_pairs(paths, sources)
    requires = {}
    paths.each_with_index { |path, at| requires[path] = required_paths(path, sources[at].to_s) }
    problems = []
    paths.each_with_index do |path, at|
      next if path == "carat.rb"
      reach = reach_of(path, requires)
      scope = scope_of(path)
      seen = []
      found = mentions(sources[at].to_s)
      j = 0
      while j < found.length
        qualifier = found[j].to_s
        name = found[j + 1].to_s
        j += 2
        key = qualifier + "::" + name
        next if seen.include?(key)
        seen << key
        homes = homes_of(pairs, name, qualifier, scope, path)
        next if homes.empty?
        next if homes.any? { |home| reach.include?(home) }
        problems << "#{path}: names #{name}, declared in #{homes[0]}, which it does not require (directly or through a file it requires)"
      end
    end
    problems
  end

  # The names a "Uses:" text lists, "none" listing none.
  #: (String) -> Array[String]
  def self.map_uses_names(text)
    names = []
    return names if text == "none"
    text.split(",").each { |name| names << name.strip }
    names
  end

  # One line per fault of a group's "Uses:" line against the require_relative
  # edges of its files: a name that is no group or the group itself, a group
  # named that its files do not require, and a group their edges reach that
  # the line misses. The sources are those of the paths, in step; an edge to
  # or from a file in no group is no edge.
  #: (String, Array[String], Array[String]) -> Array[String]
  def self.map_uses_problems(text, paths, sources)
    pairs = map_group_pairs(text)
    groups = []
    texts = []
    map_groups(text).each do |row|
      name = row[1].to_s
      next if name.empty?
      groups << name
      texts << row[4].to_s
    end
    edges = []
    i = 0
    while i < paths.length
      from = pair_groups(pairs, paths[i].to_s)[0].to_s
      unless from.empty?
        required_paths(paths[i].to_s, sources[i].to_s).each do |target|
          to = pair_groups(pairs, target)[0].to_s
          edges << from << to unless to.empty? || to == from || reached(edges, from).include?(to)
        end
      end
      i += 1
    end
    problems = []
    groups.each_with_index do |name, at|
      declared = map_uses_names(texts[at].to_s)
      reach = reached(edges, name)
      declared.each do |used|
        if used == name
          problems << "#{name}: Uses: names #{used}, which is its own group"
        elsif !groups.include?(used)
          problems << "#{name}: Uses: names #{used}, which is no group of the map"
        elsif !reach.include?(used)
          problems << "#{name}: Uses: names #{used}, which its files do not require"
        end
      end
      reach.sort.each do |used|
        problems << "#{name}: Uses: misses #{used}, which its files require" unless declared.include?(used)
      end
    end
    problems
  end

  # The groups a group reaches in a flat list of edges, a group then the group
  # it requires, in order.
  #: (Array[String], String) -> Array[String]
  def self.reached(edges, name)
    found = []
    i = 0
    while i < edges.length
      found << edges[i + 1].to_s if edges[i] == name
      i += 2
    end
    found
  end

  # The map is a table of contents: a layer heading ("## Domain"), a context
  # group heading under it ("### Edit path"), and in the group its Belongs:,
  # Stays out:, and Uses: lines, then one entry per line. An entry lists
  # code spans only, the files first and, after a colon, the class names;
  # prose after a name is a class description, which the map does not hold.
  # What follows the "## Delivered changes" heading is no layer.
  MAP_DELIVERED = "## Delivered changes"

  # Where a group row of map_groups starts its entries: the layer, the group,
  # its Belongs: text, its Stays out: text, its Uses: text, then the entries.
  MAP_ENTRY_FROM = 5

  # The groups of a map text, in order, each a row of strings: the layer, the
  # group, the Belongs: text, the Stays out: text, the Uses: text, and the
  # entry lines. A group heading before any layer has the layer "", and the
  # entries of a layer outside a group are a row with the group "".
  #: (String) -> Array[untyped] # the rows read are mixed
  def self.map_groups(text)
    rows = []
    layer = ""
    at = -1
    reading = true
    text.each_line do |raw|
      line = raw.rstrip
      if line.start_with?("## ")
        reading = line != MAP_DELIVERED
        layer = line[3, line.length].to_s.strip
        at = -1
        next
      end
      next unless reading
      if line.start_with?("### ")
        rows << [layer, line[4, line.length].to_s.strip, "", "", ""]
        at = rows.length - 1
      elsif at >= 0 && line.start_with?("Belongs: ")
        rows[at][2] = line[9, line.length].to_s.strip
      elsif at >= 0 && line.start_with?("Stays out: ")
        rows[at][3] = line[11, line.length].to_s.strip
      elsif at >= 0 && line.start_with?("Uses: ")
        rows[at][4] = line[6, line.length].to_s.strip
      elsif line.start_with?("- ")
        if at < 0
          rows << [layer, "", "", "", ""]
          at = rows.length - 1
        end
        rows[at] << line
      end
    end
    rows
  end

  # The problem of one entry line of a group, "" when it lists code spans
  # only: a span, then more spans after ", ", the names after one ": ". A
  # class name no other file shares is bare; one in colliding is qualified.
  #: (String, Array[String]) -> String
  def self.map_entry_problem(line, colliding)
    body = line[2, line.length].to_s
    described = "`#{line}` describes a class, an entry lists code spans only"
    named = false
    first = true
    until body.empty?
      unless first
        if body.start_with?(", ")
          body = body[2, body.length].to_s
        elsif !named && body.start_with?(": ")
          named = true
          body = body[2, body.length].to_s
        else
          return described
        end
      end
      first = false
      return described unless body.start_with?("`")
      close = body.index("`", 1)
      return described if close.nil?
      span = body[1, close - 1].to_s
      body = body[close + 1, body.length].to_s
      next unless span.match?(/\A[A-Z][A-Za-z0-9]*(::[A-Z][A-Za-z0-9]*)*\z/)
      return "`#{span}` is declared in more than one file, so qualify it, as Owner::#{span}" if colliding.include?(span)
    end
    ""
  end

  # One line per fault of the map's layers and groups: a group under no
  # layer, entries outside a group, a group named twice, a group with no
  # boundary description or no Uses: line, and an entry that describes a
  # class or names a colliding class bare.
  #: (String, Array[String]) -> Array[String]
  def self.map_layout_problems(text, colliding)
    problems = []
    homes = {}
    map_groups(text).each do |row|
      layer = row[0].to_s
      name = row[1].to_s
      if name.empty?
        problems << "the entries under #{layer} are in no group"
        next
      end
      problems << "#{name} is under no layer" if layer.empty?
      problems << "#{name} is a group of #{homes[name]} and of #{layer}" if homes.key?(name)
      homes[name] = layer
      problems << "#{name} has no boundary description, Belongs: and Stays out:" if row[2].to_s.empty? || row[3].to_s.empty?
      problems << "#{name} has no Uses: line" if row[4].to_s.empty?
      i = MAP_ENTRY_FROM
      while i < row.length
        problem = map_entry_problem(row[i].to_s, colliding)
        problems << "#{name}: #{problem}" unless problem.empty?
        i += 1
      end
    end
    problems
  end

  # The class names that more than one file of the given sources declares,
  # sorted: a bare name is no longer a single class, so the map qualifies it.
  #: (Array[String]) -> Array[String]
  def self.colliding_class_names(sources)
    counts = {}
    sources.each do |source|
      seen = []
      source.each_line do |line|
        stripped = line.strip
        next unless stripped.start_with?("class ")
        name = stripped[6, stripped.length].to_s.split(/[ <(]/)[0].to_s
        next if name.empty? || seen.include?(name)
        seen << name
        counts[name] = counts.key?(name) ? counts[name] + 1 : 1
      end
    end
    names = []
    counts.each { |name, count| names << name if count > 1 }
    names.sort
  end

  # The problem of one line of a file of the library or the executables
  # (docs/architecture.md, Concurrency), "" when none: Thread.new starts a
  # thread only under carat/drivers/, and Fiber.new a fiber only in
  # carat/drivers/fiber_runner.rb. A comment line and a string literal are
  # no call, and a name that only ends in Thread or Fiber is another class.
  FIBER_RUNNER = "carat/drivers/fiber_runner.rb"

  #: (String, String) -> String
  def self.thread_problem(path, line)
    stripped = line.strip
    return "" if stripped.start_with?("#")
    code = code_of(stripped)
    if creation?(code, "Thread") && !path.start_with?("carat/drivers/")
      return "Thread.new starts a thread only under carat/drivers/, the editor runs on one thread"
    end
    if creation?(code, "Fiber") && path != FIBER_RUNNER
      return "Fiber.new starts a fiber only in #{FIBER_RUNNER}"
    end
    ""
  end

  # Whether a line of code calls Klass.new, with or without a leading ::.
  #: (String, String) -> bool
  def self.creation?(code, klass)
    target = "#{klass}.new"
    at = code.index(target)
    while !at.nil?
      before = at > 0 ? code[at - 1, 1].to_s : ""
      after = code[at + target.length, 1].to_s
      return true unless before.match?(/[A-Za-z0-9_]/) || after.match?(/[A-Za-z0-9_]/)
      at = code.index(target, at + 1)
    end
    false
  end

  # One line per class of a source with no header comment, as "LINE: class
  # NAME has no header comment": a class header comment is the class
  # documentation (docs/conventions.md, Coding conventions), so the line
  # before a `class Name` line is a comment line. `class << self` opens no
  # class of the program and a record is no class line.
  #: (String) -> Array[String]
  def self.header_problems(text)
    problems = []
    previous = ""
    number = 0
    text.each_line do |raw|
      number += 1
      stripped = raw.strip
      if stripped.match?(/\Aclass [A-Z]/) && !previous.start_with?("#")
        name = stripped[6, stripped.length].to_s.split(/[ <(]/)[0].to_s
        problems << "#{number}: class #{name} has no header comment"
      end
      previous = stripped
    end
    problems
  end

  # ---------------------------------------------- lists of program objects
  #
  # docs/spinel-notes.md: a list of objects of a program class is a class of
  # its own, a pinned Array[untyped] read through a typed reader. A
  # parameter of Array[untyped] passes such a list around bare, unless it is
  # the element reader (Array[untyped], Integer) -> T or its file is below
  # with the reason; a member pinned Array[untyped] is assigned only in a
  # file pinning it, never shared by reference from another.
  UNTYPED_PARAMETERS = {
    "carat/domain/json.rb" => "JSON values are genuinely mixed",
    "carat/testing.rb" => "a test table's rows are genuinely mixed",
    "carat/adapters/editor_assembly.rb" => "the plugin list is the generated registry's",
    "carat/doubles/editor_harness.rb" => "the plugin list is the generated registry's",
    "carat/use_cases/plugins/buffer_requests.rb" => "the edit list is the plugin API's, as PluginApi::Host#edit_buffer declares it"
  }
  ELEMENT_READER = "#: (Array[untyped], Integer) -> "

  # The number of untyped in a signature under carat/ that give a reason
  # (untyped_reason_problem): the one place it is held, and it only goes
  # down. A tree with more fails; type a signature or lower the number when
  # the tree has fewer. tools/untyped_reasons.sh holds the same rule with no
  # compile (docs/conventions.md).
  UNTYPED_REASONS = 119

  # Why the tree's count of reasoned untyped is over the held one, or "".
  #: (Integer, Integer) -> String
  def self.untyped_reasons_problem(found, held)
    return "" if found <= held
    "the tree has #{found} reasoned untyped, more than the #{held} held in UNTYPED_REASONS: type the signature instead"
  end

  # The number of untyped in a signature under test/, bench/, and bin/ that
  # give a reason: the budget of the programs, beside the library's
  # UNTYPED_REASONS, and it only goes down in the same way: a program with
  # more fails, and a tree with fewer lowers the number. The count was fixed
  # when the signing debt was empty (docs/conventions.md).
  PROGRAM_UNTYPED_REASONS = 361

  # Why the programs' count of reasoned untyped is over the held one, or "".
  #: (Integer, Integer) -> String
  def self.program_untyped_reasons_problem(found, held)
    return "" if found <= held
    "the programs have #{found} reasoned untyped, more than the #{held} held in PROGRAM_UNTYPED_REASONS: type the signature instead"
  end

  # The directories whose Ruby files Spinel compiles, and so the ones the
  # inline RBS rule reads: the library, the test programs and their runner,
  # the key benchmark, and the programs of bin/.
  INLINE_RBS_ROOTS = ["carat/", "test/", "bench/", "bin/"]

  # Whether the inline RBS rule reads a path: a Ruby file under a root.
  #: (String) -> bool
  def self.inline_rbs_path?(path)
    return false unless path.end_with?(".rb")
    found = false
    INLINE_RBS_ROOTS.each { |root| found = true if path.start_with?(root) }
    found
  end

  # The members a record declaration names: the symbols of its Data.define or
  # Struct.new, "" for none (keyword_init: true is no member).
  #: (String) -> Array[String]
  def self.record_members(stripped)
    return [] unless stripped.start_with?("class ")
    from = stripped.index("< Data.define(")
    from = stripped.index("< Struct.new(") if from.nil?
    return [] if from.nil?
    open = stripped.index("(", from)
    return [] if open.nil?
    inner = stripped[open + 1, stripped.length - open - 1].split(")")[0].to_s
    names = []
    inner.split(",").each do |part|
      word = part.strip
      names << word[1, word.length - 1].to_s if word.start_with?(":")
    end
    names
  end

  # What the rule finds for the record declared at line i, if one is: each
  # member of it that no "# @rbs @member:" line of its class body pins, the
  # body running to the "end" at the indent of the class line, and a record
  # that ends on its own line having none.
  #: (String, Array[String], Integer) -> Array[String]
  def self.record_member_problems(path, lines, i)
    found = []
    stripped = lines[i].strip
    members = record_members(stripped)
    return found if members.empty?
    indent = lines[i][/\A */].length
    pinned = []
    j = i + 1
    # A one-line record ends on its own line and has no body to read; a
    # trailing comment is no part of the line's code, whatever it ends in.
    code = stripped.split(" #", 2)[0].to_s.rstrip
    j = lines.length if code.end_with?(" end") || code.end_with?(";end")
    while j < lines.length
      text = lines[j].strip
      break if text == "end" && lines[j][/\A */].length == indent
      pinned << text if text.start_with?("# @rbs @")
      j += 1
    end
    name = declared_name(stripped)
    members.each do |member|
      has = false
      pinned.each { |pin| has = true if pin.start_with?("# @rbs @#{member}:") }
      found << "#{path}:#{i + 1}: the record #{name} has no # @rbs @#{member}: pin for its member #{member}" unless has
    end
    found
  end

  # The abstract base methods whose return Spinel refuses to type, each as
  # "path#name" with the reason it stays unsigned. The family of a base takes
  # a return only when every definition declares it, and a list of program
  # objects has no typed form Spinel applies, so these stay held here, with
  # their figures in docs/deferred.md. An entry whose method is signed or gone
  # fails, so the list only goes down.
  ABSTRACT_UNSIGNED = {
    "carat/ports/async_port.rb#running" => "an Array of Domain::RunningTask is a list of program objects, which Spinel types untyped"
  }

  # Whether the def at the line index has only a raise of NotImplementedError
  # for its body.
  #: (Array[String], Integer) -> bool
  def self.raises_only?(lines, i)
    indent = lines[i][/\A */].length
    j = i + 1
    j += 1 while j < lines.length && lines[j].strip.empty?
    return false if j >= lines.length
    return false unless lines[j].strip.start_with?("raise NotImplementedError")
    k = j + 1
    k += 1 while k < lines.length && lines[k].strip.empty?
    k < lines.length && lines[k].strip == "end" && lines[k][/\A */].length == indent
  end

  # Whether the def at the line index is in a class or module that has no
  # superclass: the base of a family, not an override of one.
  #: (Array[String], Integer) -> bool
  def self.base_scope?(lines, i)
    indent = lines[i][/\A */].length
    j = i - 1
    while j >= 0
      text = lines[j].strip
      if !text.empty? && lines[j][/\A */].length < indent && (text.start_with?("class ") || text.start_with?("module "))
        return !text.include?(" < ")
      end
      j -= 1
    end
    true
  end

  # Whether the comment block directly above the def at the line index holds
  # a whole signature ("#:") or a return pin ("# @rbs return:").
  #: (Array[String], Integer) -> bool
  def self.return_signed?(lines, i)
    indent = lines[i][/\A */].length
    j = i - 1
    while j >= 0
      above = lines[j]
      break unless above[/\A */].length == indent && above.strip.start_with?("#")
      text = above.strip
      return true if text.start_with?("#:") || text.start_with?("# @rbs return:")
      j -= 1
    end
    false
  end

  # The line indexes of the abstract base methods of a file with no return
  # signature: a def whose only statement raises NotImplementedError, in a
  # class or module with no superclass, with no "#:" and no "# @rbs return:"
  # line above it.
  #: (Array[String]) -> Array[Integer]
  def self.unsigned_abstract_lines(lines)
    found = []
    lines.each_with_index do |line, i|
      next if def_name(line.strip).empty?
      next unless raises_only?(lines, i)
      next unless base_scope?(lines, i)
      next if return_signed?(lines, i)
      found << i
    end
    found
  end

  # What the abstract method rule finds in a file: each unsigned abstract
  # base method that ABSTRACT_UNSIGNED does not hold, and each held entry of
  # the file whose method is no longer one.
  #: (String, Array[String]) -> Array[String]
  def self.abstract_problems(path, lines)
    found = []
    held = []
    unsigned_abstract_lines(lines).each do |at|
      name = def_name(lines[at].strip)
      if ABSTRACT_UNSIGNED.key?(path + "#" + name)
        held << name
      else
        found << "#{path}:#{at + 1}: #{lines[at].strip[0, 40]} raises NotImplementedError and has no return signature: sign it with #: or # @rbs return:"
      end
    end
    ABSTRACT_UNSIGNED.each do |key, why|
      next unless key.split("#")[0] == path
      name = key.split("#")[1].to_s
      found << "#{path}:1: ABSTRACT_UNSIGNED holds #{name}, which is signed or gone: remove its entry" unless held.include?(name)
    end
    found
  end

  # What the inline RBS rule finds in the lines of a file: a def with no
  # signature above it (the comment block directly above, at its indent, holds
  # a line starting with "#:" or "# @rbs"), an attr_* with no trailing "#:"
  # type, a record member (Data.define or Struct.new) with no "# @rbs @member:"
  # pin in its class body, an abstract base method with no return signature,
  # and an untyped in a signature with no reason.
  #: (String, Array[String]) -> Array[String]
  def self.inline_rbs_problems(path, lines)
    found = abstract_problems(path, lines)
    lines.each_with_index do |line, i|
      stripped = line.strip
      problem = untyped_reason_problem(stripped)
      found << "#{path}:#{i + 1}: #{problem}" unless problem.empty?
      record_member_problems(path, lines, i).each { |member| found << member }
      if stripped.start_with?("def ") || stripped.start_with?("private def ") || stripped.start_with?("protected def ")
        indent = line[/\A */].length
        covered = false
        j = i - 1
        while j >= 0
          above = lines[j]
          break unless above[/\A */].length == indent && above.strip.start_with?("#")
          text = above.strip
          covered = true if text.start_with?("#:") || text.start_with?("# @rbs")
          j -= 1
        end
        found << "#{path}:#{i + 1}: #{stripped[0, 40]} has no inline RBS signature" unless covered
      elsif stripped.start_with?("attr_reader ") || stripped.start_with?("attr_writer ") || stripped.start_with?("attr_accessor ")
        found << "#{path}:#{i + 1}: #{stripped[0, 40]} has no trailing #: type" unless stripped.include?("#:")
      end
    end
    found
  end

  # Whether a signature line takes an Array[untyped] that is not the
  # element reader's.
  #: (String) -> bool
  def self.untyped_parameter?(stripped)
    return false unless stripped.start_with?("#: (")
    arrow = stripped.index(" -> ")
    params = arrow.nil? ? stripped : stripped[0, arrow].to_s
    return false unless params.include?("Array[untyped]")
    return true unless stripped.start_with?(ELEMENT_READER)
    returned = stripped[ELEMENT_READER.length, stripped.length].to_s.split("#")[0].to_s.strip
    returned == "void" || returned.include?("untyped")
  end

  # The member a line pins as Array[untyped], "" when it pins none.
  #: (String) -> String
  def self.untyped_pin(stripped)
    return "" unless stripped.start_with?("# @rbs @")
    at = stripped.index(" # ")
    pinned = at.nil? ? stripped : stripped[0, at].to_s
    return "" unless pinned.end_with?(": Array[untyped]")
    pinned["# @rbs @".length, pinned.length - "# @rbs @".length - ": Array[untyped]".length].to_s
  end

  # Whether code assigns name on a receiver other than self.
  #: (String, String) -> bool
  def self.list_assignment?(code, name)
    target = "." + name + " = "
    at = code.index(target)
    while !at.nil?
      before = code[0, at].to_s
      own = before.end_with?("self") && (before.length == 4 || !before[before.length - 5, 1].to_s.match?(/[A-Za-z0-9_]/))
      return true unless own
      at = code.index(target, at + 1)
    end
    false
  end

  # ------------------------------------------------------------- ports
  #
  # The Ports table of docs/architecture.md names every method of every port
  # under carat/ports/, and only those: it is the contract an agent reads.
  # The section is found by its heading name, never by a number.
  ARCHITECTURE = "docs/architecture.md"

  # The name of a section heading line: the text after its hashes with a
  # leading section number dropped ("## 6. Ports" and "## Ports" both name
  # Ports), "" for a line that is no heading of the second level.
  #: (String) -> String
  def self.section_name(stripped)
    return "" unless stripped.start_with?("## ")
    stripped[3, stripped.length].to_s.sub(/\A[0-9]+(\.[0-9]+)*\.? +/, "").strip
  end

  # The rows of the port table: the port's name, then the method names the
  # code spans of its second cell give, each cut at its parenthesis; a span
  # that is no method name (a value, a constant) is left out.
  #: (String) -> Array[untyped] # the rows read are mixed
  def self.port_rows(text)
    rows = []
    inside = false
    text.each_line do |line|
      stripped = line.strip
      inside = section_name(stripped) == "Ports" if stripped.start_with?("## ")
      next unless inside && stripped.start_with?("| `")
      cells = stripped.split("|")
      row = [cells[1].to_s.delete("`").strip]
      top_spans(cells[2].to_s).each do |span|
        name = span.split("(")[0].to_s.strip
        row << name if name.match?(/\A[a-z_][a-z0-9_]*[?!=]?\z/)
      end
      rows << row
    end
    rows
  end

  # The code spans of a table cell outside the parentheses of its prose,
  # so a parameter a note names is no method.
  #: (String) -> Array[String]
  def self.top_spans(cell)
    spans = []
    depth = 0
    inside = false
    current = ""
    cell.each_char do |char|
      if char == "`"
        spans << current if inside && depth == 0
        inside = !inside
        current = ""
      elsif inside
        current += char
      elsif char == "("
        depth += 1
      elsif char == ")" && depth > 0
        depth -= 1
      end
    end
    spans
  end

  # One line per port without a row, per method the row misses, and per
  # method the row names that the port does not define; a port is its
  # name, then its methods.
  #: (Array[untyped], Array[untyped]) -> Array[String] # a table value is mixed
  def self.port_problems(ports, rows)
    problems = []
    ports.each do |port|
      name = Carat::Json.element(port, 0).to_s
      listed = []
      rows.each { |row| listed = row if Carat::Json.element(row, 0).to_s == name }
      if listed.empty?
        problems << "the Ports table of #{ARCHITECTURE} has no row for #{name}"
        next
      end
      i = 1
      while i < port.length
        problems << "#{name}##{Carat::Json.element(port, i)} is missing from the Ports table of #{ARCHITECTURE}" unless listed.include?(Carat::Json.element(port, i).to_s)
        i += 1
      end
      i = 1
      while i < listed.length
        problems << "the Ports table of #{ARCHITECTURE} names #{name}##{Carat::Json.element(listed, i)}, which #{name} does not define" unless port.include?(Carat::Json.element(listed, i).to_s)
        i += 1
      end
    end
    problems
  end

  # ----------------------------------------------------------- holders
  #
  # A class the composition root keeps in a reader keeps every shared
  # object it stores (one of a type the assembly keeps in a reader) in a
  # reader too, and the assembly test checks each such reader by identity,
  # naming it after its holder: .holder.reader. A holder may instead have
  # the assembly record the object in its wiring ledger, from the object
  # its construction passes, and the test check held("holder", "slot").
  ASSEMBLY = "carat/adapters/editor_assembly.rb"
  ASSEMBLY_TEST = "test/adapters_assembly.rb"

  # The typed readers of a text, each its name and its bare type, from
  # attr_reader lines of one name and a trailing #: type.
  #: (String) -> Array[NamedType]
  def self.typed_readers(text)
    readers = []
    text.each_line do |line|
      stripped = line.strip
      next unless stripped.start_with?("attr_reader :") && stripped.include?("#:")
      name = stripped.split("#:")[0].to_s.sub("attr_reader :", "").strip
      next if name.include?(",")
      readers << NamedType.new(name: name, type: stripped.split("#:")[1].to_s.split("#")[0].to_s.strip.split("::").last.to_s)
    end
    readers
  end

  # The text of a file's class with the classes and modules nested in it
  # left out: a nested class is a holder of its own (nested_of), not a part
  # of the holder of the file.
  #: (String) -> String
  def self.without_nested(text)
    out = +""
    top = -1
    skip = -1
    text.each_line do |line|
      stripped = line.strip
      indent = line[/\A */].to_s.length
      if skip >= 0
        skip = -1 if stripped == "end" && indent == skip
        next
      end
      if top < 0
        top = indent if stripped.start_with?("class ")
      elsif indent == top + 2 && (stripped.start_with?("class ") || stripped.start_with?("module "))
        skip = indent
        next
      end
      out << line
    end
    out
  end

  # The text of the class NAME, from its line to its end, "" when the text
  # declares none.
  #: (String, String) -> String
  def self.nested_of(text, name)
    out = +""
    inside = false
    indent = 0
    text.each_line do |line|
      stripped = line.strip
      if !inside
        if stripped == "class #{name}" || stripped.start_with?("class #{name} ")
          inside = true
          indent = line[/\A */].to_s.length
          out << line
        end
        next
      end
      out << line
      break if stripped == "end" && line[/\A */].to_s.length == indent
    end
    out
  end

  # One line per ledger record of an object the holder's construction
  # does not pass for the record's slot, and per record of a slot the
  # holder does not store as @slot = slot; then the problems of the
  # keyword pass of the holder's kind; then one line per shared reader
  # the assembly test never names after the holder.
  #: (String, String, Array[String], String, untyped, bool) -> Array[String] # a table value is mixed
  def self.holder_problems(holder, text, shared, named, assembly, readerless)
    problems = []
    built = construction(holder, assembly)
    ledger_records(holder, assembly).each do |record|
      slot = Carat::Json.element(record, 0).to_s
      object = Carat::Json.element(record, 1).to_s
      if !passes?(built, slot, object)
        problems << "#{holder} has a ledger record of #{slot} as #{object}, which its construction does not pass"
      elsif !text.include?("@#{slot} = #{slot}\n")
        problems << "#{holder} has a ledger record of #{slot}, which it does not store as @#{slot} = #{slot}"
      end
    end
    keyword_problems = readerless ? readerless_keyword_problems(holder, text, shared, named, assembly) : rbs_keyword_problems(holder, text, shared, named, assembly)
    keyword_problems.each { |problem| problems << problem }
    typed_readers(text).each do |reader|
      next unless shared.include?(reader.type)
      problems << "#{ASSEMBLY_TEST} never checks #{holder}.#{reader.name}, a shared #{reader.type}" unless named.include?(".#{holder}.#{reader.name}")
    end
    problems
  end

  # The keyword pass of a readerless holder, read from its
  # initialize signature alone: one line per keyword of def initialize
  # the one-line #: signature does not type, and per keyword it types
  # shared that the holder does not store as @keyword = keyword or that
  # has no ledger record the assembly test reads.
  #: (String, String, Array[String], String, untyped) -> Array[String] # a table value is mixed
  def self.readerless_keyword_problems(holder, text, shared, named, assembly)
    problems = []
    typed = signature_keywords(text)
    typed_names = []
    typed.each { |keyword| typed_names << keyword.name }
    initialize_keywords(text).each do |keyword|
      problems << "#{holder} takes #{keyword}, which the one-line #: signature above its def initialize does not type" unless keyword.empty? || typed_names.include?(keyword)
    end
    typed.each do |typed_keyword|
      keyword = typed_keyword.name
      type = typed_keyword.type
      next unless shared.include?(type)
      if text.include?("@#{keyword} = #{keyword}\n")
        problem = ledger_problem(holder, keyword, assembly, named)
        problems << "#{holder} takes the shared #{type} #{keyword} #{problem}" unless problem.empty?
      else
        problems << "#{holder} takes the shared #{type} #{keyword}, which it does not store as @#{keyword} = #{keyword}"
      end
    end
    problems
  end

  # The keyword pass of any other holder: one line per keyword of def
  # initialize it stores as @keyword = keyword without a reader, whose
  # # @rbs line types it shared, that has no ledger record the assembly
  # test reads.
  #: (String, String, Array[String], String, untyped) -> Array[String] # a table value is mixed
  def self.rbs_keyword_problems(holder, text, shared, named, assembly)
    problems = []
    reader_names = []
    typed_readers(text).each { |reader| reader_names << reader.name }
    initialize_keywords(text).each do |keyword|
      next if reader_names.include?(keyword) || !text.include?("@#{keyword} = #{keyword}\n")
      text.each_line do |line|
        stripped = line.strip
        next unless stripped.start_with?("# @rbs @#{keyword}: ")
        type = stripped.split(": ")[1].to_s.strip.split("::").last.to_s
        next unless shared.include?(type)
        problem = ledger_problem(holder, keyword, assembly, named)
        problems << "#{holder} stores the shared #{type} #{keyword} #{problem}" unless problem.empty?
      end
    end
    problems
  end

  # The keywords of every def initialize line of a text, in order.
  #: (String) -> Array[String]
  def self.initialize_keywords(text)
    keywords = []
    text.each_line do |line|
      stripped = line.strip
      next unless stripped.start_with?("def initialize(")
      inner = stripped[15, stripped.length - 15].split(")")[0].to_s
      inner.split(",").each { |param| keywords << param.split(":")[0].to_s.strip }
    end
    keywords
  end

  # The keywords of the initialize signature of a text, each its name and
  # its bare type, from the #: line above def initialize; a part with no
  # name: type shape is left out.
  #: (String) -> Array[NamedType]
  def self.signature_keywords(text)
    pairs = []
    previous = ""
    text.each_line do |line|
      stripped = line.strip
      if stripped.start_with?("def initialize(") && previous.start_with?("#: (")
        inner = previous[4, previous.length - 4].split(") ->")[0].to_s
        inner.split(", ").each do |part|
          next unless part.include?(": ")
          pairs << NamedType.new(name: part.split(": ")[0].to_s.strip, type: part.split(": ")[1].to_s.strip.split("::").last.to_s)
        end
      end
      previous = stripped
    end
    pairs
  end

  # Why the holder's shared keyword is not covered by the wiring ledger:
  # no record of it in the assembly's text, or a record the assembly test
  # never reads; "" when it is covered. That the record is of the object
  # the construction passes is the record check of holder_problems.
  #: (String, String, untyped, String) -> String # a table value is mixed
  def self.ledger_problem(holder, keyword, assembly, named)
    recorded = false
    ledger_records(holder, assembly).each { |record| recorded = true if Carat::Json.element(record, 0).to_s == keyword }
    return "without a reader or a ledger record" unless recorded
    return "in a ledger record #{ASSEMBLY_TEST} never reads with held(\"#{holder}\", \"#{keyword}\")" unless named.include?("held(\"#{holder}\", \"#{keyword}\")")
    ""
  end

  # The construction line of the holder in the assembly's text, the last
  # line assigning it, "" when none does.
  #: (String, untyped) -> String # a table value is mixed
  def self.construction(holder, assembly)
    built = ""
    assembly.to_s.each_line do |line|
      stripped = line.strip
      built = stripped if stripped.start_with?("@#{holder} = ")
    end
    built
  end

  # The holder's ledger records in the assembly's text, in their order,
  # each its slot and the text of the object it records.
  #: (String, untyped) -> Array[untyped] # a table value is mixed
  def self.ledger_records(holder, assembly)
    marker = "@wiring.record(\"#{holder}\", \""
    records = []
    assembly.to_s.each_line do |line|
      stripped = line.strip
      next unless stripped.start_with?(marker)
      parts = stripped.sub(marker, "").split("\", ")
      records << [parts[0].to_s, parts[1].to_s.chomp(")")]
    end
    records
  end

  # The handlers the assembly has no construction line for, in the order of
  # their first ledger record: each is built by a register function, which
  # the assembly calls with the objects it records.
  #: (String) -> Array[String]
  def self.registered_holders(assembly)
    holders = []
    marker = "@wiring.record(\""
    assembly.each_line do |line|
      stripped = line.strip
      next unless stripped.start_with?(marker)
      holder = stripped.sub(marker, "").split("\"")[0].to_s
      holders << holder unless holders.include?(holder) || !construction(holder, assembly).empty?
    end
    holders
  end

  # A handler the assembly records that one register call builds for two
  # names, and the holder whose register call it is.
  REGISTERED_WITH = { "vglobal_command_handler" => "global_command_handler" }

  # The register call of the handler in the assembly's text, the last line
  # calling it, "" when none does.
  #: (String, String) -> String
  def self.register_call(holder, assembly)
    own = REGISTERED_WITH.key?(holder) ? REGISTERED_WITH[holder].to_s : holder
    marker = "UseCases::#{camel(own)}.register("
    call = ""
    assembly.each_line do |line|
      stripped = line.strip
      call = stripped if stripped.start_with?(marker)
    end
    call
  end

  # One line per ledger record of a handler a register function builds: a
  # handler with no register call, a record of an object the call does not
  # pass for the record's slot (by keyword, or as the argument after the
  # table), and a record of a slot the handler does not store as
  # @slot = slot. The guard reads the record, so the record must be the
  # object the call hands over.
  #: (String, String, String) -> Array[String]
  def self.register_problems(holder, text, assembly)
    problems = []
    call = register_call(holder, assembly)
    ledger_records(holder, assembly).each do |record|
      slot = Carat::Json.element(record, 0).to_s
      object = Carat::Json.element(record, 1).to_s
      if call.empty?
        problems << "#{holder} has a ledger record of #{slot}, which the assembly neither constructs nor registers"
      elsif !passes?(call, slot, object) && !call.include?(", #{object})") && !call.include?(", #{object},")
        problems << "#{holder} has a ledger record of #{slot} as #{object}, which its register call does not pass"
      elsif !text.include?("@#{slot} = #{slot}\n")
        problems << "#{holder} has a ledger record of #{slot}, which it does not store as @#{slot} = #{slot}"
      end
    end
    problems
  end

  # Whether the construction line passes the value for the keyword, as
  # its first or a later keyword, before a comma or the closing
  # parenthesis.
  #: (String, String, String) -> bool
  def self.passes?(built, keyword, value)
    ["(", " "].each { |before| [",", ")"].each { |after| return true if built.include?("#{before}#{keyword}: #{value}#{after}") } }
    false
  end

  # Only the self-test uses this: the holder problems of its test holder,
  # the dispatcher, that name the ledger, the reader problems left out.
  #: (String, Array[String], String, untyped) -> Array[String] # a table value is mixed
  def self.ledger_problems_of(text, shared, named, assembly)
    out = []
    holder_problems("dispatcher", text, shared, named, assembly, false).each { |problem| out << problem if problem.include?("ledger") }
    out
  end

  # Vim messages spelled in more than one file, each with the queue item
  # that gives it one home and removes its line. Lint refuses a message
  # literal in a second file unless it is listed here, and a listed message
  # that no longer repeats, so the list only shrinks.
  KNOWN_REPEATED_MESSAGES = {
    "E32: No file name" => "file_command_handler.rb and save_file.rb: queue item messages-tidy",
    "E33: No previous substitute regular expression" => "vim_pattern.rb and substitute_lines.rb: queue item messages-tidy",
    "E474: Invalid argument" => "history_command_handler.rb and messages_command_handler.rb: queue item messages-tidy",
    "E484: Can't open file" => "path_info.rb, visit_target.rb, and open_file.rb: queue item messages-tidy",
    "E486: Pattern not found:" => "find_match.rb and substitute_lines.rb: queue item messages-tidy",
    "E488: Trailing characters:" => "five files: queue item messages-tidy",
    "E939: Positive count required" => "register_count.rb and substitute_lines.rb: queue item messages-tidy"
  }

  DIGITS = "0123456789"
  NAME_CHARS = "abcdefghijklmnopqrstuvwxyz0123456789_"
  WORD_CHARS = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_:"

  # The fixed text of each Vim message literal in a line of code: from a
  # quote followed by E, digits, and a colon, up to the closing quote, an
  # interpolation, or an escape, trimmed.
  #: (untyped) -> Array[String] # a table value is mixed
  def self.message_literals(line)
    text = line.to_s
    found = []
    i = 0
    while i + 3 < text.length
      quote = text[i, 1]
      if (quote == "\"" || quote == "'") && text[i + 1, 1] == "E"
        j = i + 2
        j += 1 while j < text.length && DIGITS.include?(text[j, 1])
        if j > i + 2 && text[j, 1] == ":"
          k = j
          while k < text.length
            ch = text[k, 1]
            break if ch == quote || ch == "\\" || (ch == "#" && text[k + 1, 1] == "{")
            k += 1
          end
          found << text[i + 1, k - i - 1].strip
          i = k
        end
      end
      i += 1
    end
    found
  end

  # The files of the collected "message<TAB>path" pairs that spell message.
  #: (Array[String], String) -> Array[String]
  def self.message_files(found, message)
    files = []
    found.each do |pair|
      parts = pair.split("\t")
      files << parts[1] if parts[0] == message && !files.include?(parts[1])
    end
    files
  end

  # Why the collected "message<TAB>path" pairs break the repeated message
  # rule: a message spelled in two or more files and not in known, and a
  # message of known that is no longer in two.
  #: (Array[String], Hash[String, String]) -> Array[String]
  def self.repeat_problems(found, known)
    problems = []
    messages = []
    found.each do |pair|
      message = pair.split("\t")[0]
      messages << message unless messages.include?(message)
    end
    messages.each do |message|
      files = message_files(found, message)
      if files.length > 1 && !known.key?(message)
        problems << "\"#{message}\" is spelled in #{files.join(", ")}; give it one home in Domain::Messages"
      end
    end
    known.each_key do |message|
      if message_files(found, message).length < 2
        problems << "KNOWN_REPEATED_MESSAGES lists \"#{message}\", which is no longer in two files; remove its line"
      end
    end
    problems
  end

  # The symbol names a line of code spells (":name", not "A::B" or "key:").
  #: (String) -> Array[String]
  def self.symbol_names(code)
    names = []
    i = 0
    while i < code.length
      if code[i, 1] == ":" && (i == 0 || !WORD_CHARS.include?(code[i - 1, 1]))
        j = i + 1
        j += 1 while j < code.length && NAME_CHARS.include?(code[j, 1])
        names << code[i + 1, j - i - 1] if j > i + 1
        i = j
      else
        i += 1
      end
    end
    names
  end

  # The name an instance method definition line defines, private or
  # protected allowed, or "" for any other line and for a class method.
  #: (String) -> String
  def self.def_name(stripped)
    rest = stripped
    rest = rest.sub("private ", "") if rest.start_with?("private ")
    rest = rest.sub("protected ", "") if rest.start_with?("protected ")
    return "" unless rest.start_with?("def ")
    rest = rest.sub("def ", "")
    return "" if rest.start_with?("self.")
    words = rest.split("(")[0].to_s.split(" ")
    words.empty? ? "" : words[0]
  end

  # The defs that replace a reader of their own class body, as "LINE: ...":
  # an attr_reader or attr_accessor name two spaces inside the class, or a
  # Struct or Data member of the class line, defined again by a def at
  # that depth. Per class body, so another class's member is no reader.
  #: (String) -> Array[String]
  def self.shadow_problems(text)
    problems = []
    lines = text.lines
    lines.each_with_index do |opener, start|
      head = opener.strip
      next unless head.start_with?("class ") || head.start_with?("module ")
      next if head.end_with?("end")
      indent = opener[/\A */].length
      readers = []
      readers.concat(symbol_names(code_of(head))) if head.include?("Struct.new(") || head.include?("Data.define(")
      defs = []
      numbers = []
      i = start + 1
      while i < lines.length
        line = lines[i]
        depth = line[/\A */].length
        stripped = line.strip
        break if stripped == "end" && depth == indent
        if depth == indent + 2
          readers.concat(symbol_names(code_of(stripped))) if stripped.start_with?("attr_reader ") || stripped.start_with?("attr_accessor ")
          name = def_name(stripped)
          unless name.empty?
            defs << name
            numbers << i + 1
          end
        end
        i += 1
      end
      defs.each_with_index do |name, k|
        problems << "#{numbers[k]}: def #{name} replaces the reader #{name} of its class; rename one" if readers.include?(name)
      end
    end
    problems
  end

  # The modes the configuration binds keys in: every keymap scope but
  # leader and group, which bind no key to an action.
  #: (String) -> Array[String]
  def self.binding_modes(config)
    modes = []
    config.each_line do |line|
      next unless line.start_with?("keymap.")
      mode = line.split(" ")[0].to_s.sub("keymap.", "")
      next if mode == "leader" || mode == "group" || modes.include?(mode)
      modes << mode
    end
    modes
  end

  # Whether a line of code holds a configuration line binding a key, a
  # literal beginning "keymap.<mode> " for one of modes.
  #: (untyped, Array[String]) -> bool # a table value is mixed
  def self.binding_literal?(line, modes)
    modes.each do |mode|
      return true if line.include?("\"keymap.#{mode} ") || line.include?("'keymap.#{mode} ")
    end
    false
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("lint")

    # ------------------------------------------------------------- naming
    #
    # Ruby's naming conventions, the mechanical part: one public class or
    # module per file, named after the file, in the namespace of its layer
    # directory (feature subdirectories add none; a plugin's directory adds
    # Plugins::<Name>); CamelCase classes; upper snake case constants;
    # snake_case methods without unclear abbreviations; predicates ending in
    # "?" and returning bool, and no get_, is_, or has_; "!" only beside its
    # safe twin; no set_ method taking one value; alternate constructors
    # named from_; and the suffixes of handlers, ports, doubles, and concerns.

    # ------------------------------------------------------- constructors
    #
    # A behavior class takes its collaborators as required keyword
    # arguments, built once in the composition root; a default only for a
    # collaborator that takes no arguments, keeps no state, and does no I/O.
    # Every behavior class follows the rule, and so does every record's
    # initialize; the shared-instance test in test/adapters_assembly.rb
    # checks that the composition root hands each shared object to all its
    # holders.

    violations = []

    # The plugin link overrides every request of the plugin API's host.
    host_methods = defs_of(File.read("carat/plugin_api.rb"), "class Host")
    link_methods = defs_of(File.read("carat/use_cases/plugins/plugin_link.rb"), "class PluginLink")
    host_methods.each do |name|
      violations << "carat/use_cases/plugins/plugin_link.rb: PluginLink does not override Host##{name}" unless link_methods.include?(name)
    end

    modes = binding_modes(File.read("config/default.caratrc"))
    found_messages = []
    source_files.each do |path|
      text = File.read(path)
      next if path == "carat/domain/default_config.rb" # generated, data only
      from_layer = layer_of(path)

      concern = path.include?("/concerns/")
      if concern && !text.include?("Readers the including class provides:")
        violations << "#{path}: a concern lists the readers it depends on"
      end
      text.each_line.with_index(1) do |line, number|
        stripped = line.strip
        if concern && stripped.start_with?("#:")
          violations << "#{path}:#{number}: a concern's methods carry # @rbs skip, since a signature on a mixed-in method is not applied"
        end
        next if stripped.start_with?("#")
        if from_layer == "plugins" && plugin_reference?(stripped)
          violations << "#{path}:#{number}: a plugin names only the plugin API, never the editor's layers"
        end
        if from_layer
          problem = reference_problem(from_layer, code_of(stripped))
          violations << "#{path}:#{number}: #{problem}" unless problem.empty?
        end
        problem = tool_name_problem(path, stripped)
        violations << "#{path}:#{number}: #{problem}" unless problem.empty?
        if concern
          problem = concern_problem(stripped)
          violations << "#{path}:#{number}: #{problem}" unless problem.empty?
        end
        FORBIDDEN.each do |pattern, reason|
          violations << "#{path}:#{number}: #{reason}" if stripped.include?(pattern)
        end
        if !path.start_with?("carat/plugins/") && binding_literal?(stripped, modes)
          violations << "#{path}:#{number}: a key binding is a line of config/default.caratrc or of a plugin's manifest, never a Ruby literal"
        end
        message_literals(stripped).each do |message|
          pair = "#{message}\t#{path}"
          found_messages << pair unless found_messages.include?(pair)
        end
        if path != "carat/plugin_api.rb"
          problem = boundary_problem(stripped)
          violations << "#{path}:#{number}: #{problem}" unless problem.empty?
        end
        problem = class_method_problem(stripped)
        violations << "#{path}:#{number}: #{problem}" unless problem.empty?
        problem = thread_problem(path, stripped.to_s)
        violations << "#{path}:#{number}: #{problem}" unless problem.empty?
        if stripped.include?(".send(") && !stripped.include?(".send(:")
          violations << "#{path}:#{number}: send with a computed name is not compiled by Spinel"
        end
        if stripped.start_with?("require_relative ")
          target = stripped.sub("require_relative ", "").delete("\"'")
          full = File.expand_path(target, File.dirname(path)).sub(Dir.pwd + "/", "") + ".rb"
          problem = double_require_problem(path, full)
          violations << "#{path}:#{number}: #{problem}" unless problem.empty?
        end
        if stripped.start_with?("require_relative ") && from_layer
          target = stripped.sub("require_relative ", "").delete("\"'")
          full = File.expand_path(target, File.dirname(path)).sub(Dir.pwd + "/", "") + ".rb"
          to_layer = layer_of(full)
          if from_layer == "plugins"
            own_dir = path == "carat/plugins/registry.rb" ? "carat/plugins/" : File.dirname(path) + "/"
            unless full == "carat/plugin_api.rb" || full.start_with?(own_dir)
              violations << "#{path}:#{number}: a plugin may require only carat/plugin_api.rb and files in its own directory"
            end
          elsif to_layer && LAYER_RANK.key?(to_layer) && LAYER_RANK.key?(from_layer)
            if from_layer == "plugin_api"
              violations << "#{path}:#{number}: the plugin API requires nothing"
            elsif LAYER_RANK[to_layer] > LAYER_RANK[from_layer]
              violations << "#{path}:#{number}: #{from_layer} may not require #{to_layer} (outer layer)"
            elsif to_layer != from_layer && LAYER_RANK[to_layer] == 4 && LAYER_RANK[from_layer] == 4
              violations << "#{path}:#{number}: #{from_layer} may not require #{to_layer} (the doubles and the drivers stay apart)"
            end
          end
        end
      end
    end

    repeat_problems(found_messages, KNOWN_REPEATED_MESSAGES).each { |problem| violations << problem }

    # Naming and constructors, over every file of the library.
    Dir.glob("carat/**/*.rb").sort.each do |path|
      next if path == "carat/domain/default_config.rb"
      text = File.read(path)
      shadow_problems(text).each { |problem| violations << "#{path}:#{problem}" }
      header_problems(text).each { |problem| violations << "#{path}:#{problem}" }
      lines = text.lines
      expected = expected_declaration(path)
      if expected.declared?
        declaration_problems(lines, expected.namespaces, expected.base).each { |problem| violations << "#{path}: #{problem}" }
      end
      record = text.include?("< Struct.new(") || text.include?("< Data.define(")
      keywords = (layer_of(path) && layer_of(path) != "plugins" && layer_of(path) != "plugin_api") || record
      one_call_problems(lines).each { |problem| violations << "#{path}: #{problem}" } unless one_call_exempt?(path, text)
      reader_problems(lines).each { |problem| violations << "#{path}: #{problem}" } if readerless?(path)
      private_constant_problems(text).each { |problem| violations << "#{path}: #{problem}" } if path.start_with?("carat/use_cases/")
      lines.each_with_index do |line, i|
        stripped = line.strip
        next if stripped.start_with?("#")
        problem = class_problem(path, stripped)
        problem = constant_problem(stripped) if problem.empty?
        if problem.empty? && stripped.start_with?("def ")
          returns = ""
          above = i > 0 ? lines[i - 1].strip : ""
          returns = above.split("->").last.to_s.split("#")[0].to_s.strip if above.start_with?("#:") && above.include?("->")
          problem = method_problem(path, stripped, returns, text)
          problem = constructor_problem(stripped) if problem.empty? && keywords
        end
        problem = member_problem(stripped) if problem.empty?
        violations << "#{path}:#{i + 1}: #{problem}" unless problem.empty?
      end
    end

    # No file reads a use case's constant from outside the use case's
    # file: the constants shared by several use cases live in the domain.
    owned = []
    Dir.glob("carat/use_cases/**/*.rb").sort.each do |path|
      expected = expected_declaration(path)
      next unless expected.declared?
      constants_of(File.read(path).to_s).each { |name| owned << [path, expected.base, name] }
    end
    readers = []
    readers.concat(Dir.glob("carat/**/*.rb"))
    readers.concat(Dir.glob("bin/*.rb"))
    readers.concat(Dir.glob("test/**/*.rb"))
    readers.concat(Dir.glob("bench/*.rb"))
    readers.sort.each do |path|
      next if path == "test/lint.rb"
      File.read(path).to_s.each_line.with_index(1) do |line, number|
        stripped = line.to_s.strip
        next if stripped.start_with?("#")
        code = code_of(stripped)
        next unless code.include?("::")
        owned.each do |home, klass, name|
          next if home == path
          violations << "#{path}:#{number}: #{klass}::#{name} is private to #{home}; a shared constant lives in the domain" if constant_read?(code, klass.to_s, name.to_s)
        end
      end
    end

    required = []
    required.concat(source_files)
    required.concat(Dir.glob("test/**/*.rb"))
    required.concat(Dir.glob("bench/*.rb"))
    required.sort.each do |path|
      next if path == "test/lint.rb"
      File.read(path).to_s.each_line.with_index(1) do |line, number|
        stripped = line.to_s.strip
        next if stripped.start_with?("#")
        TMPDIR_REQUIRES.each do |pattern, reason|
          violations << "#{path}:#{number}: #{reason}" if stripped.include?(pattern)
        end
      end
    end

    edited = []
    edited.concat(source_files)
    edited.concat(Dir.glob("test/*.rb"))
    edited.sort.each do |path|
      next if path == "carat/domain/buffer.rb"
      # In the test runner, with every other test in the program, the line
      # each_line.with_index yields is untyped, so it is converted before
      # the helper, which would widen otherwise.
      File.read(path).each_line.with_index(1) do |line, number|
        stripped = line.strip
        next if stripped.start_with?("#")
        violations << "#{path}:#{number}: only Buffer changes its lines; use the buffer primitives" if lines_mutation?(stripped.to_s)
      end
    end

    # Records: keyword_init on every Struct record, and keyword arguments
    # at every construction of a record, in the library, the executables,
    # the tests, and the benchmark.
    built = []
    built.concat(source_files)
    built.concat(Dir.glob("test/*.rb"))
    built.concat(Dir.glob("bench/*.rb"))
    built.sort!
    names = []
    built.each { |path| names.concat(record_names(File.read(path).to_s)) }
    built.each do |path|
      text = File.read(path).to_s
      own = !record_names(text).empty?
      lines = text.lines
      lines.each_with_index do |line, i|
        stripped = line.to_s.strip
        next if stripped.start_with?("#")
        code = code_of(stripped)
        following = i + 1 < lines.length ? code_of(lines[i + 1].to_s.strip) : ""
        problem = struct_problem(code)
        problem = construction_problem(code, names, own, following) if problem.empty?
        violations << "#{path}:#{i + 1}: #{problem}" unless problem.empty?
      end
    end

    # The port table names every port's methods, and only those.
    ports = []
    Dir.glob("carat/ports/*.rb").sort.each do |path|
      expected = expected_declaration(path)
      next unless expected.declared?
      name = expected.base
      port = [name]
      defs_of(File.read(path).to_s, "class #{name}").each { |method| port << method.to_s unless method.to_s == "initialize" }
      ports << port
    end
    port_problems(ports, port_rows(File.read(ARCHITECTURE).to_s)).each { |problem| violations << problem }

    # Every holder the assembly keeps reads its shared objects out, and the
    # assembly test checks each one; the test calls the plugin host host.
    assembly_text = File.read(ASSEMBLY).to_s
    assembly = typed_readers(assembly_text)
    shared = []
    assembly.each { |reader| shared << reader.type }
    homes = {}
    Dir.glob("carat/**/*.rb").sort.each do |path|
      expected = expected_declaration(path)
      homes[expected.base] = path if expected.declared?
    end
    named = File.read(ASSEMBLY_TEST).to_s.gsub("host.", "a.plugins.")
    # A class nested in a file of the library (one a feature adds to the file
    # of its concern, so no file is new) is the holder of its own readers.
    nests = {}
    Dir.glob("carat/**/*.rb").sort.each do |path|
      File.read(path).to_s.each_line do |line|
        stripped = line.strip
        nests[stripped.sub("class ", "").split(" ")[0].to_s] = path if stripped.start_with?("class ") && line[/\A */].to_s.length >= 6
      end
    end
    assembly.each do |reader|
      home = homes[reader.type]
      if home.nil?
        nest = nests[reader.type]
        next if nest.nil?
        holder_problems(reader.name, nested_of(File.read(nest.to_s).to_s, reader.type), shared, named, assembly_text, false).each { |problem| violations << "#{nest}: #{problem}" }
        next
      end
      holder_problems(reader.name, without_nested(File.read(home.to_s).to_s), shared, named, assembly_text, readerless?(home.to_s)).each { |problem| violations << "#{home}: #{problem}" }
    end

    # Every handler a register function builds has its ledger records of the
    # objects the register call passes, which the handler stores.
    registered_holders(assembly_text).each do |holder|
      home = homes[camel(REGISTERED_WITH.key?(holder) ? REGISTERED_WITH[holder].to_s : holder)]
      register_problems(holder, home.nil? ? "" : File.read(home.to_s).to_s, assembly_text).each { |problem| violations << "#{ASSEMBLY}: #{problem}" }
    end

    # The code map covers every file of the five roots and names no missing one.
    map_group_problems(map_files, File.read(MAP).to_s).each { |problem| violations << problem }
    # The map reads as layers, context groups with a boundary and a Uses:
    # line, and entries of names only; a class name that several files
    # declare is qualified.
    declared = []
    Dir.glob("carat/**/*.rb").sort.each { |path| declared << File.read(path).to_s }
    map_layout_problems(File.read(MAP).to_s, colliding_class_names(declared)).each { |problem| violations << problem }
    # Each group's Uses: line names the groups its files require with
    # require_relative, no more and no fewer.
    uses_paths = map_ruby_files
    uses_sources = []
    uses_paths.each { |path| uses_sources << File.read(path).to_s }
    map_uses_problems(File.read(MAP).to_s, uses_paths, uses_sources).each { |problem| violations << problem }

    # Lists of program objects: no bare Array[untyped] parameter, and a
    # member pinned Array[untyped] assigned only where it is pinned.
    carat_files = Dir.glob("carat/**/*.rb").sort.map { |path| path.to_s }
    pinned_names = []
    pinned_owners = []
    carat_files.each do |path|
      File.read(path).to_s.lines.each do |line|
        name = untyped_pin(line.strip)
        next if name.empty?
        pinned_names << name
        pinned_owners << path
      end
    end
    carat_files.each do |path|
      next if path == "carat/domain/default_config.rb"
      File.read(path).to_s.lines.each_with_index do |line, i|
        stripped = line.strip
        if untyped_parameter?(stripped) && !UNTYPED_PARAMETERS.key?(path)
          violations << "#{path}:#{i + 1}: an Array[untyped] parameter passes program objects bare; pass their list class with a typed reader (docs/spinel-notes.md)"
        end
        code = code_of(stripped)
        j = 0
        while code.include?(" = ") && j < pinned_names.length
          name = pinned_names[j].to_s
          if pinned_names.index(name) == j && list_assignment?(code, name)
            owned = false
            k = 0
            while k < pinned_names.length
              owned = true if pinned_names[k].to_s == name && pinned_owners[k].to_s == path
              k += 1
            end
            violations << "#{path}:#{i + 1}: assigns #{name}, pinned Array[untyped] in #{pinned_owners[j]}; keep the list in its class behind a typed reader (docs/spinel-notes.md)" unless owned
          end
          j += 1
        end
      end
    end

    # Inline RBS: every method and attribute of every Ruby file Spinel
    # compiles (carat/, test/, bench/, bin/) carries a signature. The
    # reasoned untyped under carat/ are counted against UNTYPED_REASONS, the
    # ones of the programs against PROGRAM_UNTYPED_REASONS.
    missing = []
    reasoned_found = 0
    program_found = 0
    INLINE_RBS_ROOTS.each do |root|
      Dir.glob("#{root}**/*.rb").sort.each do |path|
        next if path == "carat/domain/default_config.rb"
        lines = File.read(path).lines
        lines.each do |line|
          next unless untyped_reasoned?(line)
          if path.start_with?("carat/")
            reasoned_found += 1
          else
            program_found += 1
          end
        end
        inline_rbs_problems(path, lines).each { |problem| missing << problem }
      end
    end
    problem = untyped_reasons_problem(reasoned_found, UNTYPED_REASONS)
    missing << "carat/: #{problem}" unless problem.empty?
    program_problem = program_untyped_reasons_problem(program_found, PROGRAM_UNTYPED_REASONS)
    missing << "test/, bench/, bin/: #{program_problem}" unless program_problem.empty?
    missing.each { |m| STDOUT.puts m }

    # The rules themselves, against a line each must refuse and one each must
    # let through, so a broken rule fails here instead of passing silently.
    # The inline RBS rule reads every Ruby file Spinel compiles: carat/, and
    # the programs of test/, bench/, and bin/. A known bad row for each of
    # them, before the rule can read the real tree.
    sample = ["module X\n", "  def self.a(x)\n", "    x\n", "  end\n", "end\n"]
    signed = ["module X\n", "  #: (Integer) -> Integer\n", "  def self.a(x)\n", "    x\n", "  end\n", "  attr_reader :n #: Integer\n", "end\n"]
    reasonless = ["module X\n", "  #: (untyped) -> Integer\n", "  def self.a(x)\n", "    0\n", "  end\n", "end\n"]
    attr_only = ["class X\n", "  attr_accessor :n\n", "end\n"]
    inline_rows = []
    ["carat/domain/x.rb", "test/x.rb", "bench/x.rb", "bin/x.rb", "test/runner/x.rb"].each do |where|
      inline_rows << inline_rbs_problems(where, sample)
      inline_rows << inline_rbs_problems(where, reasonless)
      inline_rows << inline_rbs_problems(where, attr_only)
      inline_rows << inline_rbs_problems(where, signed)
    end
    bad_def = ["x.rb:2: def self.a(x) has no inline RBS signature"]
    bad_reason = ["x.rb:2: untyped in a signature has no reason: end the line with ` # why` (docs/conventions.md)"]
    bad_attr = ["x.rb:2: attr_accessor :n has no trailing #: type"]
    want_rows = []
    ["carat/domain/x.rb", "test/x.rb", "bench/x.rb", "bin/x.rb", "test/runner/x.rb"].each do |where|
      want_rows << bad_def.map { |row| row.sub("x.rb", where) }
      want_rows << bad_reason.map { |row| row.sub("x.rb", where) }
      want_rows << bad_attr.map { |row| row.sub("x.rb", where) }
      want_rows << []
    end
    t.assert_equal(want_rows, inline_rows, "an unsigned def, an attr with no type, and an untyped with no reason fail in carat/, test/, bench/, bin/, and test/runner/")
    # A record's members: a Data.define or Struct.new member needs its
    # "# @rbs @member:" pin in the class body, in every root the rule reads.
    data_bare = ["module X\n", "  class Point < Data.define(:row, :col)\n", "  end\n", "end\n"]
    data_some = ["module X\n", "  class Point < Data.define(:row, :col)\n", "    # @rbs @row: Integer\n", "  end\n", "end\n"]
    data_all = ["module X\n", "  class Point < Data.define(:row, :col)\n", "    # @rbs @row: Integer\n", "    # @rbs @col: Integer\n", "  end\n", "end\n"]
    struct_bare = ["class Run < Struct.new(:out, :code, keyword_init: true)\n", "end\n"]
    struct_all = ["class Run < Struct.new(:out, :code, keyword_init: true)\n", "  # @rbs @out: String\n", "  # @rbs @code: Integer\n", "end\n"]
    member_reasoned = ["class Box < Data.define(:value)\n", "  # @rbs @value: untyped # a plugin's table, whose empty literal a pinned type refuses\n", "end\n"]
    member_reasonless = ["class Box < Data.define(:value)\n", "  # @rbs @value: untyped\n", "end\n"]
    member_string = ["rows = [\"class Command < Data.define(:id)\\nend\\n\"]\n", "rows << \"Point = Struct.new(:x)\\n\"\n"]
    member_rows = []
    member_want = []
    ["carat/domain/x.rb", "test/x.rb", "bench/x.rb", "bin/x.rb"].each do |where|
      member_rows << inline_rbs_problems(where, data_bare)
      member_rows << inline_rbs_problems(where, data_some)
      member_rows << inline_rbs_problems(where, data_all)
      member_rows << inline_rbs_problems(where, struct_bare)
      member_rows << inline_rbs_problems(where, struct_all)
      member_rows << inline_rbs_problems(where, member_reasoned)
      member_rows << inline_rbs_problems(where, member_reasonless)
      member_rows << inline_rbs_problems(where, member_string)
      member_want << ["#{where}:2: the record Point has no # @rbs @row: pin for its member row", "#{where}:2: the record Point has no # @rbs @col: pin for its member col"]
      member_want << ["#{where}:2: the record Point has no # @rbs @col: pin for its member col"]
      member_want << []
      member_want << ["#{where}:1: the record Run has no # @rbs @out: pin for its member out", "#{where}:1: the record Run has no # @rbs @code: pin for its member code"]
      member_want << []
      member_want << []
      member_want << ["#{where}:2: untyped in a signature has no reason: end the line with ` # why` (docs/conventions.md)"]
      member_want << []
    end
    t.assert_equal(member_want, member_rows, "a Data or Struct member with no pin fails in carat/, test/, bench/, and bin/; pinned, reasoned untyped, and a record in a string pass")
    t.assert_equal([true, false, true], [untyped_reasoned?(member_reasoned[1]), untyped_reasoned?(member_reasonless[1]), untyped_reasoned?("  # @rbs @code: untyped # the exit code of a hostile run")], "a member pinned untyped with a reason is counted by the budgets")
    t.assert_equal(["", "", "the programs have 364 reasoned untyped, more than the 363 held in PROGRAM_UNTYPED_REASONS: type the signature instead"], [program_untyped_reasons_problem(362, 363), program_untyped_reasons_problem(363, 363), program_untyped_reasons_problem(364, 363)], "the count of reasoned untyped of the programs")
    t.assert_equal([true, true, true, true, false, false, false], [inline_rbs_path?("carat/domain/x.rb"), inline_rbs_path?("test/x.rb"), inline_rbs_path?("test/runner/run_all.rb"), inline_rbs_path?("bench/keys.rb"), inline_rbs_path?("tools/x.rb"), inline_rbs_path?("carat.rb"), inline_rbs_path?("test/x.rb.expected")], "the paths the inline RBS rule reads")
    t.assert_equal(["", "", "the tree has 144 reasoned untyped, more than the 143 held in UNTYPED_REASONS: type the signature instead"], [untyped_reasons_problem(142, 143), untyped_reasons_problem(143, 143), untyped_reasons_problem(144, 143)], "the count of reasoned untyped")
    t.assert_equal([true, true, false, false], [plugin_reference?("x = Carat::Domain::Buffer.new"), plugin_reference?("UseCases::PluginHost"), plugin_reference?("# Domain:: in a comment"), plugin_reference?("Carat::PluginApi::Paths.join(a, b)")], "the plugin reference rule")
    t.assert_equal(["a concern has no instance variables", "a concern has no constructor", "a concern does not extend", "a concern has no included hook", "a concern does not define methods at run time", ""], [concern_problem("@count += 1"), concern_problem("def initialize"), concern_problem("extend Other"), concern_problem("included do"), concern_problem("define_method(:x) { }"), concern_problem("registry.enter(entry.name)")], "the concern rules")
    t.assert_equal(true, host_methods.length >= 27 && host_methods.include?("open_in_split") && link_methods.include?("open_in_tab"), "the link coverage rule reads both classes")
    t.assert_equal(["a", "b"], defs_of("class X\n  def a\n  end\n  def b(x)\n  end\nend\nclass Y\n  def c\n  end\nend\n", "class X"), "defs_of reads one class body")

    t.assert_equal(["", "", "use_cases may not name adapters (outer layer)", "domain may not name use_cases (outer layer)", "doubles may not name drivers (the doubles and the drivers stay apart)", "the plugin API names no layer", "ports may not name use_cases (outer layer)"], [reference_problem("use_cases", code_of("x = Domain::Buffer.new")), reference_problem("domain", code_of("show(\"UseCases::Outcome\") # UseCases::")), reference_problem("use_cases", code_of("Adapters::FramePresenter.new")), reference_problem("domain", code_of("UseCases::Outcome.none")), reference_problem("doubles", code_of("Drivers::DiskFiles.new")), reference_problem("plugin_api", code_of("Domain::Buffer")), reference_problem("ports", code_of("UseCases::Outcome"))], "the constant reference rule")
    t.assert_equal([0, 0, 1, 2, 3, 4, 4], ["domain", "plugin_api", "ports", "use_cases", "adapters", "doubles", "drivers"].map { |layer| LAYER_RANK[layer] }, "the layer ranks")
    t.assert_equal([[], ["declares 2 classes or modules at its namespace level (A, B); one per file"], ["declares B where the file name says A"], ["opens no module Carat::Domain", "declares 0 classes or modules at its namespace level (); one per file"]], [declaration_problems(["module Carat\n", "  module Domain\n", "    class A\n", "      class Inner\n"], ["Carat", "Domain"], "A"), declaration_problems(["module Carat\n", "  module Domain\n", "    class A\n", "    class B\n"], ["Carat", "Domain"], "A"), declaration_problems(["module Carat\n", "  module Domain\n", "    class B < Data.define(:x)\n"], ["Carat", "Domain"], "A"), declaration_problems(["module Carat\n"], ["Carat", "Domain"], "A")], "the one class per file rule")
    t.assert_equal(["", "class and module names are CamelCase", "a handler's name ends in Handler", "a port's name ends in Port", "a double's name starts with Fake, Memory, Manual, or Fixed", "", "a concern is named by an adjective or an -ing word", ""], [class_problem("carat/use_cases/x.rb", "class WindowHandler < ActionHandler"), class_problem("carat/domain/x.rb", "class Bad_Name"), class_problem("carat/use_cases/x.rb", "class Windows < ExHandler"), class_problem("carat/ports/x.rb", "class Terminal"), class_problem("carat/doubles/x.rb", "class StubFiles < Ports::FilePort"), class_problem("carat/doubles/x.rb", "class EditorHarness"), class_problem("carat/use_cases/concerns/x.rb", "module Report"), class_problem("carat/use_cases/concerns/x.rb", "module Reporting")], "the class name rules")
    t.assert_equal(["", "constants are upper snake case", ""], [constant_problem("MAX_DEPTH = 4"), constant_problem("MaxDepth = 4"), constant_problem("x = MAX_DEPTH")], "the constant rule")
    t.assert_equal(["", "cls is an unclear abbreviation", "a predicate ends in ? instead of starting with get_, is_, or has_", "a predicate returns bool", "a method returning bool is a predicate ending in ?, or a command listed in BOOL_COMMANDS", "", "child! has no safe twin child", "", "a setter of one value is name=, not set_name", "", "an alternate constructor is a from_ class method", "", "method names are snake_case"], [method_problem("x.rb", "def char_class(big)", "Integer", ""), method_problem("x.rb", "def cls(big)", "Integer", ""), method_problem("x.rb", "def is_open", "bool", ""), method_problem("x.rb", "def open?", "Integer", ""), method_problem("x.rb", "def open", "bool", ""), method_problem("x.rb", "def pump(state)", "bool", ""), method_problem("x.rb", "def child!(code)", "KeymapNode", "def child!(code)\n"), method_problem("x.rb", "def save!", "void", "def save\ndef save!\n"), method_problem("x.rb", "def set_root(path)", "void", ""), method_problem("x.rb", "def set_lines(from, to, lines)", "void", ""), method_problem("x.rb", "def self.build(keymaps, leader)", "Keymap", ""), method_problem("x.rb", "def self.from_config(keymaps, leader)", "Keymap", ""), method_problem("x.rb", "def readLine", "String", "")], "the method name rules")
    t.assert_equal(["", "a constructor takes keyword arguments", "", ""], [constructor_problem("def initialize(actions:, files:)"), constructor_problem("def initialize(actions, files)"), constructor_problem("def initialize(store: Store.new)"), constructor_problem("def call(state, command)")], "the constructor rule")
    member = "a member or keyword is named for its value, not with get_, is_, or has_"
    t.assert_equal([member, member, member, member, "", "", "", ""], [member_problem("attr_reader :has_text #: bool"), member_problem("class Mark < Struct.new(:row, :is_open, keyword_init: true)"), member_problem("class Pair < Data.define(:get_x)"), member_problem("def initialize(row:, has_x:)"), member_problem("class LastSubstitute < Struct.new(:pattern, :replacement_kept, keyword_init: true)"), member_problem("def initialize(history:, actions:)"), member_problem("def find(is_x, count)"), member_problem("attr_reader :text #: String")], "the member and keyword name rule")
    table = "## Ports\n\n| Port | Methods |\n| --- | --- |\n| `ClockPort` | `now`, `sleep(seconds)` returning `Time` or `\"\"` |\n| `FilePort` | `read(path)` (at most `limit` bytes), `gone` |\n\n## Next\n\n| `SignalPort` | `install` |\n"
    t.assert_equal([["ClockPort", "now", "sleep"], ["FilePort", "read", "gone"]], port_rows(table), "the port table rows read the method spans of the Ports section")
    t.assert_equal(["FilePort#write is missing from the Ports table of docs/architecture.md", "the Ports table of docs/architecture.md names FilePort#gone, which FilePort does not define", "the Ports table of docs/architecture.md has no row for SignalPort"], port_problems([["ClockPort", "now", "sleep"], ["FilePort", "read", "write"], ["SignalPort", "install"]], port_rows(table)), "the port table rule")
    holder = "class X\n  attr_reader :clock #: Ports::ClockPort\n  attr_reader :feed #: Domain::BufferFeed\n  attr_reader :depth #: Integer\n  # @rbs @actions: ActionTable\n  # @rbs @cache: Domain::LineCache\n  def initialize(actions:, clock:, feed:, cache:, depth:)\n    @actions = actions\n    @cache = cache\n"
    shared = ["ActionTable", "ClockPort", "BufferFeed"]
    named = "strangers(a.clock, [[\"dispatcher\", a.dispatcher.clock]])"
    t.assert_equal(["dispatcher stores the shared ActionTable actions without a reader or a ledger record", "test/adapters_assembly.rb never checks dispatcher.feed, a shared BufferFeed"], holder_problems("dispatcher", holder, shared, named, "", false), "the shared holder rule")
    nest = "class H\n  attr_reader :clock #: Ports::ClockPort\n  class N\n    attr_reader :feed #: Domain::BufferFeed\n  end\n  attr_reader :cache #: Domain::LineCache\nend\n"
    own = []
    typed_readers(without_nested(nest)).each { |reader| own << reader.name }
    inner = []
    typed_readers(nested_of(nest, "N")).each { |reader| inner << reader.name }
    t.assert_equal([["clock", "cache"], ["feed"], ""], [own, inner, nested_of(nest, "M")], "a holder's readers are its own class's, a nested class's are read as a holder of its own")
    built = "        @dispatcher = UseCases::Dispatcher.new(actions: @actions, clock: @clock, feed: @feed)\n"
    t.assert_equal([
      ["dispatcher has a ledger record of actions as @other, which its construction does not pass"],
      ["dispatcher stores the shared ActionTable actions in a ledger record test/adapters_assembly.rb never reads with held(\"dispatcher\", \"actions\")"],
      [],
      ["dispatcher has a ledger record of extra as @actions, which its construction does not pass"],
      ["dispatcher has a ledger record of clock, which it does not store as @clock = clock"],
      [["extra", "@a"], ["clock", "@c"]],
      [true, true, false, false]
    ], [
      ledger_problems_of(holder, shared, named + " w.held(\"dispatcher\", \"actions\")", built + "        @wiring.record(\"dispatcher\", \"actions\", @other)\n"),
      ledger_problems_of(holder, shared, named, built + "        @wiring.record(\"dispatcher\", \"actions\", @actions)\n"),
      ledger_problems_of(holder, shared, named + " w.held(\"dispatcher\", \"actions\")", built + "        @wiring.record(\"dispatcher\", \"actions\", @actions)\n"),
      ledger_problems_of(holder, shared, named + " w.held(\"dispatcher\", \"actions\")", built + "        @wiring.record(\"dispatcher\", \"actions\", @actions)\n        @wiring.record(\"dispatcher\", \"extra\", @actions)\n"),
      ledger_problems_of(holder, shared, named + " w.held(\"dispatcher\", \"actions\")", built + "        @wiring.record(\"dispatcher\", \"actions\", @actions)\n        @wiring.record(\"dispatcher\", \"clock\", @clock)\n"),
      ledger_records("dispatcher", "        @wiring.record(\"dispatcher\", \"extra\", @a)\n        @wiring.record(\"other\", \"x\", @b)\n        @wiring.record(\"dispatcher\", \"clock\", @c)\n"),
      [passes?(built.strip, "actions", "@actions"), passes?(built.strip, "feed", "@feed"), passes?(built.strip, "clock", "@actions"), passes?(built.strip, "extra", "@actions")]
    ], "the shared holder rule takes a ledger record of the object the construction passes for its slot, read by the test, of a keyword the holder stores")
    registered = "        UseCases::SubstituteHandler.register(@actions, substitute_lines: @substitute_lines)\n"
    registered_record = "        @wiring.record(\"substitute_handler\", \"substitute_lines\", @substitute_lines)\n"
    registered_text = "class S\n  def initialize(substitute_lines:)\n    @substitute_lines = substitute_lines\n"
    lsp = "        UseCases::LspStartCommandHandler.register(@commands, @services)\n        @wiring.record(\"lsp_start_command_handler\", \"services\", @services)\n"
    lsp_other = "        UseCases::LspStartCommandHandler.register(@commands, @services)\n        @wiring.record(\"lsp_start_command_handler\", \"services\", @other)\n"
    both = "        UseCases::GlobalCommandHandler.register(@commands, global_command: @global_command)\n        @wiring.record(\"global_command_handler\", \"global_command\", @global_command)\n        @wiring.record(\"vglobal_command_handler\", \"global_command\", @global_command)\n"
    t.assert_equal([
      [],
      ["substitute_handler has a ledger record of substitute_lines as @substitute_lines, which its register call does not pass"],
      ["substitute_handler has a ledger record of substitute_lines, which it does not store as @substitute_lines = substitute_lines"],
      ["substitute_handler has a ledger record of substitute_lines, which the assembly neither constructs nor registers"],
      [],
      ["lsp_start_command_handler has a ledger record of services as @other, which its register call does not pass"],
      [],
      ["substitute_handler", "lsp_start_command_handler"],
      ["global_command_handler", "vglobal_command_handler"]
    ], [
      register_problems("substitute_handler", registered_text, registered + registered_record),
      register_problems("substitute_handler", registered_text, "        UseCases::SubstituteHandler.register(@actions, substitute_lines: UseCases::SubstituteLines.new)\n" + registered_record),
      register_problems("substitute_handler", "class S\n", registered + registered_record),
      register_problems("substitute_handler", registered_text, registered_record),
      register_problems("lsp_start_command_handler", "class L\n    @services = services\n", lsp),
      register_problems("lsp_start_command_handler", "class L\n    @services = services\n", lsp_other),
      register_problems("vglobal_command_handler", "class G\n    @global_command = global_command\n", both),
      registered_holders("        @substitute_lines = X.new\n" + registered + registered_record + "        @wiring.record(\"substitute_lines\", \"files\", files)\n" + "        @substitute_lines2 = 1\n" + lsp),
      registered_holders(both)
    ], "the register rule takes a ledger record of the object the register call passes, stored by the handler, for the handlers a register function builds")
    readerless = "class F\n  # @rbs @open_float: OpenFloat\n  # @rbs @close_float: Integer\n  #: (open_float: OpenFloat, close_float: CloseFloat, depth: Integer) -> void\n  def initialize(open_float:, close_float:, depth:)\n"
    floats = ["OpenFloat", "CloseFloat"]
    wired = "        @follow = UseCases::FollowPalette.new(open_float: @open_float, close_float: @close_float, depth: 2)\n"
    float_records = "        @wiring.record(\"follow\", \"open_float\", @open_float)\n        @wiring.record(\"follow\", \"close_float\", @close_float)\n"
    float_named = "w.held(\"follow\", \"open_float\") w.held(\"follow\", \"close_float\")"
    t.assert_equal([
      ["follow takes the shared OpenFloat open_float, which it does not store as @open_float = open_float"],
      [],
      ["follow takes the shared CloseFloat close_float without a reader or a ledger record"],
      []
    ], [
      holder_problems("follow", readerless + "    @open_float = close_float\n    @close_float = close_float\n", floats, float_named, wired + "        @wiring.record(\"follow\", \"close_float\", @close_float)\n", true),
      holder_problems("follow", readerless + "    @open_float = close_float\n    @close_float = close_float\n", floats, float_named, wired + "        @wiring.record(\"follow\", \"close_float\", @close_float)\n", false),
      holder_problems("follow", readerless + "    @open_float = open_float\n    @close_float = close_float\n", floats, float_named, wired + "        @wiring.record(\"follow\", \"open_float\", @open_float)\n", true),
      holder_problems("follow", readerless + "    @open_float = open_float\n    @close_float = close_float\n", floats, float_named, wired + float_records, true)
    ], "a readerless holder stores each keyword its signature types shared under its own name, with a ledger record")
    t.assert_equal([
      ["follow takes the shared OpenFloat open_float without a reader or a ledger record", "follow takes the shared CloseFloat close_float without a reader or a ledger record"],
      ["follow stores the shared OpenFloat open_float without a reader or a ledger record"]
    ], [
      holder_problems("follow", readerless + "    @open_float = open_float\n    @close_float = close_float\n", floats, float_named, wired, true),
      holder_problems("follow", readerless + "    @open_float = open_float\n    @close_float = close_float\n", floats, float_named, wired, false)
    ], "a readerless holder checks each keyword once, by its signature, and any other holder by its # @rbs line")
    t.assert_equal([
      ["follow takes open_float, which the one-line #: signature above its def initialize does not type"],
      ["follow takes close_float, which the one-line #: signature above its def initialize does not type"],
      []
    ], [
      holder_problems("follow", "class F\n  #: (open_float: OpenFloat) -> void\n\n  def initialize(open_float:)\n    @open_float = open_float\n", floats, float_named, wired, true),
      holder_problems("follow", "class F\n  #: (open_float: ^(Integer) -> void, close_float: CloseFloat) -> void\n  def initialize(open_float:, close_float:)\n    @open_float = open_float\n    @close_float = close_float\n", floats, float_named, wired, true),
      holder_problems("follow", "class F\n  #: () -> void\n  def initialize()\n", floats, float_named, wired, true)
    ], "a readerless holder reports a keyword of def initialize its one-line signature does not type")
    t.assert_equal([["a use case has no reader (:tabs)", "a use case has no reader (:size)", "a use case has no reader (:kept)", "a use case has no reader (:kept_size)"], true, true, true, false, false], [reader_problems(["class X\n", "attr_reader :tabs #: Domain::TabList\n", "attr_accessor :size #: Integer\n", "attr_writer :depth #: Integer\n", "def call(state)\n", "private\n", "attr_reader :kept #: Integer\n", "attr_accessor :kept_size #: Integer\n"]), readerless?("carat/use_cases/discovery/open_palette.rb"), readerless?("carat/use_cases/brand_new.rb"), readerless?("carat/use_cases/brand_new_area/brand_new.rb"), readerless?("carat/use_cases/concerns/guarded.rb"), readerless?("carat/domain/buffer.rb")], "the readerless rule refuses a public or private reader or accessor in any use case, a top-level one and one of a new subdirectory among them, and leaves the concerns and other layers out")
    t.assert_equal(["", "only carat/doubles/ and carat/test_support.rb may require a test double", "only carat/doubles/ and carat/test_support.rb may require a test double", "", "", ""], [double_require_problem("carat/doubles/editor_harness.rb", "carat/doubles/fake_terminal.rb"), double_require_problem("carat.rb", "carat/doubles/fake_terminal.rb"), double_require_problem("bin/carat.rb", "carat/doubles/memory_files.rb"), double_require_problem("carat/test_support.rb", "carat/doubles/manual_signals.rb"), double_require_problem("carat/adapters/editor_assembly.rb", "carat/use_cases/move.rb"), double_require_problem("test/editor_normal.rb", "carat/doubles/fake_terminal.rb")], "the double require rule")
    t.assert_equal(false, File.read("carat.rb").include?("doubles/"), "the production require graph names no double")
    t.assert_equal(["", "a Struct record is declared with keyword_init: true", ""], [struct_problem("class Cursor < Struct.new(:row, :col, keyword_init: true)"), struct_problem("class Cursor < Struct.new(:row, :col)"), struct_problem("class Position < Data.define(:row, :col)")], "the keyword_init rule")
    t.assert_equal(["Cursor", "Position"], record_names("class Cursor < Struct.new(:row, keyword_init: true)\n  class Position < Data.define(:row)\nclass Other\n"), "record_names reads Struct and Data declarations")
    t.assert_equal(["", "a record is built with keyword arguments", "", "a record is built with keyword arguments", "", "", "a record is built with keyword arguments", "", ""], [construction_problem("c = Cursor.new(row: 0, col: 0)", ["Cursor"], false, ""), construction_problem("c = D::Cursor.new(0, 0)", ["Cursor"], false, ""), construction_problem("n = LayoutNode.new(kind)", ["Node"], false, ""), construction_problem("new(text, codes)", ["DecodedLine"], true, ""), construction_problem("o = Options.new", ["Options"], false, ""), construction_problem("Manifest.new(", ["Manifest"], false, "name: \"\","), construction_problem("Manifest.new(", ["Manifest"], false, "\"\","), construction_problem("x = Array.new(3, 0)", ["Cursor"], true, ""), construction_problem("e = Event.new()", ["Event"], false, "")], "the record construction rule")
    t.assert_equal("x = \"\" ", code_of("x = \"Domain::Buffer\" # UseCases::"), "code drops strings and comments")
    t.assert_equal([["E1: Bad thing", "E22: No"], ["E2: Two"], []], [message_literals("say(\"E1: Bad thing\\n\", 'E22: No')"), message_literals("x(\"E2: Two " + "#" + "{a}\")"), message_literals("x(\"Error: E3 is not\")")], "message_literals reads the fixed text of Vim messages")
    t.assert_equal(["\"E1: A\" is spelled in a.rb, b.rb; give it one home in Domain::Messages", "KNOWN_REPEATED_MESSAGES lists \"E4: D\", which is no longer in two files; remove its line"], repeat_problems(["E1: A\ta.rb", "E1: A\tb.rb", "E2: B\ta.rb", "E3: C\ta.rb", "E3: C\tc.rb"], {"E3: C" => "x", "E4: D" => "y"}), "the repeated message rule")
    t.assert_equal(["3: def row replaces the reader row of its class; rename one", "7: def hover replaces the reader hover of its class; rename one"], shadow_problems("class X < Struct.new(:row, keyword_init: true)\n  attr_reader :hover #: Integer\n  def row\n  end\n  def self.hover\n  end\n  private def hover\n  end\n  def hover=(x)\n  end\nend\nclass Y\n  def row\n  end\nend\n"), "the reader shadow rule")
    modes_seen = binding_modes("keymap.leader <Space>\nkeymap.group <leader>f Files\nkeymap.normal j motion.down\nkeymap.visual_line j motion.down\nkeymap.normal k motion.up\n")
    t.assert_equal([["normal", "visual_line"], true, true, false, false], [modes_seen, binding_literal?("PICK = \"keymap.normal <CR> pick.accept\"", modes_seen), binding_literal?("['keymap.visual_line > op.shift']", modes_seen), binding_literal?("return \"keymap.leader takes one key\"", modes_seen), binding_literal?("x = \"keymap.normalize\"", modes_seen)], "the hard-coded binding rule")
    # Scenario "The editor never names the tool".
    t.assert_equal(["", "names the container tool docker; the editor never knows which tool runs", "names the container tool podman; the editor never knows which tool runs", "names the container tool nerdctl; the editor never knows which tool runs", "", "", "", "", ""], [tool_name_problem("carat/use_cases/x.rb", "x = 1"), tool_name_problem("carat/use_cases/x.rb", "run([\"docker\", \"ps\"])"), tool_name_problem("carat/plugins/containers/plugin.rb", "ok = Podman.new"), tool_name_problem("carat/domain/x.rb", "@tool = \"nerdctl\""), tool_name_problem("carat/use_cases/x.rb", "x = 1 # docker, said in a comment"), tool_name_problem("carat/plugins/dockerfile/plugin.rb", "name = \"dockerfile\""), tool_name_problem("carat/adapters/command_containers.rb", "TOOLS = [\"docker\"]"), tool_name_problem("test/x.rb", "docker"), tool_name_problem("carat/domain/x.rb", "DOCKER_HOST_NAME = 1")], "the container tool name rule")
    # Every file of the library requires what it names, directly or through
    # a file it requires: a name whose file it leaves out loads only because
    # carat.rb puts the two in order, and the file alone cannot compile.
    carat_paths = Dir.glob("carat/**/*.rb").sort
    carat_sources = carat_paths.map { |path| File.read(path).to_s }
    unrequired_problems(carat_paths, carat_sources).each { |problem| violations << problem }

    # Scenario "A file requires what it names": the rule against a known bad
    # case and the known good cases.
    named_b = "module Carat\n  module Domain\n    class A\n      #: () -> Integer\n      def run\n        Bee.new.size\n      end\n    end\n  end\nend\n"
    class_b = "module Carat\n  module Domain\n    class Bee\n    end\n  end\nend\n"
    class_c = "require_relative \"b\"\nmodule Carat\n  module Domain\n    class C\n    end\n  end\nend\n"
    in_domain = ["carat/domain/a.rb", "carat/domain/b.rb"]
    no_require = "carat/domain/a.rb: names Bee, declared in carat/domain/b.rb, which it does not require (directly or through a file it requires)"
    t.assert_equal([
      [no_require],
      [],
      [],
      [],
      [no_require],
      [],
      [],
      []
    ], [
      unrequired_problems(in_domain, [named_b, class_b]),
      unrequired_problems(in_domain, ["require_relative \"b\"\n" + named_b, class_b]),
      unrequired_problems(["carat/domain/a.rb", "carat/domain/b.rb", "carat/domain/c.rb"], ["require_relative \"c\"\n" + named_b, class_b, class_c]),
      unrequired_problems(in_domain, ["class A\n  # Bee is named in a comment\n  X = \"Bee.new\" # and Bee in a string\nend\n", class_b]),
      unrequired_problems(in_domain, ["class A\n  #: (Bee) -> void\n  def run(b)\n  end\nend\n", class_b]),
      unrequired_problems(in_domain, ["class A\n  X = Struct.new(:a)\n  class Bee\n  end\nend\n", class_b]),
      unrequired_problems(in_domain, ["class A\n  X = Other::Bee\nend\n", class_b]),
      unrequired_problems(["carat/domain/a.rb", "carat.rb"], ["class A\nend\n", "require_relative \"carat/domain/a\"\nBee.new\n"])
    ], "a name whose file a file does not require, in code or in a signature, is a problem; a require, one through another file, a comment, a string, another namespace's name, and a constant of the file itself are not")
    use_case = "module Carat\n  module UseCases\n    class U\n      def run\n        Domain::Bee.new\n      end\n    end\n  end\nend\n"
    other_b = "module Carat\n  module Ports\n    class Bee\n    end\n  end\nend\n"
    layers = ["carat/use_cases/u.rb", "carat/domain/b.rb", "carat/ports/b.rb"]
    plugin_x = "module Carat\n  module Plugins\n    module Git\n      class X\n        def run\n          Bee.new\n        end\n      end\n    end\n  end\nend\n"
    plugin_b = "module Carat\n  module Plugins\n    module Git\n      class Bee\n      end\n    end\n  end\nend\n"
    plugins = ["carat/plugins/git/x.rb", "carat/plugins/git/b.rb", "carat/plugins/ruby/b.rb"]
    t.assert_equal([
      ["carat/use_cases/u.rb: names Bee, declared in carat/domain/b.rb, which it does not require (directly or through a file it requires)"],
      [],
      [],
      ["carat/plugins/git/x.rb: names Bee, declared in carat/plugins/git/b.rb, which it does not require (directly or through a file it requires)"],
      []
    ], [
      unrequired_problems(layers, [use_case, class_b, other_b]),
      unrequired_problems(layers, ["require_relative \"../domain/b\"\n" + use_case, class_b, other_b]),
      unrequired_problems(layers, ["require_relative \"../ports/b\"\n" + use_case.sub("Domain::Bee", "Ports::Bee"), class_b, other_b]),
      unrequired_problems(plugins, [plugin_x, plugin_b, plugin_b.sub("Git", "Ruby")]),
      unrequired_problems(plugins, ["require_relative \"b\"\n" + plugin_x, plugin_b, plugin_b.sub("Git", "Ruby")])
    ], "a layer name picks the file of that layer, and a bare name the file of the scope it is read in")
    violations.each { |v| STDOUT.puts v }
    t.assert_equal([true, true, true, true, true, false], [one_call_exempt?("carat/use_cases/ex/join_command_handler.rb", "    class JoinCommandHandler < LineCommandHandler\n"), one_call_exempt?("carat/use_cases/actions/window_handler.rb", "    class WindowHandler < ActionHandler\n"), one_call_exempt?("carat/use_cases/windows/focus_request.rb", "    class FocusRequest < Data.define(:target, :count)\n"), one_call_exempt?("carat/use_cases/plugins/plugin_host.rb", "    class PluginHost\n"), one_call_exempt?("carat/use_cases/outcome.rb", "    class Outcome\n"), one_call_exempt?("carat/use_cases/operate.rb", "    class Operate\n")], "the one-call rule leaves out handlers, records, the plugin host, and Outcome")
    t.assert_equal([["a use case exposes only call; other is public", "a use case has no public writer (:mode)"], []], [one_call_problems(["class X\n", "attr_reader :tabs\n", "def initialize(tabs:)\n", "def call(state)\n", "def self.build(x)\n", "def other(state)\n", "attr_writer :mode\n", "private\n", "def helper\n"]), one_call_problems(["class X\n", "def call(state)\n", "private\n", "def helper(state)\n"])], "the one-call rule")
    t.assert_equal([["B is not listed in a private_constant"], []], [private_constant_problems("A = 1\nB = \"b\"\nprivate_constant :A\n"), private_constant_problems("A = 1\nB = 2\nprivate_constant :A, :B\nx = A\n")], "the private constant rule")
    t.assert_equal([true, true, false, false, false], [constant_read?("x = Operate::DELETE", "Operate", "DELETE"), constant_read?("x = UseCases::Operate::DELETE", "Operate", "DELETE"), constant_read?("x = MyOperate::DELETE", "Operate", "DELETE"), constant_read?("x = Operate::DELETED", "Operate", "DELETE"), constant_read?("x = Domain::OperatorKind::DELETE", "Operate", "DELETE")], "the constant read rule")
    t.assert_equal(["test/b.rb is in no group of docs/codebase-map.md", "test/b.rb.expected is in no group of docs/codebase-map.md", "docs/codebase-map.md names carat/gone.rb, which does not exist"], map_problems(["carat.rb", "carat/a.rb", "test/a.rb", "test/a.rb.expected", "test/b.rb", "test/b.rb.expected"], map_spans("- `carat.rb` and `carat/a.rb`: x, `test/a.rb`, `carat/gone.rb`, `carat/use_cases/`, `test/NAME.rb`, `make test`")), "the code map rule")
    t.assert_equal(true, map_files.include?("tools/noruby/ruby") && map_files.include?("test/runner/run_all.rb") && !map_files.include?("tools/noruby"), "the code map rule reads files in subdirectories and no directory")
    t.assert_equal([true, true, false, true, false, false, false], [untyped_parameter?("#: (Domain::Buffer, Array[untyped]) -> void"), untyped_parameter?("#: (files: MemoryFiles, plugins: Array[untyped]) -> void"), untyped_parameter?("#: (Array[untyped], Integer) -> PendingEvent"), untyped_parameter?("#: (Array[untyped], Integer) -> untyped"), untyped_parameter?("#: () -> Array[untyped]"), untyped_parameter?("# @rbs @items: Array[untyped]"), untyped_parameter?("#: (Array[String]) -> void")], "the untyped parameter rule")
    t.assert_equal(["styles", "styles", "", true, false, false, false, true], [untyped_pin("# @rbs @styles: Array[untyped]"), untyped_pin("# @rbs @styles: Array[untyped] # a list of program objects"), untyped_pin("# @rbs @row: Integer"), list_assignment?("buffer.styles = docs.styles", "styles"), list_assignment?("self.styles = Array.new(0, nil)", "styles"), list_assignment?("x = buffer.styles", "styles"), list_assignment?("ok = buffer.styles == other", "styles"), list_assignment?("myself.styles = x", "styles")], "the shared list rule")
    t.assert_equal(0, violations.length, "no lint violations")
    t.assert_equal(0, missing.length, "every method and attribute has an inline RBS signature")
    t.finish
  end
end

LintTest.main if __FILE__ == $0
