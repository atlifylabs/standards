# Atlify Web Design & Engineering Standard (SolidJS)

All Atlify web properties (`atlify.com`, product pages, `/status`, and companion web views) are built with **SolidJS** (`solid-js` + Vite + Tailwind CSS v4), never React or Next.js.

## Platform Component Parity (`@atlify/ui`)

Just as Atlify shares native UI components per OS across `sdk` (`atlify-gpui`), `android` (`com.atlify:eink-ui` and `com.atlify:ui`), and `apple` (`AtlifyKit`), **`atlifylabs/web`** exports the shared SolidJS design system in **`packages/ui` (`@atlify/ui`)**:

| Platform Repo | Shared UI Package | Target |
|---|---|---|
| `atlifylabs/sdk` | `atlify-gpui` | Native Desktop (Windows, macOS, Linux) |
| `atlifylabs/android` | `com.atlify:eink-ui`, `com.atlify:ui` | E-Ink Android (MMD) & Standard Android (Material 3) |
| `atlifylabs/apple` | `AtlifyKit` | iOS & macOS SwiftUI |
| `atlifylabs/web` | `@atlify/ui` (`packages/ui`) | SolidJS Web apps & dashboards |

`@atlify/ui` owns the canonical web tokens (`tokens.css`), geometric SVG marks (`LogoMark`), `ThemeToggle`, `Button`, `Card`, `Badge`, `SegmentedControl`, `SectionHeader`, `StatusPill`, and `CodeBlock`.

## Visual, Copy & Screenshot Craft

- **Palette:** Quiet monochrome matching `atlify-gpui` (white/near-black canvas, subtle elevated surface, `1px` hairlines, restrained semantic green/blue/amber/red status dots). Always support System, Light, and Dark modes with zero flash on load.
- **Typography:** Geist (UI) and Geist Mono (versions, commands, protocols, metadata).
- **Voice & Copy:** Write like a calm engineer explaining a well-made tool to another person. Prefer short, direct sentences and plain periods. Avoid em dashes, exclamation-mark hype, buzzwords, and internal metaphors.
- Apply the [public description guidelines](../BRANDING.md#public-descriptions) to the homepage, app catalog, metadata, diagram labels and image descriptions. Link to technical documentation for compatibility and setup details.
- **Editorial Screenshots (Never Dump):**
  - Never dump a raw wall of 10+ screenshots onto a page. Curate 1 primary hero moment plus 2–3 intentional feature spotlights with clear explanations, placing additional screens behind an optional collapsed drawer.
  - Screenshots follow the site's active Light/Dark theme automatically (via `useIsDark()`), smoothly crossfading between real Light and Dark app captures. Never use gimmicky split-sliders or per-image theme toggles.
  - Every gallery entry, enlarged view and animation frame needs a matching capture in both themes. Use `mediaPair("app", "screen")` in the website catalog and keep both PNGs in `web/public/media/<app>/`. Use synthetic data, keep QR codes readable, and give motion demos a still view for reduced motion. `npm test` in `web` validates the pairs.
  - All Atlify apps (desktop, standard mobile, and E-Ink) should ship real Light and Dark themes so every showcase screenshot and recording matches the site seamlessly.
- **Privacy:** Zero analytics scripts, zero tracking cookies, zero third-party beacons.
