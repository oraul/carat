require_relative "../ports/terminal_port"
require_relative "../ports/clock_port"
require_relative "../ports/file_port"
require_relative "../ports/config_port"
require_relative "../ports/container_port"
require_relative "../ports/completion_port"
require_relative "../domain/completion_menu"
require_relative "../use_cases/completion/show_completion"
require_relative "../use_cases/completion/open_completion_popup"
require_relative "../use_cases/completion/complete_word"
require_relative "../domain/editor_state"
require_relative "../domain/buffer_list"
require_relative "../domain/tab_list"
require_relative "../domain/input_state"
require_relative "../domain/last_find"
require_relative "../domain/last_search"
require_relative "../domain/last_substitute"
require_relative "../domain/search_prompt"
require_relative "../domain/history"
require_relative "../domain/plugin_ui"
require_relative "../domain/container_listener"
require_relative "../domain/status_slots"
require_relative "../domain/notices"
require_relative "../domain/registers"
require_relative "../domain/last_change"
require_relative "../domain/keymap"
require_relative "../domain/options"
require_relative "../domain/line_cache"
require_relative "../domain/themes"
require_relative "../domain/start_art"
require_relative "../domain/start_screen"
require_relative "../use_cases/outcome"
require_relative "../use_cases/concerns/reporting"
require_relative "../use_cases/move"
require_relative "../use_cases/search/find_match"
require_relative "../use_cases/search/substitute_lines"
require_relative "../use_cases/search/jump_to_match"
require_relative "../use_cases/search/open_search_prompt"
require_relative "../use_cases/search/preview_search"
require_relative "../use_cases/recall_history"
require_relative "../use_cases/operate"
require_relative "../use_cases/replace_chars"
require_relative "../use_cases/toggle_case"
require_relative "../use_cases/put_register"
require_relative "../use_cases/join_lines"
require_relative "../use_cases/insert_text"
require_relative "../use_cases/paste_text"
require_relative "../use_cases/break_line"
require_relative "../use_cases/erase_character"
require_relative "../use_cases/insert_tab"
require_relative "../use_cases/leave_insert"
require_relative "../use_cases/history/walk_history"
require_relative "../use_cases/history/undo_step"
require_relative "../use_cases/history/redo_step"
require_relative "../use_cases/history/undo_to_state"
require_relative "../use_cases/history/travel_history"
require_relative "../use_cases/history/restore_line"
require_relative "../use_cases/history/list_undo"
require_relative "../use_cases/repeat_last"
require_relative "../domain/recent_files_text"
require_relative "../use_cases/files/open_file"
require_relative "../use_cases/files/save_file"
require_relative "../use_cases/files/save_all"
require_relative "../use_cases/files/quit"
require_relative "../use_cases/files/quit_all"
require_relative "../use_cases/files/write_quit_all"
require_relative "../use_cases/windows/split_window"
require_relative "../use_cases/windows/open_side_window"
require_relative "../use_cases/windows/open_float"
require_relative "../use_cases/windows/close_float"
require_relative "../use_cases/windows/close_window"
require_relative "../use_cases/windows/close_other_windows"
require_relative "../use_cases/windows/focus_window"
require_relative "../use_cases/windows/open_tab"
require_relative "../use_cases/windows/close_tab"
require_relative "../use_cases/windows/close_other_tabs"
require_relative "../use_cases/windows/switch_tab"
require_relative "../use_cases/plugins/plugin_host"
require_relative "../use_cases/visual/start_visual"
require_relative "../use_cases/visual/reselect_visual"
require_relative "../use_cases/visual/extend_visual"
require_relative "../use_cases/visual/swap_visual_ends"
require_relative "../use_cases/visual/delete_selection"
require_relative "../use_cases/visual/yank_selection"
require_relative "../use_cases/visual/change_selection"
require_relative "../use_cases/visual/shift_selection"
require_relative "../use_cases/visual/comment_selection"
require_relative "../use_cases/visual/join_selection"
require_relative "../use_cases/visual/recase_selection"
require_relative "../use_cases/visual/insert_at_selection"
require_relative "../use_cases/visual/put_over_selection"
require_relative "../use_cases/visual/replace_selection"
require_relative "../use_cases/enter_command_line"
require_relative "../use_cases/edit_command_line"
require_relative "../use_cases/erase_command_line"
require_relative "../use_cases/cancel_command_line"
require_relative "../use_cases/execute_command_line"
require_relative "../use_cases/ex/ex_table"
require_relative "../use_cases/ex/command_runner"
require_relative "../use_cases/ex/execute_ex"
require_relative "../use_cases/ex/file_command_handler"
require_relative "../use_cases/ex/window_command_handler"
require_relative "../use_cases/ex/tab_command_handler"
require_relative "../use_cases/ex/history_command_handler"
require_relative "../use_cases/ex/register_command_handler"
require_relative "../use_cases/ex/syntax_command_handler"
require_relative "../use_cases/ex/set_command_handler"
require_relative "../use_cases/ex/nohlsearch_command_handler"
require_relative "../use_cases/ex/substitute_command_handler"
require_relative "../use_cases/ex/global_command_handler"
require_relative "../use_cases/ex/delete_command_handler"
require_relative "../use_cases/ex/buffer_command_handler"
require_relative "../use_cases/ex/lsp_start_command_handler"
require_relative "../use_cases/ex/lsp_restart_command_handler"
require_relative "../use_cases/ex/messages_command_handler"
require_relative "../use_cases/ex/move_command_handler"
require_relative "../use_cases/ex/copy_command_handler"
require_relative "../use_cases/ex/join_command_handler"
require_relative "../use_cases/ex/shift_command_handler"
require_relative "../use_cases/ex/normal_command_handler"
require_relative "../use_cases/ex/print_command_handler"
require_relative "../use_cases/ex/colorscheme_command_handler"
require_relative "../use_cases/ex/plugin_command_handler"
require_relative "../use_cases/actions/action_table"
require_relative "../use_cases/actions/motion_handler"
require_relative "../use_cases/actions/search_handler"
require_relative "../use_cases/actions/operator_handler"
require_relative "../use_cases/actions/edit_handler"
require_relative "../use_cases/actions/text_object_handler"
require_relative "../use_cases/actions/insert_mode_handler"
require_relative "../use_cases/actions/insert_text_handler"
require_relative "../use_cases/actions/normal_mode_handler"
require_relative "../use_cases/actions/visual_mode_handler"
require_relative "../use_cases/actions/selection_handler"
require_relative "../use_cases/actions/command_line_handler"
require_relative "../use_cases/actions/window_handler"
require_relative "../use_cases/actions/tab_handler"
require_relative "../use_cases/actions/float_handler"
require_relative "../use_cases/actions/message_handler"
require_relative "../use_cases/actions/history_handler"
require_relative "../use_cases/actions/scroll_handler"
require_relative "../use_cases/actions/substitute_handler"
require_relative "../use_cases/actions/file_handler"
require_relative "../use_cases/actions/buffer_handler"
require_relative "../use_cases/actions/completion_handler"
require_relative "../domain/hover_request"
require_relative "../domain/definition_request"
require_relative "../domain/jump_list"
require_relative "../domain/symbol_request"
require_relative "../use_cases/docs/request_hover"
require_relative "../use_cases/docs/show_hover"
require_relative "../use_cases/docs/follow_hover"
require_relative "../use_cases/docs/pin_hover"
require_relative "../use_cases/files/resolve_inside"
require_relative "../use_cases/files/make_path"
require_relative "../use_cases/files/rename_path"
require_relative "../use_cases/files/delete_path"
require_relative "../use_cases/definitions/request_definition"
require_relative "../use_cases/definitions/open_definition_float"
require_relative "../use_cases/definitions/visit_target"
require_relative "../use_cases/definitions/show_definition"
require_relative "../use_cases/definitions/choose_definition"
require_relative "../use_cases/docs/land_on_heading"
require_relative "../use_cases/docs/jump_heading"
require_relative "../use_cases/docs/show_outline"
require_relative "../use_cases/docs/step_link"
require_relative "../use_cases/docs/follow_link"
require_relative "../use_cases/definitions/follow_definition"
require_relative "../use_cases/definitions/walk_jumps"
require_relative "../use_cases/actions/definition_handler"
require_relative "../domain/signature_request"
require_relative "../domain/key_hints"
require_relative "../domain/palette"
require_relative "../domain/cmdline_menu"
require_relative "../use_cases/docs/request_signature"
require_relative "../use_cases/docs/show_signature"
require_relative "../use_cases/docs/follow_signature"
require_relative "../use_cases/discovery/show_key_hints"
require_relative "../use_cases/discovery/hide_key_hints"
require_relative "../use_cases/discovery/open_palette"
require_relative "../use_cases/discovery/follow_palette"
require_relative "../use_cases/complete_command_line"
require_relative "../use_cases/close_cmdline_menu"
require_relative "../use_cases/actions/docs_handler"
require_relative "../use_cases/actions/reading_nav_handler"
require_relative "../use_cases/actions/reading_link_handler"
require_relative "../use_cases/actions/palette_handler"
require_relative "../use_cases/actions/layout_handler"
require_relative "../use_cases/windows/change_folds"
require_relative "../use_cases/actions/fold_handler"
require_relative "../use_cases/actions/command_line_edit_handler"
require_relative "../use_cases/actions/command_line_complete_handler"
require_relative "../use_cases/actions/plugin_action_handler"
require_relative "../use_cases/dispatcher"
require_relative "../use_cases/handle_key"
require_relative "../use_cases/arrange_view"
require_relative "../use_cases/syntax/highlight_view"
require_relative "key_decoder"
require_relative "input_controller"
require_relative "reading_rebuild"
require_relative "frame_presenter"
require_relative "screen_presenter"
require_relative "wiring_ledger"
require_relative "../ports/message_queue_port"
require_relative "completion_client"
require_relative "definition_client"
require_relative "hover_client"
require_relative "json_rpc_language_gateway"
require_relative "language_session"
require_relative "signature_client"
require_relative "symbol_client"

module Carat
  module Adapters
    # Wires the entities, use cases, and adapters of one editor over the
    # given ports and the list of compiled plugins: the composition root
    # that bin/carat.rb and the editor harness share, so both run the same
    # graph. Every shared collaborator, the records of the state included,
    # is built once here and handed on by keyword, and kept with a reader
    # so a test can check that each is one object; what a holder without
    # readers was handed is recorded in the wiring ledger, right after its
    # construction and from the same instance variables. The configuration is
    # read once through its port; a value it leaves out falls back to
    # Vim's default in the domain, never here. The ex table and its runner
    # are built before the plugin host, which receives the runner; the
    # handlers are registered afterwards, after HandleKey, which :normal
    # receives, the core ex commands before the
    # plugin commands, which is their order of precedence. The plugins are
    # registered first, activated once every ex command is registered (so
    # a plugin may run ex commands in activate), and before the
    # configuration's bindings go into the keymap, so the configuration
    # always wins; a binding of an action neither the table nor a plugin
    # declares is reported with its file and line instead of added. Every
    # problem the options, the plugin host, and the keymap note on the
    # configuration is kept in file order in config_errors.
    class EditorAssembly
      include UseCases::Reporting

      attr_reader :terminal #: Ports::TerminalPort
      attr_reader :clock #: Ports::ClockPort
      attr_reader :files #: Ports::FilePort
      attr_reader :config #: Ports::ConfigPort
      attr_reader :tabs #: Domain::TabList
      attr_reader :buffers #: Domain::BufferList
      attr_reader :state #: Domain::EditorState
      attr_reader :keymap #: Domain::Keymap
      attr_reader :registers #: Domain::Registers
      attr_reader :last_change #: Domain::LastChange
      attr_reader :last_find #: Domain::LastFind
      attr_reader :last_search #: Domain::LastSearch
      attr_reader :last_substitute #: Domain::LastSubstitute
      attr_reader :search_prompt #: Domain::SearchPrompt
      attr_reader :command_history #: Domain::History
      attr_reader :search_history #: Domain::History
      attr_reader :input #: Domain::InputState
      attr_reader :plugin_ui #: Domain::PluginUi
      attr_reader :cache #: Domain::LineCache
      attr_reader :start_screen #: Domain::StartScreen
      attr_reader :status_slots #: Domain::StatusSlots
      attr_reader :message_history #: Domain::MessageHistory
      attr_reader :notices #: Domain::Notices
      attr_reader :arrange_view #: UseCases::ArrangeView
      attr_reader :highlight_view #: UseCases::HighlightView
      attr_reader :row_count #: UseCases::HighlightView::RowCount
      attr_reader :format_docs #: UseCases::FormatDocs
      attr_reader :actions #: UseCases::ActionTable
      attr_reader :commands #: UseCases::ExTable
      attr_reader :runner #: UseCases::CommandRunner
      attr_reader :move #: UseCases::Move
      attr_reader :find_match #: UseCases::FindMatch
      attr_reader :substitute_lines #: UseCases::SubstituteLines
      attr_reader :global_command #: UseCases::GlobalCommand
      attr_reader :delete_lines #: UseCases::DeleteLines
      attr_reader :jump_to_match #: UseCases::JumpToMatch
      attr_reader :open_search_prompt #: UseCases::OpenSearchPrompt
      attr_reader :preview_search #: UseCases::PreviewSearch
      attr_reader :recall_history #: UseCases::RecallHistory
      attr_reader :operate #: UseCases::Operate
      attr_reader :put_register #: UseCases::PutRegister
      attr_reader :insert_text #: UseCases::InsertText
      attr_reader :break_line #: UseCases::BreakLine
      attr_reader :erase_character #: UseCases::EraseCharacter
      attr_reader :insert_tab #: UseCases::InsertTab
      attr_reader :leave_insert #: UseCases::LeaveInsert
      attr_reader :walk_history #: UseCases::WalkHistory
      attr_reader :undo_step #: UseCases::UndoStep
      attr_reader :redo_step #: UseCases::RedoStep
      attr_reader :undo_to_state #: UseCases::UndoToState
      attr_reader :travel_history #: UseCases::TravelHistory
      attr_reader :list_undo #: UseCases::ListUndo
      attr_reader :repeat_last #: UseCases::RepeatLast
      attr_reader :delete_selection #: UseCases::DeleteSelection
      attr_reader :yank_selection #: UseCases::YankSelection
      attr_reader :change_selection #: UseCases::ChangeSelection
      attr_reader :put_over_selection #: UseCases::PutOverSelection
      attr_reader :recase_selection #: UseCases::RecaseSelection
      attr_reader :probe_path #: UseCases::ProbePath
      attr_reader :open_file #: UseCases::OpenFile
      attr_reader :save_file #: UseCases::SaveFile
      attr_reader :save_all #: UseCases::SaveAll
      attr_reader :quit #: UseCases::Quit
      attr_reader :quit_all #: UseCases::QuitAll
      attr_reader :write_quit_all #: UseCases::WriteQuitAll
      attr_reader :close_window #: UseCases::CloseWindow
      attr_reader :toggle_slot #: UseCases::ToggleSlot
      attr_reader :close_other_windows #: UseCases::CloseOtherWindows
      attr_reader :split_window #: UseCases::SplitWindow
      attr_reader :open_side_window #: UseCases::OpenSideWindow
      attr_reader :open_float #: UseCases::OpenFloat
      attr_reader :close_float #: UseCases::CloseFloat
      attr_reader :open_tab #: UseCases::OpenTab
      attr_reader :close_tab #: UseCases::CloseTab
      attr_reader :close_other_tabs #: UseCases::CloseOtherTabs
      attr_reader :switch_tab #: UseCases::SwitchTab
      attr_reader :list_buffers #: UseCases::ListBuffers
      attr_reader :switch_buffer #: UseCases::SwitchBuffer
      attr_reader :delete_buffer #: UseCases::DeleteBuffer
      attr_reader :plugins #: UseCases::PluginHost
      attr_reader :make_path #: UseCases::MakePath
      attr_reader :rename_path #: UseCases::RenamePath
      attr_reader :delete_path #: UseCases::DeletePath
      attr_reader :registry #: UseCases::PluginRegistry
      attr_reader :events #: UseCases::PluginEvents
      attr_reader :buffer_requests #: UseCases::BufferRequests
      attr_reader :window_requests #: UseCases::WindowRequests
      attr_reader :file_requests #: UseCases::FileRequests
      attr_reader :ui_requests #: UseCases::UiRequests
      attr_reader :task_requests #: UseCases::TaskRequests
      attr_reader :git_requests #: UseCases::GitRequests
      attr_reader :container_requests #: UseCases::ContainerRequests
      attr_reader :syntax #: UseCases::PluginSyntax
      attr_reader :enter_command_line #: UseCases::EnterCommandLine
      attr_reader :edit_command_line #: UseCases::EditCommandLine
      attr_reader :cancel_command_line #: UseCases::CancelCommandLine
      attr_reader :erase_command_line #: UseCases::EraseCommandLine
      attr_reader :delete_command_line_text #: UseCases::DeleteCommandLineText
      attr_reader :execute_command_line #: UseCases::ExecuteCommandLine
      attr_reader :dispatcher #: UseCases::Dispatcher
      attr_reader :paste_text #: UseCases::PasteText
      attr_reader :handle_key #: UseCases::HandleKey
      attr_reader :controller #: InputController
      attr_reader :frame_presenter #: FramePresenter
      attr_reader :screen_presenter #: ScreenPresenter
      attr_reader :config_errors #: Array[String]
      attr_reader :processes #: Ports::ProcessPort
      attr_reader :containers #: Ports::ContainerPort
      attr_reader :tasks #: Ports::AsyncPort
      attr_reader :messages #: Ports::MessageQueuePort
      attr_reader :services #: JsonRpcLanguageGateway
      attr_reader :completions #: Ports::CompletionPort
      attr_reader :completion_menu #: Domain::CompletionMenu
      attr_reader :show_completion #: UseCases::ShowCompletion
      attr_reader :close_completion #: UseCases::CloseCompletion
      attr_reader :select_completion #: UseCases::SelectCompletion
      attr_reader :accept_completion #: UseCases::AcceptCompletion
      attr_reader :open_popup #: UseCases::OpenCompletionPopup
      attr_reader :show_docs #: UseCases::ShowCompletionDocs
      attr_reader :complete_word #: UseCases::CompleteWord
      attr_reader :hover #: Domain::HoverRequest
      attr_reader :symbols #: Domain::SymbolRequest
      attr_reader :request_hover #: UseCases::RequestHover
      attr_reader :show_hover #: UseCases::ShowHover
      attr_reader :follow_hover #: UseCases::FollowHover
      attr_reader :pin_hover #: UseCases::PinHover
      attr_reader :format_reading #: UseCases::FormatReading
      attr_reader :toggle_reading #: UseCases::ToggleReading
      attr_reader :reading_rebuild #: ReadingRebuild
      attr_reader :log_rebuild #: ReadingRebuild::LogRebuild
      attr_reader :reading_keymap #: Domain::Keymap
      attr_reader :logs_keymap #: Domain::Keymap
      attr_reader :logs #: Domain::ContainerListener::LogViews
      attr_reader :edit_reading_source #: UseCases::EditReadingSource
      attr_reader :definition #: Domain::DefinitionRequest
      attr_reader :resolve_inside #: UseCases::ResolveInside
      attr_reader :request_definition #: UseCases::RequestDefinition
      attr_reader :open_definition_float #: UseCases::OpenDefinitionFloat
      attr_reader :visit_target #: UseCases::VisitTarget
      attr_reader :pick_keymap #: Domain::Keymap
      attr_reader :show_definition #: UseCases::ShowDefinition
      attr_reader :choose_definition #: UseCases::ChooseDefinition
      attr_reader :land_on_heading #: UseCases::LandOnHeading
      attr_reader :jump_heading #: UseCases::JumpHeading
      attr_reader :show_outline #: UseCases::ShowOutline
      attr_reader :step_link #: UseCases::StepLink
      attr_reader :follow_link #: UseCases::FollowLink
      attr_reader :follow_definition #: UseCases::FollowDefinition
      attr_reader :walk_jumps #: UseCases::WalkJumps
      attr_reader :signature #: Domain::SignatureRequest
      attr_reader :request_signature #: UseCases::RequestSignature
      attr_reader :show_signature #: UseCases::ShowSignature
      attr_reader :follow_signature #: UseCases::FollowSignature
      attr_reader :key_hints #: Domain::KeyHints
      attr_reader :show_key_hints #: UseCases::ShowKeyHints
      attr_reader :hide_key_hints #: UseCases::HideKeyHints
      attr_reader :palette #: Domain::Palette
      attr_reader :cmdline_menu #: Domain::CmdlineMenu
      attr_reader :close_cmdline_menu #: UseCases::CloseCmdlineMenu
      attr_reader :complete_command_line #: UseCases::CompleteCommandLine
      attr_reader :open_palette #: UseCases::OpenPalette
      attr_reader :follow_palette #: UseCases::FollowPalette
      attr_reader :wiring #: WiringLedger

      #: (terminal: Ports::TerminalPort, clock: Ports::ClockPort, files: Ports::FilePort, config: Ports::ConfigPort, processes: Ports::ProcessPort, messages: Ports::MessageQueuePort, completions: Ports::CompletionPort, tasks: Ports::AsyncPort, containers: Ports::ContainerPort, plugin_list: Array[untyped]) -> void # the plugin list is the generated registry's
      def initialize(terminal:, clock:, files:, config:, processes:, messages:, completions:, tasks:, containers:, plugin_list:)
        @wiring = WiringLedger.new
        @terminal = terminal
        @clock = clock
        @files = files
        @config = config
        @processes = processes
        @messages = messages
        @completions = completions
        @tasks = tasks
        @containers = containers
        value = config.load
        leader = value.leader
        first = Domain::Buffer.from_text("", nil)
        @tabs = Domain::TabList.new(window: Domain::Window.new(buffer: first))
        @buffers = Domain::BufferList.new(tabs: @tabs)
        @buffers.base = files.cwd
        @buffers.add(first)
        @message_history = Domain::MessageHistory.new
        @state = Domain::EditorState.new(tabs: @tabs, options: Domain::Options.from_config(value), message_history: @message_history)
        @keymap = Domain::Keymap.new
        @registers = Domain::Registers.new
        @last_change = Domain::LastChange.new
        @buffers.feed.undolevels = @state.options.undolevels
        @last_find = Domain::LastFind.new
        @last_search = Domain::LastSearch.new
        @last_substitute = Domain::LastSubstitute.new
        @search_prompt = Domain::SearchPrompt.new
        @command_history = Domain::History.new
        @search_history = Domain::History.new
        @input = Domain::InputState.new
        @plugin_ui = Domain::PluginUi.new
        @cache = Domain::LineCache.new
        @status_slots = Domain::StatusSlots.new
        @hover = Domain::HoverRequest.new
        @definition = Domain::DefinitionRequest.new
        @symbols = Domain::SymbolRequest.new
        @signature = Domain::SignatureRequest.new
        @key_hints = Domain::KeyHints.new
        @palette = Domain::Palette.new
        @cmdline_menu = Domain::CmdlineMenu.new
        @notices = Domain::Notices.new(message_history: @message_history)
        @language_session = LanguageSession.new(processes: processes, files: files, clock: clock, completion: completions.shared_request, hover: @hover, definition: @definition, signature: @signature, symbols: @symbols)
        @services = JsonRpcLanguageGateway.new(processes: processes, messages: messages, files: files, buffers: @buffers, config: value, slots: @status_slots, clock: clock, notices: @notices, session: @language_session, completions: CompletionClient.new(session: @language_session), hovers: HoverClient.new(session: @language_session), definitions: DefinitionClient.new(session: @language_session), signatures: SignatureClient.new(session: @language_session), outlines: SymbolClient.new(session: @language_session))
        @logs = Domain::ContainerListener::LogViews.new
        @arrange_view = UseCases::ArrangeView.new(cache: @cache, buffers: @buffers, logs: @logs)
        @wiring.record("arrange_view", "cache", @cache)
        @wiring.record("arrange_view", "buffers", @buffers)
        @wiring.record("arrange_view", "logs", @logs)
        @actions = UseCases::ActionTable.new
        @commands = UseCases::ExTable.new
        @runner = UseCases::ExecuteEx.new(commands: @commands, last_search: @last_search, last_substitute: @last_substitute)
        @config_errors = []

        @move = UseCases::Move.new(last_find: @last_find)
        @wiring.record("move", "last_find", @last_find)
        @find_match = UseCases::FindMatch.new(last_search: @last_search, registers: @registers, search_history: @search_history, last_substitute: @last_substitute, logs: @logs)
        @wiring.record("find_match", "last_search", @last_search)
        @wiring.record("find_match", "registers", @registers)
        @wiring.record("find_match", "search_history", @search_history)
        @wiring.record("find_match", "last_substitute", @last_substitute)
        @wiring.record("find_match", "logs", @logs)
        @jump_to_match = UseCases::JumpToMatch.new(find_match: @find_match, last_search: @last_search)
        @wiring.record("jump_to_match", "find_match", @find_match)
        @wiring.record("jump_to_match", "last_search", @last_search)
        @open_search_prompt = UseCases::OpenSearchPrompt.new(search_prompt: @search_prompt, search_history: @search_history)
        @wiring.record("open_search_prompt", "search_prompt", @search_prompt)
        @wiring.record("open_search_prompt", "search_history", @search_history)
        @preview_search = UseCases::PreviewSearch.new(search_prompt: @search_prompt, last_search: @last_search, last_substitute: @last_substitute)
        @wiring.record("preview_search", "search_prompt", @search_prompt)
        @wiring.record("preview_search", "last_search", @last_search)
        @wiring.record("preview_search", "last_substitute", @last_substitute)
        @substitute_lines = UseCases::SubstituteLines.new(last_substitute: @last_substitute, last_search: @last_search, registers: @registers, search_history: @search_history)
        @wiring.record("substitute_lines", "last_substitute", @last_substitute)
        @wiring.record("substitute_lines", "last_search", @last_search)
        @wiring.record("substitute_lines", "registers", @registers)
        @wiring.record("substitute_lines", "search_history", @search_history)
        @global_command = UseCases::GlobalCommand.new(runner: @runner, last_search: @last_search, last_substitute: @last_substitute, registers: @registers, search_history: @search_history)
        @wiring.record("global_command", "runner", @runner)
        @wiring.record("global_command", "last_search", @last_search)
        @wiring.record("global_command", "last_substitute", @last_substitute)
        @wiring.record("global_command", "registers", @registers)
        @wiring.record("global_command", "search_history", @search_history)
        @delete_lines = UseCases::DeleteLines.new(registers: @registers)
        @wiring.record("delete_lines", "registers", @registers)
        @recall_history = UseCases::RecallHistory.new(search_prompt: @search_prompt, command_history: @command_history, search_history: @search_history, plugin_ui: @plugin_ui, preview_search: @preview_search)
        @wiring.record("recall_history", "search_prompt", @search_prompt)
        @wiring.record("recall_history", "command_history", @command_history)
        @wiring.record("recall_history", "search_history", @search_history)
        @wiring.record("recall_history", "plugin_ui", @plugin_ui)
        @wiring.record("recall_history", "preview_search", @preview_search)
        @operate = UseCases::Operate.new(registers: @registers, last_find: @last_find, find_match: @find_match)
        @wiring.record("operate", "registers", @registers)
        @wiring.record("operate", "last_find", @last_find)
        @wiring.record("operate", "find_match", @find_match)
        @put_register = UseCases::PutRegister.new(registers: @registers)
        @wiring.record("put_register", "registers", @registers)
        @insert_text = UseCases::InsertText.new(last_change: @last_change)
        @wiring.record("insert_text", "last_change", @last_change)
        @break_line = UseCases::BreakLine.new(last_change: @last_change)
        @wiring.record("break_line", "last_change", @last_change)
        @erase_character = UseCases::EraseCharacter.new(last_change: @last_change)
        @wiring.record("erase_character", "last_change", @last_change)
        @insert_tab = UseCases::InsertTab.new(last_change: @last_change)
        @wiring.record("insert_tab", "last_change", @last_change)
        @leave_insert = UseCases::LeaveInsert.new(last_change: @last_change, registers: @registers)
        @wiring.record("leave_insert", "last_change", @last_change)
        @wiring.record("leave_insert", "registers", @registers)
        @walk_history = UseCases::WalkHistory.new(clock: clock)
        @wiring.record("walk_history", "clock", clock)
        @undo_step = UseCases::UndoStep.new(walk_history: @walk_history)
        @wiring.record("undo_step", "walk_history", @walk_history)
        @redo_step = UseCases::RedoStep.new(walk_history: @walk_history)
        @wiring.record("redo_step", "walk_history", @walk_history)
        @undo_to_state = UseCases::UndoToState.new(walk_history: @walk_history)
        @wiring.record("undo_to_state", "walk_history", @walk_history)
        @travel_history = UseCases::TravelHistory.new(walk_history: @walk_history)
        @wiring.record("travel_history", "walk_history", @walk_history)
        @list_undo = UseCases::ListUndo.new(clock: clock)
        @wiring.record("list_undo", "clock", clock)
        @repeat_last = UseCases::RepeatLast.new(last_change: @last_change, actions: @actions, insert_text: @insert_text, leave_insert: @leave_insert)
        @wiring.record("repeat_last", "last_change", @last_change)
        @wiring.record("repeat_last", "actions", @actions)
        @wiring.record("repeat_last", "insert_text", @insert_text)
        @wiring.record("repeat_last", "leave_insert", @leave_insert)
        @delete_selection = UseCases::DeleteSelection.new(registers: @registers)
        @wiring.record("delete_selection", "registers", @registers)
        @yank_selection = UseCases::YankSelection.new(registers: @registers)
        @wiring.record("yank_selection", "registers", @registers)
        @change_selection = UseCases::ChangeSelection.new(registers: @registers)
        @wiring.record("change_selection", "registers", @registers)
        @replace_selection = UseCases::ReplaceSelection.new(registers: @registers)
        @put_over_selection = UseCases::PutOverSelection.new(registers: @registers, replace_selection: @replace_selection)
        @wiring.record("put_over_selection", "registers", @registers)
        @recase_selection = UseCases::RecaseSelection.new
        @probe_path = UseCases::ProbePath.new(files: files)
        @wiring.record("probe_path", "files", files)
        @open_file = UseCases::OpenFile.new(files: files, buffers: @buffers, probe_path: @probe_path)
        @wiring.record("open_file", "files", files)
        @wiring.record("open_file", "buffers", @buffers)
        @wiring.record("open_file", "probe_path", @probe_path)
        @close_window = UseCases::CloseWindow.new(buffers: @buffers, tabs: @tabs)
        @wiring.record("close_window", "buffers", @buffers)
        @wiring.record("close_window", "tabs", @tabs)
        @toggle_slot = UseCases::ToggleSlot.new(buffers: @buffers)
        @wiring.record("toggle_slot", "buffers", @buffers)
        @close_other_windows = UseCases::CloseOtherWindows.new(buffers: @buffers, tabs: @tabs)
        @wiring.record("close_other_windows", "buffers", @buffers)
        @wiring.record("close_other_windows", "tabs", @tabs)
        @split_window = UseCases::SplitWindow.new(open_file: @open_file, buffers: @buffers, tabs: @tabs)
        @wiring.record("split_window", "open_file", @open_file)
        @wiring.record("split_window", "buffers", @buffers)
        @wiring.record("split_window", "tabs", @tabs)
        @open_side_window = UseCases::OpenSideWindow.new(buffers: @buffers, tabs: @tabs)
        @wiring.record("open_side_window", "buffers", @buffers)
        @wiring.record("open_side_window", "tabs", @tabs)
        @open_float = UseCases::OpenFloat.new(tabs: @tabs)
        @wiring.record("open_float", "tabs", @tabs)
        @close_float = UseCases::CloseFloat.new(tabs: @tabs)
        @wiring.record("close_float", "tabs", @tabs)
        @completion_menu = Domain::CompletionMenu.new
        @close_completion = UseCases::CloseCompletion.new(menu: @completion_menu, close_float: @close_float)
        @wiring.record("close_completion", "menu", @completion_menu)
        @wiring.record("close_completion", "close_float", @close_float)
        @request_hover = UseCases::RequestHover.new(hover: @hover)
        @wiring.record("request_hover", "hover", @hover)
        @follow_hover = UseCases::FollowHover.new(hover: @hover, close_float: @close_float)
        @wiring.record("follow_hover", "hover", @hover)
        @wiring.record("follow_hover", "close_float", @close_float)
        @pin_hover = UseCases::PinHover.new(hover: @hover, split_window: @split_window, buffers: @buffers, close_float: @close_float)
        @wiring.record("pin_hover", "hover", @hover)
        @wiring.record("pin_hover", "split_window", @split_window)
        @wiring.record("pin_hover", "buffers", @buffers)
        @wiring.record("pin_hover", "close_float", @close_float)
        @request_signature = UseCases::RequestSignature.new(signature: @signature)
        @wiring.record("request_signature", "signature", @signature)
        @show_signature = UseCases::ShowSignature.new(signature: @signature, open_float: @open_float, close_float: @close_float)
        @wiring.record("show_signature", "signature", @signature)
        @wiring.record("show_signature", "open_float", @open_float)
        @wiring.record("show_signature", "close_float", @close_float)
        @follow_signature = UseCases::FollowSignature.new(signature: @signature, close_float: @close_float)
        @wiring.record("follow_signature", "signature", @signature)
        @wiring.record("follow_signature", "close_float", @close_float)
        @select_completion = UseCases::SelectCompletion.new(menu: @completion_menu)
        @wiring.record("select_completion", "menu", @completion_menu)
        @accept_completion = UseCases::AcceptCompletion.new(menu: @completion_menu, last_change: @last_change, close_completion: @close_completion)
        @wiring.record("accept_completion", "menu", @completion_menu)
        @wiring.record("accept_completion", "last_change", @last_change)
        @wiring.record("accept_completion", "close_completion", @close_completion)
        @open_tab = UseCases::OpenTab.new(open_file: @open_file, buffers: @buffers, tabs: @tabs)
        @wiring.record("open_tab", "open_file", @open_file)
        @wiring.record("open_tab", "buffers", @buffers)
        @wiring.record("open_tab", "tabs", @tabs)
        @close_tab = UseCases::CloseTab.new(buffers: @buffers, tabs: @tabs)
        @wiring.record("close_tab", "buffers", @buffers)
        @wiring.record("close_tab", "tabs", @tabs)
        @close_other_tabs = UseCases::CloseOtherTabs.new(buffers: @buffers, tabs: @tabs)
        @wiring.record("close_other_tabs", "buffers", @buffers)
        @wiring.record("close_other_tabs", "tabs", @tabs)
        @switch_tab = UseCases::SwitchTab.new(tabs: @tabs)
        @wiring.record("switch_tab", "tabs", @tabs)
        @list_buffers = UseCases::ListBuffers.new(buffers: @buffers, tabs: @tabs)
        @wiring.record("list_buffers", "buffers", @buffers)
        @wiring.record("list_buffers", "tabs", @tabs)
        @switch_buffer = UseCases::SwitchBuffer.new(buffers: @buffers)
        @wiring.record("switch_buffer", "buffers", @buffers)
        @delete_buffer = UseCases::DeleteBuffer.new(buffers: @buffers, tabs: @tabs)
        @wiring.record("delete_buffer", "buffers", @buffers)
        @wiring.record("delete_buffer", "tabs", @tabs)
        @quit = UseCases::Quit.new(buffers: @buffers, tabs: @tabs)
        @wiring.record("quit", "buffers", @buffers)
        @wiring.record("quit", "tabs", @tabs)
        @quit_all = UseCases::QuitAll.new(buffers: @buffers)
        @wiring.record("quit_all", "buffers", @buffers)
        focus_window = UseCases::FocusWindow.new
        scroll_window = UseCases::ScrollWindow.new
        @resolve_inside = UseCases::ResolveInside.new(files: files)
        @wiring.record("resolve_inside", "files", files)
        @make_path = UseCases::MakePath.new(files: files, probe_path: @probe_path, resolve_inside: @resolve_inside)
        @wiring.record("make_path", "files", files)
        @wiring.record("make_path", "probe_path", @probe_path)
        @wiring.record("make_path", "resolve_inside", @resolve_inside)
        @rename_path = UseCases::RenamePath.new(files: files, buffers: @buffers, probe_path: @probe_path, resolve_inside: @resolve_inside)
        @wiring.record("rename_path", "files", files)
        @wiring.record("rename_path", "buffers", @buffers)
        @wiring.record("rename_path", "probe_path", @probe_path)
        @wiring.record("rename_path", "resolve_inside", @resolve_inside)
        @delete_path = UseCases::DeletePath.new(files: files, buffers: @buffers, probe_path: @probe_path, resolve_inside: @resolve_inside)
        @wiring.record("delete_path", "files", files)
        @wiring.record("delete_path", "buffers", @buffers)
        @wiring.record("delete_path", "probe_path", @probe_path)
        @wiring.record("delete_path", "resolve_inside", @resolve_inside)
        running = UseCases::PluginTasks.new(port: tasks)
        @registry = UseCases::PluginRegistry.new(state: @state, buffers: @buffers, tabs: @tabs, plugin_ui: @plugin_ui, keymap: @keymap, leader: leader, running: running)
        @wiring.record("registry", "state", @state)
        @wiring.record("registry", "buffers", @buffers)
        @wiring.record("registry", "tabs", @tabs)
        @wiring.record("registry", "plugin_ui", @plugin_ui)
        @wiring.record("registry", "keymap", @keymap)
        router = UseCases::PluginRouter.new(state: @state, registry: @registry, plugin_ui: @plugin_ui)
        @events = UseCases::PluginEvents.new(state: @state, buffers: @buffers, tabs: @tabs, registry: @registry)
        @wiring.record("events", "state", @state)
        @wiring.record("events", "buffers", @buffers)
        @wiring.record("events", "tabs", @tabs)
        @wiring.record("events", "registry", @registry)
        @buffer_requests = UseCases::BufferRequests.new(state: @state, buffers: @buffers, registry: @registry, files: files)
        @wiring.record("buffer_requests", "state", @state)
        @wiring.record("buffer_requests", "buffers", @buffers)
        @wiring.record("buffer_requests", "registry", @registry)
        @wiring.record("buffer_requests", "files", files)
        @window_requests = UseCases::WindowRequests.new(logs: @logs, state: @state, buffers: @buffers, tabs: @tabs, registry: @registry, open_file: @open_file, split_window: @split_window, open_tab: @open_tab, open_side_window: @open_side_window, open_float: @open_float, close_float: @close_float, files: files)
        @wiring.record("window_requests", "state", @state)
        @wiring.record("window_requests", "buffers", @buffers)
        @wiring.record("window_requests", "tabs", @tabs)
        @wiring.record("window_requests", "registry", @registry)
        @wiring.record("window_requests", "open_file", @open_file)
        @wiring.record("window_requests", "split_window", @split_window)
        @wiring.record("window_requests", "open_tab", @open_tab)
        @wiring.record("window_requests", "open_side_window", @open_side_window)
        @wiring.record("window_requests", "open_float", @open_float)
        @wiring.record("window_requests", "close_float", @close_float)
        @wiring.record("window_requests", "files", files)
        @wiring.record("window_requests", "logs", @logs)
        @file_requests = UseCases::FileRequests.new(files: files, processes: processes, probe_path: @probe_path, make_path: @make_path, rename_path: @rename_path, delete_path: @delete_path, list_tree: UseCases::ListTree.new(files: files))
        @wiring.record("file_requests", "files", files)
        @wiring.record("file_requests", "processes", processes)
        @wiring.record("file_requests", "probe_path", @probe_path)
        @wiring.record("file_requests", "make_path", @make_path)
        @wiring.record("file_requests", "rename_path", @rename_path)
        @wiring.record("file_requests", "delete_path", @delete_path)
        @ui_requests = UseCases::UiRequests.new(state: @state, registry: @registry, files: files, plugin_ui: @plugin_ui, input: @input, runner: @runner)
        @wiring.record("ui_requests", "state", @state)
        @wiring.record("ui_requests", "registry", @registry)
        @wiring.record("ui_requests", "files", files)
        @wiring.record("ui_requests", "plugin_ui", @plugin_ui)
        @wiring.record("ui_requests", "input", @input)
        @wiring.record("ui_requests", "runner", @runner)
        @task_requests = UseCases::TaskRequests.new(router: router, running: running, tasks: tasks, events: @events, programs: @file_requests, processes: processes)
        @wiring.record("task_requests", "tasks", tasks)
        @wiring.record("task_requests", "events", @events)
        @wiring.record("task_requests", "programs", @file_requests)
        @wiring.record("task_requests", "processes", processes)
        @git_requests = UseCases::GitRequests.new(state: @state, router: router, events: @events, buffers: @buffers, tasks: tasks, processes: processes, files: files, programs: @file_requests)
        @wiring.record("git_requests", "state", @state)
        @wiring.record("git_requests", "events", @events)
        @wiring.record("git_requests", "buffers", @buffers)
        @wiring.record("git_requests", "tasks", tasks)
        @wiring.record("git_requests", "processes", processes)
        @wiring.record("git_requests", "files", files)
        @wiring.record("git_requests", "programs", @file_requests)
        @logs_keymap = Domain::Keymap.new
        @container_requests = UseCases::ContainerRequests.new(router: router, events: @events, tasks: tasks, containers: containers, windows: @window_requests, buffers: @buffers, logs_keymap: @logs_keymap, logs: @logs)
        @wiring.record("container_requests", "events", @events)
        @wiring.record("container_requests", "tasks", tasks)
        @wiring.record("container_requests", "containers", containers)
        @wiring.record("container_requests", "windows", @window_requests)
        @wiring.record("container_requests", "buffers", @buffers)
        @wiring.record("container_requests", "logs_keymap", @logs_keymap)
        @wiring.record("container_requests", "logs", @logs)
        @registry.hold_work(@container_requests)
        @syntax = UseCases::PluginSyntax.new(registry: @registry)
        @wiring.record("syntax", "registry", @registry)
        @plugins = UseCases::PluginHost.new(plugin_ui: @plugin_ui, files: files, registry: @registry, router: router, events: @events, buffer_requests: @buffer_requests, window_requests: @window_requests, file_requests: @file_requests, ui_requests: @ui_requests, task_requests: @task_requests, git_requests: @git_requests, container_requests: @container_requests)
        @wiring.record("plugins", "plugin_ui", @plugin_ui)
        @wiring.record("plugins", "files", files)
        @wiring.record("plugins", "registry", @registry)
        @wiring.record("plugins", "events", @events)
        @wiring.record("plugins", "buffer_requests", @buffer_requests)
        @wiring.record("plugins", "window_requests", @window_requests)
        @wiring.record("plugins", "file_requests", @file_requests)
        @wiring.record("plugins", "ui_requests", @ui_requests)
        @wiring.record("plugins", "task_requests", @task_requests)
        @wiring.record("plugins", "git_requests", @git_requests)
        @wiring.record("plugins", "container_requests", @container_requests)
        i = 0
        while i < plugin_list.length
          @plugins.register(plugin_list[i])
          i += 1
        end
        @save_file = UseCases::SaveFile.new(files: files, plugins: @plugins, services: @services)
        @wiring.record("save_file", "files", files)
        @wiring.record("save_file", "plugins", @plugins)
        @wiring.record("save_file", "services", @services)
        @save_all = UseCases::SaveAll.new(save_file: @save_file, buffers: @buffers)
        @wiring.record("save_all", "save_file", @save_file)
        @wiring.record("save_all", "buffers", @buffers)
        @write_quit_all = UseCases::WriteQuitAll.new(save_all: @save_all, quit_all: @quit_all)
        @wiring.record("write_quit_all", "save_all", @save_all)
        @wiring.record("write_quit_all", "quit_all", @quit_all)
        @row_count = UseCases::HighlightView::RowCount.new(tokenized: 0)
        @highlight_view = UseCases::HighlightView.new(syntax: @syntax, row_count: @row_count)
        @wiring.record("highlight_view", "syntax", @syntax)
        @wiring.record("highlight_view", "row_count", @row_count)
        @format_docs = UseCases::FormatDocs.new(syntax: @syntax)
        @wiring.record("format_docs", "syntax", @syntax)
        @reading_keymap = Domain::Keymap.new
        @format_reading = UseCases::FormatReading.new(format_docs: @format_docs, terminal: terminal)
        @wiring.record("format_reading", "format_docs", @format_docs)
        @wiring.record("format_reading", "terminal", terminal)
        @toggle_reading = UseCases::ToggleReading.new(buffers: @buffers, format_reading: @format_reading, locked: Domain::Messages.reading_locked(leader), keymap: @reading_keymap)
        @wiring.record("toggle_reading", "buffers", @buffers)
        @wiring.record("toggle_reading", "format_reading", @format_reading)
        @wiring.record("toggle_reading", "keymap", @reading_keymap)
        @reading_rebuild = ReadingRebuild.new(state: @state, tasks: tasks, format_reading: @format_reading)
        @log_rebuild = ReadingRebuild::LogRebuild.new(state: @state, tasks: tasks, logs: @logs, last_search: @last_search)
        @edit_reading_source = UseCases::EditReadingSource.new(toggle_reading: @toggle_reading, last_change: @last_change)
        @wiring.record("edit_reading_source", "toggle_reading", @toggle_reading)
        @wiring.record("edit_reading_source", "last_change", @last_change)
        @show_docs = UseCases::ShowCompletionDocs.new(menu: @completion_menu, source: completions, open_float: @open_float, close_float: @close_float, format_docs: @format_docs)
        @wiring.record("show_docs", "menu", @completion_menu)
        @wiring.record("show_docs", "source", completions)
        @wiring.record("show_docs", "open_float", @open_float)
        @wiring.record("show_docs", "close_float", @close_float)
        @wiring.record("show_docs", "format_docs", @format_docs)
        @open_popup = UseCases::OpenCompletionPopup.new(menu: @completion_menu, open_float: @open_float, close_float: @close_float, close_completion: @close_completion)
        @wiring.record("open_popup", "menu", @completion_menu)
        @wiring.record("open_popup", "open_float", @open_float)
        @wiring.record("open_popup", "close_float", @close_float)
        @wiring.record("open_popup", "close_completion", @close_completion)
        @show_completion = UseCases::ShowCompletion.new(menu: @completion_menu, source: completions, open_popup: @open_popup, close_completion: @close_completion, show_docs: @show_docs)
        @wiring.record("show_completion", "menu", @completion_menu)
        @wiring.record("show_completion", "source", completions)
        @wiring.record("show_completion", "open_popup", @open_popup)
        @wiring.record("show_completion", "close_completion", @close_completion)
        @wiring.record("show_completion", "show_docs", @show_docs)
        @complete_word = UseCases::CompleteWord.new(menu: @completion_menu, buffers: @buffers, open_popup: @open_popup, close_completion: @close_completion)
        @wiring.record("complete_word", "menu", @completion_menu)
        @wiring.record("complete_word", "buffers", @buffers)
        @wiring.record("complete_word", "open_popup", @open_popup)
        @wiring.record("complete_word", "close_completion", @close_completion)
        @show_hover = UseCases::ShowHover.new(hover: @hover, open_float: @open_float, close_float: @close_float, format_docs: @format_docs)
        @wiring.record("show_hover", "hover", @hover)
        @wiring.record("show_hover", "open_float", @open_float)
        @wiring.record("show_hover", "close_float", @close_float)
        @wiring.record("show_hover", "format_docs", @format_docs)
        @request_definition = UseCases::RequestDefinition.new(definition: @definition)
        @wiring.record("request_definition", "definition", @definition)
        @open_definition_float = UseCases::OpenDefinitionFloat.new(open_float: @open_float)
        @wiring.record("open_definition_float", "open_float", @open_float)
        @visit_target = UseCases::VisitTarget.new(definition: @definition, buffers: @buffers, files: files, probe_path: @probe_path, open_file: @open_file, resolve_inside: @resolve_inside, open_definition_float: @open_definition_float)
        @wiring.record("visit_target", "definition", @definition)
        @wiring.record("visit_target", "buffers", @buffers)
        @wiring.record("visit_target", "files", files)
        @wiring.record("visit_target", "probe_path", @probe_path)
        @wiring.record("visit_target", "open_file", @open_file)
        @wiring.record("visit_target", "resolve_inside", @resolve_inside)
        @wiring.record("visit_target", "open_definition_float", @open_definition_float)
        @pick_keymap = Domain::Keymap.new
        @show_definition = UseCases::ShowDefinition.new(definition: @definition, files: files, close_float: @close_float, visit_target: @visit_target, open_definition_float: @open_definition_float, pick_keymap: @pick_keymap)
        @wiring.record("show_definition", "definition", @definition)
        @wiring.record("show_definition", "files", files)
        @wiring.record("show_definition", "close_float", @close_float)
        @wiring.record("show_definition", "visit_target", @visit_target)
        @wiring.record("show_definition", "open_definition_float", @open_definition_float)
        @wiring.record("show_definition", "pick_keymap", @pick_keymap)
        @land_on_heading = UseCases::LandOnHeading.new
        @choose_definition = UseCases::ChooseDefinition.new(definition: @definition, close_float: @close_float, visit_target: @visit_target, land_on_heading: @land_on_heading)
        @wiring.record("choose_definition", "definition", @definition)
        @wiring.record("choose_definition", "close_float", @close_float)
        @wiring.record("choose_definition", "visit_target", @visit_target)
        @wiring.record("choose_definition", "land_on_heading", @land_on_heading)
        @jump_heading = UseCases::JumpHeading.new(land_on_heading: @land_on_heading)
        @wiring.record("jump_heading", "land_on_heading", @land_on_heading)
        @show_outline = UseCases::ShowOutline.new(definition: @definition, close_float: @close_float, open_definition_float: @open_definition_float, pick_keymap: @pick_keymap)
        @wiring.record("show_outline", "definition", @definition)
        @wiring.record("show_outline", "close_float", @close_float)
        @wiring.record("show_outline", "open_definition_float", @open_definition_float)
        @wiring.record("show_outline", "pick_keymap", @pick_keymap)
        @step_link = UseCases::StepLink.new
        @follow_link = UseCases::FollowLink.new(buffers: @buffers, files: files, probe_path: @probe_path, open_file: @open_file, resolve_inside: @resolve_inside, toggle_reading: @toggle_reading, land_on_heading: @land_on_heading)
        @wiring.record("follow_link", "buffers", @buffers)
        @wiring.record("follow_link", "files", files)
        @wiring.record("follow_link", "probe_path", @probe_path)
        @wiring.record("follow_link", "open_file", @open_file)
        @wiring.record("follow_link", "resolve_inside", @resolve_inside)
        @wiring.record("follow_link", "toggle_reading", @toggle_reading)
        @wiring.record("follow_link", "land_on_heading", @land_on_heading)
        @follow_definition = UseCases::FollowDefinition.new(definition: @definition, close_float: @close_float)
        @wiring.record("follow_definition", "definition", @definition)
        @wiring.record("follow_definition", "close_float", @close_float)
        @walk_jumps = UseCases::WalkJumps.new(buffers: @buffers)
        @wiring.record("walk_jumps", "buffers", @buffers)

        @edit_command_line = UseCases::EditCommandLine.new(preview_search: @preview_search)
        @wiring.record("edit_command_line", "preview_search", @preview_search)
        @hide_key_hints = UseCases::HideKeyHints.new(hints: @key_hints, close_float: @close_float)
        @wiring.record("hide_key_hints", "hints", @key_hints)
        @wiring.record("hide_key_hints", "close_float", @close_float)
        @follow_palette = UseCases::FollowPalette.new(palette: @palette, open_float: @open_float, close_float: @close_float)
        @wiring.record("follow_palette", "palette", @palette)
        @wiring.record("follow_palette", "open_float", @open_float)
        @wiring.record("follow_palette", "close_float", @close_float)
        @close_cmdline_menu = UseCases::CloseCmdlineMenu.new(menu: @cmdline_menu, close_float: @close_float)
        @wiring.record("close_cmdline_menu", "menu", @cmdline_menu)
        @wiring.record("close_cmdline_menu", "close_float", @close_float)
        @dispatcher = UseCases::Dispatcher.new(actions: @actions, last_change: @last_change, clock: clock, feed: @buffers.feed)
        @wiring.record("dispatcher", "actions", @actions)
        @wiring.record("dispatcher", "last_change", @last_change)
        @wiring.record("dispatcher", "clock", clock)
        @wiring.record("dispatcher", "feed", @buffers.feed)
        @paste_text = UseCases::PasteText.new(replace_selection: @replace_selection, clock: clock, feed: @buffers.feed)
        @wiring.record("paste_text", "clock", clock)
        @wiring.record("paste_text", "feed", @buffers.feed)
        @handle_key = UseCases::HandleKey.new(keymap: @keymap, input: @input, actions: @actions, dispatcher: @dispatcher, insert_text: @insert_text, command_line: @edit_command_line, completion: @completion_menu, show_completion: @show_completion, close_completion: @close_completion, plugins: @plugins, arrange_view: @arrange_view, search_prompt: @search_prompt, open_search_prompt: @open_search_prompt, follow_hover: @follow_hover, hover: @hover, definition: @definition, follow_definition: @follow_definition, request_signature: @request_signature, follow_signature: @follow_signature, signature: @signature, hide_key_hints: @hide_key_hints, palette: @palette, follow_palette: @follow_palette, cmdline_menu: @cmdline_menu, close_cmdline_menu: @close_cmdline_menu, plugin_ui: @plugin_ui, paste_text: @paste_text)
        @wiring.record("handle_key", "keymap", @keymap)
        @wiring.record("handle_key", "input", @input)
        @wiring.record("handle_key", "actions", @actions)
        @wiring.record("handle_key", "dispatcher", @dispatcher)
        @wiring.record("handle_key", "insert_text", @insert_text)
        @wiring.record("handle_key", "command_line", @edit_command_line)
        @wiring.record("handle_key", "completion", @completion_menu)
        @wiring.record("handle_key", "show_completion", @show_completion)
        @wiring.record("handle_key", "close_completion", @close_completion)
        @wiring.record("handle_key", "plugins", @plugins)
        @wiring.record("handle_key", "arrange_view", @arrange_view)
        @wiring.record("handle_key", "search_prompt", @search_prompt)
        @wiring.record("handle_key", "open_search_prompt", @open_search_prompt)
        @wiring.record("handle_key", "follow_hover", @follow_hover)
        @wiring.record("handle_key", "hover", @hover)
        @wiring.record("handle_key", "definition", @definition)
        @wiring.record("handle_key", "follow_definition", @follow_definition)
        @wiring.record("handle_key", "request_signature", @request_signature)
        @wiring.record("handle_key", "follow_signature", @follow_signature)
        @wiring.record("handle_key", "signature", @signature)
        @wiring.record("handle_key", "hide_key_hints", @hide_key_hints)
        @wiring.record("handle_key", "palette", @palette)
        @wiring.record("handle_key", "follow_palette", @follow_palette)
        @wiring.record("handle_key", "cmdline_menu", @cmdline_menu)
        @wiring.record("handle_key", "close_cmdline_menu", @close_cmdline_menu)
        @wiring.record("handle_key", "plugin_ui", @plugin_ui)
        @wiring.record("handle_key", "paste_text", @paste_text)

        UseCases::FileCommandHandler.register(@commands, save_file: @save_file, save_all: @save_all, quit: @quit, quit_all: @quit_all, write_quit_all: @write_quit_all, open_file: @open_file, buffers: @buffers)
        @wiring.record("file_command_handler", "write_quit_all", @write_quit_all)
        UseCases::WindowCommandHandler.register(@commands, split_window: @split_window, close_window: @close_window, close_other_windows: @close_other_windows)
        UseCases::TabCommandHandler.register(@commands, open_tab: @open_tab, close_tab: @close_tab, close_other_tabs: @close_other_tabs, switch_tab: @switch_tab)
        UseCases::BufferCommandHandler.register(@commands, list_buffers: @list_buffers, switch_buffer: @switch_buffer, delete_buffer: @delete_buffer)
        UseCases::HistoryCommandHandler.register(@commands, undo_step: @undo_step, redo_step: @redo_step, undo_to_state: @undo_to_state, travel_history: @travel_history, list_undo: @list_undo)
        UseCases::RegisterCommandHandler.register(@commands, registers: @registers)
        @wiring.record("register_command_handler", "registers", @registers)
        UseCases::SyntaxCommandHandler.register(@commands)
        UseCases::SetCommandHandler.register(@commands, last_search: @last_search, last_substitute: @last_substitute, shipped: Domain::Options.shipped, feed: @buffers.feed)
        @wiring.record("set_command_handler", "last_search", @last_search)
        @wiring.record("set_command_handler", "last_substitute", @last_substitute)
        @wiring.record("set_command_handler", "feed", @buffers.feed)
        UseCases::ColorschemeCommandHandler.register(@commands)
        UseCases::NohlsearchCommandHandler.register(@commands, last_search: @last_search)
        @wiring.record("nohlsearch_command_handler", "last_search", @last_search)
        UseCases::SubstituteCommandHandler.register(@commands, substitute_lines: @substitute_lines)
        @wiring.record("substitute_command_handler", "substitute_lines", @substitute_lines)
        UseCases::GlobalCommandHandler.register(@commands, global_command: @global_command)
        @wiring.record("global_command_handler", "global_command", @global_command)
        @wiring.record("vglobal_command_handler", "global_command", @global_command)
        UseCases::DeleteCommandHandler.register(@commands, delete_lines: @delete_lines)
        @wiring.record("delete_command_handler", "delete_lines", @delete_lines)
        UseCases::LspStartCommandHandler.register(@commands, @services)
        @wiring.record("lsp_start_command_handler", "services", @services)
        UseCases::LspRestartCommandHandler.register(@commands, @services)
        @wiring.record("lsp_restart_command_handler", "services", @services)
        UseCases::MessagesCommandHandler.register(@commands, tasks, @notices)
        @wiring.record("messages_command_handler", "tasks", tasks)
        @wiring.record("messages_command_handler", "notices", @notices)
        UseCases::MoveCommandHandler.register(@commands)
        UseCases::CopyCommandHandler.register(@commands)
        UseCases::JoinCommandHandler.register(@commands)
        UseCases::ShiftCommandHandler.register(@commands)
        UseCases::NormalCommandHandler.register(@commands, handle_key: @handle_key, input: @input)
        @wiring.record("normal_command_handler", "handle_key", @handle_key)
        @wiring.record("normal_command_handler", "input", @input)
        UseCases::PrintCommandHandler.register(@commands)
        UseCases::PluginCommandHandler.register(@commands, plugins: @plugins)
        @wiring.record("plugin_command_handler", "plugins", @plugins)
        @plugins.prepare_all(value)

        @enter_command_line = UseCases::EnterCommandLine.new(plugin_ui: @plugin_ui, search_prompt: @search_prompt, command_history: @command_history)
        @wiring.record("enter_command_line", "plugin_ui", @plugin_ui)
        @wiring.record("enter_command_line", "search_prompt", @search_prompt)
        @wiring.record("enter_command_line", "command_history", @command_history)
        @cancel_command_line = UseCases::CancelCommandLine.new(plugins: @plugins, plugin_ui: @plugin_ui, search_prompt: @search_prompt, last_search: @last_search)
        @wiring.record("cancel_command_line", "plugins", @plugins)
        @wiring.record("cancel_command_line", "plugin_ui", @plugin_ui)
        @wiring.record("cancel_command_line", "search_prompt", @search_prompt)
        @wiring.record("cancel_command_line", "last_search", @last_search)
        @execute_command_line = UseCases::ExecuteCommandLine.new(runner: @runner, plugins: @plugins, plugin_ui: @plugin_ui, registers: @registers, search_prompt: @search_prompt, last_search: @last_search, command_history: @command_history, search_history: @search_history, palette: @palette)
        @wiring.record("execute_command_line", "runner", @runner)
        @wiring.record("execute_command_line", "plugins", @plugins)
        @wiring.record("execute_command_line", "plugin_ui", @plugin_ui)
        @wiring.record("execute_command_line", "registers", @registers)
        @wiring.record("execute_command_line", "search_prompt", @search_prompt)
        @wiring.record("execute_command_line", "last_search", @last_search)
        @wiring.record("execute_command_line", "command_history", @command_history)
        @wiring.record("execute_command_line", "search_history", @search_history)
        @wiring.record("execute_command_line", "palette", @palette)
        @erase_command_line = UseCases::EraseCommandLine.new(cancel_command_line: @cancel_command_line, preview_search: @preview_search)
        @wiring.record("erase_command_line", "cancel_command_line", @cancel_command_line)
        @wiring.record("erase_command_line", "preview_search", @preview_search)
        start_visual = UseCases::StartVisual.new
        reselect_visual = UseCases::ReselectVisual.new
        extend_visual = UseCases::ExtendVisual.new
        swap_visual_ends = UseCases::SwapVisualEnds.new
        shift_selection = UseCases::ShiftSelection.new
        comment_selection = UseCases::CommentSelection.new
        UseCases::MotionHandler.register(@actions, move: @move)
        UseCases::SearchHandler.register(@actions, jump_to_match: @jump_to_match)
        UseCases::OperatorHandler.register(@actions, operate: @operate, delete_selection: @delete_selection, yank_selection: @yank_selection, change_selection: @change_selection, shift_selection: shift_selection, recase_selection: @recase_selection, comment_selection: comment_selection)
        @wiring.record("operator_handler", "recase_selection", @recase_selection)
        UseCases::EditHandler.register(@actions, operate: @operate, replace_chars: UseCases::ReplaceChars.new, toggle_case: UseCases::ToggleCase.new, put_register: @put_register, join_lines: UseCases::JoinLines.new)
        UseCases::TextObjectHandler.register(@actions, extend_visual: extend_visual)
        UseCases::InsertModeHandler.register(@actions)
        UseCases::NormalModeHandler.register(@actions, leave_insert: @leave_insert, cancel_command_line: @cancel_command_line, cmdline_menu: @cmdline_menu, close_cmdline_menu: @close_cmdline_menu)
        UseCases::VisualModeHandler.register(@actions, start_visual: start_visual, reselect_visual: reselect_visual)
        UseCases::SelectionHandler.register(@actions, delete_selection: @delete_selection, yank_selection: @yank_selection, change_selection: @change_selection, join_selection: UseCases::JoinSelection.new, recase_selection: @recase_selection, insert_at_selection: UseCases::InsertAtSelection.new, put_over_selection: @put_over_selection, swap_visual_ends: swap_visual_ends)
        @wiring.record("selection_handler", "recase_selection", @recase_selection)
        UseCases::CommandLineHandler.register(@actions, enter_command_line: @enter_command_line, execute_command_line: @execute_command_line, erase_command_line: @erase_command_line, recall_history: @recall_history)
        UseCases::InsertTextHandler.register(@actions, break_line: @break_line, erase_character: @erase_character, insert_tab: @insert_tab)
        UseCases::MessageHandler.register(@actions)
        UseCases::HistoryHandler.register(@actions, undo_step: @undo_step, redo_step: @redo_step, restore_line: UseCases::RestoreLine.new, travel_history: @travel_history, repeat_last: @repeat_last)
        UseCases::WindowHandler.register(@actions, split_window: @split_window, close_window: @close_window, close_other_windows: @close_other_windows, focus_window: focus_window, quit: @quit, tabs: @tabs)
        UseCases::TabHandler.register(@actions, switch_tab: @switch_tab, switch_buffer: @switch_buffer)
        UseCases::FloatHandler.register(@actions, close_float: @close_float)
        UseCases::ScrollHandler.register(@actions, scroll_window: scroll_window)
        UseCases::SubstituteHandler.register(@actions, substitute_lines: @substitute_lines)
        @wiring.record("substitute_handler", "substitute_lines", @substitute_lines)
        UseCases::FileHandler.register(@actions, save_file: @save_file, quit_all: @quit_all, write_quit_all: @write_quit_all)
        @wiring.record("file_handler", "write_quit_all", @write_quit_all)
        UseCases::BufferHandler.register(@actions, list_buffers: @list_buffers, switch_buffer: @switch_buffer, delete_buffer: @delete_buffer)
        UseCases::CompletionHandler.register(@actions, select_completion: @select_completion, accept_completion: @accept_completion, close_completion: @close_completion, complete_word: @complete_word)
        UseCases::DocsHandler.register(@actions, request_hover: @request_hover, pin_hover: @pin_hover, toggle_reading: @toggle_reading, edit_reading_source: @edit_reading_source)
        UseCases::ReadingNavHandler.register(@actions, jump_heading: @jump_heading, show_outline: @show_outline)
        UseCases::ReadingLinkHandler.register(@actions, step_link: @step_link, follow_link: @follow_link)
        UseCases::DefinitionHandler.register(@actions, request_definition: @request_definition, choose_definition: @choose_definition, walk_jumps: @walk_jumps)
        @open_palette = UseCases::OpenPalette.new(actions: @actions, commands: @commands, keymap: @keymap, plugins: @plugins, palette: @palette, plugin_ui: @plugin_ui, search_prompt: @search_prompt)
        @wiring.record("open_palette", "actions", @actions)
        @wiring.record("open_palette", "commands", @commands)
        @wiring.record("open_palette", "keymap", @keymap)
        @wiring.record("open_palette", "plugins", @plugins)
        @wiring.record("open_palette", "palette", @palette)
        @wiring.record("open_palette", "plugin_ui", @plugin_ui)
        @wiring.record("open_palette", "search_prompt", @search_prompt)
        UseCases::PaletteHandler.register(@actions, open_palette: @open_palette, palette: @palette)
        UseCases::LayoutHandler.register(@actions, toggle_slot: @toggle_slot)
        UseCases::FoldHandler.register(@actions, operate: @operate, change_folds: UseCases::ChangeFolds.new)
        @delete_command_line_text = UseCases::DeleteCommandLineText.new(erase_command_line: @erase_command_line, preview_search: @preview_search)
        @wiring.record("delete_command_line_text", "erase_command_line", @erase_command_line)
        @wiring.record("delete_command_line_text", "preview_search", @preview_search)
        UseCases::CommandLineEditHandler.register(@actions, move_command_line_cursor: UseCases::MoveCommandLineCursor.new, delete_command_line_text: @delete_command_line_text)
        @complete_command_line = UseCases::CompleteCommandLine.new(menu: @cmdline_menu, commands: @commands, files: files, palette: @palette, search_prompt: @search_prompt, plugin_ui: @plugin_ui, open_float: @open_float, close_float: @close_float)
        @wiring.record("complete_command_line", "menu", @cmdline_menu)
        @wiring.record("complete_command_line", "commands", @commands)
        @wiring.record("complete_command_line", "files", files)
        @wiring.record("complete_command_line", "palette", @palette)
        @wiring.record("complete_command_line", "search_prompt", @search_prompt)
        @wiring.record("complete_command_line", "plugin_ui", @plugin_ui)
        @wiring.record("complete_command_line", "open_float", @open_float)
        @wiring.record("complete_command_line", "close_float", @close_float)
        UseCases::CommandLineCompleteHandler.register(@actions, complete_command_line: @complete_command_line)
        @show_key_hints = UseCases::ShowKeyHints.new(keymap: @keymap, input: @input, actions: @actions, plugins: @plugins, hints: @key_hints, open_float: @open_float, hide_key_hints: @hide_key_hints)
        @wiring.record("show_key_hints", "keymap", @keymap)
        @wiring.record("show_key_hints", "input", @input)
        @wiring.record("show_key_hints", "actions", @actions)
        @wiring.record("show_key_hints", "plugins", @plugins)
        @wiring.record("show_key_hints", "hints", @key_hints)
        @wiring.record("show_key_hints", "open_float", @open_float)
        @wiring.record("show_key_hints", "hide_key_hints", @hide_key_hints)
        UseCases::PaletteHandler::HintsHandler.register(@actions, show_key_hints: @show_key_hints)
        UseCases::ContainerRequests::LogHandler.register(@actions, logs: @logs, ui: @ui_requests, last_search: @last_search, close_float: @close_float, hints: @key_hints)
        UseCases::ContainerRequests::OpenHandler.register(@actions, logs: @logs, files: @files, probe_path: @probe_path, resolve_inside: @resolve_inside, open_file: @open_file, open_tab: @open_tab)
        UseCases::ContainerRequests::ActHandler.register(@actions, requests: @container_requests, ui: @ui_requests, logs: @logs, registers: @registers)
        UseCases::PluginActionHandler.register(@actions, plugins: @plugins)
        @wiring.record("plugin_action_handler", "plugins", @plugins)

        known = known_actions
        @keymap.add_checked(value, known)
        @pick_keymap.add_scoped(value, Domain::Keymap::PICK, known)
        @reading_keymap.add_scoped(value, Domain::Keymap::READING, known)
        @logs_keymap.add_scoped(value, Domain::Keymap::LOGS, known)
        problems = value.report
        i = 0
        while i < problems.length
          @config_errors << problems[i]
          i += 1
        end

        @start_screen = Domain::StartScreen.new
        @controller = InputController.new(terminal: terminal, clock: clock, decoder: KeyDecoder.new, handle_key: @handle_key, input: @input, start_screen: @start_screen, services: @services, show_completion: @show_completion, completion_request: completions.shared_request, show_hover: @show_hover, hover: @hover, definition: @definition, show_definition: @show_definition, show_signature: @show_signature, signature: @signature, show_key_hints: @show_key_hints, notices: @notices, plugins: @plugins, tasks: tasks, slots: @status_slots)
        @frame_presenter = FramePresenter.new(logs: @logs, input: @input, plugin_ui: @plugin_ui, cache: @cache, last_search: @last_search, search_prompt: @search_prompt, palette: @palette, start_screen: @start_screen, status_bar: StatusBar.new(plugin_ui: @plugin_ui, slots: @status_slots), tab_bar: TabBar.new(buffers: @buffers), winbar: Winbar.new(symbols: @symbols), float_painter: FloatPainter.new(cache: @cache, notices: @notices))
        @screen_presenter = ScreenPresenter.new(terminal: terminal, theme: Domain::Themes.find(@state.options.theme, @state.options.background, terminal.background), colors: terminal.colors)
      end

      # Opens the file to edit and shows its message, or, for an empty
      # path or a directory with the startscreen option on, starts the
      # start screen over the empty buffer instead (at its last frame with
      # reducedmotion, in plain glyphs when the terminal wants no color, as
      # the notifications and the progress bar are drawn);
      # an empty path otherwise opens nothing. Then lets the plugins see
      # the buffer open, lays out the windows, and shows the first
      # configuration problem, if there is one, with the count of the
      # others. The files an earlier run kept join the recent files first
      # (restore_recent_files), the one opened here going above them.
      #: (String) -> void
      def open(path)
        restore_recent_files
        options = @state.options
        @frame_presenter.plain = @terminal.no_color?
        @frame_presenter.basic_colors = @terminal.colors == Domain::ColorDepth::COLORS_16
        @state.depth_step = !@terminal.no_color? && @terminal.colors != Domain::ColorDepth::COLORS_16
        if options.startscreen && (path.empty? || @files.stat(path).directory)
          @start_screen.start(@clock.now, !options.reducedmotion, Domain::StartArt.from_depth(@terminal.no_color?, @terminal.colors == Domain::ColorDepth::COLORS_16, Carat::VERSION))
        elsif !path.empty?
          report(@state, @open_file.call(@state, path))
        end
        @plugins.observe
        @arrange_view.call(@state)
        return if @config_errors.empty?
        more = @config_errors.length - 1
        first = @config_errors[0]
        report(@state, UseCases::Outcome.failure(more > 0 ? "#{first} (and #{more} more)" : first))
      end

      # Ends the session: cancels every task still running, so the child of
      # a program task or job is ended and reaped, and writes the recent
      # files for the next run (save_recent_files), which never fails. The
      # entry point calls it on every way out of the loop.
      #: () -> void
      def close
        running = @tasks.running
        i = 0
        while i < running.length
          @tasks.cancel(running[i].id.to_i)
          i += 1
        end
        save_recent_files
        nil
      end

      # Renders the state at the given size and writes it to the terminal:
      # the size goes into the state, the plugins hear of a change first so
      # what they do about it is in this frame, ArrangeView lays the
      # windows out (so a state changed outside a key is arranged too),
      # ReadingRebuild starts the rebuild of a reading view whose width or
      # source changed, LogRebuild that of a log's rows whose width changed,
      # HighlightView brings the syntax of the visible rows up to date, the
      # frame presenter draws what the state holds, and the screen presenter
      # writes it in the palette the options name now, so :colorscheme and
      # :set theme or background repaint at once.
      #: (Integer, Integer) -> Domain::Frame
      def render(rows, cols)
        @state.resize(rows, cols)
        @plugins.resized(rows, cols)
        @arrange_view.call(@state)
        @reading_rebuild.watch
        @log_rebuild.watch
        @highlight_view.call(@state)
        frame = @frame_presenter.call(@state)
        options = @state.options
        @screen_presenter.use_theme(options.theme, options.background)
        @screen_presenter.present(frame)
        frame
      end

      private

      # Adds the files an earlier run kept to the recent files: reads the
      # state file under the home directory (RecentFilesText), at most
      # RecentFilesText::LIMIT bytes, and gives the paths it holds to
      # BufferList#restore_recent. It never fails: no home directory, a
      # missing file, one that is a directory or a FIFO or cannot be read,
      # and a line that is not a usable path all read as no paths.
      #: () -> void
      def restore_recent_files
        path = Domain::RecentFilesText.location(@files.home)
        return if path.empty?
        text = +""
        begin
          text = @files.read(path, Domain::RecentFilesText::LIMIT)
        rescue StandardError
          return
        end
        @buffers.restore_recent(Domain::RecentFilesText.parse(text, Domain::BufferList::RECENT_LIMIT))
      end

      # Writes the recent files to the state file under the home directory,
      # creating the directories above it with mode 0700, so the next run
      # lists them again. The text goes to a new file of mode 0600 beside
      # the state file, which any file or link left there is removed
      # before, and replaces the state file by a rename, which never writes
      # through a link and never shows a half-written list. Nothing is
      # written with no home directory or no recent file. It never fails: a
      # directory or file that cannot be made or written, a read-only home
      # included, is skipped, since the editor is ending and the list is a
      # convenience.
      #: () -> void
      def save_recent_files
        home = @files.home.to_s
        path = Domain::RecentFilesText.location(home)
        text = Domain::RecentFilesText.render(@buffers.recent)
        return nil if path.empty? || text.empty?
        temporary = "#{path}.tmp"
        begin
          make_state_directories(home)
          remove_leftover(temporary)
          @files.create_private(temporary, text)
          @files.rename(temporary, path)
        rescue StandardError
          remove_leftover(temporary)
        end
        nil
      end

      # Removes what is at path, a symbolic link included, which stat sees
      # even when it leads nowhere; a failure is ignored, the caller's
      # next step then failing as it would.
      #: (String) -> void
      def remove_leftover(path)
        begin
          @files.delete(path) if @files.stat(path).exists
        rescue StandardError
          return nil
        end
        nil
      end

      # Makes the directories of the state file below home that are not
      # there yet, one at a time with mode 0700, the port having no
      # recursive make.
      #: (String) -> void
      def make_state_directories(home)
        names = Domain::RecentFilesText::DIRECTORY.split("/")
        dir = home
        i = 0
        while i < names.length
          dir = "#{dir}/#{names[i]}"
          @files.mkdir_private(dir) unless @files.exist?(dir)
          i += 1
        end
        nil
      end

      # The action names a binding may use: every name the action table
      # registered and every action a registered plugin declares.
      #: () -> Hash[String, bool]
      def known_actions
        known = {}
        names = @actions.names
        i = 0
        while i < names.length
          known[names[i]] = true
          i += 1
        end
        names = @plugins.action_names
        i = 0
        while i < names.length
          known[names[i]] = true
          i += 1
        end
        known
      end
    end
  end
end
