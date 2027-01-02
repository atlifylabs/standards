# RFC-0004 — Personal home node (Heim)

The goal is asynchronous catch-up between devices that are rarely awake at the same time. A user-operated node keeps encrypted copies while the apps retain the keys. Heim 0.2 serves this protocol. The SDK client and Ark command-line example are a development preview. Released mobile and desktop apps use their existing peer protocols. Direct sync between two apps does not automatically include Heim.

See the [network architecture](../ARCHITECTURE.md) for delivery paths, data ownership and safety boundaries.

## Atlify Home preview

The server runs in one of two modes. A scoped home serves only `/atlify/heim/access/1` and `/atlify/heim/replica/2` on the private network. It refuses to convert a populated v1 store. Reopening the database preserves this decision. A node-wide allowlist must never bypass per-collection checks. The public Heim 0.2 release serves v1.

1. **Claim once.** On a private display, present the home address, endpoint, a fresh five-minute code and expiration. Compare the short fingerprint on the phone before approving. Replace the challenge on reissue and discard it when the daemon restarts. The owner endpoint is distinct from the phone’s data endpoint.
2. **Group consent.** A new computer presents a QR request with independent installation endpoints. Heim on Android shows each requested app and permission before approval. The first implementation supports up to 12 entries per QR. New apps can be added over time. The server does not attest the software behind an endpoint.
3. **Activate.** Only Heim on the owner phone can approve a group. A Windows management grant can read aggregate health, list approvals and revoke other groups. It cannot enroll endpoints, replace the owner, change recovery credentials or read app payloads. Each recipient collects its sealed credentials over its authenticated connection and confirms before expiry. The node stores access metadata and encrypted delivery parcels. Keep collection and device keys on clients. Keep QR data out of logs.
4. **Read and write.** Check endpoint, application, collection and write permission on each request, including requests on existing connections. V2 supports envelope operations only. The blob methods omit collection identity and are unavailable. One node-wide storage quota applies to all payloads.
5. **Remove a device.** Revoke its whole approval group in one transaction. The display counts distinct active groups. Independently enrolled groups on the same physical device must each be removed. Revocation cannot retract data already received. Automatic collection key rotation remains open.

### Independent phone apps

[Heim on Android](https://github.com/atlifylabs/heim/blob/feat/atlify-home/clients/README.md) holds the owner credential in its own sandbox. In Lytt or Skriv, the user asks to connect. Both apps check package identity and signing lineage. Heim sends the public home locator, validates a request for exactly the caller’s collection and asks the owner to approve. The client proves possession of its endpoint key to collect a sealed grant. No permanent credential travels through an Android intent.

The owner derives separate keys by home and app from a private recovery root. An app receives only its own key. Either platform can enroll first. Lytt on Windows receives read access. Skriv and Ark receive read and write access to their respective collections. Skriv still requires an independent direct link to identify conversations. The Windows manager has a separate control credential. No cross-app service runs between operations. The older app-owned preview keeps its existing protocol and needs its original owner app.

### Lost owner phone

The owner can register a standby public identity after saving an encrypted recovery file and recording the random opening code separately. Replacing a kit retires the previous standby identity. The encrypted file contains a standby credential, the home locator and the owner membership with the root for its collections. It excludes live endpoint keys and server contents. Protect retired files too. Together with the code, they can still reveal collection keys.

On the same running home, the standby identity can replace both owner endpoints once. One transaction removes the old primary group, linked phone grants and pending requests. Active computer grants remain. A staged replacement can verify its new ownership if the acknowledgement was lost. Refresh the roster, remove untrusted grants and issue a new kit. Restoring a stale server backup can also restore stale permissions. Reconcile access before reconnecting a restored node.

## Released v1 protocol

Source of truth is [heim/src/proto.rs](https://github.com/atlifylabs/heim/blob/main/src/proto.rs). Use `/atlify/heim/replica/1` with framed Postcard requests. The 16 MiB limit includes serialization.

| Operation | Scope and behavior |
|---|---|
| `PutEnvelope` | Submit app, namespace, envelope hash and ciphertext. The server assigns a local sequence number. |
| `ListSince` | Pass app, namespace, exclusive `after_seq` and limit. Persist a cursor only after applying the corresponding entries. |
| `GetEnvelope` | Lookup by app, namespace and hash. |
| `PutBlob` | Submit app and opaque data. The node returns the BLAKE3 hash. |
| `HasBlob`, `GetBlob` | Lookup by hash across the entire node. |

## Trust and operations on v1

- `heim pair` describes the node with a signed, expiring ticket. Verify the client endpoint independently. `heim allow` grants node-wide access. `heim revoke` removes future access and cannot recall data already copied.
- Namespaces group envelopes. They provide no separation between authorized clients. Use a different node for each trust group until scoped permissions exist. Blob lookups are global.
- Encrypt **both** envelopes and blobs on the client. The server cannot tell whether clients sent plaintext. The operator can see metadata including peer labels, app names, namespaces, sequence numbers, hashes and sizes.
- `--quota-mb` limits stored payload bytes. Reserve additional space for SQLite and WAL. Writes can fail when full. There is no automatic eviction or per-app budget.
- Run the binary as a dedicated service user. The repository includes a systemd unit and Dockerfile. Back up the node identity and consistent database state independently of client decryption keys.

## Local display interface

In builds with `heim status --json`, schema 1 exposes authorized peer count, envelope count, blob count, payload bytes and configured quota. Pass the same quota setting as the daemon. A stored peer count is **not** a presence indicator. Check process health separately.

Use a local collector to publish a private, read-only snapshot to the renderer. The collector should stamp each successful reading with the time and replace the file atomically. Give the renderer access only to that snapshot. On stale input or an unsupported schema show the last successful observation time and an unavailable state. E-Ink can keep displaying an old frame after power loss, so include the observation time even on healthy frames.

Keep pairing codes, QR tickets, labels and content off the ambient screen. Use a separate temporary commissioning frame and clear it on success, timeout or exit. The appliance needs USB-C power, Wi-Fi and E-Ink only. Wi-Fi Easy Connect requires a compatible phone and radio. Decide separately whether any future display feature needs a trusted, decrypting app client.

## Conditions for a wider rollout

1. Specify a client-owned encryption format, namespace access policy, key lifecycle and restore procedure.
2. Exercise two temporary client identities and one local node. Cover delayed delivery, replay, conflicting writes, interrupted downloads, restart, revoked access and quota exhaustion.
3. Demonstrate catch-up with one device offline, verify deduplication on reconnection, then enable the integration per device. Preserve direct sync when the node is unavailable.
