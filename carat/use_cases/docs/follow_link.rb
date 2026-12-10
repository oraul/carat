require_relative "../../plugin_api"
require_relative "../../domain/editor_state"
require_relative "../../domain/buffer"
require_relative "../../domain/buffer_list"
require_relative "../../domain/link_target"
require_relative "../../domain/path_policy"
require_relative "../../domain/window"
require_relative "../../ports/file_port"
require_relative "../outcome"
require_relative "../files/open_file"
require_relative "../files/probe_path"
require_relative "../files/resolve_inside"
require_relative "land_on_heading"
require_relative "toggle_reading"

module Carat
  module UseCases
    # <CR> and gd of a reading view (docs.follow_link): follows the link
    # under the cursor, on any cell of its text. The position left joins the
    # window's jump list, so <C-o> comes back to it. A footnote's mark puts
    # the cursor on its note. For a link, a target with a scheme is external
    # and only shown by the status bar, never opened; a target with no path
    # names a heading of the view; any other path is resolved against the
    # directory of the Markdown file the view shows, shown in a dim message
    # and never opened when it lies outside the working directory (also once
    # its links are resolved: ResolveInside), and named in a dim "No such
    # file" when the file is not there. A Markdown file opens in its own
    # reading view, any other file as source (OpenFile); the view left is
    # kept in the buffer list while no window shows it, at most
    # BufferList::KEPT_LIMIT such views, the oldest let go. A #anchor puts the
    # cursor on the heading whose GitHub-style slug it matches (LinkTarget),
    # the heading landing on the window's third row (LandOnHeading); the
    # headings of one slug are named slug, slug-1, slug-2 in order.
    class FollowLink
      NOT_READING = "Not a reading view"
      private_constant :NOT_READING

      attr_reader :buffers #: Domain::BufferList
      attr_reader :files #: Ports::FilePort
      attr_reader :probe_path #: ProbePath
      attr_reader :open_file #: OpenFile
      attr_reader :resolve_inside #: ResolveInside
      attr_reader :toggle_reading #: ToggleReading
      attr_reader :land_on_heading #: LandOnHeading

      #: (buffers: Domain::BufferList, files: Ports::FilePort, probe_path: ProbePath, open_file: OpenFile, resolve_inside: ResolveInside, toggle_reading: ToggleReading, land_on_heading: LandOnHeading) -> void
      def initialize(buffers:, files:, probe_path:, open_file:, resolve_inside:, toggle_reading:, land_on_heading:)
        @buffers = buffers
        @files = files
        @probe_path = probe_path
        @open_file = open_file
        @resolve_inside = resolve_inside
        @toggle_reading = toggle_reading
        @land_on_heading = land_on_heading
      end

      #: (Domain::EditorState) -> Outcome
      def call(state)
        window = state.window
        view = window.buffer
        return Outcome.failure(NOT_READING) unless view.reading?
        links = view.links
        at = links.at(window.cursor.row, window.cursor.col)
        return Outcome.none if at < 0
        kind = links.kind(at)
        return note(window, view, kind) if kind > 0
        return Outcome.none if kind < 0
        follow(state, window, view, links.target(at))
      end

      private

      # Puts the cursor on the note numbered n, the position left in the
      # jump list.
      #: (Domain::Window, Domain::Buffer, Integer) -> Outcome
      def note(window, view, number)
        row = view.links.note_row(number)
        return Outcome.none if row < 0
        window.jumps.push(view.id, window.cursor.row, window.cursor.col)
        window.cursor.move_to(row, 0)
        Outcome.none
      end

      #: (Domain::EditorState, Domain::Window, Domain::Buffer, String) -> Outcome
      def follow(state, window, view, target)
        return Outcome.none if Domain::LinkTarget.external?(target)
        path = Domain::LinkTarget.path(target)
        anchor = Domain::LinkTarget.anchor(target)
        return go_anchor(window, view, anchor, true) if path.empty?
        cwd = @files.cwd
        shown = view.title
        shown = shown.byteslice(Domain::Buffer::READING_TITLE.bytesize, shown.bytesize - Domain::Buffer::READING_TITLE.bytesize).to_s
        file = PluginApi::Paths.absolute(cwd, PluginApi::Paths.join(PluginApi::Paths.dirname(shown), path))
        return outside(target) unless Domain::PathPolicy.inside?(cwd, file)
        return Outcome.success("No such file: #{target}") unless @probe_path.call(file).exists
        return outside(target) unless @resolve_inside.call(cwd, file, file).ok
        return go_anchor(window, view, anchor, true) if file == PluginApi::Paths.absolute(cwd, shown)
        open(state, view, Domain::PathPolicy.shown(cwd, file), anchor)
      end

      # Opens the file, as a reading view when it is a Markdown file, and
      # goes to the heading the anchor names.
      #: (Domain::EditorState, Domain::Buffer, String, String) -> Outcome
      def open(state, view, name, anchor)
        view.kept = true
        outcome = @open_file.call(state, name)
        unless outcome.ok
          view.kept = false
          return outcome
        end
        @buffers.trim_kept
        return outcome unless markdown?(name)
        toggled = @toggle_reading.call(state)
        return toggled unless toggled.ok
        return Outcome.none if anchor.empty?
        go_anchor(state.window, state.window.buffer, anchor, false)
      end

      # Puts the cursor on the heading of the view the anchor names, the
      # position left pushed first when push is set; nothing for no anchor.
      #: (Domain::Window, Domain::Buffer, String, bool) -> Outcome
      def go_anchor(window, view, anchor, push)
        return Outcome.none if anchor.empty?
        row = heading_row(view, anchor.downcase)
        return Outcome.success("No such heading: ##{anchor}") if row < 0
        window.jumps.push(view.id, window.cursor.row, window.cursor.col) if push
        @land_on_heading.call(window, row)
        Outcome.none
      end

      # The row of the heading whose slug is the anchor (lowercased), -1
      # for none: a slug seen before takes -1, -2, and on.
      #: (Domain::Buffer, String) -> Integer
      def heading_row(view, anchor)
        slugs = [""]
        slugs.clear
        row = 0
        while row < view.levels.length
          if view.levels[row] > 0
            base = Domain::LinkTarget.slug(heading_text(view, row))
            seen = 0
            i = 0
            while i < slugs.length
              seen += 1 if slugs[i] == base
              i += 1
            end
            slugs << base
            return row if (seen == 0 ? base : "#{base}-#{seen}") == anchor
          end
          row += 1
        end
        -1
      end

      # The text of the heading that starts at row: its first row and the
      # rows its wrap went on to.
      #: (Domain::Buffer, Integer) -> String
      def heading_text(view, row)
        text = view.outline[row].to_s
        r = row + 1
        while r < view.line_count && r < view.levels.length && view.levels[r] == 0 && view.sources[r] == view.sources[row] && !view.line(r).empty?
          text = text + " " + view.line(r).strip
          r += 1
        end
        text
      end

      #: (String) -> Outcome
      def outside(target)
        Outcome.success("Outside the project: #{target}")
      end

      # Whether the path names a Markdown file by its extension.
      #: (String) -> bool
      def markdown?(path)
        lower = Domain::Utf8.lower(path)
        lower.end_with?(".md") || lower.end_with?(".markdown")
      end
    end
  end
end
