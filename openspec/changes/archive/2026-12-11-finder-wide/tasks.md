# Tasks

## 1. The box and the list

- [x] 1.1 The finder and grep float spans the screen, the list as wide as the widest path of its listing, read once when the picker opens [sprint 1] (test: make test-one T=test/editor_finder_wide.rb)

## 2. The wrap

- [x] 2.1 FloatOptions gains a wrap field and the host's float painter wraps a line longer than the text room on further rows, each with a faint ↪ in the mark column after the hang, the plugin API's minor one above main's [sprint 2] (test: make test-one T=test/adapters_float_painter.rb)
- [x] 2.2 The finder's and grep's preview floats open with wrap, so no preview row ends in … and the grep preview's centring counts rows [sprint 2] (test: make test-one T=test/editor_finder_preview_wrap.rb)

## 3. The paging keys

- [x] 3.1 Ctrl-D and Ctrl-U move the finder's highlight half a page in the files, grep, buffer, and recent lists, the list keeping its own top and the preview following with one read per key [sprint 3] (test: make test-one T=test/editor_finder_page.rb)
- [x] 3.2 The paging keys are bound in the finder's prompt only, so the command line and the palette keep Ctrl-U as delete line, and ^d ^u page joins the keys in the bottom border [sprint 3] (test: make test-one T=test/editor_finder_page_keys.rb)

## 4. Review findings

- [x] 4.1 style_float refuses a selected row on a wrapping float (finding: A wrapping float ignores the menu row, its bar, and the float's mark) [review] (test: make test-one T=test/editor_float_wrap_menu.rb)

## 5. Allocations per key against main (CI: metrics-compare)

- [x] 5.1 A float that does not wrap allocates no piece arrays when it is made, so the palette and the command-line popup allocate what main's do (allocs.palette 276.5 against 274.5) (test: make test-one T=test/domain_float_window_pieces.rb)
- [ ] 5.2 A grep row is built in place into one string, so the cut of its path and of its code and its number allocate no string of their own (allocs.grep 616.9 against 547.1) (test: make test-one T=test/editor_grep_cut_allocs.rb)
