require_relative "../../domain/editor_state"
require_relative "../../domain/command"
require_relative "../files/save_file"
require_relative "../files/quit_all"
require_relative "../files/write_quit_all"
require_relative "../outcome"
require_relative "action_handler"
require_relative "action_table"

module Carat
  module UseCases
    # The file and quit actions the leader groups and Ctrl-S bind: save
    # the current buffer as :w does, quit as :qa does, and write every
    # modified buffer and quit as :wqa does, through the use cases the ex
    # commands run, so the messages and refusals are theirs.
    class FileHandler < ActionHandler
      attr_reader :write_quit_all #: WriteQuitAll

      # @rbs @save_file: SaveFile
      # @rbs @quit_all: QuitAll
      # @rbs @variant: Symbol

      #: (save_file: SaveFile, quit_all: QuitAll, write_quit_all: WriteQuitAll, variant: Symbol) -> void
      def initialize(save_file:, quit_all:, write_quit_all:, variant:)
        super(kind: :action, repeat: false)
        @save_file = save_file
        @quit_all = quit_all
        @write_quit_all = write_quit_all
        @variant = variant
      end

      # @rbs state: Domain::EditorState
      # @rbs command: Domain::Command
      def call(state, command)
        case @variant
        when :save then @save_file.call(state.buffer, "")
        when :quit_all then @quit_all.call(state, false)
        else @write_quit_all.call(state)
        end
      end

      #: (ActionTable, save_file: SaveFile, quit_all: QuitAll, write_quit_all: WriteQuitAll) -> void
      def self.register(table, save_file:, quit_all:, write_quit_all:)
        names = ["file.save", "quit.all", "quit.write_all"]
        variants = [:save, :quit_all, :write_all]
        descriptions = ["Save file", "Quit all", "Save all and quit"]
        i = 0
        while i < names.length
          table.register(names[i], FileHandler.new(save_file: save_file, quit_all: quit_all, write_quit_all: write_quit_all, variant: variants[i]), descriptions[i])
          i += 1
        end
      end
    end
  end
end
