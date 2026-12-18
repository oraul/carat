# Shard 1 of the test runner: the tests below in one Spinel program, compiled
# once (make test-build compiles the shards side by side) into build/test/run_all_1.
# Each test is a module named after its file whose main is the test; run
# runs the one named and answers false for a name this shard does not hold,
# so every test runs in a process of its own, with its own output and exit
# status, which tools/run_tests.sh compares with the test's committed
# snapshot. test/runner/run_all.rb requires every shard and is the whole
# runner in one program (make analysis-budget, make diagnose, make
# build-baseline); sh tools/shards.sh check holds every test in exactly one
# shard. spin treats only test/*.rb as test programs, so the files of this
# directory are never run as tests of their own.
require_relative "../adapters_assembly"
require_relative "../adapters_command_container_actions"
require_relative "../adapters_container_listing_deadline"
require_relative "../adapters_diagnostic_selection"
require_relative "../adapters_dirty_rows"
require_relative "../adapters_explorer_light_row"
require_relative "../adapters_float_painter"
require_relative "../adapters_hint_group"
require_relative "../adapters_idle_tasks"
require_relative "../adapters_language_links"
require_relative "../adapters_notice_frame"
require_relative "../adapters_percent_bound"
require_relative "../adapters_row_fill_empty"
require_relative "../adapters_selected_row"
require_relative "../adapters_status_fields"
require_relative "../adapters_winbar_reading"
require_relative "../config_sync"
require_relative "../docs_log_grep_keys_review"
require_relative "../docs_log_grep_plugins_review"
require_relative "../docs_pr_text_review"
require_relative "../domain_buffer_unsaved"
require_relative "../domain_command_line_text"
require_relative "../domain_ex_grammar"
require_relative "../domain_grammar"
require_relative "../domain_icons"
require_relative "../domain_jump_list"
require_relative "../domain_keymap_known"
require_relative "../domain_keymap_walk"
require_relative "../domain_last_change_void"
require_relative "../domain_layout"
require_relative "../domain_line_delta"
require_relative "../domain_link_target_close"
require_relative "../domain_log_jump"
require_relative "../domain_log_level"
require_relative "../domain_log_path"
require_relative "../domain_log_scan"
require_relative "../domain_log_token"
require_relative "../domain_log_wrap"
require_relative "../domain_messages"
require_relative "../domain_reading_band_ground"
require_relative "../domain_reading_band_pads"
require_relative "../domain_reading_blocks"
require_relative "../domain_reading_front_matter"
require_relative "../domain_reading_item_end"
require_relative "../domain_reading_links"
require_relative "../domain_reading_records"
require_relative "../domain_reading_tables"
require_relative "../domain_tab_page_lone"
require_relative "../domain_theme_icons"
require_relative "../domain_utf8"
require_relative "../drivers_ansi_terminal_held_key"
require_relative "../drivers_ansi_terminal_reply"
require_relative "../drivers_disk_files_leak"
require_relative "../drivers_fiber_runner_cancel_applied"
require_relative "../drivers_fiber_runner_git"
require_relative "../drivers_fiber_runner_redraw_raise"
require_relative "../drivers_fiber_runner_timers"
require_relative "../drivers_program_job_cancel"
require_relative "../drivers_program_task_cancel"
require_relative "../editor_buffers"
require_relative "../editor_cmdline_edit"
require_relative "../editor_completion"
require_relative "../editor_containers_actions"
require_relative "../editor_containers_doing"
require_relative "../editor_containers_log_again"
require_relative "../editor_containers_log_count"
require_relative "../editor_containers_log_delete"
require_relative "../editor_containers_log_forget"
require_relative "../editor_containers_log_keys"
require_relative "../editor_containers_log_paging"
require_relative "../editor_containers_log_prompt_wrapped"
require_relative "../editor_containers_log_refollow"
require_relative "../editor_containers_log_tab"
require_relative "../editor_containers_log_titles"
require_relative "../editor_containers_panel"
require_relative "../editor_cut_finder"
require_relative "../editor_empty_states"
require_relative "../editor_explorer"
require_relative "../editor_explorer_git_reroot"
require_relative "../editor_finder_grep_dedent"
require_relative "../editor_finder_groups"
require_relative "../editor_finder_page_keys"
require_relative "../editor_finder_step_cells"
require_relative "../editor_float_inset_empty"
require_relative "../editor_float_joint"
require_relative "../editor_git_blame"
require_relative "../editor_git_diff_marker"
require_relative "../editor_git_panel_cursor"
require_relative "../editor_git_panel_open"
require_relative "../editor_git_pull_filters"
require_relative "../editor_git_root"
require_relative "../editor_git_signs_many"
require_relative "../editor_git_transport_busy"
require_relative "../editor_global"
require_relative "../editor_grep_number_code"
require_relative "../editor_insert"
require_relative "../editor_leader"
require_relative "../editor_modal_finder_empty"
require_relative "../editor_normal"
require_relative "../editor_palette_keys"
require_relative "../editor_paste_cmdline"
require_relative "../editor_plugins"
require_relative "../editor_popup_blame"
require_relative "../editor_registers"
require_relative "../editor_search"
require_relative "../editor_slots_close"
require_relative "../editor_tab_flows"
require_relative "../editor_undo"
require_relative "../lint_architecture"
require_relative "../lint_class_methods_names"
require_relative "../lint_headers"
require_relative "../lint_records"
require_relative "../plugins_container_log_place"
require_relative "../plugins_container_requests_disable"
require_relative "../plugins_containers_table"
require_relative "../plugins_dockerfile_tokens"
require_relative "../plugins_explorer_git_narrow"
require_relative "../plugins_finder_matcher"
require_relative "../plugins_host_read_buffer"
require_relative "../plugins_program_task"
require_relative "../ports_async"
require_relative "../smoke_editor"
require_relative "../use_cases_arrange_view"
require_relative "../use_cases_git_subcommand_dirs"
require_relative "../use_cases_plugin_hardening"
require_relative "../use_cases_reading_kept"
require_relative "../use_cases_reading_outline"
require_relative "../use_cases_toggle_reading"

module RunnerShard1
  # Runs the test of the name and answers true, or answers false when this
  # shard does not hold it.
  #: (String) -> bool
  def self.run(name)
    case name
    when "adapters_assembly" then AdaptersAssemblyTest.main
    when "adapters_command_container_actions" then AdaptersCommandContainerActionsTest.main
    when "adapters_container_listing_deadline" then AdaptersContainerListingDeadlineTest.main
    when "adapters_diagnostic_selection" then AdaptersDiagnosticSelectionTest.main
    when "adapters_dirty_rows" then AdaptersDirtyRowsTest.main
    when "adapters_explorer_light_row" then AdaptersExplorerLightRowTest.main
    when "adapters_float_painter" then AdaptersFloatPainterTest.main
    when "adapters_hint_group" then AdaptersHintGroupTest.main
    when "adapters_idle_tasks" then AdaptersIdleTasksTest.main
    when "adapters_language_links" then AdaptersLanguageLinksTest.main
    when "adapters_notice_frame" then AdaptersNoticeFrameTest.main
    when "adapters_percent_bound" then AdaptersPercentBoundTest.main
    when "adapters_row_fill_empty" then AdaptersRowFillEmptyTest.main
    when "adapters_selected_row" then AdaptersSelectedRowTest.main
    when "adapters_status_fields" then AdaptersStatusFieldsTest.main
    when "adapters_winbar_reading" then AdaptersWinbarReadingTest.main
    when "config_sync" then ConfigSyncTest.main
    when "docs_log_grep_keys_review" then DocsLogGrepKeysReviewTest.main
    when "docs_log_grep_plugins_review" then DocsLogGrepPluginsReviewTest.main
    when "docs_pr_text_review" then DocsPrTextReviewTest.main
    when "domain_buffer_unsaved" then DomainBufferUnsavedTest.main
    when "domain_command_line_text" then DomainCommandLineTextTest.main
    when "domain_ex_grammar" then DomainExGrammarTest.main
    when "domain_grammar" then DomainGrammarTest.main
    when "domain_icons" then DomainIconsTest.main
    when "domain_jump_list" then DomainJumpListTest.main
    when "domain_keymap_known" then DomainKeymapKnownTest.main
    when "domain_keymap_walk" then DomainKeymapWalkTest.main
    when "domain_last_change_void" then DomainLastChangeVoidTest.main
    when "domain_layout" then DomainLayoutTest.main
    when "domain_line_delta" then DomainLineDeltaTest.main
    when "domain_link_target_close" then DomainLinkTargetCloseTest.main
    when "domain_log_jump" then DomainLogJumpTest.main
    when "domain_log_level" then DomainLogLevelTest.main
    when "domain_log_path" then DomainLogPathTest.main
    when "domain_log_scan" then DomainLogScanTest.main
    when "domain_log_token" then DomainLogTokenTest.main
    when "domain_log_wrap" then DomainLogWrapTest.main
    when "domain_messages" then DomainMessagesTest.main
    when "domain_reading_band_ground" then DomainReadingBandGroundTest.main
    when "domain_reading_band_pads" then DomainReadingBandPadsTest.main
    when "domain_reading_blocks" then DomainReadingBlocksTest.main
    when "domain_reading_front_matter" then DomainReadingFrontMatterTest.main
    when "domain_reading_item_end" then DomainReadingItemEndTest.main
    when "domain_reading_links" then DomainReadingLinksTest.main
    when "domain_reading_records" then DomainReadingRecordsTest.main
    when "domain_reading_tables" then DomainReadingTablesTest.main
    when "domain_tab_page_lone" then DomainTabPageLoneTest.main
    when "domain_theme_icons" then DomainThemeIconsTest.main
    when "domain_utf8" then DomainUtf8Test.main
    when "drivers_ansi_terminal_held_key" then DriversAnsiTerminalHeldKeyTest.main
    when "drivers_ansi_terminal_reply" then DriversAnsiTerminalReplyTest.main
    when "drivers_disk_files_leak" then DriversDiskFilesLeakTest.main
    when "drivers_fiber_runner_cancel_applied" then DriversFiberRunnerCancelAppliedTest.main
    when "drivers_fiber_runner_git" then DriversFiberRunnerGitTest.main
    when "drivers_fiber_runner_redraw_raise" then DriversFiberRunnerRedrawRaiseTest.main
    when "drivers_fiber_runner_timers" then DriversFiberRunnerTimersTest.main
    when "drivers_program_job_cancel" then DriversProgramJobCancelTest.main
    when "drivers_program_task_cancel" then DriversProgramTaskCancelTest.main
    when "editor_buffers" then EditorBuffersTest.main
    when "editor_cmdline_edit" then EditorCmdlineEditTest.main
    when "editor_completion" then EditorCompletionTest.main
    when "editor_containers_actions" then EditorContainersActionsTest.main
    when "editor_containers_doing" then EditorContainersDoingTest.main
    when "editor_containers_log_again" then EditorContainersLogAgainTest.main
    when "editor_containers_log_count" then EditorContainersLogCountTest.main
    when "editor_containers_log_delete" then EditorContainersLogDeleteTest.main
    when "editor_containers_log_forget" then EditorContainersLogForgetTest.main
    when "editor_containers_log_keys" then EditorContainersLogKeysTest.main
    when "editor_containers_log_paging" then EditorContainersLogPagingTest.main
    when "editor_containers_log_prompt_wrapped" then EditorContainersLogPromptWrappedTest.main
    when "editor_containers_log_refollow" then EditorContainersLogRefollowTest.main
    when "editor_containers_log_tab" then EditorContainersLogTabTest.main
    when "editor_containers_log_titles" then EditorContainersLogTitlesTest.main
    when "editor_containers_panel" then EditorContainersPanelTest.main
    when "editor_cut_finder" then EditorCutFinderTest.main
    when "editor_empty_states" then EditorEmptyStatesTest.main
    when "editor_explorer" then EditorExplorerTest.main
    when "editor_explorer_git_reroot" then EditorExplorerGitRerootTest.main
    when "editor_finder_grep_dedent" then EditorFinderGrepDedentTest.main
    when "editor_finder_groups" then EditorFinderGroupsTest.main
    when "editor_finder_page_keys" then EditorFinderPageKeysTest.main
    when "editor_finder_step_cells" then EditorFinderStepCellsTest.main
    when "editor_float_inset_empty" then EditorFloatInsetEmptyTest.main
    when "editor_float_joint" then EditorFloatJointTest.main
    when "editor_git_blame" then EditorGitBlameTest.main
    when "editor_git_diff_marker" then EditorGitDiffMarkerTest.main
    when "editor_git_panel_cursor" then EditorGitPanelCursorTest.main
    when "editor_git_panel_open" then EditorGitPanelOpenTest.main
    when "editor_git_pull_filters" then EditorGitPullFiltersTest.main
    when "editor_git_root" then EditorGitRootTest.main
    when "editor_git_signs_many" then EditorGitSignsManyTest.main
    when "editor_git_transport_busy" then EditorGitTransportBusyTest.main
    when "editor_global" then EditorGlobalTest.main
    when "editor_grep_number_code" then EditorGrepNumberCodeTest.main
    when "editor_insert" then EditorInsertTest.main
    when "editor_leader" then EditorLeaderTest.main
    when "editor_modal_finder_empty" then EditorModalFinderEmptyTest.main
    when "editor_normal" then EditorNormalTest.main
    when "editor_palette_keys" then EditorPaletteKeysTest.main
    when "editor_paste_cmdline" then EditorPasteCmdlineTest.main
    when "editor_plugins" then EditorPluginsTest.main
    when "editor_popup_blame" then EditorPopupBlameTest.main
    when "editor_registers" then EditorRegistersTest.main
    when "editor_search" then EditorSearchTest.main
    when "editor_slots_close" then EditorSlotsCloseTest.main
    when "editor_tab_flows" then EditorTabFlowsTest.main
    when "editor_undo" then EditorUndoTest.main
    when "lint_architecture" then LintArchitectureTest.main
    when "lint_class_methods_names" then LintClassMethodsNamesTest.main
    when "lint_headers" then LintHeadersTest.main
    when "lint_records" then LintRecordsTest.main
    when "plugins_container_log_place" then PluginsContainerLogPlaceTest.main
    when "plugins_container_requests_disable" then PluginsContainerRequestsDisableTest.main
    when "plugins_containers_table" then PluginsContainersTableTest.main
    when "plugins_dockerfile_tokens" then PluginsDockerfileTokensTest.main
    when "plugins_explorer_git_narrow" then PluginsExplorerGitNarrowTest.main
    when "plugins_finder_matcher" then PluginsFinderMatcherTest.main
    when "plugins_host_read_buffer" then PluginsHostReadBufferTest.main
    when "plugins_program_task" then PluginsProgramTaskTest.main
    when "ports_async" then PortsAsyncTest.main
    when "smoke_editor" then SmokeEditorTest.main
    when "use_cases_arrange_view" then UseCasesArrangeViewTest.main
    when "use_cases_git_subcommand_dirs" then UseCasesGitSubcommandDirsTest.main
    when "use_cases_plugin_hardening" then UseCasesPluginHardeningTest.main
    when "use_cases_reading_kept" then UseCasesReadingKeptTest.main
    when "use_cases_reading_outline" then UseCasesReadingOutlineTest.main
    when "use_cases_toggle_reading" then UseCasesToggleReadingTest.main
    else
      return false
    end
    true
  end
end

if __FILE__ == $0
  name = ARGV[0].to_s
  unless RunnerShard1.run(name)
    STDERR.puts "run_all: unknown test #{name.inspect}; add it to a shard under test/runner/"
    exit 2
  end
end
