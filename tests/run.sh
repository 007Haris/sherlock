#!/usr/bin/env bash
# Self-test: builds a repo with a known breaking commit and checks bisect.sh finds it.
set -u
b="$(cd "$(dirname "$0")/.." && pwd)/scripts/bisect.sh"
fail=0; t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
ok(){ echo "ok   $1"; }; no(){ echo "FAIL $1"; fail=1; }
cd "$t" && git init -q -b main
c(){ echo "$2" > v; git add v; git -c user.name=T -c user.email=t@t commit -q --allow-empty -m "$1"; }
c c1 1; git tag good; c c2 1; c c3 1; c "break it" 0; bad=$(git rev-parse HEAD); c c5 0; c c6 0
out=$("$b" good main 'grep -q 1 v'); [ $? -eq 0 ] && ok exit0 || no exit0
grep -q "first bad commit: $bad" <<<"$out" && ok finds-commit || no finds-commit
[ "$(git symbolic-ref --short HEAD)" = main ] && ok restored-branch || no restored-branch
[ -f .git/BISECT_LOG ] && no bisect-left-running || ok bisect-reset
"$b" main main 'grep -q 1 v' 2>/dev/null; [ $? -eq 3 ] && ok good-must-pass || no good-must-pass
"$b" good good 'grep -q 1 v' 2>/dev/null; [ $? -eq 3 ] && ok bad-must-fail || no bad-must-fail
echo x > v; "$b" good main 'grep -q 1 v' 2>/dev/null; [ $? -eq 2 ] && ok dirty-refused || no dirty-refused; git checkout -q v
"$b" nope main true 2>/dev/null; [ $? -eq 2 ] && ok bad-ref || no bad-ref
"$b" good 2>/dev/null; [ $? -eq 2 ] && ok usage || no usage
exit $fail
