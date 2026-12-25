#!/bin/bash
# Tests check-commits.sh and the pre-push hook in throwaway repositories.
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

new_repo; git config core.ignoreCase false; commit_file mobile/Scan.PDF
expect_blocked "uppercase extension on Linux" "blocked file: mobile/Scan.PDF"

new_repo; commit_file mobile/old.docx; git tag -f base >/dev/null; git rm -q mobile/old.docx; git commit -q -m remove
expect_clean "removing a blocked file that is already public"

new_repo; run_check no-such-revision
[ "$code" != 0 ] || fail "unknown revision"
pass "unknown revision"

# The hook. The word list is made up, and phone numbers are split so that this
# file does not trip the real hook.
new_push_repo() {
  new_repo
  git init -q --bare "$repo.git"
  git remote add origin "$repo.git"
  git push -q origin main && git fetch -q origin
  cat > "$repo.words" <<'WORDS'
testname
(^|[^a-z])zed([^a-z]|$)
(^|[^0-9])(\+?254|0)[ -]?[17][0-9]{2}[ -]?[0-9]{3}[ -]?[0-9]{3}([^0-9]|$)
WORDS
  git config core.hooksPath "$here/hooks"
  git config evo.privateTerms "$repo.words"
}

expect_push() {
  want=$1; label=$2; shift 2
  if out=$(git push origin "$@" 2>&1); then got=allowed; else got=blocked; fi
  [ "$got" = "$want" ] || fail "$label"
  # A push that fails for another reason must not count as a block.
  if [ "$want" = blocked ]; then case "$out" in *"Push blocked"*) ;; *) fail "$label" ;; esac; fi
  pass "$label"
}

try_text() { new_push_repo; commit_file "${4:-mobile/a.ts}" "$3"; expect_push "$1" "$2" main; }

try_text blocked "name inside a longer word" 'const testnamePhone = 1'
try_text blocked "short name before an underscore" 'zed_m'
try_text allowed "short name inside another word" 'zedland'
try_text allowed "migration timestamp" '20270110080000_events.sql'
try_text blocked "phone number with spaces" '+254 712 ''345 678'
try_text blocked "phone number with dashes" '0712-''345-678'
try_text allowed "lockfile hash" '      "integrity": "sha512-testname",' mobile/package-lock.json

new_push_repo; commit_file mobile/a.ts x "thanks testname"
expect_push blocked "name in a commit message" main

new_push_repo; git config user.name "Testname Person"; commit_file mobile/a.ts
expect_push blocked "name as commit author" main

new_push_repo; commit_file mobile/a.ts
expect_push blocked "name in a branch name" main:testname/login

new_push_repo; git switch -q -c side; commit_file mobile/a.docx; git switch -q main
expect_push blocked "blocked file on another branch" side

new_push_repo; commit_file mobile/a.ts; git config --unset evo.privateTerms
expect_push blocked "word list not configured" main

new_push_repo; commit_file mobile/a.ts; rm "$repo.words"
expect_push blocked "word list missing" main

new_push_repo; commit_file mobile/a.ts; echo >> "$repo.words"
expect_push blocked "word list with a blank line" main

new_push_repo; commit_file mobile/a.ts testname; printf 'testname\r\n' > "$repo.words"
expect_push blocked "word list with Windows line endings" main

new_push_repo; commit_file mobile/a.ts testname; echo 'testname ' > "$repo.words"
expect_push blocked "word list with trailing spaces" main

new_push_repo; git push -q origin main:old
expect_push allowed "deleting a remote branch" --delete old

echo "$count checks passed"
