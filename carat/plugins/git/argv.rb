require_relative "../../plugin_api"

module Carat
  module Plugins
    module Git
      # The one place a git argv of the git plugin is built, so none lacks
      # the words a repository's configuration cannot be trusted without:
      # the safety words (`-c protocol.ext.allow=never -c
      # core.fsmonitor=false`) on every argv, and --no-optional-locks on
      # every read-only one (rev-parse, ls-files, cat-file, config, diff,
      # blame, status), so a read never takes the index lock. A command
      # that changes the index (add, restore, rm) reads its paths literally
      # (--literal-pathspecs) and takes no such option; a read-only one that
      # takes a path as a pathspec (ls-files, diff) has both, from literal. The root is a
      # directory the host checked, given as -C; "" runs in the working
      # directory, as the question for the root does. read and change
      # answer [] for a command outside their set, so a commit, a push, or
      # a pull is never built here, and safe? is the check a stub git
      # makes: whether an argv has the words, and the lock option when it
      # is read-only.
      module Argv
        SAFE = ["git", "-c", "protocol.ext.allow=never", "-c", "core.fsmonitor=false"]
        READ_ONLY = ["rev-parse", "ls-files", "cat-file", "config", "diff", "blame", "status"]
        CHANGING = ["add", "restore", "rm"]
        NO_LOCKS = "--no-optional-locks"
        LITERAL = "--literal-pathspecs"

        # The argv of a read-only command (words[0] one of READ_ONLY) from
        # the root, [] for any other.
        #: (String, Array[String]) -> Array[String]
        def self.read(root, words)
          none = [""]
          none.clear
          return none if words.empty? || !READ_ONLY.include?(words[0])
          argv = SAFE.dup
          unless root.empty?
            argv << "-C"
            argv << root
          end
          argv << NO_LOCKS
          words.each { |word| argv << word }
          argv
        end

        # The argv of a read-only command from the root that reads its paths
        # literally (--literal-pathspecs), [] for any other command and for
        # no root: the tracked check and the diff, whose path may be named
        # like a pathspec.
        #: (String, Array[String]) -> Array[String]
        def self.literal(root, words)
          none = [""]
          none.clear
          return none if root.empty? || words.empty? || !READ_ONLY.include?(words[0])
          argv = SAFE.dup
          argv << LITERAL
          argv << "-C"
          argv << root
          argv << NO_LOCKS
          words.each { |word| argv << word }
          argv
        end

        # The argv of a command that changes the index (words[0] one of
        # CHANGING) from the root, [] for any other and for no root.
        #: (String, Array[String]) -> Array[String]
        def self.change(root, words)
          none = [""]
          none.clear
          return none if root.empty? || words.empty? || !CHANGING.include?(words[0])
          argv = SAFE.dup
          argv << LITERAL
          argv << "-C"
          argv << root
          words.each { |word| argv << word }
          argv
        end

        # Whether the argv starts with the safety words, names a command of
        # READ_ONLY or CHANGING after its options (--literal-pathspecs,
        # --no-optional-locks, -C DIR), and, when the command is read-only,
        # holds --no-optional-locks among them.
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
            elsif word != LITERAL
              return READ_ONLY.include?(word) ? locked : CHANGING.include?(word)
            end
            i += 1
          end
          false
        end
      end
    end
  end
end
