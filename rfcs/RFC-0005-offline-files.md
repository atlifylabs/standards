# RFC-0005 — Offline files across Atlify devices

**Proposal with Lytt desktop and Android previews.** A person with one phone and no home can still own and use their library. Adding a computer gives them another place to play or save a track. Adding [Heim](RFC-0004-personal-home-node.md) makes an approved backup available when the original device is asleep.

## One track on three devices

Mina imports a recording on her laptop. When her paired phone connects, it lists the recording. **Play** streams it from the laptop. **Download for offline** saves a verified copy on the phone. The laptop can play recordings from the phone the same way. Neither device has to send files manually or reserve space for the entire library.

Mina approves **Lytt audio** and enables backup. When Heim acknowledges the recording, she can close her laptop and stream it from home. When the laptop and Heim are both unreachable, the phone still shows the catalog and plays its own copies.

Under **Connected devices & apps**, use the role a person recognizes, such as **Phone**, **Computer** or **Heim (Atlify Home)**. Separate pairing, backup permission and individual offline downloads. An app must work without a home.

In Ark the same decisions apply to a PDF attached to a note. Sync the note and attachment reference promptly. Opening page 50 may need only a few parts. **Download for offline** downloads the whole document. Text in the note stays readable even if every copy of the PDF is unreachable. This is a design for Ark. Its current sync covers notes only.

## What a row has to tell you

A record in a catalog, a durable copy and a route to that copy are three independent facts. Keep the catalog visible when every remote device is asleep. Never infer that a backup succeeded from the existence of a local queue entry.

| Evidence | Row | Primary action | Optional action |
| --- | --- | --- | --- |
| Complete local copy | On this device | Play or open locally | Manage storage |
| Complete local copy and acknowledged backup | Here + Heim | Play locally | Manage storage |
| Connected paired player with a matching track | From phone or From computer | Request the current revision | Download for offline |
| Confirmed backup and recently reachable home | From Heim | Request authenticated parts | Download for offline |
| Last copy was remote and unreachable | Phone, computer or Heim offline | Show how to reconnect | Retry sync |
| Only some bytes received | Saving | Continue the transfer where supported | Retry after interruption |
| Local path lost and no backup known | Missing file | Find or reimport | Keep metadata |

A source indicator is a hint. Opening must check the actual file, permission and revision. Never stitch pieces from two different revisions. Prefer local, then a reachable paired device, then Heim. For an active session report the actual source. A revoked grant stops new requests. It cannot retract data already received.

## Decide where the bytes live

- **Play or Open** uses a bounded, disposable cache. No surprise downloads on expensive links and no partial files in the library. A decoder can still read the whole file if playback continues to the end.
- **Download for offline** is a durable user choice on this device. Stage in the destination folder, verify the result and publish without replacing a different file. Preserve the old copy if verification or a disk write fails.
- **Back up** is a separate collection permission. Ask the owner what should go to Heim, then enable the job in the app. The home stores ciphertext and enforces access and quota. A progress grant never implies permission to copy audio.
- **Automatic downloads** should be opt-in by playlist, folder or notebook, with a storage limit and metered-network policy. Offer an estimate before switching on. Preserve explicit offline choices under storage pressure. Leave this off until the controls exist.
- **Remove from this device** should say exactly which copy will disappear. Warn before discarding the last known copy. Never treat disappearance from one device as a command to delete another copy. Global deletion, version retention and garbage collection require a separate design before enabling them.

## Current transport

Lytt exchanges paged catalogs over a paired Iroh connection. Each player advertises files it can serve locally. A content digest identifies a copy, so downloading a track on both devices leaves one library entry. Check the catalog revision before retransmitting an unchanged list. Save the last complete list when a connection drops.

Direct playback requests ranges by content ID. Check the active peer, length and modification time against the published source. Stop if the file changes. Desktop paths and private phone paths stay local. The phone can include the relative path under Music, Podcasts or Audiobooks for existing listening progress. Heim receives encrypted parts and a versioned manifest with the size, digest, encrypted part references and metadata. An approved player can see track metadata and any tags or artwork in the file.

Parts are 512 KiB. A reader caches two parts and a manifest can describe up to 8 GiB. The home stores parts in a separate namespace inside the file grant. Catalog replication never lists or downloads the parts. A sender remembers acknowledgements locally and publishes the manifest only after every part is stored. Deduplication is local to that sender. Two senders can upload the same audio independently.

The home currently retains uploaded parts, including interrupted uploads. There is no online storage reclamation, guaranteed backup schedule, automatic key rotation or public home endpoint. Keep independent backups. A recovery kit cannot recreate a lost disk. An older paired phone may need an app update to serve range requests.

## Acceptance checks for the next app

1. Turn off every network. Open a local item, search the catalog and identify unavailable files.
2. With two paired devices and no home, seek near the end of a large item. Verify the transfer and memory stay bounded.
3. Back up an item, switch off its source, restart Heim and open from another approved device. Confirm a metadata-only grant cannot retrieve it.
4. Interrupt a save or exhaust available storage. Check that the original survives and the partial file never shows as available offline.
5. Keep a copy, close the app and shut down Heim. Reopen offline. Delete a different device’s copy and confirm this one stays.
