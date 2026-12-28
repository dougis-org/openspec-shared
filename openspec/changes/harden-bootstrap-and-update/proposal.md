## Issue

Jira project: `TOOLS` (see `AGENTS.md`). No Jira MCP is connected in this session; `devin/no-ticket-harden-bootstrap-and-update` is an approval branch pending a Jira key.

## Why

- Problem statement: Bootstrap checks some destination symlinks, but not all ancestors; manifest writes are not atomic. Separately, update fetches a moving upstream ref and immediately executes code from it, even with `--no-commit`.
- Why now / impact: Both are routine operations across downstream projects. A redirected path can cause writes or retired-entry removal outside the checkout. An updater cannot review the exact new revision before the updater runs it.
- Current vs desired behavior: Check managed destination ancestors before mutating them, atomically replace the manifest, and separate discovery of a candidate updater revision from applying one explicitly reviewed by the operator.
- Constraints, assumptions, edge cases: Keep POSIX shell compatibility and normal submodule usage. Preserve the supported migration of symlinks at managed destinations that bootstrap can safely unlink without following them. Reject symlinked ancestors and an unsafe manifest path without modifying an external target; a manifest write failure must leave the prior manifest intact. A missing or mismatched revision must fail before newly fetched code runs.

## Scope

### In Scope

- Harden destination and retired-entry handling in `bootstrap.sh` and `managed.sh`. Write the manifest via an atomic replacement in its destination directory.
- **BREAKING**: Update `update.sh` and the downstream instructions so discovery displays an exact candidate commit without executing its scripts or staging a new gitlink. Applying requires an explicitly supplied reviewed revision and must execute only that revision, even if the upstream ref has moved. Keep `--no-commit` as a commit-control option for applying a reviewed revision.
- Add downstream fixture tests for safe upgrades, unsafe path rejection, manifest failure, and revision review and enforcement.

### Out of Scope (non-goals)

- Trust policy for upstream maintainers, mandatory signed commits, protection against concurrent filesystem manipulation, and changes to generated agent surfaces or CI workflow pins.

### New Capabilities

- `shared-asset-installation` — keep bootstrap changes confined to managed destinations and publish a complete manifest.
- `reviewed-submodule-updates` — let operators inspect and apply an exact revision without implicitly executing a newly fetched branch tip.

### Modified Capabilities

- None.

## Risks

- Risk / impact / mitigation: Projects using linked parent directories or one-command auto-apply will need to migrate. Give a clear path or revision diagnostic, document the new flow, and use regression fixtures to verify supported installs still migrate and refresh.

## Open Questions

- None. The operator must explicitly supply the reviewed revision; the flag spelling can be selected in design.

## Change Control

If scope changes after approval, update `proposal.md`, `design.md`, `specs/**/*.md`, and `tasks.md` before implementation starts.
