# Tasks

Process (worktree, issue lifecycle, pre-commit review, PR triage, archive) is defined in `skills/openspec-apply-change` and `skills/openspec-archive-change`. Follow them; do not restate them here.

Ownership: Implementer: | Reviewer(s): | Required approvals:

## Preparation

- [ ] Enter the change's worktree `.worktrees/<name>` and confirm the branch is pushed to remote

## Preflight

- [ ] Verify `pr-review-toolkit:review-pr` is available; if not, halt and ask the user to install it

## Execution

Write the failing test first. One checkbox per task, naming its verification and `tests.md` cases.

- [ ] Mark issue in-progress (skip if not issue-driven)
- [ ] 1. <task> — verify: <command/observable>; tests: <case ids>
- [ ] 2. <task> — verify: <command/observable>; tests: <case ids>

## Pre-Commit Code Review

- [ ] Run `openspec-review-code` before every commit and apply the clearly-correct findings (apply skill, step 8)

## Validation

- [ ] Run the repo's CI-equivalent checks (tests, build, lint/static analysis, security, coverage) and make them pass before pushing (apply skill, step 7)

## PR and Merge

- [ ] Open the PR with `Closes #N` for each linked issue
- [ ] Drive it to merge with the apply skill's PR triage loop; enable auto-merge only when the loop is clean
- [ ] Apply is done when the PR is merged with every required check passing

## Traceability

- <requirement> -> <scenario> -> <task>

## Post-Merge

- [ ] Run `/opsx:archive`
