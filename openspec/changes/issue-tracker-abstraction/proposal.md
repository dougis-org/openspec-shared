## GitHub Issues

TOOLS-13 (Jira). This change introduces the convention that ties every branch to a tracker issue; its own branch is the first to follow it.

## Why

- Problem statement: issue tracking is hard-wired to GitHub across four skills, the proposal template, the config rules and the docs. The team is moving issue tracking to Jira and wants Linear or other trackers possible later.
- Why now / impact: the move invalidates the `gh issue` / `gh project` recipes (apply steps 5 and 9, propose, explore, `get-next-project-issue`), the `Closes #N` convention and the `## GitHub Issues` section. Without a convention that puts the issue key into branch names and PR titles, Jira cannot link work to issues.
- Current vs desired behavior:
  - Current: the agent moves status itself (labels plus a GitHub Projects column), links PRs with `Closes #N`, and `get-next-project-issue` derives status from README tables and GitHub state, then opens a doc PR to sync them. The recipes are duplicated across skills.
  - Desired: Jira automation drives every status transition; the agent only makes work findable (key in branch name, PR title and commits). Tracker mechanics live in one tracker-neutral skill with one reference file per provider, loaded only for the active provider. The tracker is the source of truth for planning and status; `docs/` phase documents are optional input to it.
- Constraints, assumptions, edge cases:
  - Jira matches issue keys case-sensitively in branch names, so the key must be uppercase (`TOOLS-7`) while OpenSpec change names must stay lowercase kebab-case. The key therefore lives in `.openspec.yaml`, and the branch is derived as `<KEY>/<change-name>`.
  - Verified: the OpenSpec CLI (2.3.0) accepts custom `x-` keys in `.openspec.yaml` (`status`, `list` and `validate` all ran normally).
  - `sync-surfaces.sh` copies skill folders recursively, so a `references/` subfolder reaches all seven surfaces.
  - Assumption: the Jira automation and the GitHub-for-Jira link are configured outside this repo (TOOLS-1 tracks auto-close); the repo can state the prerequisite but cannot configure it.
  - Edge: changes created before this convention have no `x-tracker-*` keys; skills treat that as "no issue linked" and ask, never fail.
  - Edge: Jira `getJiraIssue` returns descriptions as ADF JSON (about 12 KB for a long issue); the Jira reference must fetch only needed fields and read the description only when it is the basis for a proposal.
  - `pr-reviewer` and `openspec-archive-change` keep their GitHub PR mechanics; only the archive doc-PR branch name gains the key.

## Scope

### In Scope

- A tracker-neutral `skills/issue-tracker/SKILL.md` (contract: parse a ref, fetch minimal fields, create an issue, assign to me, find the next unblocked issue, branch and PR-title convention, "agents never move status") plus `references/jira.md`, `references/github.md` and `references/linear.md`, loaded by `x-tracker-used`.
- Tracker configuration in `AGENTS.md` (default provider, site, project), with a template or documented stanza that downstream repos copy.
- Per-change metadata in `.openspec.yaml`: `x-tracker-used` (`JIRA` | `LINEAR` | `GITHUB`), `x-tracker-key` (uppercase issue key) and `x-tracker-site` (tracker location, so a later config edit cannot repoint the change), written idempotently at propose time and, for legacy changes, at archive time.
- Branch convention `<KEY>/<change-name>`; PR titles prefixed `<KEY>: `; the archive doc-PR branch carries the key. Worktree directory stays `.worktrees/<change-name>`.
- Update `openspec-propose`, `openspec-explore` and `openspec-apply-change`: delegate issue intake to the tracker skill, create an issue when none is given, remove the agent-driven label/board transitions and `Closes #N` lines.
- Rewrite `get-next-project-issue` as a read-only "next unblocked issue" query against the tracker; remove the doc-sync branch, doc PR and README status markers.
- `init-change.sh`: write the two `x-` keys and use the `<KEY>/<change-name>` branch (this also resolves the branch-naming disagreement and the stale-base problem recorded as A1 to A3 in the earlier exploration).
- Proposal template `## GitHub Issues` becomes a tracker-neutral `## Issue` section; update `openspec/config.yaml`, the schema instruction, `USAGE.md`, `README.md`, `README-opsx.md` and `CLAUDE.md` accordingly.
- Spec changes: add `issue-tracker-integration`; remove the agent-driven transition requirements from `github-issue-lifecycle`.
- Regenerate all surfaces with `sh sync-surfaces.sh`.

### Out of Scope (non-goals)

- Configuring Jira workflows, automation rules, or the GitHub-for-Jira app (documented as a prerequisite only).
- Implementing Linear or GitHub reference files beyond a working minimal contract mapping; Jira is the supported provider in this change.
- Migrating existing issues (already migrated into TOOLS) or the other worktree `multi-agent-delivery-orchestration`.
- Changing `pr-reviewer`, the review gate, or `enforced-pr-review-gate`.
- Token work unrelated to the tracker (B5, B6).

### New Capabilities

- issue-tracker-integration — a tracker-neutral contract for issue intake, per-change tracker metadata, key-bearing branch and PR-title conventions, provider references loaded by `x-tracker-used`, and the rule that automation, not the agent, moves status.

### Modified Capabilities

- github-issue-lifecycle — the agent-driven label, project-board and `Closes #N` requirements are removed (REMOVED, with migration to `issue-tracker-integration`).

## Risks

- Risk / impact / mitigation: Jira automation not configured, so issues never move. Mitigation: state it as a prerequisite in the Jira reference and `USAGE.md`, and verify once manually with the first branch (TOOLS-1 tracks auto-close).
- Risk / impact / mitigation: branch names containing `/` collide with an existing branch named after the bare key. Mitigation: the convention always has the `<KEY>/` prefix and a change-name suffix; document it.
- Risk / impact / mitigation: removing doc-sync from `get-next-project-issue` leaves repos whose `docs/` roadmaps still rely on it. Mitigation: docs become informational; call it out as BREAKING in the change notes and README.
- Risk / impact / mitigation: Jira ADF descriptions blow the token budget the previous work cut. Mitigation: Jira reference mandates field-limited fetches and description reads only on demand.
- Risk / impact / mitigation: a missing or wrong `x-tracker-key` produces unlinked work. Mitigation: skills validate the key against the provider's key pattern and ask when it is absent.

## Open Questions

- Does the Jira MCP `getJiraIssue` support selecting fields or returning markdown for the description, which would shrink fetches further? (Needed from: a spike during apply; blocker for apply: no.)
- Exact Jira key pattern to validate against per project (for example `^[A-Z][A-Z0-9]+-\d+$`)? Default to that regex; blocker for apply: no.
- Archive doc-PR branch name: `<KEY>/archive-<change-name>`. No unresolved ambiguity beyond confirming this when the archive skill is edited; blocker for apply: no.

## Change Control

If scope changes after approval, update `proposal.md`, `design.md`, `specs/**/*.md`, and `tasks.md` before implementation starts.
