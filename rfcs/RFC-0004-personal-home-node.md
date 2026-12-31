# RFC-0004: Always-On Personal Home Node (`heim`)

- **Status:** Accepted
- **Applies to:** `atlifylabs/heim`, `atlify-identity`, `atlify-sync`, and all Iroh-synced Atlify apps

## 1. Motivation

Peer-to-peer sync between a phone and a laptop works directly whenever both devices are awake. In daily life, however, an E-Ink phone is often in Offline+ mode while a laptop is open, or a laptop is closed in a bag while a phone receives messages or plays podcasts.

**Heim** (*home* in Norwegian) solves asynchronous catch-up without reintroducing a centralized SaaS cloud. It is a single static Rust binary (running on a Raspberry Pi, home server, or a $5 AWS Lightsail instance) owned and operated by the user.

## 2. Zero-Knowledge Blind Replica Model

- **Zero plaintext on the node:** Heim stores and serves opaque `XChaCha20-Poly1305` encrypted envelopes and content-addressed BLAKE3 blobs. It never holds decryption keys for messages, workspaces, or private files.
- **Single pairing flow:** Pair your devices with your Heim node once using an `atlify1_` ticket (`heim pair`). Only explicitly authorized `EndpointId` keys may read or push encrypted envelopes.
- **Multi-app namespace isolation:** Every stored record is scoped by `(app_slug, namespace_id, content_hash)` so one home node cleanly backs `skriv`, `tavle`, `lytt`, and future apps (`ark`, `hvelv`, `glimt`) simultaneously.

## 3. Protocol ALPN & Operations

- **ALPN:** `/atlify/heim/replica/1`
- **Operations:**
  - `PutEnvelope { app, namespace, seq_hint, envelope_hash, ciphertext }`
  - `ListSince { app, namespace, cursor, limit }` -> returns ordered `(local_seq, envelope_hash)` entries so reconnecting devices catch up without skipping late arrivals
  - `GetEnvelope { app, namespace, envelope_hash }`
  - `PutBlob / GetBlob / HasBlob` (content-addressed BLAKE3 audio, photo, or file blobs)
- **Storage quota & retention:** Configurable disk budget (e.g. `10 GB` on a Raspberry Pi SD card or `20 GB` on Lightsail) with per-app caps and deterministic LRU eviction for cacheable media blobs.
- **Deployment:** Single `heim` binary (`--data-dir`, `--quota-mb`), `systemd` unit with strict sandboxing (`NoNewPrivileges=yes`, `ProtectSystem=strict`), and minimal `Dockerfile`.
