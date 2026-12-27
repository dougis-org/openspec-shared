# openspec-shared

Shared OpenSpec workflow templates, skills, config, and tooling.
Single source of truth for the spec-driven development workflow
used across all dougis-org projects.

---

## Contents

| Path | Purpose |
| ---- | ------- |
| [`USAGE.md`](USAGE.md) | Comprehensive guide to the custom feedback-loop SDD workflow |
| `openspec/config.yaml` | OpenSpec workflow configuration (schema, context, rules) |
| `openspec/schemas/` | Canonical artifact templates and schema instructions |
| `skills/` | Source of truth for all agent skills (copied into every agent surface) |
| `init-change.sh` | POSIX shell script to scaffold a new change |
| `bootstrap.sh` | Bootstrap script — copies shared assets into a downstream repo |
| `sync-surfaces.sh` | Maintainer script — regenerates per-surface skills and `/opsx` command wrappers from `skills/` |
| `update.sh` | One-command update — pulls latest submodule, commits the bump, and refreshes all copies |

---

## Supported Agent Surfaces

This shared repo provides assets for the following agents out of the box:

| Surface | Agent | Contents |
| ------- | ----- | -------- |
| `.codex/` | OpenAI Codex | `skills/` |
| `.agents/` | Antigravity IDE | `skills/` |
| `.claude/` | Anthropic Claude | `skills/`, `commands/` |
| `.gemini/` | Google Gemini | `skills/`, `commands/` |
| `.github/` | GitHub Copilot / VS Code Copilot | `skills/`, `prompts/` |
| `.agent/` | Antigravity CLI | `skills/`, `workflows/` |
| `.devin/` | Devin CLI | `skills/` |

> **Note:** `.agent/` and `.agents/` are the Antigravity CLI/IDE surfaces; both are wired by
> `bootstrap.sh` alongside the primary `.codex`/`.claude`/`.gemini`/`.github` surfaces.
> `.agents/`, `.codex/` and `.devin/` receive skills only — no command wrappers.

---

## Prerequisites

- **`git`** with submodule support (git 2.13+)
- **`openspec` CLI** installed and available in `PATH`
- A project that already has an `openspec/` directory (or you will create one)

---

## Issue tracker

Declare the repo's tracker in `AGENTS.md`:

```md
## Issue tracker
- provider: JIRA
- site: example.atlassian.net
- project: KEY
```

Each change records `x-tracker-used`, `x-tracker-key` and `x-tracker-site` in its `.openspec.yaml`. Agents never move issue status: configure tracker automation (Jira: branch push gives In Progress, PR open gives In Review, deployment gives Done; PR merge does not close the issue). Branches are `<prefix>/<key>-<change-name>` (lowercase key; `cc`, `oc`, `ag`, `devin`, `codex` or `copilot`) and PR titles start with `[<KEY>] `; commit trailers and the PR footer are defined in `skills/issue-tracker/SKILL.md`.

---

## Adding to a New Project

Setup takes two steps: add the submodule manually, then run the bootstrap script.

### Step 1 — Add the submodule

Run this from your project root:

```sh
git submodule add https://github.com/dougis-org/openspec-shared .github/openspec-shared
```

This creates `.github/openspec-shared/` and adds a `.gitmodules` entry.

### Step 2 — Run the bootstrap script

```sh
sh .github/openspec-shared/bootstrap.sh
```

The script:
- initializes or updates the submodule
- creates the required directories
- copies assets for all supported agent surfaces (`.codex/`, `.agents/`, `.claude/`, `.gemini/`, `.github/`, `.agent/`, `.devin/`)
- copies `openspec/schemas`, `openspec/config.yaml`, and `scripts/init-change.sh`

Assets are always copied, never symlinked, so they work in git worktrees and on filesystems without symlink support. It is safe to re-run after bumping the submodule. Only the entries openspec-shared ships (each skill, command file, prompt, workflow and schema, plus `openspec/config.yaml` and `scripts/init-change.sh`) are replaced; your own files alongside them are kept. Bootstrap records what it installed in `openspec/.openspec-shared-manifest` — commit it, so that items later retired from openspec-shared are removed on the next run.

Copies do not update automatically. After bumping the submodule, re-run bootstrap to refresh them. (`--copy` is still accepted but is now a no-op.)

### Step 3 — Commit

```sh
git add .gitmodules .github/openspec-shared \
    .codex .agents .claude .gemini .agent .devin .github/skills .github/prompts \
    openspec/schemas openspec/config.yaml openspec/.openspec-shared-manifest \
    scripts/init-change.sh
git commit -m "chore: add openspec-shared submodule and bootstrap assets"
git push
```

### Wire `package.json` (npm / Node.js projects only)

Add a convenience script so contributors can scaffold changes without remembering the path:

```json
{
  "scripts": {
    "opsx:init-change": "sh scripts/init-change.sh"
  }
}
```

---

## Usage

For an in-depth, step-by-step walkthrough of the end-to-end spec-driven development lifecycle (including exploratory phases, pre-commit sub-agent review gates, local verification criteria, and autonomous PR auto-merge polling loops), see the comprehensive [OpenSpec Spec-Driven Development Workflow Guide](USAGE.md).

### Scaffold a new change

```sh
sh scripts/init-change.sh <change-name> <JIRA|LINEAR|GITHUB> <KEY> <prefix> [site]   # site is required for JIRA
```

`change-name` must be **kebab-case** (e.g. `add-login`). `KEY` is the uppercase issue key (e.g. `TOOLS-7`); `prefix` is the agent harness (`cc`, `oc`, `ag`, `devin`, `codex` or `copilot`); the branch is `<prefix>/<key>-<change-name>` with the key lowercased, and `.openspec.yaml` gets `x-tracker-used`, `x-tracker-key` and `x-tracker-site`. Re-running is safe.

Examples:

```sh
sh scripts/init-change.sh add-dark-mode JIRA TOOLS-7 cc dougis.atlassian.net

# Via npm (if package.json is wired)
npm run opsx:init-change -- add-dark-mode JIRA TOOLS-7 cc dougis.atlassian.net
```

This creates the change's worktree (`.worktrees/<change-name>`) on branch `<prefix>/<key>-<change-name>`, or on the change's existing branch,
then runs `openspec new change <change-name>`. Artifacts are not pre-copied: generate each one
from the schema with `openspec instructions <artifact> --change <change-name> --json`, which
returns the template, instruction and rules for that step.

The propose skill creates the worktree the same way but from the current remote default branch
(`git worktree add .worktrees/<name> -b <prefix>/<key>-<name> origin/<default-branch>`, then pushes it), so the
feature branch starts from current history.

The shared workflow expects local cleanup after merge and archive: archive the completed
change under `openspec/changes/archive/`, then prune merged local branches and stale
remote-tracking refs to keep the repository clean.

---

## Refreshing After a Submodule Update

Run the bundled update script from the root of your downstream repo:

```sh
sh .github/openspec-shared/update.sh
```

This single command:
1. Pulls the latest `openspec-shared` commit from the remote
2. Stages the submodule pointer bump and re-runs `bootstrap.sh` to refresh all copied assets
3. Commits the bump together with the refreshed copies; your other changes stay out of the commit

Then push when ready:

```sh
git push
```

#### Options

| Flag | Effect |
| ---- | ------ |
| `--copy` | Accepted for backward compatibility; bootstrap always copies |
| `--no-commit` | Refresh copies without creating a git commit (the submodule bump is left staged) |

#### Manual alternative

If you prefer to control each step yourself:

```sh
git submodule update --remote .github/openspec-shared
git add .github/openspec-shared   # bootstrap checks out the staged commit

# Refresh copied assets
sh .github/openspec-shared/bootstrap.sh

# Review, then stage the refreshed and removed paths along with the manifest
git status
git add openspec/.openspec-shared-manifest <refreshed paths>
git commit -m "chore: bump openspec-shared to latest"
git push
```

---

## Cloning a Project That Uses This Submodule

When cloning for the first time, recurse into submodules:

```sh
git clone --recurse-submodules <repo-url>
```

If you already cloned without `--recurse-submodules`, initialise manually:

```sh
git submodule update --init
```

After initialising, run bootstrap to ensure all copied assets are in place:

```sh
sh .github/openspec-shared/bootstrap.sh
```

---

## Skill Reference

| Skill | When to use |
| ----- | ----------- |
| `openspec-propose` | Quickly describe what to build and get a full proposal |
| `openspec-explore` | Think through an idea before or during a change |
| `openspec-apply-change` | Implement tasks from an approved change |
| `openspec-review-code` | Pre-commit code review for duplication, complexity, and quality (spawned as sub-agent) |
| `openspec-archive-change` | Finalize and archive a completed change |
| `pr-reviewer` | Drive an open PR to merge (build/tests, review findings, comments, checks) |
| `issue-tracker` | Tracker-neutral contract plus Jira, GitHub and Linear references |
| `get-next-project-issue` | Query the issue tracker for the next unblocked issue (read-only) |
