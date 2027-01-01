# Versioning & Branching Strategy

## 1. Versioning by layer

| Layer | Repositories | Strategy | Format | Rule |
|---|---|---|---|---|
| **Shared Platform Libs** | `sdk`, `android`, `apple` | Lockstep SemVer per repo | `vX.Y.Z` | All crates in `sdk` share one version; all modules in `android` share one version. Platform repos version independently of each other. Pre-`1.0`: minor (`0.x.0`) may break APIs; patch (`0.x.y`) is strictly non-breaking. |
| **Product Apps** | `skriv`, `tavle`, `lytt`, `gnist`, `hvisk`, `heim` | Unified multi-platform SemVer | `vX.Y.Z`, `vX.Y.Z-rc.N` | Desktop, Android `versionName`, iOS `CFBundleShortVersionString`, CLI, and GitHub Release share one `X.Y.Z`. Pre-releases publish to GitHub Pre-releases and never overwrite `stable` `latest.json`. |
| **Mobile Build Numbers** | All Android & iOS apps | Deterministic from SemVer | `MAJOR * 1_000_000 + MINOR * 1_000 + PATCH` | E.g. `0.2.0` -> `2000`, `1.6.2` -> `1006002`. Always strictly greater than prior live `versionCode`s. |
| **Wire Protocols & Storage** | All Iroh & SQLite apps | Decoupled integer versions | `/atlify/<slug>/<proto>/1`, `PRAGMA user_version` | Never tie peer compatibility to app SemVer. Increment ALPN integer only on breaking wire changes and accept `N` + `N-1` during overlap windows. DB migrations are forward-only and non-destructive. |
| **Reusable CI Workflows** | `.github` | Floating major tag | `@v1` (tracks latest `v1.x.y`) | Callers pin `@v1` for automatic non-breaking CI & `mbx` updates; breaking inputs bump `@v2`. |
| **Relay Ops & Standards** | `relay`, `standards` | Ops SemVer / Living `main` | `v1.x.y` (`relay`), `RFC-NNNN` (`standards`) | `relay` tags ops/agent releases independently of pinned `iroh-relay` versions; `standards` evolves continuously on `main`. |

Use [`scripts/bump-version.sh`](./scripts/bump-version.sh) to bump Rust, Android, and iOS versions before tagging. Start with `--dry-run`, refresh affected Cargo lockfiles, and review the full diff. Check that every published build number increases. Pre-release suffixes share the stable build number.

---

## 2. Branching Strategy (Trunk-Based Development)

Use one trunk per repository.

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
   - The final commit must have the exact author and committer defined in [AGENTS.md](AGENTS.md), without any co-author trailers. Hosted merges may substitute profile or service identities. Leave integration to the maintainer if the final metadata cannot be guaranteed. A maintainer can prepare and check a single local squash before updating the protected branch through an authorized path.
5. **Releasing from main**
   - Land a reviewed version change, then tag the verified revision on `main` with `vX.Y.Z`. Check the product-specific signing workflow and assets.
   - Use an on-demand `release/vX.Y` branch for a post-1.0 emergency fix to an older supported version.
6. **Cross-repo dependency order:**
   - Merge and tag `sdk` / `android` / `apple` *first*, then open the consuming app PR pinning the new tag.
