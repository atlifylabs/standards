#!/usr/bin/env bash
# Run in a product checkout. Validate all version fields before changing any.
set -euo pipefail
exec python3 - "$@" <<'PY'
import argparse
from pathlib import Path
import re

parser = argparse.ArgumentParser(description="Set Atlify product versions")
parser.add_argument("version")
parser.add_argument("--dry-run", action="store_true")
args = parser.parse_args()
version = args.version
match = re.fullmatch(r"(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?", version)
if not match:
    parser.error("expected MAJOR.MINOR.PATCH with an optional prerelease suffix")
major, minor, patch = map(int, match.groups())
code = major * 1_000_000 + minor * 1_000 + patch
if minor > 999 or patch > 999 or not 0 < code <= 2_147_483_647:
    parser.error("expected minor and patch <= 999 and a positive signed 32-bit build number")

edits = {}


def update(path, pattern, value):
    text = edits[path] if path in edits else path.read_text()
    changed, count = re.subn(pattern, lambda m: m[1] + str(value) + m[2], text, flags=re.M)
    if count != 1:
        parser.error(f"expected one version field in {path}, found {count}")
    edits[path] = changed


cargo = Path("Cargo.toml")
if cargo.exists():
    update(cargo, r'(^\[(?:workspace\.)?package\][^\[]*?^version\s*=\s*")[^"]+(")', version)

# The Windows shell reads both the numeric version and the locale-specific strings.
for rc in sorted(Path("crates").glob("*/assets/*.rc")):
    if "VERSIONINFO" not in rc.read_text():
        continue
    if major > 65535:
        parser.error("Windows version fields must fit in 16 bits")
    for field in ("FILEVERSION", "PRODUCTVERSION"):
        update(rc, rf"^([ \t]*{field}[ \t]+)\d+,\d+,\d+,\d+([ \t]*)$", f"{major},{minor},{patch},0")
    for field in ("FileVersion", "ProductVersion"):
        update(rc, rf'^([ \t]*VALUE[ \t]+"{field}",[ \t]*")[^"]+("[ \t]*)$', version)

for directory in (Path("apps/android"), Path("android"), Path(".")):
    gradle = directory / "app/build.gradle.kts"
    properties = directory / "gradle.properties"
    if not gradle.exists():
        continue
    if properties.exists() and re.search(r"^version(?:Name|Code)=", properties.read_text(), re.M):
        update(properties, r"^(versionName=)[^\n]+()$", version)
        update(properties, r"^(versionCode=)\d+()$", code)
    else:
        update(gradle, r'^([ \t]*versionName\s*=\s*")[^"]+(")', version)
        update(gradle, r"^([ \t]*versionCode\s*=\s*)\d+([ \t]*(?://.*)?$)", code)
    break

signal = Path("rust/crates/still-signal/src/env.rs")
if signal.exists():
    update(signal, r'(pub const USER_AGENT: &str = "(?:Hvisk|Still)/)[^"]+(";)', version)

ios = Path("apps/ios/project.yml")
if ios.exists():
    update(ios, r"^([ \t]*MARKETING_VERSION:\s*).+()$", f'"{version}"')
    update(ios, r"^([ \t]*CURRENT_PROJECT_VERSION:\s*).+()$", f'"{code}"')

if not edits:
    parser.error("no product version fields found in this directory")

print(f"v{version} (mobile build {code})" + (" [dry run]" if args.dry_run else ""))
for path, content in edits.items():
    print(f"  {path}")
    if not args.dry_run and path.read_text() != content:
        path.write_text(content)
if cargo.exists():
    print("Refresh Cargo.lock with cargo check --workspace before running locked builds.")
PY
