module Carat
  module Plugins
    module GitSigns
      # One refresh of the plugin that waits on git: the program task asked
      # last (0 when none runs), the buffer it is for, that buffer's path
      # and its text as asked, the HEAD key of the repository at the ask, the
      # stage it is at (the branch, then the counts, then the file's text),
      # the branch git answered, and the path relative to the working
      # directory.
      class Ask < Struct.new(:task, :buffer, :path, :key, :stage, :branch, :file, :text, keyword_init: true)
        # @rbs @task: Integer
        # @rbs @buffer: Integer
        # @rbs @path: String
        # @rbs @key: String
        # @rbs @stage: Integer
        # @rbs @branch: String
        # @rbs @file: String
        # @rbs @text: String

        # Waiting for the branch.
        BRANCH = 1
        # Waiting for the counts against the upstream.
        COUNTS = 2
        # Waiting for the file's text at HEAD.
        TEXT = 3
      end
    end
  end
end
