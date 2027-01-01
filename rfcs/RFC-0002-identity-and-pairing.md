# RFC-0002: Cryptographic Identity, Pairing Tickets & E2E Encryption

- **Status:** Accepted
- **Applies to:** `atlify-identity` and all multi-device / multi-peer Atlify apps

## 1. Device identity

An Iroh endpoint is identified by its Ed25519 public key. Keep the private key local and stable across restarts. The SDK file loader uses private files on Unix. Mobile apps must document their storage and backup policy separately. An endpoint ID alone does not grant access to an app or workspace.

## 2. Pairing and invitation formats

| Consumer | Wire format | What the receiver must do |
|---|---|---|
| Lytt, Heim | `atlify1_` followed by unpadded base64url of CBOR | Verify the signature, expiry, app, kind and intended peer. Heim requires a separate allowlist grant. |
| Skriv | `skriv-pair:` followed by lowercase base32 of Postcard data | Use the Skriv forward or reverse handshake. |
| Tavle | `ab1_` workspace invitation | Use Tavle's workspace invitation and membership checks. |

`atlify-identity::AtlifyTicket` contains `payload` and `signature`. The signed CBOR payload contains `app`, `kind` (`device_pair` or `workspace_invite`), `endpoint_id`, `relay_hint`, `secret` and `expires_at_ms`. Match the SDK serializer when implementing another language binding and test with shared fixtures.

`decode_and_verify` checks the signature and any nonzero expiry. A zero timestamp disables expiration. For one-time pairing, require a short nonzero lifetime and consume the secret after successful authentication in the application. The decoder has no replay database. A prefix check is only for routing the input. Treat all three formats as sensitive in logs, screenshots and issue reports.

## 3. End-to-End Payload Encryption

- Transport security is provided by Iroh QUIC/TLS 1.3 (peer identity verified by Ed25519 `EndpointId`).
- For blind storage, encrypt bytes on the client before upload. The SDK provides `E2eCipher` (`HKDF-SHA256` and `XChaCha20-Poly1305`). Each integration still needs a key distribution, membership, revocation and recovery design.
- Keep plaintext keys off the replica. See [RFC-0004](./RFC-0004-personal-home-node.md) for metadata visible to the operator.
