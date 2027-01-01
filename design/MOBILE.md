# Atlify Cross-Platform Mobile Architecture

Choose the bridge that matches the product. Keep rendering and platform services native. New code that shares a Rust domain model should expose a small typed interface and exercise generated bindings as part of the app build.

| Product | Integration |
|---|---|
| Skriv | Android under `android/`, generated Rust bindings and a local UI module |
| Lytt | Android under `apps/android/`, generated Rust bindings and shared Android modules |
| Hvisk | Android at the repo root, Rust workspace under `rust/` and local `:still-ui` |
| Gnist | Android and BLE platform APIs at the repo root |
| Tavle | `crates/tavle-mobile-ffi` and the iOS XcodeGen project in `apps/ios/` |

Match the BoltFFI CLI to the Rust crate. Skriv, Lytt and Hvisk use `0.32.1`. Tavle uses `0.33.2`. Keep generated output, app IDs, signing keys and database migrations separate between products.

## Android Layering (`atlifylabs/android`)

| Module | Shared By | Purpose |
|---|---|---|
| `com.atlify:core` | E-Ink + Standard Android | Appearance preferences, QR bitmap generation, diagnostic redaction and haptics |
| `com.atlify:runtime` | E-Ink + Standard Android | Silent keep-alive foreground service, DuraSpeed & battery-optimization helpers, API 31+ guards |
| `com.atlify:scanner` | E-Ink + Standard Android | CameraX/ZXing QR code scanner for Iroh pairing and linking |
| `com.atlify:eink-ui` | E-Ink apps | Mudita Mindful Design (MMD) monochrome zero-animation component library |
| `com.atlify:ui` | Standard Android apps | Material 3 Compose theme |

Apps targeting **both** E-Ink and standard Android may use Gradle product flavors (`eink` vs. `standard`) inside `apps/android/` while sharing 100% of their Rust core, repositories, and ViewModels.

## Apple / iOS Layering (`atlifylabs/apple`)

The Swift package exports `AtlifyPalette`, `AtlifyTicketFormat` and `AtlifyLog`. Its ticket helper checks the shape of input. The app still needs to verify and authorize the ticket using the corresponding protocol. QR presentation, Keychain storage and the host project are app responsibilities. See [AtlifyKit](https://github.com/atlifylabs/apple) for the current build helper and Swift Package Manager setup.
