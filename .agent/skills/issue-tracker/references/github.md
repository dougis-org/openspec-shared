# GitHub Issues (contract mapping only; not verified against a live repo)

Uses `gh`. `x-tracker-key` is `GH-<N>` for issue number N (an uppercase, hyphenated key keeps branch and PR naming uniform). Status automation belongs to GitHub Projects workflows; agents do not edit labels or project items.

## Operations

- **parse**: `N`, `#N`, `GH-N` (case-insensitive), `OWNER/REPO#N` or an issue URL gives the number. Normalize it to `GH-<N>` for the tracker key. The last two forms also give `OWNER/REPO`. Keep it: pass `-R OWNER/REPO` on every later `gh issue` call, and record `x-tracker-site: github.com/OWNER/REPO` for a change. Without it, use the recorded `x-tracker-site`, else the current repo.
- **fetch**: `gh issue view <N> --json title,state` (add `body` only when the issue is the basis for an exploration or proposal).
- **create**: `gh issue create --title <t> --body <b>`; the printed URL gives the number.
- **assign**: `gh issue edit <N> --add-assignee @me`.
- **next**: `gh issue list --assignee @me --state open --json number,title,labels --limit 5`, then `gh issue list --search "no:assignee" --state open --json number,title,labels --limit 5`. Raise `--limit` while it returns that many and no candidate survives the checks below. Skip an issue that has the `blocked` label, an open blocker (`gh api repos/OWNER/REPO/issues/<N>/dependencies/blocked_by` returns an entry with `state: open`) or an open PR that will close it (the query below returns a node with `state: OPEN`):

  ```bash
  gh api graphql -F owner=OWNER -F repo=REPO -F number=<N> -f query='query($owner:String!,$repo:String!,$number:Int!){repository(owner:$owner,name:$repo){issue(number:$number){closedByPullRequestsReferences(first:20,includeClosedPrs:false){nodes{url state}}}}}'
  ```
- **link**: GitHub only: put `Closes #N`, or `Closes OWNER/REPO#N` when the issue is in a different repo from the PR, on its own line above the attribution footer, if the team wants merge-time closing (this is GitHub's own mechanism; other providers use the key in the PR title).
