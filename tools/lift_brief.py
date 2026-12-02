#!/usr/bin/env python3
"""Compact de-noised lifting brief for GBA legacy `func_XXXXXXXX` functions."""
import glob
import os
import re
import struct
import sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROM_PATH = os.path.join(ROOT, "game", "aw.gba")
TYPES_PATH = os.path.join(ROOT, "src", "game", "types.zig")
LEGACY_GLOB = os.path.join(ROOT, "src", "game", "legacy", "*.zig")


def load_rom():
    with open(ROM_PATH, "rb") as f:
        return f.read()


def load_addr_names():
    names = {}
    in_addr = False
    with open(TYPES_PATH, "r") as f:
        for line in f:
            if "pub const addr = struct" in line:
                in_addr = True
                continue
            if in_addr:
                if line.startswith("};"):
                    break
                m = re.search(r"pub const (\w+):\s*u32\s*=\s*0x([0-9A-Fa-f_]+);", line)
                if m:
                    names[int(m.group(2).replace("_", ""), 16)] = f"addr.{m.group(1)}"
    return names


def build_ref_counts():
    counts = Counter()
    for p in glob.glob(os.path.join(ROOT, "src", "game", "**", "*.zig"), recursive=True):
        with open(p, "r") as f:
            txt = f.read()
        for m in re.finditer(r"\bfunc_([0-9A-F]{8})\b", txt):
            counts[int(m.group(1), 16)] += 1
    return counts


def find_functions(targets):
    want = set(targets)
    found = {}
    for p in sorted(glob.glob(LEGACY_GLOB)):
        with open(p, "r") as f:
            lines = f.readlines()
        i = 0
        while i < len(lines):
            m = re.match(r"^pub fn func_([0-9A-F]{8})\(", lines[i])
            if m:
                addr = int(m.group(1), 16)
                start = i
                depth = 0
                started = False
                while i < len(lines):
                    for ch in lines[i]:
                        if ch == "{":
                            depth += 1
                            started = True
                        elif ch == "}":
                            depth -= 1
                    i += 1
                    if started and depth == 0:
                        break
                if addr in want:
                    found[addr] = (os.path.relpath(p, ROOT), start + 1, lines[start:i])
            else:
                i += 1
    return found


def rom_read(rom, va, width):
    off = va - 0x08000000
    if off < 0 or off + width > len(rom):
        return None
    if width == 4:
        return struct.unpack_from("<I", rom, off)[0]
    if width == 2:
        return struct.unpack_from("<H", rom, off)[0]
    return rom[off]


def fmt_const(val, addr_names):
    if val in addr_names:
        return f"0x{val:08X} /* {addr_names[val]} */"
    if 0x02000000 <= val < 0x02040000 or 0x03000000 <= val < 0x03008000 or 0x08000000 <= val < 0x08200000:
        return f"0x{val:08X}"
    return f"0x{val:X}" if val > 9 else str(val)


def clean_body(lines, rom, addr_names):
    out = []
    callees = []
    seen_callees = set()
    skip_re = re.compile(
        r"^\s*(?:if\s*\(!abi\.enter\(|abi\.fetches\(|rt\.g_ret = 0;(?:\s*$|\s+)|"
        r"if\s*\(\(\(rt\.g_ret \^|if\s*\(!rt\.recompCalled\()"
    )
    # Optional: identify blocks ONLY reachable through `0x080643CF` (longjmp target) so we can summarize them in 1 line
    raw_txt = "".join(lines)
    blk_blocks = {}
    lj_entries = set()
    cur_blk = None
    for sline in lines:
        bm = re.match(r"^\s*(\d+)\s*=>\s*\{", sline)
        if bm:
            cur_blk = int(bm.group(1))
            blk_blocks[cur_blk] = []
        elif cur_blk is not None:
            blk_blocks[cur_blk].append(sline)
            for tm in re.finditer(r"continue :blk (\d+)[;,]", sline):
                tgt = int(tm.group(1))
                if "0x080643CF" in sline:
                    lj_entries.add(tgt)
    normal_reach = set()
    if 0 in blk_blocks:
        q = [0]
        normal_reach.add(0)
        while q:
            b = q.pop()
            for sline in blk_blocks.get(b, []):
                if "0x080643CF" in sline:
                    continue
                for tm in re.finditer(r"continue :blk (\d+)[;,]", sline):
                    t = int(tm.group(1))
                    if t not in normal_reach:
                        normal_reach.add(t)
                        q.append(t)
    lj_only = {b for b in blk_blocks if b not in normal_reach and b != 0}
    skip_lj_depth = 0
    in_lj_block = False

    i = 0
    while i < len(lines):
        bm = re.match(r"^(\s*)(\d+)\s*=>\s*\{", lines[i])
        if bm and lj_only and int(bm.group(2)) in lj_only:
            if not in_lj_block:
                out.append(f"{bm.group(1)}// [longjmp-only blocks {sorted(lj_only)} collapsed (0x080643CE)]")
                in_lj_block = True
            depth = 0
            started = False
            while i < len(lines):
                for ch in lines[i]:
                    if ch == "{":
                        depth += 1
                        started = True
                    elif ch == "}":
                        depth -= 1
                i += 1
                if started and depth == 0:
                    break
            continue

        s = lines[i].rstrip("\n")
        # Extract callees even if skipped wrapper surrounds call
        for cm in re.finditer(r"([a-zA-Z0-9_]+\.(?:func_[0-9A-F]{8}|[a-zA-Z0-9_]+)|func_[0-9A-F]{8})\(\)", s):
            c = cm.group(1)
            if c not in seen_callees and not c.startswith("abi.") and not c.startswith("rt."):
                seen_callees.add(c)
                callees.append(c)

        stripped = s.strip()
        if (
            stripped.startswith("if (!abi.enter(")
            or stripped.startswith("abi.fetches(")
            or stripped.startswith("if (((rt.g_ret ^")
            or stripped.startswith("if (!rt.recompCalled(")
        ):
            i += 1
            continue

        # Handle `rt.g_ret = 0; foo.bar();` -> `foo.bar();`
        s = re.sub(r"\brt\.g_ret = 0;\s*", "", s)

        # Resolve ROM reads: abi.read32(0x08xxxxxx)
        def repl_rom(m):
            w = {"8": 1, "16": 2, "32": 4}[m.group(1)]
            va = int(m.group(2), 16)
            val = rom_read(rom, va, w)
            if val is None:
                return m.group(0)
            return fmt_const(val, addr_names)

        s = re.sub(r"abi\.read(8|16|32)\(0x(08[0-9A-Fa-f]{6})\)", repl_rom, s)

        # Annotate abi.call(target, ret_lr)
        cm = re.search(r"abi\.call\(([^,]+),\s*0x[0-9A-Fa-f]+\)", s)
        if cm:
            c = cm.group(1).strip()
            if c not in seen_callees:
                seen_callees.add(c)
                callees.append(c)

        # Collapse `abi.setRegNz(&rt.r[X], expr);` noise into cleaner `rX = expr;`
        s = re.sub(r"abi\.setRegNz\(&rt\.r\[(\d+)\],\s*(.+)\);", r"r\1 = \2;", s)
        s = re.sub(r"\brt\.r\[(\d+)\]", r"r\1", s)
        s = re.sub(r"\babi\.(read\d+|write\d+)\(", r"\1(", s)
        s = re.sub(r"\brt\.(cpuSub|cpuAdd|asrConst|ror32|CPU_[NZCV])\b", r"\1", s)

        # Fold 2-line sign/zero extension idioms: rX = rY << 24; rX = rX >> 24;
        if out and i + 1 < len(lines):
            pass
        m2 = re.match(r"^(\s*)(r\d+)\s*=\s*(r\d+)\s*<<\s*(16|24);\s*$", s)
        if m2 and i + 1 < len(lines):
            nxt = lines[i + 1].strip()
            nxt = re.sub(r"abi\.setRegNz\(&rt\.r\[(\d+)\],\s*(.+)\);", r"r\1 = \2;", nxt)
            nxt = re.sub(r"\brt\.r\[(\d+)\]", r"r\1", nxt)
            nxt = re.sub(r"\brt\.asrConst\(", r"asrConst(", nxt)
            ind, r_dst, r_src, sh = m2.groups()
            if nxt == f"{r_dst} = {r_dst} >> {sh};":
                ty = "u8" if sh == "24" else "u16"
                out.append(f"{ind}{r_dst} = {ty}({r_src});")
                i += 2
                continue
            if nxt == f"{r_dst} = asrConst({r_dst}, {sh});":
                ty = "i8" if sh == "24" else "i16"
                out.append(f"{ind}{r_dst} = {ty}({r_src});")
                i += 2
                continue

        # Drop trivial self-assignment `rX = rX;`
        if re.match(r"^\s*(r\d+)\s*=\s*\1;\s*$", s):
            i += 1
            continue

        out.append(s)
        i += 1

    return out, callees


def main():
    if len(sys.argv) < 2:
        print("Usage: lift_brief.py 0x08065590 [0x0806447C ...]", file=sys.stderr)
        sys.exit(1)

    targets = [int(arg, 16) & ~1 for arg in sys.argv[1:]]
    rom = load_rom()
    addr_names = load_addr_names()
    refs = build_ref_counts()
    found = find_functions(targets)

    for addr in targets:
        if addr not in found:
            print(f"=== 0x{addr:08X}: NOT FOUND in src/game/legacy/ ===\n")
            continue
        rel, line_no, raw_lines = found[addr]
        cleaned, callees = clean_body(raw_lines, rom, addr_names)
        call_refs = max(0, refs[addr] - 2)
        print(
            f"=== func_{addr:08X} | {rel}:{line_no} | raw={len(raw_lines)}L -> brief={len(cleaned)}L | refs={call_refs} ==="
        )
        if callees:
            print(f"  callees: {', '.join(callees)}")
        for line in cleaned:
            print(line)
        print()


if __name__ == "__main__":
    main()
