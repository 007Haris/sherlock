#!/usr/bin/env bash
# Sherlock: find the first bad commit with git bisect, then restore the repo.
# Usage: bisect.sh <good-ref> <bad-ref> <test-command...>
#   test-command exits 0 = good, 1-124/126-127 = bad, 125 = skip (can't test)
# Refuses to run with uncommitted changes. Always resets bisect and returns to the start ref.
set -uo pipefail
[ $# -lt 3 ] || [ "$1" = -h ] && { sed -n '2,5p' "$0"; [ "${1:-}" = -h ] && exit 0 || exit 2; }
good=$1 bad=$2; shift 2
git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo" >&2; exit 2; }
for r in "$good" "$bad"; do git rev-parse -q --verify "$r^{commit}" >/dev/null || { echo "unknown ref: $r" >&2; exit 2; }; done
[ -n "$(git status --porcelain --untracked-files=no)" ] && { echo "uncommitted changes: commit or stash first" >&2; exit 2; }
[ -f "$(git rev-parse --git-dir)/BISECT_LOG" ] && { echo "a bisect is already running: git bisect reset" >&2; exit 2; }

start=$(git symbolic-ref -q --short HEAD || git rev-parse HEAD)
trap 'git bisect reset >/dev/null 2>&1; git checkout -q "$start" 2>/dev/null' EXIT

# Sanity: good must pass and bad must fail, or the result means nothing.
git checkout -q "$good" && (bash -c "$*" >/dev/null 2>&1) || { echo "test fails on good ref $good: not a regression, or wrong test" >&2; exit 3; }
git checkout -q "$bad"  && ! (bash -c "$*" >/dev/null 2>&1) || { echo "test passes on bad ref $bad: can't reproduce" >&2; exit 3; }

git bisect start "$bad" "$good" >/dev/null
log=$(git bisect run bash -c "$*" 2>&1); rc=$?
first=$(git rev-parse -q --verify refs/bisect/bad)
if [ $rc -ne 0 ] || [ -z "$first" ] || grep -q 'only skipped commits' <<<"$log"; then
  echo "$log" | tail -15; echo "sherlock: bisect inconclusive (skipped commits?)" >&2; exit 1
fi
echo "first bad commit: $first"
git show --stat --format='%h %s%n%an, %ad%n' --date=short "$first"
