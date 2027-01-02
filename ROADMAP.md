# Atlify Roadmap

Atlify builds **the interconnected OS for humans**: open-source, offline-first software written in Rust and synced peer-to-peer over Iroh across E-Ink phones, desktops, mobile devices, and your own always-on home node.

Start with the [device and Home architecture](ARCHITECTURE.md). The [interactive routing explorer](design/network.html) runs offline after download.

The platform has four reusable layers. Products adopt the pieces they need. See the [workspace map](WORKSPACE.md) for current dependencies and release readiness.

1. Iroh transport and identity (`atlify-net`, `atlify-identity`, `relay`)
2. Offline sync primitives (`atlify-sync`)
3. Language bindings and application-specific mobile bridges
4. Native UI (`atlify-gpui`, `com.atlify:eink-ui`, `com.atlify:ui`, `AtlifyKit`) and the SolidJS library (`@atlify/ui`)

---

## Wave 0 — Platform Foundation

- [x] GitHub organization live (`github.com/atlifylabs`)
- [x] Dual-region Iroh 1.7 relay cluster & zero-inbound status dashboard (`atlifylabs/relay`, `www.atlify.com/status`)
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
| **`heim`** | *home* | iCloud / Proprietary Sync Clouds | Always-on encrypted home node for Raspberry Pi or Lightsail with planned asynchronous catch-up for participating apps |
| **`gnist`** | *spark* | Tesla Cloud App | Offline-first BLE Vehicle Command Protocol key and E-Ink remote |
| **`hvisk`** | *whisper* | Heavy Signal clients | E-Ink Signal client (`GPL-3.0`) |

---

### Next integration milestones

- [ ] Exercise app signing and update verification with clean installs and older clients. Keep manual downloads available.
- [ ] Run an ambient E-Ink display from a local aggregate Heim snapshot. Show the last successful observation time and handle stale readings.
- [x] Demonstrate encrypted catch-up with two disposable clients, a restarted Heim 0.2 daemon and conflicting Ark revisions. See [RFC-0004](rfcs/RFC-0004-personal-home-node.md).
- [x] Exercise opt-in playback checkpoints in Lytt, text-only draft histories in Skriv, and Markdown revisions in Ark with isolated clients. These are development previews. Existing peer paths remain available.
- [ ] Pilot recovery, key rotation, bounded history and interrupted transfers on a test home before enabling sync with personal data.
- [ ] Validate a recovery checkpoint and key rotation before enabling a personal archive or inviting additional users.

## Wave 2 — Independent Ecosystem

| Product | Meaning | Replaces | Notes |
|---|---|---|---|
| **`kilde`** | *source / wellspring* | Google Play / proprietary app stores | Account-free E-Ink app store, SHA-256 verifier & updater (evolving from InkWell) |
| **Kompakt Classics** | — | Stock phone utilities | Evaluate migrating `kalmer`, `chess-plus-plus`, `knock`, `airgap`, `dowse` |

---

## Personal utilities and handoff

These are working names. Sequence the first prototypes by which user problem and network behavior they exercise. Existing clients remain independently useful.

| Order | Proposal | First useful experience | Home policy |
|---|---|---|---|
| 1 | **Ark (Paper)** | Write notes offline and review conflicting Markdown revisions on another device. | Optional history per notebook. |
| 2 | **Liste (List)** | A personal to-do list with one-tap completion, reopen, due dates and offline edits. | Optional task history. Reminders run on chosen devices. |
| 3 | **Slipp (Drop)** | Offer a nearby file to a verified device, accept, transfer and resume. | Direct first. Add a deliberate *Deliver later* option after expiry and quotas work. |
| 4 | **Utklipp (Clippings)** | Save and retrieve selected clipboard items across devices. | Persist explicit saves only. Require clear-all, retention and sensitive-item controls. |
| 5 | **Skjerm (Screen)** | View a trusted remote desktop. Request keyboard or pointer control separately. | Live session only. Disconnect on lock and expose a local stop control. |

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
