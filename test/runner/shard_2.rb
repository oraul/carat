# Shard 2 of the test runner: the tests below in one Spinel program, compiled
# once (make test-build compiles the shards side by side) into build/test/run_all_2.
# Each test is a module named after its file whose main is the test; run
# runs the one named and answers false for a name this shard does not hold,
# so every test runs in a process of its own, with its own output and exit
# status, which tools/run_tests.sh compares with the test's committed
# snapshot. test/runner/run_all.rb requires every shard and is the whole
# runner in one program (make analysis-budget, make diagnose, make
# build-baseline); sh tools/shards.sh check holds every test in exactly one
# shard. spin treats only test/*.rb as test programs, so the files of this
# directory are never run as tests of their own.
require_relative "../adapters_config_gateway"
require_relative "../adapters_depth_step"
require_relative "../adapters_escape_wait"
require_relative "../adapters_float_dim"
require_relative "../adapters_gateway_sync"
require_relative "../adapters_idle_keys"
require_relative "../adapters_language_gateway"
require_relative "../adapters_modal_backdrop"
require_relative "../adapters_pathless_language"
require_relative "../adapters_reading_ruler"
require_relative "../adapters_screen_presenter"
require_relative "../adapters_status_bar"
require_relative "../adapters_whitespace_marks"
require_relative "../config_icons_comment_review"
require_relative "../docs_action_kinds_review"
require_relative "../docs_keymap_scopes_review"
require_relative "../docs_log_proposal_review"
require_relative "../docs_pr_review_list"
require_relative "../docs_theme_groups_review"
require_relative "../domain_buffer"
require_relative "../domain_buffer_from_docs"
require_relative "../domain_ex_range"
require_relative "../domain_float_layer"
require_relative "../domain_folds"
require_relative "../domain_fuzzy_match"
require_relative "../domain_icons_nerd_kinds"
require_relative "../domain_keymap"
require_relative "../domain_keymap_alt_lt"
require_relative "../domain_keymap_values"
require_relative "../domain_keys"
require_relative "../domain_log_source_col"
require_relative "../domain_plugin_manifest"
require_relative "../domain_reading_footnotes"
require_relative "../domain_reading_inline"
require_relative "../domain_reading_link_parens"
require_relative "../domain_reading_quotes"
require_relative "../domain_reading_table_rhythm"
require_relative "../domain_selection"
require_relative "../domain_syntax_cache"
require_relative "../domain_tab_list"
require_relative "../domain_terminal_background"
require_relative "../domain_theme"
require_relative "../domain_theme_background"
require_relative "../domain_theme_roles"
require_relative "../domain_vim_pattern"
require_relative "../drivers_ansi_terminal"
require_relative "../drivers_disk_files"
require_relative "../drivers_fiber_runner_apply_raise"
require_relative "../drivers_fiber_runner_crash_order"
require_relative "../drivers_fiber_runner_failures"
require_relative "../drivers_fiber_runner_overrun"
require_relative "../drivers_fiber_runner_report"
require_relative "../drivers_fiber_runner_self_cancel"
require_relative "../drivers_fiber_runner_slowest"
require_relative "../drivers_fiber_runner_span"
require_relative "../drivers_fiber_runner_span_ms"
require_relative "../drivers_fiber_runner_told"
require_relative "../drivers_fiber_runner_writable"
require_relative "../drivers_program_job"
require_relative "../drivers_program_task"
require_relative "../editor_breadcrumbs"
require_relative "../editor_cmdline_complete"
require_relative "../editor_comments"
require_relative "../editor_completion_frame"
require_relative "../editor_containers_log_filter_follow"
require_relative "../editor_containers_log_jumps"
require_relative "../editor_containers_log_open"
require_relative "../editor_containers_log_pause"
require_relative "../editor_containers_log_prompt_long"
require_relative "../editor_containers_log_readout"
require_relative "../editor_containers_log_token"
require_relative "../editor_containers_log_wrap"
require_relative "../editor_containers_log_yank"
require_relative "../editor_containers_logs"
require_relative "../editor_cut_explorer"
require_relative "../editor_dockerfile"
require_relative "../editor_ex_patterns"
require_relative "../editor_explorer_git"
require_relative "../editor_finder_grep_cancel"
require_relative "../editor_finder_grep_stream"
require_relative "../editor_finder_page"
require_relative "../editor_finder_rows"
require_relative "../editor_float_footer"
require_relative "../editor_float_inset_preview"
require_relative "../editor_folds"
require_relative "../editor_git_diff"
require_relative "../editor_git_panel"
require_relative "../editor_git_panel_notes"
require_relative "../editor_git_pull_buffers"
require_relative "../editor_git_push_root"
require_relative "../editor_git_signs"
require_relative "../editor_git_stage"
require_relative "../editor_git_words"
require_relative "../editor_grep_cut_allocs"
require_relative "../editor_hint_borders"
require_relative "../editor_key_hints_panel"
require_relative "../editor_lazy_plugins"
require_relative "../editor_messages"
require_relative "../editor_motions"
require_relative "../editor_palette"
require_relative "../editor_palette_id"
require_relative "../editor_panel_width_git"
require_relative "../editor_recent_files"
require_relative "../editor_scroll"
require_relative "../editor_slots"
require_relative "../editor_syntax"
require_relative "../editor_transactions"
require_relative "../editor_word_completion"
require_relative "../lint_abstract"
require_relative "../lint_class_methods_calls"
require_relative "../lint_groups"
require_relative "../lint_map_tree"
require_relative "../lint_uses"
require_relative "../plugins_container_requests"
require_relative "../plugins_explorer"
require_relative "../plugins_explorer_git_conflict"
require_relative "../plugins_git_diff_prefix"
require_relative "../plugins_tasks_full"
require_relative "../plugins_void_answers"
require_relative "../testing_nested_table"
require_relative "../use_cases_actions"
require_relative "../use_cases_git_refusal"
require_relative "../use_cases_plugin_floats"
require_relative "../use_cases_plugins"
require_relative "../use_cases_reading_guard"
require_relative "../use_cases_reading_links"
require_relative "../use_cases_reading_search"

module RunnerShard2
  # Runs the test of the name and answers true, or answers false when this
  # shard does not hold it.
  #: (String) -> bool
  def self.run(name)
    case name
    when "adapters_config_gateway" then AdaptersConfigGatewayTest.main
    when "adapters_depth_step" then AdaptersDepthStepTest.main
    when "adapters_escape_wait" then AdaptersEscapeWaitTest.main
    when "adapters_float_dim" then AdaptersFloatDimTest.main
    when "adapters_gateway_sync" then AdaptersGatewaySyncTest.main
    when "adapters_idle_keys" then AdaptersIdleKeysTest.main
    when "adapters_language_gateway" then AdaptersLanguageGatewayTest.main
    when "adapters_modal_backdrop" then AdaptersModalBackdropTest.main
    when "adapters_pathless_language" then AdaptersPathlessLanguageTest.main
    when "adapters_reading_ruler" then AdaptersReadingRulerTest.main
    when "adapters_screen_presenter" then AdaptersScreenPresenterTest.main
    when "adapters_status_bar" then AdaptersStatusBarTest.main
    when "adapters_whitespace_marks" then AdaptersWhitespaceMarksTest.main
    when "config_icons_comment_review" then ConfigIconsCommentReviewTest.main
    when "docs_action_kinds_review" then DocsActionKindsReviewTest.main
    when "docs_keymap_scopes_review" then DocsKeymapScopesReviewTest.main
    when "docs_log_proposal_review" then DocsLogProposalReviewTest.main
    when "docs_pr_review_list" then DocsPrReviewListTest.main
    when "docs_theme_groups_review" then DocsThemeGroupsReviewTest.main
    when "domain_buffer" then DomainBufferTest.main
    when "domain_buffer_from_docs" then DomainBufferFromDocsTest.main
    when "domain_ex_range" then DomainExRangeTest.main
    when "domain_float_layer" then DomainFloatLayerTest.main
    when "domain_folds" then DomainFoldsTest.main
    when "domain_fuzzy_match" then DomainFuzzyMatchTest.main
    when "domain_icons_nerd_kinds" then DomainIconsNerdKindsTest.main
    when "domain_keymap" then DomainKeymapTest.main
    when "domain_keymap_alt_lt" then DomainKeymapAltLtTest.main
    when "domain_keymap_values" then DomainKeymapValuesTest.main
    when "domain_keys" then DomainKeysTest.main
    when "domain_log_source_col" then DomainLogSourceColTest.main
    when "domain_plugin_manifest" then DomainPluginManifestTest.main
    when "domain_reading_footnotes" then DomainReadingFootnotesTest.main
    when "domain_reading_inline" then DomainReadingInlineTest.main
    when "domain_reading_link_parens" then DomainReadingLinkParensTest.main
    when "domain_reading_quotes" then DomainReadingQuotesTest.main
    when "domain_reading_table_rhythm" then DomainReadingTableRhythmTest.main
    when "domain_selection" then DomainSelectionTest.main
    when "domain_syntax_cache" then DomainSyntaxCacheTest.main
    when "domain_tab_list" then DomainTabListTest.main
    when "domain_terminal_background" then DomainTerminalBackgroundTest.main
    when "domain_theme" then DomainThemeTest.main
    when "domain_theme_background" then DomainThemeBackgroundTest.main
    when "domain_theme_roles" then DomainThemeRolesTest.main
    when "domain_vim_pattern" then DomainVimPatternTest.main
    when "drivers_ansi_terminal" then DriversAnsiTerminalTest.main
    when "drivers_disk_files" then DriversDiskFilesTest.main
    when "drivers_fiber_runner_apply_raise" then DriversFiberRunnerApplyRaiseTest.main
    when "drivers_fiber_runner_crash_order" then DriversFiberRunnerCrashOrderTest.main
    when "drivers_fiber_runner_overrun" then DriversFiberRunnerOverrunTest.main
    when "drivers_fiber_runner_self_cancel" then DriversFiberRunnerSelfCancelTest.main
    when "drivers_fiber_runner_failures" then DriversFiberRunnerFailuresTest.main
    when "drivers_fiber_runner_told" then DriversFiberRunnerToldTest.main
    when "drivers_fiber_runner_slowest" then DriversFiberRunnerSlowestTest.main
    when "drivers_fiber_runner_report" then DriversFiberRunnerReportTest.main
    when "drivers_fiber_runner_span" then DriversFiberRunnerSpanTest.main
    when "drivers_fiber_runner_span_ms" then DriversFiberRunnerSpanMsTest.main
    when "drivers_fiber_runner_writable" then DriversFiberRunnerWritableTest.main
    when "drivers_program_job" then DriversProgramJobTest.main
    when "drivers_program_task" then DriversProgramTaskTest.main
    when "editor_breadcrumbs" then EditorBreadcrumbsTest.main
    when "editor_cmdline_complete" then EditorCmdlineCompleteTest.main
    when "editor_comments" then EditorCommentsTest.main
    when "editor_completion_frame" then EditorCompletionFrameTest.main
    when "editor_containers_log_filter_follow" then EditorContainersLogFilterFollowTest.main
    when "editor_containers_log_jumps" then EditorContainersLogJumpsTest.main
    when "editor_containers_log_open" then EditorContainersLogOpenTest.main
    when "editor_containers_log_pause" then EditorContainersLogPauseTest.main
    when "editor_containers_log_prompt_long" then EditorContainersLogPromptLongTest.main
    when "editor_containers_log_readout" then EditorContainersLogReadoutTest.main
    when "editor_containers_log_token" then EditorContainersLogTokenTest.main
    when "editor_containers_log_wrap" then EditorContainersLogWrapTest.main
    when "editor_containers_log_yank" then EditorContainersLogYankTest.main
    when "editor_containers_logs" then EditorContainersLogsTest.main
    when "editor_cut_explorer" then EditorCutExplorerTest.main
    when "editor_dockerfile" then EditorDockerfileTest.main
    when "editor_ex_patterns" then EditorExPatternsTest.main
    when "editor_explorer_git" then EditorExplorerGitTest.main
    when "editor_finder_grep_cancel" then EditorFinderGrepCancelTest.main
    when "editor_finder_grep_stream" then EditorFinderGrepStreamTest.main
    when "editor_finder_page" then EditorFinderPageTest.main
    when "editor_finder_rows" then EditorFinderRowsTest.main
    when "editor_float_footer" then EditorFloatFooterTest.main
    when "editor_float_inset_preview" then EditorFloatInsetPreviewTest.main
    when "editor_folds" then EditorFoldsTest.main
    when "editor_git_diff" then EditorGitDiffTest.main
    when "editor_git_panel" then EditorGitPanelTest.main
    when "editor_git_panel_notes" then EditorGitPanelNotesTest.main
    when "editor_git_pull_buffers" then EditorGitPullBuffersTest.main
    when "editor_git_push_root" then EditorGitPushRootTest.main
    when "editor_git_signs" then EditorGitSignsTest.main
    when "editor_git_stage" then EditorGitStageTest.main
    when "editor_git_words" then EditorGitWordsTest.main
    when "editor_grep_cut_allocs" then EditorGrepCutAllocsTest.main
    when "editor_hint_borders" then EditorHintBordersTest.main
    when "editor_key_hints_panel" then EditorKeyHintsPanelTest.main
    when "editor_lazy_plugins" then EditorLazyPluginsTest.main
    when "editor_messages" then EditorMessagesTest.main
    when "editor_motions" then EditorMotionsTest.main
    when "editor_palette" then EditorPaletteTest.main
    when "editor_palette_id" then EditorPaletteIdTest.main
    when "editor_panel_width_git" then EditorPanelWidthGitTest.main
    when "editor_recent_files" then EditorRecentFilesTest.main
    when "editor_scroll" then EditorScrollTest.main
    when "editor_slots" then EditorSlotsTest.main
    when "editor_syntax" then EditorSyntaxTest.main
    when "editor_transactions" then EditorTransactionsTest.main
    when "editor_word_completion" then EditorWordCompletionTest.main
    when "lint_abstract" then LintAbstractTest.main
    when "lint_class_methods_calls" then LintClassMethodsCallsTest.main
    when "lint_groups" then LintGroupsTest.main
    when "lint_map_tree" then LintMapTreeTest.main
    when "lint_uses" then LintUsesTest.main
    when "plugins_container_requests" then PluginsContainerRequestsTest.main
    when "plugins_explorer" then PluginsExplorerTest.main
    when "plugins_explorer_git_conflict" then PluginsExplorerGitConflictTest.main
    when "plugins_git_diff_prefix" then PluginsGitDiffPrefixTest.main
    when "plugins_tasks_full" then PluginsTasksFullTest.main
    when "plugins_void_answers" then PluginsVoidAnswersTest.main
    when "testing_nested_table" then TestingNestedTableTest.main
    when "use_cases_actions" then UseCasesActionsTest.main
    when "use_cases_git_refusal" then UseCasesGitRefusalTest.main
    when "use_cases_plugin_floats" then UseCasesPluginFloatsTest.main
    when "use_cases_plugins" then UseCasesPluginsTest.main
    when "use_cases_reading_guard" then UseCasesReadingGuardTest.main
    when "use_cases_reading_links" then UseCasesReadingLinksTest.main
    when "use_cases_reading_search" then UseCasesReadingSearchTest.main
    else
      return false
    end
    true
  end
end

if __FILE__ == $0
  name = ARGV[0].to_s
  unless RunnerShard2.run(name)
    STDERR.puts "run_all: unknown test #{name.inspect}; add it to a shard under test/runner/"
    exit 2
  end
end
