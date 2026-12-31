# Atlify Labs Standards

The shared engineering constitution, design system, protocol RFCs, product roadmap, and developer tooling for **Atlify Labs** (`atlify.com`).

## Contents

### Governance & Strategy
- [`AGENTS.md`](./AGENTS.md) — Org-wide engineering, privacy, testing, and AI agent rules
- [`BRANDING.md`](./BRANDING.md) — Two-layer Norwegian naming system & `atlify.com` domain anchoring
- [`VERSIONING.md`](./VERSIONING.md) — 4-layer SemVer/protocol versioning & Trunk-Based Development workflow
- [`ROADMAP.md`](./ROADMAP.md) — Wave 1–4 "SaaS for Humans" product roadmap

### Design System
- [`design/EINK.md`](./design/EINK.md) — E-Ink Mindful Design spec (Mudita Kompakt & monochrome displays)
- [`design/DESKTOP-GPUI.md`](./design/DESKTOP-GPUI.md) — Native Rust desktop design spec (Zed GPUI + GPUI Kit)
- [`design/MOBILE.md`](./design/MOBILE.md) — Cross-platform mobile architecture (E-Ink Android, standard Android, iOS SwiftUI)

### Protocol RFCs
- [`rfcs/RFC-0001-iroh-transport-and-relays.md`](./rfcs/RFC-0001-iroh-transport-and-relays.md) — Iroh 1.7+ transport, ALPN registry, and Atlify relay integration
- [`rfcs/RFC-0002-identity-and-pairing.md`](./rfcs/RFC-0002-identity-and-pairing.md) — Ed25519 identity, `atlify1_...` tickets, and E2E encryption
- [`rfcs/RFC-0003-releases-and-updates.md`](./rfcs/RFC-0003-releases-and-updates.md) — `releases.atlify.com` routing, minisign manifests, and deterministic mobile build numbers

### Templates & Workspace Scripts
- [`templates/rust-toolchain.toml`](./templates/rust-toolchain.toml) — Org-pinned Rust toolchain for cross-repo `mbx` cache sharing
- [`templates/gradle-libs.versions.toml`](./templates/gradle-libs.versions.toml) — Standardized Android/Kotlin/Compose version catalog
- [`scripts/link-local.sh`](./scripts/link-local.sh) — Enable/disable local Cargo `[patch]` links to sibling `../sdk`
- [`scripts/bump-version.sh`](./scripts/bump-version.sh) — Atomic multi-platform version bumper (Rust + Android `versionCode` + iOS)
- [`scripts/privacy-scan.sh`](./scripts/privacy-scan.sh) — Git-author, secret, and compiled-binary path-leak scanner

## License

Apache-2.0 — see [LICENSE](./LICENSE).
