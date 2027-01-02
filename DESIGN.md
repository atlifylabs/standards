---
name: Atlify Design System
colors:
  background: "#ffffff"
  on-background: "#111111"
  surface: "#f3f3f6"
  surface-variant: "#f7f7f9"
  surface-hover: "#ececf1"
  on-surface: "#111111"
  on-surface-variant: "#3f3f46"
  muted: "#71717a"
  outline: "#c8c8d0"
  outline-variant: "#e4e4e7"
  primary: "#111111"
  on-primary: "#ffffff"
  dark-background: "#0a0a0a"
  dark-on-background: "#ededed"
  dark-surface: "#131313"
  dark-surface-variant: "#050505"
  dark-surface-hover: "#1a1a1a"
  dark-on-surface: "#ededed"
  dark-on-surface-variant: "#b4b4b4"
  dark-muted: "#8a8a8a"
  eink-light-canvas: "#ffffff"
  eink-light-ink: "#000000"
  eink-dark-canvas: "#000000"
  eink-dark-surface: "#141414"
  eink-dark-ink: "#ffffff"
  eink-dark-muted: "#d4d4d4"
  accent-green: "#15803d"
  accent-green-dark: "#30a46c"
  accent-amber: "#d97706"
  accent-red: "#dc2626"
  accent-blue: "#0066e0"
typography:
  headline-lg:
    fontFamily: Geist
    fontSize: 48px
    fontWeight: "600"
    lineHeight: 52px
    letterSpacing: -0.03em
  headline-md:
    fontFamily: Geist
    fontSize: 24px
    fontWeight: "600"
    lineHeight: 32px
    letterSpacing: -0.02em
  body-lg:
    fontFamily: Geist
    fontSize: 16px
    fontWeight: "400"
    lineHeight: 26px
    letterSpacing: 0em
  body-md:
    fontFamily: Geist
    fontSize: 14px
    fontWeight: "400"
    lineHeight: 22px
    letterSpacing: 0em
  label-mono:
    fontFamily: Geist Mono
    fontSize: 12px
    fontWeight: "500"
    lineHeight: 16px
    letterSpacing: 0.02em
rounded:
  sm: 4px
  md: 6px
  lg: 8px
  xl: 12px
  device: 22px
  full: 9999px
spacing:
  unit: 4px
  container-max: 1024px
  gutter: 24px
  eink-row-height: 72px
  eink-topbar-height: 64px
  eink-tap-target: 48px
components:
  button-primary-light:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    height: 36px
  button-primary-dark:
    backgroundColor: "{colors.dark-on-background}"
    textColor: "{colors.dark-background}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    height: 36px
  button-surface-light:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    height: 32px
  button-surface-light-hover:
    backgroundColor: "{colors.surface-hover}"
    textColor: "{colors.on-surface}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    height: 32px
  button-surface-dark:
    backgroundColor: "{colors.dark-surface}"
    textColor: "{colors.dark-on-surface}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    height: 32px
  button-surface-dark-hover:
    backgroundColor: "{colors.dark-surface-hover}"
    textColor: "{colors.dark-on-surface}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    height: 32px
  codeblock-light:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    typography: "{typography.label-mono}"
    rounded: "{rounded.lg}"
    padding: 16px
  codeblock-dark:
    backgroundColor: "{colors.dark-surface}"
    textColor: "{colors.dark-on-surface}"
    typography: "{typography.label-mono}"
    rounded: "{rounded.lg}"
    padding: 16px
  caption-light:
    backgroundColor: "{colors.background}"
    textColor: "{colors.muted}"
    typography: "{typography.label-mono}"
  caption-dark:
    backgroundColor: "{colors.dark-background}"
    textColor: "{colors.dark-muted}"
    typography: "{typography.label-mono}"
  status-ok-light:
    backgroundColor: "{colors.background}"
    textColor: "{colors.accent-green}"
    typography: "{typography.label-mono}"
    rounded: "{rounded.full}"
  status-ok-dark:
    backgroundColor: "{colors.dark-background}"
    textColor: "{colors.accent-green-dark}"
    typography: "{typography.label-mono}"
    rounded: "{rounded.full}"
  status-warn:
    backgroundColor: "{colors.dark-background}"
    textColor: "{colors.accent-amber}"
    typography: "{typography.label-mono}"
    rounded: "{rounded.full}"
  status-error:
    backgroundColor: "{colors.background}"
    textColor: "{colors.accent-red}"
    typography: "{typography.label-mono}"
    rounded: "{rounded.full}"
  link-accent:
    backgroundColor: "{colors.background}"
    textColor: "{colors.accent-blue}"
    typography: "{typography.body-md}"
  eink-row-light:
    backgroundColor: "{colors.eink-light-canvas}"
    textColor: "{colors.eink-light-ink}"
    height: 72px
  eink-row-dark:
    backgroundColor: "{colors.eink-dark-canvas}"
    textColor: "{colors.eink-dark-ink}"
    height: 72px
  eink-card-dark:
    backgroundColor: "{colors.eink-dark-surface}"
    textColor: "{colors.eink-dark-muted}"
    rounded: "{rounded.lg}"
    padding: 16px
---

## Overview

Atlify is **the interconnected OS for humans**: calm, offline-first, peer-to-peer software written in Rust across E-Ink phones, native desktops, mobile devices, and personal home nodes.

Our visual language is **quiet architectural monochrome**. Every surface, across web, GPUI desktop, and E-Ink Android, relies on pure typographic hierarchy, crisp 1px hairline borders, and high-contrast ink over canvas. Color is reserved strictly for live telemetry and status (`green` operational/connected, `amber` degraded, `red` unreachable/error).

## Brand Mark

The official Atlify mark is the **Hex Node** (`assets/logos/atlify.svg`): an isometric hexagonal `@` ring enclosing a centered peer node.

- On the web, `favicon.svg` adapts automatically to `prefers-color-scheme: dark`.
- App marks (`skriv.svg`, `tavle.svg`, `lytt.svg`, `heim.svg`, `gnist.svg`, `hvisk.svg`) share the same geometric monochrome weight and adapt via `currentColor`.

The SVGs in `assets/logos/` are the source for the app launchers, inline site logos and theme-aware README headings. From the workspace root, run `./standards/scripts/sync-brand.py --write --native` to regenerate resources across the sibling repositories, then `./standards/scripts/sync-brand.py --native` to check them. Native rendering uses the locked Rust renderer in Skriv. Desktop launchers ship light and dark tiles. Windows icon resources 1 and 2 are light and dark respectively. Use the shell theme for shortcuts and the resolved app theme for running windows via `atlify_gpui::apply_window_icon`. E-Ink devices use pure black ink.

## Color & Theme Discipline

Every interface, visualization, and screenshot ships with **first-class Light and Dark modes** (`System`, `Light`, `Dark`).

- **Never hardcode a dark-only canvas on light pages** (e.g., interactive diagrams and charts must read the active theme and invert cleanly).
- **Never put a glaring inverted solid-white button in a dark header.** Header utility actions (Theme toggle, X, GitHub) use subtle surface fills (`dark-surface` + `dark-outline-variant` border) in Dark mode so the navigation bar stays calm.
- **QR codes in Dark mode** always render black modules over a crisp `#ffffff` quiet zone with at least 8–10dp padding so phone and desktop cameras scan reliably.

## E-Ink Design Philosophy (Evolving Beyond Mudita Mindful Design)

For [Kompakt launcher icons](design/EINK.md#kompakt-launcher-icons), keep the shared symbols and use the device’s lighter 3.33-unit strokes on a 108-unit tile in both themes.

We use Mudita Mindful Design (`com.mudita:MMD`) as a pragmatic E-Ink foundation, **not as gospel**. Where Mudita's stock conventions conflict with Atlify's cleaner monochrome geometry or standard affordances, Atlify's standard wins:

1. **First-class E-Ink Dark Mode:** Every Atlify E-Ink app provides `System / Light / Dark` in Settings, passes a complete inverted `ColorScheme` (including `primaryContainer`, `onPrimaryContainer`, `outline`, `outlineVariant`) into `ThemeMMD(colorScheme = ...)`, and overrides `OutlinedButtonMMD` borders with `BorderStroke(2.dp, palette.ink)` so buttons stay crisp in Dark mode.
2. **Outlined Primary Header Action (`BarPrimary`):** Avoid Mudita Messages' heavy solid-black filled square in the top-right header. Use a crisp `40dp` rounded-square (`2dp` `palette.ink` border on `palette.canvas` fill with `palette.ink` icon) so it harmonizes with the open-line iconography in both Light and Dark modes.
3. **Standard Gear Icon for Settings:** Always use a crisp `1.8dp` open-line **gear** icon for Settings, never the 3-sliders icon (which denotes filters).
4. **Zero Ripple & Zero Ghosting:** Disable Material ripples globally (`LocalIndication provides NoIndication`), avoid floating modal popups (use full-screen action routes instead), and keep minimum touch targets at `48dp` and list rows at `72dp` over `1dp` dotted dividers.
5. **Dynamic Monochrome Illustrations:** Vector hardware art (such as Gnist's vehicle visual) resolves `canvas` and `ink` dynamically at draw time so Light and Dark mode invert instantaneously with zero asset duplication.

## Web & Documentation Standards (`atlify.com`)

- **Stack:** SolidJS + Vite + Tailwind CSS v4 + `@atlify/ui` (Zaidan / Kobalte architecture). Zero Next.js and zero React.
- **Code Blocks:** Never show horizontal scrollbars (`whitespace-pre-wrap break-words`). Copy controls are **icon-only** (`Copy` icon switching to emerald `Check` icon on copy) with `cursor-pointer` and accessible `aria-label` attributes — never `"Copy"` / `"Copied"` button text.
- **App Pages:** Surface the **Latest release** version and link prominently in the hero header alongside status, license, and platforms.
- **Screenshots:** Follow the site's active Light/Dark theme automatically (`useIsDark()`). Never use split-screen drag sliders or artificial light/dark frame toggles around a single static screenshot.
- **Voice:** Plain, concrete, technical prose. No marketing slogans, no wave numbering in UI copy, and **no em dashes**.

## Windows launchers

Run `pwsh -File standards/scripts/windows-icons.ps1` in the sibling workspace to refresh existing desktop, Start and pinned shortcuts. It selects the current taskbar theme and preserves custom arguments. Pass `-Theme Light` or `-Theme Dark` to override it. Shell shortcuts store one icon path, so run it again after switching the shell theme.
