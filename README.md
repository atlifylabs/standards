# <picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/atlifylabs/standards/main/assets/logos/atlify-dark.svg"><img src="https://raw.githubusercontent.com/atlifylabs/standards/main/assets/logos/atlify-light.svg" width="40" height="40" align="center" alt=""></picture> Atlify Standards

> Shared engineering constitution, design systems, protocol RFCs, product roadmap, brand marks, and workspace scripts for Atlify.

[atlify.com](https://atlify.com) · [Roadmap](./ROADMAP.md) · [Relay Status](https://atlify.com/status) · `Apache-2.0`

---

## Governance & Strategy

| Document | Scope |
|---|---|
| [`ARCHITECTURE.md`](./ARCHITECTURE.md) | Device roles, direct sessions, optional Heim replication and recovery |
| [`WORKSPACE.md`](./WORKSPACE.md) | Repository map, current integrations, release gaps, and cross-repo checks |
| [`AGENTS.md`](./AGENTS.md) | Org-wide engineering, privacy, testing, and AI agent rules |
| [`BRANDING.md`](./BRANDING.md) | Norwegian naming registry, GitHub description format, and `atlify.com` domain anchoring |
| [`VERSIONING.md`](./VERSIONING.md) | SemVer/protocol versioning and Trunk-Based Development workflow |
| [`RELEASING.md`](./RELEASING.md) | Centralized release runbook, per-repo secrets matrix, artifact standards, and CI verification |
| [`IROH.md`](./IROH.md) | Iroh 1.7+ P2P transport conventions, relay wiring, mDNS LAN discovery, and mobile FFI checklist |
| [`ROADMAP.md`](./ROADMAP.md) | Multi-wave product roadmap (`skriv` through `bil`) |

## Design Systems

| Document | Platform |
|---|---|
| [`DESIGN.md`](./DESIGN.md) | Canonical design tokens and interaction rules |
| [`design/EINK.md`](./design/EINK.md) | E-Ink Mindful Design spec (Mudita Kompakt and monochrome displays) |
| [`design/DESKTOP-GPUI.md`](./design/DESKTOP-GPUI.md) | Native Rust desktop spec (Zed GPUI + `atlify-gpui`) |
| [`design/MOBILE.md`](./design/MOBILE.md) | Cross-platform mobile architecture (`com.atlify:*` and `AtlifyKit`) |
| [`design/WEB.md`](./design/WEB.md) | SolidJS web standard (`@atlify/ui`), quiet copy voice, and editorial screenshot rules |
| [`design/README-STANDARD.md`](./design/README-STANDARD.md) | Canonical developer-oriented Markdown design standard |

## Protocol RFCs

| RFC | Topic |
|---|---|
| [`RFC-0001`](./rfcs/RFC-0001-iroh-transport-and-relays.md) | Iroh 1.7+ transport, ALPN registry, and Atlify relay integration |
| [`RFC-0002`](./rfcs/RFC-0002-identity-and-pairing.md) | Ed25519 identity, `atlify1_...` tickets, and end-to-end encryption |
| [`RFC-0003`](./rfcs/RFC-0003-releases-and-updates.md) | `releases.atlify.com` routing, minisign manifests, and deterministic mobile build numbers |
| [`RFC-0004`](./rfcs/RFC-0004-personal-home-node.md) | Always-on encrypted personal home node (`heim`) for Raspberry Pi and Lightsail |

## Brand Assets & Scripts

- `assets/logos/`: Monochrome geometric SVGs (`atlify.svg`, `skriv.svg`, `tavle.svg`, `lytt.svg`, `heim.svg`, `gnist.svg`, `hvisk.svg`) and 512px GitHub avatar PNGs (`atlify-avatar-dark.png`, `atlify-avatar-light.png`).
- `templates/`: Pinned `rust-toolchain.toml` (`1.100.1`) and `gradle-libs.versions.toml`.
- `scripts/`: `link-local.sh`, `bump-version.sh`, `check-workspace.py`, and `privacy-scan.sh`.

## License

Apache-2.0. See [LICENSE](./LICENSE).
