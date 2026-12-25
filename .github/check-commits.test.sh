#!/bin/bash
# Tests check-commits.sh in throwaway repositories.
here=$(cd "$(dirname "$0")" && pwd)
root=$(dirname "$here")
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
safe=dev@users.noreply.github.com
count=0

fail() { echo "FAIL: $1"; echo "$out"; exit 1; }
pass() { echo "ok: $1"; count=$((count + 1)); }

# A fresh repository with one clean commit, tagged "base".
new_repo() {
  repo=$(mktemp -d "$tmp/repo.XXXXXX") || exit 1
  cd "$repo" || exit 1
  git init -q -b main
  git config user.name Dev
  git config user.email "$safe"
  git config commit.gpgsign false
  mkdir -p .github mobile/assets
  cp "$root/.gitignore" .
  cp "$here/check-commits.sh" .github/ 2>/dev/null
  git add . && git commit -q -m base && git tag base
}

commit_file() { mkdir -p "$(dirname "$1")"; echo "${2:-x}" > "$1"; git add -f "$1"; git commit -q -m "${3:-change}"; }

run_check() { out=$(bash .github/check-commits.sh "$@" 2>&1); code=$?; }
expect_clean() { run_check base..HEAD; [ "$code" = 0 ] || fail "$1"; pass "$1"; }
expect_blocked() {
  run_check base..HEAD
  [ "$code" = 1 ] || fail "$1"
  case "$out" in *"$2"*) pass "$1" ;; *) fail "$1" ;; esac
}

new_repo; commit_file mobile/ok.ts
expect_clean "ordinary file"

new_repo; commit_file "mobile/a b.docx"; git rm -q "mobile/a b.docx"; git commit -q -m remove
expect_blocked "file added then deleted" "blocked file: mobile/a b.docx"

new_repo; commit_file docs/plan.md
expect_blocked "file in a folder that is not listed" "blocked file: docs/plan.md"

new_repo; commit_file mobile/assets/team.JPG
expect_blocked "phone photo" "blocked file: mobile/assets/team.JPG"

new_repo; commit_file mobile/assets/icon.png
expect_clean "PNG image"

new_repo; git config user.email me@example.com; commit_file mobile/ok.ts
expect_blocked "personal email" "personal email on commit: $(git rev-parse --short HEAD)"
case "$out" in *me@example.com*) fail "address stays out of the log" ;; *) pass "address stays out of the log" ;; esac

new_repo; export GIT_COMMITTER_EMAIL=noreply@github.com; commit_file mobile/ok.ts; unset GIT_COMMITTER_EMAIL
expect_clean "commit made on GitHub"

new_repo; run_check no-such-revision
[ "$code" != 0 ] || fail "unknown revision"
pass "unknown revision"

echo "$count checks passed"
