## Issue

Jira project: `TOOLS` (see `AGENTS.md`). No Jira MCP is connected in this session; `devin/no-ticket-fix-init-change-edge-cases` is an approval branch pending a Jira key.

## Why

- Problem statement: The initializer can mistake a sibling worktree for the requested path. It can also report success after writing partial tracker metadata to a change directory that lacks valid `.openspec.yaml`. The GitHub site validator does not ensure the value it writes is a single YAML scalar.
- Why now / impact: The shell tests pass, but both worktree and partial-scaffold failures were reproduced in disposable repos. The site issue puts the integrity of persisted tracker metadata at risk.
- Current vs desired behavior: Reuse only the requested worktree, fail clearly before writing to missing or invalid metadata in an existing change, and save a validated GitHub site as a quoted YAML string.
- Constraints, assumptions, edge cases: Keep the existing POSIX shell interface, required tools, naming rules, normal fresh initialization, and behavior that preserves existing tracker values. Cover sibling prefixes, paths with spaces, missing or invalid metadata, and multiline site values. Do not guess a schema for an incomplete existing scaffold.

## Scope

### In Scope

- In `init-change.sh`, use exact worktree path matching based on `git worktree list --porcelain`.
- Validate the existing `.openspec.yaml` before appending tracker metadata. Report missing or invalid metadata as a nonzero exit without writing tracker-only or partial metadata.
- Reject multiline GitHub site input and serialize an accepted site as one quoted YAML string. Ensure existing valid quoted and unquoted site metadata remains readable and unchanged.
- Extend `tests/init-change.test.sh` to cover the two reproduced failures and the GitHub site input and output boundaries.

### Out of Scope (non-goals)

- Changes to tracker automation, the provider contract, worktree naming, or branch selection priority; automatic reconstruction of broken metadata.

### New Capabilities

- None.

### Modified Capabilities

- `issue-tracker-integration` — require exact worktree reuse and safe, single-value tracker metadata writes by the change initializer.

## Risks

- Risk / impact / mitigation: Quoting the site value can affect consumers that compare raw lines instead of reading YAML values. Check the repository's readers and retain compatibility with previously stored valid values; regression-test normal initialization and re-runs.

## Open Questions

- None. Existing incomplete scaffolds should fail clearly rather than be reconstructed automatically.

## Change Control

If scope changes after approval, update `proposal.md`, `design.md`, `specs/**/*.md`, and `tasks.md` before implementation starts.
