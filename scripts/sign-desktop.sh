#!/usr/bin/env bash
# Usage: sign-desktop.sh <skriv|lytt> <tag> <public-key-file> <artifacts-dir> [prior-dir]
# The optional prior directory contains signed checksums and unchanged downloads
# from this exact tag. Neither prior downloads nor new installers are executed.
set -euo pipefail
fail() { printf '%s\n' "$*" >&2; exit 1; }
app=$1 tag=$2 public=$(<"$3") out=$(realpath "$4")
case "$app" in skriv|lytt) ;; *) fail "Unknown application" ;; esac
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || fail "Invalid tag"
: "${MINISIGN_KEY:?Signing key required}"
version=${tag#v}
channel=stable
if [[ "$version" == *-* ]]; then channel=beta; fi
base="https://github.com/atlifylabs/$app"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/desktop"
stem="$app-$version"
desktop=("$stem-windows-x86_64.exe" "$stem-macos-arm64.dmg" "$stem-linux-x86_64.tar.gz")
binaries=("${desktop[@]}" "$stem-windows-x86_64.zip" "$stem-android-arm64.apk")
shopt -s nullglob dotglob
incoming=("$out"/*)
(( ${#incoming[@]} > 0 )) || fail "No build artifacts"
for path in "${incoming[@]}"; do
  [[ -f "$path" && ! -L "$path" && -s "$path" ]] || fail "Empty or unsafe artifact"
  allowed=false
  for expected in "${binaries[@]}"; do
    if [[ "$path" == "$out/$expected" ]]; then allowed=true; break; fi
  done
  "$allowed" || fail "Unexpected build artifact"
done

# Only carry forward exact bytes authenticated by the same application's key.
if (( ${#incoming[@]} < ${#binaries[@]} )); then
  prior=${5:?A partial rebuild requires a signed release of the same version}
  sums="$prior/SHA256SUMS.txt"
  comment=$(minisign -Vm "$sums" -P "$public" -Q)
  [[ "$comment" == *$'\tfile:SHA256SUMS.txt\tversion:'"$version"$'\t'* ]] \
    || fail "The signed checksums belong to another version"
fi
for file in "${binaries[@]}"; do
  src="$out/$file"
  if [[ ! -f "$src" ]]; then
    src="$prior/$file"
    [[ -s "$src" && -f "$src" && ! -L "$src" ]] || fail "Missing $file"
    digest=$(sha256sum < "$src")
    grep -Fxq "${digest%% *}  $file" "$sums" || fail "Unverified $file"
  fi
  cp "$src" "$tmp/$file"
done

sign() {
  gpui-updater-release sign minisign --key-env MINISIGN_KEY \
    --public-key "$public" --version "$version" "$@"
  for file in "$@"; do
    minisign -Vm "$file" -P "$public" -q
  done
}
cd "$tmp"
sha256sum "${binaries[@]}" > SHA256SUMS.txt
sign "${desktop[@]}" SHA256SUMS.txt
for file in "${desktop[@]}"; do
  cp "$file" "$file.minisig" desktop/
done
gpui-updater-release manifest --base-url "$base" --download-base "$base/releases/download/$tag" \
  --tag "$tag" --app-id "com.atlify.$app" --channel "$channel" --expires-days 180 \
  --release-url "$base/releases/tag/$tag" --signatures required --signature-style both \
  --require windows/x86_64 --require linux/x86_64 --require macos/arm64 \
  --strict --dist desktop --out latest.json
sign latest.json
cp ./*.minisig latest.json SHA256SUMS.txt "$out/"
