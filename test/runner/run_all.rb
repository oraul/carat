# The test runner: every test program under test/ in one Spinel program,
# compiled once. Each test is a module named after its file whose main is
# the test; the runner runs the one named by its argument, so every test
# runs in a process of its own, with its own output and exit status, which
# tools/run_tests.sh compares with the test's committed snapshot. spin
# treats only test/*.rb as test programs, so this file, one directory
# down, is not run as a test of its own.
require_relative "../adapters_assembly"
require_relative "../adapters_command_container_actions"
require_relative "../adapters_command_containers"
require_relative "../adapters_command_containers_missing"
require_relative "../adapters_container_listing_deadline"
require_relative "../adapters_depth_step"
require_relative "../adapters_gateway_sync"
require_relative "../adapters_gateway_candidates"
require_relative "../adapters_popup_anchor"
require_relative "../adapters_popup_flip"
require_relative "../adapters_diagnostic_selection"
require_relative "../adapters_editor_assembly_close"
require_relative "../adapters_config_gateway"
require_relative "../adapters_dirty_rows"
require_relative "../adapters_float_boxes"
require_relative "../adapters_float_dim"
require_relative "../adapters_float_painter"
require_relative "../adapters_frame_presenter"
require_relative "../adapters_hover"
require_relative "../adapters_definitions"
require_relative "../adapters_escape_wait"
require_relative "../adapters_escape_remaining"
require_relative "../adapters_idle_keys"
require_relative "../adapters_idle_tasks"
require_relative "../adapters_indent_guides"
require_relative "../adapters_input_controller_background"
require_relative "../adapters_message_edge"
require_relative "../adapters_modal_backdrop"
require_relative "../adapters_notice_wrap"
require_relative "../adapters_notice_title"
require_relative "../adapters_notice_frame"
require_relative "../adapters_hint_group"
require_relative "../adapters_hit_enter"
require_relative "../adapters_reading_ruler"
require_relative "../adapters_row_fill_empty"
require_relative "../adapters_row_fill_explorer"
require_relative "../adapters_explorer_light_row"
require_relative "../adapters_row_fill_git"
require_relative "../adapters_selected_row"
require_relative "../adapters_status_fields"
require_relative "../adapters_whitespace_marks"
require_relative "../config_icons_comment_review"
require_relative "../docs_finder_empty_review"
require_relative "../docs_pr_counts_review"
require_relative "../docs_pr_review_list"
require_relative "../docs_pr_text_review"
require_relative "../docs_readme_progress_review"
require_relative "../docs_start_screen_review"
require_relative "../docs_theme_groups_review"
require_relative "../domain_buffer_feed_void"
require_relative "../domain_buffer_from_docs"
require_relative "../domain_buffer_unsaved"
require_relative "../domain_command_line_text"
require_relative "../domain_container"
require_relative "../domain_container_config"
require_relative "../domain_docs_text_shift"
require_relative "../domain_file_uri"
require_relative "../domain_keymap_alt_lt"
require_relative "../domain_keymap_known"
require_relative "../domain_keymap_leader"
require_relative "../domain_keymap_scopes"
require_relative "../domain_keymap_values"
require_relative "../domain_keymap_walk"
require_relative "../domain_line_delta"
require_relative "../domain_completion_docs"
require_relative "../domain_filetype_dockerfile"
require_relative "../domain_folds"
require_relative "../domain_icons_nerd_kinds"
require_relative "../domain_jump_list"
require_relative "../adapters_key_decoder"
require_relative "../adapters_key_decoder_split"
require_relative "../adapters_language_gateway"
require_relative "../adapters_language_links"
require_relative "../adapters_pathless_language"
require_relative "../adapters_screen_presenter"
require_relative "../adapters_server_completions"
require_relative "../adapters_signature"
require_relative "../adapters_status_bar"
require_relative "../adapters_tab_bar"
require_relative "../adapters_visual_calm"
require_relative "../adapters_winbar_reading"
require_relative "../adapters_cut_winbar"
require_relative "../config_sync"
require_relative "../domain_buffer"
require_relative "../domain_buffer_list"
require_relative "../domain_display_width"
require_relative "../domain_edits"
require_relative "../domain_ex_grammar"
require_relative "../domain_ex_range"
require_relative "../domain_filetype"
require_relative "../domain_float_layer"
require_relative "../domain_frame"
require_relative "../domain_fuzzy_match"
require_relative "../domain_global"
require_relative "../domain_grammar"
require_relative "../domain_icons"
require_relative "../domain_keymap"
require_relative "../domain_keys"
require_relative "../domain_layout"
require_relative "../domain_line_cache"
require_relative "../domain_log_level"
require_relative "../domain_log_wrap"
require_relative "../domain_markdown_text"
require_relative "../domain_messages"
require_relative "../domain_options_config"
require_relative "../domain_plugin_manifest"
require_relative "../domain_rc_parser"
require_relative "../domain_reading_band_ground"
require_relative "../domain_reading_band_pads"
require_relative "../domain_reading_blocks"
require_relative "../domain_reading_code"
require_relative "../domain_reading_diagram"
require_relative "../domain_reading_edges"
require_relative "../domain_reading_footnotes"
require_relative "../domain_reading_front_matter"
require_relative "../domain_reading_hang"
require_relative "../domain_reading_headings"
require_relative "../domain_reading_inline"
require_relative "../domain_reading_item_end"
require_relative "../domain_reading_item_fence"
require_relative "../domain_reading_link_parens"
require_relative "../domain_reading_link_angle"
require_relative "../domain_link_target_close"
require_relative "../domain_reading_links"
require_relative "../domain_reading_lists"
require_relative "../domain_reading_ordered"
require_relative "../domain_reading_quotes"
require_relative "../domain_reading_records"
require_relative "../domain_reading_rules"
require_relative "../domain_reading_tables"
require_relative "../domain_reading_table_fit"
require_relative "../domain_reading_table_rhythm"
require_relative "../domain_reading_wrap"
require_relative "../domain_registers"
require_relative "../domain_rpc_framer"
require_relative "../domain_running_task"
require_relative "../domain_search"
require_relative "../domain_search_pad_rows"
require_relative "../domain_selection"
require_relative "../domain_signature_request"
require_relative "../domain_slot"
require_relative "../domain_start_gem"
require_relative "../domain_substitute"
require_relative "../domain_syntax_cache"
require_relative "../domain_tab_list"
require_relative "../domain_tab_page_lone"
require_relative "../domain_table_cells"
require_relative "../domain_terminal_background"
require_relative "../domain_theme"
require_relative "../domain_theme_background"
require_relative "../domain_theme_blue"
require_relative "../domain_theme_cursor_line"
require_relative "../domain_theme_groups"
require_relative "../domain_theme_icons"
require_relative "../domain_theme_roles"
require_relative "../domain_trusted_roots"
require_relative "../domain_undo_tree"
require_relative "../domain_utf8"
require_relative "../domain_vim_pattern"
require_relative "../doubles_fake_containers"
require_relative "../drivers_ansi_terminal"
require_relative "../drivers_ansi_terminal_reply"
require_relative "../drivers_ansi_terminal_reply_grows"
require_relative "../drivers_command_containers"
require_relative "../drivers_disk_files"
require_relative "../drivers_disk_files_leak"
require_relative "../drivers_disk_files_names"
require_relative "../drivers_fiber_runner"
require_relative "../drivers_fiber_runner_apply_raise"
require_relative "../drivers_fiber_runner_cancel_applied"
require_relative "../drivers_fiber_runner_cancel_raise"
require_relative "../drivers_fiber_runner_crash"
require_relative "../drivers_fiber_runner_crash_order"
require_relative "../drivers_fiber_runner_git"
require_relative "../drivers_fiber_runner_io"
require_relative "../drivers_fiber_runner_overrun"
require_relative "../drivers_fiber_runner_redraw_raise"
require_relative "../drivers_fiber_runner_results"
require_relative "../drivers_fiber_runner_script_error"
require_relative "../drivers_fiber_runner_self_cancel"
require_relative "../drivers_fiber_runner_names"
require_relative "../drivers_fiber_runner_timers"
require_relative "../drivers_main_loop"
require_relative "../drivers_process_runner"
require_relative "../drivers_program_job"
require_relative "../drivers_program_job_cancel"
require_relative "../drivers_program_job_continuation"
require_relative "../drivers_program_job_long"
require_relative "../drivers_program_task"
require_relative "../drivers_program_task_cancel"
require_relative "../drivers_reading_rebuild"
require_relative "../drivers_socket_probe"
require_relative "../editor_buffers"
require_relative "../editor_case_operators"
require_relative "../editor_cmdline"
require_relative "../editor_cmdline_complete"
require_relative "../editor_cmdline_edit"
require_relative "../editor_cmdline_scratch"
require_relative "../editor_colorscheme"
require_relative "../editor_comments"
require_relative "../editor_completion"
require_relative "../editor_completion_docs"
require_relative "../editor_completion_detail"
require_relative "../editor_completion_frame"
require_relative "../editor_containers_actions"
require_relative "../editor_containers_cells"
require_relative "../editor_containers_columns"
require_relative "../editor_containers_doing"
require_relative "../editor_containers_paging"
require_relative "../editor_containers_empty"
require_relative "../editor_containers_head"
require_relative "../editor_containers_log_again"
require_relative "../editor_containers_log_alloc"
require_relative "../editor_containers_log_cells"
require_relative "../editor_containers_log_count"
require_relative "../editor_containers_log_follow"
require_relative "../editor_containers_log_head"
require_relative "../editor_containers_log_keys"
require_relative "../editor_containers_log_levels"
require_relative "../editor_containers_log_marks"
require_relative "../editor_containers_log_paging"
require_relative "../editor_containers_log_pause"
require_relative "../editor_containers_log_rebuild"
require_relative "../editor_containers_log_split"
require_relative "../editor_containers_log_tab"
require_relative "../editor_containers_log_wrap"
require_relative "../editor_containers_logs"
require_relative "../editor_containers_panel"
require_relative "../editor_containers_port"
require_relative "../editor_containers_slow"
require_relative "../editor_dockerfile"
require_relative "../editor_empty_states"
require_relative "../editor_ex_marks"
require_relative "../editor_ex_offsets"
require_relative "../editor_ex_patterns"
require_relative "../editor_explorer"
require_relative "../editor_explorer_cursor_row"
require_relative "../editor_explorer_current_name"
require_relative "../editor_explorer_git"
require_relative "../editor_explorer_git_reroot"
require_relative "../editor_finder"
require_relative "../editor_finder_grep"
require_relative "../editor_finder_grep_cancel"
require_relative "../editor_finder_grep_dedent"
require_relative "../editor_finder_grep_preview"
require_relative "../editor_finder_grep_room"
require_relative "../editor_finder_grep_stream"
require_relative "../editor_finder_groups"
require_relative "../editor_finder_left_cut"
require_relative "../editor_finder_left_cut_wide"
require_relative "../editor_finder_preview_cut"
require_relative "../editor_finder_rows"
require_relative "../editor_finder_step_cells"
require_relative "../editor_finder_thirds"
require_relative "../editor_git_panel_notes"
require_relative "../editor_grep_cut"
require_relative "../editor_grep_number_code"
require_relative "../editor_grep_path_column"
require_relative "../editor_grep_row_cache"
require_relative "../editor_cut_palette"
require_relative "../editor_cut_finder"
require_relative "../editor_cut_explorer"
require_relative "../editor_cut_git"
require_relative "../editor_float_footer"
require_relative "../editor_float_inset_empty"
require_relative "../editor_float_inset_hover"
require_relative "../editor_key_hints_window"
require_relative "../editor_palette_columns"
require_relative "../editor_palette_id"
require_relative "../editor_palette_keys"
require_relative "../editor_palette_keys_once"
require_relative "../editor_popup_blame"
require_relative "../editor_popup_blame_border"
require_relative "../editor_float_inset_palette"
require_relative "../editor_float_inset_preview"
require_relative "../editor_float_joint"
require_relative "../editor_floats"
require_relative "../editor_folds"
require_relative "../editor_git_panel"
require_relative "../editor_git_panel_open"
require_relative "../editor_git_panel_slow"
require_relative "../editor_git_panel_groups"
require_relative "../editor_git_panel_cursor"
require_relative "../editor_git_panel_letters"
require_relative "../editor_git_panel_title"
require_relative "../editor_git_signs"
require_relative "../editor_git_signs_stale"
require_relative "../editor_git_signs_many"
require_relative "../editor_git_signs_tasks"
require_relative "../editor_git_bytes"
require_relative "../editor_git_commit"
require_relative "../editor_recent_base"
require_relative "../editor_slots_close"
require_relative "../plugins_container_log_place"
require_relative "../plugins_container_requests"
require_relative "../plugins_container_requests_disable"
require_relative "../plugins_containers_table"
require_relative "../plugins_dockerfile_state"
require_relative "../plugins_dockerfile_tokens"
require_relative "../plugins_syntax_activate"
require_relative "../plugins_void_answers"
require_relative "../use_cases_docs_surface"
require_relative "../use_cases_git_transport"
require_relative "../use_cases_git_transport_env"
require_relative "../editor_git_push_pull"
require_relative "../editor_git_pull_buffers"
require_relative "../editor_git_pull_filters"
require_relative "../editor_git_pull_root"
require_relative "../editor_git_push_root"
require_relative "../editor_git_transport_busy"
require_relative "../editor_git_diff"
require_relative "../editor_git_diff_marker"
require_relative "../editor_git_blame"
require_relative "../editor_git_diff_refusals"
require_relative "../editor_git_view_root"
require_relative "../editor_git_filters"
require_relative "../editor_git_words"
require_relative "../editor_git_root"
require_relative "../editor_git_root_lines"
require_relative "../editor_git_root_cr"
require_relative "../editor_git_unstage"
require_relative "../editor_git_stage"
require_relative "../editor_global"
require_relative "../editor_grammar"
require_relative "../editor_insert"
require_relative "../editor_jumps"
require_relative "../editor_key_hints"
require_relative "../editor_hint_borders"
require_relative "../editor_hint_columns"
require_relative "../editor_key_queue"
require_relative "../editor_lazy_plugins"
require_relative "../editor_leader"
require_relative "../editor_line_commands"
require_relative "../editor_lsp"
require_relative "../editor_messages"
require_relative "../editor_modal_finder_empty"
require_relative "../editor_modal_finder_place"
require_relative "../editor_modal_palette_place"
require_relative "../editor_motions"
require_relative "../editor_normal"
require_relative "../editor_operators"
require_relative "../editor_palette"
require_relative "../editor_plugins"
require_relative "../editor_recent_files"
require_relative "../editor_registers"
require_relative "../editor_repeat"
require_relative "../editor_screen"
require_relative "../editor_scroll"
require_relative "../editor_search"
require_relative "../editor_set_options"
require_relative "../editor_side_width"
require_relative "../editor_panel_width_git"
require_relative "../editor_panel_width_explorer"
require_relative "../editor_slots"
require_relative "../editor_breadcrumbs"
require_relative "../editor_start_screen"
require_relative "../editor_substitute"
require_relative "../editor_syntax"
require_relative "../editor_tab_flows"
require_relative "../editor_tabs"
require_relative "../editor_text_objects"
require_relative "../editor_transactions"
require_relative "../editor_undo"
require_relative "../editor_visual"
require_relative "../editor_windows"
require_relative "../editor_word_completion"
require_relative "../json"
require_relative "../lint"
require_relative "../lint_architecture"
require_relative "../lint_boundary"
require_relative "../lint_class_methods"
require_relative "../lint_groups"
require_relative "../lint_headers"
require_relative "../lint_headers_tree"
require_relative "../lint_map"
require_relative "../lint_map_tree"
require_relative "../lint_records"
require_relative "../lint_threads"
require_relative "../lint_uses"
require_relative "../plugins_explorer"
require_relative "../plugins_explorer_git"
require_relative "../plugins_explorer_git_narrow"
require_relative "../plugins_explorer_git_conflict"
require_relative "../plugins_finder_matcher"
require_relative "../plugins_git_signs_diff"
require_relative "../plugins_git_docs"
require_relative "../plugins_git_diff_prefix"
require_relative "../plugins_git_status"
require_relative "../plugins_git_invisible"
require_relative "../plugins_git_format_ranges"
require_relative "../plugins_program_task"
require_relative "../plugins_program_task_limit"
require_relative "../plugins_ruby"
require_relative "../plugins_tasks"
require_relative "../plugins_tasks_cancel"
require_relative "../plugins_tasks_crash"
require_relative "../plugins_tasks_full"
require_relative "../plugins_tasks_names"
require_relative "../ports_async"
require_relative "../ports_async_abandon"
require_relative "../ports_async_cancel_raise"
require_relative "../smoke_editor"
require_relative "../use_cases_actions"
require_relative "../use_cases_arrange_view"
require_relative "../use_cases_ex"
require_relative "../use_cases_git_refusal"
require_relative "../use_cases_git_dirs"
require_relative "../use_cases_git_subcommand_dirs"
require_relative "../use_cases_plugin_files"
require_relative "../use_cases_plugin_floats"
require_relative "../use_cases_plugin_hardening"
require_relative "../use_cases_plugin_host_base"
require_relative "../use_cases_plugin_syntax"
require_relative "../use_cases_plugins"
require_relative "../use_cases_reading_colour"
require_relative "../use_cases_reading_guard"
require_relative "../use_cases_reading_kept"
require_relative "../use_cases_reading_kept_cap"
require_relative "../use_cases_reading_keys"
require_relative "../use_cases_reading_links"
require_relative "../use_cases_reading_outline"
require_relative "../use_cases_reading_position"
require_relative "../use_cases_reading_rebuild"
require_relative "../use_cases_reading_search"
require_relative "../use_cases_toggle_reading"

case ARGV[0]
when "adapters_assembly" then AdaptersAssemblyTest.main
when "adapters_command_container_actions" then AdaptersCommandContainerActionsTest.main
when "adapters_command_containers" then AdaptersCommandContainersTest.main
when "adapters_command_containers_missing" then AdaptersCommandContainersMissingTest.main
when "adapters_container_listing_deadline" then AdaptersContainerListingDeadlineTest.main
when "adapters_depth_step" then AdaptersDepthStepTest.main
when "adapters_gateway_sync" then AdaptersGatewaySyncTest.main
when "adapters_gateway_candidates" then AdaptersGatewayCandidatesTest.main
when "adapters_popup_anchor" then AdaptersPopupAnchorTest.main
when "adapters_popup_flip" then AdaptersPopupFlipTest.main
when "adapters_diagnostic_selection" then AdaptersDiagnosticSelectionTest.main
when "adapters_editor_assembly_close" then AdaptersEditorAssemblyCloseTest.main
when "adapters_config_gateway" then AdaptersConfigGatewayTest.main
when "adapters_dirty_rows" then AdaptersDirtyRowsTest.main
when "adapters_float_boxes" then AdaptersFloatBoxesTest.main
when "adapters_float_dim" then AdaptersFloatDimTest.main
when "adapters_float_painter" then AdaptersFloatPainterTest.main
when "adapters_frame_presenter" then AdaptersFramePresenterTest.main
when "adapters_hover" then AdaptersHoverTest.main
when "adapters_definitions" then AdaptersDefinitionsTest.main
when "adapters_escape_wait" then AdaptersEscapeWaitTest.main
when "adapters_escape_remaining" then AdaptersEscapeRemainingTest.main
when "adapters_idle_keys" then AdaptersIdleKeysTest.main
when "adapters_idle_tasks" then AdaptersIdleTasksTest.main
when "adapters_indent_guides" then AdaptersIndentGuidesTest.main
when "adapters_input_controller_background" then AdaptersInputControllerBackgroundTest.main
when "adapters_message_edge" then AdaptersMessageEdgeTest.main
when "adapters_modal_backdrop" then AdaptersModalBackdropTest.main
when "adapters_notice_wrap" then AdaptersNoticeWrapTest.main
when "adapters_notice_title" then AdaptersNoticeTitleTest.main
when "adapters_notice_frame" then AdaptersNoticeFrameTest.main
when "adapters_hint_group" then AdaptersHintGroupTest.main
when "adapters_hit_enter" then AdaptersHitEnterTest.main
when "adapters_row_fill_empty" then AdaptersRowFillEmptyTest.main
when "adapters_row_fill_explorer" then AdaptersRowFillExplorerTest.main
when "adapters_explorer_light_row" then AdaptersExplorerLightRowTest.main
when "adapters_row_fill_git" then AdaptersRowFillGitTest.main
when "adapters_selected_row" then AdaptersSelectedRowTest.main
when "adapters_status_fields" then AdaptersStatusFieldsTest.main
when "adapters_whitespace_marks" then AdaptersWhitespaceMarksTest.main
when "config_icons_comment_review" then ConfigIconsCommentReviewTest.main
when "docs_finder_empty_review" then DocsFinderEmptyReviewTest.main
when "docs_pr_counts_review" then DocsPrCountsReviewTest.main
when "docs_pr_review_list" then DocsPrReviewListTest.main
when "docs_pr_text_review" then DocsPrTextReviewTest.main
when "docs_readme_progress_review" then DocsReadmeProgressReviewTest.main
when "docs_start_screen_review" then DocsStartScreenReviewTest.main
when "docs_theme_groups_review" then DocsThemeGroupsReviewTest.main
when "domain_buffer_feed_void" then DomainBufferFeedVoidTest.main
when "domain_buffer_from_docs" then DomainBufferFromDocsTest.main
when "domain_buffer_unsaved" then DomainBufferUnsavedTest.main
when "domain_command_line_text" then DomainCommandLineTextTest.main
when "domain_container" then DomainContainerTest.main
when "domain_container_config" then DomainContainerConfigTest.main
when "domain_docs_text_shift" then DomainDocsTextShiftTest.main
when "domain_file_uri" then DomainFileUriTest.main
when "domain_keymap_alt_lt" then DomainKeymapAltLtTest.main
when "domain_keymap_known" then DomainKeymapKnownTest.main
when "domain_keymap_leader" then DomainKeymapLeaderTest.main
when "domain_keymap_scopes" then DomainKeymapScopesTest.main
when "domain_keymap_values" then DomainKeymapValuesTest.main
when "domain_keymap_walk" then DomainKeymapWalkTest.main
when "domain_line_delta" then DomainLineDeltaTest.main
when "domain_completion_docs" then DomainCompletionDocsTest.main
when "domain_filetype_dockerfile" then DomainFiletypeDockerfileTest.main
when "domain_folds" then DomainFoldsTest.main
when "domain_icons_nerd_kinds" then DomainIconsNerdKindsTest.main
when "domain_jump_list" then DomainJumpListTest.main
when "adapters_key_decoder" then AdaptersKeyDecoderTest.main
when "adapters_key_decoder_split" then AdaptersKeyDecoderSplitTest.main
when "adapters_language_gateway" then AdaptersLanguageGatewayTest.main
when "adapters_language_links" then AdaptersLanguageLinksTest.main
when "adapters_pathless_language" then AdaptersPathlessLanguageTest.main
when "adapters_reading_ruler" then AdaptersReadingRulerTest.main
when "adapters_screen_presenter" then AdaptersScreenPresenterTest.main
when "adapters_server_completions" then AdaptersServerCompletionsTest.main
when "adapters_signature" then AdaptersSignatureTest.main
when "adapters_status_bar" then AdaptersStatusBarTest.main
when "adapters_tab_bar" then AdaptersTabBarTest.main
when "adapters_visual_calm" then AdaptersVisualCalmTest.main
when "adapters_winbar_reading" then AdaptersWinbarReadingTest.main
when "adapters_cut_winbar" then AdaptersCutWinbarTest.main
when "config_sync" then ConfigSyncTest.main
when "domain_buffer" then DomainBufferTest.main
when "domain_buffer_list" then DomainBufferListTest.main
when "domain_display_width" then DomainDisplayWidthTest.main
when "domain_edits" then DomainEditsTest.main
when "domain_ex_grammar" then DomainExGrammarTest.main
when "domain_ex_range" then DomainExRangeTest.main
when "domain_filetype" then DomainFiletypeTest.main
when "domain_float_layer" then DomainFloatLayerTest.main
when "domain_frame" then DomainFrameTest.main
when "domain_fuzzy_match" then DomainFuzzyMatchTest.main
when "domain_global" then DomainGlobalTest.main
when "domain_grammar" then DomainGrammarTest.main
when "domain_icons" then DomainIconsTest.main
when "domain_keymap" then DomainKeymapTest.main
when "domain_keys" then DomainKeysTest.main
when "domain_layout" then DomainLayoutTest.main
when "domain_line_cache" then DomainLineCacheTest.main
when "domain_log_level" then DomainLogLevelTest.main
when "domain_log_wrap" then DomainLogWrapTest.main
when "domain_markdown_text" then DomainMarkdownTextTest.main
when "domain_messages" then DomainMessagesTest.main
when "domain_options_config" then DomainOptionsConfigTest.main
when "domain_plugin_manifest" then DomainPluginManifestTest.main
when "domain_rc_parser" then DomainRcParserTest.main
when "domain_reading_band_ground" then DomainReadingBandGroundTest.main
when "domain_reading_band_pads" then DomainReadingBandPadsTest.main
when "domain_reading_blocks" then DomainReadingBlocksTest.main
when "domain_reading_code" then DomainReadingCodeTest.main
when "domain_reading_diagram" then DomainReadingDiagramTest.main
when "domain_reading_edges" then DomainReadingEdgesTest.main
when "domain_reading_footnotes" then DomainReadingFootnotesTest.main
when "domain_reading_front_matter" then DomainReadingFrontMatterTest.main
when "domain_reading_hang" then DomainReadingHangTest.main
when "domain_reading_headings" then DomainReadingHeadingsTest.main
when "domain_reading_inline" then DomainReadingInlineTest.main
when "domain_reading_item_end" then DomainReadingItemEndTest.main
when "domain_reading_item_fence" then DomainReadingItemFenceTest.main
when "domain_reading_link_parens" then DomainReadingLinkParensTest.main
when "domain_reading_link_angle" then DomainReadingLinkAngleTest.main
when "domain_link_target_close" then DomainLinkTargetCloseTest.main
when "domain_reading_links" then DomainReadingLinksTest.main
when "domain_reading_lists" then DomainReadingListsTest.main
when "domain_reading_ordered" then DomainReadingOrderedTest.main
when "domain_reading_quotes" then DomainReadingQuotesTest.main
when "domain_reading_records" then DomainReadingRecordsTest.main
when "domain_reading_rules" then DomainReadingRulesTest.main
when "domain_reading_tables" then DomainReadingTablesTest.main
when "domain_reading_table_fit" then DomainReadingTableFitTest.main
when "domain_reading_table_rhythm" then DomainReadingTableRhythmTest.main
when "domain_reading_wrap" then DomainReadingWrapTest.main
when "domain_registers" then DomainRegistersTest.main
when "domain_rpc_framer" then DomainRpcFramerTest.main
when "domain_running_task" then DomainRunningTaskTest.main
when "domain_search" then DomainSearchTest.main
when "domain_search_pad_rows" then DomainSearchPadRowsTest.main
when "domain_selection" then DomainSelectionTest.main
when "domain_signature_request" then DomainSignatureRequestTest.main
when "domain_slot" then DomainSlotTest.main
when "domain_start_gem" then DomainStartGemTest.main
when "domain_substitute" then DomainSubstituteTest.main
when "domain_syntax_cache" then DomainSyntaxCacheTest.main
when "domain_tab_list" then DomainTabListTest.main
when "domain_tab_page_lone" then DomainTabPageLoneTest.main
when "domain_table_cells" then DomainTableCellsTest.main
when "domain_terminal_background" then DomainTerminalBackgroundTest.main
when "domain_theme" then DomainThemeTest.main
when "domain_theme_background" then DomainThemeBackgroundTest.main
when "domain_theme_blue" then DomainThemeBlueTest.main
when "domain_theme_cursor_line" then DomainThemeCursorLineTest.main
when "domain_theme_groups" then DomainThemeGroupsTest.main
when "domain_theme_icons" then DomainThemeIconsTest.main
when "domain_theme_roles" then DomainThemeRolesTest.main
when "domain_trusted_roots" then DomainTrustedRootsTest.main
when "domain_undo_tree" then DomainUndoTreeTest.main
when "domain_utf8" then DomainUtf8Test.main
when "domain_vim_pattern" then DomainVimPatternTest.main
when "doubles_fake_containers" then DoublesFakeContainersTest.main
when "drivers_ansi_terminal" then DriversAnsiTerminalTest.main
when "drivers_ansi_terminal_reply" then DriversAnsiTerminalReplyTest.main
when "drivers_ansi_terminal_reply_grows" then DriversAnsiTerminalReplyGrowsTest.main
when "drivers_command_containers" then DriversCommandContainersTest.main
when "drivers_disk_files" then DriversDiskFilesTest.main
when "drivers_disk_files_leak" then DriversDiskFilesLeakTest.main
when "drivers_disk_files_names" then DriversDiskFilesNamesTest.main
when "drivers_fiber_runner" then DriversFiberRunnerTest.main
when "drivers_fiber_runner_apply_raise" then DriversFiberRunnerApplyRaiseTest.main
when "drivers_fiber_runner_cancel_applied" then DriversFiberRunnerCancelAppliedTest.main
when "drivers_fiber_runner_cancel_raise" then DriversFiberRunnerCancelRaiseTest.main
when "drivers_fiber_runner_crash" then DriversFiberRunnerCrashTest.main
when "drivers_fiber_runner_crash_order" then DriversFiberRunnerCrashOrderTest.main
when "drivers_fiber_runner_git" then DriversFiberRunnerGitTest.main
when "drivers_fiber_runner_io" then DriversFiberRunnerIoTest.main
when "drivers_fiber_runner_overrun" then DriversFiberRunnerOverrunTest.main
when "drivers_fiber_runner_redraw_raise" then DriversFiberRunnerRedrawRaiseTest.main
when "drivers_fiber_runner_results" then DriversFiberRunnerResultsTest.main
when "drivers_fiber_runner_script_error" then DriversFiberRunnerScriptErrorTest.main
when "drivers_fiber_runner_self_cancel" then DriversFiberRunnerSelfCancelTest.main
when "drivers_fiber_runner_names" then DriversFiberRunnerNamesTest.main
when "drivers_fiber_runner_timers" then DriversFiberRunnerTimersTest.main
when "drivers_main_loop" then DriversMainLoopTest.main
when "drivers_process_runner" then DriversProcessRunnerTest.main
when "drivers_program_job" then DriversProgramJobTest.main
when "drivers_program_job_cancel" then DriversProgramJobCancelTest.main
when "drivers_program_job_continuation" then DriversProgramJobContinuationTest.main
when "drivers_program_job_long" then DriversProgramJobLongTest.main
when "drivers_program_task" then DriversProgramTaskTest.main
when "drivers_program_task_cancel" then DriversProgramTaskCancelTest.main
when "drivers_reading_rebuild" then DriversReadingRebuildTest.main
when "drivers_socket_probe" then DriversSocketProbeTest.main
when "editor_buffers" then EditorBuffersTest.main
when "editor_case_operators" then EditorCaseOperatorsTest.main
when "editor_cmdline" then EditorCmdlineTest.main
when "editor_cmdline_complete" then EditorCmdlineCompleteTest.main
when "editor_cmdline_edit" then EditorCmdlineEditTest.main
when "editor_cmdline_scratch" then EditorCmdlineScratchTest.main
when "editor_colorscheme" then EditorColorschemeTest.main
when "editor_comments" then EditorCommentsTest.main
when "editor_completion" then EditorCompletionTest.main
when "editor_completion_docs" then EditorCompletionDocsTest.main
when "editor_completion_detail" then EditorCompletionDetailTest.main
when "editor_completion_frame" then EditorCompletionFrameTest.main
when "editor_containers_actions" then EditorContainersActionsTest.main
when "editor_containers_cells" then EditorContainersCellsTest.main
when "editor_containers_columns" then EditorContainersColumnsTest.main
when "editor_containers_doing" then EditorContainersDoingTest.main
when "editor_containers_paging" then EditorContainersPagingTest.main
when "editor_containers_empty" then EditorContainersEmptyTest.main
when "editor_containers_head" then EditorContainersHeadTest.main
when "editor_containers_log_again" then EditorContainersLogAgainTest.main
when "editor_containers_log_alloc" then EditorContainersLogAllocTest.main
when "editor_containers_log_cells" then EditorContainersLogCellsTest.main
when "editor_containers_log_count" then EditorContainersLogCountTest.main
when "editor_containers_log_follow" then EditorContainersLogFollowTest.main
when "editor_containers_log_head" then EditorContainersLogHeadTest.main
when "editor_containers_log_keys" then EditorContainersLogKeysTest.main
when "editor_containers_log_levels" then EditorContainersLogLevelsTest.main
when "editor_containers_log_marks" then EditorContainersLogMarksTest.main
when "editor_containers_log_paging" then EditorContainersLogPagingTest.main
when "editor_containers_log_pause" then EditorContainersLogPauseTest.main
when "editor_containers_log_rebuild" then EditorContainersLogRebuildTest.main
when "editor_containers_log_split" then EditorContainersLogSplitTest.main
when "editor_containers_log_tab" then EditorContainersLogTabTest.main
when "editor_containers_log_wrap" then EditorContainersLogWrapTest.main
when "editor_containers_logs" then EditorContainersLogsTest.main
when "editor_containers_panel" then EditorContainersPanelTest.main
when "editor_containers_port" then EditorContainersPortTest.main
when "editor_containers_slow" then EditorContainersSlowTest.main
when "editor_dockerfile" then EditorDockerfileTest.main
when "editor_empty_states" then EditorEmptyStatesTest.main
when "editor_ex_marks" then EditorExMarksTest.main
when "editor_ex_offsets" then EditorExOffsetsTest.main
when "editor_ex_patterns" then EditorExPatternsTest.main
when "editor_explorer" then EditorExplorerTest.main
when "editor_explorer_cursor_row" then EditorExplorerCursorRowTest.main
when "editor_explorer_current_name" then EditorExplorerCurrentNameTest.main
when "editor_explorer_git" then EditorExplorerGitTest.main
when "editor_explorer_git_reroot" then EditorExplorerGitRerootTest.main
when "editor_finder" then EditorFinderTest.main
when "editor_finder_grep" then EditorFinderGrepTest.main
when "editor_finder_grep_cancel" then EditorFinderGrepCancelTest.main
when "editor_finder_grep_dedent" then EditorFinderGrepDedentTest.main
when "editor_finder_grep_preview" then EditorFinderGrepPreviewTest.main
when "editor_finder_grep_room" then EditorFinderGrepRoomTest.main
when "editor_finder_grep_stream" then EditorFinderGrepStreamTest.main
when "editor_finder_groups" then EditorFinderGroupsTest.main
when "editor_finder_left_cut" then EditorFinderLeftCutTest.main
when "editor_finder_left_cut_wide" then EditorFinderLeftCutWideTest.main
when "editor_finder_preview_cut" then EditorFinderPreviewCutTest.main
when "editor_finder_rows" then EditorFinderRowsTest.main
when "editor_finder_step_cells" then EditorFinderStepCellsTest.main
when "editor_finder_thirds" then EditorFinderThirdsTest.main
when "editor_git_panel_notes" then EditorGitPanelNotesTest.main
when "editor_grep_cut" then EditorGrepCutTest.main
when "editor_grep_number_code" then EditorGrepNumberCodeTest.main
when "editor_grep_path_column" then EditorGrepPathColumnTest.main
when "editor_grep_row_cache" then EditorGrepRowCacheTest.main
when "editor_cut_palette" then EditorCutPaletteTest.main
when "editor_cut_finder" then EditorCutFinderTest.main
when "editor_cut_explorer" then EditorCutExplorerTest.main
when "editor_cut_git" then EditorCutGitTest.main
when "editor_float_footer" then EditorFloatFooterTest.main
when "editor_float_inset_empty" then EditorFloatInsetEmptyTest.main
when "editor_float_inset_hover" then EditorFloatInsetHoverTest.main
when "editor_key_hints_window" then EditorKeyHintsWindowTest.main
when "editor_palette_columns" then EditorPaletteColumnsTest.main
when "editor_palette_id" then EditorPaletteIdTest.main
when "editor_palette_keys" then EditorPaletteKeysTest.main
when "editor_palette_keys_once" then EditorPaletteKeysOnceTest.main
when "editor_popup_blame" then EditorPopupBlameTest.main
when "editor_popup_blame_border" then EditorPopupBlameBorderTest.main
when "editor_float_inset_palette" then EditorFloatInsetPaletteTest.main
when "editor_float_inset_preview" then EditorFloatInsetPreviewTest.main
when "editor_float_joint" then EditorFloatJointTest.main
when "editor_floats" then EditorFloatsTest.main
when "editor_folds" then EditorFoldsTest.main
when "editor_git_panel" then EditorGitPanelTest.main
when "editor_git_panel_open" then EditorGitPanelOpenTest.main
when "editor_git_panel_slow" then EditorGitPanelSlowTest.main
when "editor_git_panel_groups" then EditorGitPanelGroupsTest.main
when "editor_git_panel_cursor" then EditorGitPanelCursorTest.main
when "editor_git_panel_letters" then EditorGitPanelLettersTest.main
when "editor_git_panel_title" then EditorGitPanelTitleTest.main
when "editor_git_signs" then EditorGitSignsTest.main
when "editor_git_signs_stale" then EditorGitSignsStaleTest.main
when "editor_git_signs_many" then EditorGitSignsManyTest.main
when "editor_git_signs_tasks" then EditorGitSignsTasksTest.main
when "editor_git_bytes" then EditorGitBytesTest.main
when "editor_git_commit" then EditorGitCommitTest.main
when "editor_recent_base" then EditorRecentBaseTest.main
when "editor_slots_close" then EditorSlotsCloseTest.main
when "plugins_container_log_place" then PluginsContainerLogPlaceTest.main
when "plugins_container_requests" then PluginsContainerRequestsTest.main
when "plugins_container_requests_disable" then PluginsContainerRequestsDisableTest.main
when "plugins_containers_table" then PluginsContainersTableTest.main
when "plugins_dockerfile_state" then PluginsDockerfileStateTest.main
when "plugins_dockerfile_tokens" then PluginsDockerfileTokensTest.main
when "plugins_syntax_activate" then PluginsSyntaxActivateTest.main
when "plugins_void_answers" then PluginsVoidAnswersTest.main
when "use_cases_docs_surface" then UseCasesDocsSurfaceTest.main
when "use_cases_git_transport" then UseCasesGitTransportTest.main
when "use_cases_git_transport_env" then UseCasesGitTransportEnvTest.main
when "editor_git_push_pull" then EditorGitPushPullTest.main
when "editor_git_pull_buffers" then EditorGitPullBuffersTest.main
when "editor_git_pull_filters" then EditorGitPullFiltersTest.main
when "editor_git_pull_root" then EditorGitPullRootTest.main
when "editor_git_push_root" then EditorGitPushRootTest.main
when "editor_git_transport_busy" then EditorGitTransportBusyTest.main
when "editor_git_diff" then EditorGitDiffTest.main
when "editor_git_diff_marker" then EditorGitDiffMarkerTest.main
when "editor_git_blame" then EditorGitBlameTest.main
when "editor_git_diff_refusals" then EditorGitDiffRefusalsTest.main
when "editor_git_view_root" then EditorGitViewRootTest.main
when "editor_git_filters" then EditorGitFiltersTest.main
when "editor_git_words" then EditorGitWordsTest.main
when "editor_git_root" then EditorGitRootTest.main
when "editor_git_root_lines" then EditorGitRootLinesTest.main
when "editor_git_root_cr" then EditorGitRootCrTest.main
when "editor_git_unstage" then EditorGitUnstageTest.main
when "editor_git_stage" then EditorGitStageTest.main
when "editor_global" then EditorGlobalTest.main
when "editor_grammar" then EditorGrammarTest.main
when "editor_insert" then EditorInsertTest.main
when "editor_jumps" then EditorJumpsTest.main
when "editor_key_hints" then EditorKeyHintsTest.main
when "editor_hint_borders" then EditorHintBordersTest.main
when "editor_hint_columns" then EditorHintColumnsTest.main
when "editor_key_queue" then EditorKeyQueueTest.main
when "editor_lazy_plugins" then EditorLazyPluginsTest.main
when "editor_leader" then EditorLeaderTest.main
when "editor_line_commands" then EditorLineCommandsTest.main
when "editor_lsp" then EditorLspTest.main
when "editor_messages" then EditorMessagesTest.main
when "editor_modal_finder_empty" then EditorModalFinderEmptyTest.main
when "editor_modal_finder_place" then EditorModalFinderPlaceTest.main
when "editor_modal_palette_place" then EditorModalPalettePlaceTest.main
when "editor_motions" then EditorMotionsTest.main
when "editor_normal" then EditorNormalTest.main
when "editor_operators" then EditorOperatorsTest.main
when "editor_palette" then EditorPaletteTest.main
when "editor_plugins" then EditorPluginsTest.main
when "editor_recent_files" then EditorRecentFilesTest.main
when "editor_registers" then EditorRegistersTest.main
when "editor_repeat" then EditorRepeatTest.main
when "editor_screen" then EditorScreenTest.main
when "editor_scroll" then EditorScrollTest.main
when "editor_search" then EditorSearchTest.main
when "editor_set_options" then EditorSetOptionsTest.main
when "editor_side_width" then EditorSideWidthTest.main
when "editor_panel_width_git" then EditorPanelWidthGitTest.main
when "editor_panel_width_explorer" then EditorPanelWidthExplorerTest.main
when "editor_slots" then EditorSlotsTest.main
when "editor_breadcrumbs" then EditorBreadcrumbsTest.main
when "editor_start_screen" then EditorStartScreenTest.main
when "editor_substitute" then EditorSubstituteTest.main
when "editor_syntax" then EditorSyntaxTest.main
when "editor_tab_flows" then EditorTabFlowsTest.main
when "editor_tabs" then EditorTabsTest.main
when "editor_text_objects" then EditorTextObjectsTest.main
when "editor_transactions" then EditorTransactionsTest.main
when "editor_undo" then EditorUndoTest.main
when "editor_visual" then EditorVisualTest.main
when "editor_windows" then EditorWindowsTest.main
when "editor_word_completion" then EditorWordCompletionTest.main
when "json" then JsonTest.main
when "lint" then LintTest.main
when "lint_architecture" then LintArchitectureTest.main
when "lint_boundary" then LintBoundaryTest.main
when "lint_class_methods" then LintClassMethodsTest.main
when "lint_groups" then LintGroupsTest.main
when "lint_headers" then LintHeadersTest.main
when "lint_headers_tree" then LintHeadersTreeTest.main
when "lint_map" then LintMapTest.main
when "lint_map_tree" then LintMapTreeTest.main
when "lint_records" then LintRecordsTest.main
when "lint_threads" then LintThreadsTest.main
when "lint_uses" then LintUsesTest.main
when "plugins_explorer" then PluginsExplorerTest.main
when "plugins_explorer_git" then PluginsExplorerGitTest.main
when "plugins_explorer_git_narrow" then PluginsExplorerGitNarrowTest.main
when "plugins_explorer_git_conflict" then PluginsExplorerGitConflictTest.main
when "plugins_finder_matcher" then PluginsFinderMatcherTest.main
when "plugins_git_signs_diff" then PluginsGitSignsDiffTest.main
when "plugins_git_docs" then PluginsGitDocsTest.main
when "plugins_git_diff_prefix" then PluginsGitDiffPrefixTest.main
when "plugins_git_status" then PluginsGitStatusTest.main
when "plugins_git_invisible" then PluginsGitInvisibleTest.main
when "plugins_git_format_ranges" then PluginsGitFormatRangesTest.main
when "plugins_program_task" then PluginsProgramTaskTest.main
when "plugins_program_task_limit" then PluginsProgramTaskLimitTest.main
when "plugins_ruby" then PluginsRubyTest.main
when "plugins_tasks" then PluginsTasksTest.main
when "plugins_tasks_cancel" then PluginsTasksCancelTest.main
when "plugins_tasks_crash" then PluginsTasksCrashTest.main
when "plugins_tasks_full" then PluginsTasksFullTest.main
when "plugins_tasks_names" then PluginsTasksNamesTest.main
when "ports_async" then PortsAsyncTest.main
when "ports_async_abandon" then PortsAsyncAbandonTest.main
when "ports_async_cancel_raise" then PortsAsyncCancelRaiseTest.main
when "smoke_editor" then SmokeEditorTest.main
when "use_cases_actions" then UseCasesActionsTest.main
when "use_cases_arrange_view" then UseCasesArrangeViewTest.main
when "use_cases_ex" then UseCasesExTest.main
when "use_cases_git_refusal" then UseCasesGitRefusalTest.main
when "use_cases_git_dirs" then UseCasesGitDirsTest.main
when "use_cases_git_subcommand_dirs" then UseCasesGitSubcommandDirsTest.main
when "use_cases_plugin_files" then UseCasesPluginFilesTest.main
when "use_cases_plugin_floats" then UseCasesPluginFloatsTest.main
when "use_cases_plugin_hardening" then UseCasesPluginHardeningTest.main
when "use_cases_plugin_host_base" then UseCasesPluginHostBaseTest.main
when "use_cases_plugin_syntax" then UseCasesPluginSyntaxTest.main
when "use_cases_plugins" then UseCasesPluginsTest.main
when "use_cases_reading_colour" then UseCasesReadingColourTest.main
when "use_cases_reading_guard" then UseCasesReadingGuardTest.main
when "use_cases_reading_kept" then UseCasesReadingKeptTest.main
when "use_cases_reading_kept_cap" then UseCasesReadingKeptCapTest.main
when "use_cases_reading_keys" then UseCasesReadingKeysTest.main
when "use_cases_reading_links" then UseCasesReadingLinksTest.main
when "use_cases_reading_outline" then UseCasesReadingOutlineTest.main
when "use_cases_reading_position" then UseCasesReadingPositionTest.main
when "use_cases_reading_rebuild" then UseCasesReadingRebuildTest.main
when "use_cases_reading_search" then UseCasesReadingSearchTest.main
when "use_cases_toggle_reading" then UseCasesToggleReadingTest.main
else
  STDERR.puts "run_all: unknown test #{ARGV[0].inspect}; add it to test/runner/run_all.rb"
  exit 2
end
