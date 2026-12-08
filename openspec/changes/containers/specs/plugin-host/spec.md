## ADDED Requirements

### Requirement: Container requests take an id and answer through a task result
API 2.25 SHALL give a plugin two host requests: `list_containers` and `control_container(verb, id)`, the verb being `start`, `stop`, or `restart`. A plugin SHALL give the host nothing but a verb and an id, never an argument list, and the host SHALL call the container port, which refuses an id that is not 12 to 64 hexadecimal digits. A request SHALL answer a response whose number is the task's id, and the result SHALL arrive through `on_task` on the editor thread: for a list, the text of one line a container, its id, name, image, and state separated by tabs, a tab or a line break in a field made a space; for a control, no text; a failure carries its reason. A request the port refuses, a verb of another word, and a request past 16 in flight SHALL fail at once with a reason and run nothing. `cancel_task` SHALL cancel a container request of the plugin and deliver nothing for it.

#### Scenario: A list answers a row a container
- **WHEN** a plugin asks for the list over a double holding two containers and the task ends
- **THEN** `on_task` gets the id of the request and a text of two lines of four tab-separated fields

#### Scenario: A control takes a verb and an id
- **WHEN** a plugin asks to start, stop, and restart a container
- **THEN** the port is asked each verb with that id and `on_task` gets one result for each, with no text

#### Scenario: A refused request runs nothing
- **WHEN** a plugin asks with a verb of another word, with an id that is an option, or with the id of no container tool
- **THEN** the response fails with a reason and the port holds no task for it

#### Scenario: A failed request tells the plugin why
- **WHEN** the port answers a request with a failure
- **THEN** `on_task` gets a result that is not ok, its message the reason

#### Scenario: A container request is cancelled by its id
- **WHEN** a plugin cancels the id of a request in flight
- **THEN** the port's task is cancelled and no result is delivered, and another plugin's id is refused with "No task N"

#### Scenario: A plugin holds at most 16 container requests
- **WHEN** a plugin asks for a seventeenth request while sixteen are in flight
- **THEN** the response fails with "Too many tasks"

#### Scenario: The plugin API is 2.25
- **WHEN** the host's API version is read
- **THEN** it is 2.25, which adds `list_containers` and `control_container` to 2.24's `FloatFrame#step`, and a plugin written against an older 2.x still loads
