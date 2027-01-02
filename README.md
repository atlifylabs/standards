# <picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/atlifylabs/standards/main/assets/logos/atlify-dark.svg"><img src="https://raw.githubusercontent.com/atlifylabs/standards/main/assets/logos/atlify-light.svg" width="40" height="40" align="center" alt=""></picture> Atlify Standards

> Design guidelines, protocol specifications, engineering practices and the Atlify roadmap.

[atlify.com](https://atlify.com) · [Roadmap](./ROADMAP.md) · [Relay Status](https://atlify.com/status) · `Apache-2.0`

---

## Governance & Strategy

| Document | Scope |
|---|---|
| [`ARCHITECTURE.md`](./ARCHITECTURE.md) | Device roles, direct sessions, optional Heim replication and recovery |
| [`WORKSPACE.md`](./WORKSPACE.md) | Repository map, current integrations, release gaps, and cross-repo checks |
| [`AGENTS.md`](./AGENTS.md) | Org-wide engineering, privacy, testing, and AI agent rules |
| [`BRANDING.md`](./BRANDING.md) | [Public descriptions](./BRANDING.md#public-descriptions), naming registry and domain conventions |
| [`VERSIONING.md`](./VERSIONING.md) | SemVer/protocol versioning and Trunk-Based Development workflow |
| [`RELEASING.md`](./RELEASING.md) | Centralized release runbook, per-repo secrets matrix, artifact standards, and CI verification |
| [Transport guide](./IROH.md) | Peer-to-peer connections, relay wiring, local discovery and mobile integration |
| [`ROADMAP.md`](./ROADMAP.md) | Multi-wave product roadmap (`skriv` through `bil`) |

## Design Systems

| Document | Platform |
|---|---|
| [`DESIGN.md`](./DESIGN.md) | Canonical design tokens and interaction rules |
| [`design/EINK.md`](./design/EINK.md) | E-Ink layouts and controls for monochrome displays |
| [`design/DESKTOP-GPUI.md`](./design/DESKTOP-GPUI.md) | Native desktop design with `atlify-gpui` |
| [`design/MOBILE.md`](./design/MOBILE.md) | Cross-platform mobile architecture (`com.atlify:*` and `AtlifyKit`) |
| [`design/WEB.md`](./design/WEB.md) | SolidJS web standard (`@atlify/ui`), quiet copy voice, and editorial screenshot rules |
| [`design/README-STANDARD.md`](./design/README-STANDARD.md) | Canonical developer-oriented Markdown design standard |

## Protocol RFCs

| RFC | Topic |
|---|---|
| [`RFC-0001`](./rfcs/RFC-0001-iroh-transport-and-relays.md) | Peer-to-peer transport, protocol identifiers and Atlify relay integration |
| [`RFC-0002`](./rfcs/RFC-0002-identity-and-pairing.md) | Ed25519 identity, `atlify1_...` tickets, and end-to-end encryption |
| [`RFC-0003`](./rfcs/RFC-0003-releases-and-updates.md) | `releases.atlify.com` routing, minisign manifests, and deterministic mobile build numbers |
| [`RFC-0004`](./rfcs/RFC-0004-personal-home-node.md) | Heim storage for encrypted changes between devices |
| [`RFC-0005`](./rfcs/RFC-0005-offline-files.md) | Offline files, streaming and independent downloads in Lytt and future Ark attachments |

## Brand Assets & Scripts

- `assets/logos/`: Monochrome geometric SVGs (`atlify.svg`, `skriv.svg`, `tavle.svg`, `lytt.svg`, `heim.svg`, `gnist.svg`, `hvisk.svg`) and 512px profile images (`atlify-avatar-dark.png`, `atlify-avatar-light.png`).
- `templates/`: Pinned `rust-toolchain.toml` (`1.100.1`) and `gradle-libs.versions.toml`.
- `scripts/`: `link-local.sh`, `bump-version.sh`, `check-workspace.py`, and `privacy-scan.sh`.

## License

Apache-2.0. See [LICENSE](./LICENSE).
