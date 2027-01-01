# RFC-0003: Releases, Domain-Anchored Updates & Mobile Build Numbers

- **Status:** Accepted
- **Applies to:** `atlify-updater`, `atlifylabs/.github`, `atlifylabs/web`, and all product repos

## 1. Domain-Anchored Update Manifests (`releases.atlify.com`)

Use `https://releases.atlify.com/<slug>/latest.json` for new desktop clients using the shared updater. The web router redirects supported products to GitHub Release assets. A redirect alone says nothing about whether an asset exists or can be authenticated. Follow it and verify the final response. Reserve beta channels until a separate manifest and test path exist.

## 2. Verification and adoption

| Product | Published format at the reviewed tag | Release gate |
|---|---|---|
| Skriv `v0.2.0` | `latest.json`, detached minisign signatures and checksums | Test strict signature verification and expected version against the embedded public key. |
| Lytt `v0.1.0` | Manual downloads and checksums | Provision an independent signing key, embed its public key and test signed manifests before enabling self-update. |
| Tavle `v0.2.0` | `manifest.json` and checksums, no detached manifest signature | Its client uses GitHub and an Ed25519 manifest path. Require a verified signature before automated installation. Preserve existing clients during any transition. |
| Heim, Gnist, Hvisk | GitHub download assets and checksums | Follow platform-specific install procedures. Preserve installed Android signing keys and validated lineage. |

For the shared desktop updater, require `Verification::Strict` and `VersionBinding::Required`. Give every product its own signing key. Reject modified payloads, missing signatures and unexpected versions. Checksums help detect damaged downloads. A checksum downloaded alongside an artifact cannot independently authenticate the publisher.

## 3. Deterministic Mobile Build Numbers

- **Android `versionCode` & iOS `CFBundleVersion`:**
  ```text
  versionCode = MAJOR * 1_000_000 + MINOR * 1_000 + PATCH
  ```
  - Example: `0.2.0` -> `2000`, `1.6.2` -> `1006002`.
  - Keep minor and patch below 1000. The signed 32-bit ceiling is `2147.483.647`. Check stricter distribution limits independently. Suffixes share the same number, so check the installed build before distributing any pre-release.
- **Pre-releases:** `vX.Y.Z-rc.N` / `vX.Y.Z-beta.N` publish as GitHub Pre-releases and never overwrite the `stable` `latest.json` manifest or Mudita Forum stable listing.
