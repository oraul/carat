## ADDED Requirements

### Requirement: A window's own keys show in the dock on question mark
A core action `hints.window` SHALL open the key hints dock over the root of the focused buffer's own keymap in normal mode, titled with the surface (`containers` in the panel, the container's name in the log tab) with `Esc close` in its border, each key right-aligned in the widest key of its column with a short label; the next key SHALL close the dock and run. `?` SHALL bind it in the panel's keymap and the log tab's keys, and stay `search.backward` elsewhere.

#### Scenario: The panel's keys show in the dock
- **WHEN** `?` is pressed in the containers panel
- **THEN** the dock titled `containers` lists the panel's keys with short labels, and the next key closes it and runs

#### Scenario: The log tab's keys show in the dock
- **WHEN** `?` is pressed in a container's log tab
- **THEN** the dock titled with the container's name lists the log keys, and `/` then `N` still searches up
