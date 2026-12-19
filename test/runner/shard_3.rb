# Shard 3 of the test runner: the tests below in one Spinel program, compiled
# once (make test-build compiles the shards side by side) into build/test/run_all_3.
# Each test is a module named after its file whose main is the test; run
# runs the one named and answers false for a name this shard does not hold,
# so every test runs in a process of its own, with its own output and exit
# status, which tools/run_tests.sh compares with the test's committed
# snapshot. test/runner/run_all.rb requires every shard and is the whole
# runner in one program (make analysis-budget, make diagnose, make
# build-baseline); sh tools/shards.sh check holds every test in exactly one
# shard. spin treats only test/*.rb as test programs, so the files of this
# directory are never run as tests of their own.
require_relative "../adapters_command_containers_missing"
require_relative "../adapters_definitions"
require_relative "../adapters_escape_remaining"
require_relative "../adapters_float_count"
require_relative "../adapters_gateway_candidates"
require_relative "../adapters_hover"
require_relative "../adapters_input_controller_background"
require_relative "../adapters_key_decoder_split"
require_relative "../adapters_message_type"
require_relative "../adapters_notice_wrap"
require_relative "../adapters_popup_flip"
require_relative "../adapters_row_fill_git"
require_relative "../adapters_signature"
require_relative "../adapters_task_failure_notice"
require_relative "../adapters_task_failure_pertask"
require_relative "../adapters_visual_calm"
require_relative "../docs_action_kinds_path_review"
require_relative "../docs_log_grep_map_review"
require_relative "../docs_pr_counts_review"
require_relative "../docs_start_screen_review"
require_relative "../domain_buffer_feed_void"
require_relative "../domain_container"
require_relative "../domain_container_config"
require_relative "../domain_display_width"
require_relative "../domain_docs_text_shift"
require_relative "../domain_edits"
require_relative "../domain_file_uri"
require_relative "../domain_filetype_dockerfile"
require_relative "../domain_float_window_pieces"
require_relative "../domain_frame"
require_relative "../domain_keymap_scopes"
require_relative "../domain_line_cache"
require_relative "../domain_log_arrival_cost"
require_relative "../domain_log_filter"
require_relative "../domain_reading_diagram"
require_relative "../domain_reading_edges"
require_relative "../domain_reading_headings"
require_relative "../domain_reading_link_angle"
require_relative "../domain_reading_ordered"
require_relative "../domain_reading_table_fit"
require_relative "../domain_registers"
require_relative "../domain_search"
require_relative "../domain_signature_request"
require_relative "../domain_slot"
require_relative "../domain_start_gem"
require_relative "../domain_table_cells"
require_relative "../domain_theme_blue"
require_relative "../doubles_memory_files_override"
require_relative "../drivers_command_containers"
require_relative "../drivers_fiber_runner"
require_relative "../drivers_fiber_runner_crash"
require_relative "../drivers_fiber_runner_names"
require_relative "../drivers_fiber_runner_script_error"
require_relative "../drivers_process_runner"
require_relative "../drivers_program_job_long"
require_relative "../drivers_socket_channel_full"
require_relative "../drivers_socket_probe"
require_relative "../editor_cmdline"
require_relative "../editor_colorscheme"
require_relative "../editor_completion_docs"
require_relative "../editor_containers_empty"
require_relative "../editor_containers_log_act_dock"
require_relative "../editor_containers_log_alloc"
require_relative "../editor_containers_log_clear"
require_relative "../editor_containers_log_follow"
require_relative "../editor_containers_log_jumps_dock"
require_relative "../editor_containers_log_levels"
require_relative "../editor_containers_log_open_refused"
require_relative "../editor_containers_log_prompt"
require_relative "../editor_containers_log_rebuild"
require_relative "../editor_containers_log_tally"
require_relative "../editor_containers_log_token_dock"
require_relative "../editor_containers_paging"
require_relative "../editor_containers_slow"
require_relative "../editor_cut_palette"
require_relative "../editor_ex_offsets"
require_relative "../editor_explorer_cursor_row"
require_relative "../editor_finder_grep"
require_relative "../editor_finder_grep_room"
require_relative "../editor_finder_left_cut_wide"
require_relative "../editor_finder_preview_wrap"
require_relative "../editor_finder_wide"
require_relative "../editor_float_inset_palette"
require_relative "../editor_floats"
require_relative "../editor_git_commit"
require_relative "../editor_git_filters"
require_relative "../editor_git_panel_letters"
require_relative "../editor_git_panel_title"
require_relative "../editor_git_push_pull"
require_relative "../editor_git_root_lines"
require_relative "../editor_git_signs_tasks"
require_relative "../editor_git_view_root"
require_relative "../editor_grep_cut"
require_relative "../editor_grep_memo"
require_relative "../editor_grep_row_cache"
require_relative "../editor_key_hints"
require_relative "../editor_key_queue"
require_relative "../editor_lsp"
require_relative "../editor_modal_palette_place"
require_relative "../editor_palette_columns"
require_relative "../editor_panel_width_explorer"
require_relative "../editor_recent_base"
require_relative "../editor_screen"
require_relative "../editor_side_width"
require_relative "../editor_substitute"
require_relative "../editor_text_objects"
require_relative "../editor_windows"
require_relative "../lint"
require_relative "../lint_class_methods"
require_relative "../lint_map"
require_relative "../lint_one_line_record"
require_relative "../lint_untyped_reasons"
require_relative "../plugins_container_log_filter"
require_relative "../plugins_explorer_git"
require_relative "../plugins_git_invisible"
require_relative "../plugins_syntax_activate"
require_relative "../plugins_tasks_cancel"
require_relative "../plugins_tasks_names"
require_relative "../ports_async_cancel_raise"
require_relative "../use_cases_ex"
require_relative "../use_cases_ex_tasks"
require_relative "../use_cases_git_dirs"
require_relative "../use_cases_git_transport_env"
require_relative "../use_cases_plugin_files"
require_relative "../use_cases_reading_colour"
require_relative "../use_cases_reading_keys"
require_relative "../use_cases_reading_rebuild"

module RunnerShard3
  # Runs the test of the name and answers true, or answers false when this
  # shard does not hold it.
  #: (String) -> bool
  def self.run(name)
    case name
    when "adapters_command_containers_missing" then AdaptersCommandContainersMissingTest.main
    when "adapters_definitions" then AdaptersDefinitionsTest.main
    when "adapters_escape_remaining" then AdaptersEscapeRemainingTest.main
    when "adapters_float_count" then AdaptersFloatCountTest.main
    when "adapters_gateway_candidates" then AdaptersGatewayCandidatesTest.main
    when "adapters_hover" then AdaptersHoverTest.main
    when "adapters_input_controller_background" then AdaptersInputControllerBackgroundTest.main
    when "adapters_key_decoder_split" then AdaptersKeyDecoderSplitTest.main
    when "adapters_message_type" then AdaptersMessageTypeTest.main
    when "adapters_notice_wrap" then AdaptersNoticeWrapTest.main
    when "adapters_popup_flip" then AdaptersPopupFlipTest.main
    when "adapters_row_fill_git" then AdaptersRowFillGitTest.main
    when "adapters_signature" then AdaptersSignatureTest.main
    when "adapters_task_failure_notice" then AdaptersTaskFailureNoticeTest.main
    when "adapters_task_failure_pertask" then AdaptersTaskFailurePertaskTest.main
    when "adapters_visual_calm" then AdaptersVisualCalmTest.main
    when "docs_action_kinds_path_review" then DocsActionKindsPathReviewTest.main
    when "docs_log_grep_map_review" then DocsLogGrepMapReviewTest.main
    when "docs_pr_counts_review" then DocsPrCountsReviewTest.main
    when "docs_start_screen_review" then DocsStartScreenReviewTest.main
    when "domain_buffer_feed_void" then DomainBufferFeedVoidTest.main
    when "domain_container" then DomainContainerTest.main
    when "domain_container_config" then DomainContainerConfigTest.main
    when "domain_display_width" then DomainDisplayWidthTest.main
    when "domain_docs_text_shift" then DomainDocsTextShiftTest.main
    when "domain_edits" then DomainEditsTest.main
    when "domain_file_uri" then DomainFileUriTest.main
    when "domain_filetype_dockerfile" then DomainFiletypeDockerfileTest.main
    when "domain_float_window_pieces" then DomainFloatWindowPiecesTest.main
    when "domain_frame" then DomainFrameTest.main
    when "domain_keymap_scopes" then DomainKeymapScopesTest.main
    when "domain_line_cache" then DomainLineCacheTest.main
    when "domain_log_arrival_cost" then DomainLogArrivalCostTest.main
    when "domain_log_filter" then DomainLogFilterTest.main
    when "domain_reading_diagram" then DomainReadingDiagramTest.main
    when "domain_reading_edges" then DomainReadingEdgesTest.main
    when "domain_reading_headings" then DomainReadingHeadingsTest.main
    when "domain_reading_link_angle" then DomainReadingLinkAngleTest.main
    when "domain_reading_ordered" then DomainReadingOrderedTest.main
    when "domain_reading_table_fit" then DomainReadingTableFitTest.main
    when "domain_registers" then DomainRegistersTest.main
    when "domain_search" then DomainSearchTest.main
    when "domain_signature_request" then DomainSignatureRequestTest.main
    when "domain_slot" then DomainSlotTest.main
    when "domain_start_gem" then DomainStartGemTest.main
    when "domain_table_cells" then DomainTableCellsTest.main
    when "domain_theme_blue" then DomainThemeBlueTest.main
    when "doubles_memory_files_override" then DoublesMemoryFilesOverrideTest.main
    when "drivers_command_containers" then DriversCommandContainersTest.main
    when "drivers_fiber_runner" then DriversFiberRunnerTest.main
    when "drivers_fiber_runner_crash" then DriversFiberRunnerCrashTest.main
    when "drivers_fiber_runner_names" then DriversFiberRunnerNamesTest.main
    when "drivers_fiber_runner_script_error" then DriversFiberRunnerScriptErrorTest.main
    when "drivers_process_runner" then DriversProcessRunnerTest.main
    when "drivers_program_job_long" then DriversProgramJobLongTest.main
    when "drivers_socket_channel_full" then DriversSocketChannelFullTest.main
    when "drivers_socket_probe" then DriversSocketProbeTest.main
    when "editor_cmdline" then EditorCmdlineTest.main
    when "editor_colorscheme" then EditorColorschemeTest.main
    when "editor_completion_docs" then EditorCompletionDocsTest.main
    when "editor_containers_empty" then EditorContainersEmptyTest.main
    when "editor_containers_log_act_dock" then EditorContainersLogActDockTest.main
    when "editor_containers_log_alloc" then EditorContainersLogAllocTest.main
    when "editor_containers_log_clear" then EditorContainersLogClearTest.main
    when "editor_containers_log_follow" then EditorContainersLogFollowTest.main
    when "editor_containers_log_jumps_dock" then EditorContainersLogJumpsDockTest.main
    when "editor_containers_log_levels" then EditorContainersLogLevelsTest.main
    when "editor_containers_log_open_refused" then EditorContainersLogOpenRefusedTest.main
    when "editor_containers_log_prompt" then EditorContainersLogPromptTest.main
    when "editor_containers_log_rebuild" then EditorContainersLogRebuildTest.main
    when "editor_containers_log_tally" then EditorContainersLogTallyTest.main
    when "editor_containers_log_token_dock" then EditorContainersLogTokenDockTest.main
    when "editor_containers_paging" then EditorContainersPagingTest.main
    when "editor_containers_slow" then EditorContainersSlowTest.main
    when "editor_cut_palette" then EditorCutPaletteTest.main
    when "editor_ex_offsets" then EditorExOffsetsTest.main
    when "editor_explorer_cursor_row" then EditorExplorerCursorRowTest.main
    when "editor_finder_grep" then EditorFinderGrepTest.main
    when "editor_finder_grep_room" then EditorFinderGrepRoomTest.main
    when "editor_finder_left_cut_wide" then EditorFinderLeftCutWideTest.main
    when "editor_finder_preview_wrap" then EditorFinderPreviewWrapTest.main
    when "editor_finder_wide" then EditorFinderWideTest.main
    when "editor_float_inset_palette" then EditorFloatInsetPaletteTest.main
    when "editor_floats" then EditorFloatsTest.main
    when "editor_git_commit" then EditorGitCommitTest.main
    when "editor_git_filters" then EditorGitFiltersTest.main
    when "editor_git_panel_letters" then EditorGitPanelLettersTest.main
    when "editor_git_panel_title" then EditorGitPanelTitleTest.main
    when "editor_git_push_pull" then EditorGitPushPullTest.main
    when "editor_git_root_lines" then EditorGitRootLinesTest.main
    when "editor_git_signs_tasks" then EditorGitSignsTasksTest.main
    when "editor_git_view_root" then EditorGitViewRootTest.main
    when "editor_grep_cut" then EditorGrepCutTest.main
    when "editor_grep_memo" then EditorGrepMemoTest.main
    when "editor_grep_row_cache" then EditorGrepRowCacheTest.main
    when "editor_key_hints" then EditorKeyHintsTest.main
    when "editor_key_queue" then EditorKeyQueueTest.main
    when "editor_lsp" then EditorLspTest.main
    when "editor_modal_palette_place" then EditorModalPalettePlaceTest.main
    when "editor_palette_columns" then EditorPaletteColumnsTest.main
    when "editor_panel_width_explorer" then EditorPanelWidthExplorerTest.main
    when "editor_recent_base" then EditorRecentBaseTest.main
    when "editor_screen" then EditorScreenTest.main
    when "editor_side_width" then EditorSideWidthTest.main
    when "editor_substitute" then EditorSubstituteTest.main
    when "editor_text_objects" then EditorTextObjectsTest.main
    when "editor_windows" then EditorWindowsTest.main
    when "lint" then LintTest.main
    when "lint_class_methods" then LintClassMethodsTest.main
    when "lint_map" then LintMapTest.main
    when "lint_one_line_record" then LintOneLineRecordTest.main
    when "lint_untyped_reasons" then LintUntypedReasonsTest.main
    when "plugins_container_log_filter" then PluginsContainerLogFilterTest.main
    when "plugins_explorer_git" then PluginsExplorerGitTest.main
    when "plugins_git_invisible" then PluginsGitInvisibleTest.main
    when "plugins_syntax_activate" then PluginsSyntaxActivateTest.main
    when "plugins_tasks_cancel" then PluginsTasksCancelTest.main
    when "plugins_tasks_names" then PluginsTasksNamesTest.main
    when "ports_async_cancel_raise" then PortsAsyncCancelRaiseTest.main
    when "use_cases_ex" then UseCasesExTest.main
    when "use_cases_ex_tasks" then UseCasesExTasksTest.main
    when "use_cases_git_dirs" then UseCasesGitDirsTest.main
    when "use_cases_git_transport_env" then UseCasesGitTransportEnvTest.main
    when "use_cases_plugin_files" then UseCasesPluginFilesTest.main
    when "use_cases_reading_colour" then UseCasesReadingColourTest.main
    when "use_cases_reading_keys" then UseCasesReadingKeysTest.main
    when "use_cases_reading_rebuild" then UseCasesReadingRebuildTest.main
    else
      return false
    end
    true
  end
end

if __FILE__ == $0
  name = ARGV[0].to_s
  unless RunnerShard3.run(name)
    STDERR.puts "run_all: unknown test #{name.inspect}; add it to a shard under test/runner/"
    exit 2
  end
end
