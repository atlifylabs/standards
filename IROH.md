# Atlify — Iroh 1.7 Engineering Guide & Checklist

Concise org-wide guide for building and maintaining peer-to-peer services on **Iroh 1.7+** across `atlifylabs` repositories (`sdk`, `skriv`, `tavle`, `lytt`, `heim`, `relay`).
Formal specifications live in [`RFC-0001`](./rfcs/RFC-0001-iroh-transport-and-relays.md), [`RFC-0002`](./rfcs/RFC-0002-identity-and-pairing.md), and [`RFC-0004`](./rfcs/RFC-0004-personal-home-node.md).

## 1. Standard Crate Versions & Topology

| Crate | Target Version | Role |
| --- | --- | --- |
| `iroh` | `1.7` | Core `Endpoint`, `Router`, QUIC (`noq`), hybrid PQ TLS (`X25519MLKEM768` via `tls-ring-ml-kem`) |
| `iroh-base` | `1.7` | Shared value types (`EndpointId`, `EndpointAddr`, `RelayUrl`) for thin `<app>-proto` crates |
| `iroh-blobs` | `0.105` | BLAKE3 verified streaming for attachments, media, and candidate media transfers. Heim v1 uses framed RPCs |
| `iroh-gossip` | `0.103` | Topic pub/sub (`tavle` live swarm fan-out) |
| `iroh-tickets` | `1.0` | Low-level endpoint tickets (prefer `atlify-identity::AtlifyTicket` for user-facing pairing/invites) |
| `atlify-net` | workspace | RFC-0001 relay resolution, ALPN builder, persistent `SecretKey`, `bind_endpoint` |
| `atlify-identity` | workspace | RFC-0002 Ed25519 identity, signed `atlify1_` tickets, `XChaCha20-Poly1305` E2E cipher |

## 2. Core Engineering Rules

1. **Use `atlify-net` for endpoint & relay wiring**:
   - Preserve the registered Skriv wire names. Build new ALPNs with `atlify_net::alpn(app, proto, version)` -> `/atlify/<app>/<proto>/<n>`. Never couple `<n>` to app SemVer; support `N` and `N-1` during wire migrations.
   - Resolve relays strictly via `atlify_net::resolve_relay_mode(local_only, custom_raw, option_env!("ATLIFY_RELAY_TOKEN"))`. Bearer tokens must only ever be sent over HTTPS to `atlify.com` / `*.atlify.com` hosts.
   - Persist the 32-byte `SecretKey` (`0600` on Unix / OS keystore on mobile) via `load_or_create_secret_key`. Never run two concurrent endpoints with the same key.
2. **Enforce mutual auth at the handshake (`EndpointHooks`)**:
   - Gate every ALPN in `EndpointHooks::after_handshake` against a persisted `EndpointId` allowlist (and short-lived pairing window for pairing ALPNs).
   - Never store `Endpoint` inside a hook (creates `Arc` cycle preventing shutdown), and never clone `Connection` inside `after_handshake` (use `conn.weak_handle()` + `conn.path_events()`).
   - Verify one-time pairing secrets in constant time (`subtle::ConstantTimeEq`) and consume immediately.
   - In reverse-pairing flows, insert the peer's `EndpointId` into the local allowlist **before** sending the response that causes the peer to dial back on the sync ALPN.
3. **Follow verified Iroh 1.7 APIs (avoid 0.x drift)**:
   - Use `EndpointId`, `EndpointAddr`, `endpoint.id()`, and synchronous `endpoint.addr()` (not 0.x `NodeId` / `node_addr().await?`).
   - Pass presets to `Endpoint::builder(presets::N0)` (or `presets::Minimal` for tests/offline/custom DNS), never to `.bind()`. For direct-only builds use `Minimal` with relays disabled. `N0` can still perform public address discovery even with `RelayMode::Disabled`. Do not call `Endpoint::bind(presets::Empty)` without setting `.crypto_provider(...)`.
   - `endpoint.online().await` returns `()` (not `Result`).
   - `conn.accept_bi().await` and `conn.accept_uni().await` return `Result<(SendStream, RecvStream), ConnectionError>` and `Result<RecvStream, ConnectionError>` directly.
4. **QUIC stream hygiene & graceful close**:
   - QUIC streams are **lazy**: the opening peer must write at least 1 byte (or `.finish()`) before the remote `accept_bi` / `accept_uni` resolves.
   - Cap every framed read (`MAX_RPC_FRAME_BYTES` / `MAX_MEDIA_FRAME_BYTES`) to prevent memory exhaustion.
   - The **last reader** calls `conn.close(0u32.into(), b"done")`; the sender calls `send.finish()?` and awaits `conn.closed().await`. Always await `router.shutdown().await` or `endpoint.close().await` on exit to avoid 30s remote idle timeouts.
5. **Direct vs relayed observability**:
   - Inspect paths via `conn.paths()` (`p.is_selected() && p.is_ip()` vs `p.is_relay()`, `p.rtt()`) and `conn.paths_stream()` / `conn.path_events()` for UI status indicators.
6. **Mobile & FFI resilience (Android / iOS)**:
   - On Android, host always-on sync endpoints in a silent `IMPORTANCE_LOW` Foreground Service (`START_STICKY`), forward `ConnectivityManager.NetworkCallback` events to `endpoint.network_change().await`, and surface MediaTek DuraSpeed allowlist guidance on phones running MuditaOS.
   - Across BoltFFI (match the exact crate version for each target), clone the `Arc`/server handle and drop all Rust `Mutex` guards **before** calling `rt.block_on(...)` or invoking Kotlin/Swift callbacks to prevent re-entrant deadlocks. Keep generated FFI classes in `proguard-rules.pro`.
   - On iOS, link `-framework Network`; on macOS, enable both client and server App Sandbox network entitlements.
7. **Application-layer E2E for blind replicas (`heim`)**:
   - Transport TLS 1.3 protects data in transit; wrap persisted replica payloads with `atlify-identity::E2eCipher` (`HKDF-SHA256` + `XChaCha20-Poly1305`) so `heim` never holds plaintext keys.

## 3. Pre-PR Verification Checklist

- [ ] Unit/integration tests use `presets::Minimal` (loopback `EndpointAddr` or `iroh::test_utils::run_relay_server()` under dev `test-utils`), never public n0 relays in CI.
- [ ] New ALPNs are registered in [`RFC-0001`](./rfcs/RFC-0001-iroh-transport-and-relays.md) and built via `atlify_net::alpn`.
- [ ] Custom relay token handling attaches bearer tokens only over HTTPS to `atlify.com` / `*.atlify.com`.
- [ ] `EndpointHooks` rejects unknown ALPNs and unauthorized `EndpointId`s with no `Endpoint` reference cycles.
- [ ] Every stream/connection path has explicit framing size limits and clean `finish()` / `close()` / `router.shutdown().await` semantics.
- [ ] Relay changes match `atlifylabs/relay/config.toml.tmpl` (`enable_quic_addr_discovery = true`, `[access] shared_token`, `[limits.client.rx]`, `/healthz`).
- [ ] Local diagnostics verified with `RUST_LOG=iroh=info` (and `iroh-doctor report` when debugging NAT/firewall issues).
