#!/usr/bin/env bash
set -euo pipefail

scan="$(cd "$(dirname "$0")/.." && pwd)/privacy-scan.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
git init -q "$tmp/repo"
cd "$tmp/repo"
reject() {
  if "$scan" "$@" > "$tmp/log" 2>&1; then
    echo "Unexpected success for $*" >&2
    exit 1
  fi
  if grep -F "$token" "$tmp/log" >/dev/null; then
    echo 'Secret printed to log' >&2
    exit 1
  fi
}
token="atlify_heim_$(printf '%016d' 42)"
reject "$tmp"
echo "$token" > README.md
git add README.md
echo safe > README.md
reject .
git add README.md
"$scan" .
drive=C
echo "${drive}:\\Users\\example\\private" > README.md
reject .
git restore --worktree README.md
touch local.properties
git add local.properties
reject .
git rm --cached -q local.properties
touch .env.production.local
git add -f .env.production.local
reject .
git rm --cached -q .env.production.local
mkdir -p .cargo
echo '# BEGIN atlifylabs-local-sdk' > .cargo/config.toml
git add -f .cargo/config.toml
reject .
git rm --cached -q .cargo/config.toml
printf '%s\n' "$token" > "$tmp/lib.so"
dd if=/dev/zero bs=1024 count=256 >> "$tmp/lib.so" 2>/dev/null
reject . --bin "$tmp/lib.so"
python3 -m zipfile -c "$tmp/app.apk" README.md
"$scan" . --bin "$tmp/app.apk"
python3 -m zipfile -c "$tmp/app.apk" README.md "$tmp/lib.so"
reject . --bin "$tmp/app.apk"
grep -q "possible secret or host home path in .*app.apk" "$tmp/log"
echo invalid > "$tmp/app.apk"
reject . --bin "$tmp/app.apk"
grep -q "could not scan .*app.apk" "$tmp/log"
"$scan" . --bin README.md

# Synthetic commits stay inside the disposable fixture. Use its local config
# even when the caller sets an explicit identity for production commits.
unset GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
git config user.name kongeskog
git config user.email 330192975+kongeskog@users.noreply.github.com
git commit -qm "clean"
"$scan" . --range HEAD
echo "$token" > secret
git add secret
git commit -qm "dirty intermediate revision"
git rm -q secret
git commit -qm "remove secret"
reject . --range HEAD~2..HEAD
reject . --range invalid-revision
git commit --allow-empty -qm "disallowed trailer" -m "Co-Authored-By: fixture"
reject . --range HEAD^..HEAD
git -c user.name=fixture commit --allow-empty -qm "unexpected identity"
reject . --range HEAD^..HEAD
git commit --allow-empty -qm "clean again"
"$scan" . --range HEAD^..HEAD
