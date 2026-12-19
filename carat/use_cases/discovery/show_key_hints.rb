require_relative "../../domain/editor_state"
require_relative "../../domain/input_state"
require_relative "../../domain/mode"
require_relative "../../domain/keymap"
require_relative "../../domain/keymap_node"
require_relative "../../domain/key_notation"
require_relative "../../domain/key_hints"
require_relative "../../domain/display_width"
require_relative "../../domain/buffer"
require_relative "../../domain/window"
require_relative "../../domain/float_spec"
require_relative "../../domain/float_window"
require_relative "../../domain/highlight"
require_relative "../../domain/syntax_line"
require_relative "../../domain/key"
require_relative "../actions/action_table"
require_relative "../plugins/plugin_host"
require_relative "../windows/open_float"
require_relative "hide_key_hints"

module Carat
  module UseCases
    # Shows the key hints once a waiting prefix has waited keyhints.delay:
    # in a mode the grammar reads (Mode.grammar?), when the pending keys
    # lead to a node of the mode's keymap with children, a bordered float
    # titled on the left with the keys as the screen draws them (`␣` for
    # a space, `^W` for Ctrl-W) and the prefix's group name lists each
    # child's key and what it does (the action's description, its
    # plugin's for a plugin action, the keys a remap replays, or, for a
    # prefix, a plus and its group name, else the first segment every
    # action under it shares, else "group"; the prefix's text in
    # PmenuMatch, the accent, clay under carat-dark and carat-light), in
    # four columns (three under 100 screen columns) of floor((cols - 4) /
    # n) cells, each key right-aligned in the widest key of its column and
    # each label cut to its column, as a panel docked across the bottom of
    # the editor above the status bar, with
    # `⌫ back  Esc close` in its bottom border. A hints float already
    # shown is closed first through HideKeyHints, which also closes it on
    # the next key. The same dock opens through call with own set
    # (hints.window) over the root of the focused buffer's own keymap in
    # normal mode, titled with the buffer's title and with `Esc close` in its
    # border, listing the first key of each action and none for hints.window
    # itself; a buffer with no keymap of its own opens none and call returns
    # the message that says so, "" in every other case. In a container's log
    # buffer the keys carry the labels of LOG_LABELS (Follow, Search, Close), and
    # a prefix key lists its keys as the pairs they are (]e, [w).
    class ShowKeyHints
      Z = 950
      GAP = 2
      COLUMNS = 4
      NARROW_COLUMNS = 3
      WIDE = 100
      MIN_COLUMN = 16
      UNNAMED = "group"
      FOOTER = "⌫ back  Esc close"
      WINDOW_FOOTER = "Esc close"
      WINDOW_ACTION = "hints.window"
      NO_KEYS = "No keys of its own here"
      LOG_ACTIONS = ["cursor.buffer_end", "search.forward", "search.next", "search.previous", "search.token_forward", "search.token_backward", "scroll.half_page_down", "scroll.half_page_up", "buffer.delete", "logs.filter", "logs.clear", "logs.next_error", "logs.previous_error", "logs.next_warning", "logs.previous_warning", "logs.open", "logs.restart", "logs.yank"]
      LOG_LABELS = ["Follow", "Search", "Next match", "Previous match", "Search token", "Search token back", "Page down", "Page up", "Close", "Filter", "Clear", "Next error", "Previous error", "Next warning", "Previous warning", "Open file:line", "Restart", "Copy record"]
      private_constant :Z, :GAP, :COLUMNS, :NARROW_COLUMNS, :WIDE, :MIN_COLUMN, :UNNAMED, :FOOTER, :WINDOW_FOOTER, :WINDOW_ACTION, :NO_KEYS, :LOG_ACTIONS, :LOG_LABELS

      # @rbs @keymap: Domain::Keymap
      # @rbs @input: Domain::InputState
      # @rbs @actions: ActionTable
      # @rbs @plugins: PluginHost
      # @rbs @hints: Domain::KeyHints
      # @rbs @open_float: OpenFloat
      # @rbs @hide_key_hints: HideKeyHints

      #: (keymap: Domain::Keymap, input: Domain::InputState, actions: ActionTable, plugins: PluginHost, hints: Domain::KeyHints, open_float: OpenFloat, hide_key_hints: HideKeyHints) -> void
      def initialize(keymap:, input:, actions:, plugins:, hints:, open_float:, hide_key_hints:)
        @keymap = keymap
        @input = input
        @actions = actions
        @plugins = plugins
        @hints = hints
        @open_float = open_float
        @hide_key_hints = hide_key_hints
      end

      #: (Domain::EditorState, bool) -> String
      def call(state, own)
        @hide_key_hints.call(state)
        return own_keys(state) if own
        mode = state.mode
        return "" unless Domain::Mode.grammar?(mode)
        keys = @input.pending_keys
        return "" if keys.empty?
        node = @keymap.node_at(mode, keys)
        return "" if node.leaf?
        marks = Array.new(0, 0)
        texts = []
        labels = []
        entries(mode, keys, node, texts, labels, marks)
        name = title(keys)
        group = @keymap.group_of(mode, keys)
        name = "#{name} #{group}" unless group.empty?
        open(state, name, texts, labels, marks)
        ""
      end

      private

      # Opens the dock over the root of the focused buffer's own keymap in
      # normal mode, titled with the buffer's title, and returns "" or, for
      # a buffer with no keys of its own, the message that says so.
      #: (Domain::EditorState) -> String
      def own_keys(state)
        local = state.buffer.keymap
        return NO_KEYS if local.nil?
        none = Array.new(0, 0)
        node = local.node_at(Domain::Mode::NORMAL, none)
        return NO_KEYS if node.leaf?
        marks = Array.new(0, 0)
        texts = []
        labels = []
        own_entries(local, node, texts, labels, marks, state.buffer.logged)
        open(state, state.buffer.title, texts, labels, marks)
        floats = state.tab.floats
        at = floats.index_of(@hints.float_id)
        floats.at(at).footer = String.new(WINDOW_FOOTER) if at >= 0
        ""
      end

      # The key as the screen draws it and the meaning of each child of
      # the node the keys lead to, in the order bound, into texts and
      # labels; marks gets, per entry, 1 for a prefix and 0 for an action.
      #: (Symbol, Array[Integer], Domain::KeymapNode, Array[String], Array[String], Array[Integer]) -> void
      def entries(mode, keys, node, texts, labels, marks)
        children = node.child_keys
        i = 0
        while i < children.length
          code = children[i].to_i
          child = node.child_named(children[i])
          texts << key_text(code)
          labels << meaning(child, @keymap.group_of(mode, keys + [code]))
          marks << (child.leaf? ? 0 : 1)
          i += 1
        end
      end

      # Like entries over the root of a buffer's own keymap, a key whose
      # action an earlier key of the node already binds, and the key of
      # hints.window, left out.
      #: (Domain::Keymap, Domain::KeymapNode, Array[String], Array[String], Array[Integer], bool) -> void
      def own_entries(local, node, texts, labels, marks, logs)
        children = node.child_keys
        seen = Array.new(0, "")
        none = Array.new(0, 0)
        i = 0
        while i < children.length
          code = children[i].to_i
          child = node.child_named(children[i])
          if logs && !child.leaf?
            log_pairs(code, child, texts, labels, marks)
            i += 1
            next
          end
          name = child.leaf? ? child.value.to_s : ""
          unless !name.empty? && (name == WINDOW_ACTION || seen.include?(name))
            texts << key_text(code)
            label = meaning(child, local.group_of(Domain::Mode::NORMAL, none + [code]))
            label = log_label(name, label) if logs
            labels << label
            marks << (child.leaf? ? 0 : 1)
          end
          seen << name unless name.empty?
          i += 1
        end
      end

      # The keys of a log window that start with a prefix key, as the two
      # keys they are (]e, not a group), each with its short label.
      #: (Integer, Domain::KeymapNode, Array[String], Array[String], Array[Integer]) -> void
      def log_pairs(code, node, texts, labels, marks)
        seconds = node.child_keys
        j = 0
        while j < seconds.length
          second = node.child_named(seconds[j])
          if second.leaf?
            texts << (key_text(code) + key_text(seconds[j].to_i))
            labels << log_label(second.value.to_s, second.value.to_s)
            marks << 0
          end
          j += 1
        end
      end

      # The short label of a log window's key, plain for an action it has
      # none for.
      #: (String, String) -> String
      def log_label(name, plain)
        i = 0
        while i < LOG_ACTIONS.length
          return LOG_LABELS[i].to_s if LOG_ACTIONS[i] == name
          i += 1
        end
        plain
      end

      # How the screen draws a key: `␣` for the space, `⏎` for Enter, `^W`
      # for a control key, else its notation.
      #: (Integer) -> String
      def key_text(code)
        return "␣" if code == Domain::Key::SPACE
        return "⏎" if code == Domain::Key::CR
        Domain::KeyNotation.caret(code)
      end

      # What a child means: a plus and its group name, the segment its
      # actions share, or UNNAMED when it is a prefix, else its action's
      # description or its keys.
      #: (Domain::KeymapNode, String) -> String
      def meaning(child, group)
        unless child.leaf?
          return "+#{group}" unless group.empty?
          shared = segment(child)
          return shared.empty? ? "+#{UNNAMED}" : "+#{shared}"
        end
        value = child.value
        return "" if value.nil?
        return value unless Domain::Keymap.action_name?(value)
        text = @actions.describe(value)
        text = @plugins.describe(value) if text.empty?
        text.empty? ? value : text
      end

      # The first dotted segment every action bound under node shares, ""
      # when they share none or a key sequence is bound under it.
      #: (Domain::KeymapNode) -> String
      def segment(node)
        heads = []
        collect_heads(node, heads)
        return "" if heads.empty?
        first = heads[0].to_s
        i = 1
        while i < heads.length
          return "" unless heads[i] == first
          i += 1
        end
        first
      end

      # Adds to heads the first segment of the action bound at node and
      # under it, "" for a key sequence.
      #: (Domain::KeymapNode, Array[String]) -> void
      def collect_heads(node, heads)
        value = node.value
        unless value.nil?
          dot = value.index(".")
          heads << (Domain::Keymap.action_name?(value) && !dot.nil? ? value[0, dot].to_s : "")
        end
        keys = node.child_keys
        i = 0
        while i < keys.length
          collect_heads(node.child_named(keys[i]), heads)
          i += 1
        end
      end

      #: (Array[Integer]) -> String
      def title(keys)
        text = +""
        i = 0
        while i < keys.length
          text << key_text(keys[i])
          i += 1
        end
        text
      end

      # Lays the entries out in COLUMNS columns (NARROW_COLUMNS under 100
      # screen columns, fewer when a column would hold less than
      # MIN_COLUMN cells) of floor((room + 2) / n) cells, the entries of
      # a column running down it, in fewer rows than the room above the
      # message row, less the float margin and the border, leaves, an
      # entry that does not fit left out, and opens the float as a panel
      # docked across the bottom of the editor above the status bar
      # (FloatWindow#centered with the whole text room as its width, so it
      # stays docked after a resize), its footer the keys that leave; a
      # screen with no text column left opens none.
      #: (Domain::EditorState, String, Array[String], Array[String], Array[Integer]) -> void
      def open(state, title, texts, labels, marks)
        room = state.screen_rows - 3 - 2 * Domain::FloatWindow::MARGIN
        return if room < 1 || state.screen_cols < 6
        limit = Domain::FloatWindow.text_room(state.screen_cols, state.options.winborder)
        return if limit < 1
        grid = state.screen_cols < WIDE ? NARROW_COLUMNS : COLUMNS
        slot = (limit + GAP) / grid
        while grid > 1 && slot < MIN_COLUMN
          grid -= 1
          slot = (limit + GAP) / grid
        end
        height = (texts.length + grid - 1) / grid
        height = room if height > room
        columns = (texts.length + height - 1) / height
        columns = grid if columns > grid
        widths = Array.new(0, 0)
        c = 0
        while c < columns
          widest = 0
          i = c * height
          while i < texts.length && i < (c + 1) * height
            w = Domain::DisplayWidth.text_width(texts[i], 0)
            widest = w if w > widest
            i += 1
          end
          widths << widest
          c += 1
        end
        spans = Array.new(0, 0)
        lines = layout(texts, labels, marks, height, columns, slot, widths, spans)
        spec = Domain::FloatSpec.new(anchor: "editor", row: state.screen_rows, col: 0, height: height, width: limit, border: true, title: title, z: Z)
        buffer = Domain::Buffer.new(lines: lines, path: nil, line_ending: "\n")
        buffer.owner = Domain::KeyHints::OWNER
        buffer.styles = styles(lines, spans)
        float = Domain::FloatWindow.new(window: Domain::Window.new(buffer: buffer), spec: spec)
        float.centered = true
        float.footer = String.new(FOOTER)
        @hints.float_id = float.id if @open_float.call(state, float, false).ok
      end

      # The rows of the float: entry r of each column side by side, each
      # column starting at its slot's cell, its key right-aligned in the
      # widest key of the column, two cells, then the label, cut to the
      # slot less the key and four cells, so two stay free before the next
      # column, a cut label ending in a dim `…`; spans gets a (row,
      # column, length, group) quadruple per prefix, its label in
      # PmenuMatch, and per cut label, its mark in PmenuExtra.
      #: (Array[String], Array[String], Array[Integer], Integer, Integer, Integer, Array[Integer], Array[Integer]) -> Array[String]
      def layout(texts, labels, marks, height, columns, slot, widths, spans)
        lines = []
        r = 0
        while r < height
          line = +""
          c = 0
          while c < columns
            at = c * height + r
            if at < texts.length
              used = Domain::DisplayWidth.text_width(line, 0)
              target = c * slot
              line << " " * (target - used) if target > used
              pad = widths[c] - Domain::DisplayWidth.text_width(texts[at], 0)
              line << " " * pad if pad > 0
              line << texts[at]
              line << "  "
              fit = slot - widths[c] - GAP - GAP
              fit = 1 if fit < 1
              label = labels[at]
              from = line.length
              if Domain::DisplayWidth.text_width(label, 0) > fit
                kept = Domain::DisplayWidth.cut(label, fit - 1).rstrip
                line << kept
                line << "…"
                if marks[at] == 1 && kept.length > 0
                  spans << r
                  spans << from
                  spans << kept.length
                  spans << Domain::Highlight::POPUP_MENU_MATCH
                end
                spans << r
                spans << from + kept.length
                spans << 1
                spans << Domain::Highlight::POPUP_MENU_EXTRA
              else
                line << label
                if marks[at] == 1 && label.length > 0
                  spans << r
                  spans << from
                  spans << label.length
                  spans << Domain::Highlight::POPUP_MENU_MATCH
                end
              end
            end
            c += 1
          end
          lines << line
          r += 1
        end
        lines
      end

      # The style of each line: the tokens of the spans of its row.
      #: (Array[String], Array[Integer]) -> Domain::SyntaxLines
      def styles(lines, spans)
        out = Domain::SyntaxLines.new
        r = 0
        while r < lines.length
          tokens = Array.new(0, 0)
          i = 0
          while i + 3 < spans.length
            if spans[i] == r
              tokens << spans[i + 1]
              tokens << spans[i + 2]
              tokens << spans[i + 3]
            end
            i += 4
          end
          out.add(Domain::SyntaxLine.new(text: lines[r], start: 0, tokens: tokens, end_state: 0))
          r += 1
        end
        out
      end
    end
  end
end
