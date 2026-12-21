"""Write THIRD_PARTY_LICENSES.md for everything that ships in the Windows build.

Rust: the normal (non-dev, non-build) dependencies of the `airpods-desktop` package for
x86_64-pc-windows-msvc, from `cargo metadata`. npm: the production packages in
package-lock.json. Each package is listed with its declared license; the license texts found in the
package directories are printed once and name every package that ships the same text.

Usage: python tools/third-party-licenses/generate.py [--check]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "THIRD_PARTY_LICENSES.md"
TARGET = "x86_64-pc-windows-msvc"
APP_PACKAGE = "airpods-desktop"
WORKSPACE_PREFIX = "apd-"
LICENSE_FILE_PREFIXES = ("license", "licence", "copying", "notice", "unlicense")


@dataclass
class Package:
    ecosystem: str
    name: str
    version: str
    license: str
    source: str
    texts: list[str] = field(default_factory=list)


def license_texts(directory: Path) -> list[str]:
    """The license files directly in a package directory, read as UTF-8."""
    if not directory.is_dir():
        return []
    texts = []
    for path in sorted(directory.iterdir()):
        if path.is_file() and path.name.lower().startswith(LICENSE_FILE_PREFIXES):
            try:
                text = path.read_text(encoding="utf-8", errors="replace").strip()
            except OSError as error:
                print(f"warning: cannot read {path}: {error}", file=sys.stderr)
                continue
            if text:
                texts.append(text)
    return texts


def rust_packages() -> list[Package]:
    try:
        output = subprocess.run(
            ["cargo", "metadata", "--format-version", "1", "--locked", "--filter-platform", TARGET],
            cwd=ROOT,
            check=True,
            capture_output=True,
            text=True,
            # Windows would decode with the ANSI code page; cargo writes UTF-8.
            encoding="utf-8",
        ).stdout
    except (OSError, subprocess.CalledProcessError) as error:
        sys.exit(f"cargo metadata failed: {error}")
    metadata = json.loads(output)
    packages = {package["id"]: package for package in metadata["packages"]}
    nodes = {node["id"]: node for node in metadata["resolve"]["nodes"]}
    roots = [package_id for package_id, package in packages.items() if package["name"] == APP_PACKAGE]
    if not roots:
        sys.exit(f"package {APP_PACKAGE} not found in cargo metadata")

    seen: set[str] = set()
    pending = list(roots)
    while pending:
        package_id = pending.pop()
        if package_id in seen:
            continue
        seen.add(package_id)
        for dep in nodes[package_id]["deps"]:
            # Only normal dependencies end up in the program; build and dev dependencies do not.
            if any(kind["kind"] is None for kind in dep["dep_kinds"]):
                pending.append(dep["pkg"])

    result = []
    for package_id in seen:
        package = packages[package_id]
        if package["name"] == APP_PACKAGE or package["name"].startswith(WORKSPACE_PREFIX):
            continue
        directory = Path(package["manifest_path"]).parent
        texts = license_texts(directory)
        if package.get("license_file"):
            texts += license_texts(directory / Path(package["license_file"]).parent)
        result.append(
            Package(
                ecosystem="Rust",
                name=package["name"],
                version=package["version"],
                license=package.get("license") or "see license text",
                source=package.get("repository") or f"https://crates.io/crates/{package['name']}",
                texts=list(dict.fromkeys(texts)),
            )
        )
    return result


def npm_packages() -> list[Package]:
    lock_path = ROOT / "package-lock.json"
    try:
        lock = json.loads(lock_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        sys.exit(f"cannot read {lock_path}: {error}")
    result = []
    for path, entry in lock.get("packages", {}).items():
        if not path or entry.get("dev") or entry.get("devOptional"):
            continue
        name = path.rsplit("node_modules/", 1)[-1]
        directory = ROOT / path
        if not directory.is_dir():
            sys.exit(f"{directory} is missing; run npm ci first")
        result.append(
            Package(
                ecosystem="npm",
                name=name,
                version=entry.get("version", ""),
                license=entry.get("license") or "see license text",
                source=f"https://www.npmjs.com/package/{name}",
                texts=license_texts(directory),
            )
        )
    return result


def render(packages: list[Package]) -> str:
    packages.sort(key=lambda package: (package.ecosystem, package.name.lower(), package.version))
    lines = [
        "# Third-party licenses",
        "",
        "AirPodsDesktop is licensed under GPL-3.0-or-later (see `LICENSE`); its origin is described in",
        "`NOTICE.md`. The Windows build contains the following third-party packages. This file is",
        "generated by `tools/third-party-licenses/generate.py` (`make licenses`); do not edit it.",
        "",
        "| Package | Version | License | Source |",
        "| --- | --- | --- | --- |",
    ]
    lines += [
        f"| {package.name} ({package.ecosystem}) | {package.version} | {package.license} | {package.source} |"
        for package in packages
    ]

    # Many packages ship the same text (MIT and Apache-2.0 mostly): print each text once.
    by_text: dict[str, tuple[str, list[str]]] = {}
    missing = []
    for package in packages:
        if not package.texts:
            missing.append(package)
        for text in package.texts:
            digest = hashlib.sha256(text.encode()).hexdigest()
            by_text.setdefault(digest, (text, []))[1].append(f"{package.name} {package.version}")

    lines += ["", "## License texts", ""]
    for text, names in sorted(by_text.values(), key=lambda item: item[1][0].lower()):
        lines += [f"### {', '.join(names)}", "", "```text", text.replace("```", "'''"), "```", ""]
    if missing:
        lines += [
            "## Packages without a license file",
            "",
            "These packages declare the license above but ship no license file; the standard text of",
            "that license applies.",
            "",
        ]
        lines += [f"* {package.name} {package.version} ({package.ecosystem}): {package.license}" for package in missing]
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="fail if the file is out of date")
    args = parser.parse_args()

    content = render(rust_packages() + npm_packages())
    if args.check:
        current = OUTPUT.read_text(encoding="utf-8") if OUTPUT.exists() else ""
        if current != content:
            print(f"{OUTPUT.name} is out of date; run make licenses", file=sys.stderr)
            return 1
        return 0
    OUTPUT.write_text(content, encoding="utf-8", newline="\n")
    print(f"wrote {OUTPUT.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
