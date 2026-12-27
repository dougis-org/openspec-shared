#!/bin/sh
# init-change.sh — Initialize an OpenSpec change in an isolated git worktree.
# Usage: init-change.sh <change-name> <JIRA|LINEAR|GITHUB> <KEY> <prefix> [site]
# prefix names the agent harness: cc, oc, ag, devin, codex or copilot.
# site is required for JIRA unless the change already records x-tracker-site.
#
# Creates .worktrees/<change-name>/ on branch <prefix>/<lowercase-key>-<change-name> from
# origin/<default>, or on the change's existing branch (any prefix, or <KEY>/<change-name>),
# runs `openspec new change` only if the change is absent, and inserts the missing
# x-tracker-used / x-tracker-key / x-tracker-site lines in its .openspec.yaml. Existing
# values are kept; a differing requested value is reported, not written. Safe to re-run.
#
# Language-agnostic: requires only POSIX sh, git, openspec CLI, and standard UNIX tools.

set -e

CHANGE_NAME="$1"
TRACKER="$2"
KEY="$3"
PREFIX="$4"
SITE="$5"

if [ -z "$CHANGE_NAME" ] || [ -z "$TRACKER" ] || [ -z "$KEY" ] || [ -z "$PREFIX" ]; then
  echo "Usage: $0 <change-name> <JIRA|LINEAR|GITHUB> <KEY> <prefix> [site]" >&2
  exit 1
fi

case "$TRACKER" in
  JIRA|LINEAR|GITHUB) ;;
  *) echo "Invalid tracker: \"$TRACKER\". Use JIRA, LINEAR or GITHUB." >&2; exit 1 ;;
esac

case "$PREFIX" in
  cc|oc|ag|devin|codex|copilot) ;;
  *) echo "Invalid prefix: \"$PREFIX\". Use cc, oc, ag, devin, codex or copilot." >&2; exit 1 ;;
esac

# GitHub's tracker location is a repository, so it may be github.com/OWNER/REPO.
SITE_HOST="$SITE"
if [ "$TRACKER" = GITHUB ] && echo "$SITE" | grep -qE '^github\.com/[A-Za-z0-9-]+/[A-Za-z0-9._-]+$'; then
  SITE_HOST=github.com
fi
case "$SITE_HOST" in
  *[!A-Za-z0-9.-]*|.*|-*)
    echo "Invalid site. Use a hostname such as example.atlassian.net (GITHUB also takes github.com/OWNER/REPO)." >&2
    exit 1 ;;
esac

if ! echo "$KEY" | grep -qE '^[A-Z][A-Z0-9]*-[0-9]+$'; then
  echo "Invalid key: \"$KEY\". Use an uppercase issue key such as TOOLS-7." >&2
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

SLUG="$(echo "$KEY" | tr '[:upper:]' '[:lower:]')-$CHANGE_NAME"
BRANCH_NAME="$PREFIX/$SLUG"
WORKTREE_PATH="$REPO_ROOT/.worktrees/$CHANGE_NAME"

# Prints the change's existing branch under a ref namespace: the requested prefix first,
# then any other prefix, then the legacy <KEY>/<change-name>.
find_branch() {
  ref="$1/$BRANCH_NAME"
  git -C "$REPO_ROOT" show-ref --verify -q "$ref" ||
    ref="$(git -C "$REPO_ROOT" for-each-ref --count=1 --format='%(refname)' "$1/*/$SLUG")"
  if [ -z "$ref" ]; then
    ref="$1/$KEY/$CHANGE_NAME"
    git -C "$REPO_ROOT" show-ref --verify -q "$ref" || return 1
  fi
  echo "${ref#"$1/"}"
}

# ── Find the branch ─────────────────────────────────────────────────────────

# EXISTING_REF stays empty when the branch has to be created.
EXISTING_REF=""
HAS_WORKTREE=""
if git -C "$REPO_ROOT" worktree list | grep -q "$WORKTREE_PATH"; then
  HAS_WORKTREE=1
  CURRENT_BRANCH="$(git -C "$WORKTREE_PATH" branch --show-current)"
  BRANCH_NAME="${CURRENT_BRANCH:-$BRANCH_NAME}"
elif FOUND="$(find_branch refs/heads)"; then
  BRANCH_NAME="$FOUND"
  EXISTING_REF="refs/heads/$FOUND"
else
  git -C "$REPO_ROOT" fetch -q --prune origin
  if FOUND="$(find_branch refs/remotes/origin)"; then
    BRANCH_NAME="$FOUND"
    EXISTING_REF="refs/remotes/origin/$FOUND"
  fi
fi

if [ "$TRACKER" = JIRA ] && [ -z "$SITE" ] &&
  ! { cat "$WORKTREE_PATH/openspec/changes/$CHANGE_NAME/.openspec.yaml" 2>/dev/null ||
      git -C "$REPO_ROOT" show "$EXISTING_REF:openspec/changes/$CHANGE_NAME/.openspec.yaml" 2>/dev/null; } |
    grep -qE '^x-tracker-site:'; then
  echo "A JIRA change needs a site, such as example.atlassian.net." >&2
  exit 1
fi

# ── Worktree setup ──────────────────────────────────────────────────────────

if [ -n "$HAS_WORKTREE" ]; then
  echo "Worktree already exists at $WORKTREE_PATH — skipping creation"
elif [ "$EXISTING_REF" = "refs/heads/$BRANCH_NAME" ]; then
  # Branch exists (e.g. after a crash or manual cleanup) — re-attach worktree
  echo "Branch $BRANCH_NAME exists — re-attaching worktree at $WORKTREE_PATH"
  git -C "$REPO_ROOT" worktree add "$WORKTREE_PATH" "$BRANCH_NAME"
elif [ -n "$EXISTING_REF" ]; then
  echo "Branch $BRANCH_NAME exists on origin — checking it out at $WORKTREE_PATH"
  git -C "$REPO_ROOT" worktree add --track "$WORKTREE_PATH" -b "$BRANCH_NAME" "origin/$BRANCH_NAME"
else
  # Fresh start: create branch + worktree
  echo "Creating worktree at $WORKTREE_PATH on branch $BRANCH_NAME"
  DEFAULT_BRANCH="$(git -C "$REPO_ROOT" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||')"
  DEFAULT_BRANCH="${DEFAULT_BRANCH:-main}"
  git -C "$REPO_ROOT" worktree add "$WORKTREE_PATH" -b "$BRANCH_NAME" "origin/$DEFAULT_BRANCH"
fi

echo "Working in worktree: $WORKTREE_PATH (branch: $BRANCH_NAME)"

# ── Initialize the change inside the worktree ───────────────────────────────

CHANGE_YAML="$WORKTREE_PATH/openspec/changes/$CHANGE_NAME/.openspec.yaml"
if [ -d "$WORKTREE_PATH/openspec/changes/$CHANGE_NAME" ]; then
  echo "Change $CHANGE_NAME already exists — skipping creation"
else
  (cd "$WORKTREE_PATH" && openspec new change "$CHANGE_NAME")
fi

# Insert a missing x- key; keep an existing value; report a differing one.
set_key() {
  [ -n "$2" ] || return 0
  current="$(grep -E "^$1:" "$CHANGE_YAML" | head -n 1 | sed "s/^$1:[[:space:]]*//")"
  if [ -z "$current" ]; then
    [ -z "$(tail -c1 "$CHANGE_YAML")" ] || echo >> "$CHANGE_YAML"
    printf '%s: %s\n' "$1" "$2" >> "$CHANGE_YAML"
  elif [ "$current" != "$2" ]; then
    echo "Keeping existing $1: $current (requested: $2)" >&2
  fi
}
set_key x-tracker-used "$TRACKER"
set_key x-tracker-key "$KEY"
set_key x-tracker-site "$SITE"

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
echo "Push the branch if it is not on origin yet (tracker automation starts on the first push):"
echo "  git push -u origin $BRANCH_NAME"
echo ""
echo "Create each artifact from the schema (they are not pre-copied):"
echo "  openspec status --change $CHANGE_NAME"
echo "  openspec instructions proposal --change $CHANGE_NAME --json"
