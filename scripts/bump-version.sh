#!/usr/bin/env bash
# Atomically bump SemVer across a multi-platform Atlify product repo:
#   - Root Cargo.toml ([workspace.package] or [package] version)
#   - apps/android/gradle.properties (or android/gradle.properties): versionName + deterministic versionCode
#   - apps/ios/project.yml: MARKETING_VERSION + CURRENT_PROJECT_VERSION
#
# Usage:
#   ../standards/scripts/bump-version.sh 0.2.0

set -euo pipefail

VERSION="${1:-}"
if [[ ! "$VERSION" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)(-[0-9A-Za-z.-]+)?$ ]]; then
  echo "Usage: $0 <MAJOR.MINOR.PATCH[-prerelease]>" >&2
  exit 1
fi

MAJOR="${BASH_REMATCH[1]}"
MINOR="${BASH_REMATCH[2]}"
PATCH="${BASH_REMATCH[3]}"

if (( MAJOR > 2147 || MINOR > 999 || PATCH > 999 )); then
  echo "ERROR: SemVer exceeds deterministic Android versionCode bounds (max 2147.999.999)." >&2
  exit 1
fi

VERSION_CODE=$(( MAJOR * 1000000 + MINOR * 1000 + PATCH ))

python3 - "$VERSION" "$VERSION_CODE" <<'PY'
import pathlib, re, sys

ver, code = sys.argv[1], sys.argv[2]
updated = []

cargo = pathlib.Path("Cargo.toml")
if cargo.exists():
    text = cargo.read_text()
    new_text, n = re.subn(
        r'(?m)^(\[(?:workspace\.)?package\][^\[]*?^version\s*=\s*")([^"]+)(")',
        rf'\g<1>{ver}\g<3>',
        text,
        count=1,
        flags=re.DOTALL,
    )
    if n:
        cargo.write_text(new_text)
        updated.append(f"Cargo.toml -> {ver}")

for gp in [pathlib.Path("apps/android/gradle.properties"), pathlib.Path("android/gradle.properties"), pathlib.Path("gradle.properties")]:
    if gp.exists():
        text = gp.read_text()
        changed = False
        if re.search(r'(?m)^versionName=', text):
            text = re.sub(r'(?m)^versionName=.*$', f'versionName={ver}', text)
            changed = True
        if re.search(r'(?m)^versionCode=', text):
            text = re.sub(r'(?m)^versionCode=.*$', f'versionCode={code}', text)
            changed = True
        if changed:
            gp.write_text(text)
            updated.append(f"{gp} -> versionName={ver}, versionCode={code}")
            break

ios_proj = pathlib.Path("apps/ios/project.yml")
if ios_proj.exists():
    text = ios_proj.read_text()
    new_text = re.sub(r'(?m)^(\s*MARKETING_VERSION:\s*).*$', rf'\g<1>"{ver}"', text)
    new_text = re.sub(r'(?m)^(\s*CURRENT_PROJECT_VERSION:\s*).*$', rf'\g<1>"{code}"', new_text)
    if new_text != text:
        ios_proj.write_text(new_text)
        updated.append(f"apps/ios/project.yml -> {ver} ({code})")

if not updated:
    print("No versioned files updated. Ensure you run this from a product repository root.", file=sys.stderr)
    sys.exit(1)

print(f"Bumped to v{ver} (build/versionCode {code}):")
for item in updated:
    print(f"  - {item}")
PY
