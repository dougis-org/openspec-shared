# agent-attribution Specification

## Purpose

Defines how commits and pull requests made through the OpenSpec skills identify the agent harness that produced them, so work can be compared across harnesses.

## Requirements

### Requirement: Each harness has one prefix and one agent value

The `issue-tracker` skill SHALL map each harness to one branch prefix and one `Agent:` value: Claude Code `cc` `claude-code`, OpenCode `oc` `opencode`, Antigravity `ag` `antigravity`, Devin `devin` `devin`, Codex `codex` `codex`, Copilot `copilot` `copilot`. An agent unsure of its harness SHALL ask.

#### Scenario: Harness resolves its markers
- **Given** the skills run in Claude Code
- **When** a branch and a commit are created
- **Then** the branch starts `cc/` and the commit has `Agent: claude-code`

### Requirement: Commits carry attribution trailers

Every commit the skills make SHALL end with `Agent:`, `Refs: <KEY>` and `Co-authored-by:` trailers, omitting `Refs:` only when there is no issue.

#### Scenario: Commit in a change
- **Given** a change with key `TOOLS-7`
- **When** Devin commits
- **Then** the trailer block has `Agent: devin`, `Refs: TOOLS-7` and a `Co-authored-by:` line

### Requirement: PR bodies end with an attribution footer

Every PR the skills open SHALL end with `Generated with: <Harness> (<Model, if known>)`, preceded by `Jira: <KEY>` when the tracker is JIRA.

#### Scenario: Jira change
- **Given** a change with `x-tracker-used: JIRA`
- **When** its PR is opened
- **Then** the last two lines are `Jira: <KEY>` and `Generated with: <Harness>`, with the model when known

#### Scenario: Another tracker
- **Given** a change with `x-tracker-used: GITHUB`
- **When** its PR is opened
- **Then** the footer has `Generated with:` and no `Jira:` line
