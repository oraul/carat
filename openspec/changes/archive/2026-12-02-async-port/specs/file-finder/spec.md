## ADDED Requirements

### Requirement: The grep picker's files are read as a task
The grep picker SHALL draw its first frame before its files are read, read them as a task of the async port, and grow its rows as files arrive, with a mark on the count while the load runs. A key typed during the load SHALL filter what has arrived, and closing the picker SHALL cancel the load.

#### Scenario: The first frame comes before the files
- **WHEN** the picker opens over a project of many files
- **THEN** its first frame is drawn before any file is read

#### Scenario: A key during the load
- **WHEN** the user types while files are still being read
- **THEN** the rows filter what has arrived and grow as more arrives

#### Scenario: Closing cancels the load
- **WHEN** the picker is closed during the load
- **THEN** no further file is read
