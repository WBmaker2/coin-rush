#!/usr/bin/env python3
"""Create a small Noto Sans KR subset containing only glyphs used by the game.

Requires fonttools: pip install fonttools
Run from the project root:
    python3 tools/subset_font.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

try:
    from fontTools import subset
except ImportError:
    print("fonttools is required: pip install fonttools", file=sys.stderr)
    raise SystemExit(1)

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "tools/font-source/NotoSansKR.ttf"
TARGET = ROOT / "fonts/NotoSansKR-subset.ttf"
EXTRA = "★☆▲▼◀▶×—·…→←↑↓"


def collect_text() -> str:
    chars: set[str] = set(chr(code) for code in range(0x20, 0x7F))
    chars.update(EXTRA)
    patterns = ("scripts/**/*.gd", "scenes/**/*.tscn", "objects/**/*.tscn", "project.godot")
    for pattern in patterns:
        for path in ROOT.glob(pattern):
            if path.is_file():
                chars.update(path.read_text(errors="ignore"))
    # Drop control characters; they do not need glyphs.
    return "".join(sorted(ch for ch in chars if ch.isprintable() or ch == "\t"))


def main() -> None:
    if not SOURCE.exists():
        print(f"missing source font: {SOURCE}", file=sys.stderr)
        raise SystemExit(1)
    text = collect_text()
    options = subset.Options()
    options.layout_features = ["kern"]
    options.name_IDs = ["*"]
    options.notdef_outline = True
    options.recommended_glyphs = True

    font = subset.load_font(str(SOURCE), options)
    subsetter = subset.Subsetter(options=options)
    subsetter.populate(text=text)
    subsetter.subset(font)
    subset.save_font(font, str(TARGET), options)

    print(f"glyph characters: {len(text)}")
    print(f"source: {SOURCE.stat().st_size / 1024 / 1024:.2f} MB")
    print(f"subset: {TARGET.stat().st_size / 1024:.1f} KB")


if __name__ == "__main__":
    main()
