# Backlog: carat/adapters/editor_assembly.rb

## The state file is written through a link and without a lock
- Location: carat/use_cases/files/save_recent_files.rb
- Why: `FilePort#write` follows a symbolic link at the state file and two editors ending together leave the later one's list. The file is in the user's own home and holds a convenience list, so neither loses anything that matters.
- Fix: write a temporary file and rename it over the state file, and merge the file's current paths with the list at save.
- Rechecked: at the backlog-sweep delivery: the link half is fixed, since save_recent_files writes a temporary file of mode 0600 and renames it over the state file, never through a link; the merge of the file's current paths with the list at save stands; moved here from the general backlog, since save_recent_files is this file's method.
- Category: design
- Added: 2026-11-23
