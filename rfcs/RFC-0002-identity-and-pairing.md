# RFC-0002: Cryptographic Identity, Pairing Tickets & E2E Encryption

- **Status:** Accepted
- **Applies to:** `atlify-identity` and all multi-device / multi-peer Atlify apps

## 1. Device & User Identity

- Every node generates and persists an **Ed25519** identity keypair locally (OS Keychain / Android Keystore / file with `0600` permissions).
- Encrypted key export/backup uses **Argon2id** key derivation + **`XChaCha20-Poly1305`** AEAD.
- Multi-device or team workspaces support scoped **Ed25519 capability delegations** and dual-signed key rotation.

## 2. Unified Pairing & Invite Ticket Format (`atlify1_...`)

Both 1:1 device pairing (`skriv`, `lytt`) and multi-peer workspace invitations (`tavle`, future `ark`/`hvelv`) share one self-describing, URL-safe, QR-friendly ticket envelope provided by `atlify-identity`:

- **Prefix:** `atlify1_` followed by URL-safe unpadded Base64 of canonical RFC 8949 CBOR.
- **Fields:**
  - `app`: lowercase app slug (`skriv`, `tavle`, `lytt`, ...)
  - `kind`: `device_pair` (one-time 1:1 pairing with short TTL & nonce) or `workspace_invite` (capability-scoped join ticket)
  - `endpoint_id`: inviter's Iroh `EndpointId` (32-byte Ed25519 public key)
  - `relay_hint`: optional preferred relay URL
  - `secret` / `sealed_key`: ephemeral pairing secret or sealed workspace key material
  - `expires_at_ms`: UTC epoch milliseconds expiration
  - `sig`: Ed25519 signature by the issuing key over the canonical CBOR payload
- **Single-use & anti-replay:** 1:1 pairing tickets expire quickly (default 5 minutes) and are invalidated immediately after first successful mutual authentication.

## 3. End-to-End Payload Encryption

- Transport security is provided by Iroh QUIC/TLS 1.3 (peer identity verified by Ed25519 `EndpointId`).
- Application-layer E2E encryption (required for blind persistent replicas and shared workspaces) uses **`XChaCha20-Poly1305`** with per-context keys derived via **`HKDF-SHA256`** and member key distribution via **X25519** sealing.
- Blind replicas (`tavle` Mode 3 / future vault mirrors) store and relay opaque ciphertext envelopes only and never hold decryption keys.
