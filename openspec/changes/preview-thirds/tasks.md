# Tasks

## 1. The cut mark (sprint task 1)

- [x] 1.1 End a cut preview line in a dim … on r-2 at the latest [sprint 1] (test: make test-one T=test/editor_finder_preview_cut.rb)

## 2. The grep dedent (sprint task 2)

- [x] 2.1 Hide the indent a grep preview's shown rows share [sprint 2] (test: make test-one T=test/editor_finder_grep_dedent.rb)

## 3. The split and the left cut (sprint tasks 3 and 4)

- [x] 3.1 Give the finder and grep list a third of the frame [sprint 3] (test: make test-one T=test/editor_finder_thirds.rb)
- [x] 3.2 Let grep's path column give way before its code gets fewer than 16 cells [sprint 3] (test: make test-one T=test/editor_finder_grep_room.rb)
- [x] 3.3 Cut finder paths from the left, at a / when the tail fits [sprint 4] (test: make test-one T=test/editor_finder_left_cut.rb)

## 4. The step's cells (sprint task 5)

- [x] 4.1 Answer the depth step's cells in FloatFrame#step [sprint 5] (test: make test-one T=test/use_cases_plugin_floats.rb)
- [x] 4.2 Take the step's cells back in the finder and grep pickers [sprint 5] (test: make test-one T=test/editor_finder_step_cells.rb)
- [x] 4.3 Take the step's cells back in the palette [sprint 5] (test: make test-one T=test/adapters_depth_step.rb)

## 5. The findings of review round 1

- [x] 5.1 The manifest test still pins the host's API at 2.23 (finding: The API bump to 2.24 leaves three checks that pin 2.23 failing) [review] (test: make test-one T=test/domain_plugin_manifest.rb)
- [x] 5.2 The side width test still pins the API at 2.23 (finding: The API bump to 2.24 leaves three checks that pin 2.23 failing) [review] (test: make test-one T=test/editor_side_width.rb)
- [ ] 5.3 The plugin-version group of the async port test still greps for 2.23 (finding: The API bump to 2.24 leaves three checks that pin 2.23 failing) [review] (test: sh tools/async_port_test.sh plugin-version)
- [ ] 5.4 The plugin-host spec keeps the scenario that reads 2.23 beside the one that reads 2.24 (finding: The API bump to 2.24 leaves three checks that pin 2.23 failing) [review] (test: sh tools/preview_thirds_review_test.sh spec)
- [ ] 5.5 The left cut counts characters, not cells, so a path with wide characters is cut wrongly (finding: The left cut counts characters, not cells, so a path with wide characters is cut wrongly) [review] (test: make test-one T=test/editor_finder_left_cut_wide.rb)
