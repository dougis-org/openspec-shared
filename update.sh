#!/usr/bin/env sh
# update.sh — Update openspec-shared to the latest version and refresh all wired assets.
#
# Run from the root of the downstream repository:
#   sh .github/openspec-shared/update.sh
#
# This script:
#   1. Pulls the latest openspec-shared submodule commit from the remote
#   2. Stages the submodule bump and re-runs bootstrap to refresh all copied assets
#   3. Commits the bump and the refreshed copies (--no-commit to skip)
#
# Options:
#   --copy        Accepted for backward compatibility (bootstrap always copies)
#   --no-commit   Update the submodule and refresh copies, but do NOT create a git commit
#                 (the submodule bump is left staged)
#   -h|--help     Show this help text and exit
#

set -e

SUBMODULE_PATH=".github/openspec-shared"
COPY_FLAG=""
NO_COMMIT=false
MANIFEST="openspec/.openspec-shared-manifest"

# ── Argument parsing ────────────────────────────────────────────────────────

for arg in "$@"; do
  case "$arg" in
    --copy)       COPY_FLAG="--copy" ;;
    --no-commit)  NO_COMMIT=true ;;
    -h|--help)
      sed -n '2,/^set -e/p' "$0" | grep '^#' | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "error: unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

# ── Pre-flight checks ───────────────────────────────────────────────────────

if [ ! -d "$SUBMODULE_PATH" ]; then
  echo "error: '$SUBMODULE_PATH' not found." >&2
  echo "  This script must be run from the root of the downstream repository." >&2
  echo "  If the submodule hasn't been added yet, follow the setup in README.md." >&2
  exit 1
fi

# ── Step 1: Pull latest submodule commit ───────────────────────────────────

echo "==> Fetching latest openspec-shared from remote"
git submodule update --remote "$SUBMODULE_PATH"

# ── Step 2: Re-run bootstrap to refresh all wired assets ───────────────────

# Stage the bump first: bootstrap's `git submodule update` checks out the staged commit.
git add "$SUBMODULE_PATH"

# Read before bootstrap rewrites it, so that retired entries get committed as removals.
OLD_ENTRIES=$(cat "$MANIFEST" 2>/dev/null || true)

echo ""
echo "==> Refreshing wired assets via bootstrap"
# shellcheck disable=SC1090
sh "$SUBMODULE_PATH/bootstrap.sh" $COPY_FLAG

# ── Step 3: Commit the bump and the copies (unless --no-commit) ────────────

# Only paths bootstrap manages, so your other work is never swept into the commit.
commit_update() {
  set --
  while IFS= read -r path; do
    [ -n "$path" ] || continue
    if { [ -e "$path" ] && ! git check-ignore -q "$path"; } || [ -n "$(git ls-files -- "$path")" ]; then
      set -- "$@" "$path"
    fi
  done <<EOF_PATHS
$SUBMODULE_PATH
$MANIFEST
openspec/config.yaml
scripts/init-change.sh
$(printf '%s\n' "$OLD_ENTRIES" | tr -d '\r')
$(cat "$MANIFEST" 2>/dev/null || true)
EOF_PATHS

  git add -A -- "$@"
  if git diff --cached --quiet -- "$@"; then
    echo "==> Already up to date — no commit needed"
    return 0
  fi
  echo "==> Committing submodule bump and refreshed copies"
  git diff --cached --name-only --no-renames -z -- "$@" |
    git commit -q -m "chore: bump openspec-shared to latest and refresh copied assets" \
      --pathspec-from-file=- --pathspec-file-nul
  echo ""
  echo "    Commit created. Run 'git push' when ready to share."
}

echo ""
if $NO_COMMIT; then
  echo "==> Skipping commit (--no-commit)"
else
  commit_update
fi

# ── Done ────────────────────────────────────────────────────────────────────

echo ""
echo "Update complete."
if $NO_COMMIT; then
  echo "Nothing was committed (--no-commit). Stage the refreshed copies and commit if desired:"
  echo "  git add <refreshed paths>"
  echo "  git commit -m \"chore: bump openspec-shared to latest\""
  echo "  git push"
fi
