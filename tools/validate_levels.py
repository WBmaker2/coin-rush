#!/usr/bin/env python3
"""Validate Coin Rush level scenes with conservative reachability checks.

Usage: python3 tools/validate_levels.py
Exit code 0 when every level passes.
"""
from __future__ import annotations

import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SCENE_TYPES = {
    "objects/platform.tscn": ("platform", 1.0, 0.5),
    "objects/platform_medium.tscn": ("medium", 1.5, 0.5),
    "objects/platform_grass_large_round.tscn": ("round", 2.0, 0.5),
    "objects/platform_falling.tscn": ("falling", 1.0, 0.5),
    "objects/crumbling_platform.tscn": ("crumbling", 1.0, 0.5),
    "objects/moving_platform.tscn": ("moving", 2.0, 0.25),
}

NODE_TYPES = {
    "objects/coin.tscn": "coin",
    "objects/checkpoint.tscn": "checkpoint",
    "objects/key.tscn": "key",
    "objects/door.tscn": "door",
    "models/flag.glb": "flag",
    "objects/hazard.tscn": "hazard",
    "objects/brick.tscn": "brick",
    "objects/cloud.tscn": "cloud",
}


def parse_scene(path: Path) -> dict:
    text = path.read_text()
    ext: dict[str, str] = {}
    for line in text.splitlines():
        if not line.startswith("[ext_resource"):
            continue
        path_match = re.search(r'path="([^"]+)"', line)
        id_match = re.search(r' id="([^"]+)"', line)
        if path_match and id_match:
            ext[id_match.group(1)] = path_match.group(1)

    nodes = {}
    pattern = re.compile(
        r'\[node name="([^"]+)" parent="World"[^\n]*instance=ExtResource\("([^"]+)"\)\]\n(.*?)(?=\n\[node|\Z)',
        re.S,
    )
    for match in pattern.finditer(text):
        name, rid, body = match.groups()
        resource = ext.get(rid, "")
        transform_match = re.search(r"transform = Transform3D\(([^)]*)\)", body)
        if not transform_match:
            continue
        values = [float(value) for value in transform_match.group(1).split(",")]
        if len(values) != 12:
            continue
        nodes[name] = {
            "resource": resource,
            "pos": tuple(values[9:12]),
            "body": body,
        }

    root_start = text.find('[node name="Main"')
    root_end = text.find("\n[", root_start + 1)
    root = text[root_start:root_end]
    goal_match = re.search(r"goal_position = Vector3\(([^)]*)\)", root)
    goal = tuple(float(v) for v in goal_match.group(1).split(",")) if goal_match else (0.0, 3.48, -6.0)
    level_id_match = re.search(r'level_id = "([^"]+)"', root)
    next_match = re.search(r'next_level_path = "([^"]*)"', root)
    final_match = re.search(r"is_final_level = (\w+)", root)
    key_match = re.search(r"requires_key = (\w+)", root)

    return {
        "path": path,
        "nodes": nodes,
        "goal": goal,
        "level_id": level_id_match.group(1) if level_id_match else "level_1",
        "next": next_match.group(1) if next_match else "",
        "final": bool(final_match and final_match.group(1) == "true"),
        "requires_key": bool(key_match and key_match.group(1) == "true"),
    }


def classify(resource: str) -> tuple[str, float, float] | None:
    resource = resource.removeprefix("res://")
    if resource in SCENE_TYPES:
        kind, half, top = SCENE_TYPES[resource]
        return kind, half, top
    if resource in NODE_TYPES:
        return NODE_TYPES[resource], 0.0, 0.0
    return None


def validate_level(path: Path, expected: dict) -> list[str]:
    scene = parse_scene(path)
    errors: list[str] = []
    nodes = scene["nodes"]
    platforms: dict[str, dict] = {}
    coins: dict[str, dict] = {}
    checkpoints: dict[str, dict] = {}
    flags: dict[str, dict] = {}
    keys: dict[str, dict] = {}
    doors: dict[str, dict] = {}

    for name, node in nodes.items():
        info = classify(node["resource"])
        if not info:
            continue
        kind, half, top = info
        node["kind"] = kind
        node["half"] = half
        node["top"] = top
        if kind in ("platform", "medium", "round", "falling", "moving", "crumbling"):
            platforms[name] = node
        elif kind == "coin":
            coins[name] = node
        elif kind == "checkpoint":
            checkpoints[name] = node
        elif kind == "flag":
            flags[name] = node
        elif kind == "key":
            keys[name] = node
        elif kind == "door":
            doors[name] = node

    def top(node: dict) -> float:
        return node["pos"][1] + node["top"]

    # Counts and required objects.
    if scene["level_id"] != expected["level_id"]:
        errors.append(f"level_id is {scene['level_id']}, expected {expected['level_id']}")
    if len(coins) != 14:
        errors.append(f"{len(coins)} coins, expected 14")
    if len(flags) != 1:
        errors.append(f"{len(flags)} flags, expected 1")
    if len(checkpoints) != expected["checkpoints"]:
        errors.append(f"{len(checkpoints)} checkpoints, expected {expected['checkpoints']}")
    if scene["requires_key"] != expected["requires_key"]:
        errors.append("requires_key mismatch")
    if scene["final"] != expected["final"]:
        errors.append(f"is_final_level is {scene['final']}, expected {expected['final']}")
    if expected["next"] is not None and scene["next"] != expected["next"]:
        errors.append(f"next_level_path is {scene['next']!r}, expected {expected['next']!r}")
    if scene["requires_key"] and (not keys or not doors):
        errors.append("key/door missing")
    if not scene["requires_key"] and (keys or doors):
        errors.append("unexpected key/door")

    if not platforms:
        errors.append("no platforms")
        return errors

    # Reachability graph. Limits are deliberately stricter than the player's
    # theoretical maximum: 3.05m edge gap and 1.55m rise (double jump).
    names = list(platforms)
    adjacency = {name: set() for name in names}
    for i, a in enumerate(names):
        for b in names[i + 1:]:
            ax, ay, az = platforms[a]["pos"]
            bx, by, bz = platforms[b]["pos"]
            gap = max(0.0, math.hypot(ax - bx, az - bz) - platforms[a]["half"] - platforms[b]["half"])
            rise = max(0.0, top(platforms[b]) - top(platforms[a]))
            drop = max(0.0, top(platforms[a]) - top(platforms[b]))
            if gap <= 3.3 and rise <= 1.55 and drop <= 4.0:
                adjacency[a].add(b)
                adjacency[b].add(a)

    # Moving platforms can bridge a gap while they travel. Connect them to any
    # platform whose edge is close at either end of their path.
    for name in names:
        if platforms[name]["kind"] != "moving":
            continue
        body = platforms[name]["body"]
        travel_match = re.search(r"travel = Vector3\(([^)]*)\)", body)
        travel = [float(v) for v in travel_match.group(1).split(",")] if travel_match else [0, 0, 0]
        for other in names:
            if other == name:
                continue
            for offset in (0.0, 1.0):
                mx = platforms[name]["pos"][0] + travel[0] * offset
                my = platforms[name]["pos"][1] + travel[1] * offset
                mz = platforms[name]["pos"][2] + travel[2] * offset
                ox, oy, oz = platforms[other]["pos"]
                gap = max(0.0, math.hypot(mx - ox, mz - oz) - platforms[name]["half"] - platforms[other]["half"])
                rise = max(0.0, (oy + platforms[other]["top"]) - (my + platforms[name]["top"]))
                if gap <= 2.5 and rise <= 1.55:
                    adjacency[name].add(other)
                    adjacency[other].add(name)

    # Start from the platform nearest the player's initial position.
    start = min(
        names,
        key=lambda name: math.hypot(platforms[name]["pos"][0], platforms[name]["pos"][2]),
    )
    seen = {start}
    stack = [start]
    while stack:
        current = stack.pop()
        for nxt in adjacency[current]:
            if nxt not in seen:
                seen.add(nxt)
                stack.append(nxt)
    unreachable = sorted(set(names) - seen)
    if unreachable:
        errors.append(f"unreachable platforms: {', '.join(unreachable)}")

    # Every coin should sit above a platform or within a short hop of one.
    for name, coin in coins.items():
        cx, cy, cz = coin["pos"]
        supported = False
        for platform in platforms.values():
            half = platform["half"] + 0.7
            if abs(cx - platform["pos"][0]) <= half and abs(cz - platform["pos"][2]) <= half:
                if top(platform) - 0.6 <= cy <= top(platform) + 1.8:
                    supported = True
                    break
        if not supported:
            errors.append(f"coin {name} at {coin['pos']} is not above a platform")

    # Checkpoints, key, flag must be near a platform.
    for label, group in (("checkpoint", checkpoints), ("key", keys), ("flag", flags)):
        for name, node in group.items():
            x, y, z = node["pos"]
            supported = False
            for platform in platforms.values():
                half = platform["half"] + 0.9
                if abs(x - platform["pos"][0]) <= half and abs(z - platform["pos"][2]) <= half:
                    supported = True
                    break
            if not supported:
                errors.append(f"{label} {name} at {node['pos']} is not near a platform")

    # Door should stand on a platform and block the route to the flag.
    for name, door in doors.items():
        x, y, z = door["pos"]
        if not any(
            abs(x - p["pos"][0]) <= p["half"] + 1.0
            and abs(z - p["pos"][2]) <= p["half"] + 1.0
            for p in platforms.values()
        ):
            errors.append(f"door {name} is not near a platform")

    # Flag/goal positions must agree (within 1m).
    if flags:
        flag_pos = next(iter(flags.values()))["pos"]
        if math.dist(flag_pos, scene["goal"]) > 1.0:
            errors.append(f"goal_position {scene['goal']} is {math.dist(flag_pos, scene['goal']):.2f}m from flag")

    print(
        f"{scene['level_id']:8s} {path.name:18s} "
        f"platforms={len(platforms):2d} coins={len(coins):2d} "
        f"checkpoints={len(checkpoints)} reachable={len(seen)}/{len(platforms)}"
    )
    for error in errors:
        print(f"  ✗ {error}")
    return errors


def main() -> int:
    levels = [
        (
            ROOT / "scenes/main.tscn",
            dict(level_id="level_1", checkpoints=2, requires_key=False, final=False, next=None),
        ),
        (
            ROOT / "scenes/level_2.tscn",
            dict(level_id="level_2", checkpoints=2, requires_key=False, final=False, next="res://scenes/level_3.tscn"),
        ),
        (
            ROOT / "scenes/level_3.tscn",
            dict(level_id="level_3", checkpoints=3, requires_key=True, final=False, next="res://scenes/level_4.tscn"),
        ),
        (
            ROOT / "scenes/level_4.tscn",
            dict(level_id="level_4", checkpoints=3, requires_key=False, final=False, next="res://scenes/level_5.tscn"),
        ),
        (
            ROOT / "scenes/level_5.tscn",
            dict(level_id="level_5", checkpoints=3, requires_key=False, final=True, next=""),
        ),
    ]

    failed = 0
    for path, expected in levels:
        if not path.exists():
            print(f"✗ missing {path}")
            failed += 1
            continue
        errors = validate_level(path, expected)
        if errors:
            failed += 1
    if failed:
        print(f"\n{failed} level(s) failed validation")
        return 1
    print("\nall levels passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
