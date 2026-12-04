# Backlog: carat/domain/markdown_text.rb

### MarkdownText.parse finds a line end inline beside line_end
- Location: carat/domain/markdown_text.rb:75 and :192
- Why: two copies of one byteindex lookup.
- Fix: call line_end in parse.
- Category: editor
- Added: 2026-11-17

### MarkdownText.parse runs the marker scan twice per line
- Location: carat/domain/markdown_text.rb:114 (parse calling flow_key, then marker_end at line 123 or block at line 133)
- Why: each line's quote markers are scanned once in flow_key and again in marker_end or block, a repeated byte walk per row on reading views of up to 262,144 bytes, though the shared scanner was meant to read a line once.
- Fix: compute markers(line) once in parse and pass the packed scan to flow_key and block, marker_end becoming marker_stop(scan).
- Category: editor
- Added: 2026-11-17

### Cut_point and carat/domain/markdown_text.rb (sprint-20 sweep quality, process_runner.rb:155)

- Location: `carat/drivers/process_runner.rb:155`
- Why: cut_point and carat/domain/markdown_text.rb:366 (gather) each walk back over UTF-8 continuation bytes to cut text before a character, while Domain::Utf8 holds only the forward boundary
- Fix: add one Utf8 helper (the largest offset at or below a limit that splits no character, at most three bytes back) and use it in both
- Also: carat/drivers/process_runner.rb
- Category: editor
- Added: 2026-11-19
