#!/usr/bin/env python3
"""Compile the canonical SVGs into launcher resources, site marks and README artwork."""
import argparse
import math
import re
import subprocess
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MARKS = ROOT / "standards/assets/logos"
APPS = {
    "skriv": "Write", "tavle": "Board", "lytt": "Listen",
    "heim": "Home", "gnist": "Spark", "hvisk": "Whisper",
}
LAUNCHERS = {
    "skriv": "android/app/src/main/res/drawable/ic_launcher_skriv.xml",
    "lytt": "apps/android/app/src/main/res/drawable/ic_lytt.xml",
    "gnist": "app/src/main/res/drawable/ic_car.xml",
    "hvisk": "app/src/main/res/drawable/ic_still.xml",
}


def path_data(node):
    kind = node.tag.split("}")[-1]
    if kind == "path":
        return node.attrib["d"]
    if kind == "rect":
        x, y, w, h, r = (int(node.attrib[k]) for k in ("x", "y", "width", "height", "rx"))
        arc = f"a{r},{r} 0,0 1 "
        return (f"M{x+r},{y}h{w-2*r}{arc}{r},{r}v{h-2*r}{arc}-{r},{r}"
                f"h-{w-2*r}{arc}-{r},-{r}v-{h-2*r}{arc}{r},-{r}Z")
    if kind != "circle":
        raise ValueError(f"Unsupported launcher geometry: {kind}")
    x, y, r = (float(node.attrib[k]) for k in ("cx", "cy", "r"))
    if "stroke-dasharray" not in node.attrib:
        return f"M{x-r:g},{y:g}a{r:g},{r:g} 0,1 0 {2*r:g},0a{r:g},{r:g} 0,1 0 -{2*r:g},0Z"
    # VectorDrawable has no stroke-dasharray. Emit the same arcs as the SVG.
    dash, gap = map(float, node.attrib["stroke-dasharray"].split())

    def point(offset):
        return f"{x + r * math.cos(offset / r):.3f},{y + r * math.sin(offset / r):.3f}"

    length = math.tau * r
    return " ".join(f"M{point(i)}A{r:g},{r:g} 0,0 1 {point(min(i+dash, length))}"
                    for i in (n * (dash + gap) for n in range(math.ceil(length / (dash + gap)))))


def launcher(source):
    lines = ['<!-- Generated from standards/assets/logos by sync-brand.py. -->',
             '<vector xmlns:android="http://schemas.android.com/apk/res/android"',
             '    android:width="48dp" android:height="48dp"',
             '    android:viewportWidth="64" android:viewportHeight="64">']
    for i, node in enumerate(ET.fromstring(source)):
        attrs = {"pathData": path_data(node)}
        if i == 0 or node.get("fill"):
            attrs["fillColor"] = "#FFFFFF" if i == 0 else "#000000"
        if node.get("stroke"):
            attrs.update(strokeColor="#000000", strokeWidth=node.attrib["stroke-width"])
        for svg, android in (("stroke-linecap", "strokeLineCap"), ("stroke-linejoin", "strokeLineJoin")):
            if svg in node.attrib:
                attrs[android] = node.get(svg)
        lines.append("    <path\n        " + "\n        ".join(
            f'android:{k}="{v}"' for k, v in attrs.items()) + " />")
    return "\n".join(lines + ["</vector>", ""])


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--write", action="store_true", help="Regenerate outputs instead of checking")
    cli.add_argument("--native", action="store_true", help="Also build PNG and ICO files using Skriv's resvg tool")
    args = cli.parse_args()
    stale = []

    def output(path, value):
        path = ROOT / path
        data = value.encode() if isinstance(value, str) else value
        if path.is_file() and path.read_bytes() == data:
            return
        if args.write:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
        else:
            stale.append(str(path.relative_to(ROOT)))

    jsx = []
    for name in ("atlify", *APPS):
        svg = (MARKS / f"{name}.svg").read_text()
        output(f"web/public/logos/{name}.svg", svg)
        for theme, ink in (("light", "#111111"), ("dark", "#ededed")):
            output(MARKS / f"{name}-{theme}.svg", svg.replace("currentColor", ink))
        content = re.sub(r"<!--.*?-->", "", svg.split(">", 1)[1].split("</svg>")[0], flags=re.S)
        jsx.extend([f'      <Match when={{props.kind === "{name}"}}>',
                    '        <svg viewBox="0 0 64 64" fill="none" class={cls()} aria-hidden="true">',
                    *("          " + line.strip() for line in content.splitlines() if line.strip()),
                    "        </svg>", "      </Match>"])
        if name in LAUNCHERS:
            output(Path(name) / LAUNCHERS[name], launcher(svg))
        if name in ("lytt", "skriv"):
            output(f"{name}/crates/{name}-desktop/assets/{name}.svg", svg)
        if name == "tavle":
            output("tavle/assets/tavle.svg", svg)
        if name == "gnist":
            output("gnist/docs/icon.svg", svg.replace("<rect ", '<rect fill="white" ', 1))
    component = ROOT / "web/packages/ui/src/LogoMark.tsx"
    s = component.read_text()
    output(component, s[:s.index('      <Match when={props.kind === "atlify"')] +
           "\n".join(jsx) + "\n" + s[s.index('      <Match when={props.kind === "kilde"'):])
    for repo in (*APPS, ".github", ".github/profile", "sdk", "android", "apple", "web", "standards", "relay"):
        readme = ROOT / repo / "README.md"
        header, body = readme.read_text().split("\n", 1)
        name = repo if repo in APPS else "atlify"
        base = f"https://raw.githubusercontent.com/atlifylabs/standards/main/assets/logos/{name}"
        if repo in APPS:
            title = f"{repo.capitalize()} ({APPS[repo]})"
        else:
            title = header.split("</picture> ")[-1].removeprefix("# ")
        output(readme, f'# <picture><source media="(prefers-color-scheme: dark)" srcset="{base}-dark.svg">'
               f'<img src="{base}-light.svg" width="40" height="40" align="center" alt=""></picture> {title}\n{body}')
    if args.native:
        subprocess.run(["mbx", "build", "-p", "make-icon"], cwd=ROOT / "skriv", check=True)
        for name in ("tavle", "skriv", "lytt", "hvisk"):
            dest = Path(name) / f"crates/{name}-desktop/assets"
            targets = [dest / f"{name}.png", dest / f"{name}.ico", None]
            if name == "tavle":
                targets = ["tavle/assets/tavle-icon.png", "tavle/crates/tavle-ui/assets/tavle.ico", None,
                           "tavle/apps/ios/Assets.xcassets/AppIcon.appiconset/Tavle.png"]
            if name == "skriv":
                targets[2] = "skriv/docs/icon.png"
            if name == "hvisk":
                targets = [None, None, "hvisk/docs/icon.png"]
            with tempfile.TemporaryDirectory() as directory:
                paths = [Path(directory) / f"{i}.{ext}" for i, ext in enumerate(("png", "ico", "png", "png")[:len(targets)])]
                subprocess.run([ROOT / "skriv/target/debug/make-icon", MARKS / f"{name}.svg", *paths], check=True)
                for dst, path in zip(targets, paths):
                    if dst:
                        output(dst, path.read_bytes())
    if stale:
        raise SystemExit("Brand drift detected:\n" + "\n".join(stale))
    print("Checked Atlify and six app marks across the workspace.")


if __name__ == "__main__":
    main()
