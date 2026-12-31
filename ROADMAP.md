# Atlify Labs Roadmap

Atlify builds **the interconnected OS for humans**: open-source, offline-first software written in Rust and synced peer-to-peer over Iroh across E-Ink phones, desktops, mobile devices, and your own always-on home node.

Every product below shares the same 4-layer platform stack:
1. **Transport & Identity (`atlify-net`, `atlify-identity`, `atlifylabs/relay`)**
2. **Offline-First Sync (`atlify-sync`: causal DAG, Loro CRDT, `iroh-blobs`)**
3. **Mobile FFI Bridge (`atlify-ffi` via BoltFFI 0.32)**
4. **Human-First UI (`atlify-gpui` desktop, `com.atlify:{eink-ui,ui}` Android, `AtlifyKit` iOS)**

---

## Wave 0 — Platform Foundation (Complete)

- [x] GitHub organization live (`github.com/atlifylabs`)
- [x] Dual-region Iroh 1.7 relay cluster & zero-inbound status dashboard (`atlifylabs/relay`, `status.atlify.com`)
- [x] Org standards, reusable `mbx`-cached CI/release workflows (`atlifylabs/.github`, `atlifylabs/standards`)
- [x] Shared Rust SDK workspace (`atlifylabs/sdk` `v0.1.0`)
- [x] Shared Android library for E-Ink & standard Android (`atlifylabs/android` `v0.1.0`)
- [x] Shared SwiftUI package for iOS (`atlifylabs/apple` `v0.1.0`)
- [x] **Logo & Brand Mark** — crisp, E-Ink-native monochrome marks (`standards/assets/logos/*.svg`)
- [x] **Official Website (`atlifylabs/web` -> `atlify.com`)** — SolidJS + Vite deployed via Vercel CLI to `atlify.com` with RFC-0003 release router
- [x] **Always-On Home Node (`atlifylabs/heim`)** — encrypted blind replica & blob sync daemon for Raspberry Pi or Lightsail (`RFC-0004`)

---

## Wave 1 — Core Suite (Showcase & Migration)

| Product | Meaning | Replaces | Target Stack |
|---|---|---|---|
| **`skriv`** | *write* | Cloud SMS / Phone Link | E-Ink SMS & MMS synced peer-to-peer to desktop GPUI with live Loro draft handoff |
| **`tavle`** | *board* | Slack / Linear / Agent SaaS | Causal-DAG P2P workspace for humans and AI agents (Desktop, CLI, iOS, Android) |
| **`lytt`** | *listen* | Spotify / Apple Podcasts | Full cross-device music & podcast player with synced queues, playlists, playback handoff, and Iroh blob sync |
| **`heim`** | *home* | iCloud / Proprietary Sync Clouds | Always-on encrypted home node for Raspberry Pi or Lightsail keeping every Atlify app in sync while devices sleep |
| **`gnist`** | *spark* | Tesla Cloud App | Offline-first BLE Vehicle Command Protocol key and E-Ink remote |
| **`hvisk`** | *whisper* | Heavy Signal clients | E-Ink Signal client (`GPL-3.0`) |

---

## Wave 2 — Independent Ecosystem

| Product | Meaning | Replaces | Notes |
|---|---|---|---|
| **`kilde`** | *source / wellspring* | Google Play / proprietary app stores | Account-free E-Ink app store, SHA-256 verifier & updater (evolving from InkWell) |
| **Kompakt Classics** | — | Stock phone utilities | Evaluate migrating `kalmer`, `chess-plus-plus`, `knock`, `airgap`, `dowse` |

---

## Wave 3 — Core SaaS Replacements

| Product | Meaning | Replaces | Core Primitives |
|---|---|---|---|
| **`ark`** | *sheet of paper* | Notion / Google Docs / Obsidian Sync | `atlify-sync (crdt, dag)` local-first Markdown & collaborative docs |
| **`hvelv`** | *vault* | Dropbox / Google Drive / iCloud Drive | `atlify-sync (blobs)` + `atlify-identity` E2E encrypted P2P file vault |
| **`brev`** | *letter* | Gmail / Superhuman | Offline-first IMAP/JMAP mail client (E-Ink + Desktop GPUI) |
| **`tid`** | *time* | Google Calendar / Fantastical | Local-first P2P calendar & scheduling (CalDAV + Iroh sync) |
| **`folk`** | *people* | Google Contacts / Personal CRM | Local-first P2P address book (CardDAV + Iroh sync, feeds `skriv`/`brev`) |
| **`glimt`** | *glimpse* | Google Photos / iCloud Photos | Local-first P2P encrypted photo library (`iroh-blobs` + E-Ink viewer) |

---

## Wave 4 — Open Hardware & Mobility

| Product | Meaning | Replaces | Notes |
|---|---|---|---|
| **`bil`** *(reserved)* | *car* | Automaker cloud subscriptions | Open, multi-make offline-first vehicle / OBD / BLE key platform |
