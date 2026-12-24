# managed.sh — what bootstrap.sh manages downstream. Sourced by bootstrap.sh and update.sh.
# shellcheck shell=sh

MANIFEST="openspec/.openspec-shared-manifest"
# commands/opsx is listed, not commands: openspec-shared owns single files inside opsx.
MANAGED_DIRS=".codex/skills .claude/skills .claude/commands/opsx .gemini/skills
  .gemini/commands/opsx .agents/skills .devin/skills .agent/skills .agent/workflows
  .github/skills .github/prompts openspec/schemas"

# True only for a direct child of a managed directory, so that a bad manifest line
# can never name anything else.
is_managed_entry() {
  case "${1##*/}" in ''|.|..) return 1 ;; esac
  for managed in $MANAGED_DIRS; do
    if [ "${1%/*}" = "$managed" ] && [ ! -L "$managed" ]; then
      return 0
    fi
  done
  return 1
}
