# Atlify Labs — Release Engineering Runbook

This document is the single operational playbook for cutting, signing, publishing, and verifying releases across every repository in `atlifylabs`.
For versioning rules see [`VERSIONING.md`](./VERSIONING.md); for update-manifest architecture see [`RFC-0003`](./rfcs/RFC-0003-releases-and-updates.md).

---

## 1. Release Archetypes & Artifact Standards

Every product repo follows one of four standardized release shapes. All release assets are published to GitHub Releases on annotated tags `vX.Y.Z` (or `vX.Y.Z-rc.N` for pre-releases) alongside a `SHA256SUMS.txt` checksum manifest.

| Archetype | Repos | Artifacts Published | Auto-Update Manifest |
| --- | --- | --- | --- |
| **Desktop + E-Ink Android** | `skriv`, `lytt` | `<slug>-<ver>-android-arm64.apk`, `<slug>-<ver>-windows-x86_64.exe`, `<slug>-<ver>-macos-arm64.dmg`, `<slug>-<ver>-linux-x86_64.tar.gz`, `SHA256SUMS.txt` | `latest.json` (+ `SHA256SUMS.txt.minisig`) via `https://releases.atlify.com/<slug>/latest.json` |
| **Desktop + CLI + Daemon** | `tavle` | `tavle-<ver>-macos-arm64.dmg`, `tavle-<ver>-macos-arm64.tar.gz`, `tavle-<ver>-windows-x86_64.zip`, `tavle-<ver>-linux-x86_64.tar.gz`, `SHA256SUMS.txt` | `manifest.json` (+ optional `manifest.json.sig`) |
| **E-Ink Android Only** | `gnist`, `hvisk` | `<slug>-<ver>-android.apk`, `SHA256SUMS.txt` | GitHub Releases (`github.com/atlifylabs/<slug>/releases/latest`) |
| **Always-On Home Node / Server** | `heim` | `heim-<ver>-linux-x86_64.tar.gz`, `heim-<ver>-linux-aarch64.tar.gz`, `heim-<ver>-macos-arm64.tar.gz`, `SHA256SUMS.txt` (+ `deploy/heim.service` inside Linux tarballs) | GitHub Releases + Docker image (`Dockerfile`) |

---

## 2. Per-Repository GitHub Actions Secrets

Private keystores, signing keys, and relay bearer tokens live **exclusively** in GitHub Actions repo secrets — never in git history, logs, or chat.

| Repo | Required Secrets | Optional Secrets |
| --- | --- | --- |
| `skriv` | `ATLIFY_RELAY_TOKEN`, `SKRIV_KEYSTORE_B64`, `SKRIV_KEYSTORE_PASSWORD`, `SKRIV_MINISIGN_KEY` | — |
| `lytt` | `ATLIFY_RELAY_TOKEN`, `LYTT_KEYSTORE_B64`, `LYTT_KEYSTORE_PASSWORD`, `LYTT_KEY_ALIAS`, `LYTT_KEY_PASSWORD` | `LYTT_MINISIGN_KEY` |
| `gnist` | `GNIST_KEYSTORE_B64`, `GNIST_KEYSTORE_PASSWORD`, `GNIST_KEY_ALIAS`, `GNIST_KEY_PASSWORD` | — |
| `hvisk` | `HVISK_KEYSTORE_B64`, `HVISK_KEYSTORE_PASSWORD`, `HVISK_KEYSTORE_ALIAS` | `HVISK_SIGNING_LINEAGE_B64` (APK v3 key rotation lineage) |
| `tavle` | `ATLIFY_RELAY_TOKEN` | `ATLIFY_BOARD_RELEASE_SIGNING_KEY` |
| `heim` | `ATLIFY_RELAY_TOKEN` | — |

### Setting or Rotating a Secret
Always pipe from local files or stdin so secret values never appear in shell history:

```bash
# Base64-encode a keystore cleanly (single line, no wrapping)
base64 -w0 release.keystore | gh secret set <SLUG>_KEYSTORE_B64 -R atlifylabs/<slug>

# Set a scalar secret without echoing to stdout
printf '%s' "$SECRET_VALUE" | gh secret set <SECRET_NAME> -R atlifylabs/<slug>

# Verify configured secret names (values are never shown)
gh secret list -R atlifylabs/<slug>
```

---

## 3. Standard Release Checklist ("Cut a Release")

Follow this exact sequence for every release:

### Step 1 — Confirm Dependency Tags First
If the release depends on changes in `sdk`, `android`, or `apple`, release and tag those platform repos **first**, then pin the new tag in the consuming app repo before proceeding.

### Step 2 — Bump Version Atomically on `main`
Use [`scripts/bump-version.sh`](./scripts/bump-version.sh) (or update `Cargo.toml` + `build.gradle.kts` together) so every platform shares one SemVer `X.Y.Z` and deterministic mobile build number:

```text
versionCode = MAJOR * 1_000_000 + MINOR * 1_000 + PATCH
```

Examples: `0.1.0` → `1000`, `0.2.0` → `2000`, `0.3.0` → `3000`, `1.7.0` → `1007000`.

### Step 3 — Local Pre-Release Verification
Run the repo's verification suite before tagging:

```bash
# Rust repos
cargo fmt --all -- --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace

# Android / Gradle repos
gradle testReleaseUnitTest --no-daemon

# Mandatory privacy & hygiene scan (must print "Privacy scan PASSED")
../standards/scripts/privacy-scan.sh .
git status --short   # confirm zero untracked keystores, .env, or temp files
```

### Step 4 — Commit, Tag & Push
Always author commits and annotated tags as `kongeskog <330192975+kongeskog@users.noreply.github.com>`:

```bash
git -c user.name="kongeskog" -c user.email="330192975+kongeskog@users.noreply.github.com" \
  commit -m "chore(release): prepare vX.Y.Z"
git push origin main

git -c user.name="kongeskog" -c user.email="330192975+kongeskog@users.noreply.github.com" \
  tag -a vX.Y.Z -m "<AppName> vX.Y.Z"
git push origin vX.Y.Z
```

### Step 5 — Watch CI & Verify Published Assets
```bash
# Monitor the triggered release workflow
RUN_ID=$(gh run list -R atlifylabs/<slug> --workflow release.yml --limit 1 --json databaseId --jq '.[0].databaseId')
gh run watch "$RUN_ID" -R atlifylabs/<slug> --exit-status

# Verify release title, tag, and uploaded assets
gh release view vX.Y.Z -R atlifylabs/<slug> --json name,tagName,url,assets --jq '{name,tagName,url,assets:[.assets[].name]}'

# For desktop apps with self-update manifests, verify domain-anchored routing
curl -fsSLI "https://releases.atlify.com/<slug>/latest.json"
```

---

## 4. Mandatory Build, Signing & Privacy Invariants

1. **Strip host build paths:** Every Rust release job MUST pass:
   - `RUSTFLAGS="--remap-path-prefix=$HOME=/build --remap-path-prefix=$GITHUB_WORKSPACE=/build"`
   - `CFLAGS="-ffile-prefix-map=$HOME=/build"` (Linux/macOS)
2. **BoltFFI version pinning:** Repos using BoltFFI (`skriv`, `lytt`, `hvisk`) pin `boltffi_cli` to `0.32.1` (`cargo install boltffi_cli --version 0.32.1 --locked`) and install `aarch64-linux-android` + `x86_64-linux-android` on the active toolchain from `rust-toolchain.toml`.
3. **Preserve existing Android signing keys:** Never swap the signing keystore for apps already installed on user hardware (`gnist` preserves BLE vehicle keys; `hvisk` preserves Signal Room DB and APK v3 signing lineage; `skriv` preserves SMS sync state).
4. **Clean up temp signing files:** Every Android release job MUST remove temporary `release.keystore`, `keystore.properties`, `local.properties`, and `.lineage` files in an `if: always()` step.
5. **No automatic forum posts:** Never auto-post to external forums (such as Mudita Forum) from `release.yml` unless explicitly triggered manually when an announcement is ready.
6. **Pre-releases (`-rc.N`, `-beta.N`):** Tag with a SemVer prerelease suffix (`v0.3.0-rc.1`). Pre-releases MUST be marked `--prerelease` on GitHub and MUST NOT overwrite `latest.json` on the stable channel.

---

## 5. Rebuilding a Single Platform or Re-Running a Failed Job

Multi-platform release workflows (`skriv`, `lytt`, `tavle`, `heim`) support `workflow_dispatch` with a `tag` input (and `platforms` where applicable) so a single platform artifact can be rebuilt and attached with `--clobber` without re-tagging:

```bash
gh workflow run release.yml -R atlifylabs/<slug> -f tag=vX.Y.Z
```

---

## 6. Domain-Anchored Update Routing (`releases.atlify.com`)

`releases.atlify.com/<slug>/<file>` is served by `atlifylabs/web` (`api/releases/[app]/[file].ts` via `vercel.json` host rewrites), redirecting/proxying cleanly to `https://github.com/atlifylabs/<slug>/releases/latest/download/<file>`. Clients never hardcode GitHub org URLs so future org renames remain transparent to installed apps.
