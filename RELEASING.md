# Atlify — Release Engineering Runbook

This document is the single operational playbook for cutting, signing, publishing, and verifying releases across every repository in `atlifylabs`.
For versioning rules see [`VERSIONING.md`](./VERSIONING.md); for update-manifest architecture see [`RFC-0003`](./rfcs/RFC-0003-releases-and-updates.md).

---

## 1. Release Archetypes & Artifact Standards

Every product repo follows one of four standardized release shapes. Use annotated tags `vX.Y.Z` and publish `SHA256SUMS.txt` alongside the assets. Review the actual product workflow and [published update formats](rfcs/RFC-0003-releases-and-updates.md) before announcing automatic updates.

| Archetype | Repos | Artifacts Published | Auto-Update Manifest |
| --- | --- | --- | --- |
| **Desktop + E-Ink Android** | `skriv`, `lytt` | `<slug>-<ver>-android-arm64.apk`, `<slug>-<ver>-windows-x86_64.exe`, `<slug>-<ver>-macos-arm64.dmg`, `<slug>-<ver>-linux-x86_64.tar.gz`, `SHA256SUMS.txt` | New builds require `latest.json` and detached Minisign signatures. Lytt 0.1.0 requires a manual upgrade. |
| **Desktop + CLI + Daemon** | `tavle` | `tavle-<ver>-macos-arm64.dmg`, `tavle-<ver>-macos-arm64.tar.gz`, `tavle-<ver>-windows-x86_64.zip`, `tavle-<ver>-linux-x86_64.tar.gz`, `SHA256SUMS.txt` | `manifest.json` and mandatory `manifest.json.sig` in new builds. Tavle 0.2.0 requires a manual upgrade. |
| **E-Ink Android Only** | `gnist`, `hvisk` | `<slug>-<ver>-android.apk`, `SHA256SUMS.txt` | GitHub Releases (`github.com/atlifylabs/<slug>/releases/latest`) |
| **Always-On Home Node / Server** | `heim` | `heim-<ver>-linux-x86_64.tar.gz`, `heim-<ver>-linux-aarch64.tar.gz`, `heim-<ver>-macos-arm64.tar.gz`, `SHA256SUMS.txt` (+ `deploy/heim.service` inside Linux tarballs) | GitHub Releases and a source Dockerfile |

---

## 2. Per-Repository GitHub Actions Secrets

Supply private keystores, signing keys and relay tokens through repository secrets. Keep them out of Git, logs and chat. Treat any transport credential compiled into a distributed binary as extractable. Scope and rotate it independently from signing and data keys.

| Repo | Required Secrets | Optional Secrets |
| --- | --- | --- |
| `skriv` | `ATLIFY_RELAY_TOKEN`, `SKRIV_KEYSTORE_B64`, `SKRIV_KEYSTORE_PASSWORD`, `SKRIV_MINISIGN_KEY` | — |
| `lytt` | `ATLIFY_RELAY_TOKEN`, `LYTT_KEYSTORE_B64`, `LYTT_KEYSTORE_PASSWORD`, `LYTT_KEY_ALIAS`, `LYTT_KEY_PASSWORD`, `LYTT_MINISIGN_KEY` | — |
| `gnist` | `GNIST_KEYSTORE_B64`, `GNIST_KEYSTORE_PASSWORD`, `GNIST_KEY_ALIAS`, `GNIST_KEY_PASSWORD` | — |
| `hvisk` | `HVISK_KEYSTORE_B64`, `HVISK_KEYSTORE_PASSWORD`, `HVISK_KEYSTORE_ALIAS` | `HVISK_SIGNING_LINEAGE_B64` (APK v3 key rotation lineage) |
| `tavle` | `ATLIFY_RELAY_TOKEN`, `TAVLE_RELEASE_SIGNING_KEY` | — |
| `heim` | `ATLIFY_RELAY_TOKEN` | — |

The `relay` authenticated smoke test needs a separate `ATLIFY_RELAY_TOKEN`. The public metrics monitor can run without a token. A successful metrics read does not establish authenticated relay connectivity.

### Signing desktop releases

Skriv and Lytt embed their own `release/minisign.pub`. Both workflows pin
[the shared signing script](scripts/sign-desktop.sh) by commit. Test changes with
`scripts/tests/sign-desktop.sh`, `minisign` and `gpui-updater-release` 0.5.4.
Supply the full secret key file to the corresponding repository secret. The workflow
checks the key pair, signs each desktop installer, binds its version, and signs
both the update manifest and the complete checksum list.

Tavle embeds `release/manifest.pub`. Its signing secret holds a hex-encoded 32-byte
Ed25519 seed. Keep the existing v1 domain separator. The signed manifest authenticates
each platform digest. Verify the signature against the embedded public key before
trusting a download. Never substitute a shared organization signing key.

Keep a separate protected backup of each key. A key change requires a transition
trusted by already installed clients or a manual install of a new trusted build.
Keep the old downloads intact. For the first signed Lytt and Tavle releases, use new
version tags, publish all platforms together and explain the manual upgrade.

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

### Step 2 — Prepare a Version Change on a Topic Branch
From the product root, preview `../standards/scripts/bump-version.sh X.Y.Z --dry-run`. Run it again without `--dry-run` and review the diff. The helper validates the matching Rust package, Windows resources, Gradle, Signal user agent and iOS fields before writing. Refresh affected lockfiles with `cargo check --workspace` and inspect the changes. Use the repository's Rust workspace directory for Rust commands. Compare the build number with the last public build.

```text
versionCode = MAJOR * 1_000_000 + MINOR * 1_000 + PATCH
```

Examples: `0.1.0` → `1000`, `0.2.0` → `2000`, `0.3.0` → `3000`, `1.7.0` → `1007000`.

### Step 3 — Local Pre-Release Verification
Run the repo's verification suite before tagging:

```bash
# Rust repos
cargo fmt --all -- --check
mbx clippy --locked --workspace --all-targets -- -D warnings
mbx test --locked --workspace

# Android / Gradle repos
gradle testReleaseUnitTest --no-daemon

# Mandatory privacy & hygiene scan (must print "Privacy scan PASSED")
../standards/scripts/privacy-scan.sh .
git status --short   # confirm zero untracked keystores, .env, or temp files
```

### Step 4 — Review, Integrate and Tag

Use the [branching and identity rules](VERSIONING.md). Check both author and committer and prohibit co-author trailers. Run the scanner before each push. After the reviewed commit lands on `main`, check its identity and CI again. Only a maintainer cutting a release should create and push the annotated tag. Tag the exact tested commit, with the canonical tagger identity.

```bash
git fetch origin main
test "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)"
../standards/scripts/privacy-scan.sh . --range 'HEAD^!'
git -c user.name="kongeskog" -c user.email="330192975+kongeskog@users.noreply.github.com" \
  tag -a vX.Y.Z -m "<AppName> vX.Y.Z"
```

Verify the tag target before publishing it. A release workflow can run as soon as the tag appears on the remote.

### Step 5 — Verify the bundle and publish as the maintainer

The six application workflows have read-only repository access. They build the files, sign where applicable, and stage a `release-bundle` artifact for seven days. A tag starts the build. A maintainer publishes the reviewed bundle with their authenticated GitHub CLI. Keep the original signing keys in the build workflow.

From the product root, set `REPO` to `atlifylabs/<slug>` and `TAG` to the annotated release tag. Select the successful push run for that tag and verify its head against the local tag target before downloading.

```bash
set -euo pipefail
test "$(gh api user --jq .login)" = kongeskog
test "$(git cat-file -t "$TAG")" = tag
test "$(git for-each-ref --format='%(taggername) %(taggeremail)' "refs/tags/$TAG")" = 'kongeskog <330192975+kongeskog@users.noreply.github.com>'
HEAD_SHA=$(git rev-parse "$TAG^{commit}")
RUN_ID=$(gh run list -R "$REPO" --workflow release.yml --event push --commit "$HEAD_SHA" \
  --json headBranch,databaseId --jq ".[] | select(.headBranch == \"$TAG\") | .databaseId" | head -1)
test -n "$RUN_ID"
gh run watch "$RUN_ID" -R "$REPO" --exit-status
BUNDLE=$(mktemp -d)
gh run download "$RUN_ID" -R "$REPO" -n release-bundle -D "$BUNDLE"
(cd "$BUNDLE" && sha256sum -c SHA256SUMS.txt)
```

Inspect the entire file list, including detached signatures and manifests. Require all expected targets for a first publication. Check the product and version in each signed manifest, verify signatures against the public key in the tagged source, and compare the Android package ID, signing certificate and build number with the previous public APK. For a partial rebuild, verify unchanged files from the existing release alongside the new files.

For a new stable tag, set `TITLE` and `NOTES` (a reviewed Markdown file outside the bundle). Include manual upgrade guidance when needed. Stage a draft and verify its author, asset uploaders, exact file set and SHA-256 digests before making it public. Never overwrite an existing release with these commands.

```bash
test "$(gh api user --jq .login)" = kongeskog
gh release create "$TAG" "$BUNDLE"/* -R "$REPO" --verify-tag --draft --title "$TITLE" --notes-file "$NOTES"
gh release view "$TAG" -R "$REPO" --json author,tagName,assets,isDraft
```

After the draft passes verification, run `gh release edit "$TAG" -R "$REPO" --draft=false --latest`. Check the published release and download routes. For Skriv, verify the final response from `https://releases.atlify.com/skriv/latest.json`. Keep prereleases off the stable channel.

---

## 4. Mandatory Build, Signing & Privacy Invariants

1. **Strip host build paths:** Every Rust release job MUST pass:
   - `RUSTFLAGS="--remap-path-prefix=$HOME=/build --remap-path-prefix=$GITHUB_WORKSPACE=/build"`
   - `CFLAGS="-ffile-prefix-map=$HOME=/build"` (Linux/macOS)
   - When cross-compiling Windows previews with `cargo xwin` and `clang-cl` on Linux or WSL, also export `TARGET_CFLAGS="/clang:-ffile-prefix-map=$HOME=/build"` and `TARGET_CXXFLAGS="$TARGET_CFLAGS"`. Native sources such as `aws-lc-sys` can embed the absolute path of the Cargo registry via `__FILE__`. Verify the result with `../standards/scripts/privacy-scan.sh . --bin "$exe"` before sharing it.
2. **BoltFFI version pinning:** Repos using BoltFFI (`skriv`, `lytt`, `hvisk`) pin `boltffi_cli` to `0.32.1` (`cargo install boltffi_cli --version 0.32.1 --locked`) and install `aarch64-linux-android` + `x86_64-linux-android` on the active toolchain from `rust-toolchain.toml`.
3. **Preserve existing Android signing keys:** Never swap the signing keystore for apps already installed on user hardware (`gnist` preserves BLE vehicle keys; `hvisk` preserves Signal Room DB and APK v3 signing lineage; `skriv` preserves SMS sync state).
4. **Clean up temp signing files:** Every Android release job MUST remove temporary `release.keystore`, `keystore.properties`, `local.properties`, and `.lineage` files in an `if: always()` step.
5. **No automatic forum posts:** Never auto-post to external forums (such as Mudita Forum) from `release.yml` unless explicitly triggered manually when an announcement is ready.
6. **Pre-releases (`-rc.N`, `-beta.N`):** Tag with a SemVer prerelease suffix (`v0.3.0-rc.1`). Pre-releases MUST be marked `--prerelease` on GitHub and MUST NOT overwrite `latest.json` on the stable channel.

---

## 5. Rebuilding a Single Platform or Re-Running a Failed Job

Inspect the inputs and checkout ref in `release.yml` before dispatching. Skriv, Lytt and Tavle offer platform selection. A partial rebuild needs a signed release for that exact tag. The first publication must use all platforms. Heim rebuilds its matrix. A rebuild stages a new bundle for review. Replacing a published asset requires an explicit maintainer decision. Check all affected checksums and signatures before announcing a release.

```bash
gh workflow run release.yml -R atlifylabs/<slug> --ref vX.Y.Z -f tag=vX.Y.Z
```

---

## 6. Domain-Anchored Update Routing (`releases.atlify.com`)

`releases.atlify.com/<slug>/<file>` is served by `atlifylabs/web` (`api/releases/[app]/[file].ts` via `vercel.json` host rewrites), redirecting/proxying cleanly to `https://github.com/atlifylabs/<slug>/releases/latest/download/<file>`. Tavle currently uses a separate manifest path. A redirect to a missing file can still return HTTP 302.

After publishing, run `npm run releases:check` under `web/` with Node 24. Review `npm run releases:sync` changes to `shared/releases.json` and test the site before deploying. At a release checkpoint run `./standards/scripts/check-workspace.py --releases` from the common parent directory. Ordinary development checkouts can be ahead of a published tag.
