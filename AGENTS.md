# Atlify Labs — Org-Wide Engineering & Agent Rules

These rules apply to **every repository** in `atlifylabs`, for both human contributors and AI coding agents.

## 1. Git Identity & Privacy (MANDATORY)

- Author and commit using an anonymous/org-safe Git identity (e.g. `kongeskog <330192975+kongeskog@users.noreply.github.com>`). Never commit personal real names, personal emails, or local home paths (`/home/<user>/`, `/Users/<user>/`).
- Always build release binaries and native `.so`/`.dylib` artifacts with path remapping:
  - Rust: `RUSTFLAGS="--remap-path-prefix=$HOME=/build"` (Windows: `--remap-path-prefix=$USERPROFILE=/build`)
  - C/C++: `-ffile-prefix-map=$HOME=/build`
- **Never commit secrets**: no keystores (`*.keystore`, `*.jks`), `keystore.properties`, `local.properties`, `.env.local`, private `.pem` keys, or `ATLIFY_RELAY_TOKEN` values.
- **Never embed relay tokens inside tracked `.so` files**: build checked-in prebuilts with `ATLIFY_RELAY_TOKEN=""`; official CI releases inject the token at release build time.
- **Zero-PII logging**: never log message bodies, contact names, phone numbers, emails, location coordinates, or key material. Log event types, IDs/hashes, and counts only.
- Run `../standards/scripts/privacy-scan.sh` before pushing or transferring any repository.

## 2. Branching & Parallel Agent Workflow (Trunk-Based Development)

- **`main` is the single trunk** and must always remain green and releasable. No `develop` or permanent `release/*` branches.
- **Agents never push directly to `main`** and never force-push shared branches. Every task opens a short-lived PR from a fresh branch (`feat/<slug>`, `fix/<slug>`, `refactor/<slug>`, `docs/<slug>`, `chore/<slug>`).
- **Use git worktrees for parallel tasks:**
  ```bash
  git worktree add ../wt-<slug> -b feat/<slug> main
  ```
- **Squash-and-merge ONLY into `main`** with a Conventional Commit title (`feat(scope): ...`, `fix(scope): ...`).
- Keep branches short-lived (< 1–2 days; hours for agent tasks). Gate unfinished large features behind Cargo feature flags or runtime toggles.

## 3. Build Caching (`mr-boxington` / `mbx`)

- Run `mbx setup` once locally so compiled Rust and C/C++ outputs are shared automatically across all sibling `atlifylabs/*` repos and git worktrees.
- Keep `rust-toolchain.toml` synchronized with [`templates/rust-toolchain.toml`](./templates/rust-toolchain.toml) so `mbx` cache hashes match across repositories.
- In CI, always call `atlifylabs/.github/.github/workflows/rust-ci.yml@v1` (which enables `jdx/mr-boxington-action@v1`).

## 4. Multi-Repo Local Development

Expected sibling directory layout:

```text
~/projects/atlifylabs/
├── .github/
├── standards/
├── sdk/
├── android/
├── apple/
├── relay/
├── skriv/
├── tavle/
├── lytt/
├── heim/
├── gnist/
└── hvisk/
```

- **Rust live-linking:** Run `../standards/scripts/link-local.sh on` inside an app repo to patch `atlifylabs/sdk` to `../sdk/crates/*` via a gitignored `.cargo/config.toml`. Run `link-local.sh off` before verifying locked tag builds.
- **Android live-linking:** `apps/android/settings.gradle.kts` auto-attaches `includeBuild("../../../android")` locally when `CI` is unset.
- **Cross-repo merge order:** Always merge and tag `sdk` / `android` / `apple` *first* (`vX.Y.Z`), then open the app PR bumping to that pinned tag. Apps never depend on floating `main` branches in CI.
- **Web stack:** All Atlify web apps use **SolidJS + Vite** (`design/WEB.md`). Do not use Next.js or React.
- **Public copy voice:** Write plain, direct sentences without em dashes (`—`) or hype. Describe concretely what the software does.

## 5. Hardware & Live-Device Safety

- **Always install Android test builds with `adb install -r`** (never uninstall without explicit user consent — uninstalling deletes app databases and keys).
- **Never test destructive hardware/network actions without explicit permission:**
  - `hvisk` (Signal): never send test messages to real contacts/groups (Note to Self only), and never drop/recreate the Room database.
  - `gnist` (Tesla BLE key): never send unlock/frunk/start commands to a real vehicle without asking.
- Test UI changes on real E-Ink hardware (Mudita Kompakt: 480×800, 213 dpi, Android 12 API 31) before calling a release done.
