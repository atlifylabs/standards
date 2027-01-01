#!/usr/bin/env bash
# Usage: privacy-scan.sh [repo-dir] [--range base..tip] [--bin path/to/binary-or-apk ...]
# Print paths, never matched lines, secret values or personal identities.
set -euo pipefail
export LC_ALL=C

repo=
range=
artifacts=()
while (( $# )); do
  case "$1" in
    --range)
      if (( $# < 2 )) || [[ -z "$2" || "$2" == -* ]]; then
        echo 'ERROR: --range requires a Git revision or range' >&2
        exit 2
      fi
      range=$2
      shift ;;
    --bin)
      if (( $# < 2 )); then echo 'ERROR: --bin requires a path' >&2; exit 2; fi
      artifacts+=("$2")
      shift ;;
    -*) echo "ERROR: unknown option $1" >&2; exit 2 ;;
    *)
      if [[ -n "$repo" ]]; then echo 'ERROR: expected a single repository' >&2; exit 2; fi
      repo=$1 ;;
  esac
  shift
done
root=$(git -C "${repo:-.}" rev-parse --show-toplevel) || {
  echo 'FAIL: expected a Git working tree' >&2
  exit 1
}

secret='atlify_[a-z0-9_]+_[0-9a-fA-F]{16,}|AKIA[0-9A-Z]{16}|BEGIN ((RSA|EC|OPENSSH|ENCRYPTED) )?PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{50,}'
home='/(home|Users)/[a-zA-Z0-9._-]+/|[A-Za-z]:[\\/]+Users[\\/]+[^\\/]+[\\/]'
pattern="$secret|$home"
sensitive_file='(^|/)(keystore\.properties|local\.properties|\.env(\.(local|production|development|test|staging)(\.local)?)?|[^/]+\.(keystore|jks|pem|key|p12|pfx))$'
failed=0

scan_tree() {
  local status
  if git -C "$root" grep -lF -e '# BEGIN atlifylabs-local-sdk' "$@" -- .cargo/config.toml; then
    echo 'FAIL: remove the local SDK override before publishing' >&2
    failed=1
  else
    status=$?
    if (( status != 1 )); then echo 'FAIL: git grep failed' >&2; exit "$status"; fi
  fi
  if git -C "$root" grep -alE -e "$pattern" "$@" --; then
    echo 'FAIL: possible secret or host home path in the files above' >&2
    failed=1
  else
    status=$?
    if (( status != 1 )); then echo 'FAIL: git grep failed' >&2; exit "$status"; fi
  fi
}

echo '==> Checking tracked files, including documentation, workflows and native libraries'
scan_tree
# A clean working copy can hide a staged secret. Also check a dirty index
# against HEAD before a push, even when the working copy has been sanitized.
scan_tree --cached
if git -C "$root" rev-parse --verify --quiet HEAD >/dev/null; then
  if ! git -C "$root" diff --cached --quiet HEAD --; then scan_tree HEAD; fi
fi

files=$(git -C "$root" ls-files)
if grep -Ei "$sensitive_file" <<< "$files"; then
  echo 'FAIL: local credentials or configuration tracked' >&2
  failed=1
fi

# Validate the exact commits being introduced, including on a new topic
# branch without an upstream. CI passes the real PR range, excluding the
# synthetic merge commit created by the runner.
revisions=()
if [[ -n "$range" ]]; then
  revisions=("$range")
elif [[ "${GITHUB_ACTIONS:-}" != true ]] && git -C "$root" rev-parse --verify HEAD >/dev/null 2>&1; then
  if git -C "$root" rev-parse --quiet --verify '@{u}' >/dev/null; then
    revisions=('@{u}..HEAD')
  else
    revisions=(HEAD --not --remotes)
  fi
fi

if (( ${#revisions[@]} )); then
  expected='kongeskog <330192975+kongeskog@users.noreply.github.com>'
  # A clean tip can hide a secret introduced and removed within one push.
  # Check each outgoing tree independently, without exposing matching lines.
  commits=$(git -C "$root" rev-list "${revisions[@]}" --)
  while read -r commit; do
    [[ -n "$commit" ]] || continue
    scan_tree "$commit"
    names=$(git -C "$root" ls-tree -r --name-only "$commit")
    if grep -Ei "$sensitive_file" <<< "$names" >/dev/null; then
      echo "FAIL: local credentials or configuration tracked at $commit" >&2
      failed=1
    fi
  done <<< "$commits"
  identities=$(git -C "$root" log --format='%an <%ae>%n%cn <%ce>' "${revisions[@]}" --)
  if [[ -n "$identities" ]] && grep -Fvx "$expected" <<< "$identities" >/dev/null; then
    echo 'FAIL: unexpected author or committer identity' >&2
    failed=1
  fi
  messages=$(git -C "$root" log --format=%B "${revisions[@]}" --)
  if grep -Ei '^[[:space:]]*co-authored-by[[:space:]]*:' <<< "$messages" >/dev/null; then
    echo 'FAIL: co-author trailers are not permitted' >&2
    failed=1
  fi
  if grep -E "$pattern" <<< "$messages" >/dev/null; then
    echo 'FAIL: possible secret or host home path in commit messages' >&2
    failed=1
  fi
fi

read_artifact() {
  case "$1" in
    *.apk|*.zip|*.aab)
      # Stream individual entries. A missing unzip utility must not make
      # every APK look corrupt on minimal development installations.
      python3 - "$1" <<'PYZIP'
import shutil
import sys
import zipfile

try:
    with zipfile.ZipFile(sys.argv[1]) as archive:
        for entry in archive.infolist():
            if not entry.is_dir():
                with archive.open(entry) as source:
                    shutil.copyfileobj(source, sys.stdout.buffer)
except Exception:
    sys.exit(1)
PYZIP
      ;;
    *) cat -- "$1" ;;
  esac
}

for bin in "${artifacts[@]}"; do
  if [[ ! -f "$bin" || ! -s "$bin" ]]; then
    echo "FAIL: missing or empty artifact: $bin" >&2
    failed=1
    continue
  fi
  echo "==> Checking artifact: $bin"
  # Drain the producer even on an early match (grep -q and pipefail can
  # otherwise turn SIGPIPE into a false pass). Fail closed on read errors.
  if read_artifact "$bin" | grep -aE "$pattern" >/dev/null; then
    echo "FAIL: possible secret or host home path in $bin" >&2
    failed=1
  else
    status=("${PIPESTATUS[@]}")
    if (( status[0] != 0 || status[1] != 1 )); then
      echo "FAIL: could not scan $bin" >&2
      failed=1
    fi
  fi
done

if (( failed )); then echo 'Privacy scan FAILED.' >&2; exit 1; fi
echo 'Privacy scan PASSED.'
