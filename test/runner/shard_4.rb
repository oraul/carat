# Shard 4 of the test runner: the tests below in one Spinel program, compiled
# once (make test-build compiles the shards side by side) into build/test/run_all_4.
# Each test is a module named after its file whose main is the test; run
# runs the one named and answers false for a name this shard does not hold,
# so every test runs in a process of its own, with its own output and exit
# status, which tools/run_tests.sh compares with the test's committed
# snapshot. test/runner/run_all.rb requires every shard and is the whole
# runner in one program (make analysis-budget, make diagnose, make
# build-baseline); sh tools/shards.sh check holds every test in exactly one
# shard. spin treats only test/*.rb as test programs, so the files of this
# directory are never run as tests of their own.
require_relative "../adapters_command_containers"
require_relative "../adapters_cut_winbar"
require_relative "../adapters_editor_assembly_close"
require_relative "../adapters_float_boxes"
require_relative "../adapters_frame_presenter"
require_relative "../adapters_hit_enter"
require_relative "../adapters_indent_guides"
require_relative "../adapters_key_decoder"
require_relative "../adapters_message_edge"
require_relative "../adapters_notice_title"
require_relative "../adapters_popup_anchor"
require_relative "../adapters_row_fill_explorer"
require_relative "../adapters_server_completions"
require_relative "../adapters_tab_bar"
require_relative "../docs_finder_empty_review"
require_relative "../docs_log_grep_design_review"
require_relative "../docs_readme_progress_review"
require_relative "../domain_buffer_list"
require_relative "../domain_buffer_logged"
require_relative "../domain_completion_docs"
require_relative "../domain_filetype"
require_relative "../domain_global"
require_relative "../domain_keymap_leader"
require_relative "../domain_log_records"
require_relative "../domain_log_records_continued"
require_relative "../domain_markdown_text"
require_relative "../domain_options_config"
require_relative "../domain_rc_parser"
require_relative "../domain_reading_code"
require_relative "../domain_reading_hang"
require_relative "../domain_reading_item_fence"
require_relative "../domain_reading_lists"
require_relative "../domain_reading_rules"
require_relative "../domain_reading_wrap"
require_relative "../domain_rpc_framer"
require_relative "../domain_running_task"
require_relative "../domain_search_pad_rows"
require_relative "../domain_substitute"
require_relative "../domain_theme_cursor_line"
require_relative "../domain_theme_groups"
require_relative "../domain_trusted_roots"
require_relative "../domain_undo_tree"
require_relative "../doubles_fake_containers"
require_relative "../drivers_ansi_terminal_clock"
require_relative "../drivers_ansi_terminal_reply_grows"
require_relative "../drivers_disk_files_names"
require_relative "../drivers_fiber_runner_cancel_raise"
require_relative "../drivers_fiber_runner_io"
require_relative "../drivers_fiber_runner_results"
require_relative "../drivers_main_loop"
require_relative "../drivers_program_job_continuation"
require_relative "../drivers_reading_rebuild"
require_relative "../editor_case_operators"
require_relative "../editor_cmdline_scratch"
require_relative "../editor_completion_detail"
require_relative "../editor_containers_cells"
require_relative "../editor_containers_columns"
require_relative "../editor_containers_head"
require_relative "../editor_containers_log_cells"
require_relative "../editor_containers_log_dropped_search"
require_relative "../editor_containers_log_empty_view"
require_relative "../editor_containers_log_filter"
require_relative "../editor_containers_log_filter_alloc"
require_relative "../editor_containers_log_filter_dock"
require_relative "../editor_containers_log_head"
require_relative "../editor_containers_log_marks"
require_relative "../editor_containers_log_open_dock"
require_relative "../editor_containers_log_prompt_count"
require_relative "../editor_containers_log_restart"
require_relative "../editor_containers_log_split"
require_relative "../editor_containers_log_stopped_search"
require_relative "../editor_containers_port"
require_relative "../editor_cut_git"
require_relative "../editor_ex_marks"
require_relative "../editor_explorer_current_name"
require_relative "../editor_finder"
require_relative "../editor_finder_grep_preview"
require_relative "../editor_finder_left_cut"
require_relative "../editor_finder_preview_cut"
require_relative "../editor_finder_thirds"
require_relative "../editor_float_inset_hover"
require_relative "../editor_float_wrap_menu"
require_relative "../editor_git_bytes"
require_relative "../editor_git_diff_refusals"
require_relative "../editor_git_panel_groups"
require_relative "../editor_git_panel_slow"
require_relative "../editor_git_pull_root"
require_relative "../editor_git_root_cr"
require_relative "../editor_git_signs_stale"
require_relative "../editor_git_unstage"
require_relative "../editor_grammar"
require_relative "../editor_grep_memo_files"
require_relative "../editor_grep_path_column"
require_relative "../editor_hint_columns"
require_relative "../editor_jumps"
require_relative "../editor_key_hints_window"
require_relative "../editor_line_commands"
require_relative "../editor_modal_finder_place"
require_relative "../editor_operators"
require_relative "../editor_palette_filter_allocs"
require_relative "../editor_palette_filter_least"
require_relative "../editor_palette_keys_once"
require_relative "../editor_popup_blame_border"
require_relative "../editor_repeat"
require_relative "../editor_set_options"
require_relative "../editor_start_screen"
require_relative "../editor_tabs"
require_relative "../editor_visual"
require_relative "../json"
require_relative "../lint_boundary"
require_relative "../lint_headers_tree"
require_relative "../lint_record_comment"
require_relative "../lint_threads"
require_relative "../plugins_dockerfile_state"
require_relative "../plugins_git_docs"
require_relative "../plugins_git_format_ranges"
require_relative "../plugins_git_signs_diff"
require_relative "../plugins_git_status"
require_relative "../plugins_program_task_limit"
require_relative "../plugins_ruby"
require_relative "../plugins_tasks"
require_relative "../plugins_tasks_crash"
require_relative "../ports_async_abandon"
require_relative "../use_cases_docs_surface"
require_relative "../use_cases_git_transport"
require_relative "../use_cases_plugin_host_base"
require_relative "../use_cases_plugin_syntax"
require_relative "../use_cases_reading_kept_cap"
require_relative "../use_cases_reading_position"

module RunnerShard4
  # Runs the test of the name and answers true, or answers false when this
  # shard does not hold it.
  #: (String) -> bool
  def self.run(name)
    case name
    when "adapters_command_containers" then AdaptersCommandContainersTest.main
    when "adapters_cut_winbar" then AdaptersCutWinbarTest.main
    when "adapters_editor_assembly_close" then AdaptersEditorAssemblyCloseTest.main
    when "adapters_float_boxes" then AdaptersFloatBoxesTest.main
    when "adapters_frame_presenter" then AdaptersFramePresenterTest.main
    when "adapters_hit_enter" then AdaptersHitEnterTest.main
    when "adapters_indent_guides" then AdaptersIndentGuidesTest.main
    when "adapters_key_decoder" then AdaptersKeyDecoderTest.main
    when "adapters_message_edge" then AdaptersMessageEdgeTest.main
    when "adapters_notice_title" then AdaptersNoticeTitleTest.main
    when "adapters_popup_anchor" then AdaptersPopupAnchorTest.main
    when "adapters_row_fill_explorer" then AdaptersRowFillExplorerTest.main
    when "adapters_server_completions" then AdaptersServerCompletionsTest.main
    when "adapters_tab_bar" then AdaptersTabBarTest.main
    when "docs_finder_empty_review" then DocsFinderEmptyReviewTest.main
    when "docs_log_grep_design_review" then DocsLogGrepDesignReviewTest.main
    when "docs_readme_progress_review" then DocsReadmeProgressReviewTest.main
    when "domain_buffer_list" then DomainBufferListTest.main
    when "domain_buffer_logged" then DomainBufferLoggedTest.main
    when "domain_completion_docs" then DomainCompletionDocsTest.main
    when "domain_filetype" then DomainFiletypeTest.main
    when "domain_global" then DomainGlobalTest.main
    when "domain_keymap_leader" then DomainKeymapLeaderTest.main
    when "domain_log_records" then DomainLogRecordsTest.main
    when "domain_log_records_continued" then DomainLogRecordsContinuedTest.main
    when "domain_markdown_text" then DomainMarkdownTextTest.main
    when "domain_options_config" then DomainOptionsConfigTest.main
    when "domain_rc_parser" then DomainRcParserTest.main
    when "domain_reading_code" then DomainReadingCodeTest.main
    when "domain_reading_hang" then DomainReadingHangTest.main
    when "domain_reading_item_fence" then DomainReadingItemFenceTest.main
    when "domain_reading_lists" then DomainReadingListsTest.main
    when "domain_reading_rules" then DomainReadingRulesTest.main
    when "domain_reading_wrap" then DomainReadingWrapTest.main
    when "domain_rpc_framer" then DomainRpcFramerTest.main
    when "domain_running_task" then DomainRunningTaskTest.main
    when "domain_search_pad_rows" then DomainSearchPadRowsTest.main
    when "domain_substitute" then DomainSubstituteTest.main
    when "domain_theme_cursor_line" then DomainThemeCursorLineTest.main
    when "domain_theme_groups" then DomainThemeGroupsTest.main
    when "domain_trusted_roots" then DomainTrustedRootsTest.main
    when "domain_undo_tree" then DomainUndoTreeTest.main
    when "doubles_fake_containers" then DoublesFakeContainersTest.main
    when "drivers_ansi_terminal_clock" then DriversAnsiTerminalClockTest.main
    when "drivers_ansi_terminal_reply_grows" then DriversAnsiTerminalReplyGrowsTest.main
    when "drivers_disk_files_names" then DriversDiskFilesNamesTest.main
    when "drivers_fiber_runner_cancel_raise" then DriversFiberRunnerCancelRaiseTest.main
    when "drivers_fiber_runner_io" then DriversFiberRunnerIoTest.main
    when "drivers_fiber_runner_results" then DriversFiberRunnerResultsTest.main
    when "drivers_main_loop" then DriversMainLoopTest.main
    when "drivers_program_job_continuation" then DriversProgramJobContinuationTest.main
    when "drivers_reading_rebuild" then DriversReadingRebuildTest.main
    when "editor_case_operators" then EditorCaseOperatorsTest.main
    when "editor_cmdline_scratch" then EditorCmdlineScratchTest.main
    when "editor_completion_detail" then EditorCompletionDetailTest.main
    when "editor_containers_cells" then EditorContainersCellsTest.main
    when "editor_containers_columns" then EditorContainersColumnsTest.main
    when "editor_containers_head" then EditorContainersHeadTest.main
    when "editor_containers_log_cells" then EditorContainersLogCellsTest.main
    when "editor_containers_log_dropped_search" then EditorContainersLogDroppedSearchTest.main
    when "editor_containers_log_empty_view" then EditorContainersLogEmptyViewTest.main
    when "editor_containers_log_filter" then EditorContainersLogFilterTest.main
    when "editor_containers_log_filter_alloc" then EditorContainersLogFilterAllocTest.main
    when "editor_containers_log_filter_dock" then EditorContainersLogFilterDockTest.main
    when "editor_containers_log_head" then EditorContainersLogHeadTest.main
    when "editor_containers_log_marks" then EditorContainersLogMarksTest.main
    when "editor_containers_log_open_dock" then EditorContainersLogOpenDockTest.main
    when "editor_containers_log_prompt_count" then EditorContainersLogPromptCountTest.main
    when "editor_containers_log_restart" then EditorContainersLogRestartTest.main
    when "editor_containers_log_split" then EditorContainersLogSplitTest.main
    when "editor_containers_log_stopped_search" then EditorContainersLogStoppedSearchTest.main
    when "editor_containers_port" then EditorContainersPortTest.main
    when "editor_cut_git" then EditorCutGitTest.main
    when "editor_ex_marks" then EditorExMarksTest.main
    when "editor_explorer_current_name" then EditorExplorerCurrentNameTest.main
    when "editor_finder" then EditorFinderTest.main
    when "editor_finder_grep_preview" then EditorFinderGrepPreviewTest.main
    when "editor_finder_left_cut" then EditorFinderLeftCutTest.main
    when "editor_finder_preview_cut" then EditorFinderPreviewCutTest.main
    when "editor_finder_thirds" then EditorFinderThirdsTest.main
    when "editor_float_inset_hover" then EditorFloatInsetHoverTest.main
    when "editor_float_wrap_menu" then EditorFloatWrapMenuTest.main
    when "editor_git_bytes" then EditorGitBytesTest.main
    when "editor_git_diff_refusals" then EditorGitDiffRefusalsTest.main
    when "editor_git_panel_groups" then EditorGitPanelGroupsTest.main
    when "editor_git_panel_slow" then EditorGitPanelSlowTest.main
    when "editor_git_pull_root" then EditorGitPullRootTest.main
    when "editor_git_root_cr" then EditorGitRootCrTest.main
    when "editor_git_signs_stale" then EditorGitSignsStaleTest.main
    when "editor_git_unstage" then EditorGitUnstageTest.main
    when "editor_grammar" then EditorGrammarTest.main
    when "editor_grep_memo_files" then EditorGrepMemoFilesTest.main
    when "editor_grep_path_column" then EditorGrepPathColumnTest.main
    when "editor_hint_columns" then EditorHintColumnsTest.main
    when "editor_jumps" then EditorJumpsTest.main
    when "editor_key_hints_window" then EditorKeyHintsWindowTest.main
    when "editor_line_commands" then EditorLineCommandsTest.main
    when "editor_modal_finder_place" then EditorModalFinderPlaceTest.main
    when "editor_operators" then EditorOperatorsTest.main
    when "editor_palette_filter_allocs" then EditorPaletteFilterAllocsTest.main
    when "editor_palette_filter_least" then EditorPaletteFilterLeastTest.main
    when "editor_palette_keys_once" then EditorPaletteKeysOnceTest.main
    when "editor_popup_blame_border" then EditorPopupBlameBorderTest.main
    when "editor_repeat" then EditorRepeatTest.main
    when "editor_set_options" then EditorSetOptionsTest.main
    when "editor_start_screen" then EditorStartScreenTest.main
    when "editor_tabs" then EditorTabsTest.main
    when "editor_visual" then EditorVisualTest.main
    when "json" then JsonTest.main
    when "lint_boundary" then LintBoundaryTest.main
    when "lint_headers_tree" then LintHeadersTreeTest.main
    when "lint_record_comment" then LintRecordCommentTest.main
    when "lint_threads" then LintThreadsTest.main
    when "plugins_dockerfile_state" then PluginsDockerfileStateTest.main
    when "plugins_git_docs" then PluginsGitDocsTest.main
    when "plugins_git_format_ranges" then PluginsGitFormatRangesTest.main
    when "plugins_git_signs_diff" then PluginsGitSignsDiffTest.main
    when "plugins_git_status" then PluginsGitStatusTest.main
    when "plugins_program_task_limit" then PluginsProgramTaskLimitTest.main
    when "plugins_ruby" then PluginsRubyTest.main
    when "plugins_tasks" then PluginsTasksTest.main
    when "plugins_tasks_crash" then PluginsTasksCrashTest.main
    when "ports_async_abandon" then PortsAsyncAbandonTest.main
    when "use_cases_docs_surface" then UseCasesDocsSurfaceTest.main
    when "use_cases_git_transport" then UseCasesGitTransportTest.main
    when "use_cases_plugin_host_base" then UseCasesPluginHostBaseTest.main
    when "use_cases_plugin_syntax" then UseCasesPluginSyntaxTest.main
    when "use_cases_reading_kept_cap" then UseCasesReadingKeptCapTest.main
    when "use_cases_reading_position" then UseCasesReadingPositionTest.main
    else
      return false
    end
    true
  end
end

if __FILE__ == $0
  name = ARGV[0].to_s
  unless RunnerShard4.run(name)
    STDERR.puts "run_all: unknown test #{name.inspect}; add it to a shard under test/runner/"
    exit 2
  end
end
