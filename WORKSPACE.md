# Atlify workspace map

Use one sibling checkout per repository. Changing a library in this directory can affect local composite builds immediately, while deployed clients keep their own release pins. Verify both configurations before a release.

## Where changes belong

| Repository | Responsibility | Boundary to preserve |
|---|---|---|
| [standards](https://github.com/atlifylabs/standards) | Design tokens, wire registry, product identifiers, release rules and development checks | Update the relevant RFC and test compatibility before changing a wire format. |
| [.github](https://github.com/atlifylabs/.github) | Profile, contribution templates and reusable workflows | Test workflow changes with a caller before advancing a major tag. |
| [sdk](https://github.com/atlifylabs/sdk) | Rust identity, networking, sync, FFI helpers, GPUI and updater crates | Release and tag the library before changing consumers. Include concurrency and malformed-input tests. |
| [android](https://github.com/atlifylabs/android) | Compose, appearance, runtime, QR and scanning primitives | Lytt imports the modules. A sibling `includeBuild` on its own tells us nothing about which components an app uses. |
| [apple](https://github.com/atlifylabs/apple) | Swift palette, ticket shape and diagnostic helpers | Test on macOS. The consuming app still owns authorization, storage and its UI. |
| [relay](https://github.com/atlifylabs/relay) | Relay deployment, metrics pusher, external monitor and authenticated smoke test | Separate public observations from authenticated end-to-end connectivity. |
| [web](https://github.com/atlifylabs/web) | Site, SolidJS UI package, status API, release catalog and redirects | Surface unavailable or stale readings. Derive badges from published releases, independent of checkout versions. |
| [skriv](https://github.com/atlifylabs/skriv) | SMS/MMS phone and GPUI desktop | Keep all three installed pairing and sync ALPNs. Retain the Android package, signing key and existing data. |
| [tavle](https://github.com/atlifylabs/tavle) | Workspace, CLI, desktop, mobile bridge and daemon | Own network, invite format and signed update protocol. The daemon runs the board protocol. |
| [lytt](https://github.com/atlifylabs/lytt) | Player, media catalog, playback state and transfer | Keep playback and media usable offline. Verify SDK and Android dependency selection independently. |
| Ark (Paper) | Desktop notes preview, backed by local SQLite and optional Heim history | Keep conflicting revisions until an explicit merge. Pins stay local. |
| [heim](https://github.com/atlifylabs/heim) | User-operated replica server for opaque records and blobs | Node-wide access. Clients own encryption and need a dedicated integration before catch-up works. |
| [gnist](https://github.com/atlifylabs/gnist) | Local BLE phone key and E-Ink vehicle controls | Preserve `com.atlify.gnist`, the signing key and vehicle pairing. Use demo fixtures for UI testing. |
| [hvisk](https://github.com/atlifylabs/hvisk) | Signal Android client and Rust bridge | Preserve `com.atlify.hvisk`, signing lineage, storage schema and GPL boundary. Review dependency updates separately from publication. |

## What actually interoperates

Released Skriv, Lytt and Heim builds pin the Rust SDK at `v0.1.0`. The development branches pin a reviewed SDK commit for Heim and Windows icons. Switch to a published SDK tag before a product release. They share some building blocks but speak different protocols. Tavle maintains its own networking implementation. A relay forwards encrypted traffic between online peers. Heim stores opaque payloads for later retrieval. An operational relay cannot establish that a replica has accepted, retained or delivered an app's data.

| App | User-facing pairing or invitation | Path to test |
|---|---|---|
| Skriv | `skriv-pair:` | Forward and reverse phone/desktop pairing, reconnect, draft and attachment transfer |
| Lytt | `atlify1_` | Pair, change a queue offline, reconnect, resume playback and fetch missing media |
| Tavle | `ab1_` | Join a workspace, reconnect and converge events without duplicate task claims |
| Heim | `atlify1_` plus independent operator authorization | Allow a disposable peer, round-trip ciphertext, revoke, retry and verify denial |

See [wire identifiers](rfcs/RFC-0001-iroh-transport-and-relays.md), [ticket handling](rfcs/RFC-0002-identity-and-pairing.md) and [replica scope](rfcs/RFC-0004-personal-home-node.md). Verify the direct-only setting in the actual endpoint builder. Switching off relays does not by itself stop public discovery. Never forward transport credentials to a third-party host.

## UI and code organization

- **Web.** Keep theme, focus, copy feedback and status components in `web/packages/ui`. Test keyboard dismissal, failed clipboard access, denied storage and reduced motion. Exercise all routes at phone and desktop widths. Validate screenshots against both themes and show unknown, stale and retry states independently of normal relay data.
- **E-Ink phones.** Use [the E-Ink rules](design/EINK.md). Lytt is the current shared-component consumer. Skriv and Hvisk have local UI modules, and Gnist uses Mudita controls directly. Start a migration with a simple settings row and compare both themes, text wrapping, tap targets and refresh behavior on hardware. Keep vehicle commands, messages and account state out of screenshot fixtures.
- **Desktop.** Skriv and Tavle each have over 10,000 lines in their respective UI `app.rs` files. Extract panes with independent state and keyboard tests before moving shared widgets into the SDK. Lytt's player and Tavle's board need different interactions. The most useful shared tests cover palette roles, focus, zoom, search and offline indicators.
- **Windows.** Skriv, Lytt and the Ark preview carry identical `vendor/gpui_renderer_d3d11` snapshots. Compare them when upgrading GPUI. Prefer one upstream fix after testing Windows startup and shader compilation in both apps.
- **Mobile.** Keep generated bindings out of view logic. Split the large Lytt screen collection by playback, library and settings. For Hvisk, isolate activity lifecycle and intents before extracting additional screens. For Gnist, test the BLE state machine with a fake transport before splitting the repository and phone-key code.
- **Home display.** Use the [Heim renderer](https://github.com/atlifylabs/heim/blob/main/deploy/panel.py) and a timestamped local snapshot. The screen needs no node key or database access. Test stale data, daemon restart, power loss and repeated panel refresh. Delay private widgets until the owner has chosen a trust model.

## Release and operations checklist

1. Review [current update support](rfcs/RFC-0003-releases-and-updates.md). Skriv, Lytt and Tavle have different release formats. Confirm the actual downloaded payload, signature and version. A successful redirect or a checksum alone is insufficient.
2. Verify clean, locked builds using the published dependency tags. Exercise the candidate SDK separately in disposable worktrees. `scripts/link-local.sh on` overrides Cargo resolution and can change the lockfile. Use `off` when finished. Do not commit that configuration or its lockfile changes.
3. For relay changes, compare status samples, their ages and authenticated forced-relay transfers independently. Test a failed storage read without live credentials. A missing observation must never count as successful uptime or a confirmed relay outage.
4. Preserve app IDs, user keys and protocol identifiers through upgrades. Follow the [release runbook](RELEASING.md) and [branch rules](VERSIONING.md). Run the scanner against the actual outgoing commits before every push.

## Checks from the common parent

With Python 3.11+, Git and all sibling repos available, the offline check reads the repository table in [AGENTS.md](AGENTS.md), app manifests, Android IDs, iOS project, wire constants, product logos and website image paths.

```sh
./standards/scripts/check-workspace.py
./standards/scripts/check-workspace.py --releases
./standards/scripts/check-workspace.py --history
./standards/scripts/check-workspace.py --published --releases
./standards/scripts/privacy-scan.sh sdk --range origin/main..HEAD
```

Use `--releases` at a release checkpoint to require exact agreement with the web catalog. Use `--history` after fetching complete histories to audit local `origin/main` references. Where a repository has no `main` yet, refresh the default with `git remote set-head origin -a` after fetching. The check then uses that tracked default. It reports counts without publishing names and returns a failure on any exception. The privacy scanner checks tracked contents and outgoing metadata. Review screenshots, binaries and logs separately for identifiers a pattern cannot recognize.

For an organization-wide identity review, `--published` queries each configured `origin`
for live branch and tag IDs. It audits the commits reachable from those IDs and the
taggers and messages of annotated tags. It does not use cached branch positions, change
references, or push. Fetch complete histories and tags first. A missing object or an
unreachable remote fails the check. The scope excludes external clones, GitHub pull
request archives and release upload metadata.

When integrating an approved pull request, verify its exact head against the single
local commit and its base against the current remote `main`. Check CI for that head,
scan the outgoing range and use the authorized fast-forward path in
[VERSIONING.md](VERSIONING.md). Run the published audit after integration.

In `web`, `npm run releases:check` compares that catalog to the latest stable GitHub releases over the network. `npm run releases:sync` writes the catalog for review. Run `npm test`, `npm run typecheck` and `npm run build` before deployment.
