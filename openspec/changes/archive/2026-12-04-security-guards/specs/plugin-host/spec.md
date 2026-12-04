## ADDED Requirements

### Requirement: A create never acts through a parent swapped for a link after its checks
A file or directory a plugin or the explorer creates SHALL be made in the directory the create itself reached, checked once more as that directory is held: when it is neither the root nor inside it, with every symbolic link resolved, the create SHALL fail with "Outside the tree root: path" and make nothing. A parent, or a directory above it, swapped for a link to the outside after the checks passed SHALL therefore never receive the entry.

#### Scenario: A parent swapped for a link after the checks
- **WHEN** a plugin creates "tree/sub/new.rb" under the root "tree" and "tree/sub", a real directory when the checks passed, becomes a link to a directory outside the tree before the entry is made
- **THEN** the response is failed with "Outside the tree root: tree/sub/new.rb" and nothing is created outside the tree

#### Scenario: A directory below a parent swapped for a link
- **WHEN** a plugin creates the directory "tree/sub/pkg" and "tree/sub" becomes a link to the outside after the checks passed
- **THEN** the response is failed and no directory is made outside the tree
