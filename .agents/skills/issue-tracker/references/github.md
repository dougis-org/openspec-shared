# GitHub Issues (contract mapping only; not verified against a live repo)

Uses `gh`. `x-tracker-key` is `GH-<N>` for issue number N (an uppercase, hyphenated key keeps branch and PR naming uniform). Status automation belongs to GitHub Projects workflows; agents do not edit labels or project items.

## Operations

- **parse**: `N`, `#N`, `OWNER/REPO#N` or an issue URL gives the number.
- **fetch**: `gh issue view <N> --json title,state` (add `body` only for a proposal basis).
- **create**: `gh issue create --title <t> --body <b>`; the printed URL gives the number.
- **assign**: `gh issue edit <N> --add-assignee @me`.
- **next**: `gh issue list --assignee @me --state open --json number,title,labels --limit 5`, then `gh issue list --search "no:assignee" --state open --json number,title,labels --limit 5`. Only the `blocked` label marks a blocked issue; skip those.
- **link**: GitHub only: end the PR body with `Closes #N` if the team wants merge-time closing (this is GitHub's own mechanism; other providers use the key in the PR title).
