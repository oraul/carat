require_relative "../../plugin_api"
require_relative "matcher"
require_relative "grep"
require_relative "safe_text"
require_relative "wrap"

module Carat
  module Plugins
    module Finder
      # The file finder: opened by its action, it lists the files
      # below the working directory once (the ignore option's names left
      # out, links that leave the project skipped), opens a live prompt on
      # the command line, and after every change of the typed text filters
      # the list again through Matcher, best match first, in a bordered
      # float titled with the counts, its first row the query, the prompt
      # and the typed text, where the cursor stands (the command line stays
      # blank; the same form as the command palette's), the highlighted row drawn as a
      # selected list row (the accent bar, the selection fill, a bold
      # label); a screen of PREVIEW_COLUMNS or more also previews the
      # highlighted file in a second float. Enter opens the file in the
      # editing window (it arrives as the prompt's answer, and with no
      # match the prompt opens again on the same text); the prompt's own
      # keys move the highlight and open it in a split, a vertical split,
      # or as a tab; Esc closes it. Each change closes the floats and
      # opens them again, as the command palette does.
      # The grep picker (plugin.finder.grep) is the same picker over the
      # lines of the files: Grep reads them once, after the first frame, as
      # a task of the host a slice of files at a time (SLICE_WAIT) with the
      # rows growing as they arrive, each row
      # is a line, Enter opens the file at its line and column, and a wide
      # screen previews the highlighted row's file around its line, from the
      # text Grep read when it opened.
      # The buffer picker (plugin.finder.buffers) and the recent files
      # picker (plugin.finder.recent) are the same picker over the host's
      # listed file buffers and its recent files, most recent first. The
      # resume (plugin.finder.resume) opens the last picker closed again
      # with its typed text, its list read again, and its highlight.
      # plugin.finder.word opens the grep picker on the word under the
      # cursor; the prompt's switch key (plugin.finder.switch) closes the
      # picker and opens the file picker, or the grep picker from any other,
      # on the same typed text.
      class Plugin < Carat::PluginApi::Plugin
        NAME = "finder"
        PROMPT_ID = "find"
        PROMPT = "> "
        QUERY_ROWS = 1
        TITLE = "Files"
        EMPTY = "No matches  Esc close"
        MARK = "▎ "
        SPACE = "  "
        MARK_GROUP = "PmenuMarkSel"
        LABEL_GROUP = "PmenuLabelSel"
        MATCH_GROUP = "PmenuMatch"
        EXTRA_GROUP = "PmenuExtra"
        PREVIEW_COLUMNS = 100
        BOX_SPAN = 100_000
        # The list's least text width beside a preview: its mark and 34
        # path cells, which the keys in its bottom border need, since the
        # joint cannot stand left of the column after them.
        LIST_FLOOR = 36
        # The preview's least text cells beside a list as wide as its
        # paths, where the screen has them, and the two cells before its
        # text in its window, the mark column and its space.
        PREVIEW_LEAST = 80
        PREVIEW_PAD = 2
        # The cell the depth step takes at 24 bits and 256 colors, which the
        # split always counts, so the joint is the same at every depth; the
        # boxes themselves reserve the step the host answers (FloatFrame#step),
        # none where it is not drawn.
        STEP = 1
        Z = 900
        OPEN = "plugin.finder.open"
        GREP = "plugin.finder.grep"
        GREP_TITLE = "Grep"
        BUFFERS = "plugin.finder.buffers"
        RECENT = "plugin.finder.recent"
        RESUME = "plugin.finder.resume"
        WORD = "plugin.finder.word"
        SWITCH = "plugin.finder.switch"
        SLICE_WAIT = "1"
        BUFFERS_TITLE = "Buffers"
        RECENT_TITLE = "Recent"
        NOTHING_TO_RESUME = "No search to resume"
        HINT = "Type to search the files' lines"
        FOOTER = "⏎ open  ^s split  ^v vsplit  ^t tab"
        # The paging keys: in the preview's bottom border where there is a
        # preview, else after the list's keys, 2 cells apart, from this
        # many columns, where the whole line fits; narrower, they drop first.
        PAGE_KEYS = "^d ^u page"
        FOOTER_PAGED = "⏎ open  ^s split  ^v vsplit  ^t tab  ^d ^u page"
        PAGE_COLUMNS = 64
        KEYS = [
          "keymap.cmdline <C-n> plugin.finder.next",
          "keymap.cmdline <Down> plugin.finder.next",
          "keymap.cmdline <C-p> plugin.finder.previous",
          "keymap.cmdline <Up> plugin.finder.previous",
          "keymap.cmdline <C-x> plugin.finder.open_split",
          "keymap.cmdline <C-s> plugin.finder.open_split",
          "keymap.cmdline <C-v> plugin.finder.open_vsplit",
          "keymap.cmdline <C-t> plugin.finder.open_tab",
          "keymap.cmdline <C-d> plugin.finder.page_down",
          "keymap.cmdline <C-u> plugin.finder.page_up",
          "keymap.cmdline <C-g> plugin.finder.switch"
        ]

        # @rbs @host: Carat::PluginApi::Host?
        # @rbs @open: bool
        # @rbs @root: String
        # @rbs @source: Symbol
        # @rbs @query: String
        # @rbs @last_source: Symbol
        # @rbs @last_query: String
        # @rbs @last_selected: Integer
        # @rbs @index: Grep
        # @rbs @load_task: Integer
        # @rbs @paths: Array[String]
        # @rbs @spaced: Array[String]
        # @rbs @cuts: Array[Integer]
        # @rbs @spaced_width: Integer
        # @rbs @marked_at: Integer
        # @rbs @marked_text: String
        # @rbs @matches: Array[Integer]
        # @rbs @selected: Integer
        # @rbs @top: Integer
        # @rbs @body: Integer
        # @rbs @list_float: Integer
        # @rbs @prompt_float: Integer
        # @rbs @footer_float: Integer
        # @rbs @footer_text: String
        # @rbs @page_float: Integer
        # @rbs @preview_float: Integer
        # @rbs @list_box: Integer
        # @rbs @preview_box: Integer
        # @rbs @preview_line: Integer
        # @rbs @rows: Integer
        # @rbs @cols: Integer
        # @rbs @list_width: Integer
        # @rbs @widest: Integer
        # @rbs @styled: bool
        # @rbs @matched: bool
        # @rbs @match_group: Integer
        # @rbs @dimmed: bool
        # @rbs @extra_group: Integer
        # @rbs @mark_group: Integer
        # @rbs @label_group: Integer

        #: () -> void
        def initialize
          @host = nil
          @source = :files
          @query = ""
          @last_source = :none
          @last_query = ""
          @last_selected = 0
          @index = Grep.new
          @load_task = 0
          @open = false
          @root = ""
          @paths = Grep.no_strings
          @spaced = Grep.no_strings
          @cuts = Grep.no_ints
          @spaced_width = -1
          @marked_at = -1
          @marked_text = ""
          @matches = []
          @selected = 0
          @top = 0
          @body = 1
          @list_float = 0
          @prompt_float = 0
          @footer_float = 0
          @footer_text = ""
          @page_float = 0
          @preview_float = 0
          @list_box = -1
          @preview_box = -1
          @preview_line = -1
          @rows = 24
          @cols = 80
          @list_width = 1
          @widest = 0
          @styled = false
          @matched = false
          @match_group = 0
          @dimmed = false
          @extra_group = 0
          @mark_group = 0
          @label_group = 0
        end

        # Returns the manifest.
        #: () -> Carat::PluginApi::Manifest
        def manifest
          Carat::PluginApi::Manifest.new(
            name: NAME,
            version: "0.1.0",
            api_version: Carat::PluginApi::VERSION,
            actions: {
              "plugin.finder.open" => "Find a file of the project by a substring or initials match of its path",
              "plugin.finder.grep" => "Find a line in the files of the project by the words of its text, and open the file there",
              "plugin.finder.buffers" => "Find an open buffer by a substring or initials match of its path",
              "plugin.finder.recent" => "Find a recently opened file, most recent first, by a substring or initials match of its path",
              "plugin.finder.resume" => "Open the last finder search again with its text and highlight",
              "plugin.finder.word" => "Find a line in the files of the project by the word under the cursor, an empty search when the cursor is on no word",
              "plugin.finder.next" => "Highlight the next file in the finder",
              "plugin.finder.previous" => "Highlight the previous file in the finder",
              "plugin.finder.page_down" => "Highlight the match half a page of the finder's list down, the list scrolling with it",
              "plugin.finder.page_up" => "Highlight the match half a page of the finder's list up, the list scrolling with it",
              "plugin.finder.open_split" => "Open the highlighted file in a horizontal split",
              "plugin.finder.open_vsplit" => "Open the highlighted file in a vertical split",
              "plugin.finder.open_tab" => "Open the highlighted file as a tab: a buffer tab under option.gt buffers, a tab page under option.gt tabpages",
              "plugin.finder.switch" => "Switch the finder between the file picker and the grep picker, keeping the typed text"
            },
            commands: {},
            bindings: ["keymap.normal <leader>ff plugin.finder.open", "keymap.normal <leader>fg plugin.finder.grep", "keymap.normal <C-p> plugin.finder.open", "keymap.normal <leader>fb plugin.finder.buffers", "keymap.normal <leader>fr plugin.finder.recent", "keymap.normal <leader>fR plugin.finder.resume", "keymap.normal <leader>fw plugin.finder.word"],
            events: ["resize"],
            options: ["plugin.finder.ignore .git build tmp"],
            option_types: { "ignore" => "list" },
            filetypes: []
          )
        end

        #: (Carat::PluginApi::Host) -> void
        def activate(host)
          @host = host
          mark = host.syntax_group(MARK_GROUP)
          label = host.syntax_group(LABEL_GROUP)
          @styled = mark.ok && label.ok
          match = host.syntax_group(MATCH_GROUP)
          @matched = match.ok
          @match_group = match.number
          extra = host.syntax_group(EXTRA_GROUP)
          @dimmed = extra.ok
          @extra_group = extra.number
          @mark_group = mark.number
          @label_group = label.number
        end

        #: () -> void
        def deactivate
          @host = nil
        end

        # The screen size the floats are laid out in.
        #: (Carat::PluginApi::Event) -> void
        def on_event(event)
          host = @host
          return if host.nil? || event.name != "resize"
          @rows = event.row
          @cols = event.col
          refresh(host) if @open
        end

        #: (String, Carat::PluginApi::Context) -> void
        def on_action(name, context)
          host = @host
          return if host.nil?
          return open(host, :files, "", 0) if name == OPEN
          return open(host, :grep, "", 0) if name == GREP
          return open(host, :buffers, "", 0) if name == BUFFERS
          return open(host, :recent, "", 0) if name == RECENT
          return resume(host) if name == RESUME
          return open(host, :grep, word_under_cursor(host), 0) if name == WORD
          return unless @open
          case name
          when SWITCH then switch(host)
          when "plugin.finder.next" then move(host, 1)
          when "plugin.finder.previous" then move(host, -1)
          when "plugin.finder.page_down" then page(host, 1)
          when "plugin.finder.page_up" then page(host, -1)
          when "plugin.finder.open_split" then pick(host, :split)
          when "plugin.finder.open_vsplit" then pick(host, :vsplit)
          when "plugin.finder.open_tab" then pick(host, :tab)
          end
          nil
        end

        # The typed text changed: filter again from the first row.
        #: (Carat::PluginApi::Input) -> void
        def on_prompt_change(input)
          host = @host
          return if host.nil? || !@open || input.id != PROMPT_ID
          filter(input.text)
          refresh(host)
        end

        # A slice of the grep picker's files was due: reads it, lets the rows
        # grow, and asks for the next. A task the picker closed is never
        # delivered, and one of an older opening is ignored.
        #: (Carat::PluginApi::TaskResult) -> void
        def on_task(result)
          host = @host
          return if host.nil? || result.id != @load_task
          @load_task = 0
          return if !@open || !grep?
          @index.load_slice(host)
          grow(host)
          stream(host)
        end

        # Enter opens the highlighted file; a cancel opens nothing. Enter
        # with no match opens the prompt again on the typed text, the list
        # and its floats kept, so a typo costs only its correction.
        #: (Carat::PluginApi::Input) -> void
        def on_input(input)
          host = @host
          return if host.nil? || !@open || input.id != PROMPT_ID
          path = selected_path
          line = selected_line
          column = selected_column
          if !input.cancelled && path.empty? && host.live_prompt(PROMPT_ID, PROMPT, input.text, KEYS).ok
            @prompt_float = 0
            attach_prompt(host)
            return
          end
          close(host)
          return if input.cancelled || path.empty?
          open_path(host, path, :edit, line, column)
          nil
        end

        private

        # Lists the source's paths and opens the prompt on the query, the
        # highlight on the row selected or the last match; a grep also
        # reads the files' text, after the first frame, as a task.
        #: (Carat::PluginApi::Host, Symbol, String, Integer) -> void
        def open(host, source, query, selected)
          return if @open
          root = host.working_directory.text
          listing = list(host, source, root)
          unless listing.ok
            host.message(listing.message.to_s, true)
            return
          end
          opened = host.live_prompt(PROMPT_ID, PROMPT, query, KEYS)
          unless opened.ok
            host.message(opened.message.to_s, true)
            return
          end
          host.message(listing.message.to_s, false) unless listing.message.empty?
          @root = root
          @paths = listing.lines
          @widest = widest_cells(@paths)
          @source = source
          @spaced = Grep.no_strings
          @cuts = Grep.no_ints
          @spaced_width = -1
          @marked_at = -1
          @index.start(root, @paths) if grep?
          @open = true
          filter(query)
          last = @matches.length - 1
          @selected = selected > last ? last : selected
          @selected = 0 if @selected < 0
          refresh(host)
          stream(host)
        end

        # Asks the host for a task that wakes the picker for the next slice
        # of files; when the host refuses, reads what is left now.
        #: (Carat::PluginApi::Host) -> void
        def stream(host)
          return unless @index.loading?
          response = host.submit_task("sleep", [SLICE_WAIT], "grep load")
          if response.ok
            @load_task = response.number
            return
          end
          @index.load_slice(host) while @index.loading?
          grow(host)
        end

        # Searches what has arrived again under the typed text, the
        # highlight kept on its line when it is still listed and on its row
        # otherwise, and draws the rows and the counts.
        #: (Carat::PluginApi::Host) -> void
        def grow(host)
          if !@index.idle?
            kept = @matches.empty? ? -1 : @index.line_at(@matches[@selected])
            row = @selected
            filter_lines(@query)
            at = kept < 0 ? -1 : @index.row_of(kept)
            row = at if at >= 0
            row = @matches.length - 1 if row >= @matches.length
            @selected = row < 0 ? 0 : row
          end
          refresh(host)
        end

        # The word under the cursor of the current buffer, "" when the
        # cursor is on no word or the buffer cannot be read.
        #: (Carat::PluginApi::Host) -> String
        def word_under_cursor(host)
          view = host.read_buffer(0)
          return "" if !view.ok || view.row < 0 || view.row >= view.lines.length
          Matcher.word_at(view.lines[view.row], view.col)
        end

        # Closes the picker and opens the other one, the file picker from
        # the grep picker and the grep picker from any other, on the text
        # typed so far.
        #: (Carat::PluginApi::Host) -> void
        def switch(host)
          query = @query
          target = grep? ? :files : :grep
          host.close_prompt
          close(host)
          open(host, target, query, 0)
        end

        # Opens the last picker closed again with its text and highlight.
        #: (Carat::PluginApi::Host) -> void
        def resume(host)
          return if @open
          if @last_source == :none
            host.message(NOTHING_TO_RESUME, false)
            return
          end
          open(host, @last_source, @last_query, @last_selected)
        end

        # The source's listing: the files below the root, the listed file
        # buffers, or the recent files.
        #: (Carat::PluginApi::Host, Symbol, String) -> Carat::PluginApi::Response
        def list(host, source, root)
          return host.list_buffers if source == :buffers
          return host.recent_files if source == :recent
          host.list_files(root, ignored(host))
        end

        # Whether the picker searches the files' lines.
        #: () -> bool
        def grep?
          @source == :grep
        end

        #: (Carat::PluginApi::Host) -> Array[String]
        def ignored(host)
          text = host.option("ignore").text
          text.empty? ? Grep.no_strings : text.split("\n")
        end

        # Matches the query against every path, best first; every path in
        # listing order for an empty query or one of spaces only.
        #: (String) -> void
        def filter(query)
          @query = query
          @top = 0
          return filter_lines(query) if grep?
          paths = @paths
          matches = []
          @selected = 0
          if Matcher.blank?(query)
            i = 0
            while i < paths.length
              matches << i
              i += 1
            end
            @matches = matches
            return
          end
          keys = []
          i = 0
          while i < paths.length
            path = paths[i]
            score = Matcher.score(query, path)
            keys << Matcher.key(score, path.bytesize, i) if score >= 0
            i += 1
          end
          keys.sort!
          k = keys.length - 1
          while k >= 0
            matches << Matcher.index_of(keys[k])
            k -= 1
          end
          @matches = matches
          nil
        end

        # Searches the lines for the query: one row per kept line, best first.
        #: (String) -> void
        def filter_lines(query)
          @index.search(query)
          matches = []
          i = 0
          while i < @index.count
            matches << i
            i += 1
          end
          @matches = matches
          @selected = 0
        end

        #: (Carat::PluginApi::Host, Integer) -> void
        def move(host, step)
          last = @matches.length - 1
          selected = @selected + step
          selected = last if selected > last
          selected = 0 if selected < 0
          return if selected == @selected
          @selected = selected
          refresh(host)
        end

        # A page key: the highlight and the list's top move half the list's
        # rows, floor(rows / 2) and at least one, down for 1 and up for -1,
        # the highlight stopping at the first and the last match and the top
        # at 0 and at the last full page, so the highlight keeps its screen
        # row, as Vim's half-page keys keep the cursor's. A key that
        # changes nothing reads nothing.
        #: (Carat::PluginApi::Host, Integer) -> void
        def page(host, direction)
          half = @body / 2
          half = 1 if half < 1
          last = @matches.length - 1
          selected = @selected + direction * half
          selected = last if selected > last
          selected = 0 if selected < 0
          return if selected == @selected
          least = @matches.length - @body
          least = 0 if least < 0
          top = @top + direction * half
          top = least if top > least
          top = 0 if top < 0
          @selected = selected
          @top = top
          refresh(host)
        end

        # A split, vertical split, or tab key: the prompt closes without
        # an answer, then the file opens.
        #: (Carat::PluginApi::Host, Symbol) -> void
        def pick(host, how)
          path = selected_path
          line = selected_line
          column = selected_column
          host.close_prompt
          close(host)
          open_path(host, path, how, line, column) unless path.empty?
          nil
        end

        #: () -> String
        def selected_path
          return "" if @matches.empty?
          return @index.path_at(@matches[@selected]) if grep?
          @paths[@matches[@selected]]
        end

        # The line of the highlighted row to open at, 0 for a file.
        #: () -> Integer
        def selected_line
          return 0 if !grep? || @matches.empty?
          @index.number_at(@matches[@selected])
        end

        # The column of the highlighted row to open at.
        #: () -> Integer
        def selected_column
          return 0 if !grep? || @matches.empty?
          @index.column_at(@matches[@selected])
        end

        #: (Carat::PluginApi::Host) -> void
        def close(host)
          host.cancel_task(@load_task) if @load_task != 0
          @load_task = 0
          close_floats(host)
          @last_source = @source
          @last_query = @query
          @last_selected = @selected
          @open = false
          @source = :files
          @query = ""
          @index = Grep.new
          @paths = Grep.no_strings
          @spaced = Grep.no_strings
          @cuts = Grep.no_ints
          @spaced_width = -1
          @marked_at = -1
          @matches = []
          @selected = 0
          @top = 0
        end

        #: (Carat::PluginApi::Host) -> void
        def close_floats(host)
          host.close_float(@list_float) if @list_float != 0
          @list_float = 0
          @prompt_float = 0
          @footer_float = 0
          close_preview(host)
        end

        # Closes the preview float when one is open.
        #: (Carat::PluginApi::Host) -> void
        def close_preview(host)
          host.close_float(@preview_float) if @preview_float != 0
          @preview_float = 0
          @page_float = 0
          @preview_line = -1
        end

        # Shows the list float, and the preview beside it on a wide
        # screen, for the matches and the highlight, sized from the frame
        # the host answers for a bordered float: the host's margin from
        # each screen edge and the cells of the depth step (none where it is
        # not drawn), the frame as wide as the screen, the list as wide as
        # the widest path of its listing (split_width), the preview the rest,
        # its box starting in the list's last column under a drawn border,
        # so the boxes share one edge, which the painter joins with tees,
        # and in the column after it under none; the list's bottom border
        # holds the picker's keys (FOOTER). The preview float opens with wrap,
        # so a line wider than its text cells goes on further rows (the host
        # wraps it, Wrap counts the rows for the grep preview's centring).
        # A float whose box is unchanged is refilled in place, so typing
        # and moving the highlight keep the floats the finder opened; the
        # grep preview of the line it already shows is left as it is, since
        # a key that kept the highlighted line would rebuild a screen of
        # rows for the same text.
        #: (Carat::PluginApi::Host) -> void
        def refresh(host)
          cols = @cols
          box = host.float_frame(true)
          step = box.step.to_i
          height = @rows - 7 - step
          height = QUERY_ROWS + 1 if height < QUERY_ROWS + 1
          body = height - QUERY_ROWS
          @body = body
          keep_top(body)
          preview = cols >= PREVIEW_COLUMNS
          margin = box.margin
          frame = box.box_width(0)
          room = cols - 2 * margin
          left = margin
          join = box.edge
          width = room - frame - step
          width = split_width(room, frame, join) if preview
          width = 1 if width < 1
          title = grep? ? "#{GREP_TITLE} #{@index.counts}" : "#{list_title} #{@matches.length}/#{@paths.length}"
          list = float_at(left, height, width, title, false)
          list_box = box_key(list)
          @list_width = width
          rows = list_lines(body)
          rows.insert(0, PROMPT + @query)
          @list_float = show_float(host, @list_float, @list_box == list_box, list, rows)
          attach_prompt(host)
          attach_footer(host, preview ? FOOTER : (cols >= PAGE_COLUMNS ? FOOTER_PAGED : FOOTER))
          style_list(host, rows, body)
          @list_box = list_box
          unless preview
            close_preview(host)
            return
          end
          empty = @matches.empty?
          preview_title = empty ? "" : (grep? ? @index.shown_path(@matches[@selected]) : SafeText.of(selected_path))
          shown = float_at(left + width + frame - join, height, room - step - width - 2 * frame + join, preview_title, true)
          preview_box = box_key(shown)
          line = grep? && !empty ? @index.line_at(@matches[@selected]) : -1
          return if line >= 0 && @preview_float != 0 && @preview_box == preview_box && @preview_line == line
          @preview_float = show_float(host, @preview_float, @preview_box == preview_box, shown, preview_lines(host, height, shown.width.to_i - MARK.length))
          attach_page_keys(host)
          style_preview(host)
          @preview_box = preview_box
          @preview_line = line
        end

        # The text width of the list beside a preview: the widest path of
        # the listing and its mark (@widest + 2), at most what leaves the
        # preview PREVIEW_LEAST text cells and at most half of what the two
        # boxes share, one cell of it the step's (inner), never under
        # LIST_FLOOR, which wins where the most is under it. Integer
        # arithmetic on the listing read when the picker opened and the
        # screen's size, so the joint is the same on every key and at every
        # colour depth.
        #: (Integer, Integer, Integer) -> Integer
        def split_width(room, frame, join)
          inner = room - 2 * frame + join - STEP
          most = inner - PREVIEW_LEAST - PREVIEW_PAD
          half = inner / 2
          most = half if half < most
          width = @widest + MARK.length
          width = most if width > most
          width < LIST_FLOOR ? LIST_FLOOR : width
        end

        # The widest path of the listing in terminal cells, as the rows
        # show it: read once when the picker opens, never per key.
        #: (Array[String]) -> Integer
        def widest_cells(paths)
          widest = 0
          i = 0
          while i < paths.length
            cells = SafeText.cells(SafeText.of(paths[i]))
            widest = cells if cells > widest
            i += 1
          end
          widest
        end

        # Shows the typed text on the list float's first row, where the
        # cursor stands, in place of the command line; asked once for each
        # float, not at every refill, which costs a response each time.
        #: (Carat::PluginApi::Host) -> void
        def attach_prompt(host)
          return if @list_float == 0 || @prompt_float == @list_float
          @prompt_float = @list_float if host.float_prompt(@list_float).ok
        end

        # Gives the list float the keys of the picker in its bottom border,
        # asked once for each float and text (the paging keys join the text
        # where there is no preview), as the prompt is.
        #: (Carat::PluginApi::Host, String) -> void
        def attach_footer(host, text)
          return if @list_float == 0 || (@footer_float == @list_float && @footer_text == text)
          return unless host.set_float_footer(@list_float, text).ok
          @footer_float = @list_float
          @footer_text = text
        end

        # Gives the preview float the paging keys in its bottom border, at
        # the joint plus 2, asked once for each float.
        #: (Carat::PluginApi::Host) -> void
        def attach_page_keys(host)
          return if @preview_float == 0 || @page_float == @preview_float
          @page_float = @preview_float if host.set_float_footer(@preview_float, PAGE_KEYS).ok
        end

        # The list float's title word for the source.
        #: () -> String
        def list_title
          return BUFFERS_TITLE if @source == :buffers
          return RECENT_TITLE if @source == :recent
          TITLE
        end

        # Refills the float with the id with the lines and the options'
        # title when its box is the one it was shown at (same, the box key
        # built once by the caller); otherwise, or when the refill fails,
        # closes it and opens a float. Returns the id of the float showing
        # the lines, 0 when the open failed.
        #: (Carat::PluginApi::Host, Integer, bool, PluginApi::FloatOptions, Array[String]) -> Integer
        def show_float(host, id, same, options, lines)
          if id != 0
            return id if same && host.set_float_lines(id, lines, options.title.to_s).ok
            host.close_float(id)
          end
          opened = host.open_float(options, lines)
          opened.ok ? opened.window : 0
        end

        # The column, height, and width of a float's box, as one integer,
        # so comparing two boxes of a refill allocates nothing.
        #: (PluginApi::FloatOptions) -> Integer
        def box_key(options)
          (options.col.to_i * BOX_SPAN + options.height.to_i) * BOX_SPAN + options.width.to_i
        end

        # The highlighted file's preview rows: for a grep row the stored
        # lines around its line, its line marked as the list marks the
        # highlight; for a file its first rows, read from the disk, each
        # after SPACE, the empty bar column and the space, so the text
        # stands where the grep preview's text does (design section 9).
        #: (Carat::PluginApi::Host, Integer, Integer) -> Array[String]
        def preview_lines(host, height, room)
          return [SPACE + ""] if @matches.empty?
          return @index.preview(@matches[@selected], height, MARK, SPACE, room) if grep?
          read = host.read_file(PluginApi::Paths.absolute(@root, selected_path), height)
          lines = read.ok ? read.lines : [SPACE + read.message]
          return [SPACE + ""] if lines.empty?
          return lines unless read.ok
          i = 0
          while i < lines.length
            lines[i] = SPACE + lines[i]
            i += 1
          end
          lines
        end

        #: (Integer, Integer, Integer, String, bool) -> PluginApi::FloatOptions
        def float_at(col, height, width, title, wrap)
          width = 1 if width < 1
          PluginApi::FloatOptions.new(anchor: "editor", row: 2, col: col, height: height, width: width, border: true, title: title, z: Z, enter: false, wrap: wrap)
        end

        # The rows of the matches around the highlight, the highlighted
        # one marked.
        #: (Integer) -> Array[String]
        def list_lines(height)
          lines = Grep.no_strings
          matches = @matches
          if matches.empty?
            lines << SPACE + (grep? && @index.idle? ? HINT : EMPTY)
            return lines
          end
          top = @top
          r = top
          while r < top + height && r < matches.length
            lines << (grep? ? @index.row_text(matches[r], r == @selected ? MARK : SPACE, @list_width) : row_text(matches[r], r == @selected))
            r += 1
          end
          lines
        end

        # The row of the file list for the path at index: its mark, which
        # is the bar on the highlighted row, and the path as SafeText shows
        # it, cut from the left when it is wider than the list's path
        # cells. A row is built once for each path and width, and once for
        # the highlighted one, since the host copies the rows of every fill
        # and a key would build a second string for each of them.
        #: (Integer, bool) -> String
        def row_text(index, chosen)
          keep_rows
          if chosen
            if @marked_at != index
              @marked_text = MARK + shown_path(index)
              @marked_at = index
            end
            return @marked_text
          end
          text = @spaced[index]
          if text.length == 0
            text = SPACE + shown_path(index)
            @spaced[index] = text
          end
          text
        end

        # Drops the built rows and the cuts when the list's width is not
        # the one they were built for, or the paths are not the ones they
        # were made for, and makes room for a row of every path.
        #: () -> void
        def keep_rows
          return if @spaced_width == @list_width && @spaced.length == @paths.length
          @spaced = Array.new(@paths.length, "")
          @cuts = Array.new(@paths.length, -1)
          @spaced_width = @list_width
          @marked_at = -1
        end

        # The path at index as the row shows it: whole when it fits the
        # list's path cells, else the cut mark and its tail.
        #: (Integer) -> String
        def shown_path(index)
          text = SafeText.of(@paths[index])
          from = cut_at(index)
          return text if from == 0
          Grep::ELLIPSIS + text[from, text.length - from].to_s
        end

        # The characters of the path at index the row hides, counted from
        # its start: none when it fits, kept for the width the rows are
        # built for, so a key finds it without a scan.
        #: (Integer) -> Integer
        def cut_at(index)
          from = @cuts[index]
          if from < 0
            from = cut_start(SafeText.of(@paths[index]), @list_width - MARK.length)
            @cuts[index] = from
          end
          from
        end

        # The first character of the tail of the text a path column of
        # room cells shows after the cut mark: the longest tail that starts
        # at a "/" and fits the cells after the mark, else the last of them;
        # 0 for a text that fits whole. The text's cells are counted, so a
        # wide character takes its two.
        #: (String, Integer) -> Integer
        def cut_start(text, room)
          n = text.length
          plain = text.bytesize == n
          return 0 if SafeText.cells(text) <= room
          start = n
          start = (plain ? n - (room - 1) : tail_start(text, room - 1)) if room > 1
          i = start
          while i < n
            return i if plain ? text.getbyte(i).to_i == 0x2F : text[i, 1] == "/"
            i += 1
          end
          start
        end

        # The first character of the last cells cells of the text, a
        # combining mark not left first in them.
        #: (String, Integer) -> Integer
        def tail_start(text, cells)
          i = text.length
          used = 0
          while i > 0
            w = SafeText.char_cells(text[i - 1, 1].to_s.ord)
            break if used + w > cells
            used += w
            i -= 1
          end
          while i < text.length && SafeText.char_cells(text[i, 1].to_s.ord) == 0
            i += 1
          end
          i
        end

        # Keeps the index of the match on the list float's first row (the
        # list's own top) where the highlight and the rows allow: at most
        # the last full page and never past the highlight on either side, so
        # a key that keeps the highlight in the rows scrolls nothing.
        #: (Integer) -> void
        def keep_top(height)
          least = @matches.length - height
          least = 0 if least < 0
          @top = least if @top > least
          @top = 0 if @top < 0
          @top = @selected if @selected < @top
          @top = @selected - height + 1 if @selected > @top + height - 1
        end

        # Styles the list float's rows after every fill, which drops the
        # style. The highlighted row as design section 5 draws a selected
        # list row: the row in the selection fill, its mark in PmenuMarkSel
        # and its label, the text after the mark, in PmenuLabelSel; with no
        # such span, the fill alone, when the host refused either group's
        # name in activate. Every other row with its folder dim (PmenuExtra)
        # and, on every row, the letters the typed text matched in PmenuMatch
        # (PmenuMatchSel on the highlighted row), where the host resolved
        # those groups and the row's text is printable ASCII. The empty list
        # says EMPTY in PmenuExtra, dim, where the host resolved that group;
        # the grep hint is left unstyled. The sentence and the hint stand
        # after SPACE, on the list's text column like a row's text.
        #: (Carat::PluginApi::Host, Array[String], Integer) -> void
        def style_list(host, rows, height)
          return if @list_float == 0
          if @matches.empty?
            style_empty(host) unless grep? && @index.idle?
            return
          end
          top = @top
          row = @selected - top + QUERY_ROWS
          spans = Grep.no_ints
          found = Grep.no_ints
          r = 0
          while top + r < @matches.length && r < height
            style_row(spans, found, QUERY_ROWS + r, @matches[top + r], top + r == @selected, rows[QUERY_ROWS + r].length - MARK.length)
            r += 1
          end
          host.style_float(@list_float, row, spans)
          nil
        end

        # Styles the list float's one sentence, EMPTY, dim, with no row
        # highlighted; nothing when the host refused PmenuExtra.
        #: (Carat::PluginApi::Host) -> void
        def style_empty(host)
          return unless @dimmed
          host.style_float(@list_float, -1, [QUERY_ROWS, SPACE.length, EMPTY.length, @extra_group])
          nil
        end

        # Appends the spans of one row of the list at the screen row of the
        # float: for the highlighted row its mark and label, for another its
        # folder dim, then the matched letters, which found holds, one
        # list for every row of the list since a key restyles them all.
        #: (Array[Integer], Array[Integer], Integer, Integer, bool, Integer) -> void
        def style_row(spans, found, row, match, chosen, length)
          if chosen
            if @styled
              spans << row << 0 << 1 << @mark_group
              spans << row << MARK.length << length << @label_group if length > 0
            end
          end
          folder = 0
          found.clear
          if grep?
            folder = @index.folder_chars(match, @list_width)
            @index.match_columns(match, found, @list_width)
          else
            path = @paths[match]
            from = cut_at(match)
            if SafeText.plain?(path)
              folder = Matcher.name_start(path)
              Matcher.pieces(@query, path, found)
              if from > 0
                folder = 1 + (folder > from ? folder - from : 0)
                shift_pieces(found, from)
              end
            elsif from > 0
              folder = 1
            end
          end
          spans << row << MARK.length << folder << @extra_group if @dimmed && !chosen && folder > 0
          cut = grep? && @dimmed && !chosen ? @index.cut_column(match, @list_width) : -1
          spans << row << MARK.length + cut << 1 << @extra_group if cut >= 0
          return unless @matched
          k = 0
          while k + 1 < found.length
            spans << row << MARK.length + found[k] << found[k + 1] << @match_group
            k += 2
          end
        end

        # Moves the pairs of a column and a length in found left by the
        # characters a cut hides and one cell for the mark in their place:
        # a pair that starts in the hidden part keeps its visible end, from
        # the first cell after the mark, and one wholly hidden is dropped.
        #: (Array[Integer], Integer) -> void
        def shift_pieces(found, hidden)
          k = 0
          kept = 0
          while k + 1 < found.length
            column = found[k]
            length = found[k + 1]
            if column < hidden
              length -= hidden - column
              column = hidden
            end
            if length > 0
              found[kept] = column - hidden + 1
              found[kept + 1] = length
              kept += 2
            end
            k += 2
          end
          found.pop while found.length > kept
        end

        # Styles the grep preview's matched line after every fill, which
        # drops the style: its bar in PmenuMatch, the accent (clay under
        # carat-dark and carat-light) and bold on the float, the line
        # itself in NormalFloat (docs/design.md section 8: the bar alone,
        # since the preview is no list and a fill would read as a second
        # selected row). A file preview has no matched line and no style.
        #: (Carat::PluginApi::Host) -> void
        def style_preview(host)
          return if @preview_float == 0 || !grep? || !@matched || @matches.empty?
          row = @index.marked_row
          return if row < 0
          host.style_float(@preview_float, -1, [row, 0, 1, @match_group])
          nil
        end

        # Opens the path, relative to the working directory, in the
        # editing window, a split of it, or as the tab the top row shows
        # (a buffer tab or a tab page, by option.gt); with no file window
        # a tab pick opens as Enter does, so no tab page is left without
        # one; a grep row then moves the cursor to its line (1-based, 0 for
        # a file) and column. The path goes to the host as it is, never
        # inside an ex command line.
        #: (Carat::PluginApi::Host, String, Symbol, Integer, Integer) -> void
        def open_path(host, path, how, line, column)
          target = host.editing_window.window
          opened = case how
                   when :tab then target == 0 ? host.open_file(target, path) : host.open_as_tab(path)
                   when :split, :vsplit then host.open_in_split(target, path, how == :vsplit)
                   else host.open_file(target, path)
                   end
          report(host, opened)
          return unless opened.ok && line > 0
          moved = host.move_cursor(line - 1, column)
          host.message(moved.message, true) unless moved.ok
          nil
        end

        #: (Carat::PluginApi::Host, Carat::PluginApi::WindowResponse) -> void
        def report(host, response)
          host.message(response.message, true) unless response.ok
          nil
        end
      end
    end
  end
end
