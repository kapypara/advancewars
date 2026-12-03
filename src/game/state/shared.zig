//! Lifted Advance Wars battle/menu/entity state helpers (`0x0300_4310`, `0x0201_AB34`, etc.).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const clusters_low = @import("../legacy/clusters_low.zig");
const clusters_low_2 = @import("../legacy/clusters_low_2.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("../legacy/low_peel_1.zig");
const low_peel_10 = @import("../legacy/low_peel_10.zig");
const low_peel_11 = @import("../legacy/low_peel_11.zig");
const low_peel_14 = @import("../legacy/low_peel_14.zig");
const low_peel_19 = @import("../legacy/low_peel_19.zig");
const low_peel_2 = @import("../legacy/low_peel_2.zig");
const low_peel_3 = @import("../legacy/low_peel_3.zig");
const low_peel_4 = @import("../legacy/low_peel_4.zig");
const low_peel_6 = @import("../legacy/low_peel_6.zig");
const low_peel_8 = @import("../legacy/low_peel_8.zig");
const low_peel_9 = @import("../legacy/low_peel_9.zig");
const main_loop = @import("../main_loop.zig");
const map = @import("../map.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const tail_low = @import("../legacy/tail_low.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

/// Byte offset stride for entries in the battle entity/unit info table at `*[0x0828_2CBC]`.
pub const entity_stride: u32 = 0x68;

/// Compute byte address for field `field_off` in battle entity slot `slot_idx`.
pub inline fn entityFieldAddr(table_base: u32, slot_idx: u8, field_off: u32) u32 {
    return table_base +% (@as(u32, slot_idx) *% entity_stride) +% field_off;
}

pub fn writeByteAtPoolPtr(comptime fetches_n: u32, comptime pool_ref: u32, comptime off: u32, comptime val: u8) void {
    abi.fetches(fetches_n);
    const base = abi.read32(pool_ref);
    if (off == 0) {
        abi.write8(base, val);
        rt.r[1] = base;
        abi.setRegNz(&rt.r[0], val);
    } else {
        const dst = base +% off;
        abi.write8(dst, val);
        rt.r[0] = dst;
        abi.setRegNz(&rt.r[1], val);
    }
    abi.retLr();
}

pub fn writeBattleUiField6(comptime pool_ref: u32, comptime val: u8) void {
    abi.fetches(6);
    const base = abi.read32(pool_ref);
    abi.write8(base +% 6, val);
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], val);
    abi.retLr();
}

pub fn writeWordOneAtPool(comptime pool_ref: u32) void {
    abi.fetches(6);
    const dst = abi.read32(pool_ref);
    abi.write32(dst, 1);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

pub fn addBattleUiCounter(comptime pool_ref: u32, comptime delta: u8) void {
    abi.fetches(7);
    const base = abi.read32(pool_ref);
    const updated: u32 = abi.read8(base +% 2) +% delta;
    abi.write8(base +% 2, @truncate(updated));
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], updated);
    abi.retLr();
}

pub fn addBattleUiCounterFromTable(comptime pool_ref: u32, comptime table_ref: u32) void {
    abi.fetches(13);
    const base = abi.read32(pool_ref);
    const table = abi.read32(table_ref);
    const idx = abi.read8(base +% 0x3E);
    const delta = abi.read8(table +% idx);
    const cur = abi.read8(base +% 2);
    const sum: u32 = @as(u32, cur) +% delta;
    abi.write8(base +% 2, @truncate(sum));
    rt.r[0] = base;
    rt.r[2] = cur;
    abi.setRegNz(&rt.r[1], sum);
    abi.retLr();
}


pub fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}

pub fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

pub fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

// ---------------------------------------------------------------------------
// 9I.4 (B1) — Link / SIO IRQ, Session State & Ring-Buffer Sync (0x08030010..0x08031870)
// ---------------------------------------------------------------------------

