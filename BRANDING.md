# Atlify: Naming & Brand Guide

## Philosophy

Atlify builds the interconnected OS for humans. Our open-source apps keep work available offline on E-Ink phones, desktops and mobile devices. A personal home node can hold encrypted changes between sessions.

1. Give developer tools and infrastructure plain English names (`sdk`, `android`, `apple`, `web`, `relay`, `standards`).
2. Give apps short, memorable, ASCII-only Norwegian names. Use the same names for launcher labels on E-Ink phones.

## Public descriptions

Lead with what someone can do with the project and where it works. Apply this to repository and package descriptions, README introductions, the organization profile, product pages, captions, search previews and roadmap summaries.

- Keep other companies, organizations, product brands, device models and dependency names out of marketing copy. Familiar platforms such as Android, Apple, iOS, macOS, Linux and Windows are fine when relevant.
- Use **offline-first**, **peer-to-peer**, **decentralized**, **private**, **E-Ink**, **e-paper** or **minimalist** where they accurately describe the experience. Say what works offline and what still needs a connection or account.
- Use **Atlify network** for connections between devices and **Atlify protocol** for rules defined by Atlify. Describe the specific feature when apps use different protocols.
- Give exact names and versions in technical sections when readers need them for compatibility, setup, architecture, troubleshooting or attribution. Keep license notices, identifiers and working commands intact.

## Repository naming and descriptions

Use `atlifylabs/<slug>` (future `atlify/<slug>`) and omit a redundant `atlify-` prefix. Use the capitalized Norwegian name and its English meaning in parentheses once in the README heading. Start the repository description with the same pair and a middle dot.

- `Skriv (Write) · Text from your E-Ink phone or desktop with peer-to-peer sync for SMS, MMS and drafts`
- `Tavle (Board) · A decentralized workspace where people and AI agents share conversations, files and tasks`
- `Lytt (Listen) · An offline-first music and podcast player that syncs playlists, queues and playback position across devices`
- `Heim (Home) · A self-hosted node that keeps encrypted changes available when your devices are online at different times`
- `Gnist (Spark) · An offline Bluetooth phone key and E-Ink remote for compatible vehicles`
- `Hvisk (Whisper) · Private messaging and voice calls in a minimalist interface for E-Ink Android phones`

Link product repositories to `https://atlify.com/<slug>` and platform libraries to `https://atlify.com/#platform`. Use `https://atlify.com/status` for `relay` and `https://atlify.com` for `web` and `.github`.

## Official Product Registry

### Wave 1 (Active)

| Repo / Brand | Translation | Phone Label | Category | License | Android `applicationId` |
|---|---|---|---|---|---|
| **`skriv`** | Write | Skriv | SMS/MMS + P2P Desktop | `Apache-2.0` | `com.atlify.skriv` |
| **`tavle`** | Board | *(no Android build)* | P2P Agent & Human Workspace | `Apache-2.0` | `com.atlify.tavle` *(reserved)* |
| **`lytt`** | Listen | Lytt | Cross-Device Music & Podcast Player | `Apache-2.0` | `com.atlify.lytt` |
| **`heim`** | Home | *(headless daemon)* | Always-On Encrypted Home Node | `Apache-2.0` | *(none)* |
| **`gnist`** | Spark | Gnist | Offline Bluetooth Phone Key | `Apache-2.0` | `com.atlify.gnist` |
| **`hvisk`** | Whisper | Hvisk | Private E-Ink Messaging and Calls | `GPL-3.0` | `com.atlify.hvisk` |

### Reserved Names (Wave 2–4)

`kilde` (Source, app store), `ark` (Paper, Markdown notes), `hvelv` (Vault, file vault), `brev` (Letter, mail), `tid` (Time, calendar), `folk` (People, contacts), `glimt` (Glimpse, photos), `bil` (Car, future open multi-make vehicle platform).

## Domain Anchoring (Rename-Proofing)

Anchor new identifiers to **`atlify.com`**. See [RFC-0001](rfcs/RFC-0001-iroh-transport-and-relays.md) for existing Skriv wire names and [RFC-0003](rfcs/RFC-0003-releases-and-updates.md) for product-specific update formats.

| Surface | Canonical Identifier |
|---|---|
| Official website & app pages | `https://atlify.com`, `https://atlify.com/<slug>` |
| Public relay status & API | `https://atlify.com/status`, `https://www.atlify.com/api/{metrics,ingest,badge.svg}` |
| Desktop update manifests | `https://releases.atlify.com/<slug>/latest.json` |
| Atlify network relays | `https://relay-us-west.atlify.com`, `https://relay-eu-central.atlify.com` |
| Relay discovery TXT | `relays.atlify.com` |
| Atlify protocol identifiers (ALPNs) | `/atlify/<slug>/<proto>/<version>` |
| Rust crates | `atlify-*` (platform), `<slug>-*` (product) |
| Android / Maven coordinates | `com.atlify:*` (platform), `com.atlify.<slug>` (new apps) |
| Apple Swift Package | `AtlifyKit` |
| Web UI package | `@atlify/ui` (in `atlifylabs/web/packages/ui`) |

## Visual Identity & Logo

- **Master Mark (`assets/logos/atlify.svg`, Hex Node):** Isometric hexagonal `@` mesh enclosing a central peer core, rendered from pure strokes (`currentColor`, zero gradients or grey fills) so it scales cleanly from 16px favicons to 512px avatars (`atlify-avatar-dark.png`, `atlify-avatar-light.png`) for profiles and E-Ink displays.
- **Public Attribution:** Use `kongeskog` for author and committer, with no additional attribution trailers. Keep product branding separate from Git identity. Preserve the signing lineage of every shipped app.
