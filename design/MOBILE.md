# Atlify Cross-Platform Mobile Architecture

Atlify is built E-Ink-first for mindful daily use, while leaving clean architectural room for **standard OLED/LCD Android** and **iOS** clients sharing the exact same Rust core.

## Shared Core Pattern (BoltFFI 0.32+)

Every Rust-backed product repo (`skriv`, `tavle`, `lytt`, Wave 3 apps) exposes a single `<slug>-ffi` crate using **BoltFFI** and `atlify-ffi`:
- Generates **Kotlin JNI bindings** for `apps/android/` (`aarch64-linux-android`, optional `x86_64-linux-android` for emulators).
- Generates **Swift XCFramework bindings** for `apps/ios/` (`aarch64-apple-ios`, `aarch64-apple-ios-sim`).
- Business logic, SQLite/CRDT/DAG persistence, cryptography, and Iroh networking live in Rust — mobile UI layers stay thin, reactive, and stateless over typed models.

## Android Layering (`atlifylabs/android`)

| Module | Shared By | Purpose |
|---|---|---|
| `com.atlify:core` | E-Ink + Standard Android | Semantic tokens, QR bitmap generation, BoltFFI coroutine adapters, PII-safe logger, haptics |
| `com.atlify:runtime` | E-Ink + Standard Android | Silent keep-alive foreground service, DuraSpeed & battery-optimization helpers, API 31+ guards |
| `com.atlify:scanner` | E-Ink + Standard Android | CameraX/ZXing QR code scanner for Iroh pairing and linking |
| `com.atlify:eink-ui` | E-Ink apps | Mudita Mindful Design (MMD) monochrome zero-animation component library |
| `com.atlify:ui` | Standard Android apps | Material 3 Compose implementation matching `atlify-gpui`'s Geist Light/Dark/System language |

Apps targeting **both** E-Ink and standard Android may use Gradle product flavors (`eink` vs. `standard`) inside `apps/android/` while sharing 100% of their Rust core, repositories, and ViewModels.

## Apple / iOS Layering (`atlifylabs/apple`)

- Swift Package **`AtlifyKit`** provides SwiftUI design tokens matching `atlify-gpui` (Geist / SF Mono, Light/Dark/System), QR pairing sheets, Keychain Ed25519 key storage, and XCFramework build templates (`project.yml` via XcodeGen).
- Consumed via Swift Package Manager (`https://github.com/atlifylabs/apple`) or local path override during development.
