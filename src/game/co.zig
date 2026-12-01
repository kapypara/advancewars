//! Lifted Advance Wars Commanding Officer (CO) portraits, palette & data table getters (`0x0801BDDC..0x0801BEE4`).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const bios = @import("bios.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const low_peel_1 = @import("legacy/low_peel_1.zig");
const low_peel_2 = @import("legacy/low_peel_2.zig");
const low_peel_3 = @import("legacy/low_peel_3.zig");
const low_peel_6 = @import("legacy/low_peel_6.zig");
const mem = @import("mem.zig");
const proc = @import("proc.zig");
const sound = @import("sound.zig");
const state = @import("state.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const unit = @import("unit.zig");

/// Normalize campaign/alias CO ID (`0x0B` -> `0x0A`, `0x0801BE04`).
pub inline fn normalizeCoId(co_id: u8) u8 {
    return if (co_id == 0x0B) 0x0A else co_id;
}

/// Remap CO alias `0x0B` to `0x0A` on `u8(r0)` (`0x0801BE04`).
pub fn func_0801BE04() callconv(.c) void {
    if (!abi.enter(0x0801BE04)) return;
    abi.fetches(6);
    const co_id: u8 = @truncate(rt.r[0]);
    const norm = normalizeCoId(co_id);
    abi.setRegNz(&rt.r[0], co_id);
    rt.cpuSub(null, rt.r[0], 0xB, true);
    if (rt.CPU_Z) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], norm);
    }
    abi.fetches(3);
    abi.retLr();
}

/// Native Zig helper setting CO Power meter `funds` on entity slot `slot_idx`.
pub fn setCoMeterNative(slot_idx: u8, val: u32) void {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx);
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "funds"), val);
}

/// Native Zig helper clearing entity `active_flag` on slot `slot_idx`.
pub fn clearCoActiveFlagNative(slot_idx: u8) void {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx);
    mem.writeU8(slot_addr +% @offsetOf(types.UnitEntity, "active_flag"), 0);
}

/// Native Zig helper reading CO Power meter `funds` from entity slot `slot_idx`.
pub fn getCoMeterNative(slot_idx: u8) u32 {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx);
    return mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "funds"));
}

/// Native Zig helper saturating-incrementing `counter25` on entity slot `slot_idx`.
pub fn incrementCoUseCountNative(slot_idx: u8) void {
    const counter_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx) +% @offsetOf(types.UnitEntity, "counter25");
    const prev = mem.readU8(counter_addr);
    if (prev != 0xFF) mem.writeU8(counter_addr, prev +% 1);
}

/// Set `funds` (`+0x20`) on entity slot `u8(r0)` to `r1` (`0x0801BF50`).
pub fn func_0801BF50() callconv(.c) void {
    if (!abi.enter(0x0801BF50)) return;
    if (comptime hal.config.is_native) {
        setCoMeterNative(@truncate(rt.r[0]), rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const slot_addr = mem.entitySlotAddr(entity_base, slot_idx);
    const stride: u32 = @intCast(types.entity_stride);
    rt.r[2] = stride;
    rt.r[3] = entity_base;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[0], rt.r[0], entity_base, true);
    abi.write32(slot_addr +% @offsetOf(types.UnitEntity, "funds"), rt.r[1]);
    abi.retLr();
}

/// Clear `active_flag` (`+0x1E`) on entity slot `u8(r0)` (`0x0801BFE8`).
pub fn func_0801BFE8() callconv(.c) void {
    if (!abi.enter(0x0801BFE8)) return;
    if (comptime hal.config.is_native) {
        clearCoActiveFlagNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(12);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const slot_addr = mem.entitySlotAddr(entity_base, slot_idx);
    const stride: u32 = @intCast(types.entity_stride);
    rt.r[2] = entity_base;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[0], rt.r[0], entity_base, true);
    abi.setRegNz(&rt.r[1], 0);
    abi.write8(slot_addr +% @offsetOf(types.UnitEntity, "active_flag"), 0);
    abi.retLr();
}

/// Read `funds` (`+0x20`) from entity slot `u8(r0)` (`0x0801C000`).
pub fn func_0801C000() callconv(.c) void {
    if (!abi.enter(0x0801C000)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getCoMeterNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const slot_addr = mem.entitySlotAddr(entity_base, slot_idx);
    const stride: u32 = @intCast(types.entity_stride);
    rt.r[1] = stride;
    rt.r[2] = entity_base;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[0], rt.r[0], entity_base, true);
    rt.r[0] = abi.read32(slot_addr +% @offsetOf(types.UnitEntity, "funds"));
    abi.retLr();
}

/// Increment saturated `u8` `counter25` (`+0x25`) on entity slot `u8(r0)` (`0x0801C0E4`).
pub fn func_0801C0E4() callconv(.c) void {
    if (!abi.enter(0x0801C0E4)) return;
    if (comptime hal.config.is_native) {
        incrementCoUseCountNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(15);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const slot_addr = mem.entitySlotAddr(entity_base, slot_idx);
    const stride: u32 = @intCast(types.entity_stride);
    const counter_addr = slot_addr +% @offsetOf(types.UnitEntity, "counter25");
    rt.r[1] = stride;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[0], rt.r[0], entity_base, true);
    rt.r[2] = counter_addr;
    const prev = abi.read8(counter_addr);
    rt.r[1] = prev;
    rt.cpuAdd(&rt.r[0], prev, 0, true);
    rt.cpuSub(null, rt.r[0], 0xFF, true);
    if (!rt.CPU_Z) {
        abi.fetches(4);
        rt.cpuAdd(&rt.r[0], prev, 1, true);
        abi.write8(counter_addr, @truncate(rt.r[0]));
    }
    abi.fetches(3);
    abi.retLr();
}

/// Compute ROM address of large CO portrait tiles (`0x080C_931C + co_id * 0x100 + 0x540`).
pub inline fn coPortraitTilesAddr(co_id: u8) u32 {
    return 0x080C_931C +% (@as(u32, co_id) << 8) +% 0x540;
}

/// Compute ROM address of small CO portrait tiles (`0x080C_931C + co_id * 0x80 + 0x3720`).
pub inline fn coPortraitSmallTilesAddr(co_id: u8) u32 {
    return 0x080C_931C +% (@as(u32, co_id) << 7) +% 0x3720;
}

/// Reset active CO selection cursor `[0x0201_FD1D] = 0` after `0x0801BD84` (`0x0801BDDC`).
pub fn func_0801BDDC() callconv(.c) void {
    if (!abi.enter(0x0801BDDC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_6.func_0801BD84, 0x0801BDE3)) return;
    abi.fetches(7);
    const dst = abi.read32(0x0801BDEC);
    abi.write8(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.popReturn();
}

/// Return ROM pointer to active player's CO large portrait tiles (`0x0801BE10`).
pub fn func_0801BE10() callconv(.c) void {
    if (!abi.enter(0x0801BE10)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(func_0801BE04, 0x0801BE1B)) return;
    abi.fetches(10);
    const res = coPortraitTilesAddr(@truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return ROM pointer to active player's CO small portrait tiles (`0x0801BE30`).
pub fn func_0801BE30() callconv(.c) void {
    if (!abi.enter(0x0801BE30)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(func_0801BE04, 0x0801BE3B)) return;
    abi.fetches(9);
    const res = coPortraitSmallTilesAddr(@truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return ROM pointer to CO tag/overlay data (`0x080B_EDC8 + u8(co) * 0x200`) (`0x0801BEA0`).
pub fn func_0801BEA0() callconv(.c) void {
    if (!abi.enter(0x0801BEA0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(func_0801BE04, 0x0801BEAB)) return;
    abi.fetches(8);
    const co_idx: u8 = @truncate(rt.r[0]);
    const tbl = abi.read32(0x0801BEB8);
    const res = (@as(u32, co_idx) << 9) +% tbl;
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Read `u32` entry from CO subtable `0x0828_57D4[(co * 5 + u8(r1)) * 4]` (`0x0801BEBC`).
pub fn func_0801BEBC() callconv(.c) void {
    if (!abi.enter(0x0801BEBC)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const sub: u32 = @as(u8, @truncate(rt.r[1]));
    rt.r[0] &= 0xFF;
    rt.r[4] = sub;
    rt.updateNz(sub);
    if (!abi.call(func_0801BE04, 0x0801BECD)) return;
    abi.fetches(12);
    const tbl = abi.read32(0x0801BEE0);
    const entry = ((rt.r[0] *% 5) +% sub) << 2;
    rt.r[2] = tbl;
    rt.r[1] = entry +% tbl;
    rt.updateNz(entry);
    rt.r[0] = abi.read32(rt.r[1]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return ROM pointer to CO unit palette (`0x080C_05C8 + u8(co) * 32`) (`0x0801BEE4`).
pub fn func_0801BEE4() callconv(.c) void {
    if (!abi.enter(0x0801BEE4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(func_0801BE04, 0x0801BEEF)) return;
    abi.fetches(8);
    const co_idx: u8 = @truncate(rt.r[0]);
    const tbl = abi.read32(0x0801BEFC);
    const res = (@as(u32, co_idx) << 5) +% tbl;
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn callCoPortrait1BF50(comptime pool_r1_ref: ?u32, comptime const_r1: u32, comptime ret_addr: u32) void {
    abi.fetches(if (const_r1 == @as(u32, @bitCast(@as(i32, -1)))) 9 else 8);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    if (pool_r1_ref) |ref| {
        rt.r[1] = abi.read32(ref);
    } else {
        rt.r[1] = const_r1;
    }
    if (!abi.call(func_0801BF50, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Look up CO table field `+0x0C` (`u16`, stride `292`) for entity `u8(r0)` (`0x0801BE50`).
pub fn func_0801BE50() callconv(.c) void {
    if (!abi.enter(0x0801BE50)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(0x0801BE80);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), @truncate(rt.r[0]));
    rt.r[0] = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    if (!abi.call(func_0801BE04, 0x0801BE69)) return;

    abi.fetches(14);
    const co_idx = rt.r[0] & 0xFF;
    rt.r[0] = abi.read16(rt.r[4] +% (co_idx * 292) +% 0xC);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Apply CO visual sheet preset `0x08038074` for CO `u8(r0)` (`0x08038064`).
pub fn func_08038064() callconv(.c) void {
    if (!abi.enter(0x08038064)) return;
    callCoPortrait1BF50(0x08038074, 0, 0x08038071);
}

/// Reset CO visual sheet (`-1`) for CO `u8(r0)` (`0x08038078`).
pub fn func_08038078() callconv(.c) void {
    if (!abi.enter(0x08038078)) return;
    callCoPortrait1BF50(null, @bitCast(@as(i32, -1)), 0x08038087);
}

/// Clear CO visual sheet (`0`) for CO `u8(r0)` (`0x0803808C`).
pub fn func_0803808C() callconv(.c) void {
    if (!abi.enter(0x0803808C)) return;
    callCoPortrait1BF50(null, 0, 0x08038099);
}

fn popReturnR1Co() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn callAudioC4ThenVoid(comptime next_fn: fn () callconv(.c) void, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0xC4);
    if (!abi.call(sound.func_0803D880, ret1)) return;
    abi.fetches(4);
    if (!abi.call(next_fn, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Trigger CO portrait setup `0x0801B8D4` and clear via `0x0801B9E0([0x0801B8D0], 0)` (`0x0801B8BC`).
pub fn func_0801B8BC() callconv(.c) void {
    if (!abi.enter(0x0801B8BC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!unit.lookupUnitRecordCall(0x0801B8C3)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x0801B8D0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_0801B9E0, 0x0801B8CB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Look up CO table field via `0x0801BE50(u8(r0))` and forward `i16` to `0x0803D890` (`0x0801BE88`).
pub fn func_0801BE88() callconv(.c) void {
    if (!abi.enter(0x0801BE88)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(func_0801BE50, 0x0801BE93)) return;
    abi.fetches(6);
    const s: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], s);
    if (!abi.call(sound.func_0803D890, 0x0801BE9B)) return;
    abi.fetches(4);
    popReturnR1Co();
}

/// Upload `0x200`-byte CO tag tiles `0x0801BEA0(u16(r0))` to `[0x0801BF28] + u16(r1) * 0x20` (`0x0801BF00`).
pub fn func_0801BF00() callconv(.c) void {
    if (!abi.enter(0x0801BF00)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] &= 0xFFFF;
    const dst_idx = rt.r[1] & 0xFFFF;
    rt.updateNz(dst_idx);
    rt.r[4] = dst_idx;
    if (!abi.call(func_0801BEA0, 0x0801BF11)) return;
    abi.fetches(10);
    rt.r[4] = (dst_idx << 5) +% abi.read32(0x0801BF28);
    rt.r[1] = rt.r[4];
    abi.setRegNz(&rt.r[2], 0x200);
    if (!dma.enqueueOrCopyAbiCall(0x0801BF21)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload CO unit palette `0x0801BEE4(u16(r0))` to OBJ palette slot `(u16(r1) + 0x10) << 5` via `0x08011330` (`0x0801BF2C`).
pub fn func_0801BF2C() callconv(.c) void {
    if (!abi.enter(0x0801BF2C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] &= 0xFFFF;
    const pal_idx = rt.r[1] & 0xFFFF;
    rt.updateNz(pal_idx);
    rt.r[4] = pal_idx;
    if (!abi.call(func_0801BEE4, 0x0801BF3D)) return;
    abi.fetches(9);
    rt.r[4] = (((pal_idx +% 0x10) << 21) >> 16);
    rt.r[1] = rt.r[4];
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0801BF4B)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Play SFX `0x23`, set flag via `0x080353A8(1)`, and update CO state `0x0801C150` (`0x0801C19C`).
pub fn func_0801C19C() callconv(.c) void {
    if (!abi.enter(0x0801C19C)) return;
    abi.fetches(6);
    abi.pushLr();
    if (!sound.playSfxCall(0x23, 0x0801C1A5)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(turn.func_080353A8, 0x0801C1AB)) return;
    abi.fetches(4);
    if (!abi.call(unit.func_0801C150, 0x0801C1AF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play SFX `0xC4` and enter CO substate `0x0801C188` (`0x0801C1B4`).
pub fn func_0801C1B4() callconv(.c) void {
    if (!abi.enter(0x0801C1B4)) return;
    callAudioC4ThenVoid(unit.func_0801C188, 0x0801C1BD, 0x0801C1C1);
}

/// Tear down BG layers (`0x08011910`, `0x08011804`) and spawn CO panel proc `[0x0801C924]` (`0x0801C910`).
pub fn func_0801C910() callconv(.c) void {
    if (!abi.enter(0x0801C910)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_3.func_08011910, 0x0801C917)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0801C91B)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0801C924);
    if (!proc.killProcByCallbackCall(0x0801C921)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play SFX `0xC4` and enter CO substate `0x0801C150` (`0x0801C93C`).
pub fn func_0801C93C() callconv(.c) void {
    if (!abi.enter(0x0801C93C)) return;
    callAudioC4ThenVoid(unit.func_0801C150, 0x0801C945, 0x0801C949);
}

/// Unpack both CO screen buffers `[0x0801CA2C]` and `[0x0801CA30]` via `0x0800FC9C` (`0x0801CA18`).
pub fn func_0801CA18() callconv(.c) void {
    if (!abi.enter(0x0801CA18)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0801CA2C);
    if (!abi.call(low_peel_3.func_0800FC9C, 0x0801CA21)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0801CA30);
    if (!abi.call(low_peel_3.func_0800FC9C, 0x0801CA27)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload CO unit palette `0x0801BEE4(u16(r0))` to OBJ palette `(r1 & 0xF) + 0x10` via `0x08011330` (`0x0806C9A0`).
pub fn func_0806C9A0() callconv(.c) void {
    if (!abi.enter(0x0806C9A0)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const pal_slot = rt.r[1] & 0xF;
    rt.r[4] = pal_slot;
    rt.updateNz(pal_slot);
    rt.r[0] &= 0xFFFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(func_0801BEE4, 0x0806C9AF)) return;

    abi.fetches(8);
    const dst = (pal_slot +% 0x10) << 5;
    rt.r[4] = dst;
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0806C9BB)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload `0x200`-byte CO tag tiles `0x0801BEA0(u16(r0))` to masked OBJ VRAM slot (`0x0806CA08`).
pub fn func_0806CA08() callconv(.c) void {
    if (!abi.enter(0x0806CA08)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot = abi.read32(0x0806CA34) & rt.r[1];
    rt.r[4] = slot;
    rt.updateNz(slot);
    rt.r[0] &= 0xFFFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(func_0801BEA0, 0x0806CA17)) return;

    abi.fetches(14);
    const dst = ((slot << 5) | (@as(u32, 0x80) << 9)) +% (@as(u32, 0xC0) << 19);
    rt.r[4] = dst;
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << 2);
    if (!dma.enqueueOrCopyAbiCall(0x0806CA2F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decompress CO graphic `0x0801BEBC(u8(r0), u8(r1))` to `[0x0806CA60] + masked(r2) * 32` (`0x0806CA38`).
pub fn func_0806CA38() callconv(.c) void {
    if (!abi.enter(0x0806CA38)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot = abi.read32(0x0806CA5C) & rt.r[2];
    rt.r[4] = slot;
    rt.r[0] &= 0xFF;
    rt.r[1] &= 0xFF;
    rt.updateNz(rt.r[1]);
    if (!abi.call(func_0801BEBC, 0x0806CA4B)) return;

    abi.fetches(8);
    const dst = (slot << 5) +% abi.read32(0x0806CA60);
    rt.r[4] = dst;
    rt.r[1] = dst;
    if (!dma.copyVramCheckedCall(0x0806CA57)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// LZ77-decompress CO asset `[0x0806CD4C][r0 * 36]` to tile `r1` and upload palette `0x0801BEE4` to `r2` (`0x0806CD10`).
pub fn func_0806CD10() callconv(.c) void {
    if (!abi.enter(0x0806CD10)) return;
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const co_id = rt.r[0];
    const pal_slot = rt.r[2];
    rt.r[4] = co_id;
    rt.r[5] = pal_slot;
    const tbl = abi.read32(0x0806CD4C);
    rt.r[0] = abi.read32((co_id *% 36) +% tbl);
    rt.r[1] = (rt.r[1] << 5) +% (@as(u32, 0xC0) << 19);
    abi.setRegNz(&rt.r[2], @as(u32, 0xC0) << 19);
    if (!hw.syncDisplayRegCall(0x0806CD2F)) return;

    abi.fetches(7);
    const co_u16 = co_id & 0xFFFF;
    rt.r[4] = co_u16;
    abi.copyRegFlags(&rt.r[0], co_u16);
    if (!abi.call(func_0801BEE4, 0x0806CD39)) return;

    abi.fetches(8);
    const pal_off = (pal_slot << 21) >> 16;
    rt.r[5] = pal_off;
    rt.updateNz(pal_off);
    abi.copyRegFlags(&rt.r[1], pal_off);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0806CD45)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Load CO icon `0x08051E58(u16(r0))` and LZ77-decompress to VRAM tile `r1` via `0x0800FE18` (`0x0806CE84`).
pub fn func_0806CE84() callconv(.c) void {
    if (!abi.enter(0x0806CE84)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tile_idx = rt.r[1];
    rt.r[4] = tile_idx;
    rt.r[0] &= 0xFFFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(low_peel_2.func_08051E58, 0x0806CE91)) return;

    abi.fetches(9);
    const dst = (tile_idx << 5) +% (@as(u32, 0xC0) << 19);
    rt.r[4] = dst;
    rt.r[1] = dst;
    if (!hw.syncDisplayRegCall(0x0806CE9F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA UI graphic `[0x0801C5A0]` into BG char bank `[0x0801C5A4]`, fill frame `0x08010C18`, upload palette `0x100`, flush BG (`0x0801C55C`).
pub fn func_0801C55C() callconv(.c) void {
    if (!abi.enter(0x0801C55C)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;

    const char_bank = ((abi.read32(abi.read32(0x0801C5A4)) << 28) >> 30) << 14;
    rt.r[0] = abi.read32(0x0801C5A0);
    rt.r[1] = char_bank +% abi.read32(0x0801C5A8);
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << 4);
    if (!dma.enqueueOrCopyAbiCall(0x0801C579)) return;

    abi.fetches(10);
    abi.write32(rt.r[13], abi.read32(0x0801C5B4));
    rt.r[0] = abi.read32(0x0801C5AC);
    rt.r[1] = abi.read32(0x0801C5B0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x0801C589)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0801C5B8);
    abi.setRegNz(&rt.r[1], @as(u32, 0x80) << 1);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0801C595)) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0801C599)) return;

    abi.fetches(5);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decompress CO panel graphics (`0x0800FE24`) and upload CO palette (`0x08011330`) (`0x0803BC48`).
pub fn func_0803BC48() callconv(.c) void {
    if (!abi.enter(0x0803BC48)) return;
    abi.fetches(28);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const co_idx = rt.r[0] & 0xFF;
    const pal_idx = rt.r[1] & 0xFF;
    const tile_idx = rt.r[2] & 0xFFFF;
    const pal_slot = rt.r[3] & 0xFFFF;
    abi.write32(abi.read32(0x0803BCAC), 0);
    const vram_base = abi.read32(0x0803BCB4);
    rt.r[0] = abi.read32(abi.read32(0x0803BCB0) +% (co_idx << 2));
    rt.r[1] = (tile_idx << 5) +% vram_base;
    if (!dma.copyVramCheckedCall(0x0803BC7D)) return;

    abi.fetches(13);
    rt.r[0] = (pal_idx << 5) +% abi.read32(0x0803BCB8);
    abi.setRegNz(&rt.r[1], ((pal_slot +% 0x10) << 21) >> 16);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0803BC93)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(0x0803BCBC);
    rt.r[1] = ((tile_idx +% 0x80) << 5) +% vram_base;
    if (!dma.copyVramCheckedCall(0x0803BCA1)) return;

    abi.fetches(7);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Compute CO Power charge threshold (`i32`) for `army_slot` scaled by repeat uses.
pub fn getCoPowerCostNative(army_slot: u8) i32 {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const uses_raw = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "counter25"));
    const uses_i8: i8 = @bitCast(uses_raw);
    const scale: u32 = if (uses_i8 <= 9) types.CoPower.costScalePct(uses_raw) else 0xC8;
    const co_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    const base_cost = mem.readU32(types.CoPower.entryAddr(co_id) +% types.CoPower.base_cost_off);
    return @divTrunc(@as(i32, @bitCast(base_cost *% scale)), 100);
}

/// Return `1` if `army_slot` has charged enough CO Power funds (`0x0801C07C`).
pub fn isCoPowerReadyNative(army_slot: u8) u8 {
    const cur: i32 = @bitCast(getCoMeterNative(army_slot));
    return if (cur >= getCoPowerCostNative(army_slot)) 1 else 0;
}

/// Add `amount` to `army_slot` CO Power meter (`+0x20`), clamped to current CO Power cost (`0x0801BF68`).
pub fn addCoPowerMeterNative(army_slot: u8, amount: i32) void {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off) == 0) return;
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    if (mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "active_flag")) != 0) return;
    const cur: i32 = @bitCast(mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "funds")));
    if (cur < 0) return;
    const cost = getCoPowerCostNative(army_slot);
    const sum = cur +% amount;
    const clamped: i32 = if (sum <= cost) sum else cost;
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "funds"), @bitCast(clamped));
}

/// Add `r1` to army `u8(r0)` CO Power meter, clamped to CO Power cost (`0x0801BF68`).
pub fn addCoPowerMeter() callconv(.c) void {
    if (!abi.enter(0x0801BF68)) return;
    if (comptime hal.config.is_native) {
        addCoPowerMeterNative(@truncate(rt.r[0]), @bitCast(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(12);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const amount: i32 = @bitCast(rt.r[1]);
    const army: u8 = @truncate(rt.r[0]);
    rt.r[8] = rt.r[1];
    rt.r[6] = army;
    const powers_on = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off);
    rt.r[0] = powers_on;
    rt.cpuSub(null, powers_on, 0, true);
    if (powers_on != 0) {
        abi.fetches(5);
        rt.r[0] = army;
        if (!abi.call(state.func_0801BFD0, 0x0801BF83)) return;
        abi.fetches(5);
        const active_masked = (rt.r[0] << 16) >> 16;
        rt.r[0] = rt.r[0] << 16;
        rt.cpuSub(null, active_masked, 0, true);
        if (active_masked == 0) {
            abi.fetches(11);
            const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army);
            const cur: i32 = @bitCast(mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "funds")));
            rt.r[4] = @bitCast(cur);
            rt.r[5] = @as(u32, army) *% @as(u32, types.entity_stride);
            rt.r[7] = types.addr.entity_table_ptr;
            rt.cpuSub(null, @bitCast(cur), 0, true);
            if (cur >= 0) {
                abi.fetches(6);
                rt.r[4] = @bitCast(cur +% amount);
                rt.r[0] = army;
                if (!abi.call(getCoPowerCost, 0x0801BFA3)) return;
                abi.fetches(4);
                const cost: i32 = @bitCast(rt.r[0]);
                const sum: i32 = cur +% amount;
                rt.cpuSub(null, @bitCast(sum), @bitCast(cost), true);
                if (sum > cost) {
                    abi.fetches(5);
                    rt.r[0] = army;
                    if (!abi.call(getCoPowerCost, 0x0801BFAD)) return;
                } else {
                    abi.fetches(6);
                    abi.setRegNz(&rt.r[0], @bitCast(sum));
                }
                abi.fetches(8);
                rt.r[1] = slot_addr;
                abi.write32(slot_addr +% @offsetOf(types.UnitEntity, "funds"), rt.r[0]);
            }
        }
    }
    abi.fetches(7);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Mark CO Power as used for `army_slot` if not yet used and gauge is full (`0x0801C0A4`).
pub fn tryActivateCoPowerNative(army_slot: u8) u8 {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    if (mem.readU8(slot_addr +% types.UnitEntity.co_power_used_off) != 0) return 0;
    if (isCoPowerReadyNative(army_slot) == 0) return 0;
    mem.writeU8(slot_addr +% types.UnitEntity.co_power_used_off, 1);
    return 1;
}

/// Mark CO Power as used (`+0x24 = 1`) for army `u8(r0)` if eligible and ready (`0x0801C0A4`).
pub fn tryActivateCoPower() callconv(.c) void {
    if (!abi.enter(0x0801C0A4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = tryActivateCoPowerNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(15);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const army: u8 = @truncate(rt.r[0]);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army);
    const used = mem.readU8(slot_addr +% types.UnitEntity.co_power_used_off);
    rt.r[2] = army;
    rt.r[4] = @as(u32, army) *% @as(u32, types.entity_stride);
    rt.r[5] = types.addr.entity_table_ptr;
    rt.r[0] = used;
    rt.cpuSub(null, used, 0, true);
    var res: u32 = 0;
    if (used == 0) {
        abi.fetches(5);
        rt.r[0] = army;
        if (!abi.call(isCoPowerReady, 0x0801C0C5)) return;
        abi.fetches(5);
        const ready = @as(u8, @truncate(rt.r[0]));
        rt.cpuSub(null, ready, 0, true);
        if (ready != 0) {
            abi.fetches(9);
            abi.write8(slot_addr +% types.UnitEntity.co_power_used_off, 1);
            rt.r[1] = 1;
            res = 1;
        } else {
            abi.fetches(3);
        }
    } else {
        abi.fetches(3);
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

/// Temporarily grant max army funds, heal `unit_ptr` by CO Power heal formula, then restore funds (`0x0801C264`).
pub fn applyCoPowerHealUnitNative(unit_ptr: u32) void {
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const saved_gold = mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"));
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"), types.max_army_funds);

    const unit_type = mem.readU8(unit_ptr);
    const unit_mod = @as(i8, @bitCast(mem.readU8(unitModifierPtrNative(active_army, unit_type) +% 0x04)));
    const off = armyCoTableOffsetNative(active_army);
    const co_heal: i32 = mem.readU8(types.addr.co_data_table +% off.co_off +% off.active_off +% types.CoPower.heal_bonus_off);
    const heal_steps: u16 = @truncate(@as(u32, @bitCast(@as(i32, unit_mod) +% co_heal +% 2)));
    _ = unit.repairUnitHpNative(unit_ptr, heal_steps, 0);

    const end_army = mem.readU16(types.addr.active_cursor_state);
    const end_slot = mem.entitySlotAddr(mem.entityTableBase(), end_army);
    mem.writeU32(end_slot +% @offsetOf(types.UnitEntity, "gold"), saved_gold);
}

/// Apply CO Power heal step formula to unit `r0` while temporarily shielding army gold (`0x0801C264`).
pub fn applyCoPowerHealUnit() callconv(.c) void {
    if (!abi.enter(0x0801C264)) return;
    if (comptime hal.config.is_native) {
        applyCoPowerHealUnitNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(37);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    const unit_ptr = rt.r[0];
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const saved_gold = mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"));
    abi.write32(slot_addr +% @offsetOf(types.UnitEntity, "gold"), types.max_army_funds);

    const unit_type = mem.readU8(unit_ptr);
    const unit_mod: i32 = @as(i8, @bitCast(mem.readU8(unitModifierPtrNative(active_army, unit_type) +% 0x04)));
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    abi.fetches(if (co_enabled) @as(u32, 32) else 22);
    const off = armyCoTableOffsetNative(active_army);
    const co_heal: i32 = mem.readU8(types.addr.co_data_table +% off.co_off +% off.active_off +% types.CoPower.heal_bonus_off);
    const heal_steps: u32 = @bitCast(@as(i32, (@as(i16, @truncate(unit_mod +% co_heal +% 2)))));
    rt.r[0] = unit_ptr;
    rt.r[1] = heal_steps;
    rt.r[2] = 0;
    rt.r[8] = types.addr.battle_ui_state;
    rt.r[9] = saved_gold;
    rt.r[12] = unit_ptr;
    if (!abi.call(unit.repairUnitHp, 0x0801C327)) return;

    abi.fetches(17);
    const end_army = mem.readU16(types.addr.active_cursor_state);
    const end_slot = mem.entitySlotAddr(mem.entityTableBase(), end_army);
    abi.write32(end_slot +% @offsetOf(types.UnitEntity, "gold"), saved_gold);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Return current CO Power charge threshold in `r0` for army `i8(r0)`, scaled by repeat-use factor (`0x0801C018`).
pub fn getCoPowerCost() callconv(.c) void {
    if (!abi.enter(0x0801C018)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(4);
    const army: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    const army_u: u32 = @bitCast(army);
    rt.r[0] = army_u;
    if (!abi.call(state.func_0801C108, 0x0801C025)) return;
    abi.fetches(6);
    const uses_first: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    var scale: u32 = types.CoPower.costScalePct(0);
    if (uses_first <= 9) {
        abi.fetches(5);
        rt.r[0] = army_u;
        if (!abi.call(state.func_0801C108, 0x0801C037)) return;
        abi.fetches(11);
        const uses: u8 = @truncate(rt.r[0]);
        scale = types.CoPower.costScalePct(uses);
    } else {
        abi.fetches(4);
        scale = 0xC8;
    }
    abi.fetches(21);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_u);
    const co_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    const base_cost = mem.readU32(types.CoPower.entryAddr(co_id) +% types.CoPower.base_cost_off);
    rt.r[2] = types.addr.co_data_table +% 8;
    rt.r[3] = scale;
    abi.setRegNz(&rt.r[0], base_cost *% scale);
    abi.setRegNz(&rt.r[1], 0x64);
    if (!bios.divSwiCall(0x0801C06F)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` in `r0` if army `u8(r0)` has charged enough funds/stars for CO Power (`0x0801C07C`).
pub fn isCoPowerReady() callconv(.c) void {
    if (!abi.enter(0x0801C07C)) return;
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const army = rt.r[0] & 0xFF;
    rt.r[0] = army;
    if (!abi.call(func_0801C000, 0x0801C08B)) return;
    abi.fetches(6);
    const current_meter = rt.r[0];
    rt.r[0] = army;
    if (!abi.call(getCoPowerCost, 0x0801C093)) return;
    abi.fetches(4);
    const cost = rt.r[0];
    rt.cpuSub(null, current_meter, cost, true);
    const ready: u32 = if (rt.CPU_N == rt.CPU_V) 1 else 0;
    abi.fetches(if (ready == 1) @as(u32, 3) else 4);
    abi.setRegNz(&rt.r[0], ready);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}


/// Compute CO descriptor byte offset and CO-Power active offset for `army_slot`.
pub fn armyCoTableOffsetNative(army_slot: u16) struct { co_off: u32, active_off: u32 } {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const active: u32 = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "active_flag"));
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    return .{
        .co_off = types.CoPower.coOffset(co_id, co_enabled),
        .active_off = active *% types.CoPower.power_active_stride,
    };
}

/// Return ROM address of the CO per-unit modifier struct for `(army_slot, unit_type)`.
pub fn unitModifierPtrNative(army_slot: u16, unit_type: u8) u32 {
    const off = armyCoTableOffsetNative(army_slot);
    const entry_ptr = types.addr.co_data_table +% types.CoPower.unit_mod_table_off +%
        (@as(u32, unit_type) << 2) +% off.active_off +% off.co_off;
    return mem.readU32(entry_ptr);
}

/// Compute CO-modified terrain defense stars (`0` for air units, capped at `50`) for `(army_slot, terrain_id, unit_type)`.
pub fn getTerrainDefenseStarsNative(army_slot: u16, terrain_id: i8, unit_type: u8) i8 {
    if (mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.move_domain_off) == 0x10) {
        return 0;
    }
    const terrain_entry = types.addr.terrain_stats_table +%
        @as(u32, @bitCast(@as(i32, terrain_id) *% @as(i32, types.terrain_stats_stride)));
    const base: i32 = @as(i8, @bitCast(mem.readU8(terrain_entry +% types.terrain_defense_stars_off)));
    const co_bonus: i32 = mem.readU8(unitModifierPtrNative(army_slot, unit_type) +% types.CoPower.mod_defense_stars_off);
    const total = base + co_bonus;
    if (total > 49) return 50;
    return @as(i8, @bitCast(@as(u8, @truncate(@as(u32, @bitCast(total))))));
}

fn coEffectiveMaxRangeNative(unit_ptr: u32, unit_type: u8, base_max_range: u8) i32 {
    if (base_max_range <= 1) return base_max_range;
    const unit_list_base = mem.readU32(types.addr.unit_list_ptr);
    const army_slot: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(unit_ptr -% unit_list_base));
    const mod_ptr = unitModifierPtrNative(army_slot, unit_type);
    const range_mod: i8 = @bitCast(mem.readU8(mod_ptr +% types.CoPower.mod_range_bonus_off));
    return @as(i32, base_max_range) + @as(i32, range_mod);
}

/// Return CO-adjusted maximum attack range for `unit_ptr`.
pub fn effectiveMaxRangeNative(unit_ptr: u32) i32 {
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    return coEffectiveMaxRangeNative(unit_ptr, unit_type, mem.readU8(stats +% types.UnitStats.max_range_off));
}

/// Return true if `unit_ptr` can perform a direct-fire attack considering CO range modifiers and ammo.
pub fn canDirectUnitFireNative(unit_ptr: u32) bool {
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    if (mem.readU8(stats +% types.UnitStats.has_secondary_weapon_off) == 1) return true;
    const eff_range = coEffectiveMaxRangeNative(unit_ptr, unit_type, mem.readU8(stats +% types.UnitStats.max_range_off));
    if (eff_range > 1) return false;
    return types.UnitRecord.hasPrimaryAmmo(mem.readU16(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags")));
}

/// Return true if `unit_ptr` can perform an indirect-fire attack considering CO range modifiers and ammo.
pub fn canIndirectUnitFireNative(unit_ptr: u32) bool {
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    const eff_range = coEffectiveMaxRangeNative(unit_ptr, unit_type, mem.readU8(stats +% types.UnitStats.max_range_off));
    if (eff_range == 1) return false;
    return types.UnitRecord.hasPrimaryAmmo(mem.readU16(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags")));
}

/// Return CO-modified terrain defense stars (`r0=army_slot, r1=terrain_id, r2=unit_type`, `0x08022A58`).
pub fn getTerrainDefenseStars() callconv(.c) void {
    if (!abi.enter(0x08022A58)) return;
    if (comptime hal.config.is_native) {
        const res = getTerrainDefenseStarsNative(
            @truncate(rt.r[0]),
            @as(i8, @bitCast(@as(u8, @truncate(rt.r[1])))),
            @truncate(rt.r[2]),
        );
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    abi.fetches(22);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    const army_slot: u16 = @truncate(rt.r[0]);
    const terrain_raw: u8 = @truncate(rt.r[1]);
    const unit_type: u8 = @truncate(rt.r[2]);
    const domain = mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.move_domain_off);
    rt.cpuSub(null, domain, 0x10, true);
    if (domain == 0x10) {
        abi.fetches(4);
        rt.r[1] = types.addr.unit_stats_table;
        rt.r[2] = unit_type;
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(42);
        const terrain_i8: i8 = @bitCast(terrain_raw);
        const terrain_entry = types.addr.terrain_stats_table +%
            @as(u32, @bitCast(@as(i32, terrain_i8) *% @as(i32, types.terrain_stats_stride)));
        const base_stars: i32 = @as(i8, @bitCast(mem.readU8(terrain_entry +% types.terrain_defense_stars_off)));
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        abi.fetches(if (co_enabled) @as(u32, 10) else 5);
        const mod_ptr = unitModifierPtrNative(army_slot, unit_type);
        const co_bonus: i32 = mem.readU8(mod_ptr +% types.CoPower.mod_defense_stars_off);
        const raw_sum: u32 = @as(u32, @intCast(co_bonus)) +% @as(u32, @bitCast(base_stars));
        rt.cpuSub(null, raw_sum, 0x31, true);
        if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x32);
        } else {
            abi.fetches(35);
            abi.fetches(if (co_enabled) @as(u32, 10) else 5);
            const sum_i8: i8 = @bitCast(@as(u8, @truncate(raw_sum)));
            const off = armyCoTableOffsetNative(army_slot);
            rt.r[2] = (@as(u32, unit_type) << 2) +% off.active_off;
            rt.r[3] = mem.readU8(terrain_entry +% types.terrain_defense_stars_off);
            rt.r[12] = @bitCast(base_stars);
            abi.setRegNz(&rt.r[0], @bitCast(@as(i32, sum_i8)));
        }
    }
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.fetches(9);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

fn coFireCheckAbi(comptime is_direct: bool) void {
    abi.fetches(13);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const unit_ptr = rt.r[0];
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    if (is_direct and mem.readU8(stats +% types.UnitStats.has_secondary_weapon_off) == 1) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], 1);
        abi.fetches(5);
        rt.r[4] = abi.popReg();
        rt.r[5] = abi.popReg();
        rt.r[6] = abi.popReg();
        abi.popReturnR1();
        return;
    }
    abi.fetches(5);
    const base_max = mem.readU8(stats +% types.UnitStats.max_range_off);
    var eff_range: i32 = base_max;
    if (base_max > 1) {
        abi.fetches(32);
        const unit_list_base = mem.readU32(types.addr.unit_list_ptr);
        const army_slot: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(unit_ptr -% unit_list_base));
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        abi.fetches(if (co_enabled) @as(u32, 9) else 4);
        abi.fetches(12);
        const mod_ptr = unitModifierPtrNative(army_slot, unit_type);
        const range_mod: i8 = @bitCast(mem.readU8(mod_ptr +% types.CoPower.mod_range_bonus_off));
        eff_range = @as(i32, base_max) + @as(i32, range_mod);
    } else {
        abi.fetches(3);
    }
    abi.fetches(4);
    const eff_u: u32 = @bitCast(eff_range);
    rt.cpuSub(null, eff_u, 1, true);
    const need_ammo = if (is_direct) !(!rt.CPU_Z and rt.CPU_N == rt.CPU_V) else rt.CPU_Z == false;
    var res: u32 = 0;
    if (need_ammo) {
        abi.fetches(8);
        const hp_state = mem.readU16(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags"));
        const masked = hp_state & 0x0780;
        rt.r[2] = base_max;
        rt.r[3] = 0x0780;
        rt.cpuSub(null, masked, 0, true);
        if (masked != 0) {
            abi.fetches(3);
            res = 1;
        } else {
            abi.fetches(4);
        }
    } else {
        abi.fetches(4);
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` in `r0` if unit `r0` can direct-fire (`0x08025714`).
pub fn canDirectUnitFire() callconv(.c) void {
    if (!abi.enter(0x08025714)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canDirectUnitFireNative(rt.r[0]));
        abi.retLr();
        return;
    }
    coFireCheckAbi(true);
}

/// Return `1` in `r0` if unit `r0` can indirect-fire (`0x080257C8`).
pub fn canIndirectUnitFire() callconv(.c) void {
    if (!abi.enter(0x080257C8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canIndirectUnitFireNative(rt.r[0]));
        abi.retLr();
        return;
    }
    coFireCheckAbi(false);
}

test "CO portrait ROM stride helpers align with GBA tables" {
    try std.testing.expectEqual(@as(u8, 0x0A), normalizeCoId(0x0B));
    try std.testing.expectEqual(@as(u8, 0x00), normalizeCoId(0x00));
    try std.testing.expectEqual(@as(u8, 0x0C), normalizeCoId(0x0C));
    try std.testing.expectEqual(@as(u32, 0x080C_985C), coPortraitTilesAddr(0));
    try std.testing.expectEqual(@as(u32, 0x080C_995C), coPortraitTilesAddr(1));
    try std.testing.expectEqual(@as(u32, 0x080C_CA3C), coPortraitSmallTilesAddr(0));
    try std.testing.expectEqual(@as(u32, 0x080C_CABC), coPortraitSmallTilesAddr(1));
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(unitModifierPtrNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(@TypeOf(getTerrainDefenseStarsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(getTerrainDefenseStarsNative)).@"fn".return_type.? == i8);
    try std.testing.expect(@typeInfo(@TypeOf(canDirectUnitFireNative)).@"fn".return_type.? == bool);
    try std.testing.expect(@typeInfo(@TypeOf(canIndirectUnitFireNative)).@"fn".return_type.? == bool);
    try std.testing.expect(@TypeOf(getCoPowerCostNative) == fn (u8) i32);
    try std.testing.expect(@TypeOf(isCoPowerReadyNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(addCoPowerMeterNative) == fn (u8, i32) void);
    try std.testing.expect(@TypeOf(tryActivateCoPowerNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(applyCoPowerHealUnitNative) == fn (u32) void);
}
