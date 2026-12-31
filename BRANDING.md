# Atlify Labs — Naming & Brand Guide

## Philosophy

Atlify builds calm, transparent, offline-first replacements for everyday SaaS. Our naming reflects two audiences cleanly:

1. **Developers & infrastructure:** Plain, boring, immediately legible English.
2. **Humans using our apps:** Short, memorable, ASCII-only Norwegian words — paired with calm, plain-English launcher labels on minimalist E-Ink phones.

## Repository Naming Rules

- **No org-name stutter:** Repositories live under `atlifylabs/<slug>` (future `atlify/<slug>`), never `atlifylabs/atlify-<slug>`.
- **Infrastructure & platform repos (English):** `.github`, `standards`, `web`, `sdk`, `android`, `apple`, `relay`.
- **Product repos (ASCII-only Norwegian, 1–2 syllables, no `æ/ø/å`):** Effortless to type in URLs (`atlify.com/<slug>`), CLIs, Cargo packages, and Iroh ALPNs (`/atlify/<slug>/<proto>/1`).

## Official Product Registry

### Wave 1 (Active)

| Repo / Brand | Norwegian Meaning | Phone Label | Category | License | Android `applicationId` |
|---|---|---|---|---|---|
| **`skriv`** | *write* / written note | Messages *(or Skriv)* | SMS/MMS + P2P Desktop | `Apache-2.0` | `com.atlify.skriv` |
| **`tavle`** | *board / slate* | Board | P2P Agent & Human Workspace | `Apache-2.0` | `com.atlify.tavle` |
| **`lytt`** | *listen* | Music *(or Audio)* | Cross-Device Music & Podcast Player | `Apache-2.0` | `com.atlify.lytt` |
| **`heim`** | *home* | — *(headless daemon)* | Always-On Encrypted Home Node (Pi / Lightsail) | `Apache-2.0` | — |
| **`gnist`** | *spark* | Car | Offline BLE Tesla Phone Key | `Apache-2.0` | `com.kongeskog.car` *(live continuity)* |
| **`hvisk`** | *whisper* | Signal *(or Hvisk)* | E-Ink Signal Client | `GPL-3.0` | `com.kongeskog.still` *(live Device 1 continuity)* |

### Reserved Names (Wave 2–4)

`kilde` (app store), `ark` (docs/notes), `hvelv` (file vault), `brev` (mail), `tid` (calendar), `folk` (contacts), `glimt` (photos), `bil` (future open multi-make vehicle platform).

## Domain Anchoring (Rename-Proofing)

Never hardcode `github.com/atlifylabs/...` into compiled apps or wire protocols. Anchor every durable identifier to **`atlify.com`**:

| Surface | Canonical Identifier |
|---|---|
| Desktop update manifests | `https://releases.atlify.com/<slug>/latest.json` |
| Iroh relay cluster | `https://relay-us-west.atlify.com`, `https://relay-eu-central.atlify.com` |
| Relay discovery TXT | `relays.atlify.com` |
| Public status dashboard | `https://status.atlify.com` |
| Iroh protocol ALPNs | `/atlify/<slug>/<proto>/<version>` |
| Rust crate names | `atlify-*` (platform), `<slug>-*` (product) |
| Android / Maven coordinates | `com.atlify:*` (platform), `com.atlify.<slug>` (new apps) |
| Swift Package | `AtlifyKit` |

## Visual Identity, Logo & Web Presence

- **Logo & App Marks *(queued after Design Standards lock)*:** Clean geometric monochrome SVG mark that renders crisply at `16px` favicon, `512px` macOS/Windows icons, and pure `#000000`/`#FFFFFF` E-Ink splash/launcher screens without gradients or grey fills.
- **Official Website (`atlifylabs/web` → `atlify.com`):** Deployed via **Vercel CLI** to `atlify.com`. Follows the exact Atlify design language (Geist + Geist Mono, hairline borders, quiet monochrome Light/Dark/System, zero tracking/analytics) and also hosts the `releases.atlify.com/<slug>/latest.json` redirect router.
- **Public Attribution:** All public authorship, Git commits, signing certificates, and community listings use the **`kongeskog`** / **Atlify Labs** identity exclusively.
