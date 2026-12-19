## ADDED Requirements

### Requirement: A plugin filters a container's log by record
API 2.28 SHALL give a plugin `filter_container_logs(buffer, pattern)`: the host stores the pattern on the page of the plugin's log buffer with the id and answers at once (O(1) in the call), and the page is rebuilt by one paced task of the host. A buffer that is not one of the plugin's log buffers, and a plugin that is not enabled, SHALL fail with a message. An empty pattern SHALL clear the filter.

#### Scenario: The API is 2.28
- **WHEN** a plugin reads the host's version
- **THEN** it is 2.28, and a plugin of 2.27 or older is still accepted

#### Scenario: A filter request only stores the pattern
- **WHEN** a plugin asks to filter a log buffer
- **THEN** the response is ok at once, the rows are those of before until the task ends, and a buffer that is no log of the plugin fails with a message
