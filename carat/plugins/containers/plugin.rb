require_relative "../../plugin_api"
require_relative "safe_text"

module Carat
  module Plugins
    module Containers
      # The containers of the machine in a panel. :Containers and
      # <leader>cc ask the host for the list, a host request of the plugin
      # API that answers no argument list of the plugin's: the host calls
      # its container port, whatever tool answers, and the result arrives
      # through on_task as a line a container, its id, name, image, and state
      # separated by tabs. The panel is a scratch buffer in a slot
      # (plugin.containers.side, bottom by default, and plugin.containers.size
      # for its rows or columns), one row a container, its name, image, and
      # state in columns as safe text (SafeText), a name or an image cut
      # to a cap of display cells (a wide character two, a combining mark
      # none) with an ellipsis, and the columns padded by cells. The text of a container is untrusted:
      # an escape, U+202E, or a byte that is not UTF-8 never reaches a row.
      # s, x, and r in the panel start, stop, and restart the container of the
      # cursor's row, a host request that takes its id and the verb alone,
      # and when the task ends the result is shown as a message and the list
      # is read again; Enter and L follow the logs of the row's container, a
      # host request that takes its id and the place (plugin.containers.logs,
      # tab by default) and shows the job's lines in a read-only buffer, a
      # tab named after the container for tab, which closes the panel, and
      # which the plugin cancels, by the job's task, when the buffer_close
      # event names that buffer; R reads
      # the list again and q closes the panel. An empty
      # list, a list that failed, and no container tool are each one row
      # saying so (the failure's reason as safe text), which no key acts on.
      # The panel's head row names the count and the keys (set_scratch_head),
      # set whenever the rows are put. The panel opens at once with a row
      # saying the list is being read, and
      # the answer replaces it, so a slow tool leaves keys handled and frames
      # drawn.
      class Plugin < Carat::PluginApi::Plugin
        NAME = "containers"
        TITLE = "containers"
        NAME_CELLS = 30
        IMAGE_CELLS = 40
        BOTTOM_ROWS = 10
        GAP = "  "
        NONE = "No containers"
        READING = "Reading containers"
        REASON_CELLS = 200
        HINTS = ["⏎ logs", "s start", "x stop", "r restart", "? keys"]

        # @rbs @host: Carat::PluginApi::Host?
        # @rbs @task: Integer
        # @rbs @ids: Array[String]
        # @rbs @names: Array[String]
        # @rbs @doing: Hash[Integer, String]
        # @rbs @working: Hash[Integer, String]
        # @rbs @words: Hash[String, String]
        # @rbs @text: String
        # @rbs @listed: bool
        # @rbs @count: String
        # @rbs @dim: Integer
        # @rbs @warn: Integer
        # @rbs @faint: Integer
        # @rbs @quiet: Integer
        # @rbs @spans: Hash[String, Array[Integer]]
        # @rbs @log_buffers: Array[Integer]
        # @rbs @log_tasks: Array[Integer]

        #: () -> void
        def initialize
          @host = nil
          @task = 0
          @ids = [""]
          @ids.clear
          @names = [""]
          @names.clear
          @doing = {}
          @working = {}
          @words = {}
          @text = ""
          @listed = false
          @count = ""
          @dim = 0
          @warn = 0
          @faint = 0
          @quiet = 0
          @spans = {}
          @log_buffers = [0]
          @log_buffers.clear
          @log_tasks = [0]
          @log_tasks.clear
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
              "plugin.containers.panel" => "Open the containers panel listing each container's name, image, and state",
              "plugin.containers.refresh" => "Refresh the list",
              "plugin.containers.start" => "Start container",
              "plugin.containers.stop" => "Stop container",
              "plugin.containers.restart" => "Restart container",
              "plugin.containers.logs" => "Open logs",
              "plugin.containers.close" => "Close panel"
            },
            commands: { "Containers" => "" },
            bindings: ["keymap.normal <leader>cc plugin.containers.panel"],
            events: ["buffer_close"],
            options: ["plugin.containers.side bottom", "plugin.containers.size 0", "plugin.containers.logs tab"],
            option_types: { "side" => "string", "size" => "integer", "logs" => "string" },
            filetypes: ["containers"]
          )
        end

        #: (Carat::PluginApi::Host) -> void
        def activate(host)
          @host = host
          @dim = group_of(host, "MsgDim")
          @warn = group_of(host, "WarningMsg")
          @faint = group_of(host, "NonText")
          @quiet = group_of(host, "Comment")
        end

        #: () -> void
        def deactivate
          @host = nil
          @task = 0
          @doing.clear
          @working.clear
          @words.clear
          @text = ""
          @log_buffers.clear
          @log_tasks.clear
          forget_rows
          nil
        end

        # A buffer closed: when it holds a container's logs the job that
        # fills it is cancelled, its child ended.
        #: (Carat::PluginApi::Event) -> void
        def on_event(event)
          host = @host
          return if host.nil? || event.name != "buffer_close"
          at = @log_buffers.index(event.buffer)
          return if at.nil?
          host.cancel_task(@log_tasks[at].to_i)
          @log_buffers.delete_at(at)
          @log_tasks.delete_at(at)
        end

        #: (String, Carat::PluginApi::Context) -> void
        def on_action(name, context)
          host = @host
          return if host.nil?
          case name
          when "plugin.containers.panel", "plugin.containers.refresh" then start(host)
          when "plugin.containers.start" then control(host, "start", context.row)
          when "plugin.containers.stop" then control(host, "stop", context.row)
          when "plugin.containers.restart" then control(host, "restart", context.row)
          when "plugin.containers.logs" then follow(host, context.row)
          when "plugin.containers.close" then close(host)
          end
          nil
        end

        #: (Carat::PluginApi::Command) -> void
        def on_command(command)
          host = @host
          return if host.nil?
          start(host)
          nil
        end

        # The panel window's own keys, as keymap lines; the rest fall
        # through to the normal keymap. Public so the docs test reads the
        # keys it must find a row for.
        #: () -> Array[String]
        def panel_keymap
          ["keymap.normal <CR> plugin.containers.logs", "keymap.normal s plugin.containers.start", "keymap.normal x plugin.containers.stop", "keymap.normal r plugin.containers.restart", "keymap.normal L plugin.containers.logs", "keymap.normal R plugin.containers.refresh", "keymap.normal <C-d> scroll.half_page_down", "keymap.normal <C-u> scroll.half_page_up", "keymap.normal q plugin.containers.close", "keymap.normal ? hints.window"]
        end

        # The list arrived, or a start, a stop, or a restart ended: the panel
        # shows the list, or the action's result is shown and the list is
        # read again.
        #: (Carat::PluginApi::TaskResult) -> void
        def on_task(result)
          host = @host
          return if host.nil?
          if @doing.key?(result.id)
            label = @doing[result.id].to_s
            @doing.delete(result.id)
            @words.delete(@working[result.id].to_s)
            @working.delete(result.id)
            if result.ok
              host.message("containers: #{label}: done", false)
            else
              host.message("containers: #{label}: #{SafeText.of(result.message)}", true)
            end
            start(host) if @listed
            return
          end
          return unless result.id == @task
          @task = 0
          if result.ok
            # Kept here, from the result, and not by show from its parameter:
            # that write cost the analysis two more sweeps at 26bc71e3.
            @text = result.text
            show(host, @text)
          else
            note(host, result.message)
          end
          nil
        end

        # Colors a row of the panel: a container's state in its tone and its
        # image dim, from the columns show recorded for the row's text, and
        # any other row, one sentence, dim in one token over the whole line.
        # Returns 0: a row carries no state.
        #: (String, String, Integer, Array[Integer]) -> Integer
        def tokenize(filetype, text, state, tokens)
          return 0 if text.empty?
          spans = @spans[text]
          if spans.nil?
            mark(tokens, 0, text.length, @quiet) unless @quiet == 0
            return 0
          end
          mark(tokens, spans[0].to_i, spans[1].to_i, spans[2].to_i)
          mark(tokens, spans[0].to_i + spans[1].to_i, 1, @dim) if spans[4].to_i > 0
          mark(tokens, spans[3].to_i, text.length - spans[3].to_i, @dim)
          0
        end

        private

        # Appends the token of the columns in the group.
        #: (Array[Integer], Integer, Integer, Integer) -> void
        def mark(tokens, from, length, group)
          tokens << from
          tokens << length
          tokens << group
        end

        # The id of the highlight group with the name, 0 when the host has
        # none.
        #: (Carat::PluginApi::Host, String) -> Integer
        def group_of(host, name)
          found = host.syntax_group(name)
          found.ok ? found.number : 0
        end

        # The state a container shows while its verb runs.
        #: (String) -> String
        def working_word(verb)
          return "starting" if verb == "start"
          return "stopping" if verb == "stop"
          "restarting"
        end

        # The group of a container's state: restarting yellow, exited faint,
        # every other state dim.
        #: (String) -> Integer
        def tone_of(state)
          return @warn if state == "restarting"
          return @faint if state == "exited"
          @dim
        end

        # Forgets the columns of every row the panel drew.
        #: () -> void
        def forget_rows
          @spans.clear
          nil
        end

        # Asks the host for the list, as a task, cancelling the one in
        # flight.
        #: (Carat::PluginApi::Host) -> void
        def start(host)
          host.cancel_task(@task) if @task > 0
          @task = 0
          unless @listed
            @ids.clear
            @names.clear
            @count = ""
            put(host, [" #{READING}"])
          end
          response = host.list_containers
          if response.ok
            @task = response.number
          else
            note(host, response.message)
          end
          nil
        end

        # Shows the one row of a list that failed or was refused: the
        # reason as safe text, and no container to act on.
        #: (Carat::PluginApi::Host, String) -> void
        def note(host, reason)
          @ids.clear
          @names.clear
          @count = ""
          put(host, [" #{cut(SafeText.of(reason), REASON_CELLS)}"])
          nil
        end

        # Asks the host to start, stop, or restart the container of the
        # panel's row; a row of no container does nothing.
        #: (Carat::PluginApi::Host, String, Integer) -> void
        def control(host, verb, row)
          return if row < 0 || row >= @ids.length
          response = host.control_container(verb, @ids[row].to_s)
          if response.ok
            @doing[response.number] = "#{verb} #{@names[row]}"
            @working[response.number] = @ids[row].to_s
            @words[@ids[row].to_s] = working_word(verb)
            show(host, @text)
          else
            host.message("containers: #{SafeText.of(response.message)}", true)
          end
          nil
        end

        # Asks the host to follow the logs of the container of the panel's
        # row, which shows them in a buffer; the buffer and the job's task
        # are kept to cancel the job when the buffer closes. A row of no
        # container does nothing.
        #: (Carat::PluginApi::Host, Integer) -> void
        def follow(host, row)
          return if row < 0 || row >= @ids.length
          place = host.option("logs").text
          response = host.follow_container_logs(@ids[row].to_s, place)
          unless response.ok
            host.message("containers: #{SafeText.of(response.message)}", true)
            return
          end
          close(host) if place == "tab"
          at = @log_buffers.index(response.buffer)
          if at.nil?
            @log_buffers << response.buffer
            @log_tasks << response.task
          else
            @log_tasks[at] = response.task
          end
          nil
        end

        # Closes the panel and any list in flight for it.
        #: (Carat::PluginApi::Host) -> void
        def close(host)
          @listed = false
          host.cancel_task(@task) if @task > 0
          @task = 0
          host.close_scratch(TITLE)
        end

        # Opens or refreshes the panel with a row a container of the text.
        #: (Carat::PluginApi::Host, String) -> void
        def show(host, text)
          names = [""]
          names.clear
          images = [""]
          images.clear
          states = [""]
          states.clear
          working = [""]
          working.clear
          @ids.clear
          @names.clear
          at = 0
          size = text.bytesize
          while at < size
            stop = line_end(text, at)
            fields = fields_of(text, at, stop)
            if fields.length == 4
              @ids << fields[0].to_s
              names << cut(SafeText.of(fields[1].to_s), NAME_CELLS)
              @names << names[names.length - 1].to_s
              images << cut(SafeText.of(fields[2].to_s), IMAGE_CELLS)
              word = @words[fields[0].to_s]
              working << (word.nil? ? "" : word)
              states << (word.nil? ? SafeText.of(fields[3].to_s) : "#{word}…")
            end
            at = stop + 1
          end
          name_width = widest(names)
          state_width = widest(states)
          lines = [""]
          lines.clear
          forget_rows
          i = 0
          while i < names.length
            name = names[i].to_s
            state = states[i].to_s
            line = " #{pad(name, name_width)}#{GAP}#{pad(state, state_width)}#{GAP}#{images[i]}"
            lines << line
            name_pad = name_width - SafeText.cells(name)
            state_pad = state_width - SafeText.cells(state)
            at = 1 + name.length + name_pad + GAP.length
            busy = working[i].to_s
            dots = busy.empty? ? 0 : 1
            @spans[line] = [at, state.length - dots, tone_of(busy.empty? ? state : busy), at + state.length + state_pad + GAP.length, dots]
            i += 1
          end
          lines << " #{NONE}" if lines.empty?
          @count = names.length.to_s
          put(host, lines)
          nil
        end

        # Opens or refreshes the panel with the rows.
        #: (Carat::PluginApi::Host, Array[String]) -> void
        def put(host, lines)
          @listed = true
          opened = host.open_scratch(TITLE, panel_side(host), panel_size(host), lines, panel_keymap)
          host.message(opened.message.to_s, true) unless opened.ok || opened.message.empty?
          host.set_scratch_head(TITLE, @count, HINTS) if opened.ok
          nil
        end

        # The offset of the line break that ends the line starting at from,
        # or the text's end.
        #: (String, Integer) -> Integer
        def line_end(text, from)
          size = text.bytesize
          at = from
          at += 1 while at < size && text.getbyte(at).to_i != 10
          at
        end

        # The tab-separated fields of the bytes from the offset to the stop.
        #: (String, Integer, Integer) -> Array[String]
        def fields_of(text, from, stop)
          out = [""]
          out.clear
          start = from
          i = from
          while i < stop
            if text.getbyte(i).to_i == 9
              out << text.byteslice(start, i - start).to_s
              start = i + 1
            end
            i += 1
          end
          out << text.byteslice(start, stop - start).to_s
          out
        end

        # The text cut to the cells with an ellipsis where it was cut.
        #: (String, Integer) -> String
        def cut(text, cells)
          SafeText.cut(text, cells)
        end

        # The cells of the widest text.
        #: (Array[String]) -> Integer
        def widest(list)
          most = 0
          i = 0
          while i < list.length
            n = SafeText.cells(list[i].to_s)
            most = n if n > most
            i += 1
          end
          most
        end

        # The text padded with spaces to the width in cells.
        #: (String, Integer) -> String
        def pad(text, width)
          text + " " * (width - SafeText.cells(text))
        end

        # The rows of a bottom panel, the columns of a sidebar: the option,
        # else 10 rows at the bottom and the sidebar rule at a side.
        #: (Carat::PluginApi::Host) -> Integer
        def panel_size(host)
          value = host.option("size").text.to_i
          return value if value >= 3
          side = panel_side(host)
          return BOTTOM_ROWS if side == "bottom"
          ruled = host.side_width(side)
          ruled.ok ? ruled.number : 40
        end

        #: (Carat::PluginApi::Host) -> String
        def panel_side(host)
          side = host.option("side").text
          side == "left" || side == "right" ? side : "bottom"
        end
      end
    end
  end
end
