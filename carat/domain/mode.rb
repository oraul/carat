module Carat
  module Domain
    # The editor modes as symbols, with the names keymap lines use.
    module Mode
      NORMAL = :normal
      INSERT = :insert
      REPLACE = :replace
      VISUAL = :visual
      VISUAL_LINE = :visual_line
      VISUAL_BLOCK = :visual_block
      OPERATOR_PENDING = :operator_pending
      CMDLINE = :cmdline
      # A keymap layer, never the editor's mode: the bindings consulted
      # first in insert mode while the completion popup shows.
      COMPLETION = :completion

      NAMES = ["normal", "insert", "replace", "visual", "visual_line", "visual_block", "operator_pending", "cmdline", "completion"]

      #: (String) -> Symbol?
      def self.from_name(name)
        case name
        when "normal" then NORMAL
        when "insert" then INSERT
        when "replace" then REPLACE
        when "visual" then VISUAL
        when "visual_line" then VISUAL_LINE
        when "visual_block" then VISUAL_BLOCK
        when "operator_pending" then OPERATOR_PENDING
        when "cmdline" then CMDLINE
        when "completion" then COMPLETION
        else nil
        end
      end

      # Symbol#name, not to_s: since Spinel 59044ad58 to_s allocates a new
      # String at each call, as CRuby's does, and the keymap looks a mode's
      # name up on every key; name answers the symbol's one interned copy.
      #: (Symbol) -> String
      def self.name_of(mode)
        mode.name
      end

      # Whether mode is one of the three visual modes.
      #: (Symbol) -> bool
      def self.visual?(mode)
        mode == VISUAL || mode == VISUAL_LINE || mode == VISUAL_BLOCK
      end

      # Whether the grammar reads keys in mode: normal, operator-pending,
      # and the three visual modes.
      #: (Symbol) -> bool
      def self.grammar?(mode)
        mode == NORMAL || mode == OPERATOR_PENDING || visual?(mode)
      end

      # The selection kind of a visual mode: :charwise, :linewise,
      # :blockwise, or :none for any other mode.
      #: (Symbol) -> Symbol
      def self.visual_kind(mode)
        case mode
        when VISUAL then :charwise
        when VISUAL_LINE then :linewise
        when VISUAL_BLOCK then :blockwise
        else :none
        end
      end

      # The visual mode of a selection kind; normal mode for :none.
      #: (Symbol) -> Symbol
      def self.for_kind(kind)
        case kind
        when :charwise then VISUAL
        when :linewise then VISUAL_LINE
        when :blockwise then VISUAL_BLOCK
        else NORMAL
        end
      end
    end
  end
end
