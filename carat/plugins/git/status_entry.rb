require_relative "../../plugin_api"
require_relative "safe_text"

module Carat
  module Plugins
    module Git
      # One changed file of `git status --porcelain -z`: the staged and the
      # unstaged letter ("" for none, a conflict's two letters as git gives
      # them, an untracked file "?" unstaged), its path, and the original
      # path of a rename or a copy ("" for any other entry). The paths are
      # git's, untrusted: shown and shown_original are what a row may
      # draw, the raw path being for git and for opening the file.
      class StatusEntry < Struct.new(:staged, :unstaged, :path, :original, keyword_init: true)
        # @rbs @staged: String
        # @rbs @unstaged: String
        # @rbs @path: String
        # @rbs @original: String

        #: (staged: String, unstaged: String, path: String, original: String) -> void
        def initialize(staged:, unstaged:, path:, original:)
          super(staged: staged, unstaged: unstaged, path: path, original: original)
        end

        # The path as a row may show it.
        #: () -> String
        def shown
          SafeText.of(path)
        end

        # The original path of a rename or a copy as a row may show it.
        #: () -> String
        def shown_original
          SafeText.of(original)
        end
      end
    end
  end
end
