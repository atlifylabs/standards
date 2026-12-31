# RFC-0003: Releases, Domain-Anchored Updates & Mobile Build Numbers

- **Status:** Accepted
- **Applies to:** `atlify-updater`, `atlifylabs/.github`, `atlifylabs/web`, and all product repos

## 1. Domain-Anchored Update Manifests (`releases.atlify.com`)

Compiled desktop clients MUST NOT hardcode `github.com/atlifylabs/...` as their update endpoint. Instead, every desktop app queries:

```text
https://releases.atlify.com/<slug>/latest.json
```

(And for pre-release testers: `https://releases.atlify.com/<slug>/beta.json`.)

`releases.atlify.com` is a thin redirect/proxy hosted under `atlify.com` pointing to the current GitHub organization's release assets (`https://github.com/atlifylabs/<slug>/releases/latest/download/latest.json`). If the GitHub organization later renames to `atlify`, updating one routing rule keeps 100% of installed clients updating seamlessly.

## 2. Cryptographic Release Verification (`atlify-updater`)

- All desktop releases are signed in CI with **`gpui-updater-release`** using per-app **minisign** keypairs (`Verification::Strict`, `VersionBinding::Required`).
- Public minisign keys are hardcoded in each app; private keys exist exclusively as repo-scoped GitHub Actions secrets (`MINISIGN_KEY`).
- Every GitHub Release publishes `SHA256SUMS.txt` (and `SHA256SUMS.txt.minisig`) covering all desktop and Android artifacts.
- Update checks send zero device identifiers, run at most once every 24 hours when enabled, and are disabled when compiled without `--features self-update` (e.g. distro packages).

## 3. Deterministic Mobile Build Numbers

- **Android `versionCode` & iOS `CFBundleVersion`:**
  ```text
  versionCode = MAJOR * 1_000_000 + MINOR * 1_000 + PATCH
  ```
  - Example: `0.2.0` -> `2000`, `1.6.2` -> `1006002`.
  - Max supported version: `2147.999.999` (within signed 32-bit `Int.MAX_VALUE`).
- **Pre-releases:** `vX.Y.Z-rc.N` / `vX.Y.Z-beta.N` publish as GitHub Pre-releases and never overwrite the `stable` `latest.json` manifest or Mudita Forum stable listing.
