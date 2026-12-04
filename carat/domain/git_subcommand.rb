module Carat
  module Domain
    # Which git subcommand an argv runs, read past git's global options,
    # for the host's policy on what a plugin may run through the generic
    # program requests: commit, push, and pull run only through the host's
    # own requests, which add the policy words. An option that takes the
    # next word as its value (-C, -c, --git-dir, --work-tree, --namespace,
    # --super-prefix, --config-env, --attr-source) is skipped with that
    # value. An alias or an include set on the command line (-c alias.x=,
    # --config-env alias.x=) can name any subcommand or load a file that
    # does, so it counts as host-only too; an alias the repository's own
    # configuration holds is not seen here, and this is a guard against the
    # plain spellings, since a plugin is code the editor was built with.
    module GitSubcommand
      HOST_ONLY = ["commit", "push", "pull"]
      WITH_VALUE = ["-C", "-c", "--git-dir", "--work-tree", "--namespace", "--super-prefix", "--config-env", "--attr-source"]
      DIRECTORY_OPTIONS = ["-C", "--git-dir", "--work-tree"]
      DIRECTORY_FORMS = ["--git-dir=", "--work-tree="]
      private_constant :HOST_ONLY, :WITH_VALUE, :DIRECTORY_OPTIONS, :DIRECTORY_FORMS

      # The subcommand of the argv, whose first word is git: the first word
      # that is not a global option or its value, "" when there is none or
      # a word -- ends the options first.
      #: (Array[String]) -> String
      def self.of(argv)
        i = 1
        while i < argv.length
          word = argv[i]
          return "" if word == "--"
          return word unless word.start_with?("-")
          i += 1 if WITH_VALUE.include?(word)
          i += 1
        end
        ""
      end

      # The directories the global options of the argv, whose first word is
      # git, name: the value of each -C, --git-dir, and --work-tree, also in
      # the form --git-dir=VALUE, "" for an option with no value after it.
      # The options end at the subcommand, so a -C after it (git grep -C 3,
      # git log -C) is that subcommand's own option and is not read here,
      # and a word -- ends them too.
      #: (Array[String]) -> Array[String]
      def self.directories(argv)
        found = [""]
        found.clear
        i = 1
        while i < argv.length
          word = argv[i]
          break if word == "--" || !word.start_with?("-")
          if DIRECTORY_OPTIONS.include?(word)
            i += 1
            found << (i < argv.length ? argv[i] : "")
          elsif WITH_VALUE.include?(word)
            i += 1
          else
            DIRECTORY_FORMS.each do |form|
              found << word.byteslice(form.bytesize, word.bytesize - form.bytesize).to_s if word.start_with?(form)
            end
          end
          i += 1
        end
        found
      end

      # Whether the argv, of git, must go through the host's own requests:
      # its subcommand is commit, push, or pull, or a global option names
      # an alias or an include.
      #: (Array[String]) -> bool
      def self.host_only?(argv)
        return true if HOST_ONLY.include?(of(argv))
        i = 1
        while i < argv.length && argv[i] != "--" && argv[i].start_with?("-")
          word = argv[i]
          if word == "-c" || word == "--config-env"
            i += 1
            return true if i < argv.length && config_risk?(argv[i])
          elsif word.start_with?("--config-env=")
            return true if config_risk?(word.byteslice(13, word.bytesize - 13).to_s)
          elsif WITH_VALUE.include?(word)
            i += 1
          end
          i += 1
        end
        false
      end

      # Whether a configuration setting, NAME=VALUE, sets an alias or an
      # include.
      #: (String) -> bool
      def self.config_risk?(setting)
        name = setting.downcase
        name.start_with?("alias.") || name.start_with?("include")
      end
    end
  end
end
