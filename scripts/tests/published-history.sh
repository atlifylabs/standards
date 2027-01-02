#!/usr/bin/env bash
# Simulate a stale tracking branch using only disposable local Git objects.
set -euo pipefail
check="$(cd "$(dirname "$0")/.." && pwd)/check-workspace.py"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
git init -q -b main "$tmp"
cd "$tmp"
git config user.name kongeskog
git config user.email 330192975+kongeskog@users.noreply.github.com
git remote add origin .
git commit -q --allow-empty -m "clean"
git update-ref refs/remotes/origin/main HEAD
git tag -a v1.0.0 -m "release"
git tag v1
audit() {
  python3 -B - "$check" "$1" <<'PY'
from pathlib import Path
import runpy, sys
check = runpy.run_path(sys.argv[1])
try:
    result = check["history"](Path.cwd(), published=sys.argv[2] == "published")
except ValueError as error:
    print(error)
    sys.exit(1)
sys.exit(bool(result))
PY
}
reject() {
  if audit published >"$tmp/result" 2>&1; then
    echo "Unexpected published history success" >&2
    exit 1
  fi
  grep -F "$1" "$tmp/result" >/dev/null
}
audit published
git -c user.name=fixture tag -a bad -m "foreign tagger"
reject "published tag requires identity review"
git tag -d bad >/dev/null
git tag -a credit -m "release" -m "Co-Authored-By: fixture"
reject "published tag requires identity review"
git tag -d credit >/dev/null
git switch -qc side
git -c user.name=fixture commit --allow-empty -qm "unexpected committer"
git commit --allow-empty -qm "unapproved credit" -m "co-authored-by: fixture"
git tag side-tip
git switch -q main
audit offline
reject "2 distinct commits, 1 identity mismatches, 1 co-author lines"
# Only the lightweight tag now reaches the unexpected commits.
git update-ref -d refs/heads/side
reject "2 distinct commits, 1 identity mismatches, 1 co-author lines"
git tag -d side-tip >/dev/null
audit published

# A private preview can start on a topic branch without main. Neither
# audit may silently fall back to the current working tree.
git branch -m preview
git update-ref -d refs/remotes/origin/main
if audit offline >"$tmp/result" 2>&1; then
    echo "Offline audit accepted a missing remote default" >&2
    exit 1
fi
git update-ref refs/remotes/origin/preview HEAD
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/preview
audit offline
audit published
