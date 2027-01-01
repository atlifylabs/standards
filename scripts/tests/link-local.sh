#!/usr/bin/env bash
set -euo pipefail
link="$(cd "$(dirname "$0")/.." && pwd)/link-local.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
git init -q "$tmp/app"
mkdir -p "$tmp/sdk/crates/atlify-net" "$tmp/app/.cargo"
touch "$tmp/sdk/crates/atlify-net/Cargo.toml"
cd "$tmp/app"
file=.cargo/config.toml
printf '[build]\njobs = 2\n' > "$file"
cp "$file" "$tmp/original"
"$link" on
"$link" on
grep -F 'atlify-net = { path = "../sdk/crates/atlify-net" }' "$file"
"$link" off
cmp "$file" "$tmp/original"
git add -f "$file"
if "$link" on 2>/dev/null; then exit 1; fi
cmp "$file" "$tmp/original"
printf '# BEGIN atlifylabs-local-sdk\n[net]\noffline = true\n' >> "$file"
cp "$file" "$tmp/broken"
if "$link" off 2>/dev/null; then exit 1; fi
cmp "$file" "$tmp/broken"
