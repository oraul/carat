require_relative "../../plugin_api"
require_relative "line_diff"
require_relative "ask"

module Carat
  module Plugins
    module GitSigns
      # The git branch of the editor's working directory in the status bar
      # and a sign on each line of a buffer that differs from its file at
      # HEAD. The segment is the git icon, the branch, and the ahead and
      # behind icons with the counts against its upstream, each count only
      # when above zero, at the branch's priority; the signs are the
      # git_added, git_changed, git_deleted, and git_topdelete icons
      # LineDiff places, comparing the buffer's text, unsaved edits
      # included, with the file's text at HEAD. It asks git through the
      # host's program tasks, one after another (the branch, the counts,
      # the text), when it activates, when a buffer opens or is saved, when
      # a window gains the focus, and when a push or a pull ended
      # (git_change, which asks as a save does, since the counts it
      # changed need no new HEAD key), so keys are handled and frames
      # drawn while git runs and each answer is applied when it comes, but
      # not to a buffer edited or closed since it was asked; a newer ask
      # for a buffer, or its closing, cancels the older one. An ask the
      # host refuses for lack of room, the
      # plugin holding 16 tasks, waits and goes on when a task of the plugin
      # ends or is cancelled. Every command reads refs and objects only,
      # never the work tree, so no filter or hook a repository configures
      # runs. A focus asks no git while the HEAD key, what .git/HEAD, its
      # branch's ref file, packed-refs, and logs/HEAD read, is the one of
      # the last git run and the plugin holds the text of the buffer's
      # path at it, so a buffer renamed under the same id asks git again.
      # After a command runs past the host's deadline no event runs git
      # until the HEAD key changes, so one slow repository stalls one
      # event. Outside a repository, on a detached head, or without git
      # the segment is empty, no sign shows, and nothing is said, and so
      # it is outside a root of language.trusted_roots, where the host runs
      # no program. A repository's configuration is untrusted even there:
      # each command refuses the ext:: transport and the fsmonitor hook on
      # its command line, which outranks the repository's, and the host
      # turns git's lazy fetch off and allows git no transport, whatever
      # the git version, so a promisor remote runs nothing.
      # git's output is untrusted text: for the branch the first line only,
      # control characters dropped, at most NAME_LIMIT characters; a count
      # that is not one to nine digits reads as zero; a file's text longer
      # than TEXT_LIMIT bytes, which a capture may have cut, or holding a
      # NUL shows no sign.
      class Plugin < Carat::PluginApi::Plugin
        NAME = "git_signs"
        PRIORITY = 40
        NAME_LIMIT = 60
        TEXT_LIMIT = 65_532
        TIMEOUT = "ran past 2 seconds"
        BRANCH = ["git", "-c", "protocol.ext.allow=never", "-c", "core.fsmonitor=false", "symbolic-ref", "--short", "-q", "HEAD"]
        COUNTS = ["git", "-c", "protocol.ext.allow=never", "-c", "core.fsmonitor=false", "rev-list", "--left-right", "--count", "HEAD...@{upstream}"]
        TEXT = ["git", "-c", "protocol.ext.allow=never", "-c", "core.fsmonitor=false", "cat-file", "blob"]
        SIGNS = ["", "git_added", "git_changed", "git_deleted", "git_topdelete"]
        FULL = Carat::PluginApi::TASKS_FULL

        # @rbs @host: Carat::PluginApi::Host?
        # @rbs @shown: String
        # @rbs @key: String
        # @rbs @stalled: bool
        # @rbs @stalled_key: String
        # @rbs @buffers: Array[Integer]
        # @rbs @keys: Array[String]
        # @rbs @paths: Array[String]
        # @rbs @texts: Array[String]
        # @rbs @asks: Array[Ask]

        #: () -> void
        def initialize
          @host = nil
          @shown = ""
          @key = ""
          @stalled = false
          @stalled_key = ""
          @buffers = []
          @keys = []
          @paths = []
          @texts = []
          @asks = []
        end

        #: () -> Carat::PluginApi::Manifest
        def manifest
          Carat::PluginApi::Manifest.new(name: NAME, version: "0.1.0", api_version: Carat::PluginApi::VERSION, actions: {}, commands: {}, bindings: [], events: ["buffer_open", "buffer_save", "buffer_close", "window_focus", "git_change"], options: [], option_types: {}, filetypes: [])
        end

        #: (Carat::PluginApi::Host) -> void
        def activate(host)
          @host = host
          forget
          view = host.read_buffer(0)
          refresh("activate", view.buffer, view.ok ? view.path : "")
        end

        #: () -> void
        def deactivate
          @host = nil
          @asks.clear
          nil
        end

        #: (Carat::PluginApi::Event) -> void
        def on_event(event)
          if event.name == "buffer_close"
            host = @host
            cancel(host, event.buffer) unless host.nil?
            drop(event.buffer)
          else
            refresh(event.name, event.buffer, event.path)
          end
          host = @host
          resume(host) unless host.nil?
        end

        # A program task ended: its answer takes its ask to the next stage.
        # A run past the host's deadline records the HEAD key as stalled.
        #: (Carat::PluginApi::TaskResult) -> void
        def on_task(result)
          host = @host
          return if host.nil?
          ask = find(result.id)
          return if ask.nil?
          ask.task = 0
          if !result.ok && result.message.end_with?(TIMEOUT)
            @stalled = true
            @stalled_key = ask.key
            finish(ask)
          else
            advance(host, ask, result.ok ? result.text : "")
          end
          resume(host)
        end

        private

        # Clears what the plugin learned: the segment shown, the HEAD key of
        # the last git run, the stall, and the texts it holds.
        #: () -> void
        def forget
          @shown = ""
          @key = ""
          @stalled = false
          @stalled_key = ""
          @buffers.clear
          @keys.clear
          @paths.clear
          @texts.clear
          @asks.clear
          nil
        end

        # Sets the segment and the signs of the buffer at path, asking git
        # unless the event is a focus with nothing git knows changed, or a
        # command timed out at the current HEAD key; a timeout stops the
        # event's remaining commands and keeps what shows. The buffer is
        # read only to place its signs. The asking starts here and goes on
        # as each answer comes (advance).
        #: (String, Integer, String) -> void
        def refresh(name, buffer, path)
          host = @host
          return if host.nil?
          key = head_key(host)
          if @stalled
            return if key == @stalled_key
            @stalled = false
          end
          if name == "window_focus" && !key.empty? && key == @key
            file = relative_path(host, path)
            if file.empty? || held?(buffer, key, file)
              show_signs(host, buffer, held_text(buffer)) unless file.empty?
              return
            end
          end
          cancel(host, buffer)
          view = host.read_buffer(buffer)
          ask = Ask.new(task: 0, buffer: buffer, path: path, key: key, stage: Ask::BRANCH, branch: "", file: "", text: view.ok ? view.lines.join("\n") : "")
          @asks << ask
          submit(host, ask)
        end

        # Takes an ask to its next stage with the output git answered ("" when
        # the program did not run): the branch, then the counts and the
        # segment, then the file's text and the signs.
        #: (Carat::PluginApi::Host, Ask, String) -> void
        def advance(host, ask, output)
          if ask.stage == Ask::BRANCH
            branch = branch_name(output)
            if branch.empty?
              show_segment(host, "")
              @key = ask.key
              drop(ask.buffer)
              finish(ask)
              return
            end
            ask.branch = branch
            ask.stage = Ask::COUNTS
            submit(host, ask)
          elsif ask.stage == Ask::COUNTS
            show_segment(host, segment(host, ask.branch, output))
            @key = ask.key
            file = relative_path(host, ask.path)
            ask.file = file
            if file.empty?
              finish(ask)
            elsif held?(ask.buffer, ask.key, file)
              show_signs(host, ask.buffer, held_text(ask.buffer)) if asked?(host, ask)
              finish(ask)
            else
              ask.stage = Ask::TEXT
              submit(host, ask)
            end
          else
            keep(ask.buffer, ask.key, ask.file, output)
            show_signs(host, ask.buffer, held_text(ask.buffer)) if asked?(host, ask)
            finish(ask)
          end
        end

        # Whether the buffer still holds the text it held when git was asked,
        # and is open: an answer for one edited or closed since is dropped,
        # the text at HEAD it brought kept for the next ask.
        #: (Carat::PluginApi::Host, Ask) -> bool
        def asked?(host, ask)
          view = host.read_buffer(ask.buffer)
          view.ok && view.lines.join("\n") == ask.text
        end

        # Asks git the command of the ask's stage as a program task. An ask the
        # host refuses for lack of room keeps no task and waits until resume
        # gives it one; any other refusal (outside a trusted root) ends it,
        # nothing shown.
        #: (Carat::PluginApi::Host, Ask) -> void
        def submit(host, ask)
          response = host.submit_task("program", command(ask), "git signs")
          if response.ok
            ask.task = response.number
          elsif response.message != FULL
            finish(ask)
          end
        end

        # The command the ask's stage runs.
        #: (Ask) -> Array[String]
        def command(ask)
          return BRANCH if ask.stage == Ask::BRANCH
          return COUNTS if ask.stage == Ask::COUNTS
          TEXT + ["HEAD:./#{ask.file}"]
        end

        # Gives a task to each ask that waits for one, in the order they
        # came, until the host has no room again.
        #: (Carat::PluginApi::Host) -> void
        def resume(host)
          while true
            waiting = waiting_ask
            return if waiting.nil?
            submit(host, waiting)
            return if waiting_ask.equal?(waiting)
          end
        end

        # The first ask with no task, nil when none waits.
        #: () -> Ask?
        def waiting_ask
          i = 0
          while i < @asks.length
            return @asks[i] if @asks[i].task == 0
            i += 1
          end
          nil
        end

        # The ask whose task has the id, or nil.
        #: (Integer) -> Ask?
        def find(id)
          i = 0
          while i < @asks.length
            return @asks[i] if @asks[i].task == id
            i += 1
          end
          nil
        end

        # Forgets an ask that ended.
        #: (Ask) -> void
        def finish(ask)
          kept = []
          i = 0
          while i < @asks.length
            kept << @asks[i] unless @asks[i].equal?(ask)
            i += 1
          end
          @asks = kept
          nil
        end

        # Cancels the buffer's ask in flight, whose answer is then never
        # delivered.
        #: (Carat::PluginApi::Host, Integer) -> void
        def cancel(host, buffer)
          i = 0
          while i < @asks.length
            ask = @asks[i]
            i += 1
            next unless ask.buffer == buffer
            host.cancel_task(ask.task) if ask.task > 0
            finish(ask)
          end
        end

        # The segment's text, "" when there is no branch to show; the
        # counts are the output of the counts command.
        #: (Carat::PluginApi::Host, String, String) -> String
        def segment(host, branch, output)
          return "" if branch.empty?
          text = "#{host.icon("git").text} #{branch}"
          counts = output.split
          ahead = counts.length == 2 ? count(counts[0]) : 0
          behind = counts.length == 2 ? count(counts[1]) : 0
          text += " #{host.icon("ahead").text}#{ahead}" if ahead > 0
          text += " #{host.icon("behind").text}#{behind}" if behind > 0
          text
        end

        # Sets the segment when its text changed.
        #: (Carat::PluginApi::Host, String) -> void
        def show_segment(host, text)
          return if text == @shown
          @shown = text
          host.set_segment(text, PRIORITY)
        end

        # What .git/HEAD, its branch's ref file, packed-refs, and logs/HEAD
        # read below the working directory, joined; "" when .git/HEAD
        # cannot be read or names a ref outside refs/. A stat comes first,
        # so outside a repository nothing is read.
        #: (Carat::PluginApi::Host) -> String
        def head_key(host)
          return "" unless host.stat(".git/HEAD").ok
          answer = host.read_file(".git/HEAD", 1)
          return "" unless answer.ok && answer.lines.length == 1
          line = answer.lines[0]
          key = +""
          key << line
          if line.start_with?("ref: ")
            ref = line.byteslice(5, line.bytesize - 5).to_s
            return "" unless ref.start_with?("refs/") && !ref.include?("..")
            target = host.read_file(".git/#{ref}", 1)
            key << "\n" << (target.ok && target.lines.length == 1 ? target.lines[0] : "-")
          end
          key << "\n" << stamp(host.stat(".git/packed-refs"))
          key << "\n" << stamp(host.stat(".git/logs/HEAD"))
          key
        end

        # A file's size and modification time, "-" when it cannot be read.
        #: (Carat::PluginApi::FileInfo) -> String
        def stamp(info)
          info.ok ? "#{info.size} #{info.mtime}" : "-"
        end

        # The buffer's path relative to the working directory, "" for no
        # path or one outside it.
        #: (Carat::PluginApi::Host, String) -> String
        def relative_path(host, path)
          return "" if path.empty?
          cwd = Carat::PluginApi::Paths.normalize(host.working_directory.text)
          full = Carat::PluginApi::Paths.absolute(cwd, path)
          return "" unless Carat::PluginApi::Paths.inside?(cwd, full)
          Carat::PluginApi::Paths.relative(cwd, full)
        end

        # Places the buffer's signs against the text at HEAD, none when it
        # has no lines.
        #: (Carat::PluginApi::Host, Integer, String) -> void
        def show_signs(host, buffer, text)
          host.clear_signs(buffer)
          head = head_lines(text)
          return if head.empty?
          view = host.read_buffer(buffer)
          return unless view.ok
          marks = LineDiff.marks(head, view.lines)
          row = 0
          while row < marks.length
            host.place_sign(view.buffer, row, SIGNS[marks[row]]) if marks[row] != LineDiff::NONE
            row += 1
          end
        end

        # The lines of git's text at HEAD without their newlines, none when
        # it may have been cut or holds a NUL.
        #: (String) -> Array[String]
        def head_lines(text)
          lines = [""]
          lines.clear
          return lines if text.bytesize > TEXT_LIMIT || text.include?("\0")
          text.each_line do |line|
            lines << (line.end_with?("\n") ? line.byteslice(0, line.bytesize - 1).to_s : line)
          end
          lines
        end

        # Whether the plugin holds the buffer's text at the HEAD key for
        # the relative path, which a rename of the buffer changes.
        #: (Integer, String, String) -> bool
        def held?(buffer, key, file)
          at = @buffers.index(buffer)
          !at.nil? && !key.empty? && @keys[at] == key && @paths[at] == file
        end

        # The buffer's text at HEAD the plugin holds, "" for none.
        #: (Integer) -> String
        def held_text(buffer)
          at = @buffers.index(buffer)
          at.nil? ? "" : @texts[at]
        end

        #: (Integer, String, String, String) -> void
        def keep(buffer, key, file, text)
          at = @buffers.index(buffer)
          if at.nil?
            @buffers << buffer
            @keys << key
            @paths << file
            @texts << text
          else
            @keys[at] = key
            @paths[at] = file
            @texts[at] = text
          end
          nil
        end

        # Forgets the buffer's text and clears its signs.
        #: (Integer) -> void
        def drop(buffer)
          at = @buffers.index(buffer)
          return if at.nil?
          @buffers.delete_at(at)
          @keys.delete_at(at)
          @paths.delete_at(at)
          @texts.delete_at(at)
          host = @host
          host.clear_signs(buffer) unless host.nil?
          nil
        end

        # The first line without its control characters, cut to NAME_LIMIT
        # characters.
        #: (String) -> String
        def branch_name(output)
          line = output.lines.empty? ? "" : output.lines[0]
          name = +""
          line.each_char do |char|
            code = char.ord
            next if code < 32 || code == 127
            name << char
            break if name.length >= NAME_LIMIT
          end
          name.strip
        end

        # The number one to nine digits spell, 0 for anything else.
        #: (String) -> Integer
        def count(word)
          return 0 if word.empty? || word.length > 9
          return 0 unless word.each_char.all? { |char| char >= "0" && char <= "9" }
          word.to_i
        end
      end
    end
  end
end
