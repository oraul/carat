require_relative "../../plugin_api"
require_relative "argv"
require_relative "blame_reader"
require_relative "filter_check"
require_relative "safe_text"

module Carat
  module Plugins
    module Git
      # The blame of the cursor's line in the current file, a chain of tasks
      # of the async port, apart from the panel's: the tracked check
      # (`ls-files --error-unmatch -z -- PATH`, the one git run before the
      # rest, so an untracked file, a buffer with no file, and a path outside
      # the working directory run nothing more), the filter drivers of the
      # repository's own configuration, whether HEAD resolves, whether HEAD
      # holds the file (`cat-file -t HEAD:./PATH`, a file added and not
      # committed holding none), then `blame --porcelain --no-textconv -L N,N
      # -- PATH`. Every command is Argv's, run with -C from the working
      # directory, the path relative to it, so a subdirectory works and a
      # file outside it has none. The blame opens in a float at the cursor
      # with BlameReader's rows. Each refusal is a message and nothing more
      # is run; a modified buffer is told the blame is of the saved file.
      class FileView
        FLOAT_TITLE = "blame"
        TRACKED = 1
        FILTERS = 2
        COMMIT = 3
        HOLDS = 4
        RUN = 5

        # @rbs @task: Integer
        # @rbs @stage: Integer
        # @rbs @kind: String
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
          @root = ""
          @path = ""
          @line = 0
          @modified = false
          @float = 0
        end

        # Starts the blame ("blame") of the cursor's line in the current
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
          @root = PluginApi::Paths.normalize(here.text)
          full = PluginApi::Paths.absolute(@root, view.path)
          if !PluginApi::Paths.inside?(@root, full) || full == @root
            refuse(host, "#{SafeText.of(view.path)} is outside the working directory")
            return
          end
          @path = PluginApi::Paths.relative(@root, full)
          @line = view.row + 1
          @modified = view.modified
          @stage = TRACKED
          ask(host, Argv.literal(@root, ["ls-files", "--error-unmatch", "-z", "--", @path]))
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
          if @stage == TRACKED
            tracked(host, result.text)
          elsif @stage == FILTERS
            filtered(host, result.text)
          elsif @stage == COMMIT
            committed(host, result.text)
          elsif @stage == HOLDS
            held(host, result.text)
          else
            show_blame(host, result.text)
          end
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
        end

        # Says why nothing is shown, as an error.
        #: (Carat::PluginApi::Host, String) -> void
        def refuse(host, text)
          host.message("git: #{text}", true)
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
        end

        # The check of the filter drivers answered: refused while the
        # repository's own configuration sets one, since git runs a filter
        # driver on a blame; else HEAD is asked.
        #: (Carat::PluginApi::Host, String) -> void
        def filtered(host, text)
          key = FilterCheck.repository_key(text)
          unless key.empty?
            refuse(host, "refused, the repository's own configuration sets the filter driver #{SafeText.of(key)}")
            return
          end
          @stage = COMMIT
          ask(host, Argv.read(@root, ["rev-parse", "--verify", "--quiet", "HEAD"]))
        end

        # HEAD answered: none means a repository with no commit, which has
        # nothing to blame; else HEAD is asked whether it holds the file.
        #: (Carat::PluginApi::Host, String) -> void
        def committed(host, text)
          if text.strip.empty?
            refuse(host, "The repository has no commit yet")
            return
          end
          @stage = HOLDS
          ask(host, Argv.read(@root, ["cat-file", "-t", "HEAD:./#{@path}"]))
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
          options = PluginApi::FloatOptions.new(anchor: "cursor", row: 1, col: 0, height: rows.length, width: width, border: true, title: FLOAT_TITLE, z: 50, enter: false)
          opened = host.open_float(options, rows)
          if opened.ok
            @float = opened.window
            note(host)
          else
            host.message(opened.message, true)
          end
        end

        # Says that a modified buffer's blame is of the saved file.
        #: (Carat::PluginApi::Host) -> void
        def note(host)
          host.message("git: The #{@kind} is of the saved file, not of the unsaved changes of this buffer", false) if @modified
        end
      end
    end
  end
end
