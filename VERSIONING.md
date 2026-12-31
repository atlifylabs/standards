# Versioning & Branching Strategy

## 1. Four-Layer Versioning Strategy

| Layer | Repositories | Strategy | Format | Rule |
|---|---|---|---|---|
| **Shared Platform Libs** | `sdk`, `android`, `apple` | Lockstep SemVer per repo | `vX.Y.Z` | All crates in `sdk` share one version; all modules in `android` share one version. Platform repos version independently of each other. Pre-`1.0`: minor (`0.x.0`) may break APIs; patch (`0.x.y`) is strictly non-breaking. |
| **Product Apps** | `skriv`, `tavle`, `lytt`, `gnist`, `hvisk` | Unified multi-platform SemVer | `vX.Y.Z`, `vX.Y.Z-rc.N` | Desktop, Android `versionName`, iOS `CFBundleShortVersionString`, CLI, and GitHub Release share one `X.Y.Z`. Pre-releases publish to GitHub Pre-releases and never overwrite `stable` `latest.json`. |
| **Mobile Build Numbers** | All Android & iOS apps | Deterministic from SemVer | `MAJOR * 1_000_000 + MINOR * 1_000 + PATCH` | E.g. `0.2.0` -> `2000`, `1.6.2` -> `1006002`. Always strictly greater than prior live `versionCode`s. |
| **Wire Protocols & Storage** | All Iroh & SQLite apps | Decoupled integer versions | `/atlify/<slug>/<proto>/1`, `PRAGMA user_version` | Never tie peer compatibility to app SemVer. Increment ALPN integer only on breaking wire changes and accept `N` + `N-1` during overlap windows. DB migrations are forward-only and non-destructive. |
| **Reusable CI Workflows** | `.github` | Floating major tag | `@v1` (tracks latest `v1.x.y`) | Callers pin `@v1` for automatic non-breaking CI & `mbx` updates; breaking inputs bump `@v2`. |
| **Relay Ops & Standards** | `relay`, `standards` | Ops SemVer / Living `main` | `v1.x.y` (`relay`), `RFC-NNNN` (`standards`) | `relay` tags ops/agent releases independently of pinned `iroh-relay` versions; `standards` evolves continuously on `main`. |

Use [`scripts/bump-version.sh`](./scripts/bump-version.sh) to bump Rust, Android, and iOS versions atomically before tagging.

---

## 2. Branching Strategy (Trunk-Based Development)

Every `atlifylabs` repository follows **Trunk-Based Development (TBD)** optimized for parallel human and AI agent execution:

1. **Single green trunk (`main`):** No `develop` branch, no permanent `release/*` branches.
2. **Short-lived topic branches in git worktrees:**
   - Branch fresh from `main`: `feat/<slug>`, `fix/<slug>`, `refactor/<slug>`, `docs/<slug>`, `chore/<slug>`.
   - Target lifetime: hours to 1–2 days. Use feature flags instead of multi-week branches.
   - Run parallel agents in separate git worktrees (`git worktree add ../wt-<slug> -b <branch> main`) backed by shared `mbx` caching.
3. **Squash-and-merge ONLY into `main`:**
   - Every PR lands as a single clean Conventional Commit (`feat(scope): summary`, `fix(scope): summary`).
   - Preserves clean `git bisect`, 1-commit `git revert`, and automated changelogs.
4. **Automated merge gates:**
   - Agents never push directly to `main` or force-push shared history.
   - Required checks: `mbx`-cached build/lint/tests + `privacy-scan`.
   - Enable GitHub Merge Queue on high-traffic repos with 3+ concurrent contributors/agents.
5. **Releasing directly from `main`:**
   - Bump version on `main` -> push tag `vX.Y.Z` -> CI builds, signs, and publishes.
   - Post-`1.0` emergency hotfixes on an older minor branch `release/vX.Y` *strictly on demand* from tag `vX.Y.0`, cherry-picking from `main`.
6. **Cross-repo dependency order:**
   - Merge and tag `sdk` / `android` / `apple` *first*, then open the consuming app PR pinning the new tag.
