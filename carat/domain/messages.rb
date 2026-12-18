require_relative "command_grammar"
require_relative "control_text"
require_relative "key_notation"

module Carat
  module Domain
    # The editor's text that more than one use case, handler, or adapter
    # shows, in Vim's wording: a constant for fixed text, a function for
    # text with a value in it.
    module Messages
      # The one name of a buffer with no path or title, which the status
      # bar, the winbar, the buffer tabs, and :ls show.
      NO_NAME = "[No Name]"
      E16 = "E16: Invalid range"
      E36 = "E36: Not enough room"
      E37 = "E37: No write since last change (add ! to override)"
      E444 = "E444: Cannot close last window"
      E477 = "E477: No ! allowed"
      E490 = "E490: No fold found"
      # Neovim's 'report': a command changing more lines than this says so.
      REPORT = 2

      # The two lines of Neovim's check_changed_any, which refuses to quit
      # over another buffer's unsaved changes: E37 without the hint, then
      # E162 naming the buffer by its path, "" for [No Name], its control
      # characters in caret notation so the name adds no line.
      #: (String) -> String
      def self.unsaved_buffer(path)
        name = path.empty? ? NO_NAME : ControlText.caret(path)
        "E37: No write since last change\nE162: No write since last change for buffer \"#{name}\""
      end

      # The refusal of an argument a command cannot take, as Vim's
      # e_invalid_argument_str.
      #: (String) -> String
      def self.invalid_argument(text)
        "E475: Invalid argument: #{text}"
      end

      # The refusal of an ex command no handler or plugin declares.
      #: (String) -> String
      def self.not_an_editor_command(name)
        "E492: Not an editor command: #{name}"
      end

      # What a reading view says to an edit: the key that leaves it, the
      # leader as the key hints draw it (the space as ␣) and dr.
      #: (String) -> String
      def self.reading_locked(leader)
        codes = KeyNotation.parse(leader, "").codes
        shown = codes.empty? ? "" : CommandGrammar.display(codes[0])
        "reading view · #{shown}dr to edit"
      end

      # The refusal of a write to a read-only register.
      #: (String) -> String
      def self.read_only_register(name)
        "E354: Invalid register name: '#{name}'"
      end

      # The refusal of a put from an empty register; the unnamed register
      # when name is empty.
      #: (String) -> String
      def self.nothing_in_register(name)
        "E353: Nothing in register #{name.empty? ? "\"" : name}"
      end

      # How long ago, in whole seconds, as Neovim writes it under 100
      # seconds; a negative time counts as 0.
      #: (Float) -> String
      def self.seconds_ago(seconds)
        whole = seconds.to_i
        whole = 0 if whole < 0
        whole == 1 ? "1 second ago" : "#{whole} seconds ago"
      end
    end
  end
end
