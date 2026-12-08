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
      # to a cap with an ellipsis. The text of a container is untrusted:
      # an escape, U+202E, or a byte that is not UTF-8 never reaches a row.
      # s, x, and r in the panel start, stop, and restart the container of the
      # cursor's row, a host request that takes its id and the verb alone,
      # and when the task ends the result is shown as a message and the list
      # is read again; R reads the list again and q closes the panel. An empty
      # list, a list that failed, and no container tool are each one row
      # saying so (the failure's reason as safe text), which no key acts on.
      # The panel opens at once with a row saying the list is being read, and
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

        # @rbs @host: Carat::PluginApi::Host?
        # @rbs @task: Integer
        # @rbs @ids: Array[String]
        # @rbs @names: Array[String]
        # @rbs @doing: Hash[Integer, String]
        # @rbs @listed: bool

        #: () -> void
        def initialize
          @host = nil
          @task = 0
          @ids = [""]
          @ids.clear
          @names = [""]
          @names.clear
          @doing = {}
          @listed = false
        end

        # Returns the manifest: default bindings and options are
        # configuration lines here, so the user's configuration wins.
        # @rbs skip
        def manifest
          Carat::PluginApi::Manifest.new(
            name: NAME,
            version: "0.1.0",
            api_version: Carat::PluginApi::VERSION,
            actions: {
              "plugin.containers.panel" => "Open the containers panel listing each container's name, image, and state",
              "plugin.containers.refresh" => "List the containers again",
              "plugin.containers.start" => "Start the container under the cursor",
              "plugin.containers.stop" => "Stop the container under the cursor",
              "plugin.containers.restart" => "Restart the container under the cursor",
              "plugin.containers.close" => "Close the containers panel"
            },
            commands: { "Containers" => "" },
            bindings: ["keymap.normal <leader>cc plugin.containers.panel"],
            events: [],
            options: ["plugin.containers.side bottom", "plugin.containers.size 0"],
            option_types: { "side" => "string", "size" => "integer" },
            filetypes: []
          )
        end

        #: (Carat::PluginApi::Host) -> void
        def activate(host)
          @host = host
        end

        #: () -> void
        def deactivate
          @host = nil
          @task = 0
          @doing.clear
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
          when "plugin.containers.close" then close(host)
          end
        end

        #: (Carat::PluginApi::Command) -> void
        def on_command(command)
          host = @host
          return if host.nil?
          start(host)
        end

        # The panel window's own keys, as keymap lines; the rest fall
        # through to the normal keymap. Public so the docs test reads the
        # keys it must find a row for.
        #: () -> Array[String]
        def panel_keymap
          ["keymap.normal s plugin.containers.start", "keymap.normal x plugin.containers.stop", "keymap.normal r plugin.containers.restart", "keymap.normal R plugin.containers.refresh", "keymap.normal q plugin.containers.close"]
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
            show(host, result.text)
          else
            note(host, result.message)
          end
        end

        private

        # Asks the host for the list, as a task, cancelling the one in
        # flight.
        #: (Carat::PluginApi::Host) -> void
        def start(host)
          host.cancel_task(@task) if @task > 0
          @task = 0
          unless @listed
            @ids.clear
            @names.clear
            put(host, [READING])
          end
          response = host.list_containers
          if response.ok
            @task = response.number
          else
            note(host, response.message)
          end
        end

        # Shows the one row of a list that failed or was refused: the
        # reason as safe text, and no container to act on.
        #: (Carat::PluginApi::Host, String) -> void
        def note(host, reason)
          @ids.clear
          @names.clear
          put(host, [cut(SafeText.of(reason), REASON_CELLS)])
        end

        # Asks the host to start, stop, or restart the container of the
        # panel's row; a row of no container does nothing.
        #: (Carat::PluginApi::Host, String, Integer) -> void
        def control(host, verb, row)
          return if row < 0 || row >= @ids.length
          response = host.control_container(verb, @ids[row].to_s)
          if response.ok
            @doing[response.number] = "#{verb} #{@names[row]}"
          else
            host.message("containers: #{SafeText.of(response.message)}", true)
          end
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
              states << SafeText.of(fields[3].to_s)
            end
            at = stop + 1
          end
          name_width = widest(names)
          image_width = widest(images)
          lines = [""]
          lines.clear
          i = 0
          while i < names.length
            lines << "#{pad(names[i].to_s, name_width)}#{GAP}#{pad(images[i].to_s, image_width)}#{GAP}#{states[i]}"
            i += 1
          end
          lines << NONE if lines.empty?
          put(host, lines)
        end

        # Opens or refreshes the panel with the rows.
        #: (Carat::PluginApi::Host, Array[String]) -> void
        def put(host, lines)
          @listed = true
          opened = host.open_scratch(TITLE, panel_side(host), panel_size(host), lines, panel_keymap)
          host.message(opened.message, true) unless opened.ok || opened.message.empty?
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
          return text if text.length <= cells
          text[0, cells - 1].to_s + "…"
        end

        # The length of the longest text.
        #: (Array[String]) -> Integer
        def widest(list)
          most = 0
          i = 0
          while i < list.length
            most = list[i].to_s.length if list[i].to_s.length > most
            i += 1
          end
          most
        end

        # The text padded with spaces to the width.
        #: (String, Integer) -> String
        def pad(text, width)
          text + " " * (width - text.length)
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
