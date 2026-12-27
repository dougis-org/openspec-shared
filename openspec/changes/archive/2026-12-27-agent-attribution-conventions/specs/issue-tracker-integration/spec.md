## MODIFIED Requirements

### Requirement: Each change records its tracker and issue key

Propose and `init-change.sh` SHALL write `x-tracker-used` (JIRA, LINEAR or GITHUB), `x-tracker-key` (the uppercase issue key) and `x-tracker-site` (the tracker location) into the change's `.openspec.yaml`, inserting a missing key and leaving an existing value unchanged.

#### Scenario: Metadata written at creation
- **Given** a change is started for issue `TOOLS-7` on Jira
- **When** the change is created
- **Then** `.openspec.yaml` contains `x-tracker-used: JIRA`, `x-tracker-key: TOOLS-7` and `x-tracker-site: dougis.atlassian.net`

#### Scenario: Re-running leaves existing values unchanged
- **Given** `.openspec.yaml` already has `x-tracker-key: TOOLS-7`
- **When** `init-change.sh` or propose runs again with the same change
- **Then** each `x-tracker-*` key appears exactly once and the existing values are kept; a differing requested value is reported, not written

#### Scenario: Site stays fixed after configuration changes
- **Given** a change recorded `x-tracker-site: dougis.atlassian.net`
- **When** `AGENTS.md` later names a different site
- **Then** the change still resolves its key against the recorded site

#### Scenario: Older change without metadata
- **Given** a change whose `.openspec.yaml` has no `x-tracker-*` keys
- **When** apply starts
- **Then** the skill treats it as having no linked issue and asks the user for one rather than failing

#### Scenario: Archive of a legacy change
- **Given** a change with no `x-tracker-key` is ready to archive
- **When** the archive skill needs the doc-PR branch name
- **Then** it asks the user for the issue key (or to create one), writes `x-tracker-used`, `x-tracker-key` and `x-tracker-site` into `.openspec.yaml`, and only then creates `<prefix>/<lowercase-key>-archive-<change-name>`

### Requirement: Every branch and PR carries the issue key

Change branches SHALL be named `<prefix>/<lowercase-key>-<change-name>`, the archive doc-PR branch `<prefix>/<lowercase-key>-archive-<change-name>`, and PR titles SHALL start `[<KEY>] `. An existing change branch SHALL be reused whatever its prefix, including a legacy `<KEY>/<change-name>`. `hotfix/<slug>` is accepted for fixes without a change.

#### Scenario: Branch derived from metadata
- **Given** change `add-login` with `x-tracker-key: TOOLS-7` in Devin
- **When** the working branch is created
- **Then** the branch is `devin/tools-7-add-login` and the worktree is `.worktrees/add-login`

#### Scenario: Apply in another harness reuses the branch
- **Given** branch `cc/tools-7-add-login` or `TOOLS-7/add-login` exists
- **When** another harness starts apply or runs `init-change.sh`
- **Then** that branch is used and no new branch is created

#### Scenario: Propose pushes the branch without a PR
- **Given** propose has written the planning artifacts
- **When** it publishes them
- **Then** it pushes the change branch and opens no PR; apply reuses that branch and opens the only PR

#### Scenario: PR title carries the key
- **Given** a change with key `TOOLS-7`
- **When** the PR is opened
- **Then** its title begins with `[TOOLS-7] `

### Requirement: Tracker reads fetch only the fields needed

Provider references SHALL fetch only the fields an operation needs and SHALL read an issue description only when it is the basis for an exploration or proposal.

#### Scenario: Next-issue lookup skips descriptions
- **Given** the Jira reference is active
- **When** `get-next-project-issue` lists candidates
- **Then** it requests key, summary, status and links only and does not request descriptions
