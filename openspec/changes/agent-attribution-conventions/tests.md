# Tests

Strict TDD per task: failing test first, minimal code to pass, refactor.

## Test Cases

- [x] T1 (task 1, scenario: Branch derived from metadata): the branch is `<prefix>/<lowercase-key>-<name>` for each of the six prefixes
- [x] T2 (task 1, scenario: Harness resolves its markers): a missing or unknown prefix fails and creates no worktree
- [x] T3 (task 1, scenario: Apply in another harness reuses the branch): local, remote-only and legacy branches are reused
- [x] T4 (task 1, scenario: Metadata written at creation): site rules still hold, including reattach
- [x] T5 (task 2, scenario: Commit in a change): the contract lists prefixes, formats, footer and trailers
- [x] T6 (task 3, scenario: PR title carries the key): no skill still instructs `<KEY>/` branches or `<KEY>:` PR titles
- [x] T7 (task 4, scenario: Jira change): generated surfaces match `skills/`
