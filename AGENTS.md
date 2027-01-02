# Atlify — Unified Agent & Local Development Guide

This document is the canonical engineering playbook for all repositories in `atlifylabs`.
For project descriptions and marketing, follow [Public descriptions](./BRANDING.md#public-descriptions). Lead with what the project does and keep third-party details in technical sections.
Visual design tokens, component rules, and E-Ink/web conventions live in [`DESIGN.md`](./DESIGN.md).
See the [transport guide](./IROH.md) for peer-to-peer connections, relay wiring and mobile integration.
The centralized release process, secrets matrix, and tagging checklist live in [`RELEASING.md`](./RELEASING.md).

## 1. Repository Topology

All repositories live as siblings under a single parent directory (`atlifylabs/`):

| Repo | Role | License |
| --- | --- | --- |
| `standards` | Canonical `DESIGN.md`, `AGENTS.md`, `IROH.md`, RFCs, `ROADMAP.md`, brand assets, `scripts/privacy-scan.sh` | Apache-2.0 |
| `.github` | Reusable GitHub Actions workflows (`rust-ci.yml`, `privacy-scan.yml`) and org profile | Apache-2.0 |
| `sdk` | Shared Rust crates (`atlify-identity`, `atlify-net`, `atlify-sync`, `atlify-ffi`, `atlify-gpui`, `atlify-updater`) | Apache-2.0 |
| `android` | Shared Kotlin/Compose modules (`:core`, `:runtime`, `:scanner`, `:eink-ui`, `:ui`) | Apache-2.0 |
| `apple` | Shared Swift / SwiftUI packages for macOS & iOS | Apache-2.0 |
| `web` | `atlify.com` SolidJS + Vite + `@atlify/ui` site, `/status` relay dashboard, Vercel serverless APIs | Apache-2.0 |
| `relay` | Atlify network relays (deployment scripts, systemd, metrics agent, smoke test) | Apache-2.0 |
| `skriv` | Write — SMS/MMS E-Ink Android + GPUI desktop sync | Apache-2.0 |
| `tavle` | Board — P2P human + AI agent workspace (GPUI, CLI, iOS) | Apache-2.0 |
| `lytt` | Listen — Synced music & podcast player (GPUI + E-Ink Android) | Apache-2.0 |
| `ark` | Paper — local Markdown notes with optional Heim replication (desktop preview) | Apache-2.0 |
| `heim` | Home — Self-hosted storage for encrypted changes | Apache-2.0 |
| `gnist` | Spark — Offline Bluetooth phone key and E-Ink remote | Apache-2.0 |
| `hvisk` | Whisper — Private messaging and voice calls for E-Ink phones | GPL-3.0 |

### Agent Context Best Practices
- **Do not duplicate global rules into every crate or repo.** Keep org-wide rules here (`standards/AGENTS.md`) and visual rules in `standards/DESIGN.md`.
- Only place a short, thin `AGENTS.md` (15–25 lines) in an app or platform repo when that repo has non-obvious local build commands, package IDs, or safety invariants. Individual Rust crates should stay self-documenting in code.

## 2. Mandatory Privacy, Identity & Release Safety

1. **Git identity:** Use exactly `kongeskog <330192975+kongeskog@users.noreply.github.com>` as both author and committer. No alternate identities, bots or co-author trailers (including AI tools). Check the actual commit object. Account login, configured email and a passing check on a branch cannot guarantee the identity of a server-generated squash commit.
2. **Zero personal identifiers:** Never write real names, local OS usernames, personal emails, or absolute host home paths into any tracked file, script, doc, binary, or commit message.
3. **Strip build paths in compiled Rust artifacts:** Always set `RUSTFLAGS="--remap-path-prefix=$HOME=/build"` for release builds.
4. **Pre-push hygiene scan:** Run `../standards/scripts/privacy-scan.sh .` before pushing any repository.
5. **Keystores stay untracked:** Never commit `.keystore`, `.jks`, `keystore.properties`, or `local.properties`. If temporarily copied for a local signed device install, always clean them up via shell `trap` and verify `git status --short` is spotless.
6. **Forum sync guard:** Never trigger `sync-forum.yml` or post to Mudita Forums unless the user explicitly asks.
7. **Live hardware & DB safety:** Never wipe or alter production encryption keys, Signal Room DB schemas/migrations (`hvisk`), or BLE vehicle keys (`gnist`). Never send live messages to real contacts or live commands to real cars during testing; use Demo modes (`--ez demo true`, `DemoActivity`).

## 3. Rust Tooling & CI Rules

- **Build caching:** Use `mr-boxington` (`mbx`) locally and in CI (`rust-ci.yml`) where configured. Note: `mbx` may hardlink read-only `.rmeta` files into `target/`; if plain `cargo test` hits a read-only `.rmeta` permission error, remove that specific `target/debug/build/<crate>` dir or run via `mbx`.
- **Formatting & Clippy:** CI enforces `cargo fmt --all -- --check` and `cargo clippy --workspace --all-targets -- -D warnings` on current stable Rust (1.100+, including `collapsible_if`, `needless_character_iteration`, `cloned_ref_to_slice_refs`). Always run both locally before pushing.
- **BoltFFI version pinning:** `skriv`, `lytt` and `hvisk` pin `boltffi` `0.32.1` in Cargo and CI. `tavle-mobile-ffi` uses `0.33.2`. Do not run `boltffi 0.33.x` against a `0.32.1` crate (it fails with `carries no crossing from a compiled artifact`). Install `boltffi_cli@0.32.1` in an isolated `--root` when packing locally, and ensure Android Rust targets (`aarch64-linux-android`, `x86_64-linux-android`) are installed on the repo's `rust-toolchain.toml` toolchain.

## 4. Android & E-Ink Compose Rules

- **SDK environment:** Always export `ANDROID_HOME` (and `ANDROID_NDK_HOME="$ANDROID_HOME/ndk/27.1.12297006"` when packing Rust FFI). Let system `gradle` resolve JDK 17 automatically.
- **Mudita MMD Dark Mode gotchas:**
  - `ThemeMMD` accepts `colorScheme: ColorScheme` directly — in Light mode use Mudita's canonical `eInkColorScheme` (`secondary = white`, `tertiary = white`) so `SliderMMD` inactive tracks and outlined controls keep proper contrast; in Dark mode pass the exact monochrome inverse (`primary = white`, `secondary = black`, `tertiary = black`, `outline = white`).
  - `ButtonDefaultsMMD` hardcodes `Color.Black` for outlined borders — always pass explicit `border = BorderStroke(2.dp, palette.ink)` to `OutlinedButtonMMD`, and explicit `ButtonDefaults.buttonColors(containerColor = palette.ink, contentColor = palette.canvas)` to `ButtonMMD`.
  - Always set `android:theme="@android:style/Theme.Material.Light.NoActionBar"` on Compose activities so Android never draws an empty system ActionBar above `EinkScreen`.
  - Support `--ez dark true|false` and `--es theme dark|light|system` in both `onCreate` and `onNewIntent` (with `launchMode="singleTask"` where appropriate) for deterministic screenshot automation.
  - Keep QR code views strictly black modules over a `#ffffff` padded quiet zone even in Dark mode.
- **Composite builds (`lytt` -> `android`):** `lytt/apps/android/settings.gradle.kts` includes `../../../android` whenever that sibling directory exists (both locally and in CI).
- **Signing guard (`skriv`):** Enforce `strictReleaseSigning` only when `-PstrictReleaseSigning` is passed or when CI is building a release APK (`assembleRelease` / `bundleRelease`), never during debug/unit-test CI runs.

## 5. Web (`atlify.com`) Rules

- **Framework:** SolidJS 1.9 + Vite 6 + Tailwind CSS v4 + `@atlify/ui` (Zaidan / `@kobalte/core`). Never introduce Next.js or React.
- **Icon tree-shaking:** Always import `lucide-solid` icons by direct path (`import Copy from "lucide-solid/icons/copy"`), never barrel imports (`from "lucide-solid"`), to keep builds under 1s and ~80 modules.
- **Theme reactivity:** Subscribe to document `.dark` class changes via `useIsDark()` from `@atlify/ui` for canvas visualizations, SVG diagrams, and themed screenshots.
- **Deploy & verify:** Run `npm run build` and `privacy-scan.sh` before deploying with `vercel --prod`. Verify live production pages and `/status` APIs after deploy.

## 6. Verification Checklist Before Finishing Any Task

1. Run local unit tests / builds (`cargo fmt`, `cargo clippy -- -D warnings`, `cargo test`, `gradle testReleaseUnitTest`, `npm run build`).
2. Run `../standards/scripts/privacy-scan.sh <repo>` -> must print `Privacy scan PASSED`.
3. Verify `git status --short` has no untracked keystores, `.env`, or temp files.
4. Follow [VERSIONING.md](VERSIONING.md). Push a topic branch and verify the PR checks. Before integration run `../standards/scripts/privacy-scan.sh . --range origin/main..HEAD`. Keep the PR open if the integration method would substitute identities. Never force-push shared history.
5. When changing E-Ink UI, test on the connected Mudita Kompakt (`adb install -r`) and visually inspect Light + Dark captures before calling UI work done.
