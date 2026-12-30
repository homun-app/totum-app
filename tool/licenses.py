#!/usr/bin/env python3
"""Raccoglie in assets/licenses/ i testi che Flutter non trova da solo.

Flutter mette da sé le licenze dei pacchetti Dart e il file LICENSE di qui.
Mancano quelle del componente «Fuori casa», scritto in Rust, e delle librerie
di Android e iOS. Da rifare quando cambia una di quelle dipendenze.

  python3 tool/licenses.py <cartella di totum-daemon> <cartella Pods di iOS>
"""

import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
OUT = HERE / "assets" / "licenses"
TARGETS = ("aarch64-linux-android", "aarch64-apple-ios")
NAME = re.compile(r"^(licen[cs]e|copying|notice|unlicense|copyright)", re.I)


def texts(folder):
    return [
        file.read_text(errors="replace").strip()
        for file in sorted(folder.iterdir())
        if file.is_file() and NAME.match(file.name)
    ]


def rust(daemon):
    """Un blocco per testo, con i nomi di chi lo porta."""
    found = {}
    manifest = daemon / "crates" / "totum-tunnel" / "Cargo.toml"
    for target in TARGETS:
        said = subprocess.run(
            ["cargo", "metadata", "--format-version", "1", "--locked",
             "--filter-platform", target, "--manifest-path", str(manifest)],
            check=True, capture_output=True, text=True,
        ).stdout
        for each in json.loads(said)["packages"]:
            if each["source"] is not None:
                found[f"{each['name']} {each['version']}"] = each
    by_text, without = {}, []
    for name, each in sorted(found.items()):
        label = f"{name} — {each['license']}"
        own = [text for text in texts(Path(each["manifest_path"]).parent) if text]
        if not own:
            without.append(label)
        for text in own:
            by_text.setdefault(text, []).append(label)
    parts = ["\n".join(names) + "\n\n" + text for text, names in by_text.items()]
    if without:
        parts.append("\n".join(without) + "\n\nThese packages declare their licence without shipping its text.")
    return parts


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    daemon, pods = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
    line = "\n\n" + "-" * 72 + "\n\n"
    (OUT / "tunnel.txt").write_text(line.join(rust(daemon)) + "\n")
    parts = []
    for name in ("CwlCatchException", "CwlCatchExceptionSupport"):
        own = texts(pods / name)
        if not own:
            sys.exit(f"manca la licenza di {name} in {pods}")
        parts.append(name + "\n\n" + "\n\n".join(own))
    (OUT / "ios.txt").write_text(line.join(parts) + "\n")


if __name__ == "__main__":
    main()
