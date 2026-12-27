# Tasks

Process (worktree, issue lifecycle, pre-commit review, validation, PR triage, archive) is owned by the `openspec-apply-change` and `openspec-archive-change` skills. Point to them; do not restate them here.

Ownership: Implementer: Devin | Reviewer(s): Doug | Required approvals: proposal (given)

## Execution

Write the failing test first. One checkbox per task, naming its verification and the `tests.md` cases it satisfies.

- [x] 1. `init-change.sh` takes the prefix, builds the new branch name and reuses an existing branch — verify: `sh tests/init-change.test.sh`; tests: T1-T4
- [x] 2. `issue-tracker` skill holds the harness table, naming, footer and trailers; `jira.md` and `github.md` follow — verify: search; tests: T5
- [x] 3. Propose, apply, archive and `pr-reviewer` skills use them — verify: search; tests: T6
- [x] 4. `README.md`, `USAGE.md` and surfaces updated — verify: `sh sync-surfaces.sh` leaves no diff, `sh tests/bootstrap.test.sh`; tests: T7

## Traceability

- Every branch and PR carries the issue key -> Branch derived from metadata; Apply in another harness reuses the branch -> 1, 3
- Every branch and PR carries the issue key -> PR title carries the key; Propose pushes the branch without a PR -> 2, 3
- Each change records its tracker and issue key -> Archive of a legacy change -> 3
- Tracker reads fetch only the fields needed -> 2
- Each harness has one prefix and one agent value -> Harness resolves its markers -> 1, 2
- Commits carry attribution trailers -> Commit in a change -> 2, 3
- PR bodies end with an attribution footer -> Jira change; Another tracker -> 2, 3

## Workflow follow-up

- Open the PR, drive it to merge and archive the change.
- Jira owner: update the automation rules to skip `*/<key>-archive-*` branches and `[<KEY>] docs: archive ` titles.
