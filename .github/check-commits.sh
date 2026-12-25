#!/bin/bash
# Fails if any given commit holds a file that .gitignore blocks, or a personal
# email. Checks each commit, because a file deleted later stays in history.
# Usage: check-commits.sh <git log revision arguments>
set -o pipefail
fail=0

names=$(git -c core.quotePath=false log --format= --name-only -m "$@" | sort -u) || exit 1
if [ -n "$names" ]; then
  blocked=$(git check-ignore --no-index --stdin <<<"$names")
  case $? in
    0) while IFS= read -r name; do echo "blocked file: $name"; done <<<"$blocked"; fail=1 ;;
    1) ;;
    *) echo "could not check file names"; exit 1 ;;
  esac
fi

# Print the commit, not the address: CI logs are public.
people=$(git log --format='%h %ae%n%h %ce' "$@") || exit 1
while read -r commit email; do
  case "$email" in
    *@users.noreply.github.com | noreply@github.com) ;;
    *) [ -z "$commit" ] || { echo "personal email on commit: $commit"; fail=1; } ;;
  esac
done <<<"$(sort -u <<<"$people")"

exit $fail
