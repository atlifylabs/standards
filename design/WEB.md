# Atlify Web Design & Engineering Standard (SolidJS)

All public Atlify web properties (`atlify.com`, product landing pages, and dashboards going forward) are built with **SolidJS** (`solid-js` + Vite), not React or Next.js.

## Why SolidJS

- Fine-grained reactivity compiles directly to minimal DOM updates with no Virtual DOM overhead.
- Tiny production JavaScript bundles that load fast even on slow mobile links and E-Ink browsers.
- Clean static output with lightweight Vercel Web Functions only when server routing is required (such as `api/releases/`).

## Visual & Copy Standards

- **Palette:** Quiet monochrome matching `atlify-gpui` (white/near-black canvas, subtle elevated surface, `1px` hairlines, restrained semantic green/blue/amber/red status dots). Always support System, Light, and Dark modes with zero flash on load.
- **Typography:** Geist (UI) and Geist Mono (versions, commands, protocols, technical metadata).
- **Voice & Copy:** Write like a calm engineer explaining a well-made tool to another person.
  - Prefer short, direct sentences and plain periods.
  - Avoid em dashes (`—`), exclamation-mark hype, buzzwords, and internal development metaphors.
  - State concretely what the app does, what stays local, and what leaves the device.
- **Privacy:** Zero analytics scripts, zero tracking cookies, zero third-party ad/telemetry beacons.
