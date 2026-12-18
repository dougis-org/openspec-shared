---
name: openspec-propose
description: Propose a new change with all artifacts generated in one step. Use when the user wants to quickly describe what they want to build and get a complete proposal with design, specs, and tasks ready for implementation.
license: MIT
compatibility: Requires openspec CLI.
metadata:
  author: openspec
  version: "1.2"
  generatedBy: "1.2.0"
---

# Propose Change

Propose a new change and generate all artifacts in one step: `proposal.md` (what/why), `design.md` (how), `specs/**/*.md` (behavior scenarios), `tasks.md` (steps), `tests.md` (test cases). When ready to implement, run `/opsx:apply`.

## Input

A kebab-case change name or a description of what to build, or a GitHub issue reference (bare number, `#N`, issue URL, or `OWNER/REPO#N`) whose issue is fetched and used as the basis.

## Steps

1. **Understand the request**

   - **GitHub issue reference:** `gh issue assign <ref> --me`, then `gh issue view <ref> --json title,body,comments`. Derive the kebab-case name from the title, use title + body as the description, and record the reference for step 2.
   - **Clear description:** use it as the basis; use a given kebab-case name or derive one (e.g. `add-user-auth`). Ask a clarifying question only if the request is ambiguous or missing key details.
   - **No input:** use the **AskUserQuestion tool**: "What change do you want to work on? Describe what you want to build or fix." Do not proceed until the change is understood.

2. **Collect GitHub issue references**

   If one was recorded in step 1, use it. Otherwise ask: "Is this change driven by one or more GitHub issues? Share numbers or URLs (e.g. `#42`, `myorg/repo#7`), or leave blank." Record them for the `## GitHub Issues` section of `proposal.md` so the PR closes them on merge.

3. **Create or reuse the change's worktree**

   From the primary checkout, `git worktree list`. If `.worktrees/<name>` does not exist (explore may have started it):

   ```bash
   git fetch origin
   git worktree add ".worktrees/<name>" -b "<name>" "origin/<default-branch>"
   git push -u origin "<name>"
   ```

   If `.worktrees/` is not already ignored, add it to `.git/info/exclude` (local, untracked) instead of editing the primary checkout, and include a `.gitignore` entry in the change's own PR; then `cd ".worktrees/<name>"`. Run every command and write every file for this change from inside it.

4. **Create the change directory** (inside the worktree): `openspec new change "<name>"` creates `openspec/changes/<name>/` with `.openspec.yaml`.

5. **Get the build order:** `openspec status --change "<name>"` once; create the artifacts it lists in the order shown, and treat an artifact whose instruction marks it conditional as optional.

6. **Create artifacts in dependency order until apply-ready**

   Track progress with the todo tool. For each `ready` artifact:

   - Fetch its instructions, keeping only what you need (if `jq` is missing, read the same fields from the raw JSON):

     ```bash
     openspec instructions <artifact-id> --change "<name>" --json | jq '{instruction, rules, template, context, outputPath}'
     ```

     Ignore the rest of the payload — the build order comes from step 5, not from `dependencies`.
   - Read only dependency artifacts that are not already in your context (do not re-read files you just wrote).
   - Write the file to `outputPath` (relative to `openspec/changes/<name>/`; for specs, one file per capability at `specs/<capability-path>/spec.md`). Use `template` as the structure, `instruction` and `rules` as constraints; never copy them into the file.
   - Verify the file exists, and show `Created <artifact-id>`.

   Continue until every artifact the status listed is done; that is the apply-ready state. For `tasks.md` and `tests.md`, follow the schema instruction and rules (test-first BDD/TDD, pre-commit review, CI-equivalent validation as part of done) and reference the apply skill for process; do not restate it. If an artifact needs input because context is unclear, ask and continue.

## Output

Summarize: change name, worktree `.worktrees/<name>`, artifacts created, and `Ready for implementation from .worktrees/<name> — run /opsx:apply or ask me to implement to start working on the tasks.`

## Guardrails

- Create every artifact the status lists (if its instruction marks it conditional, decide whether the change needs it); prefer reasonable decisions that keep momentum, and ask only if context is critically unclear.
- If a change with that name already exists, ask whether to continue it or create a new one.
- Always create or reuse the dedicated worktree before creating the change directory; never work in the primary checkout.
- **Approval gate:** the proposal needs explicit human approval before design, specs, tasks or apply proceed — UNLESS the change was started with explore, every open question raised there was resolved, and the user then explicitly says to proceed with the proposal. That instruction counts as approval: continue through design, specs and tasks with no further approval pause. This exception does not apply to apply.
