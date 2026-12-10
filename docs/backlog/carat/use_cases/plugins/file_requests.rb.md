# Backlog: carat/use_cases/plugins/file_requests.rb

## Small surface and wording tidy of the sweep (sprint-14 sweep quality)

- Where: the class comment of `carat/use_cases/plugins/file_requests.rb` (line 25 at the sprint-14 sweep), mis-wrapped, and the capture deadline in `run_program` (the message "ran past 2 seconds"), spelled beside `ProcessRunner::CAPTURE_SECONDS` in `carat/drivers/process_runner.rb` line 44; one part of the sprint-14 sweep's quality entry, whose other parts are in the backlogs of the frame presenter, the process runner, and the window requests.
- Why it matters: a comment line of 94 columns after one of 41, and a constant two places must keep equal: the message says 2 seconds while the driver's deadline is its own constant.
- Fix outline: rewrap the class comment, and declare the deadline once on the process port, so the message reads it. Queued in `plugin-host-tidy` and `process-capture-hardening`.
- Rechecked: at 480a6a3d, the base of the backlog-sweep delivery: still open, the class comment still has a line of 94 columns after one of 41 ("their policy words. The plugin link"), and the message still spells 2 seconds beside `CAPTURE_SECONDS = 2.0`; the entry moved here from the keymap backlog, since the file is the one the edit changes.
- Category: editor
- Added: 2026-11-17
