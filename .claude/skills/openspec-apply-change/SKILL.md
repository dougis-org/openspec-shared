---
name: openspec-apply-change
description: Implement tasks from an OpenSpec change. Use when the user wants to start implementing, continue implementation, or work through tasks.
license: MIT
compatibility: Requires openspec CLI.
metadata:
  author: openspec
  version: "1.2"
  generatedBy: "1.2.0"
---

# Apply Change

Implement tasks from an OpenSpec change and drive the PR to merge. Archive is a separate stage (`/opsx:archive`). This skill is the single home for the implement/review/PR-loop process; `tasks.md` and config reference it.

## Input

Optional change name. If omitted, infer from context; auto-select if only one active change exists; otherwise run `openspec list --json` and ask the user. Announce `Using change: <name>` (override: `/opsx:apply <other>`).

## Steps

1. **Status**

   ```bash
   openspec status --change "<name>"
   ```

   - Any artifact still `[ ]` or blocked → show the missing artifacts and suggest the propose skill.
   - Every artifact `[x]` and every task checked → suggest archive.
   - If the `tests` artifact is missing, create it from the tests template.
   - Do not run `openspec instructions apply`: it echoes every task line and adds nothing this skill does not already carry.

2. **Read context (minimal)**

   Read `tasks.md` and `tests.md`. For specs, read only the scenarios the `Traceability` section of `tasks.md` links to the pending tasks (locate each by name with Grep for `#### Scenario: <name>` under `specs/`); read a whole spec file only when a task is ambiguous or traceability is missing. Read `proposal.md` and `design.md` only on first start of the change, when a task is ambiguous.

3. **Enter the change's worktree**

   All implementation happens in `.worktrees/<name>`, never the primary checkout. `cd` into it if it exists (`git worktree list`); otherwise get the issue key first (`x-tracker-key` from the change's `.openspec.yaml`; if absent, ask the user for one), then create the worktree as the propose skill does (`git fetch origin`, then `git worktree add .worktrees/<name> <branch>` if the change already has a branch, else create `<prefix>/<key>-<name>` from `origin/<default>`). Confirm the branch is pushed. Never checkout a different branch in the primary checkout.

4. **Preflight**

   Verify `pr-review-toolkit:review-pr` is available. If not, halt, tell the user the plugin is required with install guidance, and wait for confirmation.

5. **Branch and issue key**

   Read `x-tracker-key` from the change's `.openspec.yaml` (see `skills/issue-tracker/SKILL.md`). Without it, treat the change as having no linked issue: ask the user for one (unless step 3 already did) and record the `x-tracker-*` keys before continuing. Work on the change's branch: reuse an existing one (any prefix), otherwise create `<prefix>/<key>-<change-name>` from `origin/<default>`. Every commit ends with the `issue-tracker` skill's attribution trailers. Never change issue status: tracker automation does it.

6. **Implement tasks (strict BDD/TDD)**

   For each pending task, with one-line progress updates (`task N/M: <desc>`):

   1. Red: add the behavior-focused case to `tests.md`, write the test, run it, confirm it fails.
   2. Green: write the minimum code to pass; run tests.
   3. Refactor with tests green.
   4. Mark the task `- [x]` immediately.

   Pause (do not guess) if a task is unclear, implementation reveals a design issue (suggest artifact updates), an error or blocker occurs, or the user interrupts.

7. **Local validation (CI-equivalent)**

   Run the repo's own equivalents of its CI checks: tests, build, lint/static analysis/type checks, security checks, and coverage requirements. Find commands and thresholds in the README / CLAUDE.md / AGENTS.md / CI config. If every changed file is `.md`, build only is required. All must pass before any push.

8. **Pre-commit review** *(before every commit)*

   Spawn a sub-agent to run `openspec-review-code`, passing the SHA of the last reviewed commit if there is one (the first review has none, so it covers the whole branch). The finding list is internal: do not show it to the user or ask for confirmation. Apply every clearly-correct fix, skip ambiguous ones silently, re-run validation, commit, and record the new HEAD as the last reviewed commit. Pause only if a finding contradicts the spec and needs a user decision.

9. **Commit, push, open PR** *(all tasks done, validation green)*

   - Commit and push the working branch.
   - Open the PR to the default branch with the title `[<KEY>] <title>` (the key moves the issue to In Review), end its body with the attribution footer, and announce the URL. Propose opened no PR; this is the only one.

10. **PR triage loop**

    Drive the PR to merge by invoking the `pr-reviewer` skill — it owns the event-driven loop (review pass, required checks, threads, auto-merge, watch-until-`MERGED`). Before each push it makes, run local validation (step 7) and the incremental pre-commit review (step 8).

11. **Finish**

    Apply is complete only when the PR is **merged with every required check passing** — the repo's CI definition of done. Tell the user, then run `/opsx:archive`; that skill owns the archive. Do not archive or push to the default branch from this skill.

## Guardrails

- Never skip the pre-commit review or local CI-equivalent validation; never force-merge or use `--admin`.
- Keep changes minimal and scoped to each task; update checkboxes immediately.
- A failing required check is never someone else's problem: fix it in code — never waive, lower, skip or disable it — or pause and ask if the gate itself looks wrong.
- The change as a whole is done only after the archive stage completes.

## Output

Keep status output to short one-liners: current task `N/M`, PR URL, loop state (`checks: 2 pass / 1 fail; threads: 1 open`), and final `Apply complete: PR merged, all required checks passed. Run /opsx:archive.` When paused, state the issue and 2-3 options.
