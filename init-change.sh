#!/bin/sh
# init-change.sh — Initialize a new OpenSpec change in an isolated git worktree.
# Usage: init-change.sh <change-name>
#
# Creates a dedicated worktree at .worktrees/<change-name>/ on branch opsx/<change-name>,
# then runs `openspec new change` inside it. Artifacts are not pre-copied: the agent
# fetches each one from the schema with `openspec instructions <artifact> --change <name>`.
#
# Language-agnostic: requires only POSIX sh, git, openspec CLI, and standard UNIX tools.

set -e

CHANGE_NAME="$1"

if [ -z "$CHANGE_NAME" ]; then
  echo "Usage: $0 <change-name>" >&2
  exit 1
fi

# Validate kebab-case: lowercase letters, digits, and hyphens only;
# no leading/trailing/consecutive hyphens.
validate_kebab() {
  echo "$1" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$'
}

if ! validate_kebab "$CHANGE_NAME"; then
  echo "Invalid change name: \"$CHANGE_NAME\". Use kebab-case (e.g. my-change)." >&2
  exit 1
fi

# Resolve the repo root from wherever this script lives (repo root or scripts/).
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2>/dev/null)" || {
  echo "Not inside a git repository: $SCRIPT_DIR" >&2
  exit 1
}

BRANCH_NAME="opsx/$CHANGE_NAME"
WORKTREE_PATH="$REPO_ROOT/.worktrees/$CHANGE_NAME"

# ── Worktree setup ──────────────────────────────────────────────────────────

# Check if a worktree for this change already exists
if git -C "$REPO_ROOT" worktree list | grep -q "$WORKTREE_PATH"; then
  echo "Worktree already exists at $WORKTREE_PATH — skipping creation"
elif git -C "$REPO_ROOT" branch --list "$BRANCH_NAME" | grep -q "$BRANCH_NAME"; then
  # Branch exists (e.g. after a crash or manual cleanup) — re-attach worktree
  echo "Branch $BRANCH_NAME exists — re-attaching worktree at $WORKTREE_PATH"
  git -C "$REPO_ROOT" worktree add "$WORKTREE_PATH" "$BRANCH_NAME"
else
  # Fresh start: create branch + worktree
  echo "Creating worktree at $WORKTREE_PATH on branch $BRANCH_NAME"
  git -C "$REPO_ROOT" worktree add "$WORKTREE_PATH" -b "$BRANCH_NAME"
fi

echo "Working in worktree: $WORKTREE_PATH (branch: $BRANCH_NAME)"

# ── Initialize the change inside the worktree ───────────────────────────────

(cd "$WORKTREE_PATH" && openspec new change "$CHANGE_NAME")

# ── Summary ──────────────────────────────────────────────────────────────────

echo ""
echo "OpenSpec change initialized:"
echo "  Change:   $CHANGE_NAME"
echo "  Branch:   $BRANCH_NAME"
echo "  Worktree: $WORKTREE_PATH"
echo ""
echo "All work on this change happens inside the worktree:"
echo "  cd $WORKTREE_PATH"
echo ""
echo "Create each artifact from the schema (they are not pre-copied):"
echo "  openspec status --change $CHANGE_NAME"
echo "  openspec instructions proposal --change $CHANGE_NAME --json"
