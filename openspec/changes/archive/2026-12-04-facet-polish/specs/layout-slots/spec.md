## MODIFIED Requirements

### Requirement: A slot's header lists its views
Each slot window SHALL show a header row at its top listing, in the order they opened, the titles of the views opened in the slot since its window was placed, each between spaces, the shown view bright (`SidebarProject`) and the others dim (`SidebarBranch`), with no fill: no cell of the row is in `TabLineFill` or `TabLineName`, the row is on the sidebar's layer for a sidebar and on no layer for the panel, and it is the same at 24-bit color, at 16 colors, and under `NO_COLOR`; the view's text SHALL start on the row below the header. The left sidebar is the exception of the requirement "The left sidebar is headed by the project and branch".

#### Scenario: Header of one view
- **WHEN** a plugin's view opens in the right slot
- **THEN** the first row of the right window reads its title, bright, and the view's text starts on the second row

#### Scenario: Header of two views
- **WHEN** views "list" and then "other" open in the left slot
- **THEN** the header reads " list  other ", "other" bright and "list" dim, with no fill

#### Scenario: A sidebar's header of two views: the shown title bright, the other dim, no fill
- **WHEN** a header of "list" and "other" is painted over 14 cells with "list" shown, at 24-bit color, at 16 colors, and under `NO_COLOR`
- **THEN** the row reads " list  other", "list" is in `SidebarProject`, "other" in `SidebarBranch`, all on the sidebar's layer, the cell after them is blank, and nothing is cut inside the edge

#### Scenario: The panel's header is on no layer
- **WHEN** the same header is painted for the panel with "other" shown
- **THEN** its cells carry no layer, "other" is in `SidebarProject` and "list" in `SidebarBranch`
