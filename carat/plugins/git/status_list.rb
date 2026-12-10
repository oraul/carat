require_relative "../../plugin_api"
require_relative "status_entry"

module Carat
  module Plugins
    module Git
      # The entries StatusReader read, in git's order, and whether the
      # output was cut at the read cap, so the list ends before a record the
      # cap may have split and a row says it is not the whole.
      class StatusList
        # @rbs @entries: Array[StatusEntry]
        # @rbs @truncated: bool

        attr_reader :entries #: Array[StatusEntry]
        attr_reader :truncated #: bool

        #: () -> void
        def initialize
          @entries = []
          @truncated = false
        end

        # Appends an entry.
        #: (StatusEntry) -> void
        def add(entry)
          @entries << entry
          nil
        end

        # Marks the list cut and drops its last entry, the one the cap may
        # have split.
        #: () -> void
        def cut
          @truncated = true
          @entries.pop unless @entries.empty?
          nil
        end
      end
    end
  end
end
