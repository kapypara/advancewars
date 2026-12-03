#!/usr/bin/env python3
"""Compare frame-by-frame GBA state hashes (EWRAM, VRAM, OAM, PAL) between
pure ROM interpreter mode (GBA_INTERP=1) and native static-recompiled awre.

Because native abi.fetches() and the interpreter have minor cycle-count
differences during decompression/loading screens, this aligns monotonically
with a bounded lookahead and fails if any consecutive non-transient frames
fail to match the interpreter bit-for-bit.
"""
import argparse
import os
import subprocess
import sys
import tempfile


def load_hashes(path):
    rows = []
    with open(path, "r") as f:
        for line in f:
            parts = line.split()
            if len(parts) >= 6:
                # (frame, ewram, vram, oam, pal)
                rows.append((int(parts[0]), (parts[1], parts[3], parts[4], parts[5])))
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--bin", default="./zig-out/bin/awre")
    ap.add_argument("--rom", default="game/aw.gba")
    ap.add_argument("--frames", type=int, default=1032)
    ap.add_argument("--replay", default=None)
    ap.add_argument("--lookahead", type=int, default=20)
    ap.add_argument("--max-unmatched-streak", type=int, default=4)
    args = ap.parse_args()

    with tempfile.TemporaryDirectory() as tmp:
        interp_hash = os.path.join(tmp, "interp.hash")
        native_hash = os.path.join(tmp, "native.hash")

        base_cmd = [args.bin, args.rom, "--headless", "--frames", str(args.frames), "--log-every", "0"]
        if args.replay:
            base_cmd += ["--replay", args.replay]

        env_i = os.environ.copy()
        env_i["GBA_INTERP"] = "1"
        env_i["GBA_STATE_HASH"] = interp_hash
        subprocess.run(base_cmd + ["--frames", str(args.frames + args.lookahead)], env=env_i, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        env_n = os.environ.copy()
        env_n.pop("GBA_INTERP", None)
        env_n["GBA_STATE_HASH"] = native_hash
        subprocess.run(base_cmd, env=env_n, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        interp = load_hashes(interp_hash)
        native = load_hashes(native_hash)

    j = 0
    matched = 0
    streak = 0
    max_streak = 0
    first_bad_streak = None

    for nf, nmem in native:
        found = None
        for k in range(j, min(len(interp), j + args.lookahead)):
            if interp[k][1] == nmem:
                found = k
                break
        if found is not None:
            matched += 1
            j = found + 1
            streak = 0
        else:
            streak += 1
            if streak > max_streak:
                max_streak = streak
            if streak > args.max_unmatched_streak and first_bad_streak is None:
                first_bad_streak = (nf, interp[j][0] if j < len(interp) else -1, nmem)

    print(f"state_hash_diff: matched {matched}/{len(native)} frames (max_unmatched_streak={max_streak})")
    if first_bad_streak is not None:
        nf, pf, nmem = first_bad_streak
        print(f"FAIL: sustained state divergence starting around native frame {nf} (near interp frame {pf}): {nmem}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
