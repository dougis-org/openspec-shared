#!/usr/bin/env sh
# Tests init-change.sh in a throwaway repo with a stubbed openspec CLI.
#   sh tests/init-change.test.sh

REPO=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FAILED=0

mkdir -p "$TMP/bin"
cat > "$TMP/bin/openspec" <<'STUB'
#!/bin/sh
mkdir -p "openspec/changes/$3" && echo "schema: test" > "openspec/changes/$3/.openspec.yaml"
STUB
chmod +x "$TMP/bin/openspec"
PATH="$TMP/bin:$PATH"

check() { # check <description> <command...>
  desc="$1"; shift
  if "$@"; then echo "ok   $desc"; else echo "FAIL $desc"; FAILED=1; fi
}
fails() { ! "$@"; }

git init -q --bare "$TMP/origin.git"
git clone -q "$TMP/origin.git" "$TMP/work" 2>/dev/null
cd "$TMP/work" || exit 1
cp "$REPO/init-change.sh" .
git -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m base
git push -q origin HEAD:main
git remote set-head origin main

init() { sh ./init-change.sh "$@" >"$TMP/out" 2>&1; }
yaml() { echo ".worktrees/$1/openspec/changes/$1/.openspec.yaml"; }

check "JIRA without a site fails" fails init add-a JIRA TOOLS-1
check "and creates no worktree" test ! -e .worktrees/add-a
check "JIRA with a site succeeds" init add-a JIRA TOOLS-1 example.atlassian.net
check "site recorded" grep -qx 'x-tracker-site: example.atlassian.net' "$(yaml add-a)"
check "prints the push command" grep -q 'git push -u origin TOOLS-1/add-a' "$TMP/out"
check "re-run without the recorded site succeeds" init add-a JIRA TOOLS-1
git -C .worktrees/add-a switch -q -c other-branch
check "existing worktree on another branch succeeds" init add-a JIRA TOOLS-1
check "and prints that branch in the push command" grep -q 'git push -u origin other-branch' "$TMP/out"
init add-f JIRA TOOLS-6 example.atlassian.net
git -C .worktrees/add-f add -A
git -C .worktrees/add-f -c user.name=t -c user.email=t@example.com commit -q -m change
git worktree remove .worktrees/add-f
check "reattaching a branch that records the site succeeds" init add-f JIRA TOOLS-6
check "and keeps the site" grep -qx 'x-tracker-site: example.atlassian.net' "$(yaml add-f)"
check "GitHub repository site accepted" init add-b GITHUB GH-2 github.com/owner/repo
check "repository site recorded" grep -qx 'x-tracker-site: github.com/owner/repo' "$(yaml add-b)"
check "LINEAR needs no site" init add-c LINEAR ENG-3
check "path site rejected for JIRA" fails init add-d JIRA TOOLS-4 github.com/owner/repo
check "extra path segment rejected" fails init add-e GITHUB GH-5 github.com/a/b/c

exit $FAILED
