# Atlify Roadmap

Atlify builds **the interconnected OS for humans**. Our offline-first apps keep your work on your devices. Sync peer to peer between E-Ink phones and desktops, or use a personal home node when your devices are online at different times.

Start with the [device and Home architecture](ARCHITECTURE.md). The [interactive routing explorer](design/network.html) runs offline after download.

The platform has four reusable layers. Products adopt the pieces they need. See the [workspace map](WORKSPACE.md) for current dependencies and release readiness.

1. Peer-to-peer transport and device identity (`atlify-net`, `atlify-identity`, `relay`)
2. Offline sync primitives (`atlify-sync`)
3. Language bindings and application-specific mobile bridges
4. Native UI (`atlify-gpui`, `com.atlify:eink-ui`, `com.atlify:ui`, `AtlifyKit`) and the SolidJS library (`@atlify/ui`)

---

## Wave 0 — Platform Foundation

- [x] [Atlify organization profile](https://github.com/atlifylabs)
- [x] Atlify network relays in two regions and a public status dashboard (`atlifylabs/relay`, `www.atlify.com/status`)
- [x] Org standards, reusable `mbx`-cached CI/release workflows (`atlifylabs/.github`, `atlifylabs/standards`)
- [x] Shared Rust SDK workspace (`atlifylabs/sdk` `v0.1.0`)
- [x] Shared Android library for E-Ink & standard Android (`atlifylabs/android` `v0.1.0`)
- [x] Shared SwiftUI package for iOS (`atlifylabs/apple` `v0.1.0`)
- [x] **Logo & Brand Mark** — crisp, E-Ink-native monochrome marks (`standards/assets/logos/*.svg`)
- [x] **Official Website (`atlifylabs/web` -> `atlify.com`)** — App pages, network status and release downloads (RFC-0003)
- [x] **Always-On Home Node (`atlifylabs/heim`)** — Self-hosted storage for encrypted records and files (`RFC-0004`)

---

## Wave 1 — Core Suite (Showcase & Migration)

| Product | Meaning | What it does |
|---|---|---|
| **`skriv`** | *write* | Send SMS and MMS on an E-Ink phone and finish a draft on desktop. |
| **`tavle`** | *board* | Share conversations, tasks and files with people and AI agents in a decentralized workspace. |
| **`lytt`** | *listen* | Play music and podcasts offline and sync queues, playlists and listening progress across devices. |
| **`heim`** | *home* | Hold encrypted changes on a personal node until another device comes online. |
| **`gnist`** | *spark* | Unlock a compatible car offline and manage climate and charging from an E-Ink phone. |
| **`hvisk`** | *whisper* | Exchange private messages and make voice calls on E-Ink Android phones. |

---

### Next integration milestones

- [ ] Exercise app signing and update verification with clean installs and older clients. Keep manual downloads available.
- [ ] Run an ambient E-Ink display from a local aggregate Heim snapshot. Show the last successful observation time and handle stale readings.
- [x] Demonstrate encrypted catch-up with two disposable clients, a restarted Heim 0.2 daemon and conflicting Ark revisions. See [RFC-0004](rfcs/RFC-0004-personal-home-node.md).
- [x] Exercise opt-in playback checkpoints in Lytt, text-only draft histories in Skriv, and Markdown revisions in Ark with isolated clients. These are development previews. Existing peer paths remain available.
- [ ] Pilot recovery, key rotation, bounded history and interrupted transfers on a test home before enabling sync with personal data.
- [ ] Validate a recovery checkpoint and key rotation before enabling a personal archive or inviting additional users.

## Wave 2 — Independent Ecosystem

| Product | Meaning | Plan |
|---|---|---|
| **`kilde`** | *source / wellspring* | Install and verify Android apps and updates on E-Ink devices without an account. |
| **E-Ink utilities** | | Evaluate migrating `kalmer`, `chess-plus-plus`, `knock`, `airgap` and `dowse`. |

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

## Wave 3 — Personal apps

| Product | Meaning | Plan |
|---|---|---|
| **`ark`** | *paper* | Write Markdown notes offline and review revisions across devices with optional Heim sync. |
| **`hvelv`** | *vault* | Transfer encrypted files peer to peer and resume interrupted transfers. |
| **`brev`** | *letter* | Read and draft mail offline on E-Ink phones and desktops using IMAP or JMAP. |
| **`tid`** | *time* | View schedules offline, sync events peer to peer and connect to CalDAV calendars. |
| **`folk`** | *people* | Keep a private address book for Skriv and Brev with optional CardDAV support. |
| **`glimt`** | *glimpse* | Back up an encrypted photo library to your own devices and browse it on E-Ink. |

---

## Wave 4 — Open Hardware & Mobility

| Product | Meaning | Plan |
|---|---|---|
| **`bil`** *(reserved)* | *car* | Explore offline vehicle controls, diagnostics and Bluetooth keys across multiple makes. |
