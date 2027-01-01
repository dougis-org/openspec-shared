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

check "JIRA without a site fails" fails init add-a JIRA TOOLS-1 devin
check "and creates no worktree" test ! -e .worktrees/add-a
check "JIRA with a site succeeds" init add-a JIRA TOOLS-1 devin example.atlassian.net
check "site recorded" grep -qx 'x-tracker-site: example.atlassian.net' "$(yaml add-a)"
check "prints the push command" grep -q 'git push -u origin devin/tools-1-add-a' "$TMP/out"
check "re-run without the recorded site succeeds" init add-a JIRA TOOLS-1 devin
git -C .worktrees/add-a switch -q -c other-branch
check "existing worktree on another branch succeeds" init add-a JIRA TOOLS-1 devin
check "and stays on that branch" test "$(git -C .worktrees/add-a branch --show-current)" = other-branch
check "and reports that branch in the summary" grep -qx '  Branch:   other-branch' "$TMP/out"
check "and prints that branch in the push command" grep -q 'git push -u origin other-branch' "$TMP/out"
init add-f JIRA TOOLS-6 devin example.atlassian.net
git -C .worktrees/add-f add -A
git -C .worktrees/add-f -c user.name=t -c user.email=t@example.com commit -q -m change
git worktree remove .worktrees/add-f
check "reattaching a branch that records the site succeeds" init add-f JIRA TOOLS-6 devin
check "and keeps the site" grep -qx 'x-tracker-site: example.atlassian.net' "$(yaml add-f)"
check "GitHub repository site accepted" init add-b GITHUB GH-2 devin github.com/owner/repo
check "repository site recorded" grep -qx 'x-tracker-site: github.com/owner/repo' "$(yaml add-b)"
check "LINEAR needs no site" init add-c LINEAR ENG-3 devin
check "path site rejected for JIRA" fails init add-d JIRA TOOLS-4 devin github.com/owner/repo
check "extra path segment rejected" fails init add-e GITHUB GH-5 devin github.com/a/b/c

branch() { git -C ".worktrees/$1" branch --show-current; }
on() { [ "$(branch "$1")" = "$2" ]; }
commit() { git -c user.name=t -c user.email=t@example.com "$@"; }

n=10
for p in cc oc ag devin codex copilot; do
  n=$((n + 1))
  init "new-$p" LINEAR "ENG-$n" "$p"
  check "$p branch uses the lowercase key" on "new-$p" "$p/eng-$n-new-$p"
done
check "and the recorded key stays uppercase" grep -qx 'x-tracker-key: ENG-11' "$(yaml new-cc)"
check "missing prefix fails" fails init add-g LINEAR ENG-20
check "unknown prefix fails" fails init add-g LINEAR ENG-20 cursor
check "two prefixes in one argument fail" fails init add-g LINEAR ENG-20 "cc oc"
check "and creates no worktree" test ! -e .worktrees/add-g

git branch -q cc/eng-21-local-other origin/main
git branch -q ENG-22/local-legacy origin/main
init local-other LINEAR ENG-21 devin
check "another harness's local branch is reused" on local-other cc/eng-21-local-other
init local-legacy LINEAR ENG-22 devin
check "a legacy local branch is reused" on local-legacy ENG-22/local-legacy
check "no second branch is created" fails git show-ref -q --verify refs/heads/devin/eng-21-local-other

git push -q origin origin/main:refs/heads/oc/eng-23-remote-other origin/main:refs/heads/ENG-24/remote-legacy
git update-ref -d refs/remotes/origin/oc/eng-23-remote-other
init remote-other LINEAR ENG-23 devin
check "another harness's remote branch is reused" on remote-other oc/eng-23-remote-other
init remote-legacy LINEAR ENG-24 devin
check "a legacy remote branch is reused" on remote-legacy ENG-24/remote-legacy

git branch -q cc/eng-25-both origin/main
git branch -q devin/eng-25-both origin/main
init both LINEAR ENG-25 devin
check "the requested prefix wins over another" on both devin/eng-25-both

init add-h JIRA TOOLS-30 cc example.atlassian.net
git -C .worktrees/add-h add -A
commit -C .worktrees/add-h commit -q -m change
git -C .worktrees/add-h push -q -u origin HEAD
git worktree remove .worktrees/add-h
git branch -q -D cc/tools-30-add-h
check "a remote branch that records the site needs none" init add-h JIRA TOOLS-30 devin
check "and is the branch used" on add-h cc/tools-30-add-h

git branch -q feature/eng-26-any-local origin/main
init any-local LINEAR ENG-26 devin
check "a local branch with any other prefix is reused" on any-local feature/eng-26-any-local
git push -q origin origin/main:refs/heads/someone/eng-27-any-remote
git update-ref -d refs/remotes/origin/someone/eng-27-any-remote
init any-remote LINEAR ENG-27 devin
check "a remote branch with any other prefix is reused" on any-remote someone/eng-27-any-remote
git branch -q cc/eng-280-near origin/main
git branch -q cc/eng-28-near-miss origin/main
init near LINEAR ENG-28 devin
check "a different key or change name is not reused" on near devin/eng-28-near

exit $FAILED
