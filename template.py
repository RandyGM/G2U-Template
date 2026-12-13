#!/usr/bin/env python3
"""Creates and checks template.json, which tells G2U what each release contains.

template.py create <folder> <version> <commit> <Godot's version.py>
template.py check <folder>
"""

import hashlib
import json
import re
import runpy
import sys
from pathlib import Path

RPX = "godot.wiiu.template_debug.ppc32.rpx"
RPL = "cafeglsl.rpl"
MIN_SIZE = {RPX: 10_000_000, RPL: 1_000_000}  # anything much smaller is a broken build


def describe(path: Path) -> dict:
    data = path.read_bytes()
    # .rpx and .rpl files are PowerPC ELFs with the Wii U's own type (0xFE01).
    if data[:4] != b"\x7fELF" or data[16:18] != b"\xfe\x01":
        sys.exit(f"{path.name} is not a Wii U binary")
    if len(data) < MIN_SIZE[path.name]:
        sys.exit(f"{path.name} is too small: {len(data)} bytes")
    return {"file": path.name, "size": len(data), "sha256": hashlib.sha256(data).hexdigest()}


def create(folder: Path, version: str, commit: str, version_py: str) -> None:
    if not re.fullmatch(r"\d{4}\.\d{2}\.\d{2}(\.\d+)?", version):
        sys.exit(f"Invalid version: {version}")
    godot = runpy.run_path(version_py)
    numbers = [godot["major"], godot["minor"]] + ([godot["patch"]] if godot["patch"] else [])
    info = {"version": version, "godot": ".".join(map(str, numbers)), "commit": commit, **describe(folder / RPX), "shaders": describe(folder / RPL)}
    (folder / "template.json").write_text(json.dumps(info, indent=2) + "\n", encoding="utf-8")


def check(folder: Path) -> None:
    info = json.loads((folder / "template.json").read_text(encoding="utf-8"))
    if any(info[key] != value for key, value in describe(folder / RPX).items()) or info["shaders"] != describe(folder / RPL):
        sys.exit("template.json doesn't match the files")
    if not (folder / "LICENSES.txt").stat().st_size:
        sys.exit("LICENSES.txt is empty")
    print(json.dumps(info, indent=2))


if __name__ == "__main__":
    command, folder, *rest = sys.argv[1:]
    {"create": create, "check": check}[command](Path(folder), *rest)
