# Tasks

Process (worktree, issue lifecycle, pre-commit review, validation, PR triage, archive) is owned by the `openspec-apply-change` and `openspec-archive-change` skills. Point to them; do not restate them here.

Ownership: Implementer: | Reviewer(s): | Required approvals:

## Execution

Write the failing test first. One checkbox per task, naming its verification and the `tests.md` cases it satisfies.

- [x] 1. Repair `openspec/specs/github-issue-lifecycle/spec.md` structure (add `## Purpose` and `## Requirements`, keep the three requirements unchanged) so the REMOVED delta can archive — verify: `openspec validate issue-tracker-abstraction --strict` shows no "Archive would refuse" notice; tests: T1
- [x] 2. Create a TOOLS issue for this change and record `x-tracker-used: JIRA`, `x-tracker-key: <KEY>` and `x-tracker-site` in its `.openspec.yaml`; rename the working branch to `<KEY>/issue-tracker-abstraction` — verify: `.openspec.yaml` contains both keys and `git branch --show-current` matches; tests: T2
- [x] 3. Spike the Jira MCP: can `getJiraIssue` limit fields or return markdown descriptions? Record the result in `references/jira.md` — verify: the reference states the field-limited call that was tested; tests: T3
- [x] 4. Add `skills/issue-tracker/SKILL.md` (contract) and `references/jira.md`, `github.md`, `linear.md` — verify: grep shows the contract names each operation and each reference covers it; tests: T4, T5, T6
- [x] 5. Add the `## Issue tracker` stanza to this repo's `AGENTS.md` and document it for downstream repos in `README.md` — verify: file contains provider, site and project; tests: T7
- [x] 6. Update `skills/openspec-propose` and `skills/openspec-explore`: delegate intake to the tracker skill, create an issue when none is given, write the two `x-` keys, skip `openspec new change` when the directory exists — verify: grep finds no `gh issue` in either; tests: T8, T9
- [x] 7. Update `skills/openspec-apply-change`: remove steps 5 and 9's label, board and `Closes` handling, read the key from `.openspec.yaml`, derive branch and PR title — verify: grep finds no `gh issue`, `gh project` or `Closes #`; tests: T10, T11
- [x] 8. Update `skills/openspec-archive-change` for the `<KEY>/archive-<change-name>` doc-PR branch, asking for and persisting the keys first when a legacy change lacks them — verify: skill text names the derived branch and the legacy path; tests: T12, T20
- [x] 9. Rewrite `skills/get-next-project-issue` as a read-only query — verify: no git write commands remain and the body is under 3 KB; tests: T13, T14
- [x] 10. Update `init-change.sh` (tracker and key arguments, `<KEY>/<change-name>` branch from `origin/<default>`, idempotent change creation, write the `x-` keys) — verify: `sh -n init-change.sh` and a scratch-repo run twice with each key appearing once; tests: T15, T16, T21
- [x] 11. Replace `## GitHub Issues` with `## Issue` in the proposal template; update `openspec/config.yaml`, the schema instruction, `USAGE.md`, `README.md`, `README-opsx.md` and `CLAUDE.md`, including the Jira automation prerequisite — verify: grep finds no stale GitHub-issue wording; `openspec validate --strict` on a change from the template passes; tests: T17, T18
- [x] 12. Run `sh sync-surfaces.sh` and confirm all seven surfaces include `references/` and match `skills/` — verify: drift loop prints nothing; tests: T19

## Traceability

- Tracker location configured in AGENTS.md -> Skill reads the default tracker; Tracker section missing -> 5, 6
- Change records tracker, key and site -> Metadata written at creation; Re-running leaves existing values unchanged; Site stays fixed after configuration changes; Older change without metadata; Archive of a legacy change -> 2, 6, 8, 10
- Provider details load only for active provider -> Jira change reads only the Jira reference -> 3, 4
- Every branch and PR carries the key -> Branch derived from metadata; PR title carries the key -> 7, 8, 10
- Agents never transition status -> Apply makes no tracker writes -> 7
- A change is always tied to an issue -> Propose without an issue -> 6
- Reads fetch only needed fields -> Next-issue lookup skips descriptions -> 3, 4, 9
- Next-issue lookup is read-only -> Lookup leaves the repo untouched -> 9
- github-issue-lifecycle removals -> 1, 7

## Workflow follow-up

- Verity run `run-20261220160132-fa2cb644` (pre-commit, WARN), dispositions: (1) missing `x-tracker-*` metadata in `.openspec.yaml` is fixed (TOOLS-13, JIRA; the run reviewed the manifest before the keys were added); (2) the "removed-spec delta structurally invalid" notice refers to the main spec `openspec/specs/github-issue-lifecycle/spec.md`, not the delta (the delta format is correct), and task 1 repairs it during apply. Nothing was waived. If the notice persists after task 1, give the user the evidence and use `verity feedback finding` only with their agreement.
- Confirm the Jira automation and GitHub-for-Jira link move the first issue on branch push (In Progress), PR open (In Review) and deployment (Done); PR merge does not close it (TOOLS-1 tracks auto-close).
