#!/usr/bin/env python3
"""Validate every YAML file in the repository."""

from __future__ import annotations

import pathlib
import sys

try:
    import yaml
except ImportError:
    print("PyYAML is not installed; skipping YAML validation.")
    sys.exit(0)

root = pathlib.Path(__file__).resolve().parent.parent
files = sorted(
    path
    for path in root.rglob("*")
    if path.suffix in {".yml", ".yaml"}
    and ".git" not in path.parts
    and "node_modules" not in path.parts
)

for path in files:
    with path.open(encoding="utf-8") as handle:
        yaml.safe_load(handle)
    print(f"OK {path.relative_to(root)}")

print(f"YAML OK ({len(files)} files)")
