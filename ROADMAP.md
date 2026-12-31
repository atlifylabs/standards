# Atlify Labs — SaaS for Humans Roadmap

Our mission is to replace centralized, account-gated, telemetry-heavy SaaS with fast, transparent, offline-first open-source software written in Rust and connected peer-to-peer over Iroh.

Every product below shares the same 4-layer platform stack:
1. **Transport & Identity (`atlify-net`, `atlify-identity`, `atlifylabs/relay`)**
2. **Offline-First Sync (`atlify-sync`: causal DAG, Loro CRDT, `iroh-blobs`)**
3. **Mobile FFI Bridge (`atlify-ffi` via BoltFFI 0.32)**
4. **Human-First UI (`atlify-gpui` desktop, `com.atlify:{eink-ui,ui}` Android, `AtlifyKit` iOS)**

---

## Wave 0 — Platform Foundation (In Progress)

- [x] GitHub organization live (`github.com/atlifylabs`)
- [x] Dual-region Iroh 1.7 relay cluster & zero-inbound status dashboard (`atlifylabs/relay`, `status.atlify.com`)
- [x] Org standards, reusable `mbx`-cached CI/release workflows (`atlifylabs/.github`, `atlifylabs/standards`)
- [ ] Shared Rust SDK workspace (`atlifylabs/sdk`)
- [ ] Shared Android library for E-Ink & standard Android (`atlifylabs/android`)
- [ ] Shared SwiftUI package for iOS (`atlifylabs/apple`)
- [ ] **Logo & Brand Mark** — crisp, E-Ink-native monochrome mark for Atlify Labs and product icons *(after design standards are finalized)*
- [ ] **Official Website (`atlifylabs/web` → `atlify.com`)** — clean, fast site built strictly to Atlify design standards (Geist + Geist Mono, quiet monochrome Light/Dark/System, live relay status, app showcase, docs, and `releases.atlify.com` update manifest router), deployed via **Vercel CLI** to `atlify.com`

---

## Wave 1 — Core Suite (Showcase & Migration)

| Product | Meaning | Replaces | Target Stack |
|---|---|---|---|
| **`skriv`** | *write* | Cloud SMS / Phone Link | Showcase vertical repo: Iroh 1.7 + Loro CRDT + `atlify-gpui` + `com.atlify:eink-ui` |
| **`tavle`** | *board* | Slack / Linear / Agent SaaS | Causal-DAG P2P collaboration for humans & AI agents (Desktop, CLI, iOS, Android) |
| **`lytt`** | *listen* | Spotify / Apple Podcasts | Ground-up Iroh + `iroh-blobs` rewrite of Ferry (E-Ink Android, Desktop, standard Android, iOS) |
| **`gnist`** | *spark* | Tesla Cloud App | Offline-first BLE Vehicle Command Protocol key & E-Ink remote (evolving from Calm Car) |
| **`hvisk`** | *whisper* | Heavy Signal clients | E-Ink Signal client (`GPL-3.0`, evolving from Still) |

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
