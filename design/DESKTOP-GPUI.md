# Atlify Desktop Design System (Zed GPUI)

All native Atlify desktop apps (`skriv`, `tavle`, `lytt`, and Wave 3 SaaS replacements) are built in pure Rust on **Zed GPUI** + **Longbridge GPUI Kit**, sharing a single visual language via `atlify-gpui` in `atlifylabs/sdk`.

## Aesthetic Principles

- **Quiet, monochrome, keyboard-first:** Inspired by print typography and focused developer tools — hairline borders, high-contrast neutral surfaces, and restrained semantic accents (blue for primary focus/selection, green for connected/synced, amber for warnings/search highlights, red for destructive/errors).
- **Native speed:** 120 fps GPU-accelerated rendering, instant startup, zero Electron/WebView/Node.js overhead.
- **Consistent typography:** Bundled **Geist** (UI) and **Geist Mono** (IDs, timestamps, peer keys, CLI/technical metadata).
- **Accessible scaling:** User-adjustable UI zoom from `80%` to `150%` (`Ctrl++` / `Ctrl+-` / `Ctrl+0`), persisted per app.

## Theme Modes & Semantic Tokens

Every desktop app supports **System**, **Light**, and **Dark** modes via `atlify-gpui`:

| Semantic Role | Dark Mode | Light Mode |
|---|---|---|
| Canvas (`bg_canvas`) | `#0A0A0A` | `#FFFFFF` |
| Sidebar (`bg_sidebar`) | `#050505` | `#F7F7F9` |
| Elevated surface (`bg_surface`) | `#131313` | `#F3F3F6` |
| Hairline border (`border_hairline`) | `#222222` | `#E4E4E7` |
| Primary ink (`fg_primary`) | `#EDEDED` | `#111111` |
| Secondary ink (`fg_secondary`) | `#B4B4B4` | `#3F3F46` |
| Muted ink (`fg_muted`) | `#7E7E7E` | `#71717A` |
| Accent blue / green / amber / red | `#0070F3` / `#30A46C` / `#F5A623` / `#E5484D` | `#0066E0` / `#15803D` / `#D97706` / `#DC2626` |

## Required Desktop UX Patterns

- **Global Command / Search (`Ctrl+K` / `Cmd+K`):** Instant fuzzy search & jump across conversations, threads, tasks, or library items.
- **In-view Find (`Ctrl+F`)** and **Quick Compose (`Ctrl+N`)** with full `Tab`/`Shift+Tab` keyboard traversal.
- **Sync & Relay Transparency:** Always expose connection state (Direct P2P QUIC vs. Relayed vs. Offline), a **Local / Direct only** toggle, custom relay URL override, and a link to `status.atlify.com`.
- **Privacy-respecting Updates:** Powered by `atlify-updater` (`gpui-updater` + minisign `VersionBinding::Required` against `https://releases.atlify.com/<slug>/latest.json`), with manual check and opt-out toggle in Settings.
