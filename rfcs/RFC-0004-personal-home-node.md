# RFC-0004 — Personal home node (Heim)

The goal is asynchronous catch-up between devices that are rarely awake at the same time. A user-operated node keeps encrypted copies while the apps retain the keys. Heim 0.2 serves this protocol. The SDK client and Ark command-line example are a development preview. Released mobile and desktop apps use their existing peer protocols. Direct sync between two apps does not automatically include Heim.

See the [network architecture](../ARCHITECTURE.md) for delivery paths, data ownership and safety boundaries.

## Current protocol

Source of truth is [heim/src/proto.rs](https://github.com/atlifylabs/heim/blob/main/src/proto.rs). Use `/atlify/heim/replica/1` with framed Postcard requests. The 16 MiB limit includes serialization.

| Operation | Scope and behavior |
|---|---|
| `PutEnvelope` | Submit app, namespace, envelope hash and ciphertext. The server assigns a local sequence number. |
| `ListSince` | Pass app, namespace, exclusive `after_seq` and limit. Persist a cursor only after applying the corresponding entries. |
| `GetEnvelope` | Lookup by app, namespace and hash. |
| `PutBlob` | Submit app and opaque data. The node returns the BLAKE3 hash. |
| `HasBlob`, `GetBlob` | Lookup by hash across the entire node. |

## Trust and operations

- `heim pair` describes the node with a signed, expiring ticket. Verify the client endpoint independently. `heim allow` grants node-wide access. `heim revoke` removes future access and cannot recall data already copied.
- Namespaces group envelopes. They provide no separation between authorized clients. Use a different node for each trust group until scoped permissions exist. Blob lookups are global.
- Encrypt **both** envelopes and blobs on the client. The server cannot tell whether clients sent plaintext. The operator can see metadata including peer labels, app names, namespaces, sequence numbers, hashes and sizes.
- `--quota-mb` limits stored payload bytes. Reserve additional space for SQLite and WAL. Writes can fail when full. There is no automatic eviction or per-app budget.
- Run the binary as a dedicated service user. The repository includes a systemd unit and Dockerfile. Back up the node identity and consistent database state independently of client decryption keys.

## Local display interface

In builds with `heim status --json`, schema 1 exposes authorized peer count, envelope count, blob count, payload bytes and configured quota. Pass the same quota setting as the daemon. A stored peer count is **not** a presence indicator. Check process health separately.

Use a local collector to publish a private, read-only snapshot to the renderer. The collector should stamp each successful reading with the time and replace the file atomically. Give the renderer access only to that snapshot. On stale input or an unsupported schema show the last successful observation time and an unavailable state. E-Ink can keep displaying an old frame after power loss, so include the observation time even on healthy frames.

Keep pairing codes, QR tickets, labels and content off an ambient screen. Decide separately whether any future display feature needs a trusted, decrypting app client.

## Before the first app integration

1. Specify a client-owned encryption format, namespace access policy, key lifecycle and restore procedure.
2. Exercise two temporary client identities and one local node. Cover delayed delivery, replay, conflicting writes, interrupted downloads, restart, revoked access and quota exhaustion.
3. Demonstrate catch-up with one device offline, verify deduplication on reconnection, then enable the integration per device. Preserve direct sync when the node is unavailable.
