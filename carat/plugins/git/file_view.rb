require_relative "../../plugin_api"
require_relative "argv"
require_relative "blame_reader"
require_relative "diff_tokens"
require_relative "filter_check"
require_relative "safe_text"
require_relative "status_reader"

module Carat
  module Plugins
    module Git
      # The diff and the blame of the current file, one chain of tasks of the
      # async port, apart from the panel's: the repository root alone first
      # (`rev-parse --show-toplevel`, from the working directory, which may
      # lie below the repository's root, and a trusted working directory says
      # nothing of the repository above it, so the answer must be one
      # absolute line and every later command is -C that root, which the host
      # holds to language.trusted_roots), the tracked check (`ls-files
      # --error-unmatch -z -- PATH`, the one git run before the rest, so an
      # untracked file, a buffer with no file, and a path outside the working
      # directory run nothing more), the filter drivers of the repository's
      # own configuration, whether HEAD resolves, for a blame whether HEAD
      # holds the file (`cat-file -t HEAD:./PATH`, a file added and not
      # committed holding none), then `diff HEAD --no-color --no-ext-diff
      # --no-textconv -- PATH` or `blame --porcelain --no-textconv -L N,N --
      # PATH`. Every command is Argv's, run with -C from the root, the path
      # relative to it, so a subdirectory works; a file outside the working
      # directory has none and runs no git at all. The diff opens in a scratch buffer in the
      # panel's slot, cut at a whole line with a marker at the read cap, its
      # lines safe text; the blame opens in a float at the cursor with
      # BlameReader's rows. Each refusal is a message and nothing more is
      # run; a modified buffer is told the answer is of the saved file.
      class FileView
        TITLE = "git diff"
        FLOAT_TITLE = "blame"
        # The box's column from the cursor when the host gives no frame: the
        # border and the padding before its first text column, which is the
        # cursor's. The host's frame (the border the option draws) wins.
        ANCHOR_COL = -2
        KEYMAP = ["keymap.normal q plugin.git.diff_close"]
        TRACKED = 1
        FILTERS = 2
        COMMIT = 3
        HOLDS = 4
        RUN = 5
        FIND = 6
        CUT = "(diff cut at the read cap)"
        HEADING = "diff against HEAD"
        NO_CHANGES = "No changes against HEAD"

        # @rbs @task: Integer
        # @rbs @stage: Integer
        # @rbs @kind: String
        # @rbs @here: String
        # @rbs @full: String
        # @rbs @root: String
        # @rbs @path: String
        # @rbs @line: Integer
        # @rbs @modified: bool
        # @rbs @float: Integer

        #: () -> void
        def initialize
          @task = 0
          @stage = 0
          @kind = ""
          @here = ""
          @full = ""
          @root = ""
          @path = ""
          @line = 0
          @modified = false
          @float = 0
        end

        # Starts the diff or the blame ("diff" or "blame") of the current
        # buffer's file, cancelling the chain in flight.
        #: (Carat::PluginApi::Host, String) -> void
        def start(host, kind)
          cancel(host)
          @kind = kind
          view = host.read_buffer(0)
          if !view.ok || view.path.empty?
            refuse(host, "A buffer with no file has no #{kind}")
            return
          end
          here = host.working_directory
          unless here.ok
            refuse(host, here.message)
            return
          end
          @here = PluginApi::Paths.normalize(here.text)
          @full = PluginApi::Paths.absolute(@here, view.path)
          if !PluginApi::Paths.inside?(@here, @full) || @full == @here
            refuse(host, "#{SafeText.of(view.path)} is outside the working directory")
            return
          end
          @line = view.row + 1
          @modified = view.modified
          @stage = FIND
          ask(host, Argv.read("", ["rev-parse", "--show-toplevel"]))
          nil
        end

        # Cancels the task in flight, whose answer is then never delivered.
        #: (Carat::PluginApi::Host) -> void
        def cancel(host)
          host.cancel_task(@task) if @task > 0
          @task = 0
        end

        # Forgets the chain, as the plugin does when the editor ends.
        #: () -> void
        def reset
          @task = 0
          @stage = 0
          @float = 0
        end

        # Closes the diff's scratch window.
        #: (Carat::PluginApi::Host) -> void
        def close(host)
          host.close_scratch(TITLE)
        end

        # Whether the task is the chain's.
        #: (Carat::PluginApi::TaskResult) -> bool
        def owns?(result)
          @task > 0 && result.id == @task
        end

        # The chain's task ended: takes the next step, or shows why not.
        #: (Carat::PluginApi::Host, Carat::PluginApi::TaskResult) -> void
        def on_task(host, result)
          @task = 0
          unless result.ok
            host.message("git: #{result.message}", true)
            return
          end
          if @stage == FIND
            found_root(host, result.text)
          elsif @stage == TRACKED
            tracked(host, result.text)
          elsif @stage == FILTERS
            filtered(host, result.text)
          elsif @stage == COMMIT
            committed(host, result.text)
          elsif @stage == HOLDS
            held(host, result.text)
          elsif @kind == "diff"
            show_diff(host, result.text)
          else
            show_blame(host, result.text)
          end
          nil
        end

        private

        # Submits the argv as the chain's task; an argv Argv does not call
        # safe (none, built by Argv) and a refusal of the host (outside a
        # trusted root, too many tasks) are shown as an error.
        #: (Carat::PluginApi::Host, Array[String]) -> void
        def ask(host, argv)
          unless Argv.safe?(argv)
            host.message("git: refused a command without the safety words", true)
            return
          end
          response = host.submit_task("program", argv, "git #{@kind}")
          if response.ok
            @task = response.number
          else
            host.message("git: #{response.message}", true)
          end
          nil
        end

        # Says why nothing is shown, as an error.
        #: (Carat::PluginApi::Host, String) -> void
        def refuse(host, text)
          host.message("git: #{text}", true)
          nil
        end

        # The root answered: the chain goes on only with exactly one absolute
        # line holding no control character, the root every later command
        # runs from, so the host checks it against the trusted roots; the
        # file's path is then relative to it. Any other answer ends the
        # chain here, whatever git found.
        #: (Carat::PluginApi::Host, String) -> void
        def found_root(host, text)
          line = root_line(text)
          unless line.start_with?("/")
            refuse(host, "the repository root could not be read, there is no #{@kind}")
            return
          end
          @root = PluginApi::Paths.normalize(line)
          if !PluginApi::Paths.inside?(@root, @full) || @full == @root
            refuse(host, "#{SafeText.of(@full)} is outside the repository")
            return
          end
          @path = PluginApi::Paths.relative(@root, @full)
          @stage = TRACKED
          ask(host, Argv.literal(@root, ["ls-files", "--error-unmatch", "-z", "--", @path]))
          nil
        end

        # The one line of the root's answer without its one trailing line
        # feed, "" for any other answer: none, a second line, or a control
        # character in it, a carriage return included.
        #: (String) -> String
        def root_line(text)
          lines = text.lines
          return "" unless lines.length == 1
          line = lines[0].to_s
          line = line.byteslice(0, line.bytesize - 1).to_s if line.end_with?("\n")
          line.each_char do |char|
            return "" if char.ord < 32 || char.ord == 127
          end
          line
        end

        # The tracked check answered: git names the path alone when the
        # index holds it, and nothing when it does not (the exit status is
        # not an answer a task gives), then the filter drivers are asked.
        #: (Carat::PluginApi::Host, String) -> void
        def tracked(host, text)
          names = text.split("\0")
          unless names.length == 1 && names[0] == @path
            refuse(host, "#{SafeText.of(@path)} is not tracked by git")
            return
          end
          @stage = FILTERS
          ask(host, Argv.read(@root, FilterCheck::WORDS))
          nil
        end

        # The check of the filter drivers answered: refused while the
        # repository's own configuration sets one, since git runs a filter
        # driver on a diff and on a blame; else HEAD is asked.
        #: (Carat::PluginApi::Host, String) -> void
        def filtered(host, text)
          key = FilterCheck.repository_key(text)
          unless key.empty?
            refuse(host, "refused, the repository's own configuration sets the filter driver #{SafeText.of(key)}")
            return
          end
          @stage = COMMIT
          ask(host, Argv.read(@root, ["rev-parse", "--verify", "--quiet", "HEAD"]))
          nil
        end

        # HEAD answered: none means a repository with no commit, which has
        # nothing to diff or blame against; the diff runs at once, the blame
        # asks first whether HEAD holds the file.
        #: (Carat::PluginApi::Host, String) -> void
        def committed(host, text)
          if text.strip.empty?
            refuse(host, "The repository has no commit yet")
            return
          end
          if @kind == "diff"
            @stage = RUN
            ask(host, Argv.literal(@root, ["diff", "HEAD", "--no-color", "--no-ext-diff", "--no-textconv", "--", @path]))
          else
            @stage = HOLDS
            ask(host, Argv.read(@root, ["cat-file", "-t", "HEAD:./#{@path}"]))
          end
          nil
        end

        # Whether HEAD holds the file answered: a file added and not
        # committed has no blame; else the blame of the cursor's line runs.
        #: (Carat::PluginApi::Host, String) -> void
        def held(host, text)
          unless text.start_with?("blob")
            refuse(host, "#{SafeText.of(@path)} is added and not committed yet, so it has no blame")
            return
          end
          @stage = RUN
          ask(host, Argv.read(@root, ["blame", "--porcelain", "--no-textconv", "-L", "#{@line},#{@line}", "--", @path]))
          nil
        end

        # Opens the diff in the scratch buffer of the panel's slot, or says
        # there is no change.
        #: (Carat::PluginApi::Host, String) -> void
        def show_diff(host, text)
          if text.empty?
            host.message("git: #{NO_CHANGES}", false)
            return
          end
          opened = host.open_scratch(TITLE, side(host), size(host), diff_rows(text), KEYMAP)
          unless opened.ok
            host.message(opened.message.to_s, true)
            return
          end
          note(host)
          nil
        end

        # The rows of the diff: the marker row that makes the buffer a diff
        # for the tokenizer, then each line as safe text; a text at the read
        # cap ends at a whole line, the last, which the cap may have split,
        # dropped, and a marker row follows.
        #: (String) -> Array[String]
        def diff_rows(text)
          rows = [""]
          rows.clear
          rows << "#{DiffTokens::MARK}#{HEADING}"
          lines = text.lines
          cut = text.bytesize >= StatusReader::TEXT_LIMIT
          last = cut ? lines.length - 1 : lines.length
          i = 0
          while i < last
            rows << SafeText.of(lines[i].to_s.chomp)
            i += 1
          end
          rows << CUT if cut
          rows
        end

        # Opens the blame float at the cursor, or says there is none.
        #: (Carat::PluginApi::Host, String) -> void
        def show_blame(host, text)
          rows = BlameReader.rows(text)
          if rows.empty?
            host.message("git: No blame for line #{@line}", true)
            return
          end
          host.close_float(@float) if @float > 0
          @float = 0
          width = 1
          rows.each { |row| width = row.length if row.length > width }
          options = PluginApi::FloatOptions.new(anchor: "cursor", row: 1, col: anchor_col(host), height: rows.length, width: width, border: true, title: FLOAT_TITLE, z: 50, enter: false, wrap: false)
          opened = host.open_float(options, rows)
          if opened.ok
            @float = opened.window
            note(host)
          else
            host.message(opened.message.to_s, true)
          end
          nil
        end

        # The box's column from the cursor under the border the host draws:
        # the edge and the padding before the first text column.
        #: (Carat::PluginApi::Host) -> Integer
        def anchor_col(host)
          frame = host.float_frame(true)
          return ANCHOR_COL unless frame.ok
          -(frame.edge + frame.padding)
        end

        # Says that a modified buffer's answer is of the saved file.
        #: (Carat::PluginApi::Host) -> void
        def note(host)
          host.message("git: The #{@kind} is of the saved file, not of the unsaved changes of this buffer", false) if @modified
          nil
        end

        # The slot the diff opens in: the panel's.
        #: (Carat::PluginApi::Host) -> String
        def side(host)
          value = host.option("side").text
          value == "left" || value == "bottom" ? value : "right"
        end

        # The diff's width in columns, its height in rows in the bottom slot.
        #: (Carat::PluginApi::Host) -> Integer
        def size(host)
          value = host.option("diff_width").text.to_i
          value >= 12 ? value : 60
        end
      end
    end
  end
end
