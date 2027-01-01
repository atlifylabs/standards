#!/usr/bin/env bash
set -euo pipefail
bump="$(cd "$(dirname "$0")/.." && pwd)/bump-version.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
mkdir -p android/app apps/ios rust/crates/still-signal/src
signal=rust/crates/still-signal/src/env.rs
printf 'pub const USER_AGENT: &str = "Hvisk/0.1.0";\n' > "$signal"
printf '[workspace.package]\nversion = "0.1.0"\n' > Cargo.toml
printf '  versionName = "0.1.0"\n  versionCode = 1000\n' > android/app/build.gradle.kts
printf '  MARKETING_VERSION: "0.1.0"\n  CURRENT_PROJECT_VERSION: "1"\n' > apps/ios/project.yml
"$bump" 1.2.3 --dry-run
grep -q '0.1.0' Cargo.toml
"$bump" 1.2.3
grep -q 'version = "1.2.3"' Cargo.toml
grep -q 'versionCode = 1002003' android/app/build.gradle.kts
grep -q 'Hvisk/1.2.3' "$signal"
printf 'pub const USER_AGENT: &str = "Still/1.2.3";\n' > "$signal"
grep -q 'CURRENT_PROJECT_VERSION: "1002003"' apps/ios/project.yml
printf 'versionName=1.2.3\nversionCode=1002003\n' > android/gradle.properties
"$bump" 1.2.4
grep -q 'versionCode=1002004' android/gradle.properties
grep -q 'Still/1.2.4' "$signal"
grep -q 'versionCode = 1002003' android/app/build.gradle.kts
for invalid in 2147.483.648 1.1000.0 0.0.0 1.08.1; do
  if "$bump" "$invalid" 2>/dev/null; then exit 1; fi
done
echo 'versionName=1.2.4' > android/gradle.properties
if "$bump" 1.2.5 2>/dev/null; then exit 1; fi
grep -q 'version = "1.2.4"' Cargo.toml
