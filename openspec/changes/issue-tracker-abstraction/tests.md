# Tests

Strict TDD per task: failing test first, minimal code to pass, refactor.

## Test Cases

- [ ] T1 (task 1, scenario: all removals): `openspec validate issue-tracker-abstraction --strict` reports no "Archive would refuse" notice for github-issue-lifecycle
- [x] T2 (task 2, scenario: Metadata written at creation): `.openspec.yaml` has `x-tracker-used: JIRA`, an uppercase `x-tracker-key` and `x-tracker-site`, and the branch is `<KEY>/issue-tracker-abstraction`
- [ ] T3 (task 3, scenario: Next-issue lookup skips descriptions): the Jira reference documents a field-limited fetch that was exercised against TOOLS
- [ ] T4 (task 4, scenario: Jira change reads only the Jira reference): `SKILL.md` maps `x-tracker-used` values to one reference file each and says to read only that one
- [ ] T5 (task 4, scenario: Skill reads the default tracker): the contract covers parse, fetch, create, assign, next-unblocked and branch/PR conventions
- [ ] T6 (task 4, scenario: Next-issue lookup skips descriptions): the Jira reference requests key, summary, status and links only for lists
- [ ] T7 (task 5, scenario: Tracker section missing): the contract tells the agent to ask when no `## Issue tracker` section exists, and this repo's `AGENTS.md` has one
- [ ] T8 (task 6, scenario: Propose without an issue): propose text creates an issue through the active provider when none is given
- [ ] T9 (task 6, scenario: Older change without metadata): explore and propose treat missing `x-tracker-*` keys as "no issue" and ask
- [ ] T10 (task 7, scenario: Apply makes no tracker writes): grep of `skills/` finds no `gh issue`, `gh project` or `Closes #` outside `references/github.md`
- [ ] T11 (task 7, scenario: PR title carries the key): apply derives the PR title prefix from `x-tracker-key`
- [ ] T12 (task 8, scenario: Branch derived from metadata): archive names `<KEY>/archive-<change-name>` for the doc PR branch
- [ ] T13 (task 9, scenario: Lookup leaves the repo untouched): `get-next-project-issue` contains no `git checkout -b`, `git commit`, `git push` or `gh pr create`
- [ ] T14 (task 9, scenario: Next-issue lookup skips descriptions): the skill body is under 3 KB
- [ ] T15 (task 10, scenario: Branch derived from metadata): `init-change.sh` in a scratch repo creates `<KEY>/<name>` from `origin/<default>` and writes both keys
- [ ] T16 (task 10, scenario: Metadata written at creation): a second run of `init-change.sh` succeeds without error and leaves the files unchanged
- [ ] T17 (task 11, scenario: Tracker section missing): grep finds no `GitHub Issues`, `Closes #N` or `gh issue` wording in the template, config, schema or docs
- [ ] T18 (task 11, scenario: Metadata written at creation): `openspec validate --strict` passes on a scratch change filled from the new template
- [ ] T19 (task 12, scenario: Jira change reads only the Jira reference): after `sh sync-surfaces.sh`, every surface contains `skills/issue-tracker/references/*.md` and no drift is reported
- [ ] T20 (task 8, scenario: Archive of a legacy change): archive text asks for the key and writes the three `x-tracker-*` keys before naming the doc-PR branch
- [ ] T21 (task 10, scenario: Re-running leaves existing values unchanged): after two runs each `x-tracker-*` key appears exactly once and a conflicting value is reported, not written
- [ ] T22 (task 10, scenario: Site stays fixed after configuration changes): the skills resolve the key against `x-tracker-site`, not `AGENTS.md`, when the change records one
