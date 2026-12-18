module Carat
  # The plugin API: the only file a compiled plugin may require. It holds
  # the values a plugin declares and receives, the host base class whose
  # methods are the requests a plugin can make, and the plugin base class
  # it subclasses. Every request and every response is a plain value with
  # no callbacks, so the same table can later serve process plugins over
  # JSON-RPC. The file requires nothing, so a plugin that requires only
  # it cannot reach an entity, a use case, or a driver.
  module PluginApi
    MAJOR = 2
    MINOR = 28
    VERSION = "2.28"

    # The priority of a status bar segment set with set_status, and the
    # highest a plugin may give with set_segment (from 2.2). When the bar
    # is narrow, segments of lower priority are dropped first; the
    # editor's own run from 20 (the encoding) to 100 (the mode).
    STATUS_PRIORITY = 10
    PRIORITY_MAX = 99

    # The reason submit_task fails with while the plugin holds 16 tasks; a
    # plugin that waits for room compares a refusal to it.
    TASKS_FULL = "Too many tasks"

    # The events a plugin may subscribe to, by name. idle arrives with the
    # language services change, which gives the main loop an idle tick.
    EVENTS = ["buffer_open", "buffer_change", "buffer_save", "buffer_close", "buffer_rename", "cursor_move", "mode_change", "window_focus", "resize", "quit", "git_change"]

    # The types an option may have. Defaults and settings are written as
    # configuration lines; values reach the plugin as text: "true" or
    # "false", digits, the word itself, or a list's words joined by
    # newlines.
    OPTION_TYPES = ["bool", "integer", "string", "list"]

    # The slots of the tab page a scratch window opens in: the left and
    # right sidebars and the bottom panel (2.4).
    SIDES = ["left", "right", "bottom"]

    # What a plugin declares. name is lowercase letters, digits, and
    # underscores starting with a letter; version is the plugin's own;
    # api_version is "major.minor" of this API; actions maps
    # "plugin.<name>.<action>" to a description; commands maps an ex
    # command name, starting with an uppercase letter, to its abbreviation
    # or ""; bindings is a list of configuration lines
    # "keymap.<mode> <keys> <action>", the action being one of the
    # plugin's actions or a key sequence (API 2.0); events is the list of
    # event names; options is a list of configuration lines
    # "plugin.<name>.<option> <value>", one default per option (API 2.0),
    # and option_types maps the same option names to "bool", "integer",
    # "string", or "list"; filetypes lists the filetypes the plugin
    # tokenizes (API 1.3), each lowercase letters, digits, and underscores
    # starting with a letter, [] for none. The host also reads events and
    # option types given as symbols, as API 1.1 spelled them. A Data value:
    # equal by value and frozen.
    class Manifest < Data.define(:name, :version, :api_version, :actions, :commands, :bindings, :events, :options, :option_types, :filetypes)
      # @rbs @name: String
      # @rbs @version: String
      # @rbs @api_version: String
      # @rbs @actions: untyped # a manifest of the wrong shape is reported by ManifestCheck, so the member is any value until checked
      # @rbs @commands: untyped # a manifest of the wrong shape is reported by ManifestCheck, so the member is any value until checked
      # @rbs @bindings: untyped # a manifest of the wrong shape is reported by ManifestCheck, so the member is any value until checked
      # @rbs @events: untyped # a plugin's table, whose empty literal a pinned type refuses
      # @rbs @options: untyped # a manifest of the wrong shape is reported by ManifestCheck, so the member is any value until checked
      # @rbs @option_types: untyped # a manifest of the wrong shape is reported by ManifestCheck, so the member is any value until checked
      # @rbs @filetypes: untyped # a plugin's table, whose empty literal a pinned type refuses
      #
      # The actions, commands, options, and option types are untyped like the
      # bindings: the rows of ManifestCheck build manifests of the wrong shape
      # (actions that are a string, options that are a hash), and a pinned
      # Hash[String, String] on the commands is a C error where the empty
      # literal a plugin passes meets another plugin's table.

      # The description of one of the plugin's actions, or "".
      #: (String) -> String
      def describe(action)
        text = actions[action]
        text.nil? ? "" : text
      end
    end

    # One event: its name, the buffer and window ids (0 for none), the path
    # ("" for none), the cursor row and column (for resize, the rows and
    # columns of the screen; for buffer_change, the first changed row and
    # column 0), a detail (the mode name for mode_change, the old path for
    # buffer_rename, "" otherwise), and for buffer_change the number of
    # rows removed at row and the number inserted in their place (0
    # otherwise). A Data value.
    class Event < Data.define(:name, :buffer, :window, :path, :row, :col, :detail, :removed, :inserted)
      # @rbs @name: String
      # @rbs @buffer: Integer
      # @rbs @window: Integer
      # @rbs @path: String
      # @rbs @row: Integer
      # @rbs @col: Integer
      # @rbs @detail: String
      # @rbs @removed: Integer
      # @rbs @inserted: Integer

      # One line naming every field, for logs and tests.
      #: () -> String
      def to_line
        range = name == "buffer_change" ? " -#{removed} +#{inserted}" : ""
        "#{name} b#{buffer} w#{window} #{path} #{row},#{col}#{range} #{detail}".rstrip
      end
    end

    # What on_action receives: the count and register typed before the
    # key (0 and "" for none), the current buffer and window ids, the
    # buffer's path ("" for none), and the cursor. A Data value.
    class Context < Data.define(:count, :register, :buffer, :window, :path, :row, :col)
      # @rbs @count: Integer
      # @rbs @register: String
      # @rbs @buffer: Integer
      # @rbs @window: Integer
      # @rbs @path: String
      # @rbs @row: Integer
      # @rbs @col: Integer

      # The count, or the default when none was typed.
      #: (Integer) -> Integer
      def count_or(default)
        count > 0 ? count : default
      end
    end

    # What on_command receives: the name as declared, whether a bang was
    # typed, and the argument text ("" for none). A Data value.
    class Command < Data.define(:name, :bang, :args)
      # @rbs @name: String
      # @rbs @bang: bool
      # @rbs @args: String

      #: () -> bool
      def args?
        !args.empty?
      end
    end

    # One replacement of an edit request: the start row and column, the
    # exclusive end row and column, and the text to put there, which may
    # hold newlines. Rows and columns count from 0. A Data value.
    class Edit < Data.define(:from_row, :from_col, :to_row, :to_col, :text)
      # @rbs @from_row: Integer
      # @rbs @from_col: Integer
      # @rbs @to_row: Integer
      # @rbs @to_col: Integer
      # @rbs @text: String

      # An edit that replaces nothing and only inserts its text.
      #: () -> bool
      def insertion?
        from_row == to_row && from_col == to_col
      end
    end

    # The general answer to a request: whether it succeeded, a message
    # ("" for none), a number (a count, 0 when the request has none), and
    # lines (a listing, empty when the request has none). A Data value.
    class Response < Data.define(:ok, :message, :number, :lines)
      # @rbs @ok: bool
      # @rbs @message: String
      # @rbs @number: Integer
      # @rbs @lines: Array[String]

      #: (String, Integer) -> Response
      def self.success(message, number)
        Response.new(ok: true, message: message, number: number, lines: [])
      end

      #: (String) -> Response
      def self.failure(message)
        Response.new(ok: false, message: message, number: 0, lines: [])
      end

      #: (Array[String]) -> Response
      def self.listing(lines)
        Response.new(ok: true, message: "", number: lines.length, lines: lines)
      end
    end

    # The answer to a request about a window: whether it succeeded, a
    # message ("" for none), and the id of the window it is about (0 when
    # it failed or there is none). A Data value.
    class WindowResponse < Data.define(:ok, :message, :window)
      # @rbs @ok: bool
      # @rbs @message: String
      # @rbs @window: Integer

      #: (String, Integer) -> WindowResponse
      def self.success(message, window)
        WindowResponse.new(ok: true, message: message, window: window)
      end

      #: (String) -> WindowResponse
      def self.failure(message)
        WindowResponse.new(ok: false, message: message, window: 0)
      end
    end

    # The answer to following a container's logs (API 2.25): whether it
    # succeeded, a message ("" for none, the reason when it failed), the
    # id of the task whose lines fill the buffer (0 when it failed), and the
    # id of the read-only buffer that holds them (0 when it failed). A Data
    # value.
    class LogsResponse < Data.define(:ok, :message, :task, :buffer)
      # @rbs @ok: bool
      # @rbs @message: String
      # @rbs @task: Integer
      # @rbs @buffer: Integer

      #: (Integer, Integer) -> LogsResponse
      def self.success(task, buffer)
        LogsResponse.new(ok: true, message: "", task: task, buffer: buffer)
      end

      #: (String) -> LogsResponse
      def self.failure(message)
        LogsResponse.new(ok: false, message: message, task: 0, buffer: 0)
      end
    end

    # Where and how a float opens (from 2.3): anchor "editor" counts row
    # and col (each -10000 to 10000) from the screen's top-left cell,
    # "cursor" from the cursor cell; height and width are its text rows
    # and columns, at least 1; the host pads the text with one column on
    # each side, inside the box; border draws a one-cell border around
    # it (in the style of option.winborder, none drawing none, or the
    # float's own style from set_float_border, 2.13) with the
    # title at the left of its top edge, so a bordered box is width + 4
    # columns wide under a drawn border and width + 2 under none, as
    # Host#float_frame answers; z from 0 to 1000 stacks it, higher on
    # top; enter makes it the current window. An "editor" box keeps a
    # margin of one cell from the screen's edges and is cut to fit inside
    # it; a "cursor" box is cut to the screen. wrap (from 2.26) makes the
    # host wrap a line longer than the text room on further rows: every
    # line of such a float starts with two cells, its mark column, which a
    # wrapped row fills with a faint mark and a space (the lines of a
    # plugin that wants it blank hold two spaces there), and its text
    # follows after the hang, the line's indent at most 24 cells and half
    # the room; a row breaks after the last space or one of `, ( .` within
    # its last 16 cells, else at the last text cell; nothing is cut
    # sideways. false keeps the cut of a row that runs past the room. A
    # wrapping float paints every row in NormalFloat, with no menu row,
    # bar, or mark: style_float refuses a selected row on it, and its
    # spans are kept. A Data value.
    class FloatOptions < Data.define(:anchor, :row, :col, :height, :width, :border, :title, :z, :enter, :wrap)
      # @rbs @anchor: String
      # @rbs @row: Integer
      # @rbs @col: Integer
      # @rbs @height: Integer
      # @rbs @width: Integer
      # @rbs @border: bool
      # @rbs @title: String
      # @rbs @z: Integer
      # @rbs @enter: bool
      # @rbs @wrap: bool

      # Options at an offset from the editor's corner with a border, no
      # title, z 50, not entered, no wrap.
      #: (Integer, Integer, Integer, Integer) -> FloatOptions
      def self.at(row, col, height, width)
        FloatOptions.new(anchor: "editor", row: row, col: col, height: height, width: width, border: true, title: "", z: 50, enter: false, wrap: false)
      end
    end

    # The frame of a float (from 2.6): whether the request succeeded, a
    # message (the reason when it failed), the border cells on each side
    # under the current option.winborder (0 or 1), the padding columns on
    # each side, and the cells the host keeps between an "editor" box and
    # the screen's edges, and (from 2.24) the cells a modal float's depth
    # step takes on its right and below it, 1 where it is drawn (24 bits and
    # 256 colors with colors on) and 0 at 16 colors and under NO_COLOR, where
    # the float may use them. A Data value.
    class FloatFrame < Data.define(:ok, :message, :edge, :padding, :margin, :step)
      # @rbs @ok: bool
      # @rbs @message: String
      # @rbs @edge: Integer
      # @rbs @padding: Integer
      # @rbs @margin: Integer
      # @rbs @step: Integer

      #: (Integer, Integer, Integer, Integer) -> FloatFrame
      def self.success(edge, padding, margin, step)
        FloatFrame.new(ok: true, message: "", edge: edge, padding: padding, margin: margin, step: step)
      end

      #: (String) -> FloatFrame
      def self.failure(message)
        FloatFrame.new(ok: false, message: message, edge: 0, padding: 0, margin: 0, step: 0)
      end

      # The columns of a box whose text is width columns wide.
      #: (Integer) -> Integer
      def box_width(width)
        width + 2 * (edge + padding)
      end
    end

    # The answer to a request for one piece of text: whether it succeeded,
    # a message ("" for none, the reason when it failed), and the text ("" when
    # it failed). A Data value.
    class TextResponse < Data.define(:ok, :message, :text)
      # @rbs @ok: bool
      # @rbs @message: String
      # @rbs @text: String

      #: (String) -> TextResponse
      def self.success(text)
        TextResponse.new(ok: true, message: "", text: text)
      end

      #: (String) -> TextResponse
      def self.failure(message)
        TextResponse.new(ok: false, message: message, text: "")
      end
    end

    # The answer to a buffer read: ok is false, with the reason in message,
    # when there is no such buffer; otherwise the buffer id, its path (""
    # for none), copies of its lines, the cursor of the current window
    # when the buffer is the current one (0, 0 otherwise), and the modified
    # flag. A Data value.
    class BufferView < Data.define(:ok, :message, :buffer, :path, :lines, :row, :col, :modified)
      # @rbs @ok: bool
      # @rbs @message: String
      # @rbs @buffer: Integer
      # @rbs @path: String
      # @rbs @lines: Array[String]
      # @rbs @row: Integer
      # @rbs @col: Integer
      # @rbs @modified: bool

      #: (String) -> BufferView
      def self.missing(message)
        BufferView.new(ok: false, message: message, buffer: 0, path: "", lines: [], row: 0, col: 0, modified: false)
      end
    end

    # The answer to a stat: ok is false when the path cannot be read;
    # otherwise the size in bytes, the modification time in seconds,
    # whether the path is a directory (following a symbolic link), and
    # whether it is a symbolic link itself. A Data value.
    class FileInfo < Data.define(:ok, :size, :mtime, :directory, :symlink)
      # @rbs @ok: bool
      # @rbs @size: Integer
      # @rbs @mtime: Integer
      # @rbs @directory: bool
      # @rbs @symlink: bool

      #: () -> FileInfo
      def self.missing
        FileInfo.new(ok: false, size: 0, mtime: 0, directory: false, symlink: false)
      end
    end

    # What on_input receives when a prompt ends: the id the plugin gave
    # the prompt, the text typed ("" when cancelled), and whether the user
    # cancelled with Escape or a backspace on an empty line. A Data value.
    class Input < Data.define(:id, :text, :cancelled)
      # @rbs @id: String
      # @rbs @text: String
      # @rbs @cancelled: bool

      # Whether the user answered with some text.
      #: () -> bool
      def answered?
        !cancelled && !text.empty?
      end
    end

    # What on_task receives when a task the plugin submitted ends (API
    # 2.18): the id submit_task answered, whether it succeeded, a message
    # ("" for none, the reason when it failed), and the text it answered
    # ("" when it failed). A Data value.
    class TaskResult < Data.define(:id, :ok, :message, :text)
      # @rbs @id: Integer
      # @rbs @ok: bool
      # @rbs @message: String
      # @rbs @text: String

      #: (Integer, String) -> TaskResult
      def self.success(id, text)
        TaskResult.new(id: id, ok: true, message: "", text: text)
      end

      #: (Integer, String) -> TaskResult
      def self.failure(id, message)
        TaskResult.new(id: id, ok: false, message: message, text: "")
      end
    end

    # Pure path functions over "/"-separated text, for plugins and the
    # host alike: nothing here touches the disk. An absolute path starts
    # with "/"; normalize resolves "." and ".." and repeated slashes.
    module Paths
      #: (String) -> String
      def self.normalize(path)
        text = segments(path).join("/")
        return "/" + text if path.start_with?("/")
        text.empty? ? "." : text
      end

      # The names of a path after resolving "." and "..": a ".." at the
      # start of a relative path stays, one above the root is dropped. The
      # path is cut at each "/" by bytes, since String#split raises on a
      # name that is not UTF-8.
      #: (String) -> Array[String]
      def self.segments(path)
        out = []
        absolute = path.start_with?("/")
        size = path.bytesize
        start = 0
        while start <= size
          # byteindex refuses an offset on a continuation byte (Spinel
          # 84aa303b1, as CRuby); no "/" is one, so skipping them loses none.
          from = start
          from += 1 while from < size && (path.getbyte(from).to_i & 0xC0) == 0x80
          slash = path.byteindex("/", from)
          stop = slash.nil? ? size : slash
          piece = path.byteslice(start, stop - start).to_s
          if piece == ".."
            if !out.empty? && out[out.length - 1] != ".."
              out.pop
            elsif !absolute
              out << ".."
            end
          elsif !piece.empty? && piece != "."
            out << piece
          end
          start = stop + 1
        end
        out
      end

      #: (String, String) -> String
      def self.join(dir, name)
        return name if dir.empty?
        dir.end_with?("/") ? dir + name : dir + "/" + name
      end

      # The directory part: "/" for an entry of the root, "." for a bare
      # name. Found by bytes, as segments are, so a name that is not UTF-8
      # cuts where its slash is.
      #: (String) -> String
      def self.dirname(path)
        slash = path.byterindex("/")
        return "." if slash.nil?
        return "/" if slash == 0
        path.byteslice(0, slash).to_s
      end

      # The last name; "/" for the root itself.
      #: (String) -> String
      def self.basename(path)
        return "/" if path == "/"
        slash = path.byterindex("/")
        name = path
        name = path.byteslice(slash + 1, path.bytesize - slash - 1).to_s unless slash.nil?
        name
      end

      # The normalized absolute form of path, resolved against cwd when
      # it is relative.
      #: (String, String) -> String
      def self.absolute(cwd, path)
        path.start_with?("/") ? normalize(path) : normalize(join(cwd, path))
      end

      # The path relative to cwd when it lies below it, otherwise the path
      # itself; both are normalized absolute paths.
      #: (String, String) -> String
      def self.relative(cwd, path)
        return path unless inside?(cwd, path)
        prefix = cwd == "/" ? "/" : cwd + "/"
        path[prefix.length, path.length - prefix.length]
      end

      # Whether path lies strictly below root; both are normalized
      # absolute paths.
      #: (String, String) -> bool
      def self.inside?(root, path)
        prefix = root == "/" ? "/" : root + "/"
        path.start_with?(prefix) && path.length > prefix.length
      end
    end

    # The file-icon table, for plugins and the host alike: the icon name
    # of a file by its whole name, then by the text after its last dot,
    # "default" otherwise, and the file-icon highlight group each icon is
    # drawn in. The explorer draws its tree with it. The dot is found by bytes, so a name that is not UTF-8
    # finds its extension.
    module FileIcons
      NAMES = {
        "Makefile" => "makefile",
        "makefile" => "makefile",
        "GNUmakefile" => "makefile",
        ".gitignore" => "git",
        ".gitattributes" => "git",
        ".gitmodules" => "git"
      }

      EXTENSIONS = {
        "rb" => "ruby",
        "json" => "json",
        "md" => "markdown",
        "toml" => "toml",
        "sh" => "shell",
        "c" => "c",
        "h" => "c",
        "yml" => "yaml",
        "yaml" => "yaml",
        "lock" => "lock"
      }

      GROUPS = {
        "folder_closed" => "DevIconFolder",
        "folder_open" => "DevIconFolder",
        "symlink" => "DevIconSymlink",
        "ruby" => "DevIconRb",
        "json" => "DevIconJson",
        "markdown" => "DevIconMd",
        "toml" => "DevIconToml",
        "makefile" => "DevIconMakefile",
        "shell" => "DevIconSh",
        "c" => "DevIconC",
        "yaml" => "DevIconYml",
        "git" => "DevIconGitIgnore",
        "lock" => "DevIconLock",
        "default" => "DevIconDefault"
      }

      # The icon name of a file name, the last segment of a path.
      #: (String) -> String
      def self.file_type(name)
        whole = NAMES[name]
        return whole unless whole.nil?
        dot = name.byterindex(".")
        return "default" if dot.nil? || dot == 0
        by_extension = EXTENSIONS[name.byteslice(dot + 1, name.bytesize - dot - 1).to_s]
        by_extension.nil? ? "default" : by_extension
      end

      # The name of the file-icon group of an icon name, DevIconDefault
      # for one without its own.
      #: (String) -> String
      def self.group_of(icon)
        group = GROUPS[icon]
        group.nil? ? "DevIconDefault" : group
      end
    end

    # The requests a plugin can make, one method each. The host hands every
    # plugin its own instance at activation, so the host knows which plugin
    # owns a scratch buffer, a sign, a status segment, or an option. Every
    # method here raises but read_buffer, move_cursor, and set_segment,
    # which answer a failure; the editor's host overrides them all.
    # Buffers and windows are addressed by id, the number the editor gives
    # each when it is created and never gives another; 0 means the current
    # one.
    class Host
      # Returns a BufferView of the buffer with the id. The base answers a
      # failure rather than raising, as ActionHandler#call does: a raising
      # base joins its nil into the return of every override, and the
      # plugins that read the view make Spinel drop the seeds of their
      # signed methods and run the passes of its fixpoint again.
      #: (Integer) -> BufferView
      def read_buffer(buffer)
        BufferView.missing("Host#read_buffer: not implemented")
      end

      # Applies the Edit values to the buffer as one validated transaction
      # and returns a Response whose number is the count; one bad item
      # refuses them all and changes nothing.
      # @rbs buffer: Integer
      # @rbs edits: Array[untyped] # the edit list is the plugin API's
      # @rbs return: Response
      def edit_buffer(buffer, edits)
        raise NotImplementedError, "Host#edit_buffer"
      end

      # Moves the cursor of the current window, clamped into the buffer,
      # and returns a Response. The base answers a failure rather than
      # raising, as read_buffer does: a program that loads a plugin and no
      # host would otherwise type the answer untyped.
      #: (Integer, Integer) -> Response
      def move_cursor(row, col)
        Response.failure("Host#move_cursor: not implemented")
      end

      # Opens, or refreshes and focuses, the plugin's scratch buffer with
      # that title in the tab page's "left" or "right" sidebar, width
      # columns wide, or its "bottom" panel (2.4), width rows high, unless
      # the slot's size option is set, holding the lines, with its own
      # keymap built from bindings, keymap lines
      # "keymap.<mode> <keys> <action>" as in the manifest. A new
      # buffer's syntax is the plugin's name when the manifest declares
      # that filetype (API 2.1), so the plugin tokenizes its own
      # lines. Returns a WindowResponse with the window's id.
      # @rbs title: String
      # @rbs side: String
      # @rbs width: Integer
      # @rbs lines: Array[String]
      # @rbs bindings: untyped # keymap lines a plugin gives, checked as strings
      # @rbs return: WindowResponse
      def open_scratch(title, side, width, lines, bindings)
        raise NotImplementedError, "Host#open_scratch"
      end

      # Replaces every line of the plugin's scratch buffer with that title
      # and returns a Response.
      #: (String, Array[String]) -> Response
      def set_scratch_lines(title, lines)
        raise NotImplementedError, "Host#set_scratch_lines"
      end

      # Draws the row (0-based) of the plugin's scratch buffer with that
      # title as the current entry, a full-width selection fill with the
      # bar at its first cell, and returns a Response (from 2.17); -1 draws
      # none, a row outside the buffer fails, and set_scratch_lines clears
      # the mark. Under NO_COLOR only the bar is drawn.
      #: (String, Integer) -> Response
      def mark_scratch_row(title, row)
        raise NotImplementedError, "Host#mark_scratch_row"
      end

      # Gives the plugin's scratch buffer with that title a head row (from
      # 2.27): the slot's header row reads the title at col 1, the count,
      # dim, two cells after it, and the hints right-aligned to the last
      # text cell, a hint a key and its label split at the first space, the
      # key in the text colour and the label dim, one cell between them and
      # two between hints; narrower, whole hints drop from the right, the
      # last kept. The text is painted when the head row changes, never per
      # key. Fails with "No scratch buffer T" for an unknown title and with
      # the reason for more than 8 hints, a hint of more than 40 bytes, a
      # count of more than 12, or a control character; a failed request
      # changes nothing. An empty hint list takes the head away.
      #: (String, String, Array[String]) -> Response
      def set_scratch_head(title, count, hints)
        raise NotImplementedError, "Host#set_scratch_head"
      end

      # Closes the window showing the plugin's scratch buffer with that
      # title and returns a Response.
      #: (String) -> Response
      def close_scratch(title)
        raise NotImplementedError, "Host#close_scratch"
      end

      # Makes the window with the id current, and its tab page with it, and
      # returns a WindowResponse.
      #: (Integer) -> WindowResponse
      def focus_window(window)
        raise NotImplementedError, "Host#focus_window"
      end

      # Shows the file at path in the window with the id, as :e does there,
      # then makes the window current, and returns a WindowResponse with
      # the opened message.
      #: (Integer, String) -> WindowResponse
      def open_file(window, path)
        raise NotImplementedError, "Host#open_file"
      end

      # Splits the window with the id, horizontally or vertically, and
      # shows the file at path, taken as it is, in the new window, which
      # becomes current; returns a WindowResponse with its id.
      #: (Integer, String, bool) -> WindowResponse
      def open_in_split(window, path, vertical)
        raise NotImplementedError, "Host#open_in_split"
      end

      # Opens a tab page after the current one showing the file at path,
      # taken as it is; returns a WindowResponse with its window's id.
      #: (String) -> WindowResponse
      def open_in_tab(path)
        raise NotImplementedError, "Host#open_in_tab"
      end

      # Opens the file at path, taken as it is, as the tab the top row
      # shows (API 2.8): under option.gt buffers in the editing window, as
      # open_file does there, so it becomes a buffer tab; under option.gt
      # tabpages, or with no file window, in a tab page as open_in_tab.
      # Returns a WindowResponse with the id of the window showing it.
      #: (String) -> WindowResponse
      def open_as_tab(path)
        raise NotImplementedError, "Host#open_as_tab"
      end

      # Shows text in the message row, as an error when error is true, and
      # returns a Response.
      #: (String, bool) -> Response
      def message(text, error)
        raise NotImplementedError, "Host#message"
      end

      # Sets the plugin's status bar segment at STATUS_PRIORITY, ""
      # removing it, and returns a Response.
      #: (String) -> Response
      def set_status(text)
        raise NotImplementedError, "Host#set_status"
      end

      # Sets the plugin's status bar segment with a priority from 0 to
      # PRIORITY_MAX, "" removing it, and returns a Response, failed for a
      # priority out of range (from 2.2). The base answers a failure
      # rather than raising, as read_buffer does.
      #: (String, Integer) -> Response
      def set_segment(text, priority)
        Response.failure("Host#set_segment: not implemented")
      end

      # Places the icon named icon as the plugin's sign on row of the
      # buffer and returns a Response.
      #: (Integer, Integer, String) -> Response
      def place_sign(buffer, row, icon)
        raise NotImplementedError, "Host#place_sign"
      end

      # Removes the signs the plugin placed in the buffer and returns a
      # Response whose number is how many there were.
      #: (Integer) -> Response
      def clear_signs(buffer)
        raise NotImplementedError, "Host#clear_signs"
      end

      # Runs an ex command line and returns its outcome as a Response.
      #: (String) -> Response
      def run_ex(text)
        raise NotImplementedError, "Host#run_ex"
      end

      # Returns a Response whose lines are the paths of the listed file
      # buffers in the order :ls shows them, each as the buffer holds it,
      # scratch, unlisted, and unnamed buffers left out (from 2.14).
      #: () -> Response
      def list_buffers
        raise NotImplementedError, "Host#list_buffers"
      end

      # Returns a Response whose lines are the recent files (from 2.14):
      # the path of every file buffer shown in a window since the editor
      # started, most recent first, each once, kept after the buffer is
      # deleted, at most 100.
      #: () -> Response
      def recent_files
        raise NotImplementedError, "Host#recent_files"
      end

      # Returns a Response whose lines are the sorted entries of the
      # directory, failed when it cannot be read.
      #: (String) -> Response
      def list_dir(path)
        raise NotImplementedError, "Host#list_dir"
      end

      # Returns a Response whose lines are the paths, relative to root, of
      # the regular files below it, recursively, each directory's entries
      # sorted (API 2.5): an entry whose name is in ignore is neither
      # listed nor entered, a link to a directory is never entered, and a
      # link whose target is not inside root, every link resolved, is
      # skipped. Failed when root cannot be read; at 100,000 files the
      # listing stops with a message.
      #: (String, Array[String]) -> Response
      def list_files(root, ignore)
        raise NotImplementedError, "Host#list_files"
      end

      # Returns a Response whose lines are the first rows lines of the
      # regular file at path, without line endings, read only when it
      # holds at most 256 KiB (API 2.5); failed with the file system's
      # message, and for rows below 1 or above 262,144, as many lines as
      # the 256 KiB can hold (above 1000 before API 2.10).
      #: (String, Integer) -> Response
      def read_file(path, rows)
        raise NotImplementedError, "Host#read_file"
      end

      # Returns a FileInfo for the path.
      # The base answers a missing FileInfo rather than raising: at Spinel
      # f34005bf a versioned entry joins a raising base's nil into the
      # overrides' return, and the result's readers go unresolved
      # (spinel-notes, Known miscompilations).
      # @rbs path: String
      def stat(path)
        FileInfo.missing
      end

      # Returns a TextResponse with the glyph of the named icon in the
      # configured icon set, failed for an unknown name.
      # The base answers a failure rather than raising, as stat does.
      # @rbs name: String
      def icon(name)
        TextResponse.failure("Host#icon is not implemented")
      end

      # Runs the program the first word names, looked up on the PATH, with
      # the other words as its arguments, without a shell, with no input,
      # its error output discarded, in the editor's working directory, and
      # returns a TextResponse with its standard output, at most 64 KiB
      # (API 2.7). Failed without running anything for an empty command,
      # an empty word, a word holding a NUL, or a first word holding a "/";
      # failed when the program cannot start, runs past 2 seconds, when it
      # is stopped, or answers bytes that are not UTF-8; a program killed
      # at the deadline fails with its name and "ran past 2 seconds", one
      # that cannot start with "cannot run" and its name. The output is the
      # program's, so a plugin treats it as untrusted text. A git commit,
      # push, or pull, found by the subcommand read past git's global
      # options, runs only through the host's own requests and is refused
      # here, as is a git argv whose global options set an alias or an
      # include, and one whose -C directory, or whose --git-dir or
      # --work-tree value, is not an absolute path under a root of
      # language.trusted_roots (the trusted roots), since a trusted working
      # directory makes no repository above it trusted; the program task
      # refuses the same.
      # The base answers a failure rather than raising, as stat does.
      # @rbs argv: Array[String]
      def run_program(argv)
        TextResponse.failure("Host#run_program is not implemented")
      end

      # Submits a task that runs apart from the keys, so the editor keeps
      # handling keys and drawing frames while it waits, and returns a
      # Response whose number is the task's id (API 2.18). The kind names
      # what the task does and args are its arguments, text: "sleep"
      # waits the one argument's milliseconds, 1 to 60000; "program" runs
      # the words as run_program does, a name on the PATH with its
      # arguments, and its result text is the output, at most 64 KiB. The label
      # names the task for the editor's task list and notices: one line of
      # at most 40 cells, shown with control and format characters as
      # spaces, and never empty; the owner is the plugin's name, set by
      # the host, so a label cannot name another owner. The result
      # arrives through Plugin#on_task on the editor thread, once, at a
      # later turn of the loop, never during the request. Failed with "No
      # task kind K" for another kind, with the kind's own reason for a
      # bad argument (a program's, as run_program's, outside a trusted
      # root too), with "A task needs a label" for a label with nothing to show, and with "Too many tasks" while the plugin holds 16. A
      # program that cannot start, runs past 2 seconds, or answers bytes
      # that are not UTF-8 ends with an on_task result that is not ok, its
      # message the reason run_program gives.
      #: (String, Array[String], String) -> Response
      def submit_task(kind, args, label)
        raise NotImplementedError, "Host#submit_task"
      end

      # Cancels a task the plugin submitted before its result arrives, and
      # returns a Response (API 2.18); no result is delivered for it.
      # Failed with "No task N" for an id that is not one of the plugin's
      # running tasks: one that ended, one already cancelled, another
      # plugin's, or one that never was. The id `transport` answered is
      # accepted too: the push or pull it started is a job of the host, not
      # one of the plugin's running tasks, and cancelling it ends its child
      # and delivers nothing; the id of a container request (2.25) is accepted too.
      #: (Integer) -> Response
      def cancel_task(id)
        raise NotImplementedError, "Host#cancel_task"
      end

      # Commits the staged changes of the working directory's repository
      # with the message, run by the host as a job apart from the keys
      # (API 2.19), and returns a Response whose number is the job's id.
      # The message is the plugin's only input: the host builds the argv
      # itself, `git commit -m MESSAGE` under the safety words with hooks
      # (`core.hooksPath` set to /dev/null) and signing
      # (`commit.gpgsign` false) off on the command line and GIT_EDITOR set
      # to true, so no plugin can run a commit without the policy. The
      # host shows the job's first line, which says that hooks and signing
      # are off, then each line of its output and its exit status in the
      # message row, as untrusted text with its controls dropped, and
      # delivers an on_task result with the job's id when it ends: ok when
      # the exit status is 0, its message the reason otherwise. Failed
      # with "A commit needs a message" for a message with nothing but
      # blanks, with "a message holding NUL cannot be run" for one holding
      # a NUL, with "a message may hold at most 16384 bytes" for a longer
      # one, with "A commit is already running" while one runs, and with
      # the refusal run_program gives outside a trusted root. The job ends
      # with "cannot run git" when git cannot start, delivered through
      # on_task, not as a failed request. The generic program requests
      # refuse a git commit, push, or pull.
      # The host reads no repository root: a trusted working directory makes
      # no repository above it trusted, so the plugin owns the check of the
      # repository root, asking git for it and holding it to
      # language.trusted_roots before it calls.
      #: (String) -> Response
      def commit(message)
        raise NotImplementedError, "Host#commit"
      end

      # Pushes or pulls the current branch of the working directory's
      # repository to or from its upstream, run by the host as a job apart
      # from the keys (API 2.20), and returns a Response whose number is the
      # job's id. The word is the only input and is exactly "push" or
      # "pull": the host builds `git push` or `git pull --ff-only
      # --no-edit` itself, so a remote, a URL, a refspec, or an option is
      # never part of the argv, and failed with "A transport takes the word
      # push or pull" for any other word. The host shows the job's lines
      # and its exit status in the message row as untrusted text and
      # delivers an on_task result with the job's id when it ends, ok when
      # the exit status is 0. Failed with "A push or pull is already
      # running" while one runs, and with the refusal run_program gives
      # outside a trusted root.
      # The host reads no repository root: a trusted working directory makes
      # no repository above it trusted, so the plugin owns the check of the
      # repository root, asking git for it and holding it to
      # language.trusted_roots before it calls.
      #: (String) -> Response
      def transport(word)
        raise NotImplementedError, "Host#transport"
      end

      # Marks the open buffers whose files are the paths as changed on disk
      # (API 2.20), as a pull that changed those files does, and returns a
      # Response whose number is how many buffers it marked. Each marked
      # buffer stays listed with its text and becomes modified, as the
      # buffer of a deleted file does, so a write or a quit asks first and
      # `:e!` reads the file again. A path is absolute or taken from the
      # working directory; a scratch buffer and a path no buffer shows are
      # not marked, so the answer 0 is no failure.
      #: (Array[String]) -> Response
      def mark_changed(paths)
        raise NotImplementedError, "Host#mark_changed"
      end

      # Asks the host for the containers of the machine (API 2.25), as a
      # task apart from the keys, and returns a Response whose number is the
      # task's id. The plugin gives nothing: the host reads the list through
      # its container port, whatever tool answers it. The result arrives
      # through Plugin#on_task on the editor thread, at a later turn of the
      # loop: ok with a text of one line a container, its id, name, image,
      # and state separated by tabs, each line ending in a line break, a tab
      # or a line break inside a field made a space, the text raw, so a
      # plugin shows it through its own safe text; or not ok with the reason
      # (no container tool was found, the tool's status). Failed at once
      # with the port's reason when it refuses the request, and with "Too
      # many tasks" while the plugin holds 16 container requests.
      #: () -> Response
      def list_containers
        raise NotImplementedError, "Host#list_containers"
      end

      # Starts, stops, or restarts a container (API 2.25), as a task apart
      # from the keys, and returns a Response whose number is the task's id.
      # The verb is "start", "stop", or "restart" and the id the container's
      # id, 12 to 64 hexadecimal digits, the plugin's only input: the host
      # builds no argument list from it, and the port refuses an id that is
      # anything else, as an option or a path would be. The result arrives
      # through Plugin#on_task with no text, ok when the tool ended well,
      # else with the reason. Failed at once with "No container verb V" for
      # another verb, with the port's reason for a refused id or no tool,
      # and with "Too many tasks" while the plugin holds 16 container
      # requests. cancel_task accepts the id of a request in flight.
      #: (String, String) -> Response
      def control_container(verb, id)
        raise NotImplementedError, "Host#control_container"
      end

      # Follows a container's logs (API 2.25): the host asks its container
      # port for the logs of the container with the id, 12 to 64
      # hexadecimal digits, the plugin's only input, and shows the job's
      # lines as they come in a read-only buffer of the plugin in the right
      # slot, titled "logs" and the id's first 12 digits, each line cleaned
      # as untrusted text, the end of the job as a last line with its
      # status, at most 10000 lines kept. Returns a LogsResponse with the
      # task's id and the buffer's id, and focuses the buffer; a second
      # follow of the container while its job runs shows that buffer, and
      # after it ended starts a new job in the emptied buffer. Failed at
      # once with the port's reason for a refused id or no tool, and with
      # "Too many tasks" while the plugin holds 16 container requests.
      # cancel_task ends the job with the task's id, its child with it; a
      # plugin cancels it when the buffer_close event names the buffer.
      # From 2.27 the form with a place, "tab" or "split", says where the
      # logs open (a place the plugin reads from its own option); the
      # 2.25 form with the id alone keeps its meaning, the right slot,
      # and any other place fails at once with "No place W: tab or split".
      #: (String, ?String?) -> LogsResponse
      def follow_container_logs(id, place = nil)
        raise NotImplementedError, "Host#follow_container_logs"
      end

      # Filters a container's log by record (API 2.28): the buffer is the id
      # of one of the plugin's log buffers (a tab or a split of
      # follow_container_logs), the pattern one literal, ASCII smartcase, of
      # at most 256 bytes, and an empty pattern clears the filter. The host
      # keeps only the pattern at once and answers a Response, ok; one paced
      # task of the host then rebuilds the buffer's rows with the records
      # that hold the pattern (a record is a line with a level plus the lines
      # after it with none), whole, as one reload, and the pattern becomes
      # the last search. Failed with a message for a buffer that is not one
      # of the plugin's log buffers and for a pattern over the limit.
      #: (Integer, String) -> Response
      def filter_container_logs(buffer, pattern)
        raise NotImplementedError, "Host#filter_container_logs"
      end

      # Returns a TextResponse with the plugin's option value as text,
      # failed for an unknown name.
      # The base answers a failure rather than raising, as icon does.
      # @rbs name: String
      def option(name)
        TextResponse.failure("Host#option is not implemented")
      end

      # Returns a TextResponse with the absolute path of the editor's
      # working directory.
      # The base answers a failure rather than raising, as icon does.
      #: () -> TextResponse
      def working_directory
        TextResponse.failure("Host#working_directory is not implemented")
      end

      # Returns a WindowResponse with the window to open a file in: the
      # previously used window of the current tab page when it shows a
      # file buffer, otherwise the first window in layout order that does,
      # 0 when none does.
      #: () -> WindowResponse
      def editing_window
        raise NotImplementedError, "Host#editing_window"
      end

      # Returns a WindowResponse with the window of the current tab page
      # showing the plugin's scratch buffer with that title, 0 when none
      # does.
      #: (String) -> WindowResponse
      def scratch_window(title)
        raise NotImplementedError, "Host#scratch_window"
      end

      # Opens a float (from 2.3) showing the lines in a scratch buffer the
      # plugin owns, never listed nor written, placed as the FloatOptions
      # say over the current tab page, and returns a WindowResponse with
      # its window id; refused for an unknown anchor, an offset or a z out
      # of range, a size below 1, or a tab page holding 16 floats; a float
      # opened with wrap (from 2.26) wraps its lines, as FloatOptions says.
      #: (FloatOptions, Array[String]) -> WindowResponse
      def open_float(options, lines)
        raise NotImplementedError, "Host#open_float"
      end

      # Moves the plugin's float with the window id to another offset from
      # its anchor and returns a Response (from 2.3); refused for an
      # offset out of range.
      #: (Integer, Integer, Integer) -> Response
      def move_float(window, row, col)
        raise NotImplementedError, "Host#move_float"
      end

      # Replaces every line of the plugin's float with the window id, 0
      # for the current window, with the lines, and its title with the
      # title, and returns a Response (from 2.11); the window id, box, z
      # order, and focus stay, and the float's cursor goes back to its
      # first line. Fails with "No float N" for another plugin's float, an
      # unknown id, or a float switched to a listed buffer such as one of
      # the plugin's scratch buffers.
      #: (Integer, Array[String], String) -> Response
      def set_float_lines(window, lines, title)
        raise NotImplementedError, "Host#set_float_lines"
      end

      # Styles the plugin's float with the window id, 0 for the current
      # window, and returns a Response (from 2.12), replacing the style
      # it had: selected is the row drawn in PmenuSel, the other rows
      # then drawn in Pmenu as a menu's, or -1 for none (NormalFloat);
      # spans are flat quadruples of row, start column, length, and group
      # id, in code point columns, drawn as tokenize's tokens are, a later
      # span over an earlier one, a PmenuMatch span on the selected row in
      # PmenuMatchSel. A span's group is a syntax, file-icon, or markup
      # group, PmenuSel, PmenuMatch, (from 2.15) PmenuMarkSel and
      # PmenuLabelSel, a selected row's mark and bold label on its fill,
      # or (from 2.21) PmenuExtra, the dim group, by its id from
      # syntax_group; under NO_COLOR only the spans in
      # PmenuMarkSel and PmenuLabelSel are drawn. Fails
      # with "No float N" as set_float_lines does, "No row N" for a
      # selected row or a span row outside the float's lines, "Spans are
      # row, column, length, and group" for a length not a multiple of
      # four, "No span at column C length L" for a negative column or a
      # length below 1, "A wrapping float takes no selected row: -1 for
      # none" for a selected row of 0 or more on a float opened with wrap
      # (2.26), and "No float group N" for any other group; a
      # failed request changes nothing. set_float_lines drops the style.
      #: (Integer, Integer, Array[Integer]) -> Response
      def style_float(window, selected, spans)
        raise NotImplementedError, "Host#style_float"
      end

      # Gives the plugin's float with the window id, 0 for the current
      # window, a border style of its own and returns a Response (from
      # 2.13): "none", "single", "double", "rounded", or "solid", drawn as
      # option.winborder draws it, its ASCII form under option.icons ascii
      # or NO_COLOR, or "" for option.winborder again. The float is then
      # bordered whatever its FloatOptions said, "none" drawing no edge and
      # no title, and its edge is one cell for every other style;
      # set_float_lines keeps the style. Fails with "No float N" for
      # another plugin's float or an unknown id, and "No border style X:
      # none, single, double, rounded, or solid" for any other name; a
      # failed request changes nothing.
      #: (Integer, String) -> Response
      def set_float_border(window, style)
        raise NotImplementedError, "Host#set_float_border"
      end

      # Gives the plugin's float with the window id, 0 for the current
      # window, a footer, the text of its bottom edge, and returns a
      # Response (from 2.21): drawn dim from the cell after the left
      # corner with a blank on each side, cut to fit between the corners,
      # the place of the keys that matter; "" removes it. set_float_lines keeps it, and a float with no edge
      # (border style "none") draws none. Fails with "No float N" for
      # another plugin's float or an unknown id.
      #: (Integer, String) -> Response
      def set_float_footer(window, text)
        raise NotImplementedError, "Host#set_float_footer"
      end

      # Returns a FloatFrame (from 2.6): the frame a float the plugin opens
      # with that border takes under the current border style, the
      # margin the host keeps around every box, and (from 2.24) the step
      # cells, 1 or 0.
      #: (bool) -> FloatFrame
      def float_frame(border)
        raise NotImplementedError, "Host#float_frame"
      end

      # Returns a Response (from 2.23) whose number is the width in columns
      # a scratch window opens at in the "left" or "right" slot when the
      # plugin asks for the default: the slot's size option when it is
      # positive, else clamp(cols - 87, 24, 36) over the screen's columns,
      # the layout's edge cell not counted; failed for the bottom slot and
      # any other word. The base answers a failure rather than raising, as
      # option does, so a plugin keeps its own default on a host that
      # cannot answer.
      # @rbs side: String
      def side_width(side)
        Response.failure("Host#side_width is not implemented")
      end

      # Closes the plugin's float with the window id, 0 for the current
      # window, and returns a Response (from 2.3); the window under a
      # focused float becomes current.
      #: (Integer) -> Response
      def close_float(window)
        raise NotImplementedError, "Host#close_float"
      end

      # Creates an empty file at path, which must lie strictly inside root,
      # and returns a Response; refused when the name is empty, the path
      # exists, or its directory does not.
      #: (String, String) -> Response
      def make_file(root, path)
        raise NotImplementedError, "Host#make_file"
      end

      # Creates a directory at path inside root, refused as make_file is,
      # and returns a Response.
      #: (String, String) -> Response
      def make_dir(root, path)
        raise NotImplementedError, "Host#make_dir"
      end

      # Renames the entry at path inside root to name in the same directory
      # and returns a Response; refused for an empty name, a name with a
      # "/", a missing entry, or an existing target. Open buffers of the
      # entry follow it.
      #: (String, String, String) -> Response
      def rename_path(root, path, name)
        raise NotImplementedError, "Host#rename_path"
      end

      # Deletes the file or empty directory at path inside root and
      # returns a Response; a directory with entries is refused. An open
      # buffer of the file stays and becomes modified.
      #: (String, String) -> Response
      def delete_path(root, path)
        raise NotImplementedError, "Host#delete_path"
      end

      # Opens a prompt in the command-line row: text in place of ":", then
      # initial, edited with the command-line keys. Enter or a cancel
      # arrives later as an Input with the id through on_input. Returns a
      # Response, failed while another prompt is open.
      #: (String, String, String) -> Response
      def prompt(id, text, initial)
        raise NotImplementedError, "Host#prompt"
      end

      # Opens a prompt as prompt does whose every change of text arrives
      # as an Input through on_prompt_change after the key, and whose
      # bindings, keymap lines of command-line mode bound to the plugin's
      # actions, answer before the command-line keymap while it is open
      # (API 2.5). Returns a Response, failed while another prompt is
      # open.
      #: (String, String, String, Array[String]) -> Response
      def live_prompt(id, text, initial, bindings)
        raise NotImplementedError, "Host#live_prompt"
      end

      # Shows the open prompt's typed text in the plugin's float with the
      # window id (API 2.16): the cursor stands in the float's first text
      # row after the prompt text and what was typed before the command
      # line's cursor, and the command-line row stays blank. The plugin
      # fills that row, the prompt text then the typed text, whenever it
      # refills the float; the attachment ends with the prompt or the
      # float. Returns a Response, failed when the plugin holds no open
      # prompt or no float of that id.
      #: (Integer) -> Response
      def float_prompt(window)
        raise NotImplementedError, "Host#float_prompt"
      end

      # Closes the plugin's open prompt without an on_input and returns
      # to normal mode (API 2.5). Returns a Response, failed when the
      # plugin holds no open prompt.
      #: () -> Response
      def close_prompt
        raise NotImplementedError, "Host#close_prompt"
      end

      # Returns a Response whose number is the id of the syntax highlight
      # group ("Comment", "String", ... "Todo", "Error") or the file-icon
      # group ("DevIconDefault", "DevIconRb", ... "DevIconLock", API 2.1)
      # with that name, or (2.22) Added, Removed, or Folded, the groups of
      # a diff's lines, which a tokenizer's tokens may carry, or PmenuSel
      # or PmenuMatch (2.12), PmenuMarkSel or PmenuLabelSel (2.15),
      # PmenuExtra (2.21) for style_float's spans, failed with "No
      # highlight group named x" for any other name. A tokenizer resolves
      # its groups once, in activate, and gives the ids in its tokens; a
      # token in PmenuSel, PmenuMatch, PmenuMarkSel, PmenuLabelSel, or
      # PmenuExtra is dropped, and a token in Added, Removed, or Folded
      # (2.22) is kept.
      #: (String) -> Response
      def syntax_group(name)
        raise NotImplementedError, "Host#syntax_group"
      end
    end

    # What a compiled plugin implements. manifest is required; the rest
    # do nothing unless overridden. The host calls activate once with the
    # plugin's Host on the plugin's first trigger, never at startup (from
    # 2.9): the first action it declares (from a key bound to it or
    # otherwise), the first ex command it declares, the first buffer of a
    # filetype it declares that is highlighted, or, for a plugin that
    # declares none of those, the first idle after the first frame. So
    # activate reads the state it needs (the current buffer, the windows)
    # through the host rather than waiting for events: events arrive only
    # once the plugin is active. The host calls deactivate when the editor
    # quits, if the plugin was activated, on_event for every subscribed
    # event, on_action for every
    # action of the plugin, on_command for every ex command of the
    # plugin, on_input when a prompt the plugin opened ends,
    # on_prompt_change when a live prompt's text changed, on_task when a
    # task it submitted ended, and tokenize
    # for each line the editor highlights in a filetype the manifest
    # declares. A plugin
    # that raises anything in any of them, an unimplemented method's
    # NotImplementedError and a stack overflow included, is disabled.
    class Plugin
      # Returns the plugin's Manifest.
      #: () -> Carat::PluginApi::Manifest
      def manifest
        raise NotImplementedError, "Plugin#manifest"
      end

      #: (Host) -> void
      def activate(host)
      end

      #: () -> void
      def deactivate
      end

      #: (Event) -> void
      def on_event(event)
      end

      #: (String, Context) -> void
      def on_action(name, context)
      end

      #: (Command) -> void
      def on_command(command)
      end

      #: (Input) -> void
      def on_input(input)
      end

      # The text of a live prompt the plugin opened changed (API 2.5).
      #: (Input) -> void
      def on_prompt_change(input)
      end

      # A task the plugin submitted ended (API 2.18), on the editor thread.
      #: (TaskResult) -> void
      def on_task(result)
      end

      # Tokenizes one line of a buffer whose filetype the manifest
      # declares: text is the line, a copy the host reuses, so it is valid
      # during the call only; state is the state at the start of the line,
      # 0 for the first line of the buffer, or what this method returned
      # for the line before. Appends the tokens to tokens, an empty integer
      # array, as flat triples of start column, length, and group id, in
      # code point columns, with ids from Host#syntax_group, and returns
      # the state at the end of the line, a non-negative integer the plugin
      # encodes as it likes: the host only compares and passes it on.
      #: (String, String, Integer, Array[Integer]) -> Integer
      def tokenize(filetype, text, state, tokens)
        raise NotImplementedError, "Plugin#tokenize"
      end
    end
  end
end
