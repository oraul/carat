require_relative "../../plugin_api"
require_relative "argv"
require_relative "diff_tokens"
require_relative "file_view"
require_relative "filter_check"
require_relative "safe_text"
require_relative "status_reader"

module Carat
  module Plugins
    module Git
      # The git tools of the editor. Its panel lists the changed files of
      # the working tree, read from `git status --porcelain -z
      # --untracked-files=all` by StatusReader, in a scratch buffer in a
      # slot (plugin.git.side, plugin.git.width): one row a file under a
      # Staged or a Changes heading, a group with no entry having none, its
      # path shown as safe text and its group's letter, coloured, in the
      # second to last cell, a file staged and changed again a row of both
      # groups, a row saying so for a clean tree and a last row saying a
      # list was cut at the read cap. The cursor opens on the first entry;
      # a heading is no entry, and a key that acts on a file does nothing
      # on one. The repository root comes first, from
      # `git rev-parse --show-toplevel`, and the status runs from it with
      # -C; the host refuses a root that is not under a root of
      # language.trusted_roots, so the repository above a subdirectory is
      # listed when it is trusted. Every git process is a program
      # task of the host, run on the async port, never a blocking request,
      # so keys are handled and frames drawn while git runs, and each
      # carries the safety words that refuse the ext:: transport and the
      # fsmonitor hook on its command line, and --no-optional-locks on each
      # read-only one, all built by Argv, which no plugin file bypasses and
      # whose safe? check ask makes before anything is submitted. Outside
      # a root of language.trusted_roots the host runs no program, and the
      # panel says so. s and u in the panel stage and unstage the file under
      # the cursor, `git --literal-pathspecs add -- PATH` and `restore
      # --staged -- PATH` from the root (the path read literally, after --,
      # so a name that looks like an option or a pathspec stages itself),
      # then the list is read again; u first asks whether HEAD resolves and,
      # in a repository with no commit, runs `rm --cached --force -- PATH`
      # in place of the restore, a renamed file unstaged through both its
      # paths. c reads a commit message through a prompt and asks the host
      # to commit, a host request that builds the argv (hooks and signing
      # off) and runs it as a job whose lines and status the host shows;
      # the list is read again when the job ends. :GitPush and <leader>gp,
      # :GitPull and <leader>gl ask the host to push or pull the current
      # branch, a host request of the word push or pull alone, which builds
      # the argv, the policy words, and the environment itself and runs a
      # job whose lines the host shows as untrusted text with its exit
      # status; :GitCancel and <leader>gx cancel that job through
      # cancel_task, which ends its child. When the job ends the list is
      # read again when the panel is open, and the host tells git_signs, so
      # the branch's ahead and behind counts are read again. A push or a pull first
      # reads the repository root alone (`rev-parse --show-toplevel`) and
      # refuses unless the answer is one absolute line, checks the filter
      # drivers from that root, which the host holds to the trusted roots
      # (a push goes on after the check, whatever it finds), a pull reads
      # HEAD from it, and when the pull ends well reads HEAD again
      # and, when it moved and both are full object names, the files that
      # differ between the two (`diff --name-only -z`, no renames, no external diff, no
      # textconv), then asks the host to mark the open buffers of those
      # files changed on disk, which the message names; a path that is
      # absolute or leaves the repository is not read as one of its files.
      # These reads are tasks of their own, apart from the panel's. Before the status, an add,
      # a commit, and a pull, the plugin reads the filter drivers the configuration
      # names (FilterCheck) and refuses with a message while the
      # repository's own file, a file it includes, or config.worktree sets
      # one, since git runs a filter driver on those commands; no git runs
      # beyond the check then. A status that fails, as one naming a file in bytes that are not
      # UTF-8 does, which the host cannot give whole, shows its message as
      # the panel's one row in place of the list. git's output is untrusted text.
      # :GitDiff and <leader>gd open the current file's diff against HEAD in
      # a scratch buffer in the panel's slot, its lines colored by this
      # plugin's tokenizer (DiffTokens), and :GitBlame and <leader>gb show
      # the blame of the cursor's line in a float; FileView runs both, as
      # tasks apart from the panel's, and refuses what git cannot show.
      class Plugin < Carat::PluginApi::Plugin
        NAME = "git"
        TITLE = "git"
        ROOT_STAGE = 1
        STATUS_STAGE = 2
        CHANGE_STAGE = 3
        HEAD_STAGE = 4
        FILTER_STAGE = 5
        AFTER_STATUS = 1
        AFTER_ADD = 2
        AFTER_COMMIT = 3
        PULL_ROOT = 1
        AFTER_HEAD = 2
        DIFF_FILES = 3
        PULL_FILTER = 4
        PULL_BEFORE = 5
        TRANSPORT_WORDS = { "GitPush" => "push", "GitPull" => "pull" }
        COMMIT_ID = "commit"
        NO_CHANGES = "No changes"
        STAGED_HEADING = "Staged"
        CHANGES_HEADING = "Changes"
        CUT = "(list cut at the read cap)"

        # @rbs @host: Carat::PluginApi::Host?
        # @rbs @task: Integer
        # @rbs @stage: Integer
        # @rbs @root: String
        # @rbs @entries: Array[StatusEntry]
        # @rbs @change: String
        # @rbs @unstaged: Array[String]
        # @rbs @job: Integer
        # @rbs @after: Integer
        # @rbs @words: Array[String]
        # @rbs @label: String
        # @rbs @message: String
        # @rbs @listed: bool
        # @rbs @transport: Integer
        # @rbs @sending: String
        # @rbs @pulling: Integer
        # @rbs @pull_stage: Integer
        # @rbs @pull_root: String
        # @rbs @pull_head: String
        # @rbs @pull_word: String
        # @rbs @view: FileView
        # @rbs @groups: Array[Integer]
        # @rbs @letter_groups: Hash[String, Integer]
        # @rbs @marks: Hash[String, Integer]
        # @rbs @cuts: Hash[String, Integer]
        # @rbs @rows: Array[Integer]
        # @rbs @failure: String

        #: () -> void
        def initialize
          @host = nil
          @task = 0
          @stage = 0
          @root = ""
          @entries = []
          @change = ""
          @unstaged = []
          @job = 0
          @after = 0
          @words = []
          @label = ""
          @message = ""
          @listed = false
          @transport = 0
          @sending = ""
          @pulling = 0
          @pull_stage = 0
          @pull_root = ""
          @pull_head = ""
          @pull_word = "pull"
          @view = FileView.new
          @groups = [-1, -1, -1, -1]
          @letter_groups = {}
          @marks = {}
          @cuts = {}
          @rows = [0]
          @rows.clear
          @failure = ""
        end

        # Returns the manifest: default bindings and options are
        # configuration lines here, so the user's configuration wins.
        #: () -> Carat::PluginApi::Manifest
        def manifest
          Carat::PluginApi::Manifest.new(
            name: NAME,
            version: "0.1.0",
            api_version: Carat::PluginApi::VERSION,
            actions: {
              "plugin.git.panel" => "Open the git panel listing the changed files of the working tree",
              "plugin.git.refresh" => "List the changed files again",
              "plugin.git.open" => "Open the file under the cursor in the editing window",
              "plugin.git.stage" => "Stage the file under the cursor",
              "plugin.git.unstage" => "Unstage the file under the cursor",
              "plugin.git.commit" => "Commit the staged changes with a message read in a prompt",
              "plugin.git.push" => "Push the current branch to its upstream as a job",
              "plugin.git.pull" => "Pull the current branch from its upstream as a job, fast-forward only",
              "plugin.git.cancel" => "Cancel the push or pull that is running",
              "plugin.git.diff" => "Open the diff of the current file against HEAD in a scratch buffer beside it",
              "plugin.git.blame" => "Show the blame of the cursor's line in a float",
              "plugin.git.diff_close" => "Close the diff",
              "plugin.git.close" => "Close the git panel"
            },
            commands: { "Git" => "", "GitPush" => "", "GitPull" => "", "GitCancel" => "", "GitDiff" => "", "GitBlame" => "" },
            bindings: ["keymap.normal <leader>gs plugin.git.panel", "keymap.normal <leader>gp plugin.git.push", "keymap.normal <leader>gl plugin.git.pull", "keymap.normal <leader>gx plugin.git.cancel", "keymap.normal <leader>gd plugin.git.diff", "keymap.normal <leader>gb plugin.git.blame"],
            events: [],
            options: ["plugin.git.width 0", "plugin.git.side right", "plugin.git.diff_width 60"],
            option_types: { "width" => "integer", "side" => "string", "diff_width" => "integer" },
            filetypes: ["git"]
          )
        end

        #: (Carat::PluginApi::Host) -> void
        def activate(host)
          @host = host
          @groups = [group(host, "Comment"), group(host, "Folded"), group(host, "Added"), group(host, "Removed")]
          @letter_groups = letter_groups(host)
        end

        #: () -> void
        def deactivate
          @host = nil
          @task = 0
          @job = 0
          @transport = 0
          @pulling = 0
          @pull_stage = 0
          @view.reset
        end

        #: (String, Carat::PluginApi::Context) -> void
        def on_action(name, context)
          host = @host
          return if host.nil?
          case name
          when "plugin.git.panel", "plugin.git.refresh" then start(host)
          when "plugin.git.close" then close(host)
          when "plugin.git.open" then open_row(host, context.row)
          when "plugin.git.stage" then stage_row(host, context.row)
          when "plugin.git.unstage" then unstage_row(host, context.row)
          when "plugin.git.commit" then ask_message(host)
          when "plugin.git.push" then rooted_transport(host, "push")
          when "plugin.git.pull" then rooted_transport(host, "pull")
          when "plugin.git.cancel" then cancel_transport(host)
          when "plugin.git.diff" then @view.start(host, "diff")
          when "plugin.git.blame" then @view.start(host, "blame")
          when "plugin.git.diff_close" then @view.close(host)
          end
          nil
        end

        # The commit message the prompt read: the host runs the commit as a
        # job, builds its argv, and shows its lines and status; a cancelled
        # prompt runs nothing, and an empty message is the host's to refuse
        # with its reason.
        #: (Carat::PluginApi::Input) -> void
        def on_input(input)
          host = @host
          return if host.nil? || input.id != COMMIT_ID || input.cancelled
          if @root.empty?
            host.message("git: Open the git panel first", true)
            return
          end
          @message = input.text
          guard(host, AFTER_COMMIT)
          nil
        end

        #: (Carat::PluginApi::Command) -> void
        def on_command(command)
          host = @host
          return if host.nil?
          if command.name == "GitCancel"
            cancel_transport(host)
          elsif command.name == "GitDiff"
            @view.start(host, "diff")
          elsif command.name == "GitBlame"
            @view.start(host, "blame")
          elsif TRANSPORT_WORDS.key?(command.name)
            rooted_transport(host, TRANSPORT_WORDS[command.name].to_s)
          else
            start(host)
          end
          nil
        end

        # The panel window's own keys, as keymap lines; the rest fall
        # through to the normal keymap. Public so the docs test reads the
        # keys it must find a row for.
        #: () -> Array[String]
        def panel_keymap
          ["keymap.normal <CR> plugin.git.open", "keymap.normal s plugin.git.stage", "keymap.normal u plugin.git.unstage", "keymap.normal c plugin.git.commit", "keymap.normal R plugin.git.refresh", "keymap.normal q plugin.git.close"]
        end

        # A program task ended: the root takes the panel to the status, the
        # status to the list.
        #: (Carat::PluginApi::TaskResult) -> void
        def on_task(result)
          host = @host
          return if host.nil?
          if @view.owns?(result)
            @view.on_task(host, result)
            return
          end
          if @pulling > 0 && result.id == @pulling
            pulled(host, result)
            return
          end
          if result.id == @job || (@transport > 0 && result.id == @transport)
            @job = 0 if result.id == @job
            if result.id == @transport
              @transport = 0
              read_head(host) if @sending == "pull" && result.ok
            end
            start(host) if @listed
            return
          end
          return unless result.id == @task
          @task = 0
          unless result.ok
            host.message("git: #{result.message}", true)
            show_failure(host, result.message) if @stage == STATUS_STAGE || (@stage == FILTER_STAGE && @after == AFTER_STATUS)
            return
          end
          if @stage == FILTER_STAGE
            checked(host, result.text)
          elsif @stage == ROOT_STAGE
            found_root(host, result.text)
          elsif @stage == HEAD_STAGE
            unstage(host, result.text)
          elsif @stage == CHANGE_STAGE
            host.message(@change, false)
            start(host)
          else
            show(host, StatusReader.read(result.text))
          end
          nil
        end

        # Colors a line of the diff buffer, and the letter of a panel row:
        # the first line decides which buffer it is, and the state carries
        # the decision to the lines after it. A panel row has one token,
        # over its letter's cell, the second to last, in the group the
        # letter is drawn in, one more over the cut mark of a path cut from
        # the left, dim, and a group's heading, the No changes sentence, the
        # read-cap note, and a failed status's sentence one dim token over
        # the whole line, empty states with no cursor-row fill; any other
        # line of the panel stays plain.
        # @rbs filetype: String
        # @rbs text: String
        # @rbs state: Integer
        # @rbs tokens: Array[Integer]
        def tokenize(filetype, text, state, tokens)
          state = DiffTokens.tokenize(text, state, tokens, @groups)
          if state == DiffTokens::PLAIN
            if text == STAGED_HEADING || text == CHANGES_HEADING || text == NO_CHANGES || text == CUT || (text == @failure && !text.empty?)
              DiffTokens.put(text, @groups[0].to_i, tokens)
            else
              DiffTokens.put(text[0, 1].to_s, @groups[0].to_i, tokens) unless @cuts[text].nil?
              mark = @marks[text]
              unless mark.nil?
                tokens << (text.length - 2)
                tokens << 1
                tokens << mark
              end
            end
          end
          state
        end

        private

        # The id of each group a letter is drawn in, resolved once: the
        # file-icon groups the themes color cyan (M), green (A), red (D),
        # and dim (any other letter, ? included), as the explorer's marks.
        #: (Carat::PluginApi::Host) -> Hash[String, Integer]
        def letter_groups(host)
          ids = {}
          names = ["DevIconSymlink", "DevIconSh", "DevIconRb", "DevIconDefault"]
          i = 0
          while i < names.length
            found = host.syntax_group(names[i])
            ids[names[i]] = found.number.to_i if found.ok
            i += 1
          end
          ids
        end

        # The id of the highlight group, -1 when the host has none by it.
        #: (Carat::PluginApi::Host, String) -> Integer
        def group(host, name)
          found = host.syntax_group(name)
          found.ok ? found.number : -1
        end

        # Asks git for the repository root, as a task, cancelling the one
        # in flight.
        #: (Carat::PluginApi::Host) -> void
        def start(host)
          cancel(host)
          @stage = ROOT_STAGE
          ask(host, Argv.read("", ["rev-parse", "--show-toplevel"]), "git root")
          nil
        end

        # Opens the prompt that reads the commit message.
        #: (Carat::PluginApi::Host) -> void
        def ask_message(host)
          response = host.prompt(COMMIT_ID, "Commit message: ", "")
          host.message("git: #{response.message}", true) unless response.ok
          nil
        end

        # Starts a push or a pull: refused at once while a push or a pull
        # runs, before any state is reset, since the running pull's HEAD and
        # root are what marks its buffers when it ends (the host would refuse
        # the job too, but only after they were cleared); else asks for the
        # root alone, as a task apart from the panel's; the check follows its
        # answer, then, for a pull, HEAD, and then the host's job.
        #: (Carat::PluginApi::Host, String) -> void
        def rooted_transport(host, word)
          if transporting?
            host.message("git: A push or pull is already running", true)
            return
          end
          cancel_pull(host)
          @pull_word = word
          @pull_root = ""
          @pull_head = ""
          ask_pull(host, ["rev-parse", "--show-toplevel"], "", PULL_ROOT)
          nil
        end

        # Whether a push or a pull is under way: its job runs, or the reads
        # after a pull that ended are still asked.
        #: () -> bool
        def transporting?
          @transport > 0 || (@pulling > 0 && (@pull_stage == AFTER_HEAD || @pull_stage == DIFF_FILES))
        end

        # Submits a read-only git command of the pull's comparison as a task
        # of its own. Where the refusal of the host ended the pull before it
        # began, it is shown as an error.
        #: (Carat::PluginApi::Host, Array[String], String, Integer) -> void
        def ask_pull(host, words, root, stage)
          argv = Argv.read(root, words)
          response = host.submit_task("program", argv, "git pull")
          if response.ok
            @pulling = response.number
            @pull_stage = stage
          else
            @pulling = 0
            host.message("git: #{response.message}", true)
          end
          nil
        end

        # Cancels the comparison task in flight.
        #: (Carat::PluginApi::Host) -> void
        def cancel_pull(host)
          host.cancel_task(@pulling) if @pulling > 0
          @pulling = 0
          @pull_stage = 0
        end

        # A task of the pull's comparison answered: the root, which asks for
        # the filter check, the check, which asks for HEAD, HEAD before,
        # which starts the pull, HEAD after, or the files that differ.
        #: (Carat::PluginApi::Host, Carat::PluginApi::TaskResult) -> void
        def pulled(host, result)
          stage = @pull_stage
          @pulling = 0
          @pull_stage = 0
          text = result.ok ? result.text : ""
          if stage == PULL_ROOT
            pull_rooted(host, text)
          elsif stage == PULL_FILTER
            pull_checked(host, result)
          elsif stage == PULL_BEFORE
            head = first_line(text)
            @pull_head = head if object_name?(head)
            send_transport(host, "pull")
          elsif stage == AFTER_HEAD
            head = first_line(text)
            return if !object_name?(head) || head == @pull_head
            ask_pull(host, ["diff", "--name-only", "-z", "--no-renames", "--no-ext-diff", "--no-textconv", @pull_head, head, "--"], @pull_root, DIFF_FILES)
          elsif stage == DIFF_FILES
            mark_files(host, text)
          end
          nil
        end

        # The root of the pull answered: the pull goes on only with exactly
        # one absolute line, the root the filter check and every later read
        # run from, so the host checks it against the trusted roots; any
        # other answer ends the pull here, whatever git found.
        #: (Carat::PluginApi::Host, String) -> void
        def pull_rooted(host, text)
          lines = text.lines
          root = lines.length == 1 ? first_line(lines[0].to_s) : ""
          if root.start_with?("/")
            @pull_root = PluginApi::Paths.normalize(root)
            ask_pull(host, FilterCheck::WORDS, @pull_root, PULL_FILTER)
          else
            host.message("git: the repository root could not be read, nothing was #{@pull_word == "push" ? "pushed" : "pulled"}", true)
          end
          nil
        end

        # The filter check of the pull answered: the pull goes on only when
        # the check ran and the repository's own configuration names no
        # filter driver, which a fast-forward would run on the files it
        # writes; HEAD is read next, and the pull runs even with none. A push
        # runs no filter: the check is the host's trusted-root check of the
        # root, so the push goes on whatever the check finds, once it ran.
        #: (Carat::PluginApi::Host, Carat::PluginApi::TaskResult) -> void
        def pull_checked(host, result)
          unless result.ok
            host.message("git: #{result.message}", true)
            return
          end
          if @pull_word == "push"
            send_transport(host, "push")
            return
          end
          key = FilterCheck.repository_key(result.text)
          if key.empty?
            ask_pull(host, ["rev-parse", "--verify", "--quiet", "HEAD"], @pull_root, PULL_BEFORE)
          else
            host.message("git: refused, the repository's own configuration sets the filter driver #{SafeText.of(key)}", true)
          end
          nil
        end

        # The pull ended well: reads HEAD again when HEAD was read before.
        #: (Carat::PluginApi::Host) -> void
        def read_head(host)
          return if @pull_head.empty?
          ask_pull(host, ["rev-parse", "HEAD"], @pull_root, AFTER_HEAD)
          nil
        end

        # Asks the host to mark the open buffers of the files the pull
        # changed, the paths git gave joined to the root, and says how many.
        #: (Carat::PluginApi::Host, String) -> void
        def mark_files(host, text)
          paths = [""]
          paths.clear
          text.split("\0").each do |name|
            paths << PluginApi::Paths.join(@pull_root, name) unless name.empty? || leaves?(name)
          end
          return if paths.empty?
          response = host.mark_changed(paths)
          return unless response.ok && response.number > 0
          if response.number == 1
            host.message("git: 1 open buffer changed on disk, :e! reloads it", false)
          else
            host.message("git: #{response.number} open buffers changed on disk, :e! reloads them", false)
          end
          nil
        end

        # Whether the text is a full object name: 40 or 64 hex digits.
        #: (String) -> bool
        def object_name?(text)
          return false unless text.length == 40 || text.length == 64
          text.each_char do |char|
            return false unless (char >= "0" && char <= "9") || (char >= "a" && char <= "f")
          end
          true
        end

        # Asks the host to push or pull the current branch, a job it runs
        # and shows; its refusal (not a trusted root, one running already)
        # is shown as an error.
        #: (Carat::PluginApi::Host, String) -> void
        def send_transport(host, word)
          response = host.transport(word)
          if response.ok
            @transport = response.number
            @sending = word
          else
            host.message("git: #{response.message}", true)
          end
          nil
        end

        # Cancels the push or the pull that runs, through cancel_task, which
        # ends its child, or the reads that come before the job; says so, or
        # says that none runs.
        #: (Carat::PluginApi::Host) -> void
        def cancel_transport(host)
          if @transport == 0 && @pulling > 0 && @pull_stage != AFTER_HEAD && @pull_stage != DIFF_FILES
            cancel_pull(host)
            host.message("git: Cancelled the #{@pull_word}", false)
            return
          end
          if @transport == 0
            host.message("git: No push or pull is running", true)
            return
          end
          response = host.cancel_task(@transport)
          @transport = 0
          if response.ok
            host.message("git: Cancelled the #{@sending}", false)
          else
            host.message("git: #{response.message}", true)
          end
          nil
        end

        # Closes the panel and any ask in flight for it.
        #: (Carat::PluginApi::Host) -> void
        def close(host)
          @listed = false
          cancel(host)
          host.close_scratch(TITLE)
        end

        # Cancels the task in flight, whose answer is then never delivered.
        #: (Carat::PluginApi::Host) -> void
        def cancel(host)
          host.cancel_task(@task) if @task > 0
          @task = 0
        end

        # Submits the program of the words as a task; words Argv does not
        # call safe (none, built by Argv) and a refusal of the host (outside
        # a trusted root, too many tasks) are shown as an error.
        #: (Carat::PluginApi::Host, Array[String], String) -> void
        def ask(host, words, label)
          unless Argv.safe?(words)
            host.message("git: refused a command without the safety words", true)
            return
          end
          response = host.submit_task("program", words, label)
          if response.ok
            @task = response.number
          else
            host.message("git: #{response.message}", true)
          end
          nil
        end

        # The root git answered: exactly one line, an absolute path holding
        # no control character (a second line names another directory than
        # the first), then the status from it. The root may lie above the
        # working directory; the host refuses the status unless the root is
        # under a root of language.trusted_roots.
        #: (Carat::PluginApi::Host, String) -> void
        def found_root(host, text)
          root = text.lines.length == 1 ? first_line(text) : ""
          if root.empty? || !root.start_with?("/")
            host.message("git: Not a git repository", true)
            return
          end
          root = PluginApi::Paths.normalize(root)
          @root = root
          guard(host, AFTER_STATUS)
          nil
        end

        # Asks the repository's configuration for filter drivers before a
        # command that can run one (status, add, commit): git runs a
        # filter driver the repository's own configuration names, so the
        # command goes on, as the after names it, only when it names none.
        #: (Carat::PluginApi::Host, Integer) -> void
        def guard(host, after)
          cancel(host)
          @stage = FILTER_STAGE
          @after = after
          ask(host, Argv.read(@root, FilterCheck::WORDS), "git filters")
          nil
        end

        # The check answered: refuses with the key when the repository sets
        # a filter driver, else runs the command that waited for it.
        #: (Carat::PluginApi::Host, String) -> void
        def checked(host, text)
          key = FilterCheck.repository_key(text)
          unless key.empty?
            refuse(host, key)
            return
          end
          if @after == AFTER_STATUS
            @stage = STATUS_STAGE
            ask(host, Argv.read(@root, ["status", "--porcelain", "-z", "--untracked-files=all"]), "git status")
          elsif @after == AFTER_ADD
            change(host, @words, @change, @label)
          elsif @after == AFTER_COMMIT
            commit(host)
          end
          nil
        end

        # Says that the repository's own configuration sets a filter driver
        # and nothing was run; a status in place of the list shows it as the
        # panel's one row.
        #: (Carat::PluginApi::Host, String) -> void
        def refuse(host, key)
          text = "git: refused, the repository's own configuration sets the filter driver #{SafeText.of(key)}"
          host.message(text, true)
          show_failure(host, text) if @after == AFTER_STATUS
          nil
        end

        # Asks the host to commit with the message the prompt read.
        #: (Carat::PluginApi::Host) -> void
        def commit(host)
          response = host.commit(@message)
          if response.ok
            @job = response.number
          else
            host.message("git: #{response.message}", true)
          end
          nil
        end

        # Opens the file of the panel's row in the editing window, or as a
        # tab when no window shows a file, by its path relative to the
        # working directory, as the explorer opens one. A path git gave that
        # is absolute or leaves the repository, a file the work tree no
        # longer holds, and a row that is no entry open nothing and say so.
        #: (Carat::PluginApi::Host, Integer) -> void
        def open_row(host, row)
          index = entry_index(row)
          return if index < 0
          path = @entries[index].path
          shown = SafeText.of(path)
          if leaves?(path)
            host.message("git: #{shown} is outside the repository", true)
            return
          end
          full = PluginApi::Paths.join(@root, path)
          unless host.stat(full).ok
            host.message("git: No such file: #{shown}", true)
            return
          end
          relative = PluginApi::Paths.relative(PluginApi::Paths.normalize(host.working_directory.text), full)
          target = host.editing_window.window
          response = target == 0 ? host.open_as_tab(relative) : host.open_file(target, relative)
          host.message(response.message, !response.ok) unless response.message.empty?
          nil
        end

        # Stages the file of the panel's row: `git --literal-pathspecs add --
        # PATH` from the root, then the list again.
        #: (Carat::PluginApi::Host, Integer) -> void
        def stage_row(host, row)
          path = row_path(host, row)
          return if path.empty?
          return if @root.empty?
          @words = ["add", "--", path]
          @change = "Staged #{SafeText.of(path)}"
          @label = "git add"
          guard(host, AFTER_ADD)
          nil
        end

        # Unstages the file of the panel's row: first asks whether HEAD
        # resolves, then unstage takes the way that fits. A renamed file is
        # unstaged through both its paths.
        #: (Carat::PluginApi::Host, Integer) -> void
        def unstage_row(host, row)
          path = row_path(host, row)
          return if path.empty? || @root.empty?
          original = @entries[entry_index(row)].original
          @unstaged = [path]
          @unstaged << original if !original.empty? && !leaves?(original)
          cancel(host)
          @stage = HEAD_STAGE
          ask(host, Argv.read(@root, ["rev-parse", "--verify", "--quiet", "HEAD"]), "git HEAD")
          nil
        end

        # HEAD answered: with a commit, `git --literal-pathspecs restore
        # --staged -- PATHS`; with none, where there is nothing to restore
        # from, `rm --cached --force -- PATH` takes the file out of the
        # index.
        #: (Carat::PluginApi::Host, String) -> void
        def unstage(host, text)
          shown = SafeText.of(@unstaged[0].to_s)
          if first_line(text).empty?
            change(host, ["rm", "--cached", "--force", "--", @unstaged[0].to_s], "Unstaged #{shown}", "git rm")
          else
            change(host, ["restore", "--staged", "--"] + @unstaged, "Unstaged #{shown}", "git restore")
          end
          nil
        end

        # The path of the panel's row, "" when the row is no entry or its
        # path leaves the repository, which is said.
        #: (Carat::PluginApi::Host, Integer) -> String
        def row_path(host, row)
          index = entry_index(row)
          return "" if index < 0
          path = @entries[index].path
          if leaves?(path)
            host.message("git: #{SafeText.of(path)} is outside the repository", true)
            return ""
          end
          path
        end

        # Whether a path git gave is absolute or climbs out of the repository.
        #: (String) -> bool
        def leaves?(path)
          path.start_with?("/") || path.split("/").include?("..")
        end

        # Runs a git command that changes the index from the root, as a
        # task, with the paths read literally; its answer ends with the
        # note shown and the list read again.
        #: (Carat::PluginApi::Host, Array[String], String, String) -> void
        def change(host, words, note, label)
          return if @root.empty?
          cancel(host)
          @stage = CHANGE_STAGE
          @change = note
          ask(host, Argv.change(@root, words), label)
          nil
        end

        # The first line of the text without its newline, "" when it holds
        # a control character.
        #: (String) -> String
        def first_line(text)
          line = text.lines.empty? ? "" : text.lines[0]
          line = line.byteslice(0, line.bytesize - 1).to_s if line.end_with?("\n")
          line.each_char do |char|
            return "" if char.ord < 32 || char.ord == 127
          end
          line
        end

        # Lists the entries in the panel, which opens or refreshes and takes
        # the focus.
        #: (Carat::PluginApi::Host, StatusList) -> void
        def show(host, list)
          @entries = list.entries
          @listed = true
          width = panel_width(host)
          lines = [""]
          lines.clear
          rows = [0]
          rows.clear
          marks = {"" => 0}
          marks.clear
          cuts = {"" => 0}
          cuts.clear
          add_group(lines, rows, marks, cuts, width, STAGED_HEADING, true)
          add_group(lines, rows, marks, cuts, width, CHANGES_HEADING, false)
          if lines.empty? && !list.truncated
            lines << NO_CHANGES
            rows << -1
          end
          if list.truncated
            lines << CUT
            rows << -1
          end
          @marks = marks
          @cuts = cuts
          @failure = ""
          @rows = rows
          fresh = host.scratch_window(TITLE).window == 0
          opened = host.open_scratch(TITLE, panel_side(host), width, lines, panel_keymap)
          host.message(opened.message.to_s, true) unless opened.ok || opened.message.empty?
          host.move_cursor(first_entry, 0) if fresh && opened.ok && first_entry > 0
        end

        # The panel's rows of one group: its heading, then a row for each
        # entry of the group, staged or not, in git's order; none, heading
        # included, for an empty group. rows takes the entry's index for
        # each row, -1 for a heading, and marks the row's text for the
        # tokenizer, and cuts the row of a path cut from the left.
        #: (Array[String], Array[Integer], Hash[String, Integer], Hash[String, Integer], Integer, String, bool) -> void
        def add_group(lines, rows, marks, cuts, width, heading, staged)
          headed = false
          i = 0
          while i < @entries.length
            entry = @entries[i]
            if member?(entry, staged)
              unless headed
                lines << heading
                rows << -1
                headed = true
              end
              line = row(entry, width, staged)
              lines << line
              rows << i
              mark = @letter_groups[letter_group(letter(entry, staged))]
              marks[line] = mark unless mark.nil?
              cuts[line] = 1 if entry.shown.length > width - 3
            end
            i += 1
          end
        end

        # A status that failed, as git answered bytes that are not UTF-8 for
        # a file name the host cannot give whole: the panel shows the
        # message as its one row in place of the list, safe text cut to the
        # window, and no row of an earlier list is left to act on.
        #: (Carat::PluginApi::Host, String) -> void
        def show_failure(host, message)
          @entries = []
          @rows = [0]
          @rows.clear
          @listed = true
          width = panel_width(host)
          row = SafeText.of(message)
          row = row[0, width].to_s if row.length > width
          @failure = row
          host.open_scratch(TITLE, panel_side(host), width, [row], panel_keymap)
          nil
        end

        # One row: the path as safe text, cut from the left to leave a space
        # before the letter (the cut mark, then the path's last characters,
        # the spaces they start with dropped), then the entry's one letter
        # in its group in the second to last cell, the last one free.
        #: (StatusEntry, Integer, bool) -> String
        def row(entry, width, staged)
          name = entry.shown
          if name.length > width - 3
            tail = name[name.length - width + 4, width - 4].to_s
            tail = tail[1, tail.length - 1].to_s while tail.start_with?(" ")
            name = "…" + tail
          end
          "#{name}#{" " * (width - name.length - 2)}#{letter(entry, staged)} "
        end

        # Whether an entry is a row of the Staged group, else of Changes: a
        # conflicted entry is a change, however git letters it, and an
        # entry staged and changed again is a row of both.
        #: (StatusEntry, bool) -> bool
        def member?(entry, staged)
          return !conflict?(entry) && !entry.staged.empty? if staged
          conflict?(entry) || !entry.unstaged.empty?
        end

        # Whether git reports the entry as unmerged: U in either column, or
        # both added or both deleted.
        #: (StatusEntry) -> bool
        def conflict?(entry)
          return true if entry.staged == "U" || entry.unstaged == "U"
          entry.staged == entry.unstaged && (entry.staged == "A" || entry.staged == "D")
        end

        # The letter an entry shows in its group: the staged one in Staged,
        # the unstaged one in Changes.
        #: (StatusEntry, bool) -> String
        def letter(entry, staged)
          shown = staged ? entry.staged : entry.unstaged
          shown.empty? ? " " : shown
        end

        # The panel row of the first entry, -1 for none.
        #: () -> Integer
        def first_entry
          i = 0
          while i < @rows.length
            return i if @rows[i] >= 0
            i += 1
          end
          -1
        end

        # The index in the entries of the entry a panel row shows, -1 for a
        # heading, a note, or a row past the list.
        #: (Integer) -> Integer
        def entry_index(row)
          return -1 if row < 0 || row >= @rows.length
          @rows[row]
        end

        # The name of the group a letter is drawn in.
        #: (String) -> String
        def letter_group(letter)
          return "DevIconSymlink" if letter == "M"
          return "DevIconSh" if letter == "A"
          return "DevIconRb" if letter == "D"
          "DevIconDefault"
        end

        #: (Carat::PluginApi::Host) -> Integer
        def panel_width(host)
          value = host.option("width").text.to_i
          return value if value >= 12
          ruled = host.side_width(panel_side(host))
          ruled.ok ? ruled.number : 40
        end

        #: (Carat::PluginApi::Host) -> String
        def panel_side(host)
          side = host.option("side").text
          side == "left" || side == "bottom" ? side : "right"
        end
      end
    end
  end
end
