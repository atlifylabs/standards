# Atlify: Naming & Brand Guide

## Philosophy

Atlify builds the interconnected OS for humans: calm, open-source, offline-first software written in Rust across E-Ink phones, native desktops, mobile devices, and always-on home nodes.

Our naming serves two audiences cleanly:

1. **Developers & infrastructure:** Plain, immediately legible English (`sdk`, `android`, `apple`, `web`, `relay`, `standards`).
2. **Human-facing apps:** Short, memorable, ASCII-only Norwegian words paired with consistent launcher labels on minimalist E-Ink phones.

## Repository Naming & Description Standard

- **No org-name stutter:** Repositories live under `atlifylabs/<slug>` (future `atlify/<slug>`), never `atlifylabs/atlify-<slug>`.
- **GitHub description format for Norwegian product repos:** Always start with the English translation followed by the Norwegian name in parentheses, separated by a middot (`·`):
  ```text
  <Translation> (<norwegian>) · <Concise technical description>
  ```
  Examples:
  - `Write (skriv) · Minimal E-Ink SMS & MMS paired peer-to-peer over Iroh 1.7 to a native GPUI desktop client`
  - `Board (tavle) · Peer-to-peer collaboration workspace for humans and AI agents over Iroh 1.7`
  - `Listen (lytt) · Cross-device offline-first music and podcast player with synced queues over Iroh 1.7`
  - `Home (heim) · Always-on encrypted personal home node for Raspberry Pi or Lightsail over Iroh 1.7`
  - `Spark (gnist) · Offline-first Bluetooth Low Energy Tesla phone key and E-Ink remote`
  - `Whisper (hvisk) · Minimal monochrome E-Ink Signal client for Mudita Kompakt (GPL-3.0)`
- **GitHub homepage URL:** Every product repository links to `https://atlify.com/<slug>`; platform libraries link to `https://atlify.com/#platform`; `relay` links to `https://atlify.com/status`; `web` and `.github` link to `https://atlify.com`.

## Official Product Registry

### Wave 1 (Active)

| Repo / Brand | Translation | Phone Label | Category | License | Android `applicationId` |
|---|---|---|---|---|---|
| **`skriv`** | Write | Skriv | SMS/MMS + P2P Desktop | `Apache-2.0` | `com.atlify.skriv` |
| **`tavle`** | Board | *(no Android build)* | P2P Agent & Human Workspace | `Apache-2.0` | `com.atlify.tavle` *(reserved)* |
| **`lytt`** | Listen | Lytt | Cross-Device Music & Podcast Player | `Apache-2.0` | `com.atlify.lytt` |
| **`heim`** | Home | *(headless daemon)* | Always-On Encrypted Home Node | `Apache-2.0` | *(none)* |
| **`gnist`** | Spark | Gnist | Offline BLE Tesla Phone Key | `Apache-2.0` | `com.kongeskog.car` *(live continuity)* |
| **`hvisk`** | Whisper | Hvisk | E-Ink Signal Client | `GPL-3.0` | `com.kongeskog.still` *(live continuity)* |

### Reserved Names (Wave 2–4)

`kilde` (Source, app store), `ark` (Sheet, docs/notes), `hvelv` (Vault, file vault), `brev` (Letter, mail), `tid` (Time, calendar), `folk` (People, contacts), `glimt` (Glimpse, photos), `bil` (Car, future open multi-make vehicle platform).

## Domain Anchoring (Rename-Proofing)

Anchor new identifiers to **`atlify.com`**. See [RFC-0001](rfcs/RFC-0001-iroh-transport-and-relays.md) for existing Skriv wire names and [RFC-0003](rfcs/RFC-0003-releases-and-updates.md) for product-specific update formats.

| Surface | Canonical Identifier |
|---|---|
| Official website & app pages | `https://atlify.com`, `https://atlify.com/<slug>` |
| Public relay status & API | `https://atlify.com/status`, `https://www.atlify.com/api/{metrics,ingest,badge.svg}` |
| Desktop update manifests | `https://releases.atlify.com/<slug>/latest.json` |
| Iroh relay cluster | `https://relay-us-west.atlify.com`, `https://relay-eu-central.atlify.com` |
| Relay discovery TXT | `relays.atlify.com` |
| Iroh protocol ALPNs | `/atlify/<slug>/<proto>/<version>` |
| Rust crates | `atlify-*` (platform), `<slug>-*` (product) |
| Android / Maven coordinates | `com.atlify:*` (platform), `com.atlify.<slug>` (new apps) |
| Apple Swift Package | `AtlifyKit` |
| SolidJS Web UI package | `@atlify/ui` (in `atlifylabs/web/packages/ui`) |

## Visual Identity & Logo

- **Master Mark (`assets/logos/atlify.svg`, Hex Node):** Isometric hexagonal `@` mesh enclosing a central peer core, rendered from pure strokes (`currentColor`, zero gradients or grey fills) so it scales cleanly from 16px favicons to 512px avatars (`atlify-avatar-dark.png`, `atlify-avatar-light.png`) for GitHub, `x.com/atlify`, and E-Ink displays.
- **Public Attribution:** Use `kongeskog` for author and committer, with no additional attribution trailers. Keep product branding separate from Git identity. Preserve the signing lineage of every shipped app.
