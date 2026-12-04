## MODIFIED Requirements

### Requirement: The sidebar's head reads the project and branch
The left sidebar's head SHALL read a space, the project (the last segment of the working directory) in `SidebarProject`, a dot in `SidebarDot` (a hyphen under `option.icons ascii`), and the git branch in `SidebarBranch` when there is one, on the sidebar's layer and cut at the sidebar's edge; none of the three SHALL be `Normal`, `NonText`, or `MsgDim`, so a theme restyles the head alone. It SHALL stand on the tab row over the sidebar and the column after it, and on the sidebar's first row when no tab row shows.

#### Scenario: The sidebar's head reads the project and branch
- **WHEN** the working directory is "/work/carat" and the branch "main", in the unicode and the ascii icon sets, with no branch, at the root, with no directory, and in a head cut at its edge
- **THEN** the head reads " carat · main" (" carat - main" in ascii), " carat" with no branch, " / · main" at the root, " main" with no directory, and " carat ·" when cut after the dot, the project in `SidebarProject`, the dot in `SidebarDot`, and the branch in `SidebarBranch`, all on the sidebar layer
