require_relative "../../plugin_api"

module Carat
  module Plugins
    module Explorer
      # The git argv of the explorer's three questions (the repository
      # root, the filter drivers of the configuration, the status), built
      # in one place with the words a repository's configuration cannot be
      # trusted without: the safety words (`-c protocol.ext.allow=never -c
      # core.fsmonitor=false`), `-C ROOT`, and `--no-optional-locks`, since
      # each is read-only. A plugin may require only the plugin API and
      # files of its own directory, so this is the explorer's copy of the
      # git plugin's Argv for its read-only commands, and a test holds the
      # two to the same argv. read answers [] for any other command, and
      # safe? is the check the explorer makes before it submits one.
      module GitWords
        SAFE = ["git", "-c", "protocol.ext.allow=never", "-c", "core.fsmonitor=false"]
        COMMANDS = ["rev-parse", "config", "status"]
        NO_LOCKS = "--no-optional-locks"

        # The argv of a read-only command (words[0] one of COMMANDS) run
        # from the directory, [] for any other command and for no directory.
        #: (String, Array[String]) -> Array[String]
        def self.read(dir, words)
          none = [""]
          none.clear
          return none if dir.empty? || words.empty? || !COMMANDS.include?(words[0])
          argv = SAFE.dup
          argv << "-C"
          argv << dir
          argv << NO_LOCKS
          words.each { |word| argv << word }
          argv
        end

        # Whether the argv starts with the safety words, names a command of
        # COMMANDS after -C DIR and --no-optional-locks, and holds the lock
        # option.
        #: (Array[String]) -> bool
        def self.safe?(argv)
          return false if argv.length <= SAFE.length
          i = 0
          while i < SAFE.length
            return false unless argv[i] == SAFE[i]
            i += 1
          end
          locked = false
          while i < argv.length
            word = argv[i]
            if word == NO_LOCKS
              locked = true
            elsif word == "-C"
              i += 1
            else
              return COMMANDS.include?(word) && locked
            end
            i += 1
          end
          false
        end
      end
    end
  end
end
