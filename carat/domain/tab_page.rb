require_relative "buffer"
require_relative "float_layer"
require_relative "layout"
require_relative "slot"
require_relative "window"

module Carat
  module Domain
    # One tab page: a window layout, the id of its current window, the
    # id of the window that was current before it, for Ctrl-W p (-1 when
    # none), the floating windows drawn over the layout, and its three
    # slots: the left and right sidebars and the bottom panel. The current
    # window is the focused float when one is, else the layout's current
    # leaf. A Struct record: mutable, with a reader and a writer per
    # member.
    class TabPage < Struct.new(:layout, :current, :previous, :floats, :left_slot, :right_slot, :panel_slot, keyword_init: true)
      # @rbs @layout: Layout
      # @rbs @current: Integer
      # @rbs @previous: Integer
      # @rbs @floats: FloatLayer
      # @rbs @left_slot: Slot
      # @rbs @right_slot: Slot
      # @rbs @panel_slot: Slot

      SLOT_COUNT = 3

      #: (window: Window) -> void
      def initialize(window:)
        super(layout: Layout.new(window: window), current: 0, previous: -1, floats: FloatLayer.new, left_slot: Slot.new(side: :left), right_slot: Slot.new(side: :right), panel_slot: Slot.new(side: :bottom))
      end

      #: () -> Window
      def window
        return floats.focused if floats.focused?
        layout.window_at(current)
      end

      # The layout's current window, under a focused float.
      #: () -> Window
      def layout_window
        layout.window_at(current)
      end

      #: () -> Integer
      def window_count
        layout.leaf_count
      end

      # The layout's windows showing a buffer that is not a scratch
      # buffer, slot and plugin windows left out; walks the node table, so
      # nothing is allocated.
      #: () -> Integer
      def file_window_count
        count = 0
        id = 0
        while id < layout.node_count
          count += 1 if layout.node(id).leaf? && !layout.window_at(id).buffer.scratch?
          id += 1
        end
        count
      end

      # Whether the tab page holds one file window beside side windows: the
      # layout has other windows, and the one window that shows a buffer
      # that is not a scratch buffer is the only such.
      #: () -> bool
      def lone_file_window?
        file_window_count == 1 && layout.leaf_count > 1
      end

      # Whether the file windows show a winbar under the breadcrumbs mode
      # (Options::BREADCRUMBS) with the windows the tab page shows now.
      #: (String) -> bool
      def winbar?(mode)
        winbar_with?(mode, file_window_count)
      end

      # Whether the file windows show a winbar under the breadcrumbs mode
      # with that many file windows: never, always, or with two or more
      # (auto). The one place the modes are compared.
      #: (String, Integer) -> bool
      def winbar_with?(mode, count)
        return false if mode == "never"
        return true if mode == "always"
        count > 1
      end

      # The slot at a side: :left, :right, or :bottom.
      #: (Symbol) -> Slot
      def slot(side)
        return left_slot if side == :left
        return right_slot if side == :right
        panel_slot
      end

      # The slot at index 0 (left), 1 (right), or 2 (the panel), for walks
      # over the SLOT_COUNT slots.
      #: (Integer) -> Slot
      def slot_at(index)
        return left_slot if index == 0
        return right_slot if index == 1
        panel_slot
      end

      # Whether a hidden slot keeps a window over the buffer.
      #: (Buffer) -> bool
      def keeps?(target)
        left_slot.keeps?(target) || right_slot.keeps?(target) || panel_slot.keeps?(target)
      end

      # Makes the leaf id current, remembering the one it replaces, and
      # leaves a focused float.
      #: (Integer) -> void
      def focus(id)
        floats.leave
        return if id == current
        self.previous = current
        self.current = id
      end

      # Whether the leaf id holds a side window: the window of a shown
      # slot, a sidebar or the panel showing a plugin's view. A window
      # merely showing a scratch buffer, such as a reading view, is not
      # one. The window's identity is checked first, so the slot's walk
      # runs only for its own window; nothing is allocated.
      #: (Integer) -> bool
      def side_window?(id)
        target = layout.window_at(id)
        i = 0
        while i < SLOT_COUNT
          held = slot_at(i)
          return true if held.occupied? && held.view_window.equal?(target) && held.shown?(layout)
          i += 1
        end
        false
      end

      # The leaf of the window a side window edits files in: the
      # previously used window when it shows an editing buffer (Buffer#editing?:
      # a file's, or a tabbed scratch buffer such as a container's logs),
      # otherwise the first such window in layout order, -1 when none does.
      #: () -> Integer
      def editing_leaf
        return previous if previous? && layout.window_at(previous).buffer.editing?
        ids = layout.leaves
        i = 0
        while i < ids.length
          return ids[i] if layout.window_at(ids[i]).buffer.editing?
          i += 1
        end
        -1
      end

      # Whether the previously used window still exists.
      #: () -> bool
      def previous?
        previous >= 0 && previous < layout.nodes.length && layout.node(previous).leaf?
      end
    end
  end
end
