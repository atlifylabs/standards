# RFC-0001: Iroh Transport, ALPN Registry & Atlify Relays

- **Status:** Accepted
- **Applies to:** `atlify-net`, `atlifylabs/relay`, and all Iroh-powered Atlify apps

## 1. Transport Stack

All peer-to-peer Atlify applications build on **Iroh 1.7+** (QUIC + TLS 1.3 + QUIC Address Discovery hole-punching). Relays are used **strictly** for peer discovery, NAT hole-punching, and end-to-end encrypted fallback before upgrading to direct P2P QUIC.

## 2. Canonical ALPN Naming Convention

New custom application protocols MUST use the domain-anchored prefix `/atlify/`:

```text
/atlify/<app-slug>/<protocol>/<integer-version>
```

### Registered ALPNs in the source trees

| App | ALPN | Purpose |
|---|---|---|
| `skriv` | `/kongeskog/skriv/1` | Phone and desktop sync, including drafts |
| `skriv` | `/kongeskog/skriv/pair/1` | Forward pairing |
| `skriv` | `/kongeskog/skriv/rpair/1` | Reverse pairing |
| `heim` | `/atlify/heim/replica/1` | Blind replica envelope and blob RPCs |
| `heim` | `/atlify/heim/access/1` | Preview owner claim, approval, delivery, confirmation and group revocation |
| `heim` | `/atlify/heim/replica/2` | Preview collection-scoped envelope RPCs |
| `tavle` | `/atlify/tavle/sync/1` | Causal-DAG anti-entropy event log reconciliation |
| `tavle` | `/atlify/tavle/quorum/1` | Majority-quorum distributed task lease consensus |
| `lytt` | `/atlify/lytt/sync/1` | Music/podcast catalog, playlist & playback state sync |

Skriv retains three legacy identifiers for installed peers. The proposed `/atlify/skriv/sync/1` and `/atlify/skriv/pair/1` names are reserved. Define reverse pairing and test both connection directions with an older build before any migration. Tavle maintains its own endpoint integration.

**Compatibility Rule:** Never couple ALPN integers to app SemVer. Only increment `/1` -> `/2` on breaking wire changes, and accept both `N` and `N-1` during an overlap period.

## 3. Atlify Relay Cluster Integration (`atlify-net`)

- **Default production relays:**
  - `https://relay-us-west.atlify.com` (`us-west-2`)
  - `https://relay-eu-central.atlify.com` (`eu-central-1`)
  - Discovery TXT: `relays.atlify.com`
  - Public status: `https://www.atlify.com/status`
- **Resolution precedence in `atlify-net`:**
  1. **Local / Direct only toggle enabled:** `RelayMode::Disabled` with `presets::Minimal`. Disabling relays alone leaves public address discovery enabled with the N0 preset. Supply a direct address or explicit LAN discovery.
  2. **Explicit user/env relay override:** UI Settings custom URLs or comma-separated `ATLIFY_RELAYS` env var (`https://...`). Attach bearer auth token only over HTTPS to `atlify.com` / `*.atlify.com` hosts. Test this in each app that builds its own endpoint.
  3. **Official release build with `ATLIFY_RELAY_TOKEN`** (runtime env first, then compile-time `option_env!("ATLIFY_RELAY_TOKEN")`): `RelayMode::Custom` pointing to Atlify relays with `.with_auth_token(token)`.
  4. **Open-source build from source without token:** Clean fallback to `RelayMode::Default` so source builds always work out of the box.

## 4. Token Hygiene

- Each relay-enabled release should use its own revocable token (`ATLIFY_TOKEN_<APP>`) in `relay/state/tokens.env` and its own repo-level GitHub Actions secret `ATLIFY_RELAY_TOKEN`.
- Tokens grant encrypted transport access only (never message decryption). Rotate on abuse/leak by adding `_V2` alongside the old token across relay nodes, shipping an app update, then removing the old token.
