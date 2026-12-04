//! Lifted core math, PRNG, and trig utility functions for Advance Wars.

const std = @import("std");
const state = @import("state.zig");
const rt = @import("runtime");

const proc = @import("proc.zig");
const clusters = @import("clusters.zig");
const crt = @import("crt.zig");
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

/// Typed cross-module bridge calling PRNG helper `randomRangeAbi` with exact ABI state.
pub inline fn nextRngCall(comptime ret_addr: u32) bool {
    return abi.call(randomRangeAbi, ret_addr);
}

/// Typed cross-module bridge calling Q12 sine helper `sinDegQ12Abi` with exact ABI state.
pub inline fn sinDegCall(comptime ret_addr: u32) bool {
    return abi.call(sinDegQ12Abi, ret_addr);
}

/// Typed cross-module bridge calling Q12 cosine helper `cosDegQ12Abi` with exact ABI state.
pub inline fn cosDegCall(comptime ret_addr: u32) bool {
    return abi.call(cosDegQ12Abi, ret_addr);
}

/// Typed cross-module bridge calling signed 32-bit division helper `divsi3Abi` with exact ABI state.
pub inline fn divSigned32Call(comptime ret_addr: u32) bool {
    return abi.call(divsi3Abi, ret_addr);
}

/// Typed cross-module bridge calling unsigned 32-bit modulo helper `umodsi3Abi` with exact ABI state.
pub inline fn modUnsigned32Call(comptime ret_addr: u32) bool {
    return abi.call(umodsi3Abi, ret_addr);
}

/// Typed cross-module bridge calling signed 32-bit modulo helper `modsi3Abi` with exact ABI state.
pub inline fn modSigned32Call(comptime ret_addr: u32) bool {
    return abi.call(modsi3Abi, ret_addr);
}

/// Typed cross-module bridge calling unsigned 32-bit division helper `udivsi3Abi` with exact ABI state.
pub inline fn divUnsigned32Call(comptime ret_addr: u32) bool {
    return abi.call(udivsi3Abi, ret_addr);
}

/// Advance global PRNG seed stored at `[0x08010A98]` and return new value (`0x08010A84`).
pub fn advanceRng() u32 {
    const seed_ptr = abi.read32(0x08010A98);
    const seed = abi.read32(seed_ptr);
    const next = nextRngSeed(seed);
    abi.write32(seed_ptr, next);
    return next;
}

pub fn advanceRngAbi() callconv(.c) void {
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
pub fn sinDegQ12Abi() callconv(.c) void {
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
pub fn cosDegQ12Abi() callconv(.c) void {
    if (!abi.enter(0x0807AF30)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
    if (!abi.call(sinDegQ12Abi, 0x0807AF39)) return;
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
pub fn divsi3Abi() callconv(.c) void {
    if (!abi.enter(0x0807B488)) return;
    if (rt.r[1] == 0) {
        abi.fetches(9);
        abi.pushLr();
        if (!abi.call(hw.runtimeLibNoopAbi, 0x0807B517)) return;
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
pub fn umodsi3Abi() callconv(.c) void {
    if (!abi.enter(0x0807B6AC)) return;
    abi.fetches(4);
    if (rt.r[1] == 0) {
        hw.clearFlashCmdStateA2Abi();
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
pub fn modsi3Abi() callconv(.c) void {
    if (!abi.enter(0x0807B564)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[3], 1);
    if (rt.r[1] == 0) {
        hw.clearFlashCmdStateA0Abi();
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

pub fn cosDegByteQ12Abi() callconv(.c) void {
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
pub fn mulMat3Vec3Q12Abi() callconv(.c) void {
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
pub fn dotVec3Q12Abi() callconv(.c) void {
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
pub fn crossVec3Q12Abi() callconv(.c) void {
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

/// Calls `advanceRngAbi` and returns `0` (`pop {r1}; bx r1`).
pub fn advanceRngOrZeroAbi() callconv(.c) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(advanceRngAbi, 0x0803D4F7)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return uniform-like pseudo-random integer in `[r1, r0)` using `advanceRng` and BIOS `mod` (`0x08003918`).
pub fn randomRangeAbi() callconv(.c) void {
    if (!abi.enter(0x08003918)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.cpuAdd(&rt.r[4], rt.r[0], 0, true);
    rt.cpuAdd(&rt.r[5], rt.r[1], 0, true);
    if (!abi.call(advanceRngAbi, 0x08003923)) return;

    abi.fetches(7);
    rt.cpuSub(&rt.r[4], rt.r[4], rt.r[5], true);
    rt.r[4] = rt.r[4] << 5;
    rt.updateNz(rt.r[4]);
    rt.cpuAdd(&rt.r[1], rt.r[4], 0, true);
    if (!abi.call(bios.modAbi, 0x0800392D)) return;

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
    if (!abi.call(cosDegQ12Abi, cos_ret)) return;

    abi.fetches(10);
    const cos_q12: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])) >> 2);
    rt.r[4] = cos_q12 & 0xFFFF;
    rt.r[0] = rt.r[5];
    if (!abi.call(sinDegQ12Abi, sin_ret)) return;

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
pub fn buildRotXMat3Q12Abi() callconv(.c) void {
    if (!abi.enter(0x0806D160)) return;
    writeRotationMatrix3x3(.x, 0x0806D16F, 0x0806D17F);
}

/// Build 3x3 fixed-point Y-axis rotation matrix at `[r0]` for angle `i16(r1)` (`0x0806D1A8`).
pub fn buildRotYMat3Q12Abi() callconv(.c) void {
    if (!abi.enter(0x0806D1A8)) return;
    writeRotationMatrix3x3(.y, 0x0806D1B7, 0x0806D1C7);
}

/// Build 3x3 fixed-point Z-axis rotation matrix at `[r0]` for angle `i16(r1)` (`0x0806D1F0`).
pub fn buildRotZMat3Q12Abi() callconv(.c) void {
    if (!abi.enter(0x0806D1F0)) return;
    writeRotationMatrix3x3(.z, 0x0806D1FF, 0x0806D20F);
}

pub fn adddf3Abi() callconv(.c) void {
    if (!abi.enter(0x0807BBF8)) return;
    writeF64Regs(readF64Regs(rt.r[0], rt.r[1]) + readF64Regs(rt.r[2], rt.r[3]));
    abi.retLr();
}

pub fn subdf3Abi() callconv(.c) void {
    if (!abi.enter(0x0807BC28)) return;
    writeF64Regs(readF64Regs(rt.r[0], rt.r[1]) - readF64Regs(rt.r[2], rt.r[3]));
    abi.retLr();
}

pub fn muldf3Abi() callconv(.c) void {
    if (!abi.enter(0x0807C190)) return;
    rt.r[0] = cmpF64(readF64Regs(rt.r[0], rt.r[1]), readF64Regs(rt.r[2], rt.r[3]), 1);
    abi.retLr();
}

pub fn addsf3Abi() callconv(.c) void {
    if (!abi.enter(0x0807C7B8)) return;
    const a: f32 = @bitCast(rt.r[0]);
    const b: f32 = @bitCast(rt.r[1]);
    rt.r[0] = @bitCast(a + b);
    abi.retLr();
}

pub fn subsf3Abi() callconv(.c) void {
    if (!abi.enter(0x0807C7E4)) return;
    const a: f32 = @bitCast(rt.r[0]);
    const b: f32 = @bitCast(rt.r[1]);
    rt.r[0] = @bitCast(a - b);
    abi.retLr();
}

pub fn mulsf3Abi() callconv(.c) void {
    if (!abi.enter(0x0807CB4C)) return;
    rt.r[0] = cmpF32(@bitCast(rt.r[0]), @bitCast(rt.r[1]), 1);
    abi.retLr();
}

pub fn fixsfsiAbi() callconv(.c) void {
    if (!abi.enter(0x0807CE28)) return;
    const x: f32 = @bitCast(rt.r[0]);
    writeF64Regs(@floatCast(x));
    abi.retLr();
}

pub fn umulh32Abi() callconv(.c) void {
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
    if (!abi.call(advanceRngAbi, 0x08010AA9)) return;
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
        8192, 0,                         0,
        0,    @bitCast(@as(i32, -4096)), 0,
        0,    0,                         2048,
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

pub fn allocSlotRingInitNative(pool: u32, idx: u32, data: u32, prio: i32) u32 {
    const base = mem.readU32(pool +% 0xC);
    const slot = base +% (idx *% 12);
    if (mem.readU32(slot) != 0) return 0xFFFF_FFFF;

    mem.writeU32(slot, data);
    mem.writeU8(slot +% 8, @truncate(@as(u32, @bitCast(prio))));

    const active = mem.readU8(pool +% 2);
    if (active == 0) {
        mem.writeU32(slot +% 4, 0);
    } else {
        var prev: u32 = 0;
        var cur = mem.readU32(pool +% 8);
        while (true) {
            const cur_prio: i32 = @intCast(mem.readU8(cur +% 8));
            if (cur_prio <= prio) {
                const next = mem.readU32(cur +% 4);
                if (next == 0) {
                    mem.writeU32(slot +% 4, 0);
                    mem.writeU32(cur +% 4, slot);
                    break;
                }
                prev = cur;
                cur = next;
            } else {
                if (prev == 0) {
                    mem.writeU32(pool +% 8, slot);
                } else {
                    mem.writeU32(prev +% 4, slot);
                }
                mem.writeU32(slot +% 4, cur);
                break;
            }
        }
    }

    mem.writeU8(pool +% 2, active +% 1);
    return idx;
}

pub fn allocSlotRingInitAbi() callconv(.c) void {
    if (!abi.enter(0x0807AF64)) return;
    rt.r[0] = allocSlotRingInitNative(rt.r[0], rt.r[1], rt.r[2], @bitCast(rt.r[3]));
    abi.retLr();
}

pub fn allocSlotEntryNative(pool: u32, idx: u32) u32 {
    const base = mem.readU32(pool +% 0xC);
    const slot = base +% (idx *% 12);
    if (mem.readU32(slot) == 0 or idx == 0xFFFF_FFFF) return 0xFFFF_FFFF;

    mem.writeU32(slot, 0);
    const tail = mem.readU32(pool +% 4);
    const max_slots: i32 = @intCast(mem.readU8(pool +% 1));
    var i: i32 = 0;
    var cur = base;
    while (i < max_slots) : ({
        i += 1;
        cur +%= 12;
    }) {
        if (mem.readU32(cur) != 0 and mem.readU32(cur +% 4) == slot) {
            if (slot == tail) mem.writeU32(pool +% 4, cur);
            mem.writeU32(cur +% 4, mem.readU32(slot +% 4));
            mem.writeU8(pool +% 2, mem.readU8(pool +% 2) -% 1);
            return 0;
        }
    }

    if (mem.readU32(pool +% 8) == tail) {
        mem.writeU8(pool +% 0, mem.readU8(pool +% 0) | 1);
    }
    const active = mem.readU8(pool +% 2) -% 1;
    mem.writeU8(pool +% 2, active);
    if (active == 0) {
        mem.writeU32(pool +% 8, base);
    } else {
        mem.writeU32(pool +% 8, mem.readU32(slot +% 4));
    }
    return 0;
}

pub fn allocSlotEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0807B090)) return;
    rt.r[0] = allocSlotEntryNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

pub fn udivsi3Abi() callconv(.c) void {
    if (!abi.enter(0x0807B634)) return;
    if (rt.r[1] == 0) {
        hw.clearFlashCmdStateA1Abi();
        return;
    }
    rt.r[0] = rt.r[0] / rt.r[1];
    abi.retLr();
}

pub fn udivmodsi4Abi() callconv(.c) void {
    if (!abi.enter(0x0807B76C)) return;
    @panic("internal libgcc soft-float helper udivmodsi4Abi (0x0807B76C) called directly");
}

pub fn unpackDoubleAbi() callconv(.c) void {
    if (!abi.enter(0x0807B8B4)) return;
    @panic("internal libgcc soft-float helper unpackDoubleAbi (0x0807B8B4) called directly");
}

fn f64ToI32(x: f64) i32 {
    if (std.math.isNan(x)) return 0;
    if (x >= 2147483648.0) return std.math.maxInt(i32);
    if (x <= -2147483648.0) return std.math.minInt(i32);
    return @intFromFloat(x);
}

fn f32ToI32(x: f32) i32 {
    if (std.math.isNan(x)) return 0;
    if (x >= 2147483648.0) return std.math.maxInt(i32);
    if (x <= -2147483648.0) return std.math.minInt(i32);
    return @intFromFloat(x);
}

pub fn floatsidfAbi() callconv(.c) void {
    if (!abi.enter(0x0807C400)) return;
    rt.r[0] = @bitCast(f64ToI32(readF64Regs(rt.r[0], rt.r[1])));
    abi.retLr();
}

pub fn fpcmpPartsDoubleAbi() callconv(.c) void {
    if (!abi.enter(0x0807C508)) return;
    const src = rt.r[0];
    const fp_class = mem.readU32(src +% 0);
    const sign = mem.readU32(src +% 4);
    var exp: u32 = 0;
    var frac = mem.readU32(src +% 12);
    if (fp_class <= 1) {
        exp = 0xFF;
        frac |= (0x80 << 13);
    } else if (fp_class == 4) {
        exp = 0xFF;
        frac = 0;
    } else if (fp_class == 2 or frac == 0) {
        frac = 0;
    } else {
        const exp_i: i32 = @bitCast(mem.readU32(src +% 8));
        if (exp_i < -0x7E) {
            const sh = -0x7E - exp_i;
            frac = if (sh > 0x19) 0 else frac >> @intCast(sh);
            frac >>= 7;
        } else if (exp_i > 0x7F) {
            exp = 0xFF;
            frac = 0;
        } else {
            exp = @bitCast(exp_i + 0x7F);
            if ((frac & 0x7F) == 0x40) {
                if ((frac & 0x80) != 0) frac +%= 0x40;
            } else {
                frac +%= 0x3F;
            }
            if (@as(i32, @bitCast(frac)) < 0) {
                frac >>= 1;
                exp +%= 1;
            }
            frac >>= 7;
        }
    }
    rt.r[0] = ((sign & 1) << 31) | ((exp & 0xFF) << 23) | (frac & 0x007F_FFFF);
    abi.retLr();
}

pub fn unpackFloatAbi() callconv(.c) void {
    if (!abi.enter(0x0807C5C0)) return;
    @panic("internal libgcc soft-float helper unpackFloatAbi (0x0807C5C0) called directly");
}

pub fn floatsisfAbi() callconv(.c) void {
    if (!abi.enter(0x0807CD84)) return;
    const x: f32 = @bitCast(rt.r[0]);
    rt.r[0] = @bitCast(f32ToI32(x));
    abi.retLr();
}

pub fn romStub_0807FFFA() callconv(.c) void {
    if (!abi.enter(0x0807FFFA)) return;
    @panic("unreachable ROM padding stub romStub_0807FFFA (0x0807FFFA)");
}

pub fn romStub_0807FFFC() callconv(.c) void {
    if (!abi.enter(0x0807FFFC)) return;
    @panic("unreachable ROM padding stub romStub_0807FFFC (0x0807FFFC)");
}

fn readF64Addr(addr: u32) f64 {
    return readF64Regs(mem.readU32(addr), mem.readU32(addr +% 4));
}

fn readF32Addr(addr: u32) f32 {
    return @bitCast(mem.readU32(addr));
}

fn evalSinPoly(y: f32) f32 {
    const y2: f32 = y * y;
    const y2_d: f64 = @floatCast(y2);
    var acc: f64 = readF64Addr(0x0807AA80) * y2_d + readF64Addr(0x0807AA88);
    acc = acc * y2_d + readF64Addr(0x0807AA90);
    acc = acc * y2_d + readF64Addr(0x0807AA98);
    acc = acc * y2_d + readF64Addr(0x0807AAA0);
    acc = acc * y2_d + readF64Addr(0x0807AAA8);
    acc = acc * y2_d + readF64Addr(0x0807AAB0);
    acc = acc * y2_d + readF64Addr(0x0807AAB8);
    acc = acc * y2_d;
    const poly_f: f32 = @floatCast(acc);
    return y + (y * poly_f);
}

fn evalCosPoly(y: f32) f32 {
    const y2: f32 = y * y;
    const y4: f32 = y2 * y2;
    const y4_d: f64 = @floatCast(y4);
    var acc: f64 = readF64Addr(0x0807AC70) * y4_d + readF64Addr(0x0807AC78);
    acc = acc * y4_d + readF64Addr(0x0807AC80);
    acc = acc * y4_d + readF64Addr(0x0807AC88);
    acc = acc * y4_d + readF64Addr(0x0807AC90);
    acc = acc * y4_d + readF64Addr(0x0807AC98);
    acc = acc * y4_d + readF64Addr(0x0807ACA0);
    acc = acc * y4_d;
    const tail: f32 = @floatCast(acc);
    const half_y2: f64 = @floatCast(y2 * readF32Addr(0x0807ACA8));
    const lead: f64 = readF64Addr(0x0807ACAC) - half_y2;
    return @floatCast(lead + @as(f64, @floatCast(tail)));
}

pub fn formatFloatToBufAbi() callconv(.c) void {
    if (!abi.enter(0x0807A8C8)) return;
    const x: f32 = @bitCast(rt.r[0]);
    const x_d: f64 = @floatCast(x);
    const scaled = x_d * readF64Addr(0x0807A8F4);
    const bias = if (x <= readF32Addr(0x0807A8FC)) readF64Addr(0x0807AA68) else readF64Addr(0x0807A900);
    const k: i32 = f64ToI32(scaled + bias);
    var y: f32 = @floatCast(x_d - (@as(f64, @floatFromInt(k)) * readF64Addr(0x0807AA70)));
    const abs_y_d: f64 = @floatCast(@abs(y));
    if (abs_y_d >= readF64Addr(0x0807AA78)) {
        y = evalSinPoly(y);
    }
    if ((k & 1) != 0) y = -y;
    rt.r[0] = @bitCast(y);
    abi.retLr();
}

pub fn formatFloatSciAbi() callconv(.c) void {
    if (!abi.enter(0x0807AAD4)) return;
    const x: f32 = @bitCast(rt.r[0]);
    const x_d: f64 = @floatCast(x);
    const scaled = x_d * readF64Addr(0x0807AAFC);
    const bias = if (x <= readF32Addr(0x0807AB04)) readF64Addr(0x0807AC60) else readF64Addr(0x0807AB08);
    const k: i32 = f64ToI32(scaled + bias);
    const y: f32 = @floatCast(x_d - (@as(f64, @floatFromInt(k)) * readF64Addr(0x0807AC68)));
    var res = evalCosPoly(y);
    if ((k & 1) != 0) res = -res;
    rt.r[0] = @bitCast(res);
    abi.retLr();
}

pub fn waitKeyOrTimerPollAbi() callconv(.c) void {
    if (!abi.enter(0x0807AC74)) return;
    @panic("mid-function entry waitKeyOrTimerPollAbi (0x0807AC74) called directly");
}

pub fn packDoubleAbi() callconv(.c) void {
    if (!abi.enter(0x0807BF08)) return;
    writeF64Regs(readF64Regs(rt.r[0], rt.r[1]) / readF64Regs(rt.r[2], rt.r[3]));
    abi.retLr();
}

pub fn mulDoublePartsAbi() callconv(.c) void {
    if (!abi.enter(0x0807C090)) return;
    @panic("internal libgcc soft-float helper mulDoublePartsAbi (0x0807C090) called directly");
}

pub fn packFloatAbi() callconv(.c) void {
    if (!abi.enter(0x0807C63C)) return;
    @panic("internal libgcc soft-float helper packFloatAbi (0x0807C63C) called directly");
}

pub fn addFloatPartsAbi() callconv(.c) void {
    if (!abi.enter(0x0807C818)) return;
    const a: f32 = @bitCast(rt.r[0]);
    const b: f32 = @bitCast(rt.r[1]);
    rt.r[0] = @bitCast(a * b);
    abi.retLr();
}

pub fn divsf3Abi() callconv(.c) void {
    if (!abi.enter(0x0807C97C)) return;
    const a: f32 = @bitCast(rt.r[0]);
    const b: f32 = @bitCast(rt.r[1]);
    rt.r[0] = @bitCast(a / b);
    abi.retLr();
}

pub fn mulFloatPartsAbi() callconv(.c) void {
    if (!abi.enter(0x0807CA68)) return;
    @panic("internal libgcc soft-float helper mulFloatPartsAbi (0x0807CA68) called directly");
}

pub fn romStub_0807FF00() callconv(.c) void {
    if (!abi.enter(0x0807FF00)) return;
    @panic("unreachable ROM padding stub romStub_0807FF00 (0x0807FF00)");
}

pub fn addDoublePartsAbi() callconv(.c) void {
    if (!abi.enter(0x0807B98C)) return;
    @panic("internal libgcc soft-float helper addDoublePartsAbi (0x0807B98C) called directly");
}

pub fn divdf3Abi() callconv(.c) void {
    if (!abi.enter(0x0807BC60)) return;
    writeF64Regs(readF64Regs(rt.r[0], rt.r[1]) * readF64Regs(rt.r[2], rt.r[3]));
    abi.retLr();
}

pub fn romStub_0807FDFE() callconv(.c) void {
    if (!abi.enter(0x0807FDFE)) return;
    @panic("unreachable ROM padding stub romStub_0807FDFE (0x0807FDFE)");
}

pub fn waitVCountLowZeroAbi() callconv(.c) void {
    if (!abi.enter(0x0807ADF0)) return;
    const reg_ptr = mem.readU32(0x0807AE00);
    while ((mem.readU16(reg_ptr) & 1) != 0) {
        abi.fetches(7);
    }
    abi.retLr();
}

pub fn getSlotPoolFlagAbi() callconv(.c) void {
    if (!abi.enter(0x0807B018)) return;
    const pool = rt.r[0];
    if (mem.readU8(pool +% 2) == 0) {
        rt.r[0] = 0;
    } else {
        mem.writeU8(pool +% 0, mem.readU8(pool +% 0) & 0xFE);
        const head = mem.readU32(pool +% 8);
        mem.writeU32(pool +% 4, head);
        rt.r[0] = mem.readU32(head);
    }
    abi.retLr();
}

pub fn getSlotEntryPtrAbi() callconv(.c) void {
    if (!abi.enter(0x0807B158)) return;
    const cur = mem.readU32(rt.r[0] +% 4);
    rt.r[0] = if (cur == 0) 0xFFFF_FFFF else mem.readU8(cur +% 8);
    abi.retLr();
}

pub fn countActiveSlotsAbi() callconv(.c) void {
    if (!abi.enter(0x0807B210)) return;
    const slot = mem.readU32(rt.r[0] +% 0xC) +% (rt.r[1] *% 12);
    rt.r[0] = if (mem.readU32(slot) == 0) 0xFFFF_FFFF else mem.readU8(slot +% 8);
    abi.retLr();
}

pub fn extendsfdf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807C49C)) return;
    abi.fetches(3);
    rt.r[13] -%= 0x4;
    extendsfdf2BodyAbi();
    return;
}

pub fn pollSerialOrTimerAbi() callconv(.c) void {
    if (!abi.enter(0x0807ACC4)) return;
    const val = rt.r[0];
    const saved_lr = rt.r[14];
    rt.r[1] = mem.readU32(0x0807ACD8);
    _ = abi.call(gtsf2Abi, 0x0807ACCF);
    if (@as(i32, @bitCast(rt.r[0])) < 0) {
        rt.r[0] = val;
        _ = abi.call(truncdfsf2Abi, 0x0807ACE3);
    } else {
        rt.r[0] = val;
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn sinDegTablePtrNative(pool: u32) u32 {
    var cur = mem.readU32(pool +% 0xC);
    const max_slots: i32 = @intCast(mem.readU8(pool +% 1));
    var i: i32 = 0;
    while (i < max_slots) : ({
        i += 1;
        cur +%= 12;
    }) {
        if (mem.readU32(cur) == 0) return @bitCast(i);
    }
    return 0xFFFF_FFFF;
}

pub fn sinDegTablePtrAbi() callconv(.c) void {
    if (!abi.enter(0x0807AF40)) return;
    rt.r[0] = sinDegTablePtrNative(rt.r[0]);
    abi.retLr();
}

pub fn initSlotPoolAbi() callconv(.c) void {
    if (!abi.enter(0x0807AFF4)) return;
    const pool = rt.r[0];
    const buf = rt.r[1];
    const count: i32 = @bitCast(rt.r[2]);
    mem.writeU8(pool +% 0, 0);
    mem.writeU32(pool +% 4, 0);
    mem.writeU8(pool +% 1, @truncate(@as(u32, @bitCast(count))));
    mem.writeU8(pool +% 2, 0);
    mem.writeU32(pool +% 0xC, buf);
    mem.writeU32(pool +% 8, buf);
    var cur = buf;
    var rem = count;
    while (rem > 0) : (rem -= 1) {
        mem.writeU32(cur, 0);
        cur +%= 12;
    }
    abi.retLr();
}

pub fn setSlotPoolFlagAbi() callconv(.c) void {
    if (!abi.enter(0x0807B034)) return;
    const pool = rt.r[0];
    const cur = mem.readU32(pool +% 4);
    if (cur == 0) {
        rt.r[0] = 0;
    } else {
        const flags = mem.readU8(pool +% 0);
        if ((flags & 1) != 0) {
            mem.writeU8(pool +% 0, flags & 0xFE);
            const saved_lr = rt.r[14];
            rt.r[0] = pool;
            _ = abi.call(getSlotPoolFlagAbi, 0x0807B055);
            rt.r[14] = saved_lr;
        } else {
            const next = mem.readU32(cur +% 4);
            mem.writeU32(pool +% 4, next);
            rt.r[0] = if (next == 0) 0 else mem.readU32(next);
        }
    }
    abi.retLr();
}

pub fn clearSlotPoolEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0807B068)) return;
    const pool = rt.r[0];
    const data = rt.r[1];
    const prio: i32 = @bitCast(rt.r[2]);
    const idx = sinDegTablePtrNative(pool);
    rt.r[0] = if (idx == 0xFFFF_FFFF) idx else allocSlotRingInitNative(pool, idx, data, prio);
    abi.retLr();
}

pub fn freeSlotEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0807B13C)) return;
    const pool = rt.r[0];
    const cur = mem.readU32(pool +% 4);
    rt.r[0] = if (cur == 0) 0xFFFF_FFFF else (cur -% mem.readU32(pool +% 0xC)) / 12;
    abi.retLr();
}

pub fn swapSlotEntriesAbi() callconv(.c) void {
    if (!abi.enter(0x0807B2B0)) return;
    const pool = rt.r[0];
    const target = rt.r[1];
    if (mem.readU8(pool +% 2) == 0) {
        rt.r[0] = 0xFFFF_FFFF;
        abi.retLr();
        return;
    }
    var cur = mem.readU32(pool +% 8);
    while (cur != 0) : (cur = mem.readU32(cur +% 4)) {
        if (mem.readU32(cur) == target) {
            rt.r[0] = (cur -% mem.readU32(pool +% 0xC)) / 12;
            abi.retLr();
            return;
        }
    }
    rt.r[0] = 0xFFFF_FFFF;
    abi.retLr();
}

pub fn fillTileRowsAbi() callconv(.c) void {
    if (!abi.enter(0x0807B3C0)) return;
    const ptr_addr = mem.readU32(0x0807B3E4);
    const saved_lr = rt.r[14];
    while (true) {
        const list_ptr = mem.readU32(ptr_addr);
        const fn_ptr = mem.readU32(list_ptr);
        if (fn_ptr == 0) break;
        mem.writeU32(ptr_addr, list_ptr +% 4);
        rt.r[0] = fn_ptr;
        _ = abi.call(callViaR0, 0x0807B3DB);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn ensureInitOnceAbi() callconv(.c) void {
    if (!abi.enter(0x0807B434)) return;
    const flag_ptr = mem.readU32(0x0807B448);
    if (mem.readU32(flag_ptr) == 0) {
        mem.writeU32(flag_ptr, 1);
        const saved_lr = rt.r[14];
        _ = abi.call(initOnceStateAbi, 0x0807B447);
        rt.r[14] = saved_lr;
    }
    abi.retLr();
}

fn readF64Regs(lo: u32, hi: u32) f64 {
    return @bitCast((@as(u64, hi) << 32) | lo);
}

fn writeF64Regs(val: f64) void {
    const bits: u64 = @bitCast(val);
    rt.r[0] = @truncate(bits);
    rt.r[1] = @truncate(bits >> 32);
}

fn cmpF64(a: f64, b: f64, nan_ret: u32) u32 {
    if (std.math.isNan(a) or std.math.isNan(b)) return nan_ret;
    if (a < b) return 0xFFFF_FFFF;
    if (a > b) return 1;
    return 0;
}

fn cmpF32(a: f32, b: f32, nan_ret: u32) u32 {
    if (std.math.isNan(a) or std.math.isNan(b)) return nan_ret;
    if (a < b) return 0xFFFF_FFFF;
    if (a > b) return 1;
    return 0;
}

pub fn negdf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807C474)) return;
    writeF64Regs(-readF64Regs(rt.r[0], rt.r[1]));
    abi.retLr();
}

pub fn truncdfsf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807CDEC)) return;
    const x: f32 = @bitCast(rt.r[0]);
    rt.r[0] = @bitCast(-x);
    abi.retLr();
}

pub fn negsf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807CE54)) return;
    const sh = rt.r[2];
    if (sh != 0) {
        const v: u64 = (@as(u64, rt.r[1]) << 32) | rt.r[0];
        const out: u64 = if (sh >= 64) 0 else v >> @intCast(sh);
        rt.r[0] = @truncate(out);
        rt.r[1] = @truncate(out >> 32);
    }
    abi.retLr();
}

pub fn fpcmpPartsFloatAbi() callconv(.c) void {
    if (!abi.enter(0x0807CEF8)) return;
    const v: u64 = (@as(u64, rt.r[1]) << 32) | rt.r[0];
    const neg: u64 = 0 -% v;
    rt.r[0] = @truncate(neg);
    rt.r[1] = @truncate(neg >> 32);
    abi.retLr();
}

pub fn checkKeyMaskAbi() callconv(.c) void {
    if (!abi.enter(0x0807AD1C)) return;
    const target = rt.r[0];
    const prio: i32 = @bitCast(rt.r[1]);
    const pool = mem.readU32(0x0807AD44);
    const saved_lr = rt.r[14];
    rt.r[0] = pool;
    rt.r[1] = target;
    _ = abi.call(swapSlotEntriesAbi, 0x0807AD2D);
    const idx = rt.r[0];
    if (idx == 0xFFFF_FFFF) {
        rt.r[0] = pool;
        rt.r[1] = target;
        rt.r[2] = @bitCast(prio);
        _ = abi.call(clearSlotPoolEntryAbi, 0x0807AD41);
    } else {
        rt.r[0] = pool;
        rt.r[1] = idx;
        _ = abi.call(countActiveSlotsAbi, 0x0807AD51);
        if (rt.r[0] != @as(u32, @bitCast(prio))) {
            rt.r[0] = pool;
            rt.r[1] = idx;
            rt.r[2] = @bitCast(prio);
            _ = abi.call(resetSlotPoolAbi, 0x0807AD5F);
        } else {
            rt.r[0] = idx;
        }
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn readHwStatusFlagAbi() callconv(.c) void {
    if (!abi.enter(0x0807AD88)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = mem.readU32(0x0807AD94);
    _ = abi.call(getSlotPoolFlagAbi, 0x0807AD91);
    var cb = rt.r[0];
    const pool2 = mem.readU32(0x0807ADE8);
    while (cb != 0) {
        rt.r[0] = pool2;
        _ = abi.call(getSlotEntryPtrAbi, 0x0807ADB1);
        if (@as(i32, @bitCast(rt.r[0])) > 0x1D) break;
        rt.r[4] = cb;
        _ = clusters.callViaR4Call(0x0807AD9D);
        rt.r[0] = pool2;
        _ = abi.call(setSlotPoolFlagAbi, 0x0807ADA3);
        cb = rt.r[0];
    }

    const dispstat = mem.readU32(0x0807ADEC);
    while ((mem.readU16(dispstat) & 1) != 0) {
        abi.fetches(7);
    }
    while ((mem.readU16(dispstat) & 1) == 0) {
        abi.fetches(7);
    }

    while (cb != 0) {
        rt.r[4] = cb;
        _ = clusters.callViaR4Call(0x0807ADD9);
        rt.r[0] = pool2;
        _ = abi.call(setSlotPoolFlagAbi, 0x0807ADDF);
        cb = rt.r[0];
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn testHwFlagMaskAbi() callconv(.c) void {
    if (!abi.enter(0x0807AE60)) return;
    const mode: i32 = @bitCast(rt.r[0]);
    const mask = rt.r[1];
    const ptr = switch (mode) {
        0 => blk: {
            const p = mem.readU32(0x0807AE8C);
            mem.writeU32(p, mask);
            break :blk p;
        },
        1 => blk: {
            const p = mem.readU32(0x0807AE98);
            mem.writeU32(p, mem.readU32(p) & mask);
            break :blk p;
        },
        2 => blk: {
            const p = mem.readU32(0x0807AEBC);
            mem.writeU32(p, mem.readU32(p) | mask);
            break :blk p;
        },
        else => if (mode > 1) mem.readU32(0x0807AE80) else mem.readU32(0x0807AE74),
    };
    const val = mem.readU32(ptr);
    mem.writeU16(mem.readU32(0x0807AEC0), @truncate(val));
    if ((val & (0x80 << 9)) != 0) {
        mem.writeU16(mem.readU32(0x0807AEC4), 1);
    } else {
        mem.writeU16(mem.readU32(0x0807AED0), 0);
    }
    abi.retLr();
}

pub fn findSlotEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0807B188)) return;
    const pool = rt.r[0];
    const delta: i32 = @bitCast(rt.r[1]);
    var cur = mem.readU32(pool +% 0xC);
    const max_slots: i32 = @intCast(mem.readU8(pool +% 1));
    var i: i32 = 0;
    while (i < max_slots) : ({
        i += 1;
        cur +%= 12;
    }) {
        if (mem.readU32(cur) == 0) continue;
        const prio: i32 = @intCast(mem.readU8(cur +% 8));
        var next_prio = prio + delta;
        if (delta < 0) {
            if (next_prio < 0) next_prio = 0;
        } else {
            if (next_prio > 0xFE) next_prio = 0xFF;
        }
        mem.writeU8(cur +% 8, @truncate(@as(u32, @bitCast(next_prio))));
    }
    abi.retLr();
}

pub fn stepSlotPoolAbi() callconv(.c) void {
    if (!abi.enter(0x0807B1C0)) return;
    const pool = rt.r[0];
    const idx = rt.r[1];
    const delta = rt.r[2];
    const slot = mem.readU32(pool +% 0xC) +% (idx *% 12);
    const data = mem.readU32(slot);
    if (data == 0) {
        rt.r[0] = 0xFFFF_FFFF;
        abi.retLr();
        return;
    }
    const prio = mem.readU8(slot +% 8);
    if (allocSlotEntryNative(pool, idx) != 0) {
        rt.r[0] = 0xFFFF_FFFF;
        abi.retLr();
        return;
    }
    const saved_lr = rt.r[14];
    rt.r[0] = pool;
    rt.r[1] = delta;
    _ = abi.call(findSlotEntryAbi, 0x0807B1F7);
    rt.r[14] = saved_lr;
    rt.r[0] = allocSlotRingInitNative(pool, idx, data, @intCast(prio));
    abi.retLr();
}

pub fn resetSlotPoolAbi() callconv(.c) void {
    if (!abi.enter(0x0807B22C)) return;
    const pool = rt.r[0];
    const idx = rt.r[1];
    const prio: i32 = @bitCast(rt.r[2]);
    const slot = mem.readU32(pool +% 0xC) +% (idx *% 12);
    const data = mem.readU32(slot);
    if (data == 0 or allocSlotEntryNative(pool, idx) != 0) {
        rt.r[0] = 0xFFFF_FFFF;
    } else {
        rt.r[0] = allocSlotRingInitNative(pool, idx, data, prio);
    }
    abi.retLr();
}

pub fn copySlotEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0807B26C)) return;
    const pool = rt.r[0];
    const idx = rt.r[1];
    const delta: i32 = @bitCast(rt.r[2]);
    const slot = mem.readU32(pool +% 0xC) +% (idx *% 12);
    const data = mem.readU32(slot);
    if (data == 0 or allocSlotEntryNative(pool, idx) != 0) {
        rt.r[0] = 0xFFFF_FFFF;
    } else {
        const prio: i32 = @as(i32, mem.readU8(slot +% 8)) +% delta;
        rt.r[0] = allocSlotRingInitNative(pool, idx, data, prio);
    }
    abi.retLr();
}

fn copyTileRowsLoop(src_start: u32, dst_start: u32, count: u32, src_step: u32, dst_step: u32, rows: i32, comptime ret_addr: u32) void {
    if (rows <= 0) return;
    const saved_lr = rt.r[14];
    var src = src_start;
    var dst = dst_start;
    var rem = rows;
    while (rem != 0) : (rem -= 1) {
        rt.r[0] = src;
        rt.r[1] = dst;
        rt.r[2] = count;
        _ = abi.call(hw.triggerImmediateDma3, ret_addr);
        dst +%= dst_step;
        src +%= src_step;
    }
    rt.r[14] = saved_lr;
}

pub fn blitTileRowsAbi() callconv(.c) void {
    if (!abi.enter(0x0807B340)) return;
    const tile_idx = rt.r[0];
    const src = rt.r[1];
    const width = rt.r[2];
    const rows: i32 = @bitCast(rt.r[3]);
    const count: u32 = @bitCast(@as(i32, @bitCast(width << 20)) >> 16);
    copyTileRowsLoop(src, (0xC0 << 19) +% (tile_idx << 5), count, width << 5, 0x80 << 3, rows, 0x0807B369);
    abi.retLr();
}

pub fn clearTileRowsAbi() callconv(.c) void {
    if (!abi.enter(0x0807B38C)) return;
    const dst = rt.r[0];
    const src = rt.r[1];
    const width = rt.r[2];
    const rows: i32 = @bitCast(rt.r[3]);
    const count: u32 = @bitCast(@as(i32, @bitCast(width << 16)) >> 16);
    copyTileRowsLoop(src, dst, count, width << 1, 0x40, rows, 0x0807B3AF);
    abi.retLr();
}

pub fn initOnceStateAbi() callconv(.c) void {
    if (!abi.enter(0x0807B3E8)) return;
    const tbl = mem.readU32(0x0807B42C);
    var count = mem.readU32(tbl);
    if (count == 0xFFFF_FFFF) {
        count = 0;
        while (mem.readU32(tbl +% ((count + 1) << 2)) != 0) : (count += 1) {}
    }
    const saved_lr = rt.r[14];
    var i = count;
    while (i != 0) : (i -= 1) {
        rt.r[0] = mem.readU32(tbl +% (i << 2));
        _ = abi.call(callViaR0, 0x0807B41D);
    }
    rt.r[0] = mem.readU32(0x0807B430);
    _ = abi.call(cmpFloatPartsAbi, 0x0807B42B);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn div0HandlerAbi() callconv(.c) void {
    if (!abi.enter(0x0807B520)) return;
    const lo = rt.r[0];
    const hi = rt.r[1];
    const saved_lr = rt.r[14];
    rt.r[2] = mem.readU32(0x0807B53C);
    rt.r[3] = mem.readU32(0x0807B540);
    _ = abi.call(ledf2Abi, 0x0807B52F);
    if (@as(i32, @bitCast(rt.r[0])) < 0) {
        rt.r[0] = lo;
        rt.r[1] = hi;
        _ = abi.call(floatsidfAbi, 0x0807B53B);
    } else {
        rt.r[0] = lo;
        rt.r[1] = hi;
        rt.r[2] = mem.readU32(0x0807B55C);
        rt.r[3] = mem.readU32(0x0807B560);
        _ = abi.call(adddf3Abi, 0x0807B551);
        _ = abi.call(floatsidfAbi, 0x0807B555);
        rt.r[0] +%= 0x8000_0000;
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn eqdf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807C1BC)) return;
    rt.r[0] = cmpF64(readF64Regs(rt.r[0], rt.r[1]), readF64Regs(rt.r[2], rt.r[3]), 1);
    abi.retLr();
}

pub fn nedf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807C208)) return;
    rt.r[0] = cmpF64(readF64Regs(rt.r[0], rt.r[1]), readF64Regs(rt.r[2], rt.r[3]), 1);
    abi.retLr();
}

pub fn ltdf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807C254)) return;
    rt.r[0] = cmpF64(readF64Regs(rt.r[0], rt.r[1]), readF64Regs(rt.r[2], rt.r[3]), 0xFFFF_FFFF);
    abi.retLr();
}

pub fn ledf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807C2A0)) return;
    rt.r[0] = cmpF64(readF64Regs(rt.r[0], rt.r[1]), readF64Regs(rt.r[2], rt.r[3]), 0xFFFF_FFFF);
    abi.retLr();
}

pub fn gtdf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807C2EC)) return;
    rt.r[0] = cmpF64(readF64Regs(rt.r[0], rt.r[1]), readF64Regs(rt.r[2], rt.r[3]), 1);
    abi.retLr();
}

pub fn gedf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807C338)) return;
    rt.r[0] = cmpF64(readF64Regs(rt.r[0], rt.r[1]), readF64Regs(rt.r[2], rt.r[3]), 1);
    abi.retLr();
}

pub fn fixdfsiAbi() callconv(.c) void {
    if (!abi.enter(0x0807C384)) return;
    writeF64Regs(@floatFromInt(@as(i32, @bitCast(rt.r[0]))));
    abi.retLr();
}

pub fn cmpdf2PartsAbi() callconv(.c) void {
    if (!abi.enter(0x0807C4C4)) return;
    const f: f32 = @floatCast(readF64Regs(rt.r[0], rt.r[1]));
    rt.r[0] = @bitCast(f);
    abi.retLr();
}

pub fn eqsf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807CB74)) return;
    rt.r[0] = cmpF32(@bitCast(rt.r[0]), @bitCast(rt.r[1]), 1);
    abi.retLr();
}

pub fn nesf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807CBBC)) return;
    rt.r[0] = cmpF32(@bitCast(rt.r[0]), @bitCast(rt.r[1]), 1);
    abi.retLr();
}

pub fn ltsf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807CC04)) return;
    rt.r[0] = cmpF32(@bitCast(rt.r[0]), @bitCast(rt.r[1]), 0xFFFF_FFFF);
    abi.retLr();
}

pub fn lesf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807CC4C)) return;
    rt.r[0] = cmpF32(@bitCast(rt.r[0]), @bitCast(rt.r[1]), 0xFFFF_FFFF);
    abi.retLr();
}

pub fn gtsf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807CC94)) return;
    rt.r[0] = cmpF32(@bitCast(rt.r[0]), @bitCast(rt.r[1]), 1);
    abi.retLr();
}

pub fn gesf2Abi() callconv(.c) void {
    if (!abi.enter(0x0807CCDC)) return;
    rt.r[0] = cmpF32(@bitCast(rt.r[0]), @bitCast(rt.r[1]), 1);
    abi.retLr();
}

pub fn fixunssfsiAbi() callconv(.c) void {
    if (!abi.enter(0x0807CD24)) return;
    const f: f32 = @floatFromInt(@as(i32, @bitCast(rt.r[0])));
    rt.r[0] = @bitCast(f);
    abi.retLr();
}

pub fn floatunsisfAbi() callconv(.c) void {
    if (!abi.enter(0x0807CE88)) return;
    const a: u64 = (@as(u64, rt.r[1]) << 32) | rt.r[0];
    const b: u64 = (@as(u64, rt.r[3]) << 32) | rt.r[2];
    const prod = a *% b;
    rt.r[0] = @truncate(prod);
    rt.r[1] = @truncate(prod >> 32);
    abi.retLr();
}

pub fn cmpFloatPartsAbi() callconv(.c) void {
    if (!abi.enter(0x0807CF10)) return;
    const fn_ptr = rt.r[0];
    const base = mem.readU32(mem.readU32(0x0807CF44));
    const slot_ptr = base +% (0xA4 << 1);
    var entry = mem.readU32(slot_ptr);
    if (entry == 0) {
        entry = base +% (0xA6 << 1);
        mem.writeU32(slot_ptr, entry);
    }
    if (mem.readU32(entry +% 4) > 0x1F) {
        const saved_lr = rt.r[14];
        rt.r[0] = 0x88;
        _ = abi.call(proc.winFrameTileApplyAbi, 0x0807CF39);
        rt.r[14] = saved_lr;
        const new_entry = rt.r[0];
        if (new_entry == 0) {
            rt.r[0] = 0xFFFF_FFFF;
            abi.retLr();
            return;
        }
        entry = new_entry;
        mem.writeU32(entry +% 4, 0);
        mem.writeU32(entry +% 0, mem.readU32(slot_ptr));
        mem.writeU32(slot_ptr, entry);
    }
    const idx = mem.readU32(entry +% 4);
    mem.writeU32(entry +% 8 +% (idx << 2), fn_ptr);
    mem.writeU32(entry +% 4, idx +% 1);
    rt.r[0] = 0;
    abi.retLr();
}

pub fn callViaR0() callconv(.c) void {
    abi.bxRegLegacy(0x0807B44C, 0);
}

pub fn callViaR1() callconv(.c) void {
    abi.bxRegLegacy(0x0807B450, 1);
}

pub fn callViaR2() callconv(.c) void {
    abi.bxRegLegacy(0x0807B454, 2);
}

pub fn callViaR3() callconv(.c) void {
    abi.bxRegLegacy(0x0807B458, 3);
}

pub fn callViaR4() callconv(.c) void {
    abi.bxRegLegacy(0x0807B45C, 4);
}

pub fn callViaR5() callconv(.c) void {
    abi.bxRegLegacy(0x0807B460, 5);
}

pub fn callViaR6() callconv(.c) void {
    abi.bxRegLegacy(0x0807B464, 6);
}

pub fn callViaR8() callconv(.c) void {
    abi.bxRegLegacy(0x0807B46C, 8);
}

pub fn callViaR12() callconv(.c) void {
    abi.bxRegLegacy(0x0807B47C, 12);
}

pub fn extendsfdf2BodyAbi() callconv(.c) void {
    if (!abi.enter(0x0807C49E)) return;
    abi.fetches(15);
    abi.pushRegs(&.{ 4, 14 });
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
    if (!abi.call(udivmodsi4Abi, 0x0807C4B9)) return;
    abi.fetches(7);
    rt.r[13] +%= 0x14;
    abi.popRegsSeq(&.{4});
    rt.r[3] = abi.popReg();
    rt.r[13] +%= 4;
    rt.r[15] = rt.r[3];
    rt.recompReturn(rt.r[3]);
    return;
}
