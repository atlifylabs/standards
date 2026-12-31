#!/usr/bin/env bash
# Scan a Git repository (and optional built binaries/APKs) for secrets, tokens,
# leaked local host home paths, and unexpected commit author/committer identities.
#
# Usage:
#   ../standards/scripts/privacy-scan.sh [repo-dir] [--bin path/to/binary-or-apk ...]

set -euo pipefail

REPO_DIR="."
BINARIES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --bin)
      shift
      [ $# -gt 0 ] || { echo "ERROR: --bin requires a path" >&2; exit 1; }
      BINARIES+=("$1")
      ;;
    *)
      REPO_DIR="$1"
      ;;
  esac
  shift
done

FAIL=0
SECRET_RE='atlify_(metrics|skriv|tavle|lytt|chess|hc|app|board)_[0-9a-f]{16,}|AKIA[0-9A-Z]{16}|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY'
HOME_RE='/home/[a-zA-Z0-9._-]+/|/Users/[a-zA-Z0-9._-]+/'

if [ -d "$REPO_DIR/.git" ]; then
  echo "==> Checking git authors in $REPO_DIR"
  git -C "$REPO_DIR" log --all --format='%an <%ae> | %cn <%ce>' 2>/dev/null | sort -u || true

  echo "==> Scanning tracked files for secrets & private keys"
  if git -C "$REPO_DIR" grep -nI -E "$SECRET_RE"; then
    echo "FAIL: Potential secret or private key detected in tracked files!" >&2
    FAIL=1
  fi

  echo "==> Scanning tracked source/config files for host home paths"
  if git -C "$REPO_DIR" grep -nI -E "$HOME_RE" -- ':!*.md' ':!.github/**' ':!scripts/privacy-scan.sh'; then
    echo "FAIL: Hardcoded host home path detected in tracked files!" >&2
    FAIL=1
  fi
fi

for bin in "${BINARIES[@]}"; do
  [ -f "$bin" ] || { echo "FAIL: Binary not found: $bin" >&2; FAIL=1; continue; }
  echo "==> Scanning artifact: $bin"
  if [[ "$bin" == *.apk || "$bin" == *.zip ]]; then
    SCAN_OUT="$(unzip -p "$bin" | strings || true)"
  else
    SCAN_OUT="$(strings "$bin" || true)"
  fi
  if printf '%s\n' "$SCAN_OUT" | grep -qE "$HOME_RE"; then
    echo "FAIL: Host home path leaked inside artifact: $bin" >&2
    FAIL=1
  fi
  if printf '%s\n' "$SCAN_OUT" | grep -qE "$SECRET_RE"; then
    echo "FAIL: Potential secret/token leaked inside artifact: $bin" >&2
    FAIL=1
  fi
done

if [ "$FAIL" -ne 0 ]; then
  echo "Privacy scan FAILED." >&2
  exit 1
fi

echo "Privacy scan PASSED."
