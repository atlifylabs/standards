# Atlify E-Ink Design System

Our E-Ink standard builds on **Mudita Mindful Design (MMD)** (`com.mudita:MMD:1.0.2`) and is implemented in `atlifylabs/android` (`com.atlify:eink-ui`) for Mudita Kompakt (480×800 px, 213 dpi, Android 12) and similar monochrome E-Ink hardware.

## Three Core E-Ink Rules

1. **Always show UI controls:** Gestures (swipe, long-press) may supplement visible controls, never replace them.
2. **Avoid grey:** Draw in pure black (`#000000`) on pure white (`#FFFFFF`). Use dotted lines or weight/border contrast instead of grey fills or faded disabled text.
3. **Follow the lines:** Keep list rows equal height so dividers land in the same vertical positions when scrolling, minimizing ghosting and battery draw.

## Visual & Motion Tokens

- **Palette:** Pure `#FFFFFF` surfaces and `#000000` ink only. No dark mode or large black fills on E-Ink.
- **Typography:** Lato Medium (`com.mudita:MMD` defaults); body text `18sp`+, generous line height, zero italics.
- **Icons:** Custom open line icons (`1.8dp` stroke, rounded caps/joins) provided by `AtlifyIcons` in `com.atlify:eink-ui`. Do not mix filled Material icons.
- **Elevation & Motion:** Zero elevation (`0.dp`), zero shadows, zero gradients, zero ripple (`NoIndication`), zero slide/fade/pull-to-refresh animations. State changes snap cleanly in a single frame.
- **Layout:** Single-column push/pop navigation, `16dp` horizontal margins, `48dp` minimum tap targets, `64dp` header + `3dp` solid MMD divider, `72dp` list rows separated by dotted dividers.
- **Redraw discipline:** Make every periodic update explicit (e.g. tick clocks on the minute, never redraw while backgrounded).
- **Calm settings:** A settings row is a label and a control — avoid explanatory paragraphs unless clarifying an irreversible action.

## Shared Components (`com.atlify:eink-ui` + `:scanner` + `:runtime`)

Every E-Ink app should consume these directly rather than re-implementing `Common.kt`:
- `NoIndication`, `AtlifyIcons`, `Screen`, `ListRow`, `NavRow`, `SwitchRow`, `ChoiceRow`, `DottedDivider`, `SquareButton`, `ConfirmDialog`, `SearchHeader`, `StatusFooter`, `QrCodeBitmap`
- `QrScannerScreen` (`com.atlify:scanner`)
- `KeepAliveService` (silent `IMPORTANCE_LOW` MediaTek DuraSpeed keep-alive), DuraSpeed whitelist shortcut, tactile single/double-buzz haptics (`com.atlify:runtime`)
