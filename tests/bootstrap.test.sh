#!/usr/bin/env sh
# Tests bootstrap.sh and update.sh against a throwaway downstream repo.
#   sh tests/bootstrap.test.sh

REPO=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FAILED=0

# The scripts only use git for submodule updates, which the fixture does not need.
mkdir -p "$TMP/bin"
printf '#!/bin/sh\nexit 0\n' > "$TMP/bin/git"
chmod +x "$TMP/bin/git"
REAL_PATH=$PATH
PATH="$TMP/bin:$PATH"

SUB=.github/openspec-shared
MANIFEST=openspec/.openspec-shared-manifest

check() { # check <description> <test args...>
  desc="$1"; shift
  if test "$@"; then echo "ok   $desc"; else echo "FAIL $desc"; FAILED=1; fi
}

new_downstream() {
  cd "$TMP" || exit 1
  rm -rf "$TMP/down"
  mkdir -p "$TMP/down/$SUB"
  cp -r "$REPO/." "$TMP/down/$SUB/"
  rm -rf "$TMP/down/$SUB/.git"
  cd "$TMP/down" || exit 1
}

put() { mkdir -p "$(dirname "$1")"; echo "${2:-local}" > "$1"; }

bootstrap() { sh "$SUB/bootstrap.sh" >/dev/null 2>&1; }

LOCAL_FILES=".claude/commands/review-pr.md .claude/skills/mine/SKILL.md
.gemini/commands/mine.toml .gemini/skills/mine/SKILL.md .codex/skills/mine/SKILL.md
.agents/skills/mine/SKILL.md .devin/skills/mine/SKILL.md .agent/skills/mine/SKILL.md
.claude/commands/opsx/mine.md .gemini/commands/opsx/mine.toml
.agent/workflows/mine.md .github/skills/mine/SKILL.md .github/prompts/review-pr.prompt.md
.github/prompts/includes/shared.md openspec/schemas/mine/schema.yaml scripts/mine.sh"

echo "# local files survive"
new_downstream
for f in $LOCAL_FILES; do put "$f"; done
bootstrap; check "bootstrap exits 0" $? -eq 0
for f in $LOCAL_FILES; do check "kept $f" -f "$f"; done
check "installed skill" -f .claude/skills/pr-reviewer/SKILL.md
check "installed command" -f .claude/commands/opsx/apply.md
check "installed prompt" -f .github/prompts/opsx-apply.prompt.md

echo "# update.sh keeps local files"
sh "$SUB/update.sh" --no-commit >/dev/null 2>&1; check "update exits 0" $? -eq 0
for f in $LOCAL_FILES; do check "kept $f" -f "$f"; done

echo "# shipped items are refreshed"
put .claude/skills/pr-reviewer/stale.md
put .github/prompts/opsx-apply.prompt.md edited
bootstrap
check "stale file inside a shipped skill removed" ! -e .claude/skills/pr-reviewer/stale.md
check "shipped prompt restored" "$(head -n 1 .github/prompts/opsx-apply.prompt.md)" != edited

echo "# a symlinked commands directory is converted without touching the submodule"
new_downstream
mkdir -p .claude
ln -s "../$SUB/.claude/commands" .claude/commands
bootstrap
check "commands symlink replaced" ! -L .claude/commands
check "submodule command intact" -f "$SUB/.claude/commands/opsx/apply.md"
check "command installed" -f .claude/commands/opsx/apply.md

echo "# retired openspec items are removed"
new_downstream
bootstrap
rm -rf "$SUB/skills/pr-reviewer" "$SUB/.github/prompts/opsx-apply.prompt.md" \
  "$SUB/.claude/commands/opsx/apply.md"
put .claude/commands/opsx/mine.md
put .github/prompts/review-pr.prompt.md
bootstrap
check "retired command removed" ! -e .claude/commands/opsx/apply.md
check "local command kept" -f .claude/commands/opsx/mine.md
check "retired skill removed" ! -e .codex/skills/pr-reviewer
check "retired prompt removed" ! -e .github/prompts/opsx-apply.prompt.md
check "local prompt kept" -f .github/prompts/review-pr.prompt.md
bootstrap; check "second run exits 0" $? -eq 0

echo "# manifest cannot reach outside managed directories"
put "$TMP/outside.txt"
put README.md
put .github/workflows/ci.yml
put .claude/skills/mine/SKILL.md
printf '%s\n' ../outside.txt README.md .github/workflows/ci.yml .claude/skills/.. \
  .claude/skills/. .claude/skills/mine/SKILL.md >> "$MANIFEST"
bootstrap; check "bootstrap exits 0" $? -eq 0
check "outside file kept" -f "$TMP/outside.txt"
check "README kept" -f README.md
check "workflow kept" -f .github/workflows/ci.yml
check "nested local skill kept" -f .claude/skills/mine/SKILL.md

echo "# symlinked installs are converted without touching the submodule"
new_downstream
mkdir -p .claude
ln -s "../$SUB/.claude/skills" .claude/skills
bootstrap
check "directory symlink replaced" ! -L .claude/skills
check "submodule source intact" -f "$SUB/.claude/skills/pr-reviewer/SKILL.md"
rm -rf .claude/skills/pr-reviewer
ln -s "../../$SUB/skills/pr-reviewer" .claude/skills/pr-reviewer
bootstrap
check "item symlink replaced" ! -L .claude/skills/pr-reviewer
check "submodule skill intact" -f "$SUB/skills/pr-reviewer/SKILL.md"

echo "# update.sh commits the refreshed copies"
PATH=$REAL_PATH
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 \
  GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid \
  GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid \
  GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=protocol.file.allow GIT_CONFIG_VALUE_0=always \
  GIT_CONFIG_KEY_1=init.defaultBranch GIT_CONFIG_VALUE_1=main

save() { git -C "$1" add -A && git -C "$1" commit -qm "$2"; }
committed() { git show --name-status --format= HEAD | grep -qE "^$1[[:space:]]+$2\$"; }

cd "$TMP" || exit 1
rm -rf down upstream
mkdir upstream down
cp -r "$REPO/." upstream/
rm -rf upstream/.git
git -C upstream init -q && save upstream v1

cd down || exit 1
git init -q
git submodule --quiet add "$TMP/upstream" "$SUB" >/dev/null 2>&1
echo .devin/ > .gitignore
bootstrap
put .claude/commands/opsx/mine.md
put .claude/skills/private/SKILL.md
save . setup

echo changed >> "$TMP/upstream/skills/openspec-review-code/SKILL.md"
rm -rf "$TMP/upstream/skills/pr-reviewer"
save "$TMP/upstream" v2
put notes.txt
put staged.txt; git add staged.txt
put .claude/skills/mine/SKILL.md
put .claude/skills/private/SKILL.md edited
# Manifest lines that git would expand, or that name files outside managed directories.
put unrelated.txt
git add unrelated.txt && git commit -qm unrelated -- unrelated.txt
echo edited > unrelated.txt
printf '%s\n' unrelated.txt . '.claude/skills/*' >> "$MANIFEST"

sh "$SUB/update.sh" >/dev/null 2>&1; check "update exits 0" $? -eq 0
committed M "$SUB"; check "submodule bump committed" $? -eq 0
committed M .codex/skills/openspec-review-code/SKILL.md; check "refreshed copy committed" $? -eq 0
committed D .codex/skills/pr-reviewer/SKILL.md; check "retired item removal committed" $? -eq 0
check "only untracked files of the user left" "$(git status --porcelain | tr '\n' ' ')" = " M .claude/skills/private/SKILL.md A  staged.txt  M unrelated.txt ?? .claude/skills/mine/ ?? notes.txt "
head_before=$(git rev-parse HEAD)
sh "$SUB/update.sh" >/dev/null 2>&1; check "no-op update exits 0" $? -eq 0
check "no-op update makes no commit" "$(git rev-parse HEAD)" = "$head_before"

check "tracked local command kept" -f .claude/commands/opsx/mine.md

echo "# update.sh --no-commit copies the new version"
echo newest >> "$TMP/upstream/skills/openspec-review-code/SKILL.md"
save "$TMP/upstream" v3
sh "$SUB/update.sh" --no-commit >/dev/null 2>&1; check "update exits 0" $? -eq 0
check "new content copied" "$(tail -n 1 .codex/skills/openspec-review-code/SKILL.md)" = newest
check "no commit made" "$(git rev-parse HEAD)" = "$head_before"

[ "$FAILED" -eq 0 ] && echo PASS || echo FAILED
exit "$FAILED"
