module Carat
  module Plugins
    module Explorer
      # Reads the answer of `git config --includes --show-origin
      # --show-scope --get-regexp ^filter[.].*[.](clean|smudge|process)$`,
      # the filter drivers a repository's configuration names: a command git
      # runs on status, add, diff, blame, pull, and commit. A line is the
      # scope, a tab, the origin, a tab, then the key, a space, and the
      # value. The scope is whose file it is, and an included file has the
      # scope of the file that includes it, so `local` (the repository's own
      # file, and a file it includes) and `worktree` (config.worktree) are
      # the repository's, while `system`, `global`, and `command` are the
      # user's and not refused. A key that is not a filter command (a partial
      # clone's remote.NAME.partialclonefilter) is none, whatever the scope. A
      # plugin may require only the plugin API and files of its own
      # directory, so this is the explorer's copy of the git plugin's
      # FilterCheck, which a test holds to the same answers.
      module GitFilters
        PATTERN = "^filter[.].*[.](clean|smudge|process)$"
        WORDS = ["config", "--includes", "--show-origin", "--show-scope", "--get-regexp", PATTERN]
        KINDS = [".clean", ".smudge", ".process"]
        private_constant :KINDS

        # The first filter key the repository's own configuration sets, ""
        # when it sets none.
        #: (String) -> String
        def self.repository_key(text)
          text.each_line do |line|
            first = line.index("\t")
            next if first.nil?
            scope = line[0, first].to_s
            next unless scope == "local" || scope == "worktree"
            second = line.index("\t", first + 1)
            next if second.nil?
            rest = line[second + 1, line.length - second - 1].to_s
            stop = rest.index(" ")
            key = stop.nil? ? rest : rest[0, stop].to_s
            key = key.strip
            return key if filter_key?(key)
          end
          ""
        end

        # Whether the key is filter.NAME.clean, .smudge, or .process.
        #: (String) -> bool
        def self.filter_key?(key)
          return false unless key.start_with?("filter.")
          KINDS.each do |kind|
            return true if key.end_with?(kind) && key.length > "filter.".length + kind.length
          end
          false
        end
      end
    end
  end
end
