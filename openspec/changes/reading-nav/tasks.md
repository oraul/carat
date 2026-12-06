# Tasks

## 1. Tables (sprint task 7)

- [x] 1.1 Add the table head group, dim and bold only at 16 colours, for the reading view's table header [sprint 7] (test: make test-one T=test/domain_theme.rb)
- [x] 1.2 Fit a table to the measure with fixed columns kept whole, else records at the measure [sprint 7] (test: make test-one T=test/domain_reading_table_fit.rb)
- [x] 1.3 Breathe a table by rows and part it from the text around it, matching the three samples cell for cell [sprint 7] (test: make test-one T=test/domain_reading_table_rhythm.rb)

## 2. Blocks (sprint task 8)

- [x] 2.1 Draw later H1 to H3 bold, callouts in full strength, and one rhythm of blank rows [sprint 8] (test: make test-one T=test/domain_reading_blocks.rb)
- [x] 2.2 Draw the code band from the margin to the widest code row, and keep every row to one right edge [sprint 8] (test: make test-one T=test/domain_reading_edges.rb)
- [x] 2.3 Align an ordered list's text in one column and say heading bold is content emphasis in docs/design.md [sprint 8] (test: make test-one T=test/domain_reading_ordered.rb)

## 3. Position and the row ruler (sprint tasks 1 and 9)

- [x] 3.1 Carry the source line of each row through parse and wrap and keep the place both ways [sprint 1] (test: make test-one T=test/use_cases_reading_position.rb)
- [x] 3.2 Make ToggleReading's call take only the state (finding: ToggleReading's call takes a Command it never reads) [sprint 1] (test: make test-one T=test/use_cases_toggle_reading.rb)
- [x] 3.3 Paint the cursor line over the cursor's whole table row or record [sprint 9] (test: make test-one T=test/adapters_reading_ruler.rb)

## 4. Keys (sprint task 2)

- [x] 4.1 Add the keymap.reading scope with q, i, a, and o bound in normal mode of a reading view [sprint 2] (test: make test-one T=test/domain_options_config.rb)
- [x] 4.2 Guard the editing path of a reading view, with one dim message [sprint 2] (test: make test-one T=test/use_cases_reading_guard.rb)
- [x] 4.3 Leave the view on q and open the source at the mapped line on i, a, and o [sprint 2] (test: make test-one T=test/use_cases_reading_keys.rb)

## 5. Rebuild (sprint task 3)

- [x] 5.1 Rebuild the view on :w and after a debounced resize through the async port [sprint 3] (test: make test-one T=test/use_cases_reading_rebuild.rb)
- [x] 5.2 Format a large rebuild in slices on the real runner, cancelled on leave [sprint 3] (test: make test-one T=test/drivers_reading_rebuild.rb)

## 6. Outline (sprint task 4)

- [x] 6.1 Jump by heading with ]] and [[ and open the outline with gO, the heading on the third row [sprint 4] (test: make test-one T=test/use_cases_reading_outline.rb)
- [x] 6.2 Show the title before the first heading in the winbar and cut a long section from the left [sprint 4] (test: make test-one T=test/adapters_winbar_reading.rb)

## 7. Links (sprint task 5)

- [x] 7.1 Keep each link's target and its place in DocsText [sprint 5] (test: make test-one T=test/domain_reading_links.rb)
- [x] 7.2 Step between links, show the target, follow it, and come back, with footnote jumps [sprint 5] (test: make test-one T=test/use_cases_reading_links.rb)

## 8. Search (sprint task 6)

- [x] 8.1 Search the drawn text with /, ?, n, and N [sprint 6] (test: make test-one T=test/use_cases_reading_search.rb)

## 9. Review round 1

- [x] 9.1 Link target is cut at the first closing parenthesis (finding: Link target is cut at the first closing parenthesis) [review] (test: make test-one T=test/domain_reading_link_parens.rb)
- [x] 9.2 A followed-from reading view stays kept after <C-o> brings it back (finding: A followed-from reading view stays kept after <C-o> brings it back) [review] (test: make test-one T=test/use_cases_reading_kept.rb)

## 10. Review round 2

- [x] 10.1 LinkTarget.of and LinkTarget.close disagree on a backslash in an angle target (finding: LinkTarget.of and LinkTarget.close disagree on a backslash in an angle target) [review] (test: make test-one T=test/domain_reading_link_angle.rb)
- [ ] 10.2 A followed-from reading view stays kept in the list when the walk back is not <C-o> (finding: A followed-from reading view stays kept in the list when the walk back is not <C-o>) [review] (test: make test-one T=test/use_cases_reading_kept_cap.rb)
- [ ] 10.3 The Utf8.boundary on the fallback search is a no-op and has no test (finding: The Utf8.boundary on the fallback search is a no-op and has no test) [review] (test: make test-one T=test/domain_link_target_close.rb)
