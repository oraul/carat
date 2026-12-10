## ADDED Requirements

### Requirement: A log tab is a tab named after its buffer
A scratch buffer a plugin marks as tabbed, a container's logs, SHALL have a tab in the row like a listed file, its label the buffer's title with no type icon, the selected tab while its window is current, and `gt` and `gT` SHALL reach it.

#### Scenario: A log tab sits beside the file tabs
- **WHEN** "plugin.rb" is listed and a container's logs are open
- **THEN** the row reads `plugin.rb` at cols 1 to 9 and the container's name two cells after, selected while the logs are current
