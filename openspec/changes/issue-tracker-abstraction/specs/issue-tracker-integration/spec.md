## Purpose

Defines a tracker-neutral contract for linking OpenSpec changes to issues in Jira, Linear or GitHub, so tracker mechanics live in one place and issue status is driven by tracker automation.

## ADDED Requirements

### Requirement: Tracker location is configured in AGENTS.md

A repository SHALL declare its default issue tracker in an `## Issue tracker` section of `AGENTS.md` giving the provider, site and project, and skills SHALL read it for work outside a change.

#### Scenario: Skill reads the default tracker
- **Given** `AGENTS.md` declares provider JIRA, site `dougis.atlassian.net` and project `TOOLS`
- **When** a skill needs the next unblocked issue without an active change
- **Then** it uses the Jira reference with project `TOOLS`

#### Scenario: Tracker section missing
- **Given** `AGENTS.md` has no `## Issue tracker` section
- **When** a skill needs tracker access
- **Then** it asks the user for the provider and project instead of guessing

### Requirement: Each change records its tracker and issue key

Propose and `init-change.sh` SHALL write `x-tracker-used` (JIRA, LINEAR or GITHUB) and `x-tracker-key` (the uppercase issue key) into the change's `.openspec.yaml`.

#### Scenario: Metadata written at creation
- **Given** a change is started for issue `TOOLS-7` on Jira
- **When** the change is created
- **Then** `.openspec.yaml` contains `x-tracker-used: JIRA` and `x-tracker-key: TOOLS-7`

#### Scenario: Older change without metadata
- **Given** a change whose `.openspec.yaml` has no `x-tracker-*` keys
- **When** apply starts
- **Then** the skill treats it as having no linked issue and asks the user for one rather than failing

### Requirement: Provider details load only for the active provider

The `issue-tracker` skill SHALL keep a provider-independent contract in `SKILL.md` and read only the `references/<provider>.md` file that matches `x-tracker-used`.

#### Scenario: Jira change reads only the Jira reference
- **Given** a change with `x-tracker-used: JIRA`
- **When** a skill performs a tracker operation
- **Then** it reads `references/jira.md` and not the GitHub or Linear references

### Requirement: Every branch and PR carries the issue key

Branches SHALL be named `<x-tracker-key>/<change-name>`, PR titles SHALL start with `<x-tracker-key>: `, and the archive doc-PR branch SHALL be `<x-tracker-key>/archive-<change-name>`.

#### Scenario: Branch derived from metadata
- **Given** change `issue-tracker-abstraction` with `x-tracker-key: TOOLS-7`
- **When** the working branch is created
- **Then** the branch is `TOOLS-7/issue-tracker-abstraction` and the worktree is `.worktrees/issue-tracker-abstraction`

#### Scenario: PR title carries the key
- **Given** the working branch `TOOLS-7/issue-tracker-abstraction`
- **When** the PR is opened
- **Then** its title begins with `TOOLS-7: `

### Requirement: Agents never transition issue status

Skills SHALL NOT move an issue between statuses; tracker automation SHALL drive transitions from branch, PR and merge events, and skills SHALL document that automation as a prerequisite.

#### Scenario: Apply makes no tracker writes
- **Given** an issue-driven change in apply
- **When** the branch is pushed and the PR is opened
- **Then** the agent makes no status transition call and relies on the key in the branch and PR title

### Requirement: A change is always tied to an issue

Propose SHALL require a linked issue and SHALL create one through the active provider when none is given.

#### Scenario: Propose without an issue
- **Given** the user describes a change without an issue reference
- **When** propose starts
- **Then** it creates an issue through the active provider and records its key in `.openspec.yaml`

### Requirement: Tracker reads fetch only the fields needed

Provider references SHALL fetch only the fields an operation needs and SHALL read an issue description only when it is the basis for a proposal.

#### Scenario: Next-issue lookup skips descriptions
- **Given** the Jira reference is active
- **When** `get-next-project-issue` lists candidates
- **Then** it requests key, summary, status and links only and does not request descriptions

### Requirement: Next-issue lookup is read-only

`get-next-project-issue` SHALL query the tracker for the next unblocked, unassigned issue and SHALL NOT create branches, edit docs or open PRs.

#### Scenario: Lookup leaves the repo untouched
- **Given** a clean working tree
- **When** the skill runs
- **Then** it reports the next issue and the tree remains clean with no new branch or PR
