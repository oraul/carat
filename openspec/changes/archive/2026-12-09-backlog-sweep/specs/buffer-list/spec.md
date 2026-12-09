## ADDED Requirements

### Requirement: A buffer keeps the directory it was opened in
A file buffer SHALL carry the working directory it was opened in, and the recent files SHALL resolve its path against that directory whenever a window shows it, so a buffer shown again after the working directory changed is recorded under the path it had.

#### Scenario: A buffer shown again after a directory change keeps its path
- **WHEN** "lib/alpha.rb" is opened in "/p", the working directory becomes "/q", "x.rb" is opened, and "lib/alpha.rb" is edited again
- **THEN** the recent files hold "/p/lib/alpha.rb" first, then "/q/x.rb"
