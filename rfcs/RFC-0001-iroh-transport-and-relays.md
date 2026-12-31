# RFC-0001: Iroh Transport, ALPN Registry & Atlify Relays

- **Status:** Accepted
- **Applies to:** `atlify-net`, `atlifylabs/relay`, and all Iroh-powered Atlify apps

## 1. Transport Stack

All peer-to-peer Atlify applications build on **Iroh 1.7+** (QUIC + TLS 1.3 + QUIC Address Discovery hole-punching). Relays are used **strictly** for peer discovery, NAT hole-punching, and end-to-end encrypted fallback before upgrading to direct P2P QUIC.

## 2. Canonical ALPN Naming Convention

All custom application protocols MUST use the domain-anchored prefix `/atlify/`:

```text
/atlify/<app-slug>/<protocol>/<integer-version>
```

### Registered ALPNs

| App | ALPN | Purpose |
|---|---|---|
| `skriv` | `/atlify/skriv/sync/1` | Authenticated phone <-> desktop SMS/MMS & Loro draft sync |
| `skriv` | `/atlify/skriv/pair/1` | Forward & reverse QR pairing handshake |
| `tavle` | `/atlify/tavle/sync/1` | Causal-DAG anti-entropy event log reconciliation |
| `tavle` | `/atlify/tavle/quorum/1` | Majority-quorum distributed task lease consensus |
| `lytt` | `/atlify/lytt/sync/1` | Music/podcast catalog, playlist & playback state sync |

**Compatibility Rule:** Never couple ALPN integers to app SemVer. Only increment `/1` -> `/2` on breaking wire changes, and accept both `N` and `N-1` during an overlap period.

## 3. Atlify Relay Cluster Integration (`atlify-net`)

- **Default production relays:**
  - `https://relay-us-west.atlify.com` (`us-west-2`)
  - `https://relay-eu-central.atlify.com` (`eu-central-1`)
  - Discovery TXT: `relays.atlify.com`
  - Public status: `https://status.atlify.com`
- **Resolution precedence in `atlify-net`:**
  1. **Local / Direct only toggle enabled:** `RelayMode::Disabled` (LAN / direct QUIC only).
  2. **Explicit user/env relay override:** UI Settings custom URLs or comma-separated `ATLIFY_RELAYS` env var (`https://...`). Attach bearer auth token only for `atlify.com` / `*.atlify.com` hosts.
  3. **Official release build with `ATLIFY_RELAY_TOKEN`** (runtime env first, then compile-time `option_env!("ATLIFY_RELAY_TOKEN")`): `RelayMode::Custom` pointing to Atlify relays with `.with_auth_token(token)`.
  4. **Open-source build from source without token:** Clean fallback to `RelayMode::Default` so source builds always work out of the box.

## 4. Token Hygiene

- Each app receives its own revocable token (`ATLIFY_TOKEN_<APP>`) in `relay/state/tokens.env` and its own repo-level GitHub Actions secret `ATLIFY_RELAY_TOKEN`.
- Tokens grant encrypted transport access only (never message decryption). Rotate on abuse/leak by adding `_V2` alongside the old token across relay nodes, shipping an app update, then removing the old token.
