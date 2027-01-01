#!/usr/bin/env bash
set -euo pipefail
sign="$(cd "$(dirname "$0")/.." && pwd)/sign-desktop.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
umask 077
keygen() {
  gpui-updater-release keys generate-minisign --out "$1.key" 2>&1 |
    grep -oE 'RW[A-Za-z0-9+/]{54}' > "$1.pub"
}
keygen fixture
keygen other
MINISIGN_KEY=$(<fixture.key)
export MINISIGN_KEY
reject() {
  if "$@" >/dev/null 2>&1; then echo "Unexpected signing success" >&2; exit 1; fi
}
for app in skriv lytt; do
  v=1.2.3 channel=stable
  if [[ $app == lytt ]]; then v=1.2.3-rc.4 channel=beta; fi
  full="$app-full" partial="$app-partial" bogus="$app-bogus"
  mkdir "$full" "$partial" "$bogus"
  for suffix in windows-x86_64.exe windows-x86_64.zip linux-x86_64.tar.gz macos-arm64.dmg android-arm64.apk; do
    echo "$suffix" > "$full/$app-$v-$suffix"
  done
  reject env -u MINISIGN_KEY "$sign" "$app" "v$v" fixture.pub "$full"
  reject "$sign" "$app" "v$v" other.pub "$full"
  "$sign" "$app" "v$v" fixture.pub "$full"
  echo rebuilt > "$partial/$app-$v-macos-arm64.dmg"
  cp "$partial"/* "$bogus/"
  reject "$sign" "$app" "v$v" fixture.pub "$partial"
  "$sign" "$app" "v$v" fixture.pub "$partial" "$full"
  for dir in "$full" "$partial"; do
    python3 - "$dir" "$app" "$v" "$channel" <<'PY'
import json, sys
from pathlib import Path
folder, app, version, channel = sys.argv[1:]
root = Path(folder)
data = json.loads((root / "latest.json").read_text())
assert data["app_id"] == f"com.atlify.{app}" and data["channel"] == channel
assert data["version"] == version and data["tag"] == "v" + version
assets = data["assets"]
assert {a["os"] for a in assets} == {"linux", "macos", "windows"}
assert all(a["signature"] and a["signature_url"] == a["url"] + ".minisig" for a in assets)
assert all(a["url"].endswith(f"/v{version}/" + a["name"]) for a in assets)
assert len((root / "SHA256SUMS.txt").read_text().splitlines()) == 5
PY
  done
  echo changed >> "$full/$app-$v-windows-x86_64.exe"
  reject "$sign" "$app" "v$v" fixture.pub "$bogus" "$full"
  echo modified >> "$full/latest.json"
  reject minisign -Vm "$full/latest.json" -P "$(<fixture.pub)"
done
echo 'Signed desktop release tests passed.'
