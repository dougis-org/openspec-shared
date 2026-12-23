#!/usr/bin/env sh
# bootstrap.sh — Wire openspec-shared assets into a downstream repository.
#
# Run from the root of the downstream repository after adding the submodule:
#   git submodule add https://github.com/dougis-org/openspec-shared .github/openspec-shared
#   sh .github/openspec-shared/bootstrap.sh
#
# Options:
#   --copy    Accepted for backward compatibility; bootstrap always copies (never symlinks)
#
# Supported agent surfaces: .agents/  .codex/  .claude/  .gemini/  .github/  .agent/  .devin/
#
# Assets are always copied, never symlinked: symlinks into a submodule break in git
# worktrees and on filesystems without symlink support.
#
# The script is idempotent: re-running it after a submodule bump refreshes all copies.
# Only the entries openspec-shared ships are replaced; your own files next to them are kept.
# Installed directory entries are recorded in openspec/.openspec-shared-manifest (commit it),
# so that entries later retired from openspec-shared are removed on the next run.

set -e

SUBMODULE_PATH=".github/openspec-shared"

# ── Argument parsing ────────────────────────────────────────────────────────

for arg in "$@"; do
  case "$arg" in
    --copy) ;; # no-op: bootstrap always copies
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
  echo "  Add the submodule first:" >&2
  echo "  git submodule add https://github.com/dougis-org/openspec-shared $SUBMODULE_PATH" >&2
  exit 1
fi

# ── Submodule initialisation / update ──────────────────────────────────────

echo "==> Initialising / updating submodule $SUBMODULE_PATH"
git submodule update --init "$SUBMODULE_PATH"

# ── Helper functions ────────────────────────────────────────────────────────

MANIFEST="openspec/.openspec-shared-manifest"
MANAGED_DIRS=".codex/skills .claude/skills .claude/commands .gemini/skills .gemini/commands
  .agents/skills .devin/skills .agent/skills .agent/workflows .github/skills .github/prompts
  openspec/schemas"
INSTALLED=$(mktemp)
trap 'rm -f "$INSTALLED"' EXIT

# replace <source> <destination> — overwrite one file or directory that openspec-shared owns.
replace() {
  if [ -L "$2" ] || [ -f "$2" ]; then
    rm -f "$2"
  elif [ -d "$2" ]; then
    rm -rf "$2"
  fi
  cp -r "$1" "$2"
}

# copy_asset <path_in_shared_repo> <destination_in_downstream>
#
# Copies a single file. Skips silently if the source does not exist.
copy_asset() {
  abs_src="$SUBMODULE_PATH/$1"
  [ -e "$abs_src" ] || return 0

  mkdir -p "$(dirname "$2")"
  echo "  copy  $2  <-  $abs_src"
  replace "$abs_src" "$2"
}

# copy_entries <dir_in_shared_repo> <directory_in_downstream>
#
# Replaces each shipped entry and leaves everything else in the directory alone.
copy_entries() {
  abs_src="$SUBMODULE_PATH/$1"
  [ -d "$abs_src" ] || return 0

  # A symlink here (older installs) would make the copies land in its target.
  if [ -L "$2" ] || [ -f "$2" ]; then
    rm -f "$2"
  fi
  mkdir -p "$2"
  echo "  copy  $2/*  <-  $abs_src"
  for entry in "$abs_src"/* "$abs_src"/.[!.]*; do
    [ -e "$entry" ] || continue
    replace "$entry" "$2/${entry##*/}"
    echo "$2/${entry##*/}" >> "$INSTALLED"
  done
}

# True only for a direct child of a managed directory, so that a bad manifest line
# can never delete anything else.
is_managed_entry() {
  case "${1##*/}" in ''|.|..) return 1 ;; esac
  for managed in $MANAGED_DIRS; do
    if [ "${1%/*}" = "$managed" ] && [ ! -L "$managed" ]; then
      return 0
    fi
  done
  return 1
}

# Removes entries a previous run installed that openspec-shared no longer ships.
remove_retired() {
  [ -f "$MANIFEST" ] || return 0
  while IFS= read -r path || [ -n "$path" ]; do
    path=$(printf '%s' "$path" | tr -d '\r')
    is_managed_entry "$path" || continue
    grep -qxF -e "$path" "$INSTALLED" && continue
    if [ -e "$path" ] || [ -L "$path" ]; then
      echo "  remove  $path  (retired from openspec-shared)"
      rm -rf "$path"
    fi
  done < "$MANIFEST"
}

# ── Asset wiring ────────────────────────────────────────────────────────────

echo "==> Wiring agent surfaces"

# .codex/
copy_entries "skills"                      ".codex/skills"

# .claude/ — prefer per-surface skills dir, fall back to generic skills/
copy_entries ".claude/skills"              ".claude/skills"
copy_entries ".claude/commands"            ".claude/commands"

# .gemini/ — prefer per-surface skills dir, fall back to generic skills/
copy_entries ".gemini/skills"              ".gemini/skills"
copy_entries ".gemini/commands"            ".gemini/commands"

# .agents/ — Antigravity IDE surface
copy_entries "skills"                      ".agents/skills"

# .devin/ — Devin CLI surface (skills live in place; no wrapper generation)
copy_entries "skills"                      ".devin/skills"

# .agent/ — Antigravity CLI surface (skills + workflows)
copy_entries ".agent/skills"               ".agent/skills"
copy_entries ".agent/workflows"            ".agent/workflows"

# .github/ — agent surfaces only; workflows are downstream-repo-owned
copy_entries ".github/skills"              ".github/skills"
copy_entries ".github/prompts"             ".github/prompts"

echo "==> Wiring openspec assets"

mkdir -p openspec
copy_entries "openspec/schemas"            "openspec/schemas"
copy_asset "openspec/config.yaml"        "openspec/config.yaml"

echo "==> Removing retired openspec items"
remove_retired
sort -u "$INSTALLED" > "$MANIFEST"

echo "==> Wiring scripts"

mkdir -p scripts
copy_asset "init-change.sh" "scripts/init-change.sh"

# ── Done ────────────────────────────────────────────────────────────────────

echo ""
echo "Bootstrap complete (copied assets)."
echo "Copies do not update automatically. To refresh after bumping the submodule:"
echo "  git submodule update --remote $SUBMODULE_PATH"
echo "  sh $SUBMODULE_PATH/bootstrap.sh"
