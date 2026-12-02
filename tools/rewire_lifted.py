#!/usr/bin/env python3
"""Rewire lifted functions across src/game/ (dispatch, legacy, modules) and delete old bodies."""
import argparse
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DISPATCH_PATH = os.path.join(ROOT, "src", "game", "dispatch.zig")
LEGACY_DIR = os.path.join(ROOT, "src", "game", "legacy")


def parse_mappings(items):
    mapping = {}
    for item in items:
        if ":" not in item:
            raise ValueError(f"Expected ADDR:zigFnName, got {item!r}")
        addr_s, fn_name = item.split(":", 1)
        addr = int(addr_s, 16) & ~1
        mapping[addr] = fn_name.strip()
    return mapping


def ensure_import(txt, filepath, mod):
    rel_dir = os.path.relpath(os.path.dirname(filepath), os.path.join(ROOT, "src", "game"))
    imp_path = f"../{mod}.zig" if rel_dir == "legacy" else f"{mod}.zig"
    if f'const {mod} = @import("{imp_path}");' in txt:
        return txt
    # Avoid self-import
    if os.path.abspath(filepath) == os.path.join(ROOT, "src", "game", f"{mod}.zig"):
        return txt
    # Insert right after `const abi = @import(...)` or `const rt = @import(...)`
    lines = txt.splitlines(keepends=True)
    ins_line = f'const {mod} = @import("{imp_path}");\n'
    for idx, line in enumerate(lines):
        if line.startswith("const abi = @import") or line.startswith("const rt = @import"):
            lines.insert(idx + 1, ins_line)
            return "".join(lines)
    # Fallback after `const std = ...`
    for idx, line in enumerate(lines):
        if line.startswith("const std = @import"):
            lines.insert(idx + 1, ins_line)
            return "".join(lines)
    return ins_line + txt


def remove_legacy_fn(txt, hex_addr):
    pattern = re.compile(rf"^pub fn func_{hex_addr}\(", re.M)
    m = pattern.search(txt)
    if not m:
        return txt, 0
    start = m.start()
    pos = start
    depth = 0
    started = False
    n = len(txt)
    while pos < n:
        ch = txt[pos]
        if ch == "{":
            depth += 1
            started = True
        elif ch == "}":
            depth -= 1
            if started and depth == 0:
                pos += 1
                break
        pos += 1
    while pos < n and txt[pos] in "\r\n":
        pos += 1
    removed_lines = txt[start:pos].count("\n")
    return txt[:start] + txt[pos:], removed_lines


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--module", required=True, help="Target Zig module name under src/game/ (e.g. ai_actions)")
    ap.add_argument("--map", nargs="+", required=True, help="ADDR:zigFnName entries")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    mod = args.module
    mapping = parse_mappings(args.map)
    hex_map = {f"{addr:08X}": fn for addr, fn in mapping.items()}

    # First map each func_<HEX> to its legacy module stem so we know where bare calls live
    fn_owner = {}
    for p in sorted(glob.glob(os.path.join(LEGACY_DIR, "*.zig"))):
        stem = os.path.basename(p)[:-4]
        with open(p, "r") as f:
            txt = f.read()
        for h in hex_map:
            if re.search(rf"^pub fn func_{h}\(", txt, re.M):
                fn_owner[h] = p

    missing = [h for h in hex_map if h not in fn_owner]
    if missing:
        print(f"WARNING: func def not found in legacy/: {missing}")

    # Replace in dispatch.zig
    with open(DISPATCH_PATH, "r") as f:
        disp_txt = f.read()
    disp_orig = disp_txt
    disp_hits = 0
    for h, fn in hex_map.items():
        pat = re.compile(rf"\bcore\.(?:low_peel_\d+|tail_low|clusters_low(?:_2)?)\.func_{h}\b")
        disp_txt, n = pat.subn(f"core.{mod}.{fn}", disp_txt)
        disp_hits += n
    if disp_txt != disp_orig and not args.dry_run:
        with open(DISPATCH_PATH, "w") as f:
            f.write(disp_txt)

    # Process all src/game/**/*.zig (excluding dispatch.zig and target module itself)
    all_files = sorted(glob.glob(os.path.join(ROOT, "src", "game", "**", "*.zig"), recursive=True))
    changed_files = []
    if disp_txt != disp_orig:
        changed_files.append(("src/game/dispatch.zig", disp_hits, 0))

    target_file = os.path.join(ROOT, "src", "game", f"{mod}.zig")
    for p in all_files:
        if os.path.abspath(p) in (os.path.abspath(DISPATCH_PATH), os.path.abspath(target_file)):
            continue
        with open(p, "r") as f:
            txt = f.read()
        orig = txt
        is_legacy = os.path.commonpath([os.path.abspath(p), LEGACY_DIR]) == LEGACY_DIR
        deleted_lines = 0

        # Delete owned definitions first so bare-call pass won't touch definitions
        for h in hex_map:
            txt, rem = remove_legacy_fn(txt, h)
            deleted_lines += rem

        call_hits = 0
        # Replace module-qualified calls everywhere
        for h, fn in hex_map.items():
            pat = re.compile(rf"\b(?:low_peel_\d+|tail_low|clusters_low(?:_2)?)\.func_{h}\b")
            txt, n = pat.subn(f"{mod}.{fn}", txt)
            call_hits += n

        # In legacy files, replace remaining bare `func_<HEX>` calls (including `abi.call(func_..., ...)`)
        if is_legacy:
            for h, fn in hex_map.items():
                pat = re.compile(rf"\bfunc_{h}\b")
                txt, n = pat.subn(f"{mod}.{fn}", txt)
                call_hits += n

        if call_hits > 0:
            txt = ensure_import(txt, p, mod)

        if txt != orig:
            if not args.dry_run:
                with open(p, "w") as f:
                    f.write(txt)
            changed_files.append((os.path.relpath(p, ROOT), call_hits, deleted_lines))

    # Check if any references remain anywhere in src/
    leftover = []
    if not args.dry_run:
        for p in sorted(glob.glob(os.path.join(ROOT, "src", "**", "*.zig"), recursive=True)):
            with open(p, "r") as f:
                txt = f.read()
            for h in hex_map:
                for m in re.finditer(rf"\bfunc_{h}\b", txt):
                    leftover.append((os.path.relpath(p, ROOT), h))

    print(f"Rewired {len(hex_map)} functions into {mod} across {len(changed_files)} files:")
    tot_del = sum(x[2] for x in changed_files)
    for rel, ch, dl in changed_files:
        print(f"  {rel}: calls_rewired={ch}, deleted_lines={dl}")
    print(f"Total legacy lines deleted: {tot_del}")
    if leftover:
        print(f"ERROR: Remaining references: {leftover[:20]}", file=sys.stderr)
        sys.exit(1)
    print("ZERO_REMAINING_REFS")


if __name__ == "__main__":
    main()
