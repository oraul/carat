require_relative "../../plugin_api"
require_relative "tree"
require_relative "git_filters"
require_relative "git_state"
require_relative "git_words"

module Carat
  module Plugins
    module Explorer
      # The file tree: a scratch buffer in a fixed-width side window rooted
      # at the working directory, with icons from the host's table, the
      # current file marked and revealed, and the keys of common Neovim
      # tree plugins in the window's own keymap. Every change to the file
      # system goes through the host's validated requests, and names and
      # confirmations are asked for with the host's prompt. A changed file
      # shows the letter of its git state (M A ? D) and a folder holding a
      # change a dot in the last cell of its row, drawn in the file-icon
      # groups the themes color cyan, green, dim, and red; the state is read
      # when the tree opens, refreshes, or changes its root, by three
      # git programs run as tasks of the async port, never a blocking
      # request: the repository root, the filter drivers of its
      # configuration, and the status, each with the safety words, -C, and
      # --no-optional-locks built by GitWords. Outside a trusted root, a
      # repository, or a repository whose own configuration sets a filter
      # driver, or when git fails, no mark is shown and nothing is said; no
      # text of git's is ever drawn.
      class Plugin < Carat::PluginApi::Plugin
        NAME = "explorer"
        TITLE = "explorer"
        EMPTY_TREE = " Empty folder  a add"
        DIM_GROUP = "Comment"
        ROOT_STAGE = 1
        FILTER_STAGE = 2
        STATUS_STAGE = 3
        HELP = "<CR>/o toggle  l open  h close  s/v split/vsplit  t buffer tab or tab page (option.gt)  a add  r rename  d delete  R refresh  H hidden  - up  C root  q quit"

        # @rbs @host: Carat::PluginApi::Host?
        # @rbs @tree: Tree?
        # @rbs @cwd: String
        # @rbs @followed: String
        # @rbs @pending: String
        # @rbs @icon_groups: Hash[String, Integer]
        # @rbs @line_groups: Hash[String, Integer]
        # @rbs @dim: Integer
        # @rbs @mark_groups: Hash[String, Integer]
        # @rbs @line_marks: Hash[String, Integer]
        # @rbs @line_cuts: Hash[String, Integer]
        # @rbs @git: GitState
        # @rbs @git_task: Integer
        # @rbs @git_stage: Integer
        # @rbs @git_root: String

        #: () -> void
        def initialize
          @host = nil
          @tree = nil
          @cwd = ""
          @followed = ""
          @pending = ""
          @icon_groups = {}
          @line_groups = {}
          @dim = 0
          @mark_groups = {}
          @line_marks = {}
          @line_cuts = {}
          @git = GitState.new
          @git_task = 0
          @git_stage = 0
          @git_root = ""
        end

        # Returns the manifest.
        #: () -> Carat::PluginApi::Manifest
        def manifest
          Carat::PluginApi::Manifest.new(
            name: NAME,
            version: "0.1.0",
            api_version: Carat::PluginApi::VERSION,
            actions: {
              "plugin.explorer.toggle" => "Toggle the file tree",
              "plugin.explorer.focus" => "Open the file tree or focus it",
              "plugin.explorer.open" => "Open the file under the cursor in the editing window, or expand the directory",
              "plugin.explorer.collapse" => "Collapse the directory under the cursor, or go to its parent",
              "plugin.explorer.toggle_dir" => "Expand or collapse the directory under the cursor, or open the file",
              "plugin.explorer.open_split" => "Open the file under the cursor in a horizontal split",
              "plugin.explorer.open_vsplit" => "Open the file under the cursor in a vertical split",
              "plugin.explorer.open_tab" => "Open the file under the cursor as a tab: a buffer tab under option.gt buffers, a tab page under option.gt tabpages",
              "plugin.explorer.create" => "Create a file, or a directory with a trailing /, next to the entry",
              "plugin.explorer.rename" => "Rename the entry under the cursor",
              "plugin.explorer.delete" => "Delete the file or empty directory under the cursor after confirmation",
              "plugin.explorer.refresh" => "List the tree again from disk",
              "plugin.explorer.toggle_hidden" => "Show or hide entries whose name starts with a dot",
              "plugin.explorer.root_up" => "Make the parent of the root the root",
              "plugin.explorer.set_root" => "Make the directory under the cursor the root",
              "plugin.explorer.close" => "Close the file tree",
              "plugin.explorer.help" => "Show the tree's keys in the message row"
            },
            commands: { "Explorer" => "", "ExplorerFind" => "" },
            bindings: ["keymap.normal <leader>e plugin.explorer.toggle"],
            events: ["buffer_open", "window_focus", "cursor_move"],
            options: ["plugin.explorer.width 0", "plugin.explorer.side left", "plugin.explorer.show_hidden false", "plugin.explorer.ignore .git build tmp"],
            option_types: { "width" => "integer", "side" => "string", "show_hidden" => "bool", "ignore" => "list" },
            filetypes: ["explorer"]
          )
        end

        # Activated on the first toggle, focus, or ex command, not at
        # startup: the file of the current window, which the events would
        # have carried, is read here so the tree marks it at once.
        #: (Carat::PluginApi::Host) -> void
        def activate(host)
          @host = host
          @icon_groups = icon_groups(host)
          dim = host.syntax_group(DIM_GROUP)
          @dim = dim.number if dim.ok
          @mark_groups = mark_groups(host)
          view = host.read_buffer(0)
          follow(host, view.path) if view.ok
        end

        #: () -> void
        def deactivate
          @host = nil
          @git_task = 0
        end

        # A git task ended: the root takes the explorer to the filter
        # check, the check to the status, the status to the marks. Any
        # failure clears the marks and says nothing.
        #: (Carat::PluginApi::TaskResult) -> void
        def on_task(result)
          host = @host
          return if host.nil? || result.id != @git_task
          @git_task = 0
          unless result.ok
            no_git_state(host)
            return
          end
          if @git_stage == ROOT_STAGE
            found_root(host, result.text)
          elsif @git_stage == FILTER_STAGE
            checked(host, result.text)
          else
            @git.load(@git_root, result.text)
            redraw(host)
          end
          nil
        end

        # Follows the file of the current window: buffer_open, window_focus,
        # and cursor_move all carry its path, "" for a plugin window or an
        # unnamed buffer, which change nothing.
        #: (Carat::PluginApi::Event) -> void
        def on_event(event)
          host = @host
          return if host.nil?
          follow(host, event.path)
        end

        #: (String, Carat::PluginApi::Context) -> void
        def on_action(name, context)
          host = @host
          return if host.nil?
          case name
          when "plugin.explorer.toggle" then toggle(host, context.window)
          when "plugin.explorer.focus" then focus(host)
          else
            return unless in_tree?(host, context.window)
            tree_action(host, name, context.row)
          end
          nil
        end

        #: (Carat::PluginApi::Command) -> void
        def on_command(command)
          host = @host
          return if host.nil?
          if command.name == "ExplorerFind"
            show_tree(host)
          else
            toggle(host, current_window(host))
          end
          nil
        end

        #: (Carat::PluginApi::Input) -> void
        def on_input(input)
          host = @host
          return if host.nil?
          target = @pending
          @pending = ""
          return if target.empty?
          case input.id
          when "create" then finish_create(host, target, input)
          when "rename" then finish_rename(host, target, input)
          when "delete" then finish_delete(host, target, input)
          end
          nil
        end

        # Colors the sentence of an empty tree in the dim group, one token
        # over the whole line, and the icon of any other tree line: one
        # token over the icon's cell, in the file-icon group the line's
        # entry was drawn with. The marker takes one code point and the
        # indentation is spaces, so the icon's column is one past them. A
        # line a cut shortened has a token over its ellipsis in the dim
        # group, and one with a git mark a token over its last cell, in
        # the mark's group. Returns 0: a tree line carries no state.
        # @rbs filetype: String
        # @rbs text: String
        # @rbs state: Integer
        # @rbs tokens: Array[Integer]
        def tokenize(filetype, text, state, tokens)
          if text == EMPTY_TREE
            return 0 if @dim == 0
            tokens << 0
            tokens << text.length
            tokens << @dim
            return 0
          end
          group = @line_groups[text]
          return 0 if text.empty?
          mark = @line_marks[text]
          cut = @line_cuts[text]
          return 0 if group.nil? && mark.nil? && cut.nil?
          unless group.nil?
            icon_token(text, group, tokens)
          end
          unless cut.nil?
            tokens << cut
            tokens << 1
            tokens << @dim
          end
          unless mark.nil?
            tokens << (text.length - 1)
            tokens << 1
            tokens << mark
          end
          0
        end

        private

        # The token over the icon's cell of a line.
        #: (String, Integer, Array[Integer]) -> void
        def icon_token(text, group, tokens)
          lead = text.getbyte(0).to_i
          i = lead < 0x80 ? 1 : (lead < 0xe0 ? 2 : (lead < 0xf0 ? 3 : 4))
          column = 1
          while i < text.bytesize && text.getbyte(i) == 32
            i += 1
            column += 1
          end
          tokens << column
          tokens << 1
          tokens << group
        end

        # ---------------------------------------------------------- opening

        #: (Carat::PluginApi::Host, Integer) -> void
        def toggle(host, window)
          shown = host.scratch_window(TITLE).window
          if shown == 0
            show_tree(host)
          elsif shown == window
            report(host, host.close_scratch(TITLE))
          else
            host.focus_window(shown)
          end
          nil
        end

        #: (Carat::PluginApi::Host) -> void
        def focus(host)
          shown = host.scratch_window(TITLE).window
          if shown == 0
            show_tree(host)
          else
            host.focus_window(shown)
          end
          nil
        end

        # Opens the tree, or refreshes and focuses it, with the current file
        # revealed and the cursor on it.
        #: (Carat::PluginApi::Host) -> void
        def show_tree(host)
          tree = tree_of(host)
          tree.mark(@followed)
          tree.reveal(@followed) unless @followed.empty?
          tree.build(host)
          opened = host.open_scratch(TITLE, side(host), width(host), tree_lines(host, tree), keymap)
          unless opened.ok
            host.message(opened.message.to_s, true) unless opened.message.empty?
            return
          end
          mark_current(host, tree)
          row = tree.row_of(@followed)
          host.move_cursor(row, 0) if row >= 0
          ask_git(host, tree)
          nil
        end

        # The id of the current window, for an ex command, which carries no
        # context: focusing window 0 answers it and changes nothing.
        #: (Carat::PluginApi::Host) -> Integer
        def current_window(host)
          host.focus_window(0).window
        end

        #: (Carat::PluginApi::Host, Integer) -> bool
        def in_tree?(host, window)
          shown = host.scratch_window(TITLE).window
          shown > 0 && shown == window
        end

        # ---------------------------------------------------------- follow

        #: (Carat::PluginApi::Host, String) -> void
        def follow(host, path)
          return if path.empty?
          absolute = PluginApi::Paths.absolute(cwd(host), path)
          return if absolute == @followed
          @followed = absolute
          tree = @tree
          return if tree.nil?
          tree.mark(absolute)
          return if host.scratch_window(TITLE).window == 0
          tree.reveal(absolute)
          refresh(host, tree)
        end

        # ------------------------------------------------------ tree keys

        #: (Carat::PluginApi::Host, String, Integer) -> void
        def tree_action(host, name, row)
          tree = tree_of(host)
          case name
          when "plugin.explorer.open" then open_entry(host, tree, row, :edit)
          when "plugin.explorer.toggle_dir" then open_entry(host, tree, row, :toggle)
          when "plugin.explorer.open_split" then open_entry(host, tree, row, :split)
          when "plugin.explorer.open_vsplit" then open_entry(host, tree, row, :vsplit)
          when "plugin.explorer.open_tab" then open_entry(host, tree, row, :tab)
          when "plugin.explorer.collapse" then collapse(host, tree, row)
          when "plugin.explorer.create" then ask_create(host, tree, row)
          when "plugin.explorer.rename" then ask_rename(host, tree, row)
          when "plugin.explorer.delete" then ask_delete(host, tree, row)
          when "plugin.explorer.refresh"
            refresh(host, tree)
            ask_git(host, tree)
          when "plugin.explorer.toggle_hidden"
            tree.toggle_hidden
            refresh(host, tree)
          when "plugin.explorer.root_up" then root_up(host, tree)
          when "plugin.explorer.set_root" then root_at_cursor(host, tree, row)
          when "plugin.explorer.close" then report(host, host.close_scratch(TITLE))
          when "plugin.explorer.help" then host.message(HELP, false)
          end
          nil
        end

        # A directory expands (l) or toggles (<CR> and o); a file opens
        # in the editing window, a split, or as a tab (t), and with no
        # file window beside the tree, whatever the key, in a new one.
        #: (Carat::PluginApi::Host, Tree, Integer, Symbol) -> void
        def open_entry(host, tree, row, how)
          n = tree.at(row)
          return if n.nil?
          if n.directory
            if how == :toggle
              tree.toggle(n.path)
            elsif how == :edit
              tree.expand(n.path)
            else
              return
            end
            refresh(host, tree)
            return
          end
          open_path(host, n.path, how)
          nil
        end

        # The path goes to the host as it is, never inside an ex command
        # line, so a name with a space or a bar opens as named.
        #: (Carat::PluginApi::Host, String, Symbol) -> void
        def open_path(host, path, how)
          relative = PluginApi::Paths.relative(cwd(host), path)
          target = host.editing_window.window
          if target == 0
            open_in_tree_window(host, relative)
            return
          end
          case how
          when :tab
            report_window(host, host.open_as_tab(relative))
          when :split, :vsplit
            report_window(host, host.open_in_split(target, relative, how == :vsplit))
          else
            report_window(host, host.open_file(target, relative))
          end
          nil
        end

        # No window shows a file: the tree's window takes the file, and the
        # tree opens again at the edge, so the file gets the rest of the
        # width; the file window stays current.
        #: (Carat::PluginApi::Host, String) -> void
        def open_in_tree_window(host, relative)
          opened = host.open_file(host.scratch_window(TITLE).window, relative)
          report_window(host, opened)
          return unless opened.ok
          tree = tree_of(host)
          tree.build(host)
          again = host.open_scratch(TITLE, side(host), width(host), tree_lines(host, tree), keymap)
          return unless again.ok
          mark_current(host, tree)
          host.focus_window(host.editing_window.window)
        end

        #: (Carat::PluginApi::Host, Tree, Integer) -> void
        def collapse(host, tree, row)
          n = tree.at(row)
          return if n.nil?
          if n.directory && tree.expanded?(n.path)
            tree.collapse(n.path)
            refresh(host, tree)
            return
          end
          parent = tree.parent_row(row)
          host.move_cursor(parent, 0) if parent >= 0
        end

        #: (Carat::PluginApi::Host, Tree) -> void
        def root_up(host, tree)
          old = tree.root
          return if old == "/"
          tree.reroot(PluginApi::Paths.dirname(old))
          tree.expand(old)
          refresh(host, tree)
          ask_git(host, tree)
          row = tree.row_of(old)
          host.move_cursor(row, 0) if row >= 0
        end

        #: (Carat::PluginApi::Host, Tree, Integer) -> void
        def root_at_cursor(host, tree, row)
          n = tree.at(row)
          return if n.nil?
          tree.reroot(n.directory ? n.path : PluginApi::Paths.dirname(n.path))
          refresh(host, tree)
          host.move_cursor(0, 0)
          ask_git(host, tree)
          nil
        end

        # ------------------------------------------------ file operations

        #: (Carat::PluginApi::Host, Tree, Integer) -> void
        def ask_create(host, tree, row)
          n = tree.at(row)
          dir = tree.root
          dir = n.directory ? n.path : PluginApi::Paths.dirname(n.path) unless n.nil?
          ask(host, "create", dir, "Create in #{label(tree, dir)}/: ", "")
          nil
        end

        #: (Carat::PluginApi::Host, Tree, Integer) -> void
        def ask_rename(host, tree, row)
          n = tree.at(row)
          return if n.nil?
          ask(host, "rename", n.path, "Rename to: ", n.name)
          nil
        end

        #: (Carat::PluginApi::Host, Tree, Integer) -> void
        def ask_delete(host, tree, row)
          n = tree.at(row)
          return if n.nil?
          ask(host, "delete", n.path, "Delete #{n.name}? (y/n): ", "")
          nil
        end

        #: (Carat::PluginApi::Host, String, String, String, String) -> void
        def ask(host, id, target, text, initial)
          asked = host.prompt(id, text, initial)
          if asked.ok
            @pending = target
          else
            report(host, asked)
          end
          nil
        end

        #: (Carat::PluginApi::Host, String, Carat::PluginApi::Input) -> void
        def finish_create(host, dir, input)
          return unless input.answered?
          tree = tree_of(host)
          text = input.text
          directory = text.end_with?("/")
          name = text
          name = name[0, name.length - 1] while name.end_with?("/") && name.length > 1
          path = PluginApi::Paths.join(dir, name)
          made = directory ? host.make_dir(tree.root, path) : host.make_file(tree.root, path)
          unless made.ok
            report(host, made)
            return
          end
          created = PluginApi::Paths.absolute(cwd(host), path)
          tree.expand(dir) unless dir == tree.root
          tree.reveal(created)
          refresh(host, tree)
          row = tree.row_of(created)
          host.move_cursor(row, 0) if row >= 0
          host.message("Created #{PluginApi::Paths.relative(cwd(host), created)}", false)
          nil
        end

        #: (Carat::PluginApi::Host, String, Carat::PluginApi::Input) -> void
        def finish_rename(host, path, input)
          return unless input.answered?
          tree = tree_of(host)
          renamed = host.rename_path(tree.root, path, input.text)
          unless renamed.ok
            report(host, renamed)
            return
          end
          target = PluginApi::Paths.join(PluginApi::Paths.dirname(path), input.text)
          tree.moved(path, target)
          @followed = target if @followed == path
          refresh(host, tree)
          row = tree.row_of(target)
          host.move_cursor(row, 0) if row >= 0
          host.message("Renamed #{PluginApi::Paths.basename(path)} to #{input.text}", false)
          nil
        end

        #: (Carat::PluginApi::Host, String, Carat::PluginApi::Input) -> void
        def finish_delete(host, path, input)
          answer = input.cancelled ? "" : input.text.strip.downcase
          unless answer == "y" || answer == "yes"
            host.message("Delete cancelled", false)
            return
          end
          tree = tree_of(host)
          deleted = host.delete_path(tree.root, path)
          unless deleted.ok
            report(host, deleted)
            return
          end
          tree.collapse(path)
          refresh(host, tree)
          host.message("Deleted #{PluginApi::Paths.relative(cwd(host), path)}", false)
          nil
        end

        # ------------------------------------------------------- helpers

        # The id of each icon's file-icon group, resolved once.
        #: (Carat::PluginApi::Host) -> Hash[String, Integer]
        def icon_groups(host)
          ids = {}
          icons = FileIcons::GROUPS.keys
          i = 0
          while i < icons.length
            icon = icons[i].to_s
            found = host.syntax_group(FileIcons::GROUPS[icon].to_s)
            number = found.number.to_i
            ids[icon] = number if found.ok
            i += 1
          end
          ids
        end

        # The tree's lines, each recorded with its icon's group for
        # tokenize; equal lines show the same entry kind and name, so the
        # same icon. A tree with no entry lists EMPTY_TREE, a line no entry
        # stands on.
        #: (Carat::PluginApi::Host, Tree) -> Array[String]
        def tree_lines(host, tree)
          tree.show_git(@git, width(host), host.icon("modified").text)
          lines = tree.lines(host)
          groups = {}
          marks = {}
          cuts = {}
          i = 0
          while i < lines.length
            group = @icon_groups[tree.icon_name(i)]
            groups[lines[i]] = group unless group.nil?
            mark = @mark_groups[tree.git_group(i)]
            marks[lines[i]] = mark unless mark.nil?
            cuts[lines[i]] = tree.cut_column(i) if @dim != 0 && tree.cut_column(i) >= 0
            i += 1
          end
          @line_groups = groups
          @line_cuts = cuts
          lines << EMPTY_TREE if lines.empty?
          @line_marks = marks
          lines
        end

        # The id of each group a git mark is drawn in, resolved once.
        #: (Carat::PluginApi::Host) -> Hash[String, Integer]
        def mark_groups(host)
          ids = {}
          names = ["DevIconSymlink", "DevIconSh", "DevIconDefault", "DevIconRb"]
          i = 0
          while i < names.length
            found = host.syntax_group(names[i])
            ids[names[i]] = found.number.to_i if found.ok
            i += 1
          end
          ids
        end

        # ------------------------------------------------------- git state

        # Asks git for the repository root of the tree's root, as a task,
        # cancelling the chain in flight; the filter check and the status
        # follow its answer. A refusal of the host (outside a trusted root,
        # git not on the PATH, too many tasks) leaves no mark.
        #: (Carat::PluginApi::Host, Tree) -> void
        def ask_git(host, tree)
          host.cancel_task(@git_task) if @git_task > 0
          @git_task = 0
          @git_stage = ROOT_STAGE
          submit_git(host, GitWords.read(tree.root, ["rev-parse", "--show-toplevel"]), "explorer git root")
          nil
        end

        # Submits the git argv as a program task when GitWords calls it safe.
        # Where it is not, or the host refuses it, no state can be read for
        # this root, so the marks read for an earlier one are dropped.
        #: (Carat::PluginApi::Host, Array[String], String) -> void
        def submit_git(host, argv, label)
          unless GitWords.safe?(argv)
            no_git_state(host)
            return
          end
          response = host.submit_task("program", argv, label)
          if response.ok
            @git_task = response.number
          else
            no_git_state(host)
          end
          nil
        end

        # The root git answered, exactly one line, an absolute path holding
        # no control character: the filter drivers of its configuration are
        # asked for next. Any other answer, a second line included, is no
        # root.
        #: (Carat::PluginApi::Host, String) -> void
        def found_root(host, text)
          line = root_line(text)
          if line.empty? || !line.start_with?("/")
            no_git_state(host)
            return
          end
          @git_root = PluginApi::Paths.normalize(line)
          @git_stage = FILTER_STAGE
          submit_git(host, GitWords.read(@git_root, GitFilters::WORDS), "explorer git filters")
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

        # The filter check answered: a repository whose own configuration
        # sets a filter driver is not asked for its status, which would run
        # it; any other goes on to the status.
        #: (Carat::PluginApi::Host, String) -> void
        def checked(host, text)
          unless GitFilters.repository_key(text).empty?
            no_git_state(host)
            return
          end
          @git_stage = STATUS_STAGE
          submit_git(host, GitWords.read(@git_root, ["status", "--porcelain", "-z", "--untracked-files=all"]), "explorer git status")
          nil
        end

        # Shows no git state: the marks are cleared and the tree drawn again.
        #: (Carat::PluginApi::Host) -> void
        def no_git_state(host)
          @git.clear
          redraw(host)
        end

        # Draws the tree again from the state held, when it is open.
        #: (Carat::PluginApi::Host) -> void
        def redraw(host)
          tree = @tree
          return if tree.nil? || host.scratch_window(TITLE).window == 0
          refresh(host, tree)
        end

        #: (Carat::PluginApi::Host) -> Tree
        def tree_of(host)
          tree = @tree
          return tree unless tree.nil?
          made = Tree.new(cwd(host), host.option("show_hidden").text == "true", ignored(host))
          made.mark(@followed)
          @tree = made
          made
        end

        #: (Carat::PluginApi::Host, Tree) -> void
        def refresh(host, tree)
          tree.build(host)
          host.set_scratch_lines(TITLE, tree_lines(host, tree))
          mark_current(host, tree)
        end

        # Draws the row of the marked file as the current entry, none when
        # it is not visible; set_scratch_lines clears the mark, so every
        # refill calls this.
        #: (Carat::PluginApi::Host, Tree) -> void
        def mark_current(host, tree)
          host.mark_scratch_row(TITLE, tree.row_of(tree.marked))
        end

        #: (Carat::PluginApi::Host) -> String
        def cwd(host)
          @cwd = host.working_directory.text if @cwd.empty?
          @cwd
        end

        #: (Carat::PluginApi::Host) -> Array[String]
        def ignored(host)
          text = host.option("ignore").text
          text.empty? ? [] : text.split("\n")
        end

        #: (Carat::PluginApi::Host) -> Integer
        def width(host)
          value = host.option("width").text.to_i
          return value if value > 0
          ruled = host.side_width(side(host))
          ruled.ok ? ruled.number : 30
        end

        #: (Carat::PluginApi::Host) -> String
        def side(host)
          host.option("side").text == "right" ? "right" : "left"
        end

        # A directory as the prompt names it: the root by its name, the
        # rest relative to the root's parent.
        #: (Tree, String) -> String
        def label(tree, dir)
          PluginApi::Paths.relative(PluginApi::Paths.dirname(tree.root), dir)
        end

        # Shows a response's message, as an error when it failed.
        #: (Carat::PluginApi::Host, Carat::PluginApi::Response) -> void
        def report(host, response)
          host.message(response.message, !response.ok) unless response.message.empty?
          nil
        end

        # Shows a window response's message, as an error when it failed.
        #: (Carat::PluginApi::Host, Carat::PluginApi::WindowResponse) -> void
        def report_window(host, response)
          host.message(response.message, !response.ok) unless response.message.empty?
          nil
        end

        # The tree window's own keys, as keymap lines; the rest fall
        # through to the normal keymap.
        #: () -> Array[String]
        def keymap
          [
            "keymap.normal <CR> plugin.explorer.toggle_dir",
            "keymap.normal l plugin.explorer.open",
            "keymap.normal h plugin.explorer.collapse",
            "keymap.normal o plugin.explorer.toggle_dir",
            "keymap.normal s plugin.explorer.open_split",
            "keymap.normal v plugin.explorer.open_vsplit",
            "keymap.normal t plugin.explorer.open_tab",
            "keymap.normal a plugin.explorer.create",
            "keymap.normal r plugin.explorer.rename",
            "keymap.normal d plugin.explorer.delete",
            "keymap.normal R plugin.explorer.refresh",
            "keymap.normal H plugin.explorer.toggle_hidden",
            "keymap.normal - plugin.explorer.root_up",
            "keymap.normal C plugin.explorer.set_root",
            "keymap.normal q plugin.explorer.close",
            "keymap.normal ? plugin.explorer.help"
          ]
        end
      end
    end
  end
end
