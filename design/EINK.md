# Atlify E-Ink Design System

Our E-Ink standard builds on **Mudita Mindful Design (MMD)** (`com.mudita:MMD:1.0.2`) and is implemented in `atlifylabs/android` (`com.atlify:eink-ui`) for Mudita Kompakt (480×800 px, 213 dpi, Android 12) and similar monochrome E-Ink hardware.

## Three Core E-Ink Rules

1. **Always show UI controls:** Gestures (swipe, long-press) may supplement visible controls, never replace them.
2. **Avoid grey:** Use black ink on white in Light mode and white ink on black in Dark mode. Use dotted lines or weight/border contrast instead of grey fills or faded disabled text.
3. **Follow the lines:** Keep list rows equal height so dividers land in the same vertical positions when scrolling, minimizing ghosting and battery draw.

## Visual & Motion Tokens

- **Palette:** Use `System / Light / Dark` and the canonical [DESIGN.md](../DESIGN.md) E-Ink palette. Keep QR codes black on a white quiet zone in either theme. Draw primary header actions as outlined controls.
- **Typography:** Lato Medium (`com.mudita:MMD` defaults); body text `18sp`+, generous line height, zero italics.
- **Icons:** Custom open line icons (`1.8dp` stroke, rounded caps/joins) provided by `AtlifyIcons` in `com.atlify:eink-ui`. Do not mix filled Material icons.
- **Elevation & Motion:** Zero elevation (`0.dp`), zero shadows, zero gradients, zero ripple (`NoIndication`), zero slide/fade/pull-to-refresh animations. State changes snap cleanly in a single frame.
- **Layout:** Single-column push/pop navigation, `16dp` horizontal margins, `48dp` minimum tap targets, `64dp` header + `3dp` solid MMD divider, `72dp` list rows separated by dotted dividers.
- **Redraw discipline:** Make every periodic update explicit (e.g. tick clocks on the minute, never redraw while backgrounded).
- **Calm settings:** A settings row is a label and a control — avoid explanatory paragraphs unless clarifying an irreversible action.

## Kompakt launcher icons

Keep the symbol from the [shared SVGs](../assets/logos). Android uses a 108 × 108 viewport and a rounded square that reaches the edges. The outside corner radius is 25.67 units. Both the frame and the symbol use a 3.33-unit line after scaling, about two pixels at 64 × 64. Keep the spaces inside Lytt’s earcups and between Skriv’s message lines open. Hvisk uses its original round speech bubble with a short tail at the lower left.

Run `./standards/scripts/sync-brand.py --write` from the workspace root. The generator compensates for Android scaling the strokes inside a vector group. It emits the same geometry with reversed ink and canvas colors in `drawable-night`. Changing the website’s stroke weight leaves the Android weight intact.

This Android 12 comparison shows the original Kompakt icons, the heavier branding pass, and the current light and dark resources from the APKs. Heim first appeared in the heavier set.

![Skriv, Lytt, Gnist, Hvisk and Heim launcher icons at 64 pixels](kompakt-launchers.png)

## Shared Components (`com.atlify:eink-ui` + `:scanner` + `:runtime`)

Prefer these exports where they fit. Migrate app-local components one screen at a time with Light and Dark captures on the target device.

- `:eink-ui` provides `AtlifyEinkTheme`, `LocalEinkPalette`, `NoIndication`, `AtlifyIcons`, `EinkScreen`, `SquareIconButton`, `NavRow`, `SwitchRow`, `ChoiceRow`, `DottedDivider` and `StatusFooter`.
- `:core` provides `QrCodeGenerator.encodeBitmap`, `AtlifyHaptics` and appearance preferences.
- `:scanner` provides `QrScanner`.
- `:runtime` provides `SilentKeepAliveService` and `BackgroundRuntime`.

## Ambient displays

An unattended panel may have no touch input and can retain the last frame after losing power. Include the observation time, indicate stale data with text, use the panel's native contrast and redraw only when the displayed content changes or the driver requires a refresh. Test ghosting and power loss on the actual panel. Keep credentials, private notifications and pairing codes off the screen. See [RFC-0004](../rfcs/RFC-0004-personal-home-node.md).
