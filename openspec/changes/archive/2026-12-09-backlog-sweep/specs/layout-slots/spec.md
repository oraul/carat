## ADDED Requirements

### Requirement: A tab page that ends lets go of its hidden views
When a tab page ends, whether it is closed or its last window is, every view its hidden slots keep SHALL be let go: a plugin's scratch buffer no window shows SHALL leave the buffer list.

#### Scenario: Closing the last window of a tab page lets go of a hidden sidebar's view
- **WHEN** a second tab page shows the explorer in its left sidebar, the sidebar is hidden, and ":q" closes the page's only window
- **THEN** one tab page remains and the explorer's buffer is no longer in the buffer list
