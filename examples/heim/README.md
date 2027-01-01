# Heim interoperability check

This local experiment connects the development SDK to the actual Skriv draft store, Lytt episode model and a temporary Heim daemon. It uses the sibling checkouts described in the [workspace map](../../WORKSPACE.md). The public Android and desktop applications keep their existing SDK pins.

From the parent directory containing `standards`, `sdk`, `heim`, `skriv` and `lytt`, run the following commands with the Heim client preview checked out.

```sh
(cd heim && cargo build --locked --bin heim)
export HEIM_TEST_BIN="$PWD/heim/target/debug/heim"
(cd sdk && cargo test --locked -p atlify-heim --test daemon -- --ignored)
(cd sdk && cargo test --locked -p atlify-heim --example ark)
cargo run --locked --manifest-path standards/examples/heim/Cargo.toml
```

The executable always creates synthetic data and a new daemon on a loopback UDP port. It does not read the user's contacts, media, messages, app directories or configured home server. Each of the four clients has its own new transport identity. Each pair shares one app-specific membership. The test releases the node and temporary storage on exit.

## What the checks establish

- **Skriv (Write).** Two separate Skriv stores map a single test conversation to different local thread IDs. One writer can leave before the other reads. The Loro document merges independent edits and propagates a clear. The experiment never queues a send or transfers an attachment.
- **Lytt (Listen).** The adapter reads the same listened, position and time fields as Android's `TrackStateStore`. It keys an item by a shared test catalog ID. An observation counter orders edits based on known state. Timestamp and origin break ties for unseen concurrent edits. The receiver retains millisecond precision and supplies a complete snapshot to a disposable instance of the real desktop importer, which represents time in whole seconds. Rewinding, marking listened and resetting one item preserve other items.
- **Ark (Paper).** The SDK example in `sdk/crates/atlify-heim` keeps concurrent Markdown heads. A merge names both parents. The README includes a manual two-device walkthrough.

## What still belongs in the apps

These are integration probes. Before enabling real accounts, bind Skriv conversations to verified account and participant identity, define a portable media ID across re-encodes and decide how to keep reset events in the Android export. Add an atomic app outbox or a recoverable edit log so a process exit between a local save and queueing cannot lose a pending change. Review Loro history retention, including deleted text and attachment metadata. Add per-app settings, key storage, revocation and recovery controls. Do not point the test at a personal database.

See the [network architecture](../../ARCHITECTURE.md) for the proposed operating rules.
