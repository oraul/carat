## REMOVED Requirements

### Requirement: The mode line names the visual mode
**Reason**: the status bar's pill names the visual mode, so the command line no longer repeats it as `-- VISUAL --`, `-- VISUAL LINE --`, or `-- VISUAL BLOCK --`.
**Migration**: read the mode in the pill; a pending count or register still shows at the right edge of the message row.
