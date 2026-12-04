# Deferred

Sprint tasks a delivery did not finish, each with its whole entry.

## Rename and delete still follow a directory swapped for a link

- From: the review of security-guards 2026-12-04, round 1.6 (severity advisory)
- Source: the review of the security-guards change, no sprint task
- Heading: Rename and delete still follow a directory swapped for a link
- Where: `carat/use_cases/files/delete_path.rb` and `carat/use_cases/files/rename_path.rb`, which check the directory by path and then act by path, against `create_within` of `carat/drivers/disk_files.rb`, which holds the parent by its descriptor
- Accepted when: a rename and a delete act inside a parent held by its descriptor, so a directory swapped for a link between the check and the act is never followed, each with a test row that swaps the directory, or the entry records the Spinel limit that stops it
- Entry: only the create is safe against a swap between the caller's check and the act; rename and delete act by path, so an attacker with write access to the tree could swap a checked directory for a link and have the act land outside the root; the fix is rename and delete by descriptor on the port (a `renameat` and an `unlinkat` form beside `create_within`), and whether Spinel can reach those calls is not yet known.
