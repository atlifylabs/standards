# Atlify: README Design Standard

Repository READMEs are **developer-oriented**, **beautifully structured**, and follow the exact same calm, intentional design language as our apps and website.

## Core Principles

1. **No inline screenshots in READMEs.** Keep screenshot assets under `docs/screenshots/` for the website (`atlify.com/<slug>`) and release notes; link cleanly to the app's webpage instead.
2. **Hyperlink every domain.** Never write bare `Name (atlify.com)` headings. Put the clean project title in `# Title` and hyperlink `[atlify.com](https://atlify.com)` in the metadata bar directly beneath the tagline.
3. **One mark per heading.** Use a 40px light/dark `picture` before the title. App repositories use the product mark. Infrastructure and libraries use the Atlify Hex Node. Run `./standards/scripts/sync-brand.py --write` in the workspace to refresh the headers.
4. **Calm, scannable hierarchy.** Use generous structure, concise tables, copy-pasteable commands, and plain English without em dashes or marketing fluff.

## Canonical Template

~~~~markdown
# <Project Name>

> **<Translation>** (*<norwegian>*) · <One crisp sentence explaining what this is and how it works.>

[atlify.com/<slug>](https://atlify.com/<slug>) · [Releases](https://github.com/atlifylabs/<slug>/releases/latest) · [Relay Status](https://atlify.com/status) · `Apache-2.0`

---

## Architecture

| Component | Stack | Role |
|---|---|---|
| ... | ... | ... |

## Quickstart

```bash
# Copy-pasteable build / test / run commands (prefer mbx for Rust)
```

## Technical Notes

- Concise operational details (ALPNs, package continuity, local linking, env vars).

## License

Apache-2.0. See [LICENSE](./LICENSE).
~~~~

For English-named platform repositories (`sdk`, `android`, `apple`, `web`, `relay`, `standards`), omit the Norwegian translation prefix and start the blockquote directly with the crisp technical summary.
