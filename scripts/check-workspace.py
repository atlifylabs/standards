#!/usr/bin/env python3
"""Check sibling Atlify repositories. Offline unless --published is selected."""

import argparse
import json
import re
import subprocess
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
IDENTITY = "kongeskog <330192975+kongeskog@users.noreply.github.com>"
ANDROID = {
    "gnist": ("", "com.atlify.gnist"),
    "hvisk": ("", "com.atlify.hvisk"),
    "lytt": ("apps/android", "com.atlify.lytt"),
    "skriv": ("android", "com.atlify.skriv"),
}
PROTOCOLS = {
    "heim": "src/proto.rs",
    "lytt": "crates/lytt-proto/src/lib.rs",
    "skriv": "crates/skriv-proto/src/lib.rs",
    "tavle": "crates/tavle-network/src/lib.rs",
}


def git(repo, *args):
    return subprocess.check_output(["git", "--no-replace-objects", "-C", repo, *args], text=True).strip()


def published_refs(repo):
    """Use exact published object IDs, even if a local branch or tag is stale."""
    lines = git(repo, "ls-remote", "--refs", "--heads", "--tags", "origin").splitlines()
    refs = {name: oid for oid, name in (line.split("\t") for line in lines)}
    if "refs/heads/main" not in refs:
        # A new project may still be using its initial topic branch. Require a
        # real default branch and keep every published head and tag in scope.
        advertised = git(repo, "ls-remote", "--symref", "origin", "HEAD")
        default = re.search(r"^ref: (refs/heads/[^\s]+)\tHEAD$", advertised, re.M)
        if not default or default[1] not in refs:
            raise ValueError("origin did not advertise a default branch")
    tags = [oid for name, oid in refs.items() if name.startswith("refs/tags/")]
    for oid in tags:
        # A lightweight tag points directly at a commit. Check every tagger
        # when annotated tags point at other tags.
        while git(repo, "cat-file", "-t", oid) == "tag":
            headers, _, message = git(repo, "cat-file", "tag", oid).partition("\n\n")
            tagger = re.search(r"^tagger (.+) \d+ [+-]\d{4}$", headers, re.M)
            if not tagger or tagger[1] != IDENTITY or COAUTHOR.search(message):
                raise ValueError("published tag requires identity review")
            oid = field(headers, r"^object ([0-9a-f]+)$")
        if git(repo, "cat-file", "-t", oid) != "commit":
            raise ValueError("published tag does not resolve to a commit")
    print(f"  {repo.name}: {len(refs) - len(tags)} published branches, {len(tags)} tags")
    return sorted(set(refs.values()))


COAUTHOR = re.compile(r"^[ \t]*co-authored-by\s*:", re.I | re.M)


def history(repo, *, published=False):
    """Count each reachable commit once without printing identities or messages."""
    if git(repo, "rev-parse", "--is-shallow-repository") == "true":
        raise ValueError("fetch full history before auditing")
    if published:
        tips = published_refs(repo)
    else:
        main = "refs/remotes/origin/main"
        default = "refs/remotes/origin/HEAD"
        refs = git(repo, "for-each-ref", "--format=%(refname)", main, default).splitlines()
        if main in refs:
            tips = [main]
        elif default in refs:
            target = git(repo, "symbolic-ref", default)
            if not target.startswith("refs/remotes/origin/") or target not in git(
                repo, "for-each-ref", "--format=%(refname)", target
            ).splitlines():
                raise ValueError("invalid origin default branch")
            tips = [target]
        else:
            raise ValueError("fetch origin and set its remote HEAD before auditing")
    log = git(repo, "log", "--format=%an <%ae>%x00%cn <%ce>%x00%B%x00", *tips, "--")
    fields = log.split("\0")
    commits = identities = trailers = 0
    for author, committer, message in zip(fields[0::3], fields[1::3], fields[2::3]):
        unexpected = author.lstrip("\n") != IDENTITY or committer != IDENTITY
        credits = len(COAUTHOR.findall(message))
        identities += unexpected
        trailers += credits
        commits += unexpected or credits > 0
    if commits:
        print(f"  {repo.name}: {commits} distinct commits, {identities} identity mismatches, {trailers} co-author lines")
    return commits


def field(text, pattern):
    value = re.search(pattern, text, re.M)
    if not value:
        raise ValueError(f"missing field matching {pattern}")
    return value[1]


def product_version(repo):
    versions, builds = set(), set()
    if (repo / "Cargo.toml").exists():
        manifest = tomllib.loads((repo / "Cargo.toml").read_text())
        versions.add(manifest.get("workspace", manifest)["package"]["version"])
    if repo.name in ANDROID:
        subdir, package = ANDROID[repo.name]
        app = repo / subdir
        gradle = (app / "app/build.gradle.kts").read_text()
        if field(gradle, r'applicationId\s*=\s*"([^"]+)"') != package:
            raise ValueError("Android package changed, review upgrade compatibility")
        props = (app / "gradle.properties").read_text()
        if re.search(r"^versionName=", props, re.M):
            versions.add(field(props, r"^versionName=(.+)$"))
            builds.add(int(field(props, r"^versionCode=(\d+)$")))
        else:
            versions.add(field(gradle, r'versionName\s*=\s*"([^"]+)"'))
            builds.add(int(field(gradle, r"versionCode\s*=\s*(\d+)")))
        if repo.name == "hvisk":
            env = (repo / "rust/crates/still-signal/src/env.rs").read_text()
            versions.add(field(env, r'USER_AGENT: &str = "(?:Hvisk|Still)/([^"]+)";'))
    ios = repo / "apps/ios/project.yml"
    if ios.exists():
        text = ios.read_text()
        versions.add(field(text, r'MARKETING_VERSION: "([^"]+)"'))
        builds.add(int(field(text, r'CURRENT_PROJECT_VERSION: "(\d+)"')))
    if len(versions) != 1:
        raise ValueError(f"conflicting app versions {sorted(versions)}")
    version = versions.pop()
    major, minor, patch = map(int, version.split("-", 1)[0].split("."))
    expected = major * 1_000_000 + minor * 1_000 + patch
    if builds and builds != {expected}:
        raise ValueError(f"expected mobile build {expected}, found {sorted(builds)}")
    return "v" + version


def showcase_assets(catalog):
    """Account for older checkouts and both variants of every site-owned frame."""
    assets = set(re.findall(r'rawAsset\("([\w-]+)", "([^"]+)"\)', catalog))
    pairs = re.findall(r'mediaPair\(\s*"([\w-]+)",\s*"([\w-]+)"\s*,?\s*\)', catalog)
    for app, name in pairs:
        for theme in ("light", "dark"):
            assets.add(("web", f"public/media/{app}/{name}-{theme}.png"))
    return sorted(assets)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--history", action="store_true", help="audit origin/main or the tracked origin default when main is absent")
    parser.add_argument("--published", action="store_true",
                        help="audit all live origin branches and tags using already fetched objects")
    parser.add_argument("--releases", action="store_true", help="require checkout versions to equal published web badges")
    args = parser.parse_args()
    standards = ROOT / "standards"
    repos = re.findall(r"^\| `([.\w-]+)` \|", (standards / "AGENTS.md").read_text(), re.M)
    releases = json.loads((ROOT / "web/shared/releases.json").read_text())
    catalog = (ROOT / "web/src/lib/catalog.ts").read_text()
    rfc = (standards / "rfcs/RFC-0001-iroh-transport-and-relays.md").read_text()
    errors = []
    exceptions = 0
    for name in repos:
        repo = ROOT / name
        if not (repo / ".git").exists():
            errors.append(f"{name}: missing checkout")
            continue
        if not (repo / "LICENSE").is_file() or not (repo / "README.md").is_file():
            errors.append(f"{name}: missing LICENSE or README")
        try:
            if args.history or args.published:
                exceptions += history(repo, published=args.published)
            if name in PROTOCOLS:
                text = (repo / PROTOCOLS[name]).read_text()
                ids = re.findall(r'const \w*ALPN: &\[u8\] = b"([^"]+)"', text)
                if not ids or any(f"`{proto}`" not in rfc for proto in ids):
                    errors.append(f"{name}: check ALPN registration in RFC-0001")
            if name in releases:
                version = product_version(repo)
                print(f"  {name}: checkout {version}, catalog {releases[name]}")
                if args.releases and version != releases[name]:
                    errors.append(f"{name}: release version differs")
        except (OSError, KeyError, ValueError, subprocess.CalledProcessError) as exc:
            errors.append(f"{name}: {exc}")
    if exceptions:
        errors.append(f"{exceptions} distinct commits require identity review")
    if len(set(repos)) != len(repos) or not repos or set(releases) - set(repos):
        errors.append("check repository registration in AGENTS.md")
    assets = showcase_assets(catalog)
    if not assets:
        errors.append("no website showcase assets found, check catalog format")
    for name, path in assets:
        if not (ROOT / name / path).is_file():
            errors.append(f"{name}: missing showcase asset {path}")
    for name in releases:
        for directory in (standards / "assets/logos", ROOT / "web/public/logos"):
            if not (directory / (name + ".svg")).is_file():
                errors.append(f"{name}: missing product logo in {directory.parent.name}")
    for error in errors:
        print("FAIL:", error, file=sys.stderr)
    print(f"Checked {len(repos)} repositories and {len(assets)} website assets")
    return int(bool(errors))


if __name__ == "__main__":
    sys.exit(main())
    # The server release badge and preview manager have independent version numbers.
    if repo.name == "heim" and (repo / "clients/android").is_dir():
        app = repo / "clients/android"
        gradle = (app / "app/build.gradle.kts").read_text()
        if field(gradle, r'applicationId\s*=\s*"([^"]+)"') != "com.atlify.heim":
            raise ValueError("Heim Android package changed")
        props = (app / "gradle.properties").read_text()
        manager = tomllib.loads((repo / "clients/heim-ffi/Cargo.toml").read_text())
        if field(props, r"^versionName=(.+)$") != manager["package"]["version"]:
            raise ValueError("Heim manager versions differ")
