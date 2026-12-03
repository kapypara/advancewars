//! Lifted core math, PRNG, and trig utility functions for Advance Wars.

const std = @import("std");
const state = @import("state.zig");
const rt = @import("runtime");

const proc = @import("proc.zig");
const legacy_clusters = @import("legacy_clusters.zig");
const abi = @import("abi.zig");
const dispatch = @import("dispatch.zig");






const bios = @import("bios.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const mem = @import("mem.zig");
const types = @import("types.zig");

/// Advance the Advance Wars 32-bit PRNG state: `((4*s + 2) * (4*s + 3)) >> 2`.
pub fn nextRngSeed(seed: u32) u32 {
    const scaled = seed << 2;
    return ((scaled +% 2) *% (scaled +% 3)) >> 2;
}

/// Advance the global PRNG seed at `addr.rng_seed` and return the new value natively.
pub fn nextRngNative() u32 {
    const seed = mem.readU32(types.addr.rng_seed);
    const scaled = seed << 2;
    const next = ((scaled +% 2) *% (scaled +% 3)) >> 2;
    mem.writeU32(types.addr.rng_seed, next);
    return next;
}

/// Typed cross-module bridge calling PRNG helper `func_08003918` with exact ABI state.
pub inline fn nextRngCall(comptime ret_addr: u32) bool {
    return abi.call(func_08003918, ret_addr);
}

/// Typed cross-module bridge calling Q12 sine helper `func_0807AED4` with exact ABI state.
pub inline fn sinDegCall(comptime ret_addr: u32) bool {
    return abi.call(func_0807AED4, ret_addr);
}

/// Typed cross-module bridge calling Q12 cosine helper `func_0807AF30` with exact ABI state.
pub inline fn cosDegCall(comptime ret_addr: u32) bool {
    return abi.call(func_0807AF30, ret_addr);
}

/// Typed cross-module bridge calling signed 32-bit division helper `func_0807B488` with exact ABI state.
pub inline fn divSigned32Call(comptime ret_addr: u32) bool {
    return abi.call(func_0807B488, ret_addr);
}

/// Typed cross-module bridge calling unsigned 32-bit modulo helper `func_0807B6AC` with exact ABI state.
pub inline fn modUnsigned32Call(comptime ret_addr: u32) bool {
    return abi.call(func_0807B6AC, ret_addr);
}

/// Typed cross-module bridge calling signed 32-bit modulo helper `func_0807B564` with exact ABI state.
pub inline fn modSigned32Call(comptime ret_addr: u32) bool {
    return abi.call(func_0807B564, ret_addr);
}

/// Typed cross-module bridge calling unsigned 32-bit division helper `func_0807B634` with exact ABI state.
pub inline fn divUnsigned32Call(comptime ret_addr: u32) bool {
    return abi.call(func_0807B634, ret_addr);
}

/// Advance global PRNG seed stored at `[0x08010A98]` and return new value (`0x08010A84`).
pub fn advanceRng() u32 {
    const seed_ptr = abi.read32(0x08010A98);
    const seed = abi.read32(seed_ptr);
    const next = nextRngSeed(seed);
    abi.write32(seed_ptr, next);
    return next;
}

pub fn func_08010A84() callconv(.c) void {
    if (!abi.enter(0x08010A84)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = nextRngNative();
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const seed_ptr = abi.read32(0x08010A98);
    const seed = abi.read32(seed_ptr);
    const scaled = seed << 2;
    const f0 = scaled +% 2;
    const f1 = scaled +% 3;
    const next = (f0 *% f1) >> 2;
    rt.r[1] = seed_ptr;
    rt.r[2] = f1;
    abi.setRegNz(&rt.r[0], next);
    abi.write32(seed_ptr, next);
    abi.retLr();
}

pub const SinIndex = struct {
    idx: u8,
    negate: bool,
};

/// Fold any signed integer degree angle into `[0, 359]`, then into `[0, 90]` + sign flag.
pub fn normalizeSinDeg(deg: i32) SinIndex {
    var d = deg;
    while (d < 0) d +%= 360;
    while (d > 359) d -%= 360;
    const negate = d > 179;
    var q = if (negate) d - 180 else d;
    if (q > 90) q = 180 - q;
    return .{ .idx = @intCast(q), .negate = negate };
}

/// Return signed Q12 sine for integer degrees `i32(r0)` (`0x0807AED4`).
pub fn func_0807AED4() callconv(.c) void {
    if (!abi.enter(0x0807AED4)) return;
    abi.fetches(6);
    const deg: i32 = @bitCast(rt.r[0]);
    var d: i32 = deg;
    rt.r[3] = types.addr.sin_table_q12;
    if (d < 0) {
        abi.fetches(4);
        while (d < 0) {
            abi.fetches(5);
            d +%= 360;
        }
    }
    abi.fetches(5);
    if (d > 359) {
        abi.fetches(3);
        while (d > 359) {
            abi.fetches(5);
            d -%= 360;
        }
    }

    const norm = normalizeSinDeg(deg);
    rt.r[2] = @bitCast(d);
    abi.fetches(5);
    if (norm.negate) abi.fetches(3);
    const half_deg = if (norm.negate) d - 180 else d;
    abi.fetches(4);
    if (half_deg > 90) abi.fetches(4);
    abi.fetches(4);

    const idx_u32: u32 = norm.idx;
    var entry_addr: u32 = undefined;
    rt.cpuAdd(&entry_addr, idx_u32 << 1, types.addr.sin_table_q12, true);
    const raw = abi.read16(entry_addr);
    if (norm.negate) {
        abi.fetches(8);
        var neg_u32: u32 = undefined;
        rt.cpuSub(&neg_u32, 0, raw, true);
        const neg_i16: i16 = @truncate(@as(i32, @bitCast(neg_u32)));
        rt.r[1] = idx_u32;
        abi.setRegNz(&rt.r[0], @bitCast(@as(i32, neg_i16)));
    } else {
        abi.fetches(7);
        abi.setRegNz(&rt.r[1], 0);
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(raw))));
    }
    abi.fetches(3);
    abi.retLr();
}

/// Return signed cosine for integer degrees via `sin(deg + 90)` (`0x0807AF30`).
pub fn func_0807AF30() callconv(.c) void {
    if (!abi.enter(0x0807AF30)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
    if (!abi.call(func_0807AED4, 0x0807AF39)) return;
    abi.fetches(5);
    const signed_val: i32 = abi.signExtend16(@truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], @bitCast(signed_val));
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// [Reference/Test-only — native Zig callers use `@divTrunc` directly]
/// Signed 32-bit truncating division matching libgcc `__divsi3` (returns `0` on divide-by-zero
/// and wraps `minInt(i32) / -1` to `minInt(i32)`).
pub fn divSigned32(num: i32, den: i32) i32 {
    if (den == 0) return 0;
    const num_u: u32 = @bitCast(num);
    const den_u: u32 = @bitCast(den);
    const abs_num: u32 = if (num < 0) 0 -% num_u else num_u;
    const abs_den: u32 = if (den < 0) 0 -% den_u else den_u;
    const quot: u32 = abs_num / abs_den;
    return @bitCast(if ((num ^ den) < 0) 0 -% quot else quot);
}

/// Signed 32-bit division runtime helper (`__divsi3`, `0x0807B488`).
pub fn func_0807B488() callconv(.c) void {
    if (!abi.enter(0x0807B488)) return;
    if (rt.r[1] == 0) {
        abi.fetches(9);
        abi.pushLr();
        if (!abi.call(hw.func_0807B51C, 0x0807B517)) return;
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 0);
        rt.r[15] = abi.popReg();
        rt.recompReturn(rt.r[15]);
        return;
    }

    abi.fetches(14);
    abi.pushReg(4);
    const sign_xor = rt.r[0] ^ rt.r[1];
    rt.r[12] = sign_xor;

    var rem: u32 = if (@as(i32, @bitCast(rt.r[0])) < 0) 0 -% rt.r[0] else rt.r[0];
    var den: u32 = if (@as(i32, @bitCast(rt.r[1])) < 0) 0 -% rt.r[1] else rt.r[1];
    var quot: u32 = 0;
    var bit: u32 = 1;

    if (rem >= den) {
        while (den < 0x1000_0000 and den < rem) {
            abi.fetches(13);
            den <<= 4;
            bit <<= 4;
        }
        while (den < 0x8000_0000 and den < rem) {
            abi.fetches(13);
            den <<= 1;
            bit <<= 1;
        }
        while (true) {
            abi.fetches(24);
            if (rem >= den) {
                rem -%= den;
                quot |= bit;
            }
            if (rem >= (den >> 1)) {
                rem -%= (den >> 1);
                quot |= (bit >> 1);
            }
            if (rem >= (den >> 2)) {
                rem -%= (den >> 2);
                quot |= (bit >> 2);
            }
            if (rem >= (den >> 3)) {
                rem -%= (den >> 3);
                quot |= (bit >> 3);
            }
            if (rem == 0) break;
            bit >>= 4;
            if (bit == 0) break;
            den >>= 4;
        }
    }

    rt.r[1] = den;
    rt.r[2] = quot;
    rt.r[3] = bit;
    rt.r[0] = if (@as(i32, @bitCast(sign_xor)) < 0) 0 -% quot else quot;
    rt.r[4] = abi.popReg();
    abi.fetches(10);
    abi.retLr();
}

const Radix16ModResult = struct {
    rem: u32,
    den: u32,
    r2: u32,
    r3: u32,
    r12: u32,
};

/// [Reference/Test-only — native Zig callers use `%` directly]
/// Unsigned 32-bit modulo (`returns 0` on divide-by-zero).
pub fn modUnsigned32(num: u32, den: u32) u32 {
    if (den == 0) return 0;
    return num % den;
}

/// [Reference/Test-only — native Zig callers use `@rem` directly]
/// Signed 32-bit truncating modulo matching libgcc `__modsi3` (`returns 0` on divide-by-zero).
pub fn modSigned32(num: i32, den: i32) i32 {
    if (den == 0) return 0;
    const num_u: u32 = @bitCast(num);
    const den_u: u32 = @bitCast(den);
    const abs_num: u32 = if (num < 0) 0 -% num_u else num_u;
    const abs_den: u32 = if (den < 0) 0 -% den_u else den_u;
    const rem: u32 = abs_num % abs_den;
    return @bitCast(if (num < 0) 0 -% rem else rem);
}

fn modU32Radix16(num_in: u32, den_in: u32) Radix16ModResult {
    var rem = num_in;
    var den = den_in;
    var bit: u32 = 1;
    while (true) {
        abi.fetches(4);
        if (den >= 0x1000_0000) break;
        abi.fetches(4);
        if (den >= rem) break;
        abi.fetches(5);
        den <<= 4;
        bit <<= 4;
    }
    abi.fetches(3);
    while (true) {
        abi.fetches(4);
        if (den >= 0x8000_0000) break;
        abi.fetches(4);
        if (den >= rem) break;
        abi.fetches(5);
        den <<= 1;
        bit <<= 1;
    }

    var r2: u32 = 0;
    var r12: u32 = bit;
    while (true) {
        abi.fetches(5);
        r2 = 0;
        if (rem >= den) {
            abi.fetches(3);
            rem -%= den;
        }
        abi.fetches(5);
        if (rem >= (den >> 1)) {
            abi.fetches(8);
            rem -%= (den >> 1);
            r2 |= std.math.rotr(u32, bit, 1);
        }
        abi.fetches(5);
        if (rem >= (den >> 2)) {
            abi.fetches(8);
            rem -%= (den >> 2);
            r2 |= std.math.rotr(u32, bit, 2);
        }
        abi.fetches(5);
        if (rem >= (den >> 3)) {
            abi.fetches(8);
            rem -%= (den >> 3);
            r2 |= std.math.rotr(u32, bit, 3);
        }
        r12 = bit;
        abi.fetches(5);
        if (rem == 0) break;
        abi.fetches(4);
        bit >>= 4;
        if (bit == 0) break;
        abi.fetches(4);
        den >>= 4;
    }

    abi.fetches(6);
    r2 &= 0xE000_0000;
    var out_r3 = bit;
    if (r2 != 0) {
        abi.fetches(7);
        if ((r2 & std.math.rotr(u32, r12, 3)) != 0) {
            abi.fetches(4);
            rem +%= den >> 3;
        }
        abi.fetches(7);
        if ((r2 & std.math.rotr(u32, r12, 2)) != 0) {
            abi.fetches(4);
            rem +%= den >> 2;
        }
        abi.fetches(7);
        out_r3 = std.math.rotr(u32, r12, 1);
        if ((r2 & out_r3) != 0) {
            abi.fetches(4);
            rem +%= den >> 1;
        }
    }
    return .{ .rem = rem, .den = den, .r2 = r2, .r3 = out_r3, .r12 = r12 };
}

/// Unsigned 32-bit modulo runtime helper (`__umodsi3`, `0x0807B6AC`).
pub fn func_0807B6AC() callconv(.c) void {
    if (!abi.enter(0x0807B6AC)) return;
    abi.fetches(4);
    if (rt.r[1] == 0) {
        hw.func_0807B762();
        return;
    }
    abi.fetches(5);
    abi.setRegNz(&rt.r[3], 1);
    if (rt.r[0] < rt.r[1]) {
        abi.fetches(3);
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushReg(4);
    const res = modU32Radix16(rt.r[0], rt.r[1]);
    rt.r[0] = res.rem;
    rt.r[1] = res.den;
    rt.r[2] = res.r2;
    rt.r[3] = res.r3;
    rt.r[12] = res.r12;
    abi.fetches(4);
    rt.r[4] = abi.popReg();
    abi.retLr();
}

/// Signed 32-bit modulo runtime helper (`__modsi3`, `0x0807B564`).
pub fn func_0807B564() callconv(.c) void {
    if (!abi.enter(0x0807B564)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[3], 1);
    if (rt.r[1] == 0) {
        hw.func_0807B628();
        return;
    }
    abi.fetches(3);
    const orig_den: i32 = @bitCast(rt.r[1]);
    if (orig_den < 0) abi.fetches(3);
    const abs_den: u32 = if (orig_den < 0) 0 -% rt.r[1] else rt.r[1];

    abi.fetches(6);
    abi.pushReg(4);
    abi.pushReg(0);
    const orig_num: i32 = @bitCast(rt.r[0]);
    if (orig_num < 0) abi.fetches(3);
    const abs_num: u32 = if (orig_num < 0) 0 -% rt.r[0] else rt.r[0];

    abi.fetches(4);
    if (abs_num >= abs_den) {
        abi.fetches(4);
        const res = modU32Radix16(abs_num, abs_den);
        rt.r[0] = res.rem;
        rt.r[1] = res.den;
        rt.r[2] = res.r2;
        rt.r[3] = res.r3;
        rt.r[12] = res.r12;
    } else {
        rt.r[0] = abs_num;
        rt.r[1] = abs_den;
    }

    abi.fetches(5);
    const saved_num: i32 = @bitCast(abi.popReg());
    if (saved_num < 0) {
        abi.fetches(3);
        rt.r[0] = 0 -% rt.r[0];
    }
    abi.fetches(4);
    rt.r[4] = abi.popReg();
    abi.retLr();
}

/// Read signed 16-bit halfword from the global pointer at `0x0800FD0C` (`0x0800FCFA`).
pub fn readSignedGlobal16() i32 {
    const ptr = abi.read32(0x0800FD0C);
    return abi.signExtend16(abi.read16(ptr));
}

pub fn func_0800FCFA() callconv(.c) void {
    if (!abi.enter(0x0800FCFA)) return;
    abi.fetches(10);
    const signed_val = readSignedGlobal16();
    abi.setRegNz(&rt.r[0], @bitCast(signed_val));
    abi.retLr();
}

inline fn q12Mul(a: u32, b: u32) u32 {
    return a *% b;
}

inline fn q12Shift(val: u32) u32 {
    return @bitCast(@as(i32, @bitCast(val)) >> 12);
}

/// Multiply column-major 3x3 fixed-point Q12 matrix `m` by 3D vector `v` (`(M * v) >> 12`).
pub fn mulMat3Vec3Q12(v: [3]u32, m: [9]u32) [3]u32 {
    const x = q12Shift(q12Mul(m[0], v[0]) +% q12Mul(m[3], v[1]) +% q12Mul(m[6], v[2]));
    const y = q12Shift(q12Mul(m[1], v[0]) +% q12Mul(m[4], v[1]) +% q12Mul(m[7], v[2]));
    const z = q12Shift(q12Mul(m[2], v[0]) +% q12Mul(m[5], v[1]) +% q12Mul(m[8], v[2]));
    return .{ x, y, z };
}

/// 3x3 fixed-point Q12 matrix * 3D vector (`out = M * v >> 12`) (`0x0806CF50`).
pub fn func_0806CF50() callconv(.c) void {
    if (!abi.enter(0x0806CF50)) return;
    abi.fetches(39);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const v: [3]u32 = .{
        abi.read32(rt.r[0]),
        abi.read32(rt.r[0] +% 4),
        abi.read32(rt.r[0] +% 8),
    };
    const m_addr = rt.r[1];
    const m: [9]u32 = .{
        abi.read32(m_addr),
        abi.read32(m_addr +% 0x04),
        abi.read32(m_addr +% 0x08),
        abi.read32(m_addr +% 0x0C),
        abi.read32(m_addr +% 0x10),
        abi.read32(m_addr +% 0x14),
        abi.read32(m_addr +% 0x18),
        abi.read32(m_addr +% 0x1C),
        abi.read32(m_addr +% 0x20),
    };
    const out_addr = rt.r[2];

    const res = mulMat3Vec3Q12(v, m);
    abi.write32(out_addr, res[0]);
    abi.write32(out_addr +% 4, res[1]);
    abi.write32(out_addr +% 8, res[2]);

    const z1 = q12Mul(m[5], v[1]);
    const z2 = q12Mul(m[8], v[2]);
    rt.r[1] = z2;
    rt.r[2] = out_addr;
    rt.r[3] = z1;
    rt.updateNz(res[2]);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// 3D fixed-point Q12 vector dot product (`(a . b) >> 12`) (`0x0806D23C`).
pub fn func_0806D23C() callconv(.c) void {
    if (!abi.enter(0x0806D23C)) return;
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a = rt.r[0];
    const b = rt.r[1];
    const a0 = abi.read32(a);
    const a1 = abi.read32(a +% 4);
    const a2 = abi.read32(a +% 8);
    const p0 = q12Mul(abi.read32(b), a0);
    const p1 = q12Mul(abi.read32(b +% 4), a1);
    const p2 = q12Mul(abi.read32(b +% 8), a2);
    const res = q12Shift(p0 +% p1 +% p2);

    rt.r[2] = a2;
    rt.r[3] = a1;
    abi.setRegNz(&rt.r[0], res);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// 3D fixed-point Q12 vector cross product (`out = (a x b) >> 12`, note arg component order matches GBA disassembly) (`0x0806D260`).
pub fn func_0806D260() callconv(.c) void {
    if (!abi.enter(0x0806D260)) return;
    abi.fetches(30);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a = rt.r[0];
    const b = rt.r[1];
    const out = rt.r[2];
    const a0 = abi.read32(a);
    const a1 = abi.read32(a +% 4);
    const a2 = abi.read32(a +% 8);
    const b0 = abi.read32(b);
    const b1 = abi.read32(b +% 4);
    const b2 = abi.read32(b +% 8);

    const cx = q12Shift(q12Mul(b2, a1) -% q12Mul(b1, a2));
    abi.write32(out, cx);

    const cy = q12Shift(q12Mul(b0, a2) -% q12Mul(b2, a0));
    abi.write32(out +% 4, cy);

    const p_b1_a0 = q12Mul(b1, a0);
    const p_b0_a1 = q12Mul(b0, a1);
    const cz = q12Shift(p_b1_a0 -% p_b0_a1);
    abi.write32(out +% 8, cz);

    rt.r[1] = p_b0_a1;
    rt.r[2] = out;
    rt.r[3] = cy;
    rt.updateNz(cz);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Calls `func_08010A84` and returns `0` (`pop {r1}; bx r1`).
pub fn func_0803D4F0() callconv(.c) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_08010A84, 0x0803D4F7)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return uniform-like pseudo-random integer in `[r1, r0)` using `advanceRng` and BIOS `mod` (`0x08003918`).
pub fn func_08003918() callconv(.c) void {
    if (!abi.enter(0x08003918)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.cpuAdd(&rt.r[4], rt.r[0], 0, true);
    rt.cpuAdd(&rt.r[5], rt.r[1], 0, true);
    if (!abi.call(func_08010A84, 0x08003923)) return;

    abi.fetches(7);
    rt.cpuSub(&rt.r[4], rt.r[4], rt.r[5], true);
    rt.r[4] = rt.r[4] << 5;
    rt.updateNz(rt.r[4]);
    rt.cpuAdd(&rt.r[1], rt.r[4], 0, true);
    if (!abi.call(bios.func_080796CC, 0x0800392D)) return;

    abi.fetches(7);
    rt.r[0] = rt.asrConst(rt.r[0], 5);
    rt.updateNz(rt.r[0]);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn popReturnPcMath() void {
    const pc = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[15] = pc;
    rt.recompReturn(pc);
}

const RotAxis = enum { x, y, z };

fn writeRotationMatrix3x3(axis: RotAxis, cos_ret: u32, sin_ret: u32) void {
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[6] = rt.r[0];
    const angle: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    rt.r[5] = angle;
    rt.r[0] = angle;
    if (!abi.call(func_0807AF30, cos_ret)) return;

    abi.fetches(10);
    const cos_q12: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])) >> 2);
    rt.r[4] = cos_q12 & 0xFFFF;
    rt.r[0] = rt.r[5];
    if (!abi.call(func_0807AED4, sin_ret)) return;

    abi.fetches(22);
    const sin_q12: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])) >> 2);
    const neg_sin: u32 = 0 -% sin_q12;
    const one: u32 = 0x1000;
    const mat: [9]u32 = switch (axis) {
        .x => .{ one, 0, 0, 0, cos_q12, neg_sin, 0, sin_q12, cos_q12 },
        .y => .{ cos_q12, 0, neg_sin, 0, one, 0, sin_q12, 0, cos_q12 },
        .z => .{ cos_q12, neg_sin, 0, sin_q12, cos_q12, 0, 0, 0, one },
    };
    inline for (mat, 0..) |entry, idx| {
        abi.write32(rt.r[6] +% @as(u32, idx * 4), entry);
    }

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Build 3x3 fixed-point X-axis rotation matrix at `[r0]` for angle `i16(r1)` (`0x0806D160`).
pub fn func_0806D160() callconv(.c) void {
    if (!abi.enter(0x0806D160)) return;
    writeRotationMatrix3x3(.x, 0x0806D16F, 0x0806D17F);
}

/// Build 3x3 fixed-point Y-axis rotation matrix at `[r0]` for angle `i16(r1)` (`0x0806D1A8`).
pub fn func_0806D1A8() callconv(.c) void {
    if (!abi.enter(0x0806D1A8)) return;
    writeRotationMatrix3x3(.y, 0x0806D1B7, 0x0806D1C7);
}

/// Build 3x3 fixed-point Z-axis rotation matrix at `[r0]` for angle `i16(r1)` (`0x0806D1F0`).
pub fn func_0806D1F0() callconv(.c) void {
    if (!abi.enter(0x0806D1F0)) return;
    writeRotationMatrix3x3(.z, 0x0806D1FF, 0x0806D20F);
}

fn softfpDoubleAddSub(sub: bool, r1: u32, r2: u32, r3: u32, r4: u32) void {
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x4C;
    abi.write32(rt.r[13] +% 0x3C, rt.r[0]);
    abi.write32(rt.r[13] +% 0x40, rt.r[1]);
    abi.write32(rt.r[13] +% 0x44, rt.r[2]);
    abi.write32(rt.r[13] +% 0x48, rt.r[3]);
    rt.r[0] = rt.r[13] +% 0x3C;
    rt.r[1] = rt.r[13];
    if (!abi.call(func_0807B8B4, r1)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13] +% 0x44;
    rt.r[4] = rt.r[13] +% 0x14;
    rt.r[1] = rt.r[4];
    if (!abi.call(func_0807B8B4, r2)) return;

    abi.fetches(if (sub) 11 else 7);
    if (sub) {
        abi.write32(rt.r[4] +% 4, abi.read32(rt.r[4] +% 4) ^ 1);
    }
    rt.r[2] = rt.r[13] +% 0x28;
    rt.r[0] = rt.r[13];
    rt.r[1] = rt.r[4];
    if (!abi.call(func_0807B98C, r3)) return;

    abi.fetches(4);
    if (!abi.call(func_0807B76C, r4)) return;

    abi.fetches(4);
    rt.r[13] +%= 0x4C;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnPcMath();
}

/// Software IEEE-754 double-precision addition (`__adddf3`, `0x0807BBF8`).
pub fn func_0807BBF8() callconv(.c) void {
    if (!abi.enter(0x0807BBF8)) return;
    softfpDoubleAddSub(false, 0x0807BC0D, 0x0807BC17, 0x0807BC21, 0x0807BC25);
}

/// Software IEEE-754 double-precision subtraction (`__subdf3`, `0x0807BC28`).
pub fn func_0807BC28() callconv(.c) void {
    if (!abi.enter(0x0807BC28)) return;
    softfpDoubleAddSub(true, 0x0807BC3D, 0x0807BC47, 0x0807BC59, 0x0807BC5D);
}

/// Software IEEE-754 double-precision multiplication (`__muldf3`, `0x0807C190`).
pub fn func_0807C190() callconv(.c) void {
    if (!abi.enter(0x0807C190)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x38;
    abi.write32(rt.r[13] +% 0x28, rt.r[0]);
    abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
    abi.write32(rt.r[13] +% 0x30, rt.r[2]);
    abi.write32(rt.r[13] +% 0x34, rt.r[3]);
    rt.r[0] = rt.r[13] +% 0x28;
    rt.r[1] = rt.r[13];
    if (!abi.call(func_0807B8B4, 0x0807C1A5)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13] +% 0x30;
    rt.r[4] = rt.r[13] +% 0x14;
    rt.r[1] = rt.r[4];
    if (!abi.call(func_0807B8B4, 0x0807C1AF)) return;

    abi.fetches(6);
    rt.r[0] = rt.r[13];
    rt.r[1] = rt.r[4];
    if (!abi.call(func_0807C090, 0x0807C1B7)) return;

    abi.fetches(4);
    rt.r[13] +%= 0x38;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnPcMath();
}

fn softfpFloatAddSub(sub: bool, r1: u32, r2: u32, r3: u32, r4: u32) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x38;
    abi.write32(rt.r[13] +% 0x30, rt.r[0]);
    abi.write32(rt.r[13] +% 0x34, rt.r[1]);
    rt.r[0] = rt.r[13] +% 0x30;
    rt.r[1] = rt.r[13];
    if (!abi.call(func_0807C5C0, r1)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13] +% 0x34;
    rt.r[4] = rt.r[13] +% 0x10;
    rt.r[1] = rt.r[4];
    if (!abi.call(func_0807C5C0, r2)) return;

    abi.fetches(if (sub) 11 else 7);
    if (sub) {
        abi.write32(rt.r[4] +% 4, abi.read32(rt.r[4] +% 4) ^ 1);
    }
    rt.r[2] = rt.r[13] +% 0x20;
    rt.r[0] = rt.r[13];
    rt.r[1] = rt.r[4];
    if (!abi.call(func_0807C63C, r3)) return;

    abi.fetches(4);
    if (!abi.call(func_0807C508, r4)) return;

    abi.fetches(4);
    rt.r[13] +%= 0x38;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnPcMath();
}

/// Software IEEE-754 single-precision addition (`__addsf3`, `0x0807C7B8`).
pub fn func_0807C7B8() callconv(.c) void {
    if (!abi.enter(0x0807C7B8)) return;
    softfpFloatAddSub(false, 0x0807C7C9, 0x0807C7D3, 0x0807C7DD, 0x0807C7E1);
}

/// Software IEEE-754 single-precision subtraction (`__subsf3`, `0x0807C7E4`).
pub fn func_0807C7E4() callconv(.c) void {
    if (!abi.enter(0x0807C7E4)) return;
    softfpFloatAddSub(true, 0x0807C7F5, 0x0807C7FF, 0x0807C811, 0x0807C815);
}

/// Software IEEE-754 single-precision multiplication (`__mulsf3`, `0x0807CB4C`).
pub fn func_0807CB4C() callconv(.c) void {
    if (!abi.enter(0x0807CB4C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x28;
    abi.write32(rt.r[13] +% 0x20, rt.r[0]);
    abi.write32(rt.r[13] +% 0x24, rt.r[1]);
    rt.r[0] = rt.r[13] +% 0x20;
    rt.r[1] = rt.r[13];
    if (!abi.call(func_0807C5C0, 0x0807CB5D)) return;

    abi.fetches(7);
    rt.r[0] = rt.r[13] +% 0x24;
    rt.r[4] = rt.r[13] +% 0x10;
    rt.r[1] = rt.r[4];
    if (!abi.call(func_0807C5C0, 0x0807CB67)) return;

    abi.fetches(6);
    rt.r[0] = rt.r[13];
    rt.r[1] = rt.r[4];
    if (!abi.call(func_0807CA68, 0x0807CB6F)) return;

    abi.fetches(4);
    rt.r[13] +%= 0x28;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnPcMath();
}

/// Convert IEEE-754 single-precision float to signed 32-bit integer (`__fixsfsi`, `0x0807CE28`).
pub fn func_0807CE28() callconv(.c) void {
    if (!abi.enter(0x0807CE28)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x18;
    abi.write32(rt.r[13] +% 0x14, rt.r[0]);
    rt.r[0] = rt.r[13] +% 0x14;
    rt.r[1] = rt.r[13] +% 0x4;
    if (!abi.call(func_0807C5C0, 0x0807CE37)) return;

    abi.fetches(15);
    rt.r[0] = abi.read32(rt.r[13] +% 0x4);
    rt.r[1] = abi.read32(rt.r[13] +% 0x8);
    rt.r[2] = abi.read32(rt.r[13] +% 0xC);
    rt.r[3] = abi.read32(rt.r[13] +% 0x10);
    const shifted = rt.r[3] >> 2;
    abi.write32(rt.r[13] +% 0x0, shifted);
    rt.r[3] = rt.r[3] << 30;
    if (!abi.call(func_0807C49C, 0x0807CE51)) return;

    abi.fetches(4);
    rt.r[13] +%= 0x18;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnPcMath();
}

/// Unsigned 32x32->64 multiply returning high 32 bits (`0x080775A4`).
pub fn func_080775A4() callconv(.c) void {
    if (!abi.enter(0x080775A4)) return;
    abi.fetches(8);
    const prod: u64 = @as(u64, rt.r[0]) *% @as(u64, rt.r[1]);
    rt.r[2] = @truncate(prod);
    rt.r[3] = @truncate(prod >> 32);
    rt.r[0] = rt.r[3];
    abi.retLr();
}


test "Q12 arithmetic shift preserves signed fixed-point scaling" {
    try std.testing.expectEqual(@as(u32, 1), q12Shift(q12Mul(4096, 4096) >> 12));
    try std.testing.expectEqual(@as(u32, 4096), q12Shift(q12Mul(4096, 4096)));
    const neg: u32 = @bitCast(-@as(i32, 8192));
    try std.testing.expectEqual(@as(i32, -2), @as(i32, @bitCast(q12Shift(neg))));
}

/// Return `1` with probability `pct`% (`0..100`) by sampling `nextRngNative() % 10000 < pct * 100` (`0x08010A9C`).
pub fn rollPercentChanceNative(pct: u16) u8 {
    return if (modUnsigned32(nextRngNative(), 10_000) < @as(u32, pct) *% 100) 1 else 0;
}

/// Return `1` in `r0` with probability `u16(r0)`% (`0x08010A9C`).
pub fn rollPercentChance() callconv(.c) void {
    if (!abi.enter(0x08010A9C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = rollPercentChanceNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(4);
    const pct: u16 = @truncate(rt.r[0]);
    if (!abi.call(func_08010A84, 0x08010AA9)) return;
    abi.fetches(5);
    rt.r[1] = 10_000;
    if (!modUnsigned32Call(0x08010AAF)) return;
    abi.fetches(6);
    const threshold = 100 *% @as(u32, pct);
    rt.r[1] = threshold;
    rt.cpuSub(null, rt.r[0], threshold, true);
    const hit: u32 = if (!rt.CPU_C) 1 else 0;
    abi.fetches(if (hit == 1) @as(u32, 3) else 4);
    abi.setRegNz(&rt.r[0], hit);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

test "nextRngSeed matches Advance Wars (4*s+2)*(4*s+3)>>2 arithmetic across wraparound" {
    try std.testing.expectEqual(@as(u32, 1), nextRngSeed(0));
    try std.testing.expectEqual(@as(u32, 10), nextRngSeed(1));
    try std.testing.expectEqual(@as(u32, 27), nextRngSeed(2));
    // 0x4000_0000 << 2 == 0 -> ((2 * 3) >> 2) == 1
    try std.testing.expectEqual(@as(u32, 1), nextRngSeed(0x4000_0000));
    // 0xFFFF_FFFF << 2 == 0xFFFF_FFFC (-4 mod 2^32): (-2) * (-1) >> 2 == 0
    try std.testing.expectEqual(@as(u32, 0), nextRngSeed(0xFFFF_FFFF));
}

test "mulMat3Vec3Q12 handles identity and signed Q12 scaling" {
    const id_mat = [9]u32{
        4096, 0,    0,
        0,    4096, 0,
        0,    0,    4096,
    };
    const v = [3]u32{ 123, @bitCast(@as(i32, -456)), 789 };
    const id_res = mulMat3Vec3Q12(v, id_mat);
    try std.testing.expectEqualSlices(u32, &v, &id_res);

    const scale_mat = [9]u32{
        8192, 0,                             0,
        0,    @bitCast(@as(i32, -4096)),     0,
        0,    0,                             2048,
    };
    const res = mulMat3Vec3Q12(.{ 10, 20, @bitCast(@as(i32, -8)) }, scale_mat);
    try std.testing.expectEqual(@as(u32, 20), res[0]);
    try std.testing.expectEqual(@as(i32, -20), @as(i32, @bitCast(res[1])));
    try std.testing.expectEqual(@as(i32, -4), @as(i32, @bitCast(res[2])));
}

test "normalizeSinDeg folds all quadrants and wraparound degrees" {
    try std.testing.expectEqual(SinIndex{ .idx = 0, .negate = false }, normalizeSinDeg(0));
    try std.testing.expectEqual(SinIndex{ .idx = 45, .negate = false }, normalizeSinDeg(45));
    try std.testing.expectEqual(SinIndex{ .idx = 90, .negate = false }, normalizeSinDeg(90));
    try std.testing.expectEqual(SinIndex{ .idx = 45, .negate = false }, normalizeSinDeg(135));
    try std.testing.expectEqual(SinIndex{ .idx = 0, .negate = true }, normalizeSinDeg(180));
    try std.testing.expectEqual(SinIndex{ .idx = 45, .negate = true }, normalizeSinDeg(225));
    try std.testing.expectEqual(SinIndex{ .idx = 90, .negate = true }, normalizeSinDeg(270));
    try std.testing.expectEqual(SinIndex{ .idx = 1, .negate = true }, normalizeSinDeg(359));
    try std.testing.expectEqual(SinIndex{ .idx = 0, .negate = false }, normalizeSinDeg(-720));
    try std.testing.expectEqual(SinIndex{ .idx = 90, .negate = true }, normalizeSinDeg(-90));
    try std.testing.expectEqual(SinIndex{ .idx = 90, .negate = false }, normalizeSinDeg(450));
}

test "divSigned32 matches truncating signed division and edge cases" {
    try std.testing.expectEqual(@as(i32, 7), divSigned32(22, 3));
    try std.testing.expectEqual(@as(i32, -7), divSigned32(-22, 3));
    try std.testing.expectEqual(@as(i32, -7), divSigned32(22, -3));
    try std.testing.expectEqual(@as(i32, 7), divSigned32(-22, -3));
    try std.testing.expectEqual(@as(i32, 0), divSigned32(0, 5));
    try std.testing.expectEqual(@as(i32, 0), divSigned32(123, 0));
    try std.testing.expectEqual(std.math.minInt(i32), divSigned32(std.math.minInt(i32), -1));
    try std.testing.expectEqual(@as(i32, -1073741824), divSigned32(std.math.minInt(i32), 2));
    try std.testing.expectEqual(@as(i32, 715827882), divSigned32(std.math.maxInt(i32), 3));
}

test "modUnsigned32 and modSigned32 match libgcc modulo semantics" {
    try std.testing.expectEqual(@as(u32, 4), modUnsigned32(25, 7));
    try std.testing.expectEqual(@as(u32, 5), modUnsigned32(5, 9));
    try std.testing.expectEqual(@as(u32, 0), modUnsigned32(123, 0));
    try std.testing.expectEqual(@as(i32, 1), modSigned32(22, 3));
    try std.testing.expectEqual(@as(i32, -1), modSigned32(-22, 3));
    try std.testing.expectEqual(@as(i32, 1), modSigned32(22, -3));
    try std.testing.expectEqual(@as(i32, -1), modSigned32(-22, -3));
    try std.testing.expectEqual(@as(i32, 0), modSigned32(123, 0));
    try std.testing.expectEqual(@as(i32, 0), modSigned32(std.math.minInt(i32), -1));
}

test "math typed call bridges preserve fn pointers" {
    inline for (.{ nextRngCall, sinDegCall, cosDegCall, divSigned32Call, modUnsigned32Call, modSigned32Call, divUnsigned32Call }) |bridge| {
        const info = @typeInfo(@TypeOf(bridge)).@"fn";
        try std.testing.expectEqual(@as(usize, 1), info.param_types.len);
        try std.testing.expect(info.param_types[0].? == u32);
        try std.testing.expect(info.return_type.? == bool);
    }
    try std.testing.expect(@TypeOf(rollPercentChanceNative) == fn (u16) u8);
}

pub fn func_0807AF64() callconv(.c) void {
    if (!abi.enter(0x0807AF64)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[2];
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            rt.r[4] = abi.read32(rt.r[5] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[5] +% 0xC);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[3], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.write8(rt.r[1] +% 0x8, @truncate(rt.r[7]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x4, rt.r[1]);
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        6 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            continue :blk 5;
        },
        8 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[4] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.r[12] = rt.r[4];
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            continue :blk 6;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x4, rt.r[2]);
            abi.write32(rt.r[4] +% 0x4, rt.r[0]);
            continue :blk 7;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x4, rt.r[4]);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0807B090() callconv(.c) void {
    if (!abi.enter(0x0807B090)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[6] = abi.read32(rt.r[4] +% 0x4);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[9] = rt.r[7];
            rt.r[8] = rt.r[3];
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        12 => {
            abi.fetches(10);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x8, rt.r[7]);
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        16 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x4, rt.r[3]);
            continue :blk 17;
        },
        17 => {
            abi.fetches(10);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0807B634() callconv(.c) void {
    if (!abi.enter(0x0807B634)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                hw.func_0807B6A2(); return;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            legacy_clusters.pushRegs(&.{ 4 });
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] << 28);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4 });
            rt.recompReturn(rt.r[14]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            abi.setRegNz(&rt.r[3], rt.r[3] << 4);
            continue :blk 4;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 8;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 1);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 1);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 2);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 3);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 3);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 4);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 4);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_0807B76C() callconv(.c) void {
    if (!abi.enter(0x0807B76C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(rt.r[1] +% 0xC);
            rt.r[5] = abi.read32(rt.r[1] +% 0x10);
            rt.r[7] = abi.read32(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0807B798);
            rt.r[2] = abi.read32(0x0807B79C);
            rt.r[3] = abi.read32(0x0807B7A0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(34);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[2] = abi.read32(0x0807B8A4);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[5]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(0x0807B8A8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[2] = rt.r[13];
            rt.r[1] = abi.read32(0x0807B8AC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            rt.r[0] = abi.read32(0x0807B8B0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[7] << 7);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x7, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(0x0807B804);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 8;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 8;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[1] +% 0x8);
            rt.r[0] = abi.read32(0x0807B7E0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.cpuSub(null, rt.r[2], 0x38, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807B800);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 10;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 21;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE54, 0x0807B7ED)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0807B830);
            rt.cpuAdd(&rt.r[6], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], rt.r[5] << 24);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[5] >> 8);
            continue :blk 5;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 21;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 26;
        },
        25 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[1], true);
            continue :blk 28;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 26;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807B8A0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], rt.r[5] << 31);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[5] >> 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn func_0807B8B4() callconv(.c) void {
    if (!abi.enter(0x0807B8B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 12);
            rt.r[3] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 17);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 21);
            rt.r[2] = abi.read8(rt.r[2] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 7);
            abi.write32(rt.r[6] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807B93C);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(0x0807B980);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[5] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.r[2] = abi.read32(0x0807B984);
            rt.r[3] = abi.read32(0x0807B988);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write32(rt.r[6] +% 0xC, rt.r[0]);
            abi.write32(rt.r[6] +% 0x10, rt.r[1]);
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0807B920);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[5] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0807B924);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(5);
            abi.write32(rt.r[6] +% 0xC, rt.r[4]);
            abi.write32(rt.r[6] +% 0x10, rt.r[5]);
            continue :blk 9;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 11;
        },
        13 => {
            abi.fetches(3);
            abi.write32(rt.r[6] +% 0x0, rt.r[1]);
            continue :blk 11;
        },
        14 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0807C400() callconv(.c) void {
    if (!abi.enter(0x0807C400)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[13] -%= 0x1C;
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x14;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C411)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[13] +%= 0x1C;
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(0x0807C444);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 5;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 8;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            if (!abi.call(func_0807CE54, 0x0807C463)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0807C508() callconv(.c) void {
    if (!abi.enter(0x0807C508)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = abi.read32(rt.r[0] +% 0xC);
            rt.r[6] = abi.read32(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0xFF);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 13);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0807C5B0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[0] = abi.read32(0x0807C5B4);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[2]);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[5] << 23);
            rt.r[0] = abi.read32(0x0807C5B8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[6] << 31);
            rt.r[0] = abi.read32(0x0807C5BC);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0xFF);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 5;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 5;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[3], 0x7E);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 9;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], rt.armLsr(rt.r[2], rt.r[0] & 0xFF));
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x7F, true);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 7);
            continue :blk 5;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3F, true);
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn func_0807C5C0() callconv(.c) void {
    if (!abi.enter(0x0807C5C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 9);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 9);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x7F, true);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 23);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[3] +% 0xC, rt.r[0]);
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x7E, true);
            abi.write32(rt.r[3] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x0807C600);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 13);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            abi.write32(rt.r[3] +% 0xC, rt.r[2]);
            continue :blk 9;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 11;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0807CD84() callconv(.c) void {
    if (!abi.enter(0x0807CD84)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[13] -%= 0x14;
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x10;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CD93)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(0x0807CDC4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 5;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 8;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.armLsr(rt.r[1], rt.r[0] & 0xFF));
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0807FFFA() callconv(.c) void {
    if (!abi.enter(0x0807FFFA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(66);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.write8(rt.r[1] +% rt.r[2], @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 21);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[3] = abi.read32(0x080802E8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 21);
            abi.setRegNz(&rt.r[1], rt.r[2] << 21);
            abi.setRegNz(&rt.r[2], rt.r[0] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
        },
        else => unreachable,
    }
}

pub fn func_0807FFFC() callconv(.c) void {
    if (!abi.enter(0x0807FFFC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(66);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.write8(rt.r[1] +% rt.r[2], @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 21);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[3] = abi.read32(0x080802E8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 21);
            abi.setRegNz(&rt.r[1], rt.r[2] << 21);
            abi.setRegNz(&rt.r[2], rt.r[0] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
        },
        else => unreachable,
    }
}

pub fn func_0807A8C8() callconv(.c) void {
    if (!abi.enter(0x0807A8C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x30;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A8D7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0807A8F8);
            rt.r[2] = abi.read32(0x0807A8F4);
            if (!abi.call(func_0807BF08, 0x0807A8DF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807A8FC);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(func_0807CC4C, 0x0807A8EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0807AA6C);
            rt.r[2] = abi.read32(0x0807AA68);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807A900);
            rt.r[3] = abi.read32(0x0807A904);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807BBF8, 0x0807A915)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(func_0807C400, 0x0807A919)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A921)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = rt.r[8];
            if (!abi.call(func_0807C384, 0x0807A92B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA70);
            rt.r[3] = abi.read32(0x0807AA74);
            if (!abi.call(func_0807BC60, 0x0807A933)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807BC28, 0x0807A93F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(func_0807C4C4, 0x0807A943)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            if (!abi.call(func_0807ACC4, 0x0807A949)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(func_0807CE28, 0x0807A94D)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA78);
            rt.r[3] = abi.read32(0x0807AA7C);
            if (!abi.call(func_0807C254, 0x0807A955)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807A963)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A969)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(func_0807CDEC, 0x0807AAC7)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A973)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.r[13] +%= 0x30;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        25 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A97D)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A987)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A991)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A99B)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A9A5)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807A9AF)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA80);
            rt.r[3] = abi.read32(0x0807AA84);
            if (!abi.call(func_0807BC60, 0x0807A9B7)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA88);
            rt.r[3] = abi.read32(0x0807AA8C);
            if (!abi.call(func_0807BBF8, 0x0807A9BF)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0807BC60, 0x0807A9CB)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA90);
            rt.r[3] = abi.read32(0x0807AA94);
            if (!abi.call(func_0807BBF8, 0x0807A9D3)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x28);
            rt.r[1] = abi.read32(rt.r[13] +% 0x2C);
            if (!abi.call(func_0807BC60, 0x0807A9DF)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA98);
            rt.r[3] = abi.read32(0x0807AA9C);
            if (!abi.call(func_0807BBF8, 0x0807A9E7)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            if (!abi.call(func_0807BC60, 0x0807A9F3)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AAA0);
            rt.r[3] = abi.read32(0x0807AAA4);
            if (!abi.call(func_0807BBF8, 0x0807A9FB)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            if (!abi.call(func_0807BC60, 0x0807AA07)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AAA8);
            rt.r[3] = abi.read32(0x0807AAAC);
            if (!abi.call(func_0807BBF8, 0x0807AA0F)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            if (!abi.call(func_0807BC60, 0x0807AA1B)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AAB0);
            rt.r[3] = abi.read32(0x0807AAB4);
            if (!abi.call(func_0807BBF8, 0x0807AA23)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(func_0807BC60, 0x0807AA2F)) return;
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AAB8);
            rt.r[3] = abi.read32(0x0807AABC);
            if (!abi.call(func_0807BBF8, 0x0807AA37)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(func_0807BC60, 0x0807AA43)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(4);
            if (!abi.call(func_0807C4C4, 0x0807AA47)) return;
            continue :blk 47;
        },
        47 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AA4F)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(func_0807C7B8, 0x0807AA57)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn func_0807AAD4() callconv(.c) void {
    if (!abi.enter(0x0807AAD4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x28;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AADF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[3] = abi.read32(0x0807AB00);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807AAFC);
            if (!abi.call(func_0807BF08, 0x0807AAE7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807AB04);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CC4C, 0x0807AAF3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807AB08);
            rt.r[3] = abi.read32(0x0807AB0C);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0807AC64);
            rt.r[2] = abi.read32(0x0807AC60);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0807BBF8, 0x0807AB1D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(func_0807C400, 0x0807AB21)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB29)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(func_0807C384, 0x0807AB33)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC68);
            rt.r[3] = abi.read32(0x0807AC6C);
            if (!abi.call(func_0807BC60, 0x0807AB3B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807BC28, 0x0807AB47)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(func_0807C4C4, 0x0807AB4B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AB53)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AB5B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(func_0807CE28, 0x0807AB5F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB69)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB73)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB7D)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB87)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB91)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB9B)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC70);
            rt.r[3] = abi.read32(0x0807AC74);
            if (!abi.call(func_0807BC60, 0x0807ABA3)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC78);
            rt.r[3] = abi.read32(0x0807AC7C);
            if (!abi.call(func_0807BBF8, 0x0807ABAB)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0807BC60, 0x0807ABB7)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC80);
            rt.r[3] = abi.read32(0x0807AC84);
            if (!abi.call(func_0807BBF8, 0x0807ABBF)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            if (!abi.call(func_0807BC60, 0x0807ABCB)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC88);
            rt.r[3] = abi.read32(0x0807AC8C);
            if (!abi.call(func_0807BBF8, 0x0807ABD3)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            if (!abi.call(func_0807BC60, 0x0807ABDF)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC90);
            rt.r[3] = abi.read32(0x0807AC94);
            if (!abi.call(func_0807BBF8, 0x0807ABE7)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            if (!abi.call(func_0807BC60, 0x0807ABF3)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC98);
            rt.r[3] = abi.read32(0x0807AC9C);
            if (!abi.call(func_0807BBF8, 0x0807ABFB)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(func_0807BC60, 0x0807AC07)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807ACA0);
            rt.r[3] = abi.read32(0x0807ACA4);
            if (!abi.call(func_0807BBF8, 0x0807AC0F)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(func_0807BC60, 0x0807AC1B)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            if (!abi.call(func_0807C4C4, 0x0807AC1F)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807ACA8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AC29)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(func_0807CE28, 0x0807AC2D)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0807ACAC);
            rt.r[1] = abi.read32(0x0807ACB0);
            if (!abi.call(func_0807BC28, 0x0807AC39)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AC43)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807BBF8, 0x0807AC4F)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(4);
            if (!abi.call(func_0807C4C4, 0x0807AC53)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 46;
        },
        45 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CDEC, 0x0807ACBB)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(6);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807AC74() callconv(.c) void {
    if (!abi.enter(0x0807AC74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 0, 2, 3, 4, 5, 7, 14 });
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807AAFC);
            if (!abi.call(func_0807BF08, 0x0807AAE7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807AB04);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CC4C, 0x0807AAF3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807AB08);
            rt.r[3] = abi.read32(0x0807AB0C);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0807AC64);
            rt.r[2] = abi.read32(0x0807AC60);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0807BBF8, 0x0807AB1D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(func_0807C400, 0x0807AB21)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB29)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(func_0807C384, 0x0807AB33)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC68);
            rt.r[3] = abi.read32(0x0807AC6C);
            if (!abi.call(func_0807BC60, 0x0807AB3B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807BC28, 0x0807AB47)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(func_0807C4C4, 0x0807AB4B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AB53)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AB5B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(func_0807CE28, 0x0807AB5F)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB69)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB73)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB7D)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB87)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB91)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AB9B)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC70);
            rt.r[3] = abi.read32(0x0807AC74);
            if (!abi.call(func_0807BC60, 0x0807ABA3)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC78);
            rt.r[3] = abi.read32(0x0807AC7C);
            if (!abi.call(func_0807BBF8, 0x0807ABAB)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0807BC60, 0x0807ABB7)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC80);
            rt.r[3] = abi.read32(0x0807AC84);
            if (!abi.call(func_0807BBF8, 0x0807ABBF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            if (!abi.call(func_0807BC60, 0x0807ABCB)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC88);
            rt.r[3] = abi.read32(0x0807AC8C);
            if (!abi.call(func_0807BBF8, 0x0807ABD3)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            if (!abi.call(func_0807BC60, 0x0807ABDF)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC90);
            rt.r[3] = abi.read32(0x0807AC94);
            if (!abi.call(func_0807BBF8, 0x0807ABE7)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            if (!abi.call(func_0807BC60, 0x0807ABF3)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC98);
            rt.r[3] = abi.read32(0x0807AC9C);
            if (!abi.call(func_0807BBF8, 0x0807ABFB)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(func_0807BC60, 0x0807AC07)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807ACA0);
            rt.r[3] = abi.read32(0x0807ACA4);
            if (!abi.call(func_0807BBF8, 0x0807AC0F)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(func_0807BC60, 0x0807AC1B)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(func_0807C4C4, 0x0807AC1F)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807ACA8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AC29)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(func_0807CE28, 0x0807AC2D)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0807ACAC);
            rt.r[1] = abi.read32(0x0807ACB0);
            if (!abi.call(func_0807BC28, 0x0807AC39)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(func_0807CE28, 0x0807AC43)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807BBF8, 0x0807AC4F)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            if (!abi.call(func_0807C4C4, 0x0807AC53)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 45;
        },
        44 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CDEC, 0x0807ACBB)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(6);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807BF08() callconv(.c) void {
    if (!abi.enter(0x0807BF08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x48;
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.write32(rt.r[13] +% 0x34, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807BF1D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B8B4, 0x0807BF27)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[12] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = rt.r[13];
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(func_0807B76C, 0x0807C083)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.r[13] +%= 0x48;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 7;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 16;
        },
        19 => {
            abi.fetches(3);
            continue :blk 7;
        },
        20 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0807BF7C);
            continue :blk 7;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            rt.r[1] = rt.r[13];
            continue :blk 7;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 30;
        },
        29 => {
            abi.fetches(15);
            rt.r[3] = rt.r[12];
            rt.r[1] = abi.read32(rt.r[3] +% 0x8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(&rt.r[6], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x8, rt.r[6]);
            rt.r[4] = abi.read32(rt.r[3] +% 0xC);
            rt.r[5] = abi.read32(rt.r[3] +% 0x10);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.write32(rt.r[13] +% 0x38, rt.r[0]);
            abi.write32(rt.r[13] +% 0x3C, rt.r[1]);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(3);
            rt.r[1] = rt.r[12];
            continue :blk 7;
        },
        31 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 34;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 32;
        },
        34 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0807C08C);
            rt.r[6] = abi.read32(0x0807C088);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x40, rt.r[0]);
            abi.write32(rt.r[13] +% 0x44, rt.r[1]);
            continue :blk 35;
        },
        35 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[3], rt.r[7] << 31);
            abi.setRegNz(&rt.r[2], rt.r[6] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 1);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 37;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x44);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[7]);
            abi.write32(rt.r[13] +% 0x40, rt.r[0]);
            abi.write32(rt.r[13] +% 0x44, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x38);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuSbc(&rt.r[5], rt.r[5], rt.r[1], true);
            continue :blk 37;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 43;
        },
        42 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.r[1] = abi.read32(rt.r[13] +% 0x44);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            abi.write32(rt.r[2] +% 0x10, rt.r[1]);
            continue :blk 30;
        },
        43 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x40);
            rt.r[3] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdc(&rt.r[3], rt.r[3], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            abi.write32(rt.r[13] +% 0x44, rt.r[3]);
            continue :blk 42;
        },
        else => unreachable,
    }
}

pub fn func_0807C090() callconv(.c) void {
    if (!abi.enter(0x0807C090)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 4;
        },
        7 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 7;
        },
        24 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 23;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 30;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 19;
        },
        39 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            rt.r[4] = abi.read32(rt.r[5] +% 0x4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 7;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 46;
        },
        45 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(rt.r[5] +% 0x10);
            rt.r[2] = abi.read32(rt.r[6] +% 0x10);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 47;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0xC);
            rt.r[0] = abi.read32(rt.r[6] +% 0xC);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 50;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 51;
        },
        51 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            rt.r[0] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn func_0807C63C() callconv(.c) void {
    if (!abi.enter(0x0807C63C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 5;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[6] +% 0x4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807C68C);
            continue :blk 5;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 9;
        },
        29 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            continue :blk 31;
        },
        30 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[6] +% 0x8);
            rt.r[3] = abi.read32(rt.r[7] +% 0x8);
            rt.r[2] = abi.read32(rt.r[6] +% 0xC);
            rt.r[4] = abi.read32(rt.r[7] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 5;
        },
        32 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(rt.r[6] +% 0x4);
            rt.r[7] = abi.read32(rt.r[7] +% 0x4);
            rt.r[8] = rt.r[7];
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[12] = rt.r[7];
            rt.cpuSub(&rt.r[3], rt.r[1], rt.r[3], true);
            continue :blk 40;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 43;
        },
        39 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 43;
        },
        40 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 1);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 44;
        },
        41 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[12] = rt.r[0];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            continue :blk 45;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[8], true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        43 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[6] +% 0x4);
            rt.r[7] = abi.read32(rt.r[7] +% 0x4);
            rt.r[8] = rt.r[7];
            continue :blk 42;
        },
        44 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            continue :blk 37;
        },
        45 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 48;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        47 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x4, rt.r[6]);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            continue :blk 51;
        },
        48 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            continue :blk 42;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[3], rt.r[4], rt.r[2], true);
            continue :blk 52;
        },
        50 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[3], rt.r[2], rt.r[4], true);
            continue :blk 52;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 53;
        },
        52 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        53 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 31;
        },
        54 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            abi.write32(rt.r[5] +% 0xC, rt.r[3]);
            continue :blk 56;
        },
        55 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            rt.cpuSub(&rt.r[0], 0, rt.r[3], true);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.r[2] = abi.read32(0x0807C788);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[5] +% 0x8);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 57;
            }
            continue :blk 58;
        },
        58 => {
            abi.fetches(3);
            continue :blk 51;
        },
        else => unreachable,
    }
}

pub fn func_0807C818() callconv(.c) void {
    if (!abi.enter(0x0807C818)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x38;
            abi.write32(rt.r[13] +% 0x30, rt.r[0]);
            abi.write32(rt.r[13] +% 0x34, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807C82F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x34;
            rt.r[4] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C5C0, 0x0807C839)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[7] = rt.r[13];
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[9] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = rt.r[13];
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(func_0807C508, 0x0807C96F)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[13] +%= 0x38;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        13 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 9;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 6;
        },
        23 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807C898);
            continue :blk 9;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 23;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 6;
        },
        30 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            continue :blk 13;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 30;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0xC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(func_0807CE88, 0x0807C8E5)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(rt.r[7] +% 0x8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[0]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            abi.write32(rt.r[13] +% 0x24, rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            continue :blk 38;
        },
        37 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807C978);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            continue :blk 43;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[1]);
            continue :blk 42;
        },
        42 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 46;
        },
        43 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        45 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x2C, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            continue :blk 9;
        },
        46 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            continue :blk 37;
        },
        47 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[3]);
            continue :blk 48;
        },
        48 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 43;
            }
            continue :blk 51;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 50;
        },
        50 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x40, true);
            continue :blk 45;
        },
        51 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x28, rt.r[1]);
            continue :blk 40;
        },
        else => unreachable,
    }
}

pub fn func_0807C97C() callconv(.c) void {
    if (!abi.enter(0x0807C97C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807C98D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x24;
            rt.r[5] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0807C5C0, 0x0807C997)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[4] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = rt.r[13];
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(func_0807C508, 0x0807CA63)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 7;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 16;
        },
        19 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0807C9EC);
            continue :blk 7;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = rt.r[13];
            continue :blk 7;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 29;
        },
        28 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[4] +% 0xC);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 7;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 23);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (!rt.CPU_C) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0xC, rt.r[1]);
            continue :blk 29;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            continue :blk 37;
        },
        else => unreachable,
    }
}

pub fn func_0807CA68() callconv(.c) void {
    if (!abi.enter(0x0807CA68)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 4;
        },
        7 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 7;
        },
        24 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 23;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 30;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 19;
        },
        39 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(rt.r[4] +% 0x4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[4] +% 0x8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 7;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 46;
        },
        45 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.r[1] = abi.read32(rt.r[1] +% 0xC);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 47;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 44;
            }
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn func_0807FF00() callconv(.c) void {
    if (!abi.enter(0x0807FF00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(127);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(66);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.write8(rt.r[1] +% rt.r[2], @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 21);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[3] = abi.read32(0x080802E8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 21);
            abi.setRegNz(&rt.r[1], rt.r[2] << 21);
            abi.setRegNz(&rt.r[2], rt.r[0] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
        },
        else => unreachable,
    }
}

pub fn func_0807B98C() callconv(.c) void {
    if (!abi.enter(0x0807B98C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[10] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 5;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[3] +% 0x4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807B9E4);
            continue :blk 5;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 9;
        },
        29 => {
            abi.fetches(14);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            legacy_clusters.ldmRegs(0, &.{ 2, 5, 6 });
            legacy_clusters.stmRegs(1, &.{ 2, 5, 6 });
            legacy_clusters.ldmRegs(0, &.{ 2, 5 });
            legacy_clusters.stmRegs(1, &.{ 2, 5 });
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[6] = rt.r[10];
            abi.write32(rt.r[6] +% 0x4, rt.r[0]);
            continue :blk 31;
        },
        30 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[3] +% 0x8);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.r[8] = rt.r[1];
            rt.r[6] = abi.read32(rt.r[3] +% 0xC);
            rt.r[7] = abi.read32(rt.r[3] +% 0x10);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            rt.r[0] = rt.r[10];
            continue :blk 5;
        },
        32 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(rt.r[3] +% 0x4);
            rt.r[12] = rt.r[3];
            rt.r[4] = abi.read32(rt.r[4] +% 0x4);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            rt.cpuSub(null, rt.r[9], rt.r[8], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[9], rt.r[8], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(6);
            rt.r[3] = rt.r[9];
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[8] = rt.r[3];
            continue :blk 40;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[9], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            continue :blk 43;
        },
        39 => {
            abi.fetches(5);
            rt.r[9] = rt.r[8];
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 43;
        },
        40 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.r[8] +%= rt.r[5];
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[5], rt.r[1] << 31);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 1);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[5] = rt.r[8];
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 44;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = rt.r[8];
            rt.r[1] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            continue :blk 45;
        },
        42 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[12], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        43 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(rt.r[3] +% 0x4);
            rt.r[12] = rt.r[3];
            rt.r[4] = abi.read32(rt.r[4] +% 0x4);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            continue :blk 42;
        },
        44 => {
            abi.fetches(3);
            rt.r[8] = rt.r[9];
            continue :blk 37;
        },
        45 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[9] +%= rt.r[2];
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[6]);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[7] << 31);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 1);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[1]);
            rt.r[3] = rt.r[9];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 48;
        },
        46 => {
            abi.fetches(5);
            rt.r[2] = rt.r[12];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        47 => {
            abi.fetches(14);
            rt.r[0] = rt.r[12];
            rt.r[1] = rt.r[10];
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[2] = rt.r[9];
            abi.write32(rt.r[1] +% 0x8, rt.r[2]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[3], true);
            rt.cpuAdc(&rt.r[7], rt.r[7], rt.r[4], true);
            rt.r[4] = rt.r[10];
            abi.write32(rt.r[4] +% 0xC, rt.r[6]);
            abi.write32(rt.r[4] +% 0x10, rt.r[7]);
            continue :blk 51;
        },
        48 => {
            abi.fetches(4);
            rt.r[9] = rt.r[8];
            continue :blk 42;
        },
        49 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(func_0807CEF8, 0x0807BB05)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuSbc(&rt.r[3], rt.r[3], rt.r[1], true);
            continue :blk 53;
        },
        51 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[5] = rt.r[10];
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[5] +% 0x10);
            rt.r[0] = abi.read32(0x0807BBF4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 31;
            }
            continue :blk 54;
        },
        52 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.cpuAdc(&rt.r[3], rt.r[3], rt.r[5], true);
            continue :blk 53;
        },
        53 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        54 => {
            abi.fetches(22);
            rt.r[4] = abi.read32(rt.r[5] +% 0xC);
            rt.r[5] = abi.read32(rt.r[5] +% 0x10);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[6], rt.r[5] << 31);
            rt.r[8] = rt.r[6];
            abi.setRegNz(&rt.r[6], rt.r[4] >> 1);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[6]);
            abi.setRegNz(&rt.r[3], rt.r[5] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[2] = rt.r[10];
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            abi.write32(rt.r[2] +% 0x10, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 31;
        },
        55 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[10];
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[4] = rt.r[9];
            abi.write32(rt.r[1] +% 0x8, rt.r[4]);
            rt.r[5] = rt.r[10];
            abi.write32(rt.r[5] +% 0xC, rt.r[2]);
            abi.write32(rt.r[5] +% 0x10, rt.r[3]);
            continue :blk 57;
        },
        56 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[6] = rt.r[10];
            abi.write32(rt.r[6] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(func_0807CEF8, 0x0807BB47)) return;
            continue :blk 58;
        },
        57 => {
            abi.fetches(8);
            rt.r[4] = rt.r[10];
            rt.r[2] = abi.read32(rt.r[4] +% 0xC);
            rt.r[3] = abi.read32(rt.r[4] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 31));
            continue :blk 59;
        },
        58 => {
            abi.fetches(5);
            rt.r[2] = rt.r[10];
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            abi.write32(rt.r[2] +% 0x10, rt.r[1]);
            continue :blk 57;
        },
        59 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdc(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read32(0x0807BB94);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 60;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        61 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 62;
        },
        62 => {
            abi.fetches(20);
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[5] +% 0xC);
            rt.r[1] = abi.read32(rt.r[5] +% 0x10);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[6] = rt.r[10];
            abi.write32(rt.r[6] +% 0xC, rt.r[0]);
            abi.write32(rt.r[6] +% 0x10, rt.r[1]);
            rt.r[2] = abi.read32(rt.r[6] +% 0x8);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[6] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 31));
            continue :blk 59;
        },
        else => unreachable,
    }
}

pub fn func_0807BC60() callconv(.c) void {
    if (!abi.enter(0x0807BC60)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x74;
            abi.write32(rt.r[13] +% 0x3C, rt.r[0]);
            abi.write32(rt.r[13] +% 0x40, rt.r[1]);
            abi.write32(rt.r[13] +% 0x44, rt.r[2]);
            abi.write32(rt.r[13] +% 0x48, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x3C;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807BC7D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x44;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B8B4, 0x0807BC87)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[8] = rt.r[13];
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = rt.r[13];
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(func_0807B76C, 0x0807BEEB)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.r[13] +%= 0x74;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        13 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 9;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 6;
        },
        23 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807BCE4);
            continue :blk 9;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 23;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 6;
        },
        30 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            continue :blk 13;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            continue :blk 13;
        },
        35 => {
            abi.fetches(22);
            rt.r[4] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write32(rt.r[13] +% 0x4C, rt.r[1]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x50, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write32(rt.r[13] +% 0x54, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x58, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(func_0807CE88, 0x0807BD55)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x5C, rt.r[0]);
            abi.write32(rt.r[13] +% 0x60, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x54);
            rt.r[1] = abi.read32(rt.r[13] +% 0x58);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(func_0807CE88, 0x0807BD65)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4C);
            rt.r[3] = abi.read32(rt.r[13] +% 0x50);
            if (!abi.call(func_0807CE88, 0x0807BD75)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x54);
            rt.r[1] = abi.read32(rt.r[13] +% 0x58);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4C);
            rt.r[3] = abi.read32(rt.r[13] +% 0x50);
            if (!abi.call(func_0807CE88, 0x0807BD85)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(14);
            abi.write32(rt.r[13] +% 0x64, rt.r[0]);
            abi.write32(rt.r[13] +% 0x68, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x6C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x70, rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.cpuAdc(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.cpuSub(null, rt.r[7], rt.r[3], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x0807BEFC);
            rt.r[4] = abi.read32(0x0807BEF8);
            abi.write32(rt.r[13] +% 0x6C, rt.r[4]);
            abi.write32(rt.r[13] +% 0x70, rt.r[5]);
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 43;
            }
            continue :blk 41;
        },
        43 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x5C);
            rt.r[1] = abi.read32(rt.r[13] +% 0x60);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.cpuAdc(&rt.r[7], rt.r[7], rt.r[1], true);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x60);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        45 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x6C);
            rt.r[5] = abi.read32(rt.r[13] +% 0x70);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x6C, rt.r[4]);
            abi.write32(rt.r[13] +% 0x70, rt.r[5]);
            continue :blk 47;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 47;
            }
            continue :blk 45;
        },
        47 => {
            abi.fetches(33);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x64);
            rt.r[1] = abi.read32(rt.r[13] +% 0x68);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x6C);
            rt.r[2] = abi.read32(rt.r[13] +% 0x70);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[2], true);
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[0] +% 0x8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[0]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            abi.write32(rt.r[13] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            rt.r[0] = abi.read32(0x0807BF00);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[9] = rt.r[1];
            rt.r[8] = rt.r[0];
            rt.r[12] = rt.r[2];
            continue :blk 50;
        },
        49 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807BF04);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        50 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[12] +%= rt.r[2];
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        51 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.r[9] = rt.r[1];
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(rt.r[13] +% 0x30);
            rt.r[12] = rt.r[2];
            continue :blk 55;
        },
        52 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        53 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[3], rt.r[7] << 31);
            abi.setRegNz(&rt.r[2], rt.r[6] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 1);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[7]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 54;
        },
        54 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], rt.r[5] << 31);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[5] >> 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 50;
            }
            continue :blk 58;
        },
        55 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[12] +%= rt.r[0];
            abi.setRegNz(&rt.r[3], rt.r[4] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 61;
        },
        57 => {
            abi.fetches(8);
            abi.write32(rt.r[13] +% 0x34, rt.r[4]);
            abi.write32(rt.r[13] +% 0x38, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = rt.r[10];
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x28;
            continue :blk 9;
        },
        58 => {
            abi.fetches(4);
            rt.r[0] = rt.r[12];
            abi.write32(rt.r[13] +% 0x30, rt.r[0]);
            continue :blk 49;
        },
        59 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 60;
        },
        60 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], rt.r[6] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 55;
            }
            continue :blk 62;
        },
        61 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        62 => {
            abi.fetches(4);
            rt.r[1] = rt.r[12];
            abi.write32(rt.r[13] +% 0x30, rt.r[1]);
            continue :blk 52;
        },
        63 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 64;
        },
        64 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[1], true);
            continue :blk 57;
        },
        else => unreachable,
    }
}

pub fn func_0807FDFE() callconv(.c) void {
    if (!abi.enter(0x0807FDFE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(131);
            abi.setRegNz(&rt.r[6], rt.r[3] << 2);
            abi.setRegNz(&rt.r[7], rt.r[3] << 2);
            abi.setRegNz(&rt.r[7], rt.r[3] << 2);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            abi.setRegNz(&rt.r[5], rt.r[4] << 3);
            abi.setRegNz(&rt.r[2], rt.r[4] << 2);
            abi.setRegNz(&rt.r[6], rt.r[4] << 3);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            abi.setRegNz(&rt.r[3], rt.r[6] << 2);
            abi.setRegNz(&rt.r[7], rt.r[4] << 3);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            abi.setRegNz(&rt.r[5], rt.r[4] << 2);
            abi.setRegNz(&rt.r[6], rt.r[4] << 2);
            abi.setRegNz(&rt.r[7], rt.r[4] << 2);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            abi.setRegNz(&rt.r[3], rt.r[6] << 2);
            abi.setRegNz(&rt.r[4], rt.r[6] << 2);
            abi.setRegNz(&rt.r[5], rt.r[6] << 2);
            abi.setRegNz(&rt.r[6], rt.r[6] << 2);
            abi.setRegNz(&rt.r[7], rt.r[6] << 2);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            abi.setRegNz(&rt.r[1], rt.r[7] << 2);
            abi.setRegNz(&rt.r[1], rt.r[7] << 2);
            abi.setRegNz(&rt.r[5], rt.r[5] << 3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 2);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            abi.setRegNz(&rt.r[6], rt.r[5] << 3);
            abi.setRegNz(&rt.r[3], rt.r[5] << 2);
            abi.setRegNz(&rt.r[2], rt.r[5] << 3);
            abi.setRegNz(&rt.r[7], rt.r[5] << 3);
            abi.setRegNz(&rt.r[4], rt.r[5] << 2);
            abi.setRegNz(&rt.r[1], rt.r[7] << 2);
            abi.setRegNz(&rt.r[2], rt.r[7] << 2);
            abi.setRegNz(&rt.r[2], rt.r[7] << 2);
            abi.setRegNz(&rt.r[2], rt.r[7] << 2);
            abi.setRegNz(&rt.r[3], rt.r[7] << 2);
            abi.setRegNz(&rt.r[3], rt.r[7] << 2);
            abi.setRegNz(&rt.r[3], rt.r[7] << 2);
            abi.setRegNz(&rt.r[4], rt.r[7] << 2);
            abi.setRegNz(&rt.r[3], rt.r[5] << 3);
            abi.setRegNz(&rt.r[0], rt.r[6] << 3);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            abi.setRegNz(&rt.r[4], rt.r[5] << 3);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            abi.setRegNz(&rt.r[6], rt.r[5] << 2);
            abi.setRegNz(&rt.r[7], rt.r[5] << 2);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[4], rt.r[7] << 2);
            abi.setRegNz(&rt.r[4], rt.r[7] << 2);
            abi.setRegNz(&rt.r[5], rt.r[7] << 2);
            abi.setRegNz(&rt.r[5], rt.r[7] << 2);
            abi.setRegNz(&rt.r[5], rt.r[7] << 2);
            abi.setRegNz(&rt.r[6], rt.r[7] << 2);
            abi.setRegNz(&rt.r[7], rt.r[7] << 2);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            abi.setRegNz(&rt.r[2], rt.r[0] << 3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[3], rt.r[0] << 3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[4], rt.r[0] << 3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            abi.setRegNz(&rt.r[2], rt.r[0] << 4);
            abi.setRegNz(&rt.r[3], rt.r[2] << 3);
            abi.setRegNz(&rt.r[4], rt.r[0] << 4);
            abi.setRegNz(&rt.r[4], rt.r[2] << 3);
            abi.setRegNz(&rt.r[5], rt.r[0] << 4);
            abi.setRegNz(&rt.r[5], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[0] << 3);
            abi.setRegNz(&rt.r[7], rt.r[0] << 3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            abi.setRegNz(&rt.r[2], rt.r[1] << 3);
            abi.setRegNz(&rt.r[2], rt.r[7] << 5);
            abi.setRegNz(&rt.r[3], rt.r[1] << 3);
            abi.setRegNz(&rt.r[5], rt.r[2] << 3);
            abi.setRegNz(&rt.r[6], rt.r[2] << 3);
            abi.setRegNz(&rt.r[7], rt.r[2] << 3);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            abi.setRegNz(&rt.r[2], rt.r[3] << 3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[4], rt.r[3] << 3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[4], rt.r[4] << 23);
            abi.setRegNz(&rt.r[4], rt.r[1] << 3);
            abi.setRegNz(&rt.r[2], rt.r[6] << 3);
            abi.setRegNz(&rt.r[2], rt.r[7] << 5);
            abi.setRegNz(&rt.r[2], rt.r[7] << 5);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[4], rt.r[6] << 23);
            abi.setRegNz(&rt.r[4], rt.r[3] << 3);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(127);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(66);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.write8(rt.r[1] +% rt.r[2], @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 21);
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[3] = abi.read32(0x080802E8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 21);
            abi.setRegNz(&rt.r[1], rt.r[2] << 21);
            abi.setRegNz(&rt.r[2], rt.r[0] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
        },
        else => unreachable,
    }
}

pub fn func_0807A830() callconv(.c) void {
    if (!abi.enter(0x0807A830)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807A868() callconv(.c) void {
    if (!abi.enter(0x0807A868)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807ADF0() callconv(.c) void {
    if (!abi.enter(0x0807ADF0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0807AE00);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807B018() callconv(.c) void {
    if (!abi.enter(0x0807B018)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xFE);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807B158() callconv(.c) void {
    if (!abi.enter(0x0807B158)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807B210() callconv(.c) void {
    if (!abi.enter(0x0807B210)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(rt.r[0] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807C49C() callconv(.c) void {
    if (!abi.enter(0x0807C49C)) return;
    abi.fetches(3);
    rt.r[13] -%= 0x4;
    func_0807C49E(); return;
}

pub fn func_0807A84C() callconv(.c) void {
    if (!abi.enter(0x0807A84C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0807A87C() callconv(.c) void {
    if (!abi.enter(0x0807A87C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(7);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807A8A0() callconv(.c) void {
    if (!abi.enter(0x0807A8A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807ACC4() callconv(.c) void {
    if (!abi.enter(0x0807ACC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807ACD8);
            if (!abi.call(func_0807CC94, 0x0807ACCF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CDEC, 0x0807ACE3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807AF40() callconv(.c) void {
    if (!abi.enter(0x0807AF40)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[0] +% 0xC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0807AFF4() callconv(.c) void {
    if (!abi.enter(0x0807AFF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.write32(rt.r[0] +% 0x4, rt.r[2]);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[3]));
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[2]));
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            abi.write32(rt.r[0] +% 0x8, rt.r[1]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807B034() callconv(.c) void {
    if (!abi.enter(0x0807B034)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFE);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(func_0807B018, 0x0807B055)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        7 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0807B068() callconv(.c) void {
    if (!abi.enter(0x0807B068)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            if (!abi.call(func_0807AF40, 0x0807B075)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(func_0807AF64, 0x0807B089)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0807B13C() callconv(.c) void {
    if (!abi.enter(0x0807B13C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!divUnsigned32Call(0x0807B14F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0807B2B0() callconv(.c) void {
    if (!abi.enter(0x0807B2B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(rt.r[3] +% 0x8);
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(rt.r[2] +% 0x4);
            continue :blk 4;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[3] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!divUnsigned32Call(0x0807B2DB)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0807B3C0() callconv(.c) void {
    if (!abi.enter(0x0807B3C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x0807B3E4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(func_0807B44C, 0x0807B3DB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807B434() callconv(.c) void {
    if (!abi.enter(0x0807B434)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0807B448);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            if (!abi.call(func_0807B3E8, 0x0807B447)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807C474() callconv(.c) void {
    if (!abi.enter(0x0807C474)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[13] -%= 0x1C;
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x14;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C485)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = rt.r[13];
            if (!abi.call(func_0807B76C, 0x0807C497)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.r[13] +%= 0x1C;
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807CDEC() callconv(.c) void {
    if (!abi.enter(0x0807CDEC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[13] -%= 0x14;
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x10;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CDFB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = rt.r[13];
            if (!abi.call(func_0807C508, 0x0807CE0D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807CE54() callconv(.c) void {
    if (!abi.enter(0x0807CE54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.armLsr(rt.r[3], rt.r[0] & 0xFF));
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.armLsl(rt.r[1], rt.r[0] & 0xFF));
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.armLsr(rt.r[4], rt.r[2] & 0xFF));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armLsr(rt.r[0], rt.r[2] & 0xFF));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807CEF8() callconv(.c) void {
    if (!abi.enter(0x0807CEF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuSub(&rt.r[2], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807AD1C() callconv(.c) void {
    if (!abi.enter(0x0807AD1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[6] = abi.read32(0x0807AD44);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_0807B2B0, 0x0807AD2D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B210, 0x0807AD51)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(func_0807B068, 0x0807AD41)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(func_0807B22C, 0x0807AD5F)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        9 => {
            abi.fetches(3);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0807AD88() callconv(.c) void {
    if (!abi.enter(0x0807AD88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0807AD94);
            if (!abi.call(func_0807B018, 0x0807AD91)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x0807ADE8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0807B158, 0x0807ADB1)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0807ADEC);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1D, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 4;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!legacy_clusters.callViaR4Call(0x0807AD9D)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0807ADEC);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(func_0807B034, 0x0807ADA3)) return;
            continue :blk 2;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!legacy_clusters.callViaR4Call(0x0807ADD9)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807ADE8);
            if (!abi.call(func_0807B034, 0x0807ADDF)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_0807AE60() callconv(.c) void {
    if (!abi.enter(0x0807AE60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0807AE98);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0807AEC0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0807AE74);
            continue :blk 6;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807AE8C);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0807AE80);
            continue :blk 6;
        },
        10 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807AEBC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            continue :blk 3;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0807AEC4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807AED0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807B188() callconv(.c) void {
    if (!abi.enter(0x0807B188)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(rt.r[5] +% 0xC);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 1;
        },
        6 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0xFE, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFF);
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            continue :blk 5;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807B1C0() callconv(.c) void {
    if (!abi.enter(0x0807B1C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[13];
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0807B090, 0x0807B1EB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0807B188, 0x0807B1F7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0807AF64, 0x0807B205)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0807B22C() callconv(.c) void {
    if (!abi.enter(0x0807B22C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[1] = abi.read32(rt.r[5] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B090, 0x0807B251)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(func_0807AF64, 0x0807B261)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0807B26C() callconv(.c) void {
    if (!abi.enter(0x0807B26C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[1] = abi.read32(rt.r[5] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B090, 0x0807B291)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807AF64, 0x0807B2A5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0807B340() callconv(.c) void {
    if (!abi.enter(0x0807B340)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[4], 0xC0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 19);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 20);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[7], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 16));
            if (!abi.call(hw.triggerImmediateDma3, 0x0807B369)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[7], true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807B38C() callconv(.c) void {
    if (!abi.enter(0x0807B38C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[7], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 16));
            if (!abi.call(hw.triggerImmediateDma3, 0x0807B3AF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[7], true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807B3E8() callconv(.c) void {
    if (!abi.enter(0x0807B3E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x0807B42C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807B42C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807B430);
            if (!abi.call(func_0807CF10, 0x0807B42B)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(func_0807B44C, 0x0807B41D)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 1;
        },
        9 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x4, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0807B520() callconv(.c) void {
    if (!abi.enter(0x0807B520)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x0807B540);
            rt.r[2] = abi.read32(0x0807B53C);
            if (!abi.call(func_0807C2A0, 0x0807B52F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x0807B560);
            rt.r[2] = abi.read32(0x0807B55C);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807BBF8, 0x0807B551)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C400, 0x0807B53B)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(func_0807C400, 0x0807B555)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807C1BC() callconv(.c) void {
    if (!abi.enter(0x0807C1BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x38;
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.write32(rt.r[13] +% 0x34, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C1D1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B8B4, 0x0807C1DB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x38;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C090, 0x0807C203)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807C208() callconv(.c) void {
    if (!abi.enter(0x0807C208)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x38;
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.write32(rt.r[13] +% 0x34, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C21D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B8B4, 0x0807C227)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x38;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C090, 0x0807C24F)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807C254() callconv(.c) void {
    if (!abi.enter(0x0807C254)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x38;
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.write32(rt.r[13] +% 0x34, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C269)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B8B4, 0x0807C273)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x38;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C090, 0x0807C29D)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807C2A0() callconv(.c) void {
    if (!abi.enter(0x0807C2A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x38;
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.write32(rt.r[13] +% 0x34, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C2B5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B8B4, 0x0807C2BF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x38;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C090, 0x0807C2E9)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807C2EC() callconv(.c) void {
    if (!abi.enter(0x0807C2EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x38;
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.write32(rt.r[13] +% 0x34, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C301)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B8B4, 0x0807C30B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x38;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C090, 0x0807C333)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807C338() callconv(.c) void {
    if (!abi.enter(0x0807C338)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x38;
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.write32(rt.r[13] +% 0x34, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C34D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807B8B4, 0x0807C357)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x38;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C090, 0x0807C37F)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807C384() callconv(.c) void {
    if (!abi.enter(0x0807C384)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x14;
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 31);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3C);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 31));
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13];
            if (!abi.call(func_0807B76C, 0x0807C3F9)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807C3B8);
            rt.r[0] = abi.read32(0x0807C3B4);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 31));
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[1] = abi.read32(0x0807C3FC);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            continue :blk 11;
        },
        11 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0807C4C4() callconv(.c) void {
    if (!abi.enter(0x0807C4C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x1C;
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x14;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C4D5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[5], rt.r[3] << 2);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 30);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x0807C504);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!abi.call(hw.func_0807CE10, 0x0807C501)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            rt.r[13] +%= 0x1C;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807CB74() callconv(.c) void {
    if (!abi.enter(0x0807CB74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CB85)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x24;
            rt.r[4] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C5C0, 0x0807CB8F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CA68, 0x0807CBB7)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807CBBC() callconv(.c) void {
    if (!abi.enter(0x0807CBBC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CBCD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x24;
            rt.r[4] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C5C0, 0x0807CBD7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CA68, 0x0807CBFF)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807CC04() callconv(.c) void {
    if (!abi.enter(0x0807CC04)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CC15)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x24;
            rt.r[4] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C5C0, 0x0807CC1F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CA68, 0x0807CC49)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807CC4C() callconv(.c) void {
    if (!abi.enter(0x0807CC4C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CC5D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x24;
            rt.r[4] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C5C0, 0x0807CC67)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CA68, 0x0807CC91)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807CC94() callconv(.c) void {
    if (!abi.enter(0x0807CC94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CCA5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x24;
            rt.r[4] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C5C0, 0x0807CCAF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CA68, 0x0807CCD7)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807CCDC() callconv(.c) void {
    if (!abi.enter(0x0807CCDC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CCED)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x24;
            rt.r[4] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C5C0, 0x0807CCF7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807CA68, 0x0807CD1F)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807CD24() callconv(.c) void {
    if (!abi.enter(0x0807CD24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[13] -%= 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13];
            if (!abi.call(func_0807C508, 0x0807CD7B)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807CD50);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.r[3] = abi.read32(0x0807CD80);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0807CE88() callconv(.c) void {
    if (!abi.enter(0x0807CE88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(31);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x10;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = abi.read32(0x0807CEF4);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] *% rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[3], rt.r[0], true);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[1]);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[4]);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[4]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0807CF10() callconv(.c) void {
    if (!abi.enter(0x0807CF10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x0807CF44);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xA4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0xA6);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x88);
            if (!abi.call(proc.func_08012D8C, 0x0807CF39)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 6;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0807B44C() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B44C, 0); }

pub fn func_0807B450() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B450, 1); }

pub fn func_0807B454() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B454, 2); }

pub fn func_0807B458() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B458, 3); }

pub fn func_0807B45C() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B45C, 4); }

pub fn func_0807B460() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B460, 5); }

pub fn func_0807B464() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B464, 6); }

pub fn func_0807B46C() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B46C, 8); }

pub fn func_0807B47C() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0807B47C, 12); }

pub fn func_0807C49E() callconv(.c) void {
    if (!abi.enter(0x0807C49E)) return;
    abi.fetches(15);
    legacy_clusters.pushRegs(&.{ 4, 14 });
    rt.r[13] -%= 0x14;
    abi.write32(rt.r[13] +% 0x1C, rt.r[3]);
    rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
    rt.r[4] = abi.read32(rt.r[13] +% 0x20);
    abi.write32(rt.r[13] +% 0x0, rt.r[0]);
    abi.write32(rt.r[13] +% 0x4, rt.r[1]);
    abi.write32(rt.r[13] +% 0x8, rt.r[2]);
    abi.write32(rt.r[13] +% 0xC, rt.r[3]);
    abi.write32(rt.r[13] +% 0x10, rt.r[4]);
    rt.r[0] = rt.r[13];
    if (!abi.call(func_0807B76C, 0x0807C4B9)) return;
    abi.fetches(7);
    rt.r[13] +%= 0x14;
    legacy_clusters.popRegsSeq(&.{4});
    rt.r[3] = abi.popReg();
    rt.r[13] +%= 4;
    rt.r[15] = rt.r[3]; rt.recompReturn(rt.r[3]); return;
}



