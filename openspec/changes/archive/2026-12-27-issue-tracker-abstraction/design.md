## Context

- Tracker mechanics are duplicated in `skills/openspec-propose`, `openspec-explore`, `openspec-apply-change` (steps 2, 5, 9) and `get-next-project-issue`; the proposal template, `openspec/config.yaml`, the schema instruction and the docs also name GitHub.
- `init-change.sh` creates branch `opsx/<name>` while the skills use `<name>`; the CLI is not idempotent on `openspec new change`.
- `sync-surfaces.sh` copies each skill folder recursively (`rm -rf` then `cp -r`), so `skills/issue-tracker/references/` reaches all seven surfaces unchanged.
- The OpenSpec CLI 2.3.0 tolerates custom `x-` keys in a change's `.openspec.yaml` (verified with `status`, `list`, `validate`).
- Jira (site `dougis.atlassian.net`, project `TOOLS`) has the Story statuses Backlog, In Progress, In Review, Done. Automation moves them: branch push to In Progress, PR open to In Review, deployment (not PR merge) to Done. Propose pushes the branch and opens no PR; apply opens the single PR on the same branch.

## Goals / Non-Goals

- Goals: one home for tracker mechanics; per-provider detail loaded on demand; key-bearing branches and PR titles; tracker as the source of truth for planning and status.
- Non-goals: see proposal. No Jira administration, no changes to `pr-reviewer` or the review gate.

## Decisions

### Decision 1: One tracker-neutral skill plus per-provider reference files

- Chosen: `skills/issue-tracker/SKILL.md` holds the provider-independent contract (parse ref, fetch minimal fields, create issue, assign to me, next unblocked, branch and PR-title convention, "agents never move status"). `references/jira.md`, `github.md` and `linear.md` hold provider commands and are read only for the active provider. Alternatives: one file with all providers (every session pays for unused providers); recipes inline in each skill (the current duplication). Rationale: one rule, one home, with the smallest per-session read.
- Proposal element addressed: new capability `issue-tracker-integration`; in-scope tracker skill and references.
- Requirements and testability: functional - the skill names the reference file from the provider value; verify by reading the skill and `sync-surfaces.sh` output on all seven surfaces. Non-functional - active-provider read stays small; verify by byte size of `SKILL.md` plus one reference against the files they replace.

### Decision 2: Provider selection and tracker location

- Chosen: `AGENTS.md` in each repo carries a short `## Issue tracker` stanza (`provider`, `site`, `project`), used for any work outside a change (for example next-issue lookup). A change records `x-tracker-used`, `x-tracker-key` and `x-tracker-site` in `.openspec.yaml` at propose time; `x-tracker-used` selects the reference file for that change and `x-tracker-site` pins the tracker location so a later `AGENTS.md` edit cannot repoint an existing change. Alternatives: only AGENTS.md (cannot represent a change started under another tracker); only per-change metadata (nothing for non-change work). Rationale: AGENTS.md is the repo default, `.openspec.yaml` is a snapshot taken when the change starts.
- Proposal element addressed: tracker configuration in AGENTS.md; per-change metadata.
- Requirements and testability: functional - values are `JIRA`, `LINEAR` or `GITHUB`; a missing key means "no issue linked" and the skill asks; the archive skill asks for and persists the three keys before it names the doc-PR branch. Verify with `openspec validate` on a change carrying the keys and by reading the skills' missing-key handling.

### Decision 3: Branch and PR-title convention derived from metadata

- Chosen: branch `<x-tracker-key>/<change-name>`, PR title `<x-tracker-key>: <title>`, archive doc-PR branch `<x-tracker-key>/archive-<change-name>`; worktree directory stays `.worktrees/<change-name>`. Alternatives: key inside the change name (Jira does not match lowercase keys); key parsed from the proposal (parsing cost, drift). Rationale: Jira finds uppercase keys in branch names, PR titles and commits; deriving from metadata needs no lookup.
- Proposal element addressed: branch convention; init-change.sh; archive doc-PR branch.
- Requirements and testability: functional - `git worktree list` and `git branch` show the derived names after `init-change.sh`; the PR title starts with the key. Non-functional - none beyond the functional checks.

### Decision 4: Automation owns status transitions

- Chosen: skills never transition issues; apply steps 5 and 9 shrink to "branch and PR carry the key". Alternatives: agent calls `transitionJiraIssue` (extra lookup and call per transition, and a second writer racing the automation). Rationale: zero tokens for transitions, one writer.
- Proposal element addressed: removal of agent-driven transitions and `Closes #N`; `github-issue-lifecycle` removals.
- Requirements and testability: functional - grep finds no `gh issue edit`, `gh project` or `Closes #` in `skills/`; the GitHub reference is the only place a closing keyword may appear (GitHub's mechanism). Verify with Grep.

### Decision 5: `get-next-project-issue` becomes a read-only query

- Chosen: it asks the active provider's reference for the next unblocked, unassigned issue and prints it; the doc-sync branch, doc PR, README status markers and project-doc discovery are removed. Alternatives: keep doc sync as an option (two sources of truth). Rationale: the tracker is the source of truth; `docs/` phase documents only inform issue creation.
- Proposal element addressed: rewrite of `get-next-project-issue`.
- Requirements and testability: functional - the skill performs no git writes; verify by reading it and by a dry run against TOOLS. Non-functional - target well under the current 8.9 KB body; verify by size.

### Decision 6: `init-change.sh` writes the metadata and fixes the base

- Chosen: `init-change.sh <change-name> <TRACKER> <KEY>` (tracker and key required) branches from `origin/<default>`, creates `<KEY>/<change-name>`, runs `openspec new change` only when the change directory is absent, and inserts each missing `x-tracker-*` key and leaves an existing value untouched (a differing requested value is reported, never appended as a duplicate). Propose skips creation when the directory exists. Alternatives: leave the script and fix only the skills (A1 to A3 stay open). Rationale: one convention shared by script and skills.
- Proposal element addressed: `init-change.sh` in scope.
- Requirements and testability: functional - re-running the script is idempotent; verify with `sh -n` and a scratch-repo run twice, checking each key appears once.

## Risks / Trade-offs

- Technical risk / impact / mitigation: see proposal. Added: a skill folder with `references/` must survive `sync-surfaces.sh` on all seven surfaces; mitigated by the recursive copy and a drift check in tasks.
- Technical risk / impact / mitigation: the main spec `openspec/specs/github-issue-lifecycle/spec.md` is structurally invalid (delta headers at top level, no `## Requirements` section; `openspec validate` reports "Archive would refuse this delta"). The REMOVED delta cannot archive until it is repaired; mitigated by a first task that restructures that file without changing its requirements.
- Technical risk / impact / mitigation: Linear and GitHub references are minimal and unverified against live trackers; mitigated by marking them "contract mapping only" in the reference files.

## Rollback / Mitigation

- Trigger and steps: if the convention proves unworkable, revert the merge commit; surfaces regenerate from `skills/`. No data migration.
- Verification after rollback: `sh sync-surfaces.sh` is a no-op and the old skills are back.

## Operational Blocking Policy

- Escalation path and timeout for blocked CI, security, or required reviews: see proposal; ask the user after two failed fix iterations (pr-reviewer rule).

## Open Questions

- Does the Jira MCP allow field-limited or markdown description fetches? Resolve by spike during apply; the Jira reference states the fallback (summary, status and links only).
