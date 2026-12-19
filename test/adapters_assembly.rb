require_relative "../carat/test_support"
require_relative "../carat/testing"
require_relative "../carat/plugins/hello/plugin"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module AdaptersAssemblyTest
  # The labels of the holders whose object is not the expected one, by
  # identity: equal values are not enough, since a keyword default would
  # build a second object that compares equal while sharing nothing.
  #: (untyped, Array[untyped]) -> Array[untyped] # a table value is mixed
  def self.strangers(expected, holders)
    out = []
    holders.each { |label, held| out << label unless held.equal?(expected) }
    out
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_assembly")

    files = Carat::Doubles::MemoryFiles.new
    files.put("a.txt", "one\ntwo\n")
    h = Carat::Doubles::EditorHarness.with_plugins(files, 24, 80, [Carat::Plugins::Hello::Plugin.new])
    h.open("a.txt")
    a = h.assembly
    host = a.plugins

    # The guard checks itself: a second object of the same kind is a
    # stranger, the same object is not.
    t.assert_equal([["second"], []], [strangers(a.buffers, [["second", Carat::Domain::BufferList.new(tabs: a.tabs)]]), strangers(a.buffers, [["same", a.buffers]])], "strangers tells a second object from the shared one")

    # A holder without readers is read through the wiring ledger the
    # assembly fills: a pair it never recorded is a stranger. That each
    # record is of the object the holder's construction passes is lint's
    # check.
    w = a.wiring
    t.assert_equal(["unrecorded"], strangers(a.keymap, [["unrecorded", w.held("hide_key_hints", "keymap")]]), "the ledger answers no object for a pair it never recorded")

    # Each shared object is one instance, held by every collaborator that
    # needs it.
    t.assert_equal([], strangers(a.buffers, [
      ["open_file", w.held("open_file", "buffers")], ["save_all", w.held("save_all", "buffers")], ["quit", w.held("quit", "buffers")], ["quit_all", w.held("quit_all", "buffers")],
      ["close_window", w.held("close_window", "buffers")], ["close_other_windows", w.held("close_other_windows", "buffers")], ["split_window", w.held("split_window", "buffers")],
      ["open_side_window", w.held("open_side_window", "buffers")], ["toggle_slot", w.held("toggle_slot", "buffers")], ["open_tab", w.held("open_tab", "buffers")], ["close_tab", w.held("close_tab", "buffers")],
      ["close_other_tabs", w.held("close_other_tabs", "buffers")], ["rename_path", w.held("rename_path", "buffers")], ["delete_path", w.held("delete_path", "buffers")],
      ["registry", w.held("registry", "buffers")], ["events", w.held("events", "buffers")], ["git_requests", w.held("git_requests", "buffers")], ["buffer_requests", w.held("buffer_requests", "buffers")],
      ["window_requests", w.held("window_requests", "buffers")], ["container_requests", w.held("container_requests", "buffers")], ["list_buffers", w.held("list_buffers", "buffers")], ["switch_buffer", w.held("switch_buffer", "buffers")],
      ["delete_buffer", w.held("delete_buffer", "buffers")], ["arrange_view", w.held("arrange_view", "buffers")], ["tab_bar", a.frame_presenter.tab_bar.buffers], ["pin_hover", w.held("pin_hover", "buffers")], ["toggle_reading", w.held("toggle_reading", "buffers")]
    ]), "the buffer list")
    t.assert_equal([], strangers(a.completion_menu, [
      ["handle_key", w.held("handle_key", "completion")], ["show_completion", w.held("show_completion", "menu")], ["close_completion", w.held("close_completion", "menu")], ["show_docs", w.held("show_docs", "menu")],
      ["open_popup", w.held("open_popup", "menu")], ["select_completion", w.held("select_completion", "menu")], ["accept_completion", w.held("accept_completion", "menu")], ["complete_word", w.held("complete_word", "menu")]
    ]), "the completion menu")
    t.assert_equal([true, true], [w.held("handle_key", "show_completion").equal?(a.show_completion), w.held("show_completion", "source").equal?(h.completions)], "the key handler holds the one ShowCompletion, over the source the harness gave")
    t.assert_equal([true, true], [w.held("handle_key", "close_completion").equal?(a.close_completion), w.held("show_completion", "close_completion").equal?(a.close_completion)], "the key handler and ShowCompletion hold the one CloseCompletion")
    t.assert_equal([], strangers(a.close_float, [["close_completion", w.held("close_completion", "close_float")], ["show_docs", w.held("show_docs", "close_float")], ["open_popup", w.held("open_popup", "close_float")]]), "the close float use case, in the completion closer")
    t.assert_equal([true, true, true], [w.held("show_docs", "source").equal?(h.completions), w.held("show_docs", "open_float").equal?(w.held("open_popup", "open_float")), w.held("show_docs", "close_float").equal?(w.held("open_popup", "close_float"))], "the documentation float shares the popup's source and float use cases")
    t.assert_equal([true, true, true, true], [w.held("complete_word", "open_popup").equal?(w.held("show_completion", "open_popup")), w.held("complete_word", "menu").equal?(a.completion_menu), w.held("complete_word", "close_completion").equal?(a.close_completion), w.held("complete_word", "buffers").equal?(a.buffers)], "keyword completion shares the popup, its menu, its closing, and the buffer list")
    t.assert_equal([true, true, true], [w.held("show_completion", "open_popup").equal?(a.open_popup), w.held("show_completion", "show_docs").equal?(a.show_docs), w.held("complete_word", "open_popup").equal?(a.open_popup)], "ShowCompletion and CompleteWord hold the one OpenCompletionPopup, ShowCompletion the one ShowCompletionDocs")
    t.assert_equal([], strangers(a.close_completion, [["accept_completion", w.held("accept_completion", "close_completion")], ["open_popup", w.held("open_popup", "close_completion")]]), "the one CloseCompletion, in the acceptance and the popup")
    t.assert_equal([], strangers(a.open_float, [["show_docs", w.held("show_docs", "open_float")], ["open_popup", w.held("open_popup", "open_float")]]), "the open float use case, in the completion floats")
    t.assert_equal([], strangers(a.last_change, [["accept_completion", w.held("accept_completion", "last_change")]]), "the last change, in the completion acceptance")
    t.assert_equal([true, true], [a.controller.show_completion.equal?(a.show_completion), a.services.completion.equal?(h.completions.shared_request)], "the input controller holds the one ShowCompletion and the gateway the source's request")
    t.assert_equal([], strangers(a.hover, [
      ["services", a.services.hover], ["request_hover", w.held("request_hover", "hover")], ["show_hover", w.held("show_hover", "hover")],
      ["follow_hover", w.held("follow_hover", "hover")], ["pin_hover", w.held("pin_hover", "hover")], ["handle_key", w.held("handle_key", "hover")], ["input_controller", a.controller.hover]
    ]), "the hover request")
    t.assert_equal([], strangers(h.completions.shared_request, [["services", a.services.completion], ["input_controller", a.controller.completion_request]]), "the completion request")
    t.assert_equal([], strangers(a.symbols, [
      ["services", a.services.symbols], ["winbar", a.frame_presenter.winbar.symbols]
    ]), "the symbol request")
    t.assert_equal([], strangers(a.signature, [
      ["services", a.services.signature], ["request_signature", w.held("request_signature", "signature")], ["show_signature", w.held("show_signature", "signature")],
      ["follow_signature", w.held("follow_signature", "signature")], ["handle_key", w.held("handle_key", "signature")], ["controller", a.controller.signature]
    ]), "the signature request")
    t.assert_equal([true, true, true], [a.controller.show_signature.equal?(a.show_signature), w.held("handle_key", "request_signature").equal?(a.request_signature), w.held("handle_key", "follow_signature").equal?(a.follow_signature)], "the input controller holds the one ShowSignature and the key handler the one RequestSignature and FollowSignature")
    t.assert_equal([true, true], [a.controller.show_hover.equal?(a.show_hover), w.held("handle_key", "follow_hover").equal?(a.follow_hover)], "the input controller holds the one ShowHover and the key handler the one FollowHover")
    t.assert_equal([], strangers(a.definition, [
      ["services", a.services.definition], ["request_definition", w.held("request_definition", "definition")], ["visit_target", w.held("visit_target", "definition")],
      ["show_definition", w.held("show_definition", "definition")], ["choose_definition", w.held("choose_definition", "definition")], ["follow_definition", w.held("follow_definition", "definition")],
      ["handle_key", w.held("handle_key", "definition")], ["input_controller", a.controller.definition]
    ]), "the definition request")
    t.assert_equal([true, true, true], [a.controller.show_definition.equal?(a.show_definition), w.held("handle_key", "follow_definition").equal?(a.follow_definition), w.held("show_definition", "visit_target").equal?(a.visit_target)], "the input controller holds the one ShowDefinition and the key handler the one FollowDefinition")
    t.assert_true(w.held("show_definition", "pick_keymap").equal?(a.pick_keymap), "ShowDefinition holds the one pick list keymap")
    t.assert_equal([true, true, true, true], [w.held("toggle_reading", "keymap").equal?(a.reading_keymap), w.held("toggle_reading", "format_reading").equal?(a.format_reading), w.held("edit_reading_source", "toggle_reading").equal?(a.toggle_reading), w.held("edit_reading_source", "last_change").equal?(a.last_change)], "ToggleReading holds the one reading keymap and FormatReading, and EditReadingSource the one ToggleReading and LastChange")
    t.assert_equal([true, true, true], [a.reading_rebuild.state.equal?(a.state), a.reading_rebuild.tasks.equal?(a.tasks), a.reading_rebuild.format_reading.equal?(a.format_reading)], "ReadingRebuild holds the one state, the one async port, and the one FormatReading")
    t.assert_equal([true, true, true], [a.log_rebuild.state.equal?(a.state), a.log_rebuild.tasks.equal?(a.tasks), a.log_rebuild.is_a?(Carat::Adapters::ReadingRebuild::LogRebuild)], "LogRebuild, nested in ReadingRebuild, holds the one state and the one async port")
    t.assert_equal(true, a.log_rebuild.last_search.equal?(a.last_search), "LogRebuild holds the one last search, which the record filter makes")
    t.assert_equal([true, true, true, true, true], [w.held("jump_heading", "land_on_heading").equal?(a.land_on_heading), w.held("choose_definition", "land_on_heading").equal?(a.land_on_heading), w.held("show_outline", "definition").equal?(a.definition), w.held("show_outline", "open_definition_float").equal?(a.open_definition_float), w.held("show_outline", "pick_keymap").equal?(a.pick_keymap)], "JumpHeading and ChooseDefinition hold the one LandOnHeading and ShowOutline the one request, float opener, and pick list keymap")
    t.assert_equal([true, true, true, true, true, true, true], [w.held("follow_link", "buffers").equal?(a.buffers), w.held("follow_link", "files").equal?(h.files), w.held("follow_link", "probe_path").equal?(a.probe_path), w.held("follow_link", "open_file").equal?(a.open_file), w.held("follow_link", "resolve_inside").equal?(a.resolve_inside), w.held("follow_link", "toggle_reading").equal?(a.toggle_reading), w.held("follow_link", "land_on_heading").equal?(a.land_on_heading)], "FollowLink holds the one buffer list, file port, path probe, file opener, root check, reading toggle, and heading lander")
    t.assert_equal([], strangers(a.visit_target, [["show_definition", w.held("show_definition", "visit_target")], ["choose_definition", w.held("choose_definition", "visit_target")]]), "the one target visitor")
    t.assert_equal([], strangers(a.open_definition_float, [["visit_target", w.held("visit_target", "open_definition_float")], ["show_definition", w.held("show_definition", "open_definition_float")]]), "the one definition float opener")
    t.assert_equal([], strangers(a.open_float, [["open_definition_float", w.held("open_definition_float", "open_float")]]), "the open float use case, in the definitions")
    t.assert_equal([], strangers(a.close_float, [["show_definition", w.held("show_definition", "close_float")], ["choose_definition", w.held("choose_definition", "close_float")], ["follow_definition", w.held("follow_definition", "close_float")], ["show_outline", w.held("show_outline", "close_float")]]), "the close float use case, in the definitions")
    t.assert_equal([], strangers(a.buffers, [["visit_target", w.held("visit_target", "buffers")], ["walk_jumps", w.held("walk_jumps", "buffers")]]), "the buffer list, in the definitions")
    t.assert_equal([], strangers(h.files, [["visit_target", w.held("visit_target", "files")], ["show_definition", w.held("show_definition", "files")], ["resolve_inside", w.held("resolve_inside", "files")]]), "the file port, in the definitions")
    t.assert_equal([true, true, true], [w.held("visit_target", "probe_path").equal?(a.probe_path), w.held("visit_target", "open_file").equal?(a.open_file), w.held("visit_target", "resolve_inside").equal?(a.resolve_inside)], "the target visitor holds the one ProbePath, OpenFile, and ResolveInside")
    t.assert_equal([], strangers(a.tabs, [
      ["state", a.state.tabs], ["buffers", a.buffers.tabs], ["feed", a.buffers.feed.tabs], ["quit", w.held("quit", "tabs")],
      ["close_window", w.held("close_window", "tabs")], ["split_window", w.held("split_window", "tabs")], ["open_side_window", w.held("open_side_window", "tabs")],
      ["open_tab", w.held("open_tab", "tabs")], ["close_tab", w.held("close_tab", "tabs")], ["close_other_tabs", w.held("close_other_tabs", "tabs")],
      ["close_other_windows", w.held("close_other_windows", "tabs")], ["list_buffers", w.held("list_buffers", "tabs")], ["delete_buffer", w.held("delete_buffer", "tabs")],
      ["switch_tab", w.held("switch_tab", "tabs")], ["registry", w.held("registry", "tabs")], ["events", w.held("events", "tabs")], ["window_requests", w.held("window_requests", "tabs")]
    ]), "the tab list")
    t.assert_equal([], strangers(a.state, [
      ["registry", w.held("registry", "state")], ["events", w.held("events", "state")],
      ["buffer_requests", w.held("buffer_requests", "state")], ["window_requests", w.held("window_requests", "state")], ["ui_requests", w.held("ui_requests", "state")], ["git_requests", w.held("git_requests", "state")]
    ]), "the editor state")
    t.assert_equal([], strangers(a.registers, [
      ["operate", w.held("operate", "registers")], ["put_register", w.held("put_register", "registers")], ["delete_selection", w.held("delete_selection", "registers")],
      ["yank_selection", w.held("yank_selection", "registers")], ["change_selection", w.held("change_selection", "registers")], ["put_over_selection", w.held("put_over_selection", "registers")],
      ["execute_command_line", w.held("execute_command_line", "registers")], ["leave_insert", w.held("leave_insert", "registers")], ["substitute_lines", w.held("substitute_lines", "registers")],
      ["global_command", w.held("global_command", "registers")], ["delete_lines", w.held("delete_lines", "registers")], ["find_match", w.held("find_match", "registers")]
    ]), "the registers")
    t.assert_equal([], strangers(a.last_change, [
      ["dispatcher", w.held("dispatcher", "last_change")], ["repeat_last", w.held("repeat_last", "last_change")],
      ["insert_text", w.held("insert_text", "last_change")], ["leave_insert", w.held("leave_insert", "last_change")],
      ["break_line", w.held("break_line", "last_change")], ["erase_character", w.held("erase_character", "last_change")], ["insert_tab", w.held("insert_tab", "last_change")]
    ]), "the last change")
    t.assert_equal([], strangers(a.buffers.feed, [["dispatcher", w.held("dispatcher", "feed")], ["paste_text", w.held("paste_text", "feed")]]), "the buffer feed")
    t.assert_equal([], strangers(a.last_find, [["move", w.held("move", "last_find")], ["operate", w.held("operate", "last_find")]]), "the last find")
    t.assert_equal([], strangers(a.keymap, [["handle_key", w.held("handle_key", "keymap")], ["registry", w.held("registry", "keymap")]]), "the keymap")
    t.assert_equal([], strangers(a.input, [["handle_key", w.held("handle_key", "input")], ["normal_command_handler", w.held("normal_command_handler", "input")], ["controller", a.controller.input], ["frame_presenter", a.frame_presenter.input], ["ui_requests", w.held("ui_requests", "input")]]), "the input state")
    t.assert_equal([], strangers(a.plugin_ui, [
      ["host", w.held("plugins", "plugin_ui")], ["registry", w.held("registry", "plugin_ui")], ["ui_requests", w.held("ui_requests", "plugin_ui")],
      ["enter_command_line", w.held("enter_command_line", "plugin_ui")], ["cancel_command_line", w.held("cancel_command_line", "plugin_ui")],
      ["execute_command_line", w.held("execute_command_line", "plugin_ui")], ["frame_presenter", a.frame_presenter.plugin_ui], ["status_bar", a.frame_presenter.status_bar.plugin_ui], ["recall_history", w.held("recall_history", "plugin_ui")], ["handle_key", w.held("handle_key", "plugin_ui")]
    ]), "the plugin UI state")
    t.assert_equal([], strangers(a.status_slots, [["status_bar", a.frame_presenter.status_bar.slots], ["controller", a.controller.slots]]), "the status slots")
    t.assert_equal([], strangers(host, [
      ["save_file", w.held("save_file", "plugins")], ["cancel_command_line", w.held("cancel_command_line", "plugins")],
      ["execute_command_line", w.held("execute_command_line", "plugins")], ["handle_key", w.held("handle_key", "plugins")],
      ["controller", a.controller.plugins], ["plugin_action_handler", w.held("plugin_action_handler", "plugins")], ["plugin_command_handler", w.held("plugin_command_handler", "plugins")]
    ]), "the plugin host")
    action = a.actions.find("plugin.hello.greet")
    command = a.commands.find("Hello")
    t.assert_equal([true, true], [action.is_a?(Carat::UseCases::PluginActionHandler), command.is_a?(Carat::UseCases::PluginCommandHandler)], "the plugin handlers are registered")
    t.assert_equal([], strangers(a.runner, [["execute_command_line", w.held("execute_command_line", "runner")], ["ui_requests", w.held("ui_requests", "runner")], ["global_command", w.held("global_command", "runner")]]), "the command runner")
    t.assert_true(a.runner.is_a?(Carat::UseCases::ExecuteEx), "the command runner is the ex runner")
    t.assert_equal([], strangers(a.open_file, [["split_window", w.held("split_window", "open_file")], ["open_tab", w.held("open_tab", "open_file")], ["window_requests", w.held("window_requests", "open_file")]]), "the open file use case")
    t.assert_equal([], strangers(a.open_side_window, [["window_requests", w.held("window_requests", "open_side_window")]]), "the open side window use case")
    t.assert_equal([], strangers(a.split_window, [["window_requests", w.held("window_requests", "split_window")], ["pin_hover", w.held("pin_hover", "split_window")]]), "the split window use case")
    t.assert_equal([], strangers(a.open_tab, [["window_requests", w.held("window_requests", "open_tab")]]), "the open tab use case")
    t.assert_equal([], strangers(a.tabs, [["open_float", w.held("open_float", "tabs")], ["close_float", w.held("close_float", "tabs")]]), "the float use cases hold the tab list")
    t.assert_equal([], strangers(a.probe_path, [["open_file", w.held("open_file", "probe_path")], ["make_path", w.held("make_path", "probe_path")], ["rename_path", w.held("rename_path", "probe_path")], ["delete_path", w.held("delete_path", "probe_path")], ["file_requests", w.held("file_requests", "probe_path")]]), "the file operations")
    t.assert_equal([], strangers(a.resolve_inside, [["make_path", w.held("make_path", "resolve_inside")], ["rename_path", w.held("rename_path", "resolve_inside")], ["delete_path", w.held("delete_path", "resolve_inside")]]), "the containment check of the file operations")
    t.assert_equal([], strangers(a.handle_key, [["controller", a.controller.handle_key], ["normal_command_handler", w.held("normal_command_handler", "handle_key")]]), "the key handler")
    t.assert_equal([], strangers(a.last_substitute, [["substitute_lines", w.held("substitute_lines", "last_substitute")], ["global_command", w.held("global_command", "last_substitute")], ["find_match", w.held("find_match", "last_substitute")], ["preview_search", w.held("preview_search", "last_substitute")], ["set_command_handler", w.held("set_command_handler", "last_substitute")]]), "the last substitute, in the substitute, the global, and the searches")
    t.assert_equal([], strangers(a.last_search, [["find_match", w.held("find_match", "last_search")], ["jump_to_match", w.held("jump_to_match", "last_search")], ["substitute_lines", w.held("substitute_lines", "last_search")], ["global_command", w.held("global_command", "last_search")], ["preview_search", w.held("preview_search", "last_search")], ["cancel_command_line", w.held("cancel_command_line", "last_search")], ["execute_command_line", w.held("execute_command_line", "last_search")], ["frame_presenter", a.frame_presenter.last_search], ["set_command_handler", w.held("set_command_handler", "last_search")], ["nohlsearch_command_handler", w.held("nohlsearch_command_handler", "last_search")]]), "the last search, in the searches and the substitute")
    t.assert_equal([], strangers(a.search_history, [["find_match", w.held("find_match", "search_history")], ["substitute_lines", w.held("substitute_lines", "search_history")], ["global_command", w.held("global_command", "search_history")], ["open_search_prompt", w.held("open_search_prompt", "search_history")], ["recall_history", w.held("recall_history", "search_history")], ["execute_command_line", w.held("execute_command_line", "search_history")]]), "the search history, in the searches and the substitute")
    substitute = a.commands.find("s")
    repeat = a.actions.find("substitute.repeat")
    shared = []
    shared << "s" unless substitute.is_a?(Carat::UseCases::SubstituteCommandHandler) && w.held("substitute_command_handler", "substitute_lines").equal?(a.substitute_lines)
    shared << "&" unless repeat.is_a?(Carat::UseCases::SubstituteHandler) && w.held("substitute_handler", "substitute_lines").equal?(a.substitute_lines)
    t.assert_equal([], shared, "the substitute use case behind :s and &")
    recaser = a.actions.find("operator.swap_case")
    visual_recaser = a.actions.find("visual.toggle_case")
    recase_shared = []
    recase_shared << "operator" unless recaser.is_a?(Carat::UseCases::OperatorHandler) && w.held("operator_handler", "recase_selection").equal?(a.recase_selection)
    recase_shared << "visual" unless visual_recaser.is_a?(Carat::UseCases::SelectionHandler) && w.held("selection_handler", "recase_selection").equal?(a.recase_selection)
    t.assert_equal([], recase_shared, "the case operators and the visual case keys share the one RecaseSelection")
    global_handler = a.commands.find("g")
    vglobal = a.commands.find("v")
    delete = a.commands.find("d")
    shared = []
    shared << "g" unless global_handler.is_a?(Carat::UseCases::GlobalCommandHandler) && w.held("global_command_handler", "global_command").equal?(a.global_command)
    shared << "v" unless vglobal.is_a?(Carat::UseCases::GlobalCommandHandler) && w.held("vglobal_command_handler", "global_command").equal?(a.global_command)
    shared << "d" unless delete.is_a?(Carat::UseCases::DeleteCommandHandler) && w.held("delete_command_handler", "delete_lines").equal?(a.delete_lines)
    t.assert_equal([], shared, "the global and delete use cases behind :g, :v, and :d")
    t.assert_equal([], strangers(a.command_history, [["recall_history", w.held("recall_history", "command_history")], ["enter_command_line", w.held("enter_command_line", "command_history")], ["execute_command_line", w.held("execute_command_line", "command_history")]]), "the command history")
    t.assert_equal([], strangers(a.search_prompt, [
      ["open_search_prompt", w.held("open_search_prompt", "search_prompt")], ["preview_search", w.held("preview_search", "search_prompt")], ["recall_history", w.held("recall_history", "search_prompt")],
      ["enter_command_line", w.held("enter_command_line", "search_prompt")], ["cancel_command_line", w.held("cancel_command_line", "search_prompt")], ["execute_command_line", w.held("execute_command_line", "search_prompt")],
      ["handle_key", w.held("handle_key", "search_prompt")], ["frame_presenter", a.frame_presenter.search_prompt]
    ]), "the search prompt")
    t.assert_equal([], strangers(a.preview_search, [["recall_history", w.held("recall_history", "preview_search")], ["edit_command_line", w.held("edit_command_line", "preview_search")], ["erase_command_line", w.held("erase_command_line", "preview_search")], ["delete_command_line_text", w.held("delete_command_line_text", "preview_search")]]), "the search preview use case")
    t.assert_equal([], strangers(a.cancel_command_line, [["erase_command_line", w.held("erase_command_line", "cancel_command_line")]]), "the cancel command line use case, in the erasing of the command line")
    t.assert_equal([], strangers(a.erase_command_line, [["delete_command_line_text", w.held("delete_command_line_text", "erase_command_line")]]), "the deleting of command line text holds the one EraseCommandLine")
    second_erase = Carat::UseCases::EraseCommandLine.new(cancel_command_line: a.cancel_command_line, preview_search: a.preview_search)
    t.assert_equal(["delete_command_line_text"], strangers(second_erase, [["delete_command_line_text", w.held("delete_command_line_text", "erase_command_line")]]), "a second EraseCommandLine is not the one the deleting of command line text holds")
    t.assert_equal([], strangers(a.open_search_prompt, [["handle_key", w.held("handle_key", "open_search_prompt")]]), "the open search prompt use case")
    t.assert_equal([], strangers(a.find_match, [["jump_to_match", w.held("jump_to_match", "find_match")], ["operate", w.held("operate", "find_match")]]), "the find match use case")
    t.assert_equal([], strangers(a.walk_history, [["undo_step", w.held("undo_step", "walk_history")], ["redo_step", w.held("redo_step", "walk_history")], ["undo_to_state", w.held("undo_to_state", "walk_history")], ["travel_history", w.held("travel_history", "walk_history")]]), "the undo history walk")
    t.assert_equal([], strangers(a.save_file, [["save_all", w.held("save_all", "save_file")]]), "the save file use case")
    t.assert_equal([], strangers(a.save_all, [["write_quit_all", w.held("write_quit_all", "save_all")]]), "the save all use case, in write quit all")
    t.assert_equal([], strangers(a.quit_all, [["write_quit_all", w.held("write_quit_all", "quit_all")]]), "the quit all use case, in write quit all")
    t.assert_equal([], strangers(a.open_float, [["show_hover", w.held("show_hover", "open_float")]]), "the open float use case, in the hover")
    t.assert_equal([], strangers(a.open_float, [["show_signature", w.held("show_signature", "open_float")]]), "the open float use case, in the signature")
    t.assert_equal([], strangers(a.close_float, [["show_signature", w.held("show_signature", "close_float")], ["follow_signature", w.held("follow_signature", "close_float")]]), "the close float use case, in the signature")
    t.assert_equal([], strangers(a.close_float, [["show_hover", w.held("show_hover", "close_float")], ["follow_hover", w.held("follow_hover", "close_float")], ["pin_hover", w.held("pin_hover", "close_float")]]), "the close float use case, in the hover")
    t.assert_equal([], strangers(a.key_hints, [["show_key_hints", w.held("show_key_hints", "hints")], ["hide_key_hints", w.held("hide_key_hints", "hints")]]), "the key hints")
    t.assert_equal([], strangers(a.palette, [["handle_key", w.held("handle_key", "palette")], ["execute_command_line", w.held("execute_command_line", "palette")], ["frame_presenter", a.frame_presenter.palette], ["open_palette", w.held("open_palette", "palette")], ["follow_palette", w.held("follow_palette", "palette")]]), "the command palette")
    t.assert_equal([true, true, true, true], [w.held("handle_key", "hide_key_hints").equal?(a.hide_key_hints), w.held("show_key_hints", "hide_key_hints").equal?(a.hide_key_hints), w.held("handle_key", "follow_palette").equal?(a.follow_palette), a.controller.show_key_hints.equal?(a.show_key_hints)], "the key handler and the key hints hold the one HideKeyHints, the key handler the one FollowPalette, the input controller the one ShowKeyHints")
    t.assert_equal([], strangers(a.keymap, [["show_key_hints", w.held("show_key_hints", "keymap")], ["open_palette", w.held("open_palette", "keymap")]]), "the keymap, in the key hints and the palette")
    t.assert_equal([], strangers(a.input, [["show_key_hints", w.held("show_key_hints", "input")]]), "the input state, in the key hints")
    t.assert_equal([], strangers(a.tasks, [["controller", a.controller.tasks], ["messages_command_handler", w.held("messages_command_handler", "tasks")], ["task_requests", w.held("task_requests", "tasks")], ["git_requests", w.held("git_requests", "tasks")], ["container_requests", w.held("container_requests", "tasks")]]), "the async port, in the input controller")
    t.assert_equal([], strangers(a.plugins, [["show_key_hints", w.held("show_key_hints", "plugins")], ["open_palette", w.held("open_palette", "plugins")]]), "the plugin host, in the key hints and the palette")
    t.assert_equal([], strangers(a.commands, [["open_palette", w.held("open_palette", "commands")]]), "the ex table, in the palette")
    t.assert_equal([], strangers(a.plugin_ui, [["open_palette", w.held("open_palette", "plugin_ui")]]), "the plugin UI, in the palette")
    t.assert_equal([], strangers(a.search_prompt, [["open_palette", w.held("open_palette", "search_prompt")]]), "the search prompt, in the palette")
    t.assert_equal([], strangers(a.open_float, [["show_key_hints", w.held("show_key_hints", "open_float")], ["follow_palette", w.held("follow_palette", "open_float")]]), "the open float use case, in the key hints and the palette")
    t.assert_equal([], strangers(a.close_float, [["hide_key_hints", w.held("hide_key_hints", "close_float")], ["follow_palette", w.held("follow_palette", "close_float")]]), "the close float use case, in the key hints and the palette")
    t.assert_equal([], strangers(a.cmdline_menu, [["handle_key", w.held("handle_key", "cmdline_menu")], ["close_cmdline_menu", w.held("close_cmdline_menu", "menu")], ["complete_command_line", w.held("complete_command_line", "menu")]]), "the command line's completion menu")
    t.assert_equal([], strangers(a.close_cmdline_menu, [["handle_key", w.held("handle_key", "close_cmdline_menu")]]), "the close command line menu use case, in the key handler")
    t.assert_equal([], strangers(a.close_float, [["close_cmdline_menu", w.held("close_cmdline_menu", "close_float")], ["complete_command_line", w.held("complete_command_line", "close_float")]]), "the close float use case, in the command line's completion")
    t.assert_equal([], strangers(a.open_float, [["complete_command_line", w.held("complete_command_line", "open_float")]]), "the open float use case, in the command line's completion")
    t.assert_equal([], strangers(a.commands, [["complete_command_line", w.held("complete_command_line", "commands")]]), "the ex table, in the command line's completion")
    t.assert_equal([], strangers(a.palette, [["complete_command_line", w.held("complete_command_line", "palette")]]), "the command palette, in the command line's completion")
    t.assert_equal([], strangers(a.search_prompt, [["complete_command_line", w.held("complete_command_line", "search_prompt")]]), "the search prompt, in the command line's completion")
    t.assert_equal([], strangers(a.plugin_ui, [["complete_command_line", w.held("complete_command_line", "plugin_ui")]]), "the plugin UI, in the command line's completion")
    t.assert_equal([], strangers(a.actions, [["show_key_hints", w.held("show_key_hints", "actions")], ["open_palette", w.held("open_palette", "actions")]]), "the action table, in the key hints and the palette")
    t.assert_equal([], strangers(a.actions, [["dispatcher", w.held("dispatcher", "actions")], ["handle_key", w.held("handle_key", "actions")], ["repeat_last", w.held("repeat_last", "actions")]]), "the action table")
    t.assert_equal([], strangers(a.dispatcher, [["handle_key", w.held("handle_key", "dispatcher")]]), "the dispatcher")
    t.assert_equal([], strangers(a.leave_insert, [["repeat_last", w.held("repeat_last", "leave_insert")]]), "the leave insert use case, in the repeat of the last change")
    t.assert_equal([], strangers(a.paste_text, [["handle_key", w.held("handle_key", "paste_text")]]), "the paste text use case, in the key handler")
    t.assert_equal([], strangers(a.registers, [["register_command_handler", w.held("register_command_handler", "registers")]]), "the registers, in the register listing")
    t.assert_equal([], strangers(a.buffers.feed, [["set_command_handler", w.held("set_command_handler", "feed")]]), "the buffer feed, in the set command")
    t.assert_equal([], strangers(a.insert_text, [["handle_key", w.held("handle_key", "insert_text")], ["repeat_last", w.held("repeat_last", "insert_text")]]), "the insert text use case")
    t.assert_equal([], strangers(a.edit_command_line, [["handle_key", w.held("handle_key", "command_line")]]), "the command line editor")
    t.assert_equal([], strangers(a.cache, [["arrange_view", w.held("arrange_view", "cache")], ["frame_presenter", a.frame_presenter.cache], ["float_painter", a.frame_presenter.float_painter.cache]]), "the line cache")
    t.assert_equal([], strangers(a.start_screen, [["controller", a.controller.start_screen], ["frame_presenter", a.frame_presenter.start_screen]]), "the start screen")
    t.assert_equal([], strangers(a.notices, [["controller", a.controller.notices], ["float_painter", a.frame_presenter.float_painter.notices], ["services", a.services.notices], ["messages_command_handler", w.held("messages_command_handler", "notices")]]), "the notifications")
    t.assert_equal([true, true], [a.notices.message_history.equal?(a.message_history), a.state.message_history.equal?(a.message_history)], "the notifications and the state keep the one message history")
    t.assert_equal([], strangers(a.arrange_view, [["handle_key", w.held("handle_key", "arrange_view")]]), "the arrange view use case")
    t.assert_equal([], strangers(a.syntax, [["highlight_view", w.held("highlight_view", "syntax")], ["format_docs", w.held("format_docs", "syntax")]]), "the plugins as tokenizers")
    t.assert_equal([], strangers(a.row_count, [["highlight_view", w.held("highlight_view", "row_count")]]), "the count of rows tokenized, in the highlighter")
    t.assert_equal([], strangers(a.format_docs, [["show_hover", w.held("show_hover", "format_docs")], ["show_docs", w.held("show_docs", "format_docs")], ["format_reading", w.held("format_reading", "format_docs")]]), "the one documentation formatter")
    t.assert_equal([], strangers(a.registry, [["plugin_syntax", w.held("syntax", "registry")]]), "the plugin registry, in the tokenizer part")

    # The plugin host holds the parts the assembly builds for it, one
    # instance each, and the parts that share them hold the same ones.
    t.assert_equal([], strangers(a.registry, [["plugin_host", w.held("plugins", "registry")], ["events", w.held("events", "registry")], ["buffer_requests", w.held("buffer_requests", "registry")], ["window_requests", w.held("window_requests", "registry")], ["ui_requests", w.held("ui_requests", "registry")]]), "the plugin registry, in the host and the request families")
    t.assert_equal([], strangers(a.events, [["plugin_host", w.held("plugins", "events")], ["task_requests", w.held("task_requests", "events")], ["git_requests", w.held("git_requests", "events")], ["container_requests", w.held("container_requests", "events")]]), "the plugin events, in the host and the request families")
    t.assert_equal([], strangers(a.buffer_requests, [["plugin_host", w.held("plugins", "buffer_requests")]]), "the plugin buffer requests, in the host")
    t.assert_equal([], strangers(a.window_requests, [["plugin_host", w.held("plugins", "window_requests")], ["container_requests", w.held("container_requests", "windows")]]), "the plugin window requests, in the host and the container requests")
    t.assert_equal([], strangers(a.file_requests, [["plugin_host", w.held("plugins", "file_requests")], ["task_requests", w.held("task_requests", "programs")], ["git_requests", w.held("git_requests", "programs")]]), "the plugin file requests, in the host, the task requests, and the git requests")
    t.assert_equal([], strangers(a.ui_requests, [["plugin_host", w.held("plugins", "ui_requests")]]), "the plugin UI requests, in the host")
    t.assert_equal([], strangers(a.task_requests, [["plugin_host", w.held("plugins", "task_requests")]]), "the plugin task requests, in the host")
    t.assert_equal([], strangers(a.git_requests, [["plugin_host", w.held("plugins", "git_requests")]]), "the plugin git requests, in the host")
    t.assert_equal([], strangers(a.container_requests, [["plugin_host", w.held("plugins", "container_requests")]]), "the plugin container requests, in the host")
    t.assert_equal([], strangers(a.logs_keymap, [["container_requests", w.held("container_requests", "logs_keymap")]]), "the logs keymap, in the container requests")
    t.assert_equal([], strangers(a.logs, [["arrange_view", w.held("arrange_view", "logs")], ["window_requests", w.held("window_requests", "logs")], ["container_requests", w.held("container_requests", "logs")], ["frame_presenter", a.frame_presenter.logs], ["log_rebuild", a.log_rebuild.logs], ["find_match", w.held("find_match", "logs")]]), "the log views store, in the layout, the requests, the presenter, and the log rebuild")
    t.assert_equal([], strangers(a.make_path, [["file_requests", w.held("file_requests", "make_path")]]), "the make path use case, in the file requests")
    t.assert_equal([], strangers(a.rename_path, [["file_requests", w.held("file_requests", "rename_path")]]), "the rename path use case, in the file requests")
    t.assert_equal([], strangers(a.delete_path, [["file_requests", w.held("file_requests", "delete_path")]]), "the delete path use case, in the file requests")
    t.assert_equal([], strangers(a.open_float, [["window_requests", w.held("window_requests", "open_float")]]), "the open float use case, in the plugin window requests")
    t.assert_equal([], strangers(a.close_float, [["window_requests", w.held("window_requests", "close_float")]]), "the close float use case, in the plugin window requests")

    # Each port is one instance too.
    t.assert_equal([], strangers(h.terminal, [["assembly", a.terminal], ["controller", a.controller.terminal], ["screen_presenter", a.screen_presenter.terminal], ["format_reading", w.held("format_reading", "terminal")]]), "the terminal port")
    t.assert_equal([], strangers(h.clock, [["assembly", a.clock], ["controller", a.controller.clock], ["dispatcher", w.held("dispatcher", "clock")], ["paste_text", w.held("paste_text", "clock")], ["walk_history", w.held("walk_history", "clock")], ["list_undo", w.held("list_undo", "clock")], ["services", a.services.clock]]), "the clock port")
    t.assert_equal([], strangers(h.files, [["assembly", a.files], ["open_file", w.held("open_file", "files")], ["complete_command_line", w.held("complete_command_line", "files")], ["save_file", w.held("save_file", "files")], ["probe_path", w.held("probe_path", "files")], ["make_path", w.held("make_path", "files")],
      ["resolve_inside", w.held("resolve_inside", "files")], ["rename_path", w.held("rename_path", "files")], ["delete_path", w.held("delete_path", "files")], ["file_requests", w.held("file_requests", "files")], ["plugin_host", w.held("plugins", "files")], ["git_requests", w.held("git_requests", "files")],
      ["ui_requests", w.held("ui_requests", "files")], ["window_requests", w.held("window_requests", "files")], ["buffer_requests", w.held("buffer_requests", "files")]]), "the file port")
    t.assert_equal([], strangers(h.containers, [["assembly", a.containers], ["plugin container requests", w.held("container_requests", "containers")]]), "the container port, in the plugin container requests")
    t.assert_equal([], strangers(h.processes, [["assembly", a.processes], ["services", a.services.processes], ["plugin file requests", w.held("file_requests", "processes")], ["plugin task requests", w.held("task_requests", "processes")], ["plugin git requests", w.held("git_requests", "processes")]]), "the process port, in the services and the plugin requests")
    t.assert_equal([], strangers(h.messages, [["assembly", a.messages], ["services", a.services.messages]]), "the message queue port")
    t.assert_equal([], strangers(a.services, [["controller", a.controller.services], ["save_file", w.held("save_file", "services")], ["lsp_start_command_handler", w.held("lsp_start_command_handler", "services")], ["lsp_restart_command_handler", w.held("lsp_restart_command_handler", "services")]]), "the language services")
    t.assert_equal([], strangers(a.status_slots, [["services", a.services.slots]]), "the status slots, in the language services")
    t.assert_equal([], strangers(a.buffers, [["services", a.services.buffers]]), "the buffer list, in the language services")
    t.assert_equal([], strangers(h.files, [["services", a.services.files]]), "the file port, in the language services")
    signals = Carat::Doubles::ManualSignals.new
    main_loop = Carat::Drivers::MainLoop.new(assembly: a, terminal: h.terminal, signals: signals)
    t.assert_equal([true, true, true], [main_loop.assembly.equal?(a), main_loop.terminal.equal?(h.terminal), main_loop.signals.equal?(signals)], "the main loop holds the assembly, the terminal, and the signal port it was given")

    # The configuration comes through the port: its lines name the files
    # of their problems, timeoutlen lands in the options, and what it
    # leaves out falls back to Vim's defaults in the domain.
    fixed = Carat::Doubles::FixedConfig.new(value: Carat::Doubles::FixedConfig.defaults)
    served = fixed.load
    t.assert_equal(["config/default.caratrc", "<Space>", "500", []], [served.line_at(0).source, served.leader, served.last("option.timeoutlen").words[0], served.report], "the fixed config serves the shipped defaults")
    t.assert_equal([500, "<Space>"], [a.state.options.timeoutlen, a.config.load.leader], "the assembly reads timeoutlen and the leader from the port")
    gateway = Carat::Adapters::RcConfigGateway.new(files: files)
    t.assert_equal([true, 500], [gateway.files.equal?(files), Carat::Domain::Options.from_config(gateway.load).timeoutlen], "the gateway reads the shipped defaults through the file port it was given")
    through = Carat::Adapters::EditorAssembly.new(terminal: h.terminal, clock: h.clock, files: files, config: gateway, processes: h.processes, messages: h.messages, completions: h.completions, tasks: h.tasks, containers: Carat::Doubles::FakeContainers.new(tasks: Carat::Doubles::ManualAsync.new), plugin_list: [])
    t.assert_equal([true, true], [through.config.equal?(gateway), through.files.equal?(gateway.files)], "the assembly and the gateway hold the one file port")
    bare = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Domain::Config.new, rows: 10, cols: 40, plugins: [])
    t.assert_equal([1000, "\\", false, 1000, 1000], [bare.state.options.timeoutlen, Carat::Domain::Config.new.leader, bare.state.options.number, bare.state.options.undolevels, bare.assembly.buffers.feed.undolevels], "a configuration without lines falls back to Vim's defaults")
    odd = Carat::Doubles::EditorHarness.new(files: files, config: Carat::Doubles::FixedConfig.with_user("keymap.normal zq foo.bar\n"), rows: 10, cols: 40, plugins: [])
    t.assert_equal(["~/.config/carat/caratrc:1: unknown action foo.bar"], odd.assembly.config_errors, "a configuration problem names its file and line")

    t.finish
  end
end

AdaptersAssemblyTest.main if __FILE__ == $0
