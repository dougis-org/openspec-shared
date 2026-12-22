# Jira (Atlassian MCP)

Resolve the cloud id once per session with `getAccessibleAtlassianResources` (match `x-tracker-site`) and pass `cloudId` on every call. Do not retry `getPullRequests`: it fails with "Operation not supported".

## Prerequisite: Jira automation

Agents never move status. Configure automation so that a branch push whose name contains the key moves the issue to In Progress, an opened PR whose title contains the key moves it to In Review, and a deployment moves it to Done. A PR merge does not close the issue. Repos that never deploy need a manual Done or a release-based rule.

## Operations

- **parse**: a key matches `[A-Z][A-Z0-9]+-\d+`; from a URL take the `/browse/<KEY>` segment. Upper-case any lowercase input.
- **fetch**: `getJiraIssue` with `fields: ["summary","status"]`. For a proposal basis use `fields: ["summary","description"]`, `fieldsByKeys: true`, `responseContentFormat: "markdown"` (tested on TOOLS-13: small markdown body). Without `fields` the description comes back as raw ADF JSON (about 12 KB), so always pass `fields`.
- **create**: `createJiraIssue` (project from `AGENTS.md`, issue type Story) with a summary and a short markdown description; record the returned key.
- **assign**: `editJiraIssue` with `assignee: {"name": "<current user email>"}` (or `{"id": "<accountId>"}` from `getJiraCurrentUser`).
- **next**: `searchJiraIssuesUsingJql` with `jql: "project = <PROJECT> AND statusCategory != Done AND (assignee is EMPTY OR assignee = currentUser()) ORDER BY rank ASC"`, `fields: ["summary","status","issuelinks"]`, `maxResults: 5`. Skip rows with an unresolved "is blocked by" link. Never request `description`.
