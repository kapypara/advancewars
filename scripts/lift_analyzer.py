#!/usr/bin/env python3
"""Analyzer and batch-lifting helper for incremental Phase 8 de-recompilation.

Subcommands:
  scan [--range START-END] [--pool HEX] [--limit N]
      List legacy functions with decoded literal pools and direct callees.
  cluster <func_08XXXXXX> [--depth N]
      Walk callers/callees around a seed function and print leaf-first lifting order.
  inspect <func_08XXXXXX>
      Print location, decoded literal pools, callers, callees, and Zig body.
  apply-move <spec.json>
      Remove lifted functions from `src/game/legacy/*.zig`, rewrite all references
      across `src/game/`, add missing `@import(...)` declarations, and assert zero
      stale references remain in `src/`.
"""

from __future__ import annotations

import argparse
import collections
import json
import pathlib
import re
import struct
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
GAME_DIR = ROOT / "src" / "game"
LEGACY_DIR = GAME_DIR / "legacy"
ROM_PATH = ROOT / "game" / "aw.gba"

KNOWN_LABELS: dict[int, str] = {
    0x0828_2CB4: "camera_state_ptr",
    0x0828_2CB8: "unit_list_ptr",
    0x0828_2CBC: "entity_table_ptr",
    0x0828_3058: "unit_stats_table",
    0x0828_4A0C: "co_data_table",
    0x0828_5ABC: "pathfinder_state_ptr",
    0x0828_7478: "tile_info_table",
    0x0828_9E88: "unit_data_table_9e88",
    0x0828_BFFC: "turn_mode_ptr",
    0x0828_C05C: "map_overlay_ptr",
    0x0300_33AC: "unit_move_target",
    0x0300_357C: "turn_phase",
    0x0300_3600: "reachability_rows",
    0x0300_36A0: "cursor_x_px",
    0x0300_36A4: "cursor_tile_x",
    0x0300_36AC: "active_cursor_state",
    0x0300_41E8: "active_army_unit_base",
    0x0300_4464: "active_unit_ptr",
    0x0300_4480: "ai_army_team_snapshot",
    0x0300_48C8: "pending_turn_phase",
    0x0000_0012: "MapWorkspace.unit_layer_off",
    0x0000_0A22: "MapWorkspace.terrain_layer_off",
    0x0000_1432: "MapWorkspace.fog_overlay_layer_off",
    0x0000_417A: "MapWorkspace.path_scratch_layer_off",
    0x0000_4682: "MapWorkspace.row_table_off",
}

FN_START_RE = re.compile(r"^pub fn ((?:func_08[0-9A-Fa-f]{6})|[A-Za-z_][A-Za-z0-9_]*)\(")
POOL_RE = re.compile(r"abi\.read32\((0x08[0-9A-Fa-f]+)\)")
CALL_RE = re.compile(r"(?:abi\.call\(|recompReturn\(|function|bios\.\w+Call\(|hw\.\w+Call\(|map\.\w+Call\(|unit\.\w+Call\()([A-Za-z0-9_.]+)?")
ABI_CALL_RE = re.compile(r"abi\.call\(([A-Za-z0-9_.]+),")


def load_rom() -> bytes:
    if not ROM_PATH.exists():
        return b""
    return ROM_PATH.read_bytes()


def read_rom_u32(rom: bytes, addr: int) -> int | None:
    off = addr - 0x0800_0000
    if 0 <= off <= len(rom) - 4:
        return struct.unpack_from("<I", rom, off)[0]
    return None


def fmt_pool(val: int | None) -> str:
    if val is None:
        return "OOB"
    label = KNOWN_LABELS.get(val)
    return f"0x{val:08X}({label})" if label else f"0x{val:08X}"


def parse_functions(rom: bytes, include_domain: bool = False) -> dict[str, dict]:
    dirs = sorted(LEGACY_DIR.glob("*.zig"))
    if include_domain:
        dirs = sorted(GAME_DIR.glob("*.zig")) + dirs
    funcs: dict[str, dict] = {}
    for p in dirs:
        if p.name in ("root.zig", "core.zig", "dispatch.zig", "abi.zig", "hal.zig", "mem.zig", "types.zig"):
            continue
        lines = p.read_text().splitlines()
        i = 0
        while i < len(lines):
            m = FN_START_RE.match(lines[i])
            if m:
                sym = m.group(1)
                if "callconv(.c)" not in lines[i]:
                    i += 1
                    continue
                end = i + 1
                while end < len(lines) and lines[end] != "}":
                    end += 1
                body_lines = lines[i : end + 1]
                body = "\n".join(body_lines)
                enter_m = re.search(r"abi\.enter\((0x08[0-9A-Fa-f]+)\)", body)
                addr = int(enter_m.group(1), 16) if enter_m else None
                pools: list[tuple[int, int | None]] = []
                seen_p: set[int] = set()
                for pm in POOL_RE.findall(body):
                    pa = int(pm, 16)
                    if pa not in seen_p:
                        seen_p.add(pa)
                        pools.append((pa, read_rom_u32(rom, pa)))
                callees: list[str] = []
                for target in ABI_CALL_RE.findall(body):
                    callees.append(target.split(".")[-1])
                funcs[sym] = {
                    "sym": sym,
                    "addr": addr,
                    "path": p,
                    "rel": p.relative_to(ROOT).as_posix(),
                    "start": i + 1,
                    "end": end + 1,
                    "lines": end - i + 1,
                    "pools": pools,
                    "callees": sorted(set(callees)),
                    "body": body,
                    "is_legacy": p.parent == LEGACY_DIR,
                }
                i = end + 1
            else:
                i += 1
    return funcs


def cmd_scan(args: argparse.Namespace) -> None:
    rom = load_rom()
    funcs = parse_functions(rom, include_domain=False)
    range_lo, range_hi = 0, 0xFFFF_FFFF
    if args.range:
        parts = args.range.split("-")
        range_lo = int(parts[0], 16)
        range_hi = int(parts[1], 16)
    pool_filter = int(args.pool, 16) if args.pool else None

    rows = []
    for info in funcs.values():
        addr = info["addr"] or 0
        if not (range_lo <= addr <= range_hi):
            continue
        if pool_filter is not None and not any(v == pool_filter for _, v in info["pools"]):
            continue
        rows.append(info)
    rows.sort(key=lambda x: (x["addr"] or 0, x["sym"]))
    if args.limit > 0:
        rows = rows[: args.limit]
    print(f"Matched {len(rows)} legacy function(s):")
    for info in rows:
        addr_s = f"0x{info['addr']:08X}" if info["addr"] is not None else "??????????"
        pools_s = ", ".join(fmt_pool(v) for _, v in info["pools"][:5])
        calls_s = ", ".join(info["callees"][:5])
        print(f"  {addr_s} {info['sym']} ({info['rel']}:{info['start']}, {info['lines']}L) pools=[{pools_s}] calls=[{calls_s}]")


def cmd_cluster(args: argparse.Namespace) -> None:
    rom = load_rom()
    funcs = parse_functions(rom, include_domain=True)
    seed = args.seed
    if seed not in funcs:
        print(f"error: function {seed} not found", file=sys.stderr)
        sys.exit(1)

    callers: dict[str, set[str]] = collections.defaultdict(set)
    for sym, info in funcs.items():
        for c in info["callees"]:
            callers[c].add(sym)

    visited: set[str] = {seed}
    queue = collections.deque([(seed, 0)])
    while queue:
        cur, depth = queue.popleft()
        if depth >= args.depth:
            continue
        info = funcs.get(cur)
        if not info:
            continue
        for c in info["callees"]:
            if c not in visited and c in funcs and funcs[c]["is_legacy"]:
                visited.add(c)
                queue.append((c, depth + 1))

    # Post-order (leaf-first) topological print restricted to visited legacy nodes
    order: list[str] = []
    seen_topo: set[str] = set()

    def dfs(u: str) -> None:
        if u in seen_topo:
            return
        seen_topo.add(u)
        info = funcs.get(u)
        if info:
            for c in info["callees"]:
                if c in visited:
                    dfs(c)
        order.append(u)

    dfs(seed)
    print(f"Cluster around {seed} (depth={args.depth}, {len(order)} functions, leaf-first):")
    for sym in order:
        info = funcs[sym]
        addr_s = f"0x{info['addr']:08X}" if info["addr"] is not None else "??????????"
        ext_callers = len(callers.get(sym, set()))
        pools_s = ", ".join(fmt_pool(v) for _, v in info["pools"][:4])
        print(f"  {addr_s} {sym} ({info['rel']}:{info['start']}, {info['lines']}L, callers={ext_callers}) pools=[{pools_s}]")


def cmd_inspect(args: argparse.Namespace) -> None:
    rom = load_rom()
    funcs = parse_functions(rom, include_domain=True)
    info = funcs.get(args.fn)
    if not info:
        print(f"error: function {args.fn} not found", file=sys.stderr)
        sys.exit(1)

    caller_hits: list[str] = []
    pat = re.compile(rf"\b{re.escape(args.fn)}\b")
    for p in sorted(GAME_DIR.rglob("*.zig")):
        for idx, line in enumerate(p.read_text().splitlines(), 1):
            if pat.search(line) and not line.startswith(f"pub fn {args.fn}("):
                caller_hits.append(f"{p.relative_to(ROOT).as_posix()}:{idx}: {line.strip()}")

    print(f"=== {info['sym']} ({info['rel']}:{info['start']}-{info['end']}, {info['lines']}L) ===")
    print("Pools:")
    for pa, val in info["pools"]:
        print(f"  0x{pa:08X} -> {fmt_pool(val)}")
    print(f"Callees ({len(info['callees'])}): {info['callees']}")
    print(f"References across src/game/ ({len(caller_hits)}):")
    for hit in caller_hits[:25]:
        print(f"  {hit}")
    if len(caller_hits) > 25:
        print(f"  ... ({len(caller_hits) - 25} more)")
    print("--- Source ---")
    print(info["body"])


def ensure_imports(text: str, fpath: pathlib.Path, mods: set[str]) -> str:
    if not mods or fpath.name in ("dispatch.zig", "core.zig", "root.zig"):
        return text
    prefix = "../" if fpath.parent == LEGACY_DIR else ""
    lines = text.splitlines(keepends=True)
    missing = []
    for mod in sorted(mods):
        if not re.search(rf"^const {re.escape(mod)} = @import\(", text, re.M):
            missing.append(f'const {mod} = @import("{prefix}{mod}.zig");\n')
    if not missing:
        return text
    last_imp = 0
    for idx, line in enumerate(lines[:80]):
        if "@import(" in line:
            last_imp = idx + 1
    lines[last_imp:last_imp] = missing
    return "".join(lines)


def cmd_apply_move(args: argparse.Namespace) -> None:
    spec = json.loads(pathlib.Path(args.spec).read_text())
    moves: dict[str, tuple[str, str, str]] = {}
    for old_fn, entry in spec.items():
        moves[old_fn] = (entry["module"], entry["new_name"], entry["legacy_file"])

    by_legacy: dict[str, set[str]] = collections.defaultdict(set)
    for old_fn, (_, _, legacy_rel) in moves.items():
        by_legacy[legacy_rel].add(old_fn)

    # 1. Remove lifted function definitions from legacy files
    for legacy_rel, fn_set in sorted(by_legacy.items()):
        p = ROOT / legacy_rel
        lines = p.read_text().splitlines(keepends=True)
        out: list[str] = []
        i = 0
        removed: set[str] = set()
        while i < len(lines):
            m = re.match(r"^pub fn (func_08[0-9A-Fa-f]{6})\(", lines[i])
            if m and m.group(1) in fn_set:
                removed.add(m.group(1))
                end = i + 1
                while end < len(lines) and lines[end].rstrip("\r\n") != "}":
                    end += 1
                if end < len(lines):
                    end += 1
                while end < len(lines) and lines[end].strip() == "":
                    end += 1
                i = end
                continue
            out.append(lines[i])
            i += 1
        if removed != fn_set:
            missing = sorted(fn_set - removed)
            raise SystemExit(f"error: did not find {missing} in {legacy_rel}")
        p.write_text("".join(out))

    # 2. Rewrite all callers and dispatch.zig
    updated_files = 0
    for p in sorted(GAME_DIR.rglob("*.zig")):
        orig = p.read_text()
        text = orig
        needed_mods: set[str] = set()
        is_dispatch = (p.name == "dispatch.zig")
        self_mod = p.stem if p.parent == GAME_DIR else None

        for old_fn, (mod, new_name, _) in moves.items():
            if is_dispatch:
                text, c = re.subn(rf"\bcore\.[A-Za-z0-9_]+\.{old_fn}\b", f"core.{mod}.{new_name}", text)
                if c == 0:
                    text, _ = re.subn(rf"\b{old_fn}\b", f"core.{mod}.{new_name}", text)
            elif self_mod == mod:
                text, _ = re.subn(rf"\b(?:[A-Za-z0-9_]+\.)?{old_fn}\b", new_name, text)
            else:
                text, c1 = re.subn(rf"\b[A-Za-z0-9_]+\.{old_fn}\b", f"{mod}.{new_name}", text)
                text, c2 = re.subn(rf"\b{old_fn}\b", f"{mod}.{new_name}", text)
                if (c1 + c2) > 0:
                    needed_mods.add(mod)
        if text != orig:
            text = ensure_imports(text, p, needed_mods)
            p.write_text(text)
            updated_files += 1

    # 3. Verify zero stale references remain in src/
    stale_pat = re.compile(r"\b(" + "|".join(re.escape(k) for k in moves) + r")\b")
    for p in sorted((ROOT / "src").rglob("*.zig")):
        if m := stale_pat.search(p.read_text()):
            raise SystemExit(f"error: stale reference {m.group(1)} left in {p}")

    print(f"Moved {len(moves)} functions and rewired {updated_files} files cleanly.")


def main() -> None:
    parser = argparse.ArgumentParser(description="Advance Wars de-recompilation cluster analyzer")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_scan = sub.add_parser("scan", help="Scan legacy shards by ROM range or literal pool")
    p_scan.add_argument("--range", help="Inclusive hex ROM range START-END (e.g. 0801CE00-0801E000)")
    p_scan.add_argument("--pool", help="Filter functions referencing literal pool value HEX")
    p_scan.add_argument("--limit", type=int, default=40, help="Max results to print (0 = unlimited)")
    p_scan.set_defaults(func=cmd_scan)

    p_cl = sub.add_parser("cluster", help="Show leaf-first callee cluster from a seed function")
    p_cl.add_argument("seed", help="Seed function symbol (e.g. func_0801CD00)")
    p_cl.add_argument("--depth", type=int, default=2, help="Call graph traversal depth")
    p_cl.set_defaults(func=cmd_cluster)

    p_in = sub.add_parser("inspect", help="Inspect decoded pools, references, and Zig source")
    p_in.add_argument("fn", help="Function symbol (e.g. func_0801DBCC)")
    p_in.set_defaults(func=cmd_inspect)

    p_mv = sub.add_parser("apply-move", help="Remove lifted definitions from legacy and rewrite callers")
    p_mv.add_argument("spec", help="JSON mapping old_fn -> {module, new_name, legacy_file}")
    p_mv.set_defaults(func=cmd_apply_move)

    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
