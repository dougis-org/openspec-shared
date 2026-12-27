---
name: openspec-archive-change
description: Archive a completed change in the experimental workflow. Use when the user wants to finalize and archive a change after implementation is complete.
license: MIT
compatibility: Requires openspec CLI.
metadata:
  author: openspec
  version: "1.1"
  generatedBy: "1.2.0"
---

# Archive Change

Archive a completed change: sync specs, archive in one commit, publish via a doc PR, clean up.

## Input

Optional change name. If omitted, infer from context; if vague or ambiguous you MUST prompt (see step 1).

## Steps

1. **Select the change.** If no name was provided, run `openspec list --json` and use the **AskUserQuestion tool** to let the user pick among active (not archived) changes, showing each schema. Never guess or auto-select.

2. **Tracker keys.** Read `x-tracker-used`, `x-tracker-key` and `x-tracker-site` from the change's `.openspec.yaml` (see `skills/issue-tracker/SKILL.md`). A legacy change without `x-tracker-key` has no linked issue: ask the user for the key (or to create an issue), write the three keys into `.openspec.yaml`, and only then continue.

3. **Verify the PR.** Find the change's PR (git history or `gh pr list`). It MUST be merged, all required CI checks passed, and all review comments (including AI agents') addressed and resolved. If any condition fails, do NOT archive; tell the user what is outstanding ("CI checks failed", "Open review comments exist", "PR is not merged").

4. **Check completeness.** `openspec status --change "<name>"`. If any artifact is not `[x]`, warn and confirm with the user before continuing (skip the question when all are done).

5. **Finalize `tasks.md`** (skip if absent): replace remaining `YYYY-MM-DD` placeholders with today's date and mark every remaining `- [ ]` as `- [x]`. Write it back as part of the archive commit.

6. **Sync delta specs** (skip if `openspec/changes/<name>/specs/` is absent). Do not read the main specs yourself: spawn one inline sub-agent with the delta paths and their matching main specs. It compares each delta with `openspec/specs/<capability>/spec.md`, applies the adds, modifications, removals and renames, fixes relative links in every promoted spec (references to `design.md` / `tasks.md` become `../../changes/archive/YYYY-MM-DD-<name>/design.md` and `../../changes/archive/YYYY-MM-DD-<name>/tasks.md`), and returns one line per capability: `<capability>: +a ~m -r` or `CONFLICT: <reason>` (or `ALREADY SYNCED`). It writes nothing for a capability it cannot apply cleanly.

   - **All lines clean:** report the summary, commit the synced specs with the archive commit, and continue.
   - **Any `CONFLICT`, `ALREADY SYNCED`, or failure:** show the combined summary and ask: `Sync now (recommended)` / `Archive without syncing` (changes needed), or `Archive now` / `Sync anyway` / `Cancel` (already synced).

7. **Archive in a single commit.**

   ```bash
   mkdir -p openspec/changes/archive
   mv openspec/changes/<name> openspec/changes/archive/YYYY-MM-DD-<name>
   git add -A openspec/changes            # stages the new archive path and the removal of the old one
   [ -d openspec/specs ] && git add -A openspec/specs
   ```

   Fail with an error if the target already exists (suggest renaming or another date). The new path and the deletion MUST land in one commit, never two. `.openspec.yaml` moves with the directory.

8. **Publish via doc-branch PR** (never push directly to the default branch). Put the commit, ending with the `issue-tracker` skill's attribution trailers, on `<prefix>/<key>-archive-<name>`, `git push -u origin <prefix>/<key>-archive-<name>`, open a PR titled `[<KEY>] docs: archive <name> (YYYY-MM-DD)` whose body ends with the attribution footer, run `gh pr merge <DOC-PR-URL> --auto --merge` (never `--admin`), and monitor it with the `pr-reviewer` skill until merged. The same CI definition of done applies.

9. **Clean up** from the primary checkout, after both PRs are merged: `git worktree remove .worktrees/<name>`, `git fetch --prune`, `git branch -d <feature-branch> <archive-branch>`. Never use `git branch -D` or `git worktree remove --force`. If a branch is not fully merged or the feature branch name cannot be determined reliably, warn, leave things in place, and show the commands instead of guessing.

10. **Summarize:** change, schema, archive location, specs synced or not (and why), cleanup done or skipped, any warnings.

```text
## Archive Complete
**Change:** <name> (schema: <schema>)
**Archived to:** openspec/changes/archive/YYYY-MM-DD-<name>/
**Specs:** ✓ Synced (or "No delta specs" / "Sync skipped")
**Cleanup:** ✓ Removed .worktrees/<name>, pruned merged branches
```

## Guardrails

- Never archive an unmerged change or one with open review threads; step 2's gates come first.
- Ask only when there is a real decision: change selection, incomplete artifacts, sync conflicts.
- The archive move is always one atomic commit, and publishing is always via a doc PR.
