# Atlify Desktop Design System (Zed GPUI)

Skriv, Lytt and Tavle use GPUI. Skriv consumes `atlify-gpui`. Lytt uses GPUI Kit and Tavle maintains its own UI. Use [DESIGN.md](../DESIGN.md) as the cross-platform token reference. The patterns below are targets for new work. Verify support in each app before documenting a shortcut or setting as available.

## Aesthetic Principles

- **Quiet, monochrome, keyboard-first:** Inspired by print typography and focused developer tools — hairline borders, high-contrast neutral surfaces, and restrained semantic accents (blue for primary focus/selection, green for connected/synced, amber for warnings/search highlights, red for destructive/errors).
- **Native speed:** Measure launch latency and frame time on the target platform for long lists, search and sync.
- **Consistent typography:** Bundled **Geist** (UI) and **Geist Mono** (IDs, timestamps, peer keys, CLI/technical metadata).
- **Accessible scaling:** User-adjustable UI zoom from `80%` to `150%` (`Ctrl++` / `Ctrl+-` / `Ctrl+0`), persisted per app.

## Theme Modes & Semantic Tokens

Target **System**, **Light**, and **Dark** modes. Use semantic roles so a palette change can be checked without changing individual views.

| Semantic Role | Dark Mode | Light Mode |
|---|---|---|
| Canvas (`bg_canvas`) | `#0A0A0A` | `#FFFFFF` |
| Sidebar (`bg_sidebar`) | `#050505` | `#F7F7F9` |
| Elevated surface (`bg_surface`) | `#131313` | `#F3F3F6` |
| Hairline border (`border_hairline`) | `#222222` | `#E4E4E7` |
| Primary ink (`fg_primary`) | `#EDEDED` | `#111111` |
| Secondary ink (`fg_secondary`) | `#B4B4B4` | `#3F3F46` |
| Muted ink (`fg_muted`) | `#8A8A8A` | `#71717A` |
| Accent blue / green / amber / red | `#0070F3` / `#30A46C` / `#F5A623` / `#E5484D` | `#0066E0` / `#15803D` / `#D97706` / `#DC2626` |

## Required Desktop UX Patterns

- **Global Command / Search (`Ctrl+K` / `Cmd+K`):** Instant fuzzy search & jump across conversations, threads, tasks, or library items.
- **In-view Find (`Ctrl+F`)** and **Quick Compose (`Ctrl+N`)** with full `Tab`/`Shift+Tab` keyboard traversal.
- **Sync & Relay Transparency:** Expose connection state (Direct P2P QUIC vs. Relayed vs. Offline), a **Local / Direct only** toggle, custom relay URL override, and a link to `www.atlify.com/status`.
- **Privacy-respecting Updates:** Follow [RFC-0003](../rfcs/RFC-0003-releases-and-updates.md) for current product differences. Prefer `atlify-updater` with strict verification, version binding, manual check and opt-out in Settings.
