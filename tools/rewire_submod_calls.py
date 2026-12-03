#!/usr/bin/env python3
"""Rewrite barrel re-export calls (`mod.sym` -> `mod.submod.sym`) and remove
redundant `pub const sym = submod.sym;` lines from barrel facades.

Usage:
  python3 tools/rewire_submod_calls.py --all --dry-run
  python3 tools/rewire_submod_calls.py --module unit --apply
  python3 tools/rewire_submod_calls.py --all --apply
"""

import argparse
import glob
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_MODS = ["battle", "ui", "map", "unit", "turn"]


def parse_barrel(mod_name: str):
    path = os.path.join(ROOT, "src", "game", f"{mod_name}.zig")
    with open(path) as f:
        lines = f.readlines()

    sym_to_sub = {}
    kept_lines = []
    for ln in lines:
        m = re.match(r"^pub const ([A-Za-z0-9_]+)\s*=\s*([A-Za-z0-9_]+)\.\1;\s*$", ln)
        if m:
            sym, sub = m.group(1), m.group(2)
            sym_to_sub[sym] = sub
        else:
            kept_lines.append(ln)
    return path, sym_to_sub, "".join(kept_lines)


def rewrite_line_code(line: str, fn):
    """Apply `fn(code_segment)` outside string literals and `//` comments."""
    in_str = False
    cmt_idx = None
    k = 0
    while k < len(line):
        ch = line[k]
        if not in_str:
            if ch == '"':
                in_str = True
            elif ch == '/' and k + 1 < len(line) and line[k + 1] == '/':
                cmt_idx = k
                break
        else:
            if ch == '\\':
                k += 1
            elif ch == '"':
                in_str = False
        k += 1

    code = line[:cmt_idx] if cmt_idx is not None else line
    cmt = line[cmt_idx:] if cmt_idx is not None else ""

    out = []
    pos = 0
    for m in re.finditer(r'"(?:\\.|[^"\\])*"', code):
        out.append(fn(code[pos:m.start()]))
        out.append(m.group(0))
        pos = m.end()
    out.append(fn(code[pos:]))
    return "".join(out) + cmt


def process_module(mod_name: str, apply: bool):
    barrel_path, sym_to_sub, stripped_barrel = parse_barrel(mod_name)
    if not sym_to_sub:
        print(f"[{mod_name}] 0 pub re-exports found (already clean)")
        return

    sub_dir = os.path.normpath(os.path.join(ROOT, "src", "game", mod_name))
    ext_pat = re.compile(rf"\b{re.escape(mod_name)}\.([A-Za-z0-9_]+)\b")
    fac_pat = re.compile(r"\bfacade\.([A-Za-z0-9_]+)\b")

    files_changed = 0
    total_rewrites = 0

    for path in sorted(glob.glob(os.path.join(ROOT, "src", "**", "*.zig"), recursive=True)):
        norm = os.path.normpath(path)
        if norm == os.path.normpath(barrel_path):
            continue
        in_sub_dir = norm.startswith(sub_dir + os.sep)

        with open(norm) as f:
            orig = f.read()

        rewrites = 0

        def repl_ext(seg: str) -> str:
            nonlocal rewrites
            def _sub(m):
                nonlocal rewrites
                sym = m.group(1)
                sub = sym_to_sub.get(sym)
                if sub is None:
                    return m.group(0)
                rewrites += 1
                return f"{mod_name}.{sub}.{sym}"
            return ext_pat.sub(_sub, seg)

        def repl_fac(seg: str) -> str:
            nonlocal rewrites
            def _sub(m):
                nonlocal rewrites
                sym = m.group(1)
                sub = sym_to_sub.get(sym)
                if sub is None:
                    return m.group(0)
                rewrites += 1
                return f"facade.{sub}.{sym}"
            return fac_pat.sub(_sub, seg)

        fn = repl_fac if in_sub_dir else repl_ext
        new_lines = [rewrite_line_code(ln, fn) for ln in orig.splitlines(keepends=True)]
        new_txt = "".join(new_lines)

        if rewrites > 0:
            files_changed += 1
            total_rewrites += rewrites
            if apply:
                with open(norm, "w") as f:
                    f.write(new_txt)

    if apply:
        # Collapse extra blank lines left by stripping pub const lines
        cleaned = re.sub(r"\n{3,}", "\n\n", stripped_barrel)
        with open(barrel_path, "w") as f:
            f.write(cleaned)

    mode = "APPLIED" if apply else "DRY-RUN"
    print(f"[{mod_name}] {mode}: {total_rewrites} call sites across {files_changed} files; removed {len(sym_to_sub)} repub lines from {os.path.relpath(barrel_path, ROOT)}")


def main():
    ap = argparse.ArgumentParser(description="Rewrite barrel calls to explicit submodule paths and remove repub lines.")
    ap.add_argument("--module", action="append", help="Module name (battle, ui, map, unit, turn)")
    ap.add_argument("--all", action="store_true", help="Process all split domain modules")
    ap.add_argument("--apply", action="store_true", help="Write changes (default is --dry-run)")
    ap.add_argument("--dry-run", action="store_true", help="Preview changes without modifying files")
    args = ap.parse_args()

    mods = DEFAULT_MODS if args.all else (args.module or [])
    if not mods:
        ap.error("Specify --all or --module <name>")

    for m in mods:
        process_module(m, apply=args.apply and not args.dry_run)


if __name__ == "__main__":
    main()
