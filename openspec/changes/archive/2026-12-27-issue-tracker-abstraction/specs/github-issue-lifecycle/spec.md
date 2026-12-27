## REMOVED Requirements

### Requirement: Linked issue marked in-progress when working branch is created

**Reason**: Status transitions move to tracker automation; agents no longer edit labels or project items.

**Migration**: See `issue-tracker-integration`: the branch carries the issue key and automation moves the issue.

### Requirement: Linked issue updated when PR is opened

**Reason**: The agent no longer relabels issues or moves project items, and `Closes #N` linkage is replaced by the key in the PR title.

**Migration**: See `issue-tracker-integration`: the PR title starts with the issue key; for the GitHub provider the reference file keeps its closing-keyword mechanism.

### Requirement: Linked issue closed and project item completed on PR merge

**Reason**: Closing and completion are handled by tracker automation, not by agent-authored references.

**Migration**: See `issue-tracker-integration`: automation closes the issue on deployment.
