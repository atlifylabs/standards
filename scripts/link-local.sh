#!/usr/bin/env bash
# Toggle local Cargo [patch] overrides to a sibling `../sdk` checkout for live cross-repo editing.
# Usage:
#   ../standards/scripts/link-local.sh on   [path/to/sdk]
#   ../standards/scripts/link-local.sh off
#   ../standards/scripts/link-local.sh status

set -euo pipefail

CMD="${1:-status}"
SDK_DIR="${2:-../sdk}"
CONFIG_FILE=".cargo/config.toml"
BEGIN_MARKER="# BEGIN atlifylabs-local-sdk"
END_MARKER="# END atlifylabs-local-sdk"

strip_block() {
  if [ -L "$CONFIG_FILE" ]; then
    echo "Refusing to change a symlinked Cargo configuration" >&2
    exit 1
  fi
  if [ -f "$CONFIG_FILE" ]; then
    # A stray marker must never discard the rest of a developer's config.
    if ! awk -v b="$BEGIN_MARKER" -v e="$END_MARKER" '
      $0 == b { if (begun++) exit 1 }
      $0 == e { if (!begun || ended++) exit 1 }
      END { if (begun != ended) exit 1 }
    ' "$CONFIG_FILE"; then
      echo "Unbalanced or repeated local SDK markers in $CONFIG_FILE" >&2
      exit 1
    fi
    if ! grep -Fxq "$BEGIN_MARKER" "$CONFIG_FILE"; then return; fi
    awk -v b="$BEGIN_MARKER" -v e="$END_MARKER" '
      $0 == b { skip=1; next }
      $0 == e { skip=0; next }
      !skip { print }
    ' "$CONFIG_FILE" > "${CONFIG_FILE}.tmp"
    mv "${CONFIG_FILE}.tmp" "$CONFIG_FILE"
    if ! grep -q '[^[:space:]]' "$CONFIG_FILE"; then
      rm -f "$CONFIG_FILE"
    fi
  fi
}

case "$CMD" in
  on)
    if [ ! -d "$SDK_DIR/crates" ]; then
      echo "ERROR: Could not find sibling SDK crates at: $SDK_DIR/crates" >&2
      exit 1
    fi
    if git ls-files --error-unmatch -- "$CONFIG_FILE" >/dev/null 2>&1; then
      echo "Refusing to add local SDK paths to a tracked Cargo configuration" >&2
      exit 1
    fi
    mkdir -p .cargo
    strip_block
    if [ -s "$CONFIG_FILE" ] && [ -n "$(tail -c1 "$CONFIG_FILE")" ]; then
      printf '\n' >> "$CONFIG_FILE"
    fi
    {
      echo "$BEGIN_MARKER"
      echo '[patch."https://github.com/atlifylabs/sdk"]'
      for crate_dir in "$SDK_DIR"/crates/*; do
        [ -f "$crate_dir/Cargo.toml" ] || continue
        crate_name="$(basename "$crate_dir")"
        echo "${crate_name} = { path = \"${crate_dir}\" }"
      done
      echo "$END_MARKER"
    } >> "$CONFIG_FILE"
    echo "Enabled local SDK overrides in $CONFIG_FILE -> $SDK_DIR/crates"
    echo "Remember: keep .cargo/config.toml gitignored and run 'link-local.sh off' before testing locked CI builds."
    ;;
  off)
    strip_block
    echo "Removed local SDK overrides from $CONFIG_FILE."
    ;;
  status)
    if [ -f "$CONFIG_FILE" ] && grep -qF "$BEGIN_MARKER" "$CONFIG_FILE"; then
      echo "Local SDK overrides: ENABLED ($CONFIG_FILE)"
      awk -v b="$BEGIN_MARKER" -v e="$END_MARKER" '
        $0 == b { show=1 }
        show { print }
        $0 == e { show=0 }
      ' "$CONFIG_FILE"
    else
      echo "Local SDK overrides: DISABLED"
    fi
    ;;
  *)
    echo "Usage: $0 {on [sdk-dir]|off|status}" >&2
    exit 1
    ;;
esac
