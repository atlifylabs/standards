# How Atlify devices work together

**Design proposal · January 2027** &nbsp; [Roadmap](ROADMAP.md) · [Heim v1](rfcs/RFC-0004-personal-home-node.md) · [Routing explorer](design/network.html)

Start with a question for each operation. **Would doing it tomorrow still be correct?** Receiving a draft tomorrow is useful. Replaying yesterday's mouse click, unlock request or send button can be harmful.

**Heim stays awake so your other devices don’t have to.** With the [scoped preview](rfcs/RFC-0004-personal-home-node.md#atlify-home-preview), an owner can approve several apps on one computer and revoke them together. Every installation still gets a separate identity. The apps stay standalone and keep their direct connections.

## The smallest useful network

One device must be useful on its own. Two approved devices can work together immediately. A third, always-on device gives them a way to exchange durable changes without being awake together. Each app chooses what can be replicated. Each user chooses whether to do so.

```mermaid
flowchart LR
    A["Kompakt<br/>App data and keys"]
    B["Desktop<br/>App data and keys"]
    H[("Heim • optional<br/>Encrypted changes and files")]
    R["Relay • optional<br/>Forwards live traffic"]
    A <-->|Live session or sync| B
    A <-.->|Encrypted connection| R
    R <-.->|Encrypted connection| B
    A <-->|Publish or catch up| H
    B <-->|Publish or catch up| H
```

The diagram shows alternatives. A live session uses one transport path at a time. A device may also send a copy of a durable edit to Heim. Even talking to Heim is a peer connection. **Peer-to-peer describes how two endpoints communicate. Home describes the job one of those endpoints does.**

| Role | Owns | Can be absent when… |
|---|---|---|
| App on a phone, laptop or tablet | Local data, user consent, content keys, validation and conflict resolution. Any authorized writer can originate changes. | Another device can continue editing its local copy. |
| Device with a particular capability | The final decision to send SMS, present a vehicle key, control a screen or play audio. The capability stays on that device. | The operation can wait as editable intent. A live request expires. |
| Heim on a Pi or server | A stable endpoint, storage quota, device allowlist, opaque encrypted records and optional blobs. It can issue a storage receipt. | Peers overlap, or changes can stay queued locally. |
| Relay | A live encrypted route when direct connections fail and policy allows it. | Devices can reach each other directly. Relays cannot catch up a sleeping client. |
| Home display | A timestamped projection of data the owner explicitly chose to show. The first projection is aggregate node health. | Always. A stale display identifies the time of the last successful reading. |

A machine can serve several roles in separate processes. A desktop can run Heim, host a screen session and edit notes. Installing Heim grants no screen access. A Pi that decrypts a family calendar needs a **separate paired display client** with limited access.

## How an operation chooses a path

1. **Authorize at the source and destination.** Decide who may read, write or perform the action. Knowing an address, scanning a nearby device or being on the same Wi-Fi conveys no permissions.
2. **Save the local change first.** For durable state, commit an app revision and pending delivery together, or recover pending work by reading a durable app log. Keep offline editing available.
3. **Prefer a direct session for an online peer.** Honor direct-only mode even on a poor network. Use a configured live relay only when allowed. A failed direct connection never enables a relay or Heim by itself.
4. **Replicate selected durable changes independently.** If Home sync is on for this data set, upload encrypted changes when Heim is reachable, including while both editors are online. A third device may need them later. Use the same logical change ID on both routes.
5. **Merge on the receiving device.** Validate, apply durably and deduplicate before advancing a per-node, per-data-set cursor. Pull again after a partial page or reconnect. A local sequence on Heim orders retrieval only. The app decides how edits relate.
6. **Tell the truth about delivery.** A local save, a Heim receipt, a peer applying an edit and a real-world effect are four separate facts. For example, show *Saved on this device*, *Stored on Heim*, *Updated on laptop* and *Sent by phone* independently.

| Kind of work | Examples | Both peers awake | Other peer asleep | Heim unavailable |
|---|---|---|---|---|
| Live interaction | Remote screen, input, calls, pointer, presence, seeking on a playing device | Direct or permitted live relay, with a fresh session grant | Explain which peer must wake. Drop stale input. | Live session continues whenever peers can connect. |
| Durable edit | Draft, listening bookmark, note, task, read cursor | Exchange revisions immediately and independently mirror to an opted-in Heim | Heim holds encrypted revisions for catch-up, otherwise keep them on the writer | Queue on the writer and continue direct sync. |
| Explicit transfer | Nearby file or a deliberately saved clipping | Show recipient and size. Accept before transfer. Prefer direct streaming. | Offer delivery later only with a configured home, recipient, retention and quota policy | Keep the original at the source. Never silently upload. |
| Action with consequences | Send SMS, send mail, run an agent tool, grant access, control a car | The responsible endpoint validates a current request and reports the outcome | Keep a draft or proposal. Require fresh authority before execution. | No change in authorization. A replica never performs an action. |
| Recovery | Replacement device, lost phone, corrupted library | Pair with a trusted peer and transfer a checkpoint | A separately held recovery key and valid snapshot can restore selected history | Restore from another peer or independent backup. |

## A day with two devices

```mermaid
sequenceDiagram
    participant P as Kompakt
    participant H as Heim
    participant D as Laptop
    Note over D: Asleep
    P->>P: Commit progress at 24 min 10 s
    P->>H: Store encrypted revision R7
    H-->>P: Storage receipt
    Note over P: Offline
    D->>H: Read changes after saved cursor
    H-->>D: Encrypted R7
    D->>D: Verify, apply and persist cursor
    Note over P,D: Both awake later
    P->>D: Direct sync also offers R7
    D-->>P: Already applied
```

If the phone leaves before Heim acknowledges the write, the laptop cannot know the new position. Show the last known value and its age. On reconnect, retry the same event. An unavailable home must never reset playback or imply that the library is empty.

## Data ownership by app

| App or proposed feature | Durable data a user could choose to replicate | Live-only operations and merge rules |
|---|---|---|
| **Skriv (Write)** | Start with drafts between devices already paired to one phone. Later add a separately approved, read-only message history with retention and deletion policies. | Use Skriv's Loro draft state, including clears. Bind a conversation to its account and participants. Never send a recovered draft automatically. Phone owns SMS/MMS and delivery results. |
| **Lytt (Listen)** | Per-item listened flag, resume position and observation time. Later add playlists and optional encrypted media by explicit selection. | Use a stable media ID. A deliberate rewind or *mark unplayed* beats older progress. Resolve concurrent observations deterministically and retain provenance. A bookmark never starts playback. |
| **Tavle (Board)** | A user-selected board's already authorized event history, attachments and private read position after checking workspace policy. | Keep live agent presence, quorum, membership and permissions in Tavle. A Heim receipt is never a vote, task lease or instruction to run a tool. Recheck membership before replay. |
| **Gnist (Spark)** | Personal display preferences only if they are useful on another installation. | Phone keys, vehicle identifiers, commands and location stay out. The paired device talks to the car. |
| **Hvisk (Whisper)** | Consider appearance settings only. | Keep Signal sessions, messages, attachments, account keys and disappearing-message history inside the supported Signal client model. |
| **Ark (Paper)** | Personal notes and Markdown revision history. A test client keeps concurrent heads visible until the author chooses how to merge them. | Local search and rendering. Add live collaborative editing only after document membership and recovery work. |
| **Liste (List)** | Personal tasks, completion, due dates and explicit reopen events, with stable item IDs and tombstones. | Local reminders. An edit to the title cannot revive a completed task. Assign an executor before scheduling cross-device notifications. Keep team work in Tavle. |
| **Utklipp (Clippings)** | An explicit *Keep* action adds an encrypted, expiring history item. Pinning is a separate user decision. | One-shot paste is live and opt-in. Never capture clipboard history by default, log a clipboard, or paste remotely without confirmation. Exclude secret-marked content. |
| **Slipp (Drop)** | Optional encrypted delivery to a named device after the sender chooses *Deliver later*. Require expiry, quotas and a receiver receipt. | Discover, verify, offer and accept directly. Transfer chunks with integrity checks and resume. Never auto-open received content. |
| **Skjerm (Screen)** | Trusted device labels and user preferences at most. | Pairing is separate from a live view or control grant. Require visible consent, a stop control, session expiry and disconnect on lock. Never record or queue screen frames, input or clipboard automatically. |
| **Folk (People)** and **Brev (Letter)** | Selected address books with per-field history, or mail drafts and read state. | Scope by account. Keep address book export explicit. IMAP/JMAP servers retain their own message state. An email send needs a fresh action. |

The names for the new utilities are proposals. Try notes inside Ark and personal tasks as a small client sharing the document and sync foundations. Test nearby transfer as a shared action from any app before building another large app.

## Failure, trust and recovery

[Heim on Android](rfcs/RFC-0004-personal-home-node.md#independent-phone-apps) owns the home and approves new installations. Heim on Windows requests access for selected apps, shows aggregate storage and can remove approvals. Lytt and Skriv request only their own collections. Each app can still sync directly or run without either manager.

The [one-time owner kit](rfcs/RFC-0004-personal-home-node.md#lost-owner-phone) restores authority and the collection root on the same home. Store the file and code separately. Review surviving computer grants and enroll phone apps again. Preserve independent backups of app data and the server.

- **Trust groups.** Give each app and data set its own content secret. Give each device its own endpoint identity. Transfer membership through a trusted private channel and verify the destination. An agent, a friend's laptop or a guest on the same LAN does not inherit membership.
- **What Heim can see.** Heim v1 can see app names, opaque namespaces, endpoint IDs, timing, sizes and hashes. Every allowed endpoint can access node-wide ciphertext and blob storage. Use a separate node for each trust group today. Scope grants and quotas before guest or shared-board replication.
- **Conflicts.** Keep origin revisions stable across transports. Use causal edits for collaborative data, explicit versions for resets and concurrent heads for uncertain merges. Never choose a winner by upload time or longest playback position alone. Keep deletions until every retained peer has observed them or must start from a new checkpoint.
- **Lost device.** Revoke its endpoint and stop direct pairing. Future isolation requires rotating the affected content keys and redistributing them to remaining members. Revocation cannot retract copied data. A recovery secret belongs with the owner, separate from the node.
- **Lost node.** Re-enroll against a verified replacement, start a fresh cursor and seed from trusted clients. Never interpret a new empty server as mass deletion. A synchronized deletion can reach every replica. Independent retained snapshots and a restore drill are required for backup.
- **Cost.** Coalesce playback ticks into meaningful checkpoints. Send small records ahead of attachments, honor Wi-Fi and charging preferences and bound work on wake. Back off with jitter on network failures. Surface quota, bad records and revoked permission as distinct conditions. Keep failed uploads locally.

## What exists and what to build next

| Stage | Evidence required |
|---|---|
| Available today | Existing app-specific peer protocols, relay fallback where configured, Heim 0.2 node-wide encrypted storage, and an aggregate home display snapshot. The released apps still use their existing sync paths. |
| Scoped preview | On a new local home, scan the temporary setup code once. Review a computer’s app requests as a group. Lytt publishes progress on foreground and playback changes, and Windows reads it later. Ark notes and Skriv drafts use separate collections. Each app starts paused. |
| Released daemon with preview clients | Use [disposable profiles](examples/heim/README.md) to exercise the SDK client with the released daemon. Test one offline writer, restart, interruption, retries, quota, revocation, wrong-app isolation and concurrent Ark edits. Keep real profiles disconnected. |
| First product pilot | Choose Lytt listening state first. Confirm stable media identity, explicit resets, no autoplay, no library erasure on an empty response, battery cost and optional disconnect. Then enable Skriv draft sync after account binding and clear/delete tests. |
| Before wider adoption | Add scoped grants, rotation, bounded retention, checkpoint restore, storage accounting and visible per-app controls. Require a verified peer receipt for *Delivered*. Keep encrypted file staging and saved clipboard history gated until expiry is enforced. |

See [transport](rfcs/RFC-0001-iroh-transport-and-relays.md), [identity and pairing](rfcs/RFC-0002-identity-and-pairing.md) and [Heim storage](rfcs/RFC-0004-personal-home-node.md) for implementation boundaries.
