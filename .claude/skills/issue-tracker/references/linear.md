# Linear (contract mapping only; not verified against a live workspace)

Use the Linear MCP tools if connected; otherwise ask the user. Linear matches identifiers like `ENG-123` in branch names and PR titles, so the standard naming works. Configure Linear's GitHub integration for status automation; agents never change status.

## Operations

- **parse**: identifiers match `[A-Z]+-\d+`; from a URL take the identifier segment.
- **fetch**: get the issue by identifier, requesting title and state (description only when the issue is the basis for an exploration or proposal).
- **create**: create an issue in the team named in `AGENTS.md`; record the returned identifier.
- **assign**: assign to the current user.
- **next**: list the team's unstarted, unassigned issues ordered by priority; skip blocked ones; return identifier, title, state only.
