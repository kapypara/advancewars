//! Lifted Advance Wars battle/menu/entity state helpers (`0x0300_4310`, `0x0201_AB34`, etc.).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const battle = @import("battle.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const clusters_low = @import("legacy/clusters_low.zig");
const clusters_low_2 = @import("legacy/clusters_low_2.zig");
const co = @import("co.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const low_peel_1 = @import("legacy/low_peel_1.zig");
const low_peel_10 = @import("legacy/low_peel_10.zig");
const low_peel_11 = @import("legacy/low_peel_11.zig");
const low_peel_14 = @import("legacy/low_peel_14.zig");
const low_peel_19 = @import("legacy/low_peel_19.zig");
const low_peel_2 = @import("legacy/low_peel_2.zig");
const low_peel_3 = @import("legacy/low_peel_3.zig");
const low_peel_4 = @import("legacy/low_peel_4.zig");
const low_peel_6 = @import("legacy/low_peel_6.zig");
const low_peel_8 = @import("legacy/low_peel_8.zig");
const low_peel_9 = @import("legacy/low_peel_9.zig");
const main_loop = @import("main_loop.zig");
const map = @import("map.zig");
const mem = @import("mem.zig");
const pathfinding = @import("pathfinding.zig");
const proc = @import("proc.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const tail_low = @import("legacy/tail_low.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const unit = @import("unit.zig");

/// Byte offset stride for entries in the battle entity/unit info table at `*[0x0828_2CBC]`.
pub const entity_stride: u32 = 0x68;

/// Compute byte address for field `field_off` in battle entity slot `slot_idx`.
pub inline fn entityFieldAddr(table_base: u32, slot_idx: u8, field_off: u32) u32 {
    return table_base +% (@as(u32, slot_idx) *% entity_stride) +% field_off;
}

fn writeByteAtPoolPtr(comptime fetches_n: u32, comptime pool_ref: u32, comptime off: u32, comptime val: u8) void {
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

fn writeBattleUiField6(comptime pool_ref: u32, comptime val: u8) void {
    abi.fetches(6);
    const base = abi.read32(pool_ref);
    abi.write8(base +% 6, val);
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], val);
    abi.retLr();
}

fn writeWordOneAtPool(comptime pool_ref: u32) void {
    abi.fetches(6);
    const dst = abi.read32(pool_ref);
    abi.write32(dst, 1);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

fn addBattleUiCounter(comptime pool_ref: u32, comptime delta: u8) void {
    abi.fetches(7);
    const base = abi.read32(pool_ref);
    const updated: u32 = abi.read8(base +% 2) +% delta;
    abi.write8(base +% 2, @truncate(updated));
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], updated);
    abi.retLr();
}

fn addBattleUiCounterFromTable(comptime pool_ref: u32, comptime table_ref: u32) void {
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

/// Set `[0x0300_4280] = 0xFF` and `[0x0300_3580] = u8(r0)` (`0x08018AAC`).
pub fn func_08018AAC() callconv(.c) void {
    if (!abi.enter(0x08018AAC)) return;
    abi.fetches(8);
    const guard_addr = abi.read32(0x08018AB8);
    const sel_addr = abi.read32(0x08018ABC);
    abi.write8(guard_addr, 0xFF);
    abi.write8(sel_addr, @truncate(rt.r[0]));
    rt.r[2] = guard_addr;
    abi.setRegNz(&rt.r[1], 0xFF);
    rt.r[1] = sel_addr;
    abi.retLr();
}

/// Clear `[0x0300_4310 + 0x06] = 0` (`0x08018C60`).
pub fn func_08018C60() callconv(.c) void {
    if (!abi.enter(0x08018C60)) return;
    writeBattleUiField6(0x08018C68, 0);
}

/// Set `[0x0300_4310 + 0x06] = 1` (`0x08018C6C`).
pub fn func_08018C6C() callconv(.c) void {
    if (!abi.enter(0x08018C6C)) return;
    writeBattleUiField6(0x08018C74, 1);
}

/// Clear `[0x0300_31F8] = 0` (`0x08018C9C`).
pub fn func_08018C9C() callconv(.c) void {
    if (!abi.enter(0x08018C9C)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08018CA4);
    abi.write32(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Constant false/zero predicate returning `0` (`0x08019248`).
pub fn func_08019248() callconv(.c) void {
    if (!abi.enter(0x08019248)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Point `[0x0300_31FC]` at `0x0300_3240` (`0x08019A0C`).
pub fn func_08019A0C() callconv(.c) void {
    if (!abi.enter(0x08019A0C)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08019A14);
    const val = abi.read32(0x08019A18);
    abi.write32(dst, val);
    rt.r[1] = dst;
    rt.r[0] = val;
    abi.retLr();
}

/// Read byte `+0x25` of entity slot `u8(r0)` (`*(0x0828_2CBC)`) (`0x0801C108`).
pub fn func_0801C108() callconv(.c) void {
    if (!abi.enter(0x0801C108)) return;
    abi.fetches(12);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const table_base = abi.read32(abi.read32(0x0801C11C));
    rt.r[2] = table_base;
    rt.r[1] = entity_stride;
    rt.r[0] = abi.read8(entityFieldAddr(table_base, slot_idx, 0x25));
    abi.retLr();
}

/// Clear bit 0 of `[r0 + 0x01]` byte (`0x0801C34C`).
pub fn func_0801C34C() callconv(.c) void {
    if (!abi.enter(0x0801C34C)) return;
    abi.fetches(7);
    const prev = abi.read8(rt.r[0] +% 1);
    const cleared: u32 = prev & 0xFE;
    abi.write8(rt.r[0] +% 1, @truncate(cleared));
    rt.r[2] = prev;
    abi.setRegNz(&rt.r[1], cleared);
    abi.retLr();
}

/// State helper no-op preserving registers (`0x0801C358`).
pub fn func_0801C358() callconv(.c) void {
    if (!abi.enter(0x0801C358)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Increment `[0x0300_4310 + 0x02]` by `1` (`0x08022888`).
pub fn func_08022888() callconv(.c) void {
    if (!abi.enter(0x08022888)) return;
    addBattleUiCounter(0x08022894, 1);
}

/// Increment `[0x0300_4310 + 0x02]` by `5` (`0x080228DC`).
pub fn func_080228DC() callconv(.c) void {
    if (!abi.enter(0x080228DC)) return;
    addBattleUiCounter(0x080228E8, 5);
}

/// Add table `[0x0828_9DB8][state.0x3E]` to `state.0x02` (`0x080228EC`).
pub fn func_080228EC() callconv(.c) void {
    if (!abi.enter(0x080228EC)) return;
    addBattleUiCounterFromTable(0x08022904, 0x08022908);
}

/// Add table `[0x0828_9DBD][state.0x3E]` to `state.0x02` (`0x0802290C`).
pub fn func_0802290C() callconv(.c) void {
    if (!abi.enter(0x0802290C)) return;
    addBattleUiCounterFromTable(0x08022924, 0x08022928);
}

/// Initialize default 4-entry player order `[0, 1, 2, 3]` at `0x0300_4310 + 0x43..0x46` (`0x08024EC4`).
pub fn func_08024EC4() callconv(.c) void {
    if (!abi.enter(0x08024EC4)) return;
    abi.fetches(17);
    const base = abi.read32(0x08024EE4);
    var p = base +% 0x43;
    abi.write8(p, 0);
    p +%= 1;
    abi.write8(p, 1);
    p +%= 1;
    abi.write8(p, 2);
    p +%= 1;
    abi.write8(p, 3);
    rt.r[2] = base;
    rt.r[1] = p;
    abi.setRegNz(&rt.r[0], 3);
    abi.retLr();
}

/// Mark byte `+0x2D = 1` on entity slot `u8(r0)` (`*(0x0828_2CBC)`) (`0x0802C540`).
pub fn func_0802C540() callconv(.c) void {
    if (!abi.enter(0x0802C540)) return;
    abi.fetches(13);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const table_base = abi.read32(abi.read32(0x0802C558));
    const dst = entityFieldAddr(table_base, slot_idx, 0x2D);
    abi.write8(dst, 1);
    rt.r[2] = table_base;
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 1);
    abi.retLr();
}

/// Clear `[0x0300_43C8] = 0` (`u16`) (`0x08035240`).
pub fn func_08035240() callconv(.c) void {
    if (!abi.enter(0x08035240)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08035248);
    abi.write16(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Set `[0x0300_3200] = 1` (`0x080369F8`).
pub fn func_080369F8() callconv(.c) void {
    if (!abi.enter(0x080369F8)) return;
    writeWordOneAtPool(0x08036A00);
}

/// Set `[0x0300_3200] = 1` (`0x08036A04`).
pub fn func_08036A04() callconv(.c) void {
    if (!abi.enter(0x08036A04)) return;
    writeWordOneAtPool(0x08036A0C);
}

/// Set `[0x0300_3200] = 1` (`0x08036A84`).
pub fn func_08036A84() callconv(.c) void {
    if (!abi.enter(0x08036A84)) return;
    writeWordOneAtPool(0x08036A8C);
}

/// Set `[0x0300_3200] = 1` (`0x08036A90`).
pub fn func_08036A90() callconv(.c) void {
    if (!abi.enter(0x08036A90)) return;
    writeWordOneAtPool(0x08036A98);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x0C` (`0x0803798C`).
pub fn func_0803798C() callconv(.c) void {
    if (!abi.enter(0x0803798C)) return;
    writeByteAtPoolPtr(7, 0x08037998, 0x31, 0x0C);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x0F` (`0x08037ADC`).
pub fn func_08037ADC() callconv(.c) void {
    if (!abi.enter(0x08037ADC)) return;
    writeByteAtPoolPtr(7, 0x08037AE8, 0x31, 0x0F);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x10` (`0x08037BB8`).
pub fn func_08037BB8() callconv(.c) void {
    if (!abi.enter(0x08037BB8)) return;
    writeByteAtPoolPtr(7, 0x08037BC4, 0x31, 0x10);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x0C` (`0x08037BE8`).
pub fn func_08037BE8() callconv(.c) void {
    if (!abi.enter(0x08037BE8)) return;
    writeByteAtPoolPtr(7, 0x08037BF4, 0x31, 0x0C);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x0F` (`0x08037C98`).
pub fn func_08037C98() callconv(.c) void {
    if (!abi.enter(0x08037C98)) return;
    writeByteAtPoolPtr(7, 0x08037CA4, 0x31, 0x0F);
}

/// Set battle UI byte `[0x0300_4310 + 0x2D] = 0x02` (`0x08038000`).
pub fn func_08038000() callconv(.c) void {
    if (!abi.enter(0x08038000)) return;
    writeByteAtPoolPtr(7, 0x0803800C, 0x2D, 0x02);
}

/// Clear `[0x0300_47E4] = 0` (`u16` frame gate flags) (`0x080385B0`).
pub fn func_080385B0() callconv(.c) void {
    if (!abi.enter(0x080385B0)) return;
    abi.fetches(6);
    mem.writeU16(types.addr.frame_gate_flags, 0);
    rt.r[1] = types.addr.frame_gate_flags;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Install main loop & VBlank callbacks (`0x080383A1`, `0x080383F9`) and initialize frame state (`0x080386B4`).
pub fn func_080386B4() callconv(.c) void {
    if (!abi.enter(0x080386B4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(resetEngineAndEnterTitle, 0x080386BB)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080386D0);
    if (!abi.call(setVBlankCallback, 0x080386C1)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080386D4);
    if (!abi.call(func_08038260, 0x080386C7)) return;
    abi.fetches(4);
    if (!abi.call(clusters_low.func_08052368, 0x080386CB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Snapshot `[0x0300_36AC]` (`u16`) into `[r0 + 0x1E]` and set `[r0 + 0x20] = 1` (`0x0803FD78`).
pub fn func_0803FD78() callconv(.c) void {
    if (!abi.enter(0x0803FD78)) return;
    abi.fetches(8);
    const val = abi.read16(abi.read32(0x0803FD84));
    abi.write16(rt.r[0] +% 0x1E, val);
    abi.write16(rt.r[0] +% 0x20, 1);
    abi.setRegNz(&rt.r[1], 1);
    abi.retLr();
}

/// Sync `[0x0300_4310 + 0x3E]` byte from `[0x0201_FD1D]` (`0x0801BDF0`).
pub fn func_0801BDF0() callconv(.c) void {
    if (!abi.enter(0x0801BDF0)) return;
    abi.fetches(8);
    const base = abi.read32(0x0801BDFC);
    const val = abi.read8(abi.read32(0x0801BE00));
    const dst = base +% 0x3E;
    abi.write8(dst, val);
    rt.r[0] = dst;
    rt.r[1] = val;
    abi.retLr();
}

/// Read byte `+0x1E` of entity slot `u8(r0)` (`*(0x0828_2CBC)`) (`0x0801BFD0`).
pub fn func_0801BFD0() callconv(.c) void {
    if (!abi.enter(0x0801BFD0)) return;
    abi.fetches(11);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const table_base = abi.read32(abi.read32(0x0801BFE4));
    rt.r[2] = table_base;
    rt.r[1] = entity_stride;
    rt.r[0] = abi.read8(entityFieldAddr(table_base, slot_idx, 0x1E));
    abi.retLr();
}

fn returnConstOne() void {
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Constant predicate returning `1` (`0x0801C1C4`).
pub fn func_0801C1C4() callconv(.c) void {
    if (!abi.enter(0x0801C1C4)) return;
    returnConstOne();
}

/// Constant predicate returning `1` (`0x0801C1C8`).
pub fn func_0801C1C8() callconv(.c) void {
    if (!abi.enter(0x0801C1C8)) return;
    returnConstOne();
}

/// Set `[0x0300_0D8C] = 0x0801_CD01` callback pointer (`0x0801CCF0`).
pub fn func_0801CCF0() callconv(.c) void {
    if (!abi.enter(0x0801CCF0)) return;
    abi.fetches(6);
    const dst = abi.read32(0x0801CCF8);
    const cb = abi.read32(0x0801CCFC);
    abi.write32(dst, cb);
    rt.r[1] = dst;
    rt.r[0] = cb;
    abi.retLr();
}

/// Clear `[0x0300_4310 + 0x32] = 0` (`0x08034C64`).
pub fn func_08034C64() callconv(.c) void {
    if (!abi.enter(0x08034C64)) return;
    writeByteAtPoolPtr(7, 0x08034C70, 0x32, 0);
}

/// Set turn phase `[0x0300_357C] = 0x0F` (`u16`) (`0x080351BC`).
pub fn func_080351BC() callconv(.c) void {
    if (!abi.enter(0x080351BC)) return;
    abi.fetches(6);
    const dst = abi.read32(0x080351C4);
    abi.write16(dst, 0xF);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0xF);
    abi.retLr();
}

fn incU16AtPool(comptime pool_ref: u32) void {
    abi.fetches(7);
    const dst = abi.read32(pool_ref);
    const next: u32 = @as(u32, abi.read16(dst)) +% 1;
    abi.write16(dst, @truncate(next));
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], next);
    abi.retLr();
}

/// Increment `[0x0300_43C8]` (`u16`) (`0x08035220`).
pub fn func_08035220() callconv(.c) void {
    if (!abi.enter(0x08035220)) return;
    incU16AtPool(0x0803522C);
}

/// Increment `[0x0300_4474]` (`u16`) (`0x0803524C`).
pub fn func_0803524C() callconv(.c) void {
    if (!abi.enter(0x0803524C)) return;
    incU16AtPool(0x08035258);
}

/// Set `[0x0300_4310 + 0x2D] = 1` (`0x08035804`).
pub fn func_08035804() callconv(.c) void {
    if (!abi.enter(0x08035804)) return;
    writeByteAtPoolPtr(7, 0x08035810, 0x2D, 1);
}

/// No-op state callback (`0x0803626C`).
pub fn func_0803626C() callconv(.c) void {
    if (!abi.enter(0x0803626C)) return;
    abi.fetches(3);
    abi.retLr();
}

/// No-op state callback (`0x08036270`).
pub fn func_08036270() callconv(.c) void {
    if (!abi.enter(0x08036270)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Set `[0x0300_3200] = 1` (`0x08036AE4`).
pub fn func_08036AE4() callconv(.c) void {
    if (!abi.enter(0x08036AE4)) return;
    writeWordOneAtPool(0x08036AEC);
}

/// Set `[0x0300_3200] = 1` (`0x08036B38`).
pub fn func_08036B38() callconv(.c) void {
    if (!abi.enter(0x08036B38)) return;
    writeWordOneAtPool(0x08036B40);
}

/// Set `[0x0300_3200] = 1` (`0x08036E44`).
pub fn func_08036E44() callconv(.c) void {
    if (!abi.enter(0x08036E44)) return;
    writeWordOneAtPool(0x08036E4C);
}

/// Set `[0x0300_3200] = 1` (`0x08037048`).
pub fn func_08037048() callconv(.c) void {
    if (!abi.enter(0x08037048)) return;
    writeWordOneAtPool(0x08037050);
}

/// Set `[0x0300_3200] = 1` (`0x080370A4`).
pub fn func_080370A4() callconv(.c) void {
    if (!abi.enter(0x080370A4)) return;
    writeWordOneAtPool(0x080370AC);
}

/// Set `[0x0300_3200] = 1` (`0x08037124`).
pub fn func_08037124() callconv(.c) void {
    if (!abi.enter(0x08037124)) return;
    writeWordOneAtPool(0x0803712C);
}

/// Set `[0x0300_3200] = 1` (`0x08037218`).
pub fn func_08037218() callconv(.c) void {
    if (!abi.enter(0x08037218)) return;
    writeWordOneAtPool(0x08037220);
}

/// Set `[0x0300_3200] = 1` (`0x08037248`).
pub fn func_08037248() callconv(.c) void {
    if (!abi.enter(0x08037248)) return;
    writeWordOneAtPool(0x08037250);
}

/// Set `[0x0300_3200] = 1` (`0x08037398`).
pub fn func_08037398() callconv(.c) void {
    if (!abi.enter(0x08037398)) return;
    writeWordOneAtPool(0x080373A0);
}

/// Set `[0x0300_3200] = 1` (`0x080373C8`).
pub fn func_080373C8() callconv(.c) void {
    if (!abi.enter(0x080373C8)) return;
    writeWordOneAtPool(0x080373D0);
}

/// Set `[0x0300_3200] = 1` (`0x0803741C`).
pub fn func_0803741C() callconv(.c) void {
    if (!abi.enter(0x0803741C)) return;
    writeWordOneAtPool(0x08037424);
}

/// Set `[0x0300_3200] = 1` (`0x08037548`).
pub fn func_08037548() callconv(.c) void {
    if (!abi.enter(0x08037548)) return;
    writeWordOneAtPool(0x08037550);
}

/// Set `[0x0300_3200] = 1` (`0x08037578`).
pub fn func_08037578() callconv(.c) void {
    if (!abi.enter(0x08037578)) return;
    writeWordOneAtPool(0x08037580);
}

/// Zero 10 command words (`0x28` bytes) at `0x0300_3200` (`0x08037F98`).
pub fn func_08037F98() callconv(.c) void {
    if (!abi.enter(0x08037F98)) return;
    abi.fetches(15);
    const base = abi.read32(0x08037FB4);
    var i: u32 = 0;
    while (i < 10) : (i += 1) {
        abi.write32(base +% (i << 2), 0);
    }
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Set `[0x0300_4310 + 0x0D] = 1` (`0x08037FB8`).
pub fn func_08037FB8() callconv(.c) void {
    if (!abi.enter(0x08037FB8)) return;
    abi.fetches(6);
    const base = abi.read32(0x08037FC0);
    abi.write8(base +% 0xD, 1);
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

fn writeBattleUiField7(comptime pool_ref: u32, comptime val: u8) void {
    abi.fetches(6);
    const base = abi.read32(pool_ref);
    abi.write8(base +% 7, val);
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], val);
    abi.retLr();
}

/// Set `[0x0300_4310 + 0x07] = 1` (`0x08038010`).
pub fn func_08038010() callconv(.c) void {
    if (!abi.enter(0x08038010)) return;
    writeBattleUiField7(0x08038018, 1);
}

/// Clear `[0x0300_4310 + 0x07] = 0` (`0x0803801C`).
pub fn func_0803801C() callconv(.c) void {
    if (!abi.enter(0x0803801C)) return;
    writeBattleUiField7(0x08038024, 0);
}

/// Set active scene callback `[0x0300_4478] = r0` (`0x08038260`).
pub fn func_08038260() callconv(.c) void {
    if (!abi.enter(0x08038260)) return;
    abi.fetches(5);
    const dst = abi.read32(0x08038268);
    abi.write32(dst, rt.r[0]);
    rt.r[1] = dst;
    abi.retLr();
}

/// Clear UI scroll halfword `[0x0300_47E4] = 0` (`0x080385BC`).
pub fn func_080385BC() callconv(.c) void {
    if (!abi.enter(0x080385BC)) return;
    abi.fetches(6);
    const dst = abi.read32(0x080385C4);
    abi.write16(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// No-op state callback (`0x0803A2E0`).
pub fn func_0803A2E0() callconv(.c) void {
    if (!abi.enter(0x0803A2E0)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Clear `[0x0300_1D44] = 0` and call `0x08035230` (`0x08018CB4`).
pub fn func_08018CB4() callconv(.c) void {
    if (!abi.enter(0x08018CB4)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.write32(abi.read32(0x08018CC4), 0);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(turn.legacy_wrap.func_08035230, 0x08018CC1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Read signed byte at flag/slot `i8(r0)` resolved via `0x08015DD4` (`0x08015E10`).
pub fn func_08015E10() callconv(.c) void {
    if (!abi.enter(0x08015E10)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    if (!abi.call(low_peel_3.func_08015DD4, 0x08015E1B)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], @bitCast(abi.signExtend8(abi.read8(rt.r[0]))));
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Write byte `u8(r1)` to flag/slot `i8(r0)` resolved via `0x08015DD4` (`0x08015E24`).
pub fn func_08015E24() callconv(.c) void {
    if (!abi.enter(0x08015E24)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[1] & 0xFF;
    rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    if (!abi.call(low_peel_3.func_08015DD4, 0x08015E35)) return;

    abi.fetches(6);
    abi.write8(rt.r[0], @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x08016930` proc storing `u16(r0)` at `+0x1E` (`0x08016918`).
pub fn func_08016918() callconv(.c) void {
    if (!abi.enter(0x08016918)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFFFF;
    rt.r[0] = abi.read32(0x08016930);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08016929)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Trigger transition via `0x08010C70` with `(0x08016F64, 0, 0, 0x1E, stack: 6, 0x174)` (`0x08016F44`).
pub fn func_08016F44() callconv(.c) void {
    if (!abi.enter(0x08016F44)) return;
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 8;
    rt.r[0] = abi.read32(0x08016F64);
    abi.write32(rt.r[13], 6);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0x1E);
    if (!hw.fillTileRectCall(0x08016F5F)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}

fn setBattleSubmodeAfter19608(comptime mode: u8, comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.func_08019608, ret_addr)) return;
    abi.fetches(8);
    abi.write8(abi.read32(abi.read32(ptr_ref)), mode);
    abi.popReturn();
}

/// Switch active script table to `0x0803E23C` and dispatch `0x0803E170` with `0x0803E240` (`0x0803E224`).
pub fn func_0803E224() callconv(.c) void {
    if (!abi.enter(0x0803E224)) return;
    abi.fetches(9);
    abi.pushLr();
    const val = abi.read32(0x0803E23C);
    abi.write32(abi.read32(0x0803E238), val);
    rt.r[0] = val;
    rt.r[1] = abi.read32(0x0803E240);
    if (!abi.call(low_peel_11.func_0803E170, 0x0803E233)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset battle/UI state block `0x0803E438` preserving field `+0x0C` across `0x08034C74` (`0x0803E400`).
pub fn func_0803E400() callconv(.c) void {
    if (!abi.enter(0x0803E400)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[5] = abi.read32(0x0803E438);
    rt.r[4] = abi.read8(rt.r[5] +% 0xC);
    if (!abi.call(turn.legacy_wrap.func_08034C74, 0x0803E40B)) return;

    abi.fetches(25);
    abi.write8(rt.r[5] +% 0xC, @truncate(rt.r[4]));
    rt.r[2] = 0;
    inline for ([_]u32{ 0x39, 0x3A, 0x3B, 0x3C, 0x2C }) |off| {
        abi.write8(rt.r[5] +% off, 0);
    }
    rt.r[1] = 1;
    inline for ([_]u32{ 0xD, 0x7, 0x8, 0x2D, 0x0 }) |off| {
        abi.write8(rt.r[5] +% off, 1);
    }
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Refresh HUD via `0x08019608` and enter phase `2` (`0x0803E43C`).
pub fn func_0803E43C() callconv(.c) void {
    if (!abi.enter(0x0803E43C)) return;
    setBattleSubmodeAfter19608(2, 0x0803E450, 0x0803E443);
}

/// Refresh HUD via `0x08019608` and enter phase `3` (`0x0803E454`).
pub fn func_0803E454() callconv(.c) void {
    if (!abi.enter(0x0803E454)) return;
    setBattleSubmodeAfter19608(3, 0x0803E468, 0x0803E45B);
}

/// Refresh HUD via `0x08019608` and enter phase `4` (`0x0803E46C`).
pub fn func_0803E46C() callconv(.c) void {
    if (!abi.enter(0x0803E46C)) return;
    setBattleSubmodeAfter19608(4, 0x0803E480, 0x0803E473);
}

/// Run turn/AI step helper `0x080247DC` (`0x0803E5DC`).
pub fn func_0803E5DC() callconv(.c) void {
    if (!abi.enter(0x0803E5DC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.actions.fillEmptyArmySlotsWithRandomAiCos, 0x0803E5E3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Resolve message block `0x0803FCDC` via `0x08018400` and copy `u8(arg->+0x1E)` into `+0x10` (`0x0803FCC8`).
pub fn func_0803FCC8() callconv(.c) void {
    if (!abi.enter(0x0803FCC8)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0803FCDC);
    if (!abi.call(low_peel_6.func_08018400, 0x0803FCD3)) return;

    abi.fetches(7);
    abi.write8(rt.r[0] +% 0x10, @truncate(abi.read16(rt.r[4] +% 0x1E)));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear/flush campaign state helper `0x0800FC58` (`0x0803FCE0`).
pub fn func_0803FCE0() callconv(.c) void {
    if (!abi.enter(0x0803FCE0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(clusters_low_2.func_0800FC58, 0x0803FCE7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/reset state structure `0x0804B43C` via `0x0800FC74` (`0x0804B430`).
pub fn func_0804B430() callconv(.c) void {
    if (!abi.enter(0x0804B430)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0804B43C);
    if (!abi.call(low_peel_3.func_0800FC74, 0x0804B439)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/reset state structure `0x08042DD0` via `0x0800FC74` (`0x08042DC4`).
pub fn func_08042DC4() callconv(.c) void {
    if (!abi.enter(0x08042DC4)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08042DD0);
    if (!abi.call(low_peel_3.func_0800FC74, 0x08042DCD)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn popReturnR1State() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn setModeByteOpen19608AndSpawn(
    comptime mode_val: u8,
    comptime flag_ref: u32,
    comptime proc_ref: u32,
    comptime call_39a0c: bool,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(8);
    abi.pushLr();
    const dst = abi.read32(flag_ref);
    abi.write8(dst +% 1, mode_val);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], mode_val);
    if (!abi.call(proc.func_08019608, r0)) return;
    if (call_39a0c) {
        abi.fetches(4);
        if (!abi.call(func_08039A0C, r1)) return;
    }
    abi.fetches(6);
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, if (call_39a0c) r2 else r1)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn close19608ThenVoid(comptime target_fn: fn () callconv(.c) void, comptime r0: u32, comptime r1: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.func_08019608, r0)) return;
    abi.fetches(4);
    if (!abi.call(target_fn, r1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Bind CO portrait slots for active pair (`+0xED`, `+0x155`) via `0x08018984` (`0x08037ED0`).
pub fn func_08037ED0() callconv(.c) void {
    if (!abi.enter(0x08037ED0)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st_slot = abi.read32(0x08037F08);
    rt.r[4] = st_slot;
    const t0 = abi.read32(0x08037F04);
    const id0 = abi.read8(abi.read32(st_slot) +% 0xD0 +% 0x1D);
    rt.r[0] = abi.read32(t0 +% (id0 << 2));
    if (!abi.call(low_peel_10.func_08018984, 0x08037EE7)) return;

    abi.fetches(13);
    const t1 = abi.read32(0x08037F0C);
    const id1 = abi.read8(abi.read32(st_slot) +% (0x9C << 1) +% 0x1D);
    rt.r[0] = abi.read32(t1 +% (id1 << 2));
    if (!abi.call(low_peel_10.func_08018984, 0x08037EFD)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Sync battle transition states via `0x08024D58` and `0x08024EB8` (`0x08037F58`).
pub fn func_08037F58() callconv(.c) void {
    if (!abi.enter(0x08037F58)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(turn.cycle.advanceActiveArmyAndDay, 0x08037F5F)) return;
    abi.fetches(4);
    if (!abi.call(battle.legacy_wrap.func_08024EB8, 0x08037F63)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Update phase cursor via `0x08034CC0` and redraw map HUD via `0x08020D6C` (`0x080381B4`).
pub fn func_080381B4() callconv(.c) void {
    if (!abi.enter(0x080381B4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(turn.legacy_wrap.func_08034CC0, 0x080381BB)) return;
    abi.fetches(4);
    if (!abi.call(map.legacy_wrap.func_08020D6C, 0x080381BF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Initialize battle submenu windows (`0x0800FC58`, `0x0803826C`, `0x08038260`) (`0x08038240`).
pub fn func_08038240() callconv(.c) void {
    if (!abi.enter(0x08038240)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(clusters_low_2.func_0800FC58, 0x08038247)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08038258);
    if (!abi.call(setVBlankCallback, 0x0803824D)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803825C);
    if (!abi.call(func_08038260, 0x08038253)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset and configure secondary menu buffers via `0x0803826C`, `0x08038260`, and `0x080385B0` (`0x08038674`).
pub fn func_08038674() callconv(.c) void {
    if (!abi.enter(0x08038674)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803868C);
    if (!abi.call(setVBlankCallback, 0x0803867D)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08038690);
    if (!abi.call(func_08038260, 0x08038683)) return;
    abi.fetches(4);
    if (!abi.call(func_080385B0, 0x08038687)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Tear down stats screen (`0x080385CC`, `0x0801B8D4(0)`) and spawn proc `[0x08038860]` (`0x08038848`).
pub fn func_08038848() callconv(.c) void {
    if (!abi.enter(0x08038848)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(resetEngineAndEnterTitle, 0x0803884F)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.records.lookupUnitRecordCall(0x08038855)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x08038860);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x0803885D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Enter map/status submenu mode `0` (`0x0803892C`).
pub fn func_0803892C() callconv(.c) void {
    if (!abi.enter(0x0803892C)) return;
    setModeByteOpen19608AndSpawn(0, 0x08038948, 0x0803894C, true, 0x08038939, 0x0803893D, 0x08038945);
}

/// Enter map/status submenu mode `1` (`0x08038950`).
pub fn func_08038950() callconv(.c) void {
    if (!abi.enter(0x08038950)) return;
    setModeByteOpen19608AndSpawn(1, 0x0803896C, 0x08038970, true, 0x0803895D, 0x08038961, 0x08038969);
}

/// Enter map/status submenu mode `2` (`0x08038974`).
pub fn func_08038974() callconv(.c) void {
    if (!abi.enter(0x08038974)) return;
    setModeByteOpen19608AndSpawn(2, 0x08038990, 0x08038994, true, 0x08038981, 0x08038985, 0x0803898D);
}

/// Enter map/status submenu mode `3` (`0x08038998`).
pub fn func_08038998() callconv(.c) void {
    if (!abi.enter(0x08038998)) return;
    setModeByteOpen19608AndSpawn(3, 0x080389B4, 0x080389B8, true, 0x080389A5, 0x080389A9, 0x080389B1);
}

/// Close overlay `0x08019608`, query slot `0x08015E3C`, and activate `0x08016918` (`0x080389BC`).
pub fn func_080389BC() callconv(.c) void {
    if (!abi.enter(0x080389BC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.func_08019608, 0x080389C3)) return;
    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x080389D8) +% 1);
    if (!abi.call(low_peel_6.func_08015E3C, 0x080389CB)) return;
    abi.fetches(7);
    const val: u16 = @bitCast(@as(i16, @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))))));
    abi.setRegNz(&rt.r[0], val);
    if (!abi.call(func_08016918, 0x080389D5)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Close overlay `0x08019608` and enter screen `0x0804DA34` (`0x080389E8`).
pub fn func_080389E8() callconv(.c) void {
    if (!abi.enter(0x080389E8)) return;
    close19608ThenVoid(ui.legacy_wrap_1.func_0804DA34, 0x080389EF, 0x080389F3);
}

/// Close overlay `0x08019608` and enter screen `0x08045074` (`0x080389F8`).
pub fn func_080389F8() callconv(.c) void {
    if (!abi.enter(0x080389F8)) return;
    close19608ThenVoid(ui.legacy_wrap_1.func_08045074, 0x080389FF, 0x08038A03);
}

/// Enter map/status submenu mode `5` (`0x08038A08`).
pub fn func_08038A08() callconv(.c) void {
    if (!abi.enter(0x08038A08)) return;
    setModeByteOpen19608AndSpawn(5, 0x08038A20, 0x08038A24, false, 0x08038A15, 0x08038A1D, 0);
}

/// Close overlay `0x08019608` and enter screen `0x080347A8` (`0x08038A28`).
pub fn func_08038A28() callconv(.c) void {
    if (!abi.enter(0x08038A28)) return;
    close19608ThenVoid(ui.legacy_wrap_1.func_080347A8, 0x08038A2F, 0x08038A33);
}

/// Close overlay `0x08019608` and notify `0x08027FA0(1)` (`0x08038A38`).
pub fn func_08038A38() callconv(.c) void {
    if (!abi.enter(0x08038A38)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.func_08019608, 0x08038A3F)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(unit.legacy_wrap.func_08027FA0, 0x08038A45)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set bits `0x05` on `[0x08038A6C]+1`, refresh `0x080204B4`, `0x0801269C(0)`, and `0x080199A0(0)` (`0x08038A48`).
pub fn func_08038A48() callconv(.c) void {
    if (!abi.enter(0x08038A48)) return;
    abi.fetches(12);
    abi.pushLr();
    const ptr = abi.read32(0x08038A6C);
    const old_v = abi.read8(ptr +% 1);
    abi.write8(ptr +% 1, old_v | 5);
    rt.r[0] = ptr;
    rt.r[2] = 4;
    abi.setRegNz(&rt.r[1], old_v | 5);
    if (!abi.call(map.legacy_wrap.func_080204B4, 0x08038A5D)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(sprite_anim.func_0801269C, 0x08038A63)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(map.legacy_wrap.func_080199A0, 0x08038A69)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/restore BG layer registers `0x0801193C` and `0x08011814` (`0x08038FB4`).
pub fn func_08038FB4() callconv(.c) void {
    if (!abi.enter(0x08038FB4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_3.func_0801193C, 0x08038FBB)) return;
    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08038FBF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset panel `[0x08039068]` and spawn prompt box via `0x08039004` + `0x08039080` (`0x0803902C`).
pub fn func_0803902C() callconv(.c) void {
    if (!abi.enter(0x0803902C)) return;
    abi.fetches(15);
    abi.pushLr();
    const saved_r4 = rt.r[4];
    const saved_r5 = rt.r[5];
    const saved_r6 = rt.r[6];
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r6);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r5);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r4);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 4;

    const a0 = rt.r[0];
    const a1 = rt.r[1];
    const a2 = rt.r[2];
    const a3 = rt.r[3];
    const a4 = abi.read32(rt.r[13] +% 0x1C);
    rt.r[5] = a0;
    rt.r[6] = a1;
    rt.r[8] = a2;
    rt.r[9] = a3;
    rt.r[4] = a4;
    rt.r[0] = abi.read32(0x08039068);
    if (!abi.call(low_peel_3.func_0800FC74, 0x08039047)) return;

    abi.fetches(5);
    rt.r[0] = a0;
    if (!abi.call(map.legacy_wrap.func_08039004, 0x0803904D)) return;

    abi.fetches(9);
    abi.write32(rt.r[13], a4);
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    if (!abi.call(map.legacy_wrap.func_08039080, 0x0803905B)) return;

    abi.fetches(9);
    rt.r[13] +%= 4;
    const pop_r8 = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const pop_r9 = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = pop_r8;
    rt.r[9] = pop_r9;
    rt.r[3] = pop_r8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Unpack screen buffer `[0x0803907C]` via `0x0800FC9C` and clear via `0x0803901C` (`0x0803906C`).
pub fn func_0803906C() callconv(.c) void {
    if (!abi.enter(0x0803906C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803907C);
    if (!abi.call(low_peel_3.func_0800FC9C, 0x08039075)) return;
    abi.fetches(4);
    if (!abi.call(map.legacy_wrap.func_0803901C, 0x08039079)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Store palette slot `r0` at `[0x08039178]`, upload via `0x08011330`, reset `[0x08039180]`, and update `0x0803FB00` (`0x08039154`).
pub fn func_08039154() callconv(.c) void {
    if (!abi.enter(0x08039154)) return;
    abi.fetches(12);
    abi.pushLr();
    const slot = rt.r[0];
    abi.write32(abi.read32(0x08039178), slot);
    rt.r[0] = abi.read32(0x0803917C);
    rt.r[1] = (slot << 21) >> 16;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08039169)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08039180);
    if (!abi.call(low_peel_3.func_0800FC74, 0x0803916F)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_2.func_0803FB00, 0x08039173)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Clear screen/tiles `0x08043C64(0, 0)` and switch to BG slot `3` (`0x080117EC`) (`0x080399CC`).
pub fn func_080399CC() callconv(.c) void {
    if (!abi.enter(0x080399CC)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(ui.legacy_wrap_2.func_08043C64, 0x080399D7)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 3);
    if (!abi.call(low_peel_1.func_080117EC, 0x080399DD)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Tear down BG slot `3` via `func_080399CC` and spawn submenu proc `[0x08039A20]` (`0x08039A0C`).
pub fn func_08039A0C() callconv(.c) void {
    if (!abi.enter(0x08039A0C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_080399CC, 0x08039A13)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x08039A20);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, 0x08039A1B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Sync window/display (`0x080104D4`, `0x080104B0`) then activate screen `0x08051CD8(i8(r0))` (`0x08039A34`).
pub fn func_08039A34() callconv(.c) void {
    if (!abi.enter(0x08039A34)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const val = rt.r[0] & 0xFF;
    rt.r[4] = val;
    rt.updateNz(val);
    if (!abi.call(low_peel_3.func_080104D4, 0x08039A41)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08039A45)) return;
    abi.fetches(7);
    const arg: u32 = @bitCast(abi.signExtend8(@truncate(val)));
    rt.r[4] = arg;
    abi.setRegNz(&rt.r[0], arg);
    if (!abi.call(ui.legacy_wrap_1.func_08051CD8, 0x08039A4F)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Sync window/display (`0x080104D4`, `0x080104B0`) then activate screen `0x08051CF8(1)` (`0x08039A54`).
pub fn func_08039A54() callconv(.c) void {
    if (!abi.enter(0x08039A54)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_3.func_080104D4, 0x08039A5B)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08039A5F)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(ui.legacy_wrap_1.func_08051CF8, 0x08039A65)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Query state `0x0803A0E8`, forward `i16` result to `0x080397B8`, return `i16` result (`0x0803A128`).
pub fn func_0803A128() callconv(.c) void {
    if (!abi.enter(0x0803A128)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_8.func_0803A0E8, 0x0803A12F)) return;
    abi.fetches(6);
    const v0: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], v0);
    if (!abi.call(turn.cycle.scoreToRankGrade, 0x0803A137)) return;
    abi.fetches(6);
    const v1: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], v1);
    popReturnR1State();
}

/// Query cursor slot `0x08015E3C(read8([0x0803A23C]+1))` and submit to `0x0803FB84(..., [0x0803A240])` (`0x0803A224`).
pub fn func_0803A224() callconv(.c) void {
    if (!abi.enter(0x0803A224)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x0803A23C) +% 1);
    if (!abi.call(low_peel_6.func_08015E3C, 0x0803A22F)) return;
    abi.fetches(7);
    const v: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], v);
    rt.r[1] = abi.read32(0x0803A240);
    if (!abi.call(low_peel_4.func_0803FB84, 0x0803A239)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn weather/tactical overlay particle via `0x0801D930` using indexed struct offsets (`0x0803AB5C`).
pub fn func_0803AB5C() callconv(.c) void {
    if (!abi.enter(0x0803AB5C)) return;
    abi.fetches(38);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const p = abi.read32(abi.read32(0x0803ABB0));
    const idx_u: u32 = @bitCast(abi.signExtend8(abi.read8(p +% 0x42)));
    const a1: u32 = @bitCast(abi.signExtend8(abi.read8(p +% 0x20 +% idx_u)));
    const a2: u32 = @bitCast(abi.signExtend8(abi.read8(p +% 0x2B +% idx_u)));
    const a3 = abi.read8(abi.read32(abi.read32(0x0803ABB4)));
    const s0: u32 = @bitCast(abi.signExtend8(abi.read8(p +% 0x36 +% idx_u)));
    abi.write32(rt.r[13], s0);
    abi.write32(rt.r[13] +% 4, 1);

    rt.r[0] = (abi.read8(abi.read32(0x0803ABAC)) >> 6) +% 1;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    abi.setRegNz(&rt.r[4], 1);
    rt.r[5] = idx_u;
    if (!abi.call(unit.legacy_wrap.func_0801D930, 0x0803ABA5)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset BG/VRAM via `0x0800FC58` and update states `[0x0804F93C]` / `[0x0804F940]` (`0x0804F924`).
pub fn func_0804F924() callconv(.c) void {
    if (!abi.enter(0x0804F924)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(clusters_low_2.func_0800FC58, 0x0804F92B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0804F93C);
    if (!abi.call(setVBlankCallback, 0x0804F931)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0804F940);
    if (!abi.call(func_08038260, 0x0804F937)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Reset field state `0x08015A6C`/`0x08015CA8`, apply palette slot `0x0801A7A4`, and sync `0x0803F87C` (`0x08015F8C`).
pub fn func_08015F8C() callconv(.c) void {
    if (!abi.enter(0x08015F8C)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(low_peel_1.func_08015A6C, 0x08015F93)) return;

    abi.fetches(6);
    const tbl = abi.read32(0x08015FB0);
    rt.r[4] = tbl;
    abi.copyRegFlags(&rt.r[0], tbl);
    if (!abi.call(low_peel_10.func_08015CA8, 0x08015F9B)) return;

    abi.fetches(7);
    rt.r[2] = rt.r[0];
    abi.setRegNz(&rt.r[0], 0);
    abi.copyRegFlags(&rt.r[1], tbl);
    if (!abi.call(low_peel_19.func_0801A7A4, 0x08015FA5)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_4.func_0803F87C, 0x08015FA9)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Transition tactical UI state (`0x0801F058`, `0x08015EF8`, `0x08024D88`, `0x08020D6C`, `0x080381C4`, `0x0801BE88`) (`0x080168E8`).
pub fn func_080168E8() callconv(.c) void {
    if (!abi.enter(0x080168E8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st_ptr = rt.r[0];
    rt.r[4] = st_ptr;
    if (!abi.call(map.legacy_wrap.func_0801F058, 0x080168F1)) return;

    abi.fetches(5);
    rt.r[0] = abi.read16(st_ptr +% 0x1E);
    if (!abi.call(low_peel_6.func_08015EF8, 0x080168F7)) return;

    abi.fetches(4);
    if (!abi.call(battle.legacy_wrap.func_08024D88, 0x080168FB)) return;

    abi.fetches(4);
    if (!abi.call(map.legacy_wrap.func_08020D6C, 0x080168FF)) return;

    abi.fetches(4);
    if (!abi.call(campaign.func_080381C4, 0x08016903)) return;

    abi.fetches(6);
    rt.r[0] = abi.read16(abi.read32(0x08016910));
    if (!abi.call(co.func_0801BE88, 0x0801690B)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Enable state flag 1 (`0x0803A6C8`), clear overlay state `func_0803AB5C`, update `0x0801DC38`, and run `0x0803A9B8` (`0x0803ABB8`).
pub fn func_0803ABB8() callconv(.c) void {
    if (!abi.enter(0x0803ABB8)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(low_peel_11.func_0803A6C8, 0x0803ABC1)) return;

    abi.fetches(4);
    if (!abi.call(func_0803AB5C, 0x0803ABC5)) return;

    abi.fetches(8);
    const pair_ptr = abi.read32(0x0803ABD8);
    rt.r[0] = abi.read16(pair_ptr);
    rt.r[1] = abi.read16(pair_ptr +% 2);
    rt.r[2] = abi.read32(0x0803ABDC);
    if (!abi.call(pathfinding.reconstructShortestPath, 0x0803ABD1)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_11.func_0803A9B8, 0x0803ABD5)) return;

    abi.fetches(4);
    abi.popReturn();
}

fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}

fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

// ---------------------------------------------------------------------------
// 9I.4 (B1) — Link / SIO IRQ, Session State & Ring-Buffer Sync (0x08030010..0x08031870)
// ---------------------------------------------------------------------------

/// Advance `link_sio_state_98` timeout table index, wrapping to `0` when entry is `0` (`0x08030010`).
pub fn stepLinkSioBaudOrTimeoutNative() void {
    const next_idx = mem.readU32(types.addr.link_sio_state_98) +% 1;
    mem.writeU32(types.addr.link_sio_state_98, next_idx);
    if (mem.readU32(types.addr.link_timeout_table +% (next_idx << 2)) == 0) {
        mem.writeU32(types.addr.link_sio_state_98, 0);
    }
}
/// Advance `link_sio_state_98` timeout index (`0x08030010`).
pub fn stepLinkSioBaudOrTimeout() callconv(.c) void {
    if (!abi.enter(0x08030010)) return;
    if (comptime hal.config.is_native) {
        stepLinkSioBaudOrTimeoutNative();
        abi.retLr();
        return;
    }
    abi.fetches(14);
    rt.r[2] = types.addr.link_sio_state_98;
    rt.cpuAdd(&rt.r[0], abi.read32(rt.r[2]), 0x1, true);
    abi.write32(rt.r[2], rt.r[0]);
    rt.r[1] = types.addr.link_timeout_table;
    rt.r[0] = abi.read32(rt.r[2]) << 2;
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.r[0] = abi.read32(rt.r[0]);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (rt.CPU_Z) {
        abi.fetches(3);
        abi.write32(rt.r[2], rt.r[0]);
    }
    abi.fetches(3);
    abi.retLr();
}

/// Check 4 SIO words for `0x7FFF` (or `w0 == 0x5FFF`); advance timeout state if any matched (`0x08030034`).
pub fn checkLinkSioWordsAndAdvanceNative(w0: u16, w1: u16, w2: u16, w3: u16) void {
    var count: i32 = 0;
    if (w0 == 0x7FFF or w0 == 0x5FFF) count += 1;
    if (w1 == 0x7FFF or w0 == 0x5FFF) count += 1;
    if (w2 == 0x7FFF or w0 == 0x5FFF) count += 1;
    if (w3 == 0x7FFF or w0 == 0x5FFF) count += 1;
    if (count > 0) stepLinkSioBaudOrTimeoutNative();
}
/// Check 4 SIO words and step baud/timeout state (`0x08030034`).
pub fn checkLinkSioWordsAndAdvance() callconv(.c) void {
    if (!abi.enter(0x08030034)) return;
    if (comptime hal.config.is_native) {
        checkLinkSioWordsAndAdvanceNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = @as(u16, @truncate(rt.r[0]));
            rt.r[5] = @as(u16, @truncate(rt.r[1]));
            rt.r[2] = @as(u16, @truncate(rt.r[2]));
            rt.r[3] = @as(u16, @truncate(rt.r[3]));
            rt.r[1] = 0x0;
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(2);
            rt.r[1] = 0x1;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = 0x5FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = 0x5FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.r[0] = 0x5FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        8 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.r[0] = 0x5FFF;
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        11 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 14;
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            if (!abi.call(stepLinkSioBaudOrTimeout, 0x08030089)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Start Timer 3 with reload `-reload_ticks` (`REG_TM3CNT_L`) and control `0x00C3` (`REG_TM3CNT_H`) (`0x08030098`).
pub fn startLinkTm3TimerNative(reload_ticks: u16) void {
    mem.writeU16(types.addr.reg_tm3cnt_l, 0 -% reload_ticks);
    mem.writeU16(types.addr.reg_tm3cnt_h, 0x00C3);
}
/// Start TM3 link timer (`0x08030098`).
pub fn startLinkTm3Timer() callconv(.c) void {
    if (!abi.enter(0x08030098)) return;
    if (comptime hal.config.is_native) {
        startLinkTm3TimerNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[1] = types.addr.reg_tm3cnt_l;
    rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
    abi.write16(rt.r[1], @truncate(rt.r[0]));
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
    rt.r[0] = 0xC3;
    abi.write16(rt.r[1], @truncate(rt.r[0]));
    abi.retLr();
}

/// Stop TM3 and re-arm `REG_SIOCNT` (`baud_bits | 0x6080`) if link session active (`0x080300AC`).
pub fn onLinkSioIrqTimerRearmNative() void {
    mem.writeU16(types.addr.reg_tm3cnt_h, 0);
    if (mem.readU32(types.addr.link_sio_state_90) != 0 or (mem.readU32(types.addr.link_sio_flags) & 3) == 2) {
        mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | 0x6080));
    }
}
/// Stop TM3 and re-arm SIO IRQ (`0x080300AC`).
pub fn onLinkSioIrqTimerRearm() callconv(.c) void {
    if (!abi.enter(0x080300AC)) return;
    if (comptime hal.config.is_native) {
        onLinkSioIrqTimerRearmNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            rt.r[1] = types.addr.reg_tm3cnt_h;
            rt.r[0] = 0x0;
            abi.write16(rt.r[1], 0);
            rt.r[0] = abi.read32(types.addr.link_sio_state_90);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[2] = types.addr.reg_siocnt;
            rt.r[0] = abi.read32(types.addr.link_sio_baud_bits);
            rt.r[3] = 0xC1 << 7;
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = rt.r[0] | rt.r[1];
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(types.addr.link_sio_flags);
            rt.r[1] = 0x3;
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

/// Main multiplay SIO/TM3 IRQ handler: reads `REG_SIOMLT_RECV`, pushes to ring buffers, and sends next word (`0x080300EC`).
pub fn onLinkMultiplayIrqNative() void {
    var has_active_word: u16 = 0;
    mem.writeU32(types.addr.link_sio_active_flag, 1);
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 0x1A, 0);
    mem.writeU32(types.addr.link_tx_active_flag, 1);
    mem.writeU16(types.addr.reg_tm3cnt_h, 0);

    const siocnt_val = mem.readU16(types.addr.reg_siocnt);
    mem.writeU16(types.addr.link_sio_siocnt_shadow, siocnt_val);
    mem.writeU16(tm +% 0x2, siocnt_val);
    if (mem.readU16(tm +% 0x4) != 6) {
        mem.writeU8(tm +% 0x6, @truncate((siocnt_val >> 4) & 3));
    }

    const recv_lo = mem.readU32(types.addr.reg_siomlt_recv);
    const recv_hi = mem.readU32(types.addr.reg_siomlt_recv +% 4);
    const recv_words = [4]u16{
        @truncate(recv_lo),
        @truncate(recv_lo >> 16),
        @truncate(recv_hi),
        @truncate(recv_hi >> 16),
    };

    mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | 0x6000));
    mem.writeU16(types.addr.reg_siomlt_send, 0x7FFF);

    if (mem.readU32(types.addr.link_sio_state_90) != 0) {
        mem.writeU32(types.addr.link_sio_state_90, 2);
        const tm2 = mem.readU32(types.addr.turn_mode_ptr);
        const local_slot: i8 = @bitCast(mem.readU8(tm2 +% 6));
        const local_shift: u32 = @as(u32, @bitCast(@as(i32, local_slot))) & 0xFF;
        mem.writeU8(tm2 +% 8, @truncate(rt.armLsl(1, local_shift)));

        for (0..4) |p_usize| {
            const p: i8 = @intCast(p_usize);
            const w = recv_words[p_usize];
            if (w != 0xFFFF) {
                const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
                if (mem.readU8(tm_cur +% 0xA +% @as(u32, @intCast(p_usize))) == 0) {
                    mem.writeU8(tm_cur +% 0xA +% @as(u32, @intCast(p_usize)), 1);
                }
                const tm_cur2 = mem.readU32(types.addr.turn_mode_ptr);
                mem.writeU8(tm_cur2 +% 8, mem.readU8(tm_cur2 +% 8) | @as(u8, @truncate(@as(u32, 1) << @intCast(p_usize))));
            }
            if (isLinkPlayerConnectedNative(p)) {
                const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
                if (mem.readU16(tm_cur +% 0xE +% (@as(u32, @intCast(p_usize)) << 1)) == 0xFFFF) {
                    mem.writeU8(tm_cur +% 0x16 +% @as(u32, @intCast(p_usize)), mem.readU8(tm_cur +% 0x16 +% @as(u32, @intCast(p_usize))) +% 1);
                } else {
                    mem.writeU8(tm_cur +% 0x16 +% @as(u32, @intCast(p_usize)), 0);
                }
            }
            const tm_cur3 = mem.readU32(types.addr.turn_mode_ptr);
            mem.writeU16(tm_cur3 +% 0xE +% (@as(u32, @intCast(p_usize)) << 1), w);
            const wr_addr = types.addr.link_recv_write_idx +% (@as(u32, @intCast(p_usize)) << 1);
            const wr_idx = mem.readU16(wr_addr);
            mem.writeU16(types.addr.link_recv_ring_buf +% (@as(u32, @intCast(p_usize)) << 1) +% (@as(u32, wr_idx) << 3), w);
            mem.writeU16(wr_addr, (wr_idx +% 1) & 0x3FF);
        }

        const tm3 = mem.readU32(types.addr.turn_mode_ptr);
        if (mem.readU16(tm3 +% 4) > 4) {
            const submode = mem.readU8(tm3 +% 1);
            if (submode == 2) {
                if (mem.readU8(tm3 +% 6) != 0) {
                    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
                    _ = sendLinkSyncWordNative(rb +% 6, 1);
                    mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 6, 0x5FFF);
                }
                const rb = mem.readU32(types.addr.link_ring_buf_ptr);
                const row: u32 = @as(u32, mem.readU8(rb +% 4)) << 3;
                for (0..4) |p_usize| {
                    mem.writeU16(rb +% 8 +% row +% (@as(u32, @intCast(p_usize)) << 1), recv_words[p_usize]);
                }
                mem.writeU8(rb +% 4, (mem.readU8(rb +% 4) +% 1) & 0x3F);
            } else if (submode == 1) {
                const tail = mem.readU16(types.addr.link_send_tail_idx);
                const head = mem.readU16(types.addr.link_send_head_idx);
                if (tail != head) {
                    const send_word = mem.readU16(types.addr.link_send_ring_buf +% (@as(u32, head) << 1));
                    mem.writeU16(types.addr.link_send_head_idx, (head +% 1) & 0x1FF);
                    _ = sendLinkSyncWordValueNative(send_word, 1);
                }
                if ((mem.readU32(types.addr.link_sio_flags) & 0xC000) == 0xC000 and mem.readU32(types.addr.link_sio_status) == 0) {
                    const cfg = mem.readU32(types.addr.link_sio_cfg_ptr);
                    const reload = mem.readU16(cfg +% 0xA);
                    if (reload != 0) startLinkTm3TimerNative(reload);
                }
            } else if (submode == 3) {
                if (mem.readU8(tm3 +% 6) != 0) {
                    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
                    _ = sendLinkSyncWordNative(rb +% 6, 1);
                    mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 6, 0x5FFF);
                }
                for (0..4) |p_usize| {
                    if (isLinkPlayerConnectedNative(@intCast(p_usize))) {
                        if (recv_words[p_usize] != 0x5678) {
                            has_active_word +%= 1;
                        }
                    }
                }
                if (has_active_word == 0) {
                    mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 0x212, 1);
                }
            }
        }
    }

    mem.writeU32(types.addr.link_tx_active_flag, 0);
}
/// Main multiplay SIO/TM3 IRQ exchange (`0x080300EC`).
pub fn onLinkMultiplayIrq() callconv(.c) void {
    if (!abi.enter(0x080300EC)) return;
    if (comptime hal.config.is_native) {
        onLinkMultiplayIrqNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[0] = 0x0;
            continue :blk 1;
        },
        1 => {
            abi.fetches(2);
            rt.r[8] = rt.r[0];
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = types.addr.link_sio_active_flag;
            rt.r[4] = 0x1;
            abi.write32(rt.r[0], rt.r[4]);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[2]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(20);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1A, @truncate(rt.r[1]));
            abi.write32(types.addr.link_tx_active_flag, rt.r[4]);
            abi.write16(types.addr.reg_tm3cnt_h, @truncate(rt.r[8]));
            rt.r[3] = abi.read32(rt.r[2]);
            rt.r[5] = types.addr.reg_siocnt;
            rt.r[0] = abi.read16(rt.r[5]);
            abi.write16(types.addr.link_sio_siocnt_shadow, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = (abi.read16(rt.r[3] +% 0x2) >> 4) & 3;
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(20);
            rt.r[0] = types.addr.reg_siomlt_recv;
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0]);
            abi.write32(rt.r[13], rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = abi.read32(types.addr.link_sio_baud_bits);
            rt.r[3] = 0xC0 << 7;
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = rt.r[0] | rt.r[1];
            abi.write16(rt.r[5], @truncate(rt.r[0]));
            rt.r[1] = types.addr.reg_siomlt_send;
            rt.r[3] = 0x7FFF;
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[1] = types.addr.link_sio_state_90;
            rt.r[0] = abi.read32(rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        6 => {
            continue :blk 8;
        },
        7 => {
            abi.fetches(15);
            rt.r[0] = 0x2;
            abi.write32(rt.r[1], rt.r[0]);
            rt.r[2] = abi.read32(rt.r[2]);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[2] +% 0x6)));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[1] = rt.armLsl(rt.r[1], rt.r[0] & 0xFF);
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[1]));
            rt.r[4] = 0x0;
            rt.r[9] = 0xFFFF;
            rt.r[5] = rt.r[13];
            rt.r[7] = 0x0;
            rt.r[10] = types.addr.link_recv_ring_buf;
            continue :blk 9;
        },
        8 => {
            abi.fetches(14);
            abi.write32(types.addr.link_tx_active_flag, 0);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        9 => {
            abi.fetches(4);
            rt.r[3] = abi.read16(rt.r[5]);
            rt.cpuSub(null, rt.r[3], rt.r[9], true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 13;
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerConnected, 0x080301B5)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(4);
            abi.write8(rt.r[1], 0x1);
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2]);
            rt.r[1] = rt.armLsl(0x1, rt.r[4] & 0xFF);
            rt.r[0] = abi.read8(rt.r[2] +% 0x8);
            rt.r[1] = rt.r[1] | rt.r[0];
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[1]));
            continue :blk 11;
        },
        14 => {
            abi.fetches(4);
            rt.r[0] = @as(u8, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 16;
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0xE, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0]);
            rt.cpuSub(null, rt.r[0], rt.r[9], true);
            if (!rt.CPU_Z) continue :blk 18;
            continue :blk 17;
        },
        16 => {
            abi.fetches(28);
            rt.r[6] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0xE, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read16(rt.r[5]);
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.r[2] = types.addr.link_recv_write_idx;
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[2]) << 3;
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] +%= rt.r[10];
            rt.r[1] = abi.read16(rt.r[5]);
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x1, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[1] = rt.r[1] & 0x3FF;
            abi.write16(rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 9;
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], abi.read8(rt.r[0]), 0x1, true);
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = 0x0;
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 22;
            continue :blk 21;
        },
        20 => {
            abi.fetches(2);
            abi.write8(rt.r[0], @truncate(rt.r[1]));
            continue :blk 16;
        },
        21 => {
            continue :blk 8;
        },
        22 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) continue :blk 24;
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 26;
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 28;
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 30;
            continue :blk 29;
        },
        26 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) continue :blk 32;
            continue :blk 31;
        },
        27 => {
            abi.fetches(6);
            rt.r[4] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[4]), 0x6, true);
            rt.r[1] = 0x1;
            if (!abi.call(sendLinkSyncWord, 0x0803030F)) return;
            continue :blk 33;
        },
        28 => {
            abi.fetches(5);
            rt.r[4] = 0x0;
            rt.r[5] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.r[3] = rt.r[13];
            continue :blk 34;
        },
        29 => {
            continue :blk 8;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = types.addr.link_send_tail_idx;
            rt.r[3] = types.addr.link_send_head_idx;
            rt.r[1] = abi.read16(rt.r[0]);
            rt.r[0] = abi.read16(rt.r[3]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 36;
            continue :blk 35;
        },
        31 => {
            continue :blk 8;
        },
        32 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[6] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 38;
            continue :blk 37;
        },
        33 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4]);
            abi.write16(rt.r[1] +% 0x6, 0x5FFF);
            continue :blk 28;
        },
        34 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[6]);
            rt.r[2] = rt.r[4] << 1;
            rt.r[0] = abi.read8(rt.r[1] +% 0x4) << 3;
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[3]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 34;
            continue :blk 39;
        },
        35 => {
            abi.fetches(14);
            rt.r[1] = types.addr.link_send_ring_buf;
            rt.r[0] = abi.read16(rt.r[3]) << 1;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x8;
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[1], abi.read16(rt.r[3]), 0x1, true);
            abi.write16(rt.r[3], @truncate(rt.r[1]));
            rt.r[2] = abi.read16(rt.r[3]);
            rt.r[1] = 0x1FF & rt.r[2];
            abi.write16(rt.r[3], @truncate(rt.r[1]));
            rt.r[1] = 0x1;
            if (!abi.call(sendLinkSyncWord, 0x080302B9)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(types.addr.link_sio_flags);
            rt.r[1] = 0xC0 << 8;
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 40;
        },
        37 => {
            abi.fetches(6);
            rt.r[4] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[4]), 0x6, true);
            rt.r[1] = 0x1;
            if (!abi.call(sendLinkSyncWord, 0x0803036F)) return;
            continue :blk 41;
        },
        38 => {
            abi.fetches(4);
            rt.r[4] = 0x0;
            rt.r[6] = 0x5678;
            rt.r[5] = rt.r[13];
            continue :blk 42;
        },
        39 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x4), 0x1, true);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[5]);
            rt.r[0] = 0x3F & abi.read8(rt.r[1] +% 0x4);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 8;
        },
        40 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(types.addr.link_sio_status);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 43;
        },
        41 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4]);
            abi.write16(rt.r[1] +% 0x6, 0x5FFF);
            continue :blk 38;
        },
        42 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerConnected, 0x08030385)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(types.addr.link_sio_cfg_ptr);
            rt.r[0] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 45;
        },
        44 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 47;
            continue :blk 46;
        },
        45 => {
            abi.fetches(2);
            if (!abi.call(startLinkTm3Timer, 0x080302DD)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[5]);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_Z) continue :blk 47;
            continue :blk 49;
        },
        47 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 42;
            continue :blk 50;
        },
        48 => {
            continue :blk 8;
        },
        49 => {
            abi.fetches(4);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[0] = @as(u16, @truncate(rt.r[0]));
            rt.r[8] = rt.r[0];
            continue :blk 47;
        },
        50 => {
            abi.fetches(3);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 51;
        },
        51 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x212, true);
            rt.r[1] = 0x1;
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Reset link session state, ring cursors, input sync buffers, and action command queues (`0x080303E0`).
pub fn resetLinkSessionStateNative() void {
    mem.writeU32(types.addr.link_tx_active_flag, 0);
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm +% 0x20, 0);
    mem.writeU16(tm +% 0x22, 0);
    mem.writeU8(tm +% 0x1AAC, 0);
    mem.writeU8(tm +% 0x1AAD, 0);
    mem.writeU8(tm +% 0x1AAE, 0);
    mem.writeU8(tm +% 0x1AAF, 0);
    mem.writeU8(tm +% 0x1A, 0);
    mem.writeU8(tm +% 0x1B, 0);
    mem.writeU8(tm +% 0x1F, 0);

    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    for (0..4) |p_usize| {
        const p: u32 = @intCast(p_usize);
        mem.writeU8(tm +% 0xA +% p, 0);
        mem.writeU8(tm +% 0x16 +% p, 0);
        mem.writeU16(tm +% 0xE +% (p << 1), 0);
        mem.writeU16(tm +% 0x24 +% (p << 1), 0);
        for (0..64) |frame| {
            const addr_cell = rb +% 8 +% (p << 1) +% (@as(u32, @intCast(frame)) << 3);
            mem.writeU16(addr_cell, mem.readU16(addr_cell) | 0xFFFF);
        }
        const tail_cell = rb +% 0x208 +% (p << 1);
        mem.writeU16(tail_cell, mem.readU16(tail_cell) | 0xFFFF);
        mem.writeU8(types.addr.link_player_ready_counts +% p, 0);
    }

    for (0..128) |i_usize| {
        const i: u32 = @intCast(i_usize);
        mem.writeU8(types.addr.link_recv_staging_buf +% i, 0);
        mem.writeU16(tm +% 0x2C +% (i << 1), 0);
    }

    for (0..32) |slot| {
        const base = tm +% (@as(u32, @intCast(slot)) *% 0x88) +% 0x12C;
        mem.writeU8(base, 0);
        for (0..128) |b| {
            mem.writeU8(base +% 6 +% @as(u32, @intCast(b)), 0);
        }
    }

    for (0..16) |slot| {
        const base = tm +% (@as(u32, @intCast(slot)) *% 0x88) +% 0x122C;
        mem.writeU8(base, 0);
        for (0..128) |b| {
            mem.writeU8(base +% 6 +% @as(u32, @intCast(b)), 0);
        }
    }

    mem.writeU16(types.addr.link_send_tail_idx, 0);
    mem.writeU16(types.addr.link_send_head_idx, 0);
    for (0..0x200) |i| {
        mem.writeU16(types.addr.link_send_ring_buf +% (@as(u32, @intCast(i)) << 1), 0);
    }

    for (0..4) |p_usize| {
        const p: u32 = @intCast(p_usize);
        mem.writeU16(types.addr.link_recv_write_idx +% (p << 1), 0);
        mem.writeU16(types.addr.link_recv_read_idx +% (p << 1), 0);
        for (0..0x400) |j| {
            mem.writeU16(types.addr.link_recv_ring_buf +% (p << 1) +% (@as(u32, @intCast(j)) << 3), 0);
        }
    }
}
/// Reset link session state and ring buffers (`0x080303E0`).
pub fn resetLinkSessionState() callconv(.c) void {
    if (!abi.enter(0x080303E0)) return;
    if (comptime hal.config.is_native) {
        resetLinkSessionStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(types.addr.link_tx_active_flag, rt.r[1]);
            rt.r[3] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[3]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(46);
            abi.write16(rt.r[0] +% 0x20, 0);
            abi.write16(rt.r[0] +% 0x22, 0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1AAC, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1AAD, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1AAE, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1AAF, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1A, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1B, 0);
            rt.r[0] = abi.read32(rt.r[3]);
            abi.write8(rt.r[0] +% 0x1F, 0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[9] = types.addr.link_player_ready_counts;
            rt.r[10] = types.addr.link_send_tail_idx;
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[8] = types.addr.link_ring_buf_ptr;
            rt.r[12] = 0xFFFF;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(26);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            abi.write8(rt.r[0] +% 0xA +% rt.r[4], 0);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            abi.write8(rt.r[1] +% 0x16 +% rt.r[4], 0);
            abi.write16(rt.r[1] +% 0xE +% rt.r[3], 0);
            abi.write16(rt.r[1] +% 0x24 +% rt.r[3], 0);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x3F);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[7] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[7]) +% 0x8 +% rt.r[2];
            rt.r[0] = abi.read16(rt.r[1]);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[7]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(rt.r[8]) +% (0x82 << 2) +% rt.r[3];
            abi.setRegNz(&rt.r[0], abi.read16(rt.r[1]) | rt.r[7]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% rt.r[9], @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = types.addr.link_recv_staging_buf;
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = types.addr.turn_mode_ptr;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            abi.write8(rt.r[4] +% rt.r[5], @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            abi.write16(rt.r[0] +% 0x2C +% rt.r[1], @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x7F, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 6;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[7] = types.addr.turn_mode_ptr;
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[6], 0x96 << 1);
            abi.setRegNz(&rt.r[5], 0x1F);
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7]) +% rt.r[2] +% rt.r[6];
            abi.write8(rt.r[0], @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[4], 0x7F);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x85, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.write8(rt.r[0], @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 9;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x88, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 8;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[7] = types.addr.turn_mode_ptr;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[6] = 0x122C;
            continue :blk 13;
        },
        13 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[7]) +% rt.r[0];
            abi.write8(rt.r[1], @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[4], 0x7F);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x85, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.write8(rt.r[1], @truncate(rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 14;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 13;
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = rt.r[10];
            abi.write16(rt.r[2], 0);
            rt.r[7] = types.addr.link_send_head_idx;
            abi.write16(rt.r[7], 0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = types.addr.link_send_ring_buf;
            abi.setRegNz(&rt.r[4], 0x80 << 2);
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            abi.write16(rt.r[1], @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) continue :blk 17;
            continue :blk 18;
        },
        18 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[9] = types.addr.link_recv_read_idx;
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[12] = 0x3FF;
            rt.r[8] = types.addr.link_recv_ring_buf;
            rt.r[7] = types.addr.link_recv_write_idx;
            continue :blk 19;
        },
        19 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            abi.write16(rt.r[0], @truncate(rt.r[6]));
            abi.write16(rt.r[3], @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x1, true);
            rt.r[2] +%= rt.r[8];
            rt.r[4] = rt.r[12];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            abi.write16(rt.r[2], @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 19;
            continue :blk 22;
        },
        22 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Initialize merged save buffer (`0x0201_CEAC`) and player name table (`0x0201_D15C`) (`0x08030634`).
pub fn initLinkSessionAfterHandshakeNative() void {
    const base = types.addr.link_merged_save_buf;
    for (0..3) |i| mem.writeU8(base +% @as(u32, @intCast(i)), 0);
    for (0..3) |i| mem.writeU8(base +% 3 +% @as(u32, @intCast(i)), 0);
    for (0..23) |i| mem.writeU8(base +% 6 +% @as(u32, @intCast(i)), 0);

    for (0..12) |entry| {
        const off: u32 = @as(u32, @intCast(entry)) << 5;
        const rec = base +% 0x20 +% off;
        mem.writeU16(rec +% 2, 0);
        mem.writeU16(rec, 0);
        mem.writeU8(rec +% 0x15, 0);
        mem.writeU8(rec +% 0x1C, 0);
        mem.writeU8(rec +% 0x1B, 0);
        for (0..17) |b| mem.writeU8(base +% off +% 0x24 +% @as(u32, @intCast(b)), 0);
        for (0..5) |b| mem.writeU8(base +% off +% 0x36 +% @as(u32, @intCast(b)), 0);
    }

    for (0..4) |p| {
        const name_base = types.addr.link_lobby_player_names +% (@as(u32, @intCast(p)) *% 13);
        for (0..13) |b| mem.writeU8(name_base +% @as(u32, @intCast(b)), 0);
    }
}
/// Initialize merged save buffer and lobby player names (`0x08030634`).
pub fn initLinkSessionAfterHandshake() callconv(.c) void {
    if (!abi.enter(0x08030634)) return;
    if (comptime hal.config.is_native) {
        initLinkSessionAfterHandshakeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = types.addr.link_merged_save_buf;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.write8(rt.r[2] +% rt.r[4], @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = types.addr.link_merged_save_buf +% 3;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.write8(rt.r[2] +% rt.r[4], @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = types.addr.link_merged_save_buf +% 6;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.write8(rt.r[2] +% rt.r[4], @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x16, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = types.addr.link_merged_save_buf;
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[9] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[12], 0x20, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[7], 0x36);
            rt.r[7] +%= rt.r[12];
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[1], 0xB);
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[6]));
            abi.write16(rt.r[3], @truncate(rt.r[6]));
            rt.r[0] = rt.r[9];
            abi.write8(rt.r[3] +% 0x15, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1C, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1B, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[12], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[0], @truncate(rt.r[6]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 8;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.write8(rt.r[0], @truncate(rt.r[4]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 10;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 7;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[6] = types.addr.link_lobby_player_names;
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0xD);
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0xC);
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            abi.write8(rt.r[1], @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 14;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 13;
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Tick link connection watchdog (`+0x1F` vs `REG_SIOCNT & 8`); returns `1` if `<= 10`, else `0` (`0x080307C8`).
pub fn tickLinkConnectionWatchdogNative() u8 {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const old_siocnt = mem.readU16(tm +% 0x2);
    mem.writeU16(tm +% 0x2, 0);
    if ((old_siocnt & 8) != 0 or (mem.readU16(types.addr.reg_siocnt) & 8) != 0) {
        mem.writeU8(tm +% 0x1F, 0);
    } else {
        mem.writeU8(tm +% 0x1F, mem.readU8(tm +% 0x1F) +% 1);
    }
    return if (mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1F) <= 10) 1 else 0;
}
/// Tick link connection watchdog (`0x080307C8`).
pub fn tickLinkConnectionWatchdog() callconv(.c) void {
    if (!abi.enter(0x080307C8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = tickLinkConnectionWatchdogNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 14 });
            rt.r[1] = types.addr.turn_mode_ptr;
            rt.r[3] = abi.read32(rt.r[1]);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            abi.write16(rt.r[3] +% 0x2, 0);
            rt.r[4] = 0x8;
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[2];
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[2]);
            abi.write8(rt.r[0] +% 0x1F, 0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(types.addr.reg_siocnt);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(abi.read32(rt.r[2]) +% 0x1F);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[3] +% 0x1F), 0x1, true);
            abi.write8(rt.r[3] +% 0x1F, @truncate(rt.r[0]));
            continue :blk 3;
        },
        5 => {
            abi.fetches(2);
            rt.r[0] = 0x1;
            continue :blk 7;
        },
        6 => {
            abi.fetches(2);
            rt.r[0] = 0x0;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

inline fn testMaskBitSigned(mask: u8, slot: i8) bool {
    const shift: u8 = @bitCast(slot);
    if (shift >= 8) return false;
    return ((mask >> @as(u3, @intCast(shift))) & 1) != 0;
}

fn checkTurnModeMaskBitAbi(comptime off: u32, comptime set_on_nz: bool) void {
    abi.fetches(11);
    const mask = abi.read8(abi.read32(types.addr.turn_mode_ptr) +% off);
    const s: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    const bit = rt.armAsr(mask, s & 0xFF) & 1;
    rt.r[1] = bit;
    rt.cpuSub(null, bit, 0, true);
    if (set_on_nz) {
        rt.r[0] = if (bit != 0) 1 else 0;
    } else {
        rt.r[0] = if (bit == 0) 0 else 1;
    }
    abi.fetches(3);
    abi.retLr();
}

/// Return whether link player `slot` is connected (`turn_mode_ptr[+9]` bit `slot`) (`0x0803081C`).
pub fn isLinkPlayerConnectedNative(slot: i8) bool {
    const mask = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 9);
    return testMaskBitSigned(mask, slot);
}
/// Return whether link player `slot` is connected (`0x0803081C`).
pub fn isLinkPlayerConnected() callconv(.c) void {
    if (!abi.enter(0x0803081C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isLinkPlayerConnectedNative(@bitCast(@as(u8, @truncate(rt.r[0])))));
        abi.retLr();
        return;
    }
    checkTurnModeMaskBitAbi(9, true);
}

/// Return whether link player `slot` bit is set in `turn_mode_ptr[+8]` (`0x0803083C`).
pub fn isLinkPlayerMask8BitSetNative(slot: i8) bool {
    const mask = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 8);
    return testMaskBitSigned(mask, slot);
}
/// Return whether link player `slot` bit is set in `turn_mode_ptr[+8]` (`0x0803083C`).
pub fn isLinkPlayerMask8BitSet() callconv(.c) void {
    if (!abi.enter(0x0803083C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isLinkPlayerMask8BitSetNative(@bitCast(@as(u8, @truncate(rt.r[0])))));
        abi.retLr();
        return;
    }
    checkTurnModeMaskBitAbi(8, false);
}

/// Return `true` iff all connected players (`mask == 3/7/0xF`) are in state `5` (`0x0803085C`).
pub fn areAllConnectedPlayersReadyNative() bool {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    var ready_cnt: u32 = 0;
    for (0..4) |i| {
        if (mem.readU8(tm +% 0xA +% @as(u32, @intCast(i))) == 5) {
            ready_cnt +%= 1;
        }
    }
    const mask = mem.readU8(tm +% 9);
    return (mask == 3 and ready_cnt == 2) or (mask == 7 and ready_cnt == 3) or (mask == 0xF and ready_cnt == 4);
}
/// Check whether all connected link players are ready (`0x0803085C`).
pub fn areAllConnectedPlayersReady() callconv(.c) void {
    if (!abi.enter(0x0803085C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(areAllConnectedPlayersReadyNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = 0x0;
            rt.r[1] = 0x0;
            rt.r[4] = types.addr.turn_mode_ptr;
            rt.cpuAdd(&rt.r[3], abi.read32(rt.r[4]), 0xA, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[3] +% rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4]);
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        7 => {
            abi.fetches(2);
            rt.r[0] = 0x1;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        11 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 7;
        },
        12 => {
            abi.fetches(2);
            rt.r[0] = 0x0;
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Return local link player slot `i8(turn_mode_ptr[+6])` (`0x080308AC`).
pub fn getLocalLinkPlayerSlotNative() i8 {
    return @bitCast(mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
}
/// Return local link player slot (`0x080308AC`).
pub fn getLocalLinkPlayerSlot() callconv(.c) void {
    if (!abi.enter(0x080308AC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, getLocalLinkPlayerSlotNative()));
        abi.retLr();
        return;
    }
    abi.fetches(7);
    const val = abi.signExtend8(abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 6));
    rt.r[0] = @bitCast(val);
    abi.retLr();
}

/// Count set bits `0..3` in `turn_mode_ptr[+8]` (`0x080308BC`).
pub fn buildConnectedLinkMaskFrom8Native() i8 {
    var count: u8 = 0;
    for (0..4) |i| {
        if (isLinkPlayerMask8BitSetNative(@intCast(i))) {
            count +%= 1;
        }
    }
    return @bitCast(count);
}
/// Count active players in `turn_mode_ptr[+8]` (`0x080308BC`).
pub fn buildConnectedLinkMaskFrom8() callconv(.c) void {
    if (!abi.enter(0x080308BC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, buildConnectedLinkMaskFrom8Native()));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = 0x0;
            rt.r[4] = 0x0;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerMask8BitSet, 0x080308CB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = @as(u8, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = rt.r[5] << 24;
            rt.r[1] = 0x80 << 17;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = rt.r[0] >> 24;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[5])));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Count connected players `0..3` via `isLinkPlayerConnectedNative`, storing & returning count in `turn_mode_ptr[+7]` (`0x080308EC`).
pub fn countConnectedLinkPlayersNative() i8 {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 7, 0);
    for (0..4) |i| {
        if (isLinkPlayerConnectedNative(@intCast(i))) {
            const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
            mem.writeU8(tm_cur +% 7, mem.readU8(tm_cur +% 7) +% 1);
        }
    }
    return @bitCast(mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 7));
}
/// Count connected players into `turn_mode_ptr[+7]` (`0x080308EC`).
pub fn countConnectedLinkPlayers() callconv(.c) void {
    if (!abi.enter(0x080308EC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, countConnectedLinkPlayersNative()));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            abi.write8(rt.r[1] +% 0x7, 0);
            rt.r[4] = 0x0;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerConnected, 0x08030903)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = @as(u8, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x7), 0x1, true);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(2);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 0x7)));
            popRegsSeq(&.{4});
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Enqueue `payload_len` bytes from `pkt_ptr` with `0x4FFF` header & checksum into `link_send_ring_buf` (`0x0803093C`).
pub fn enqueueLinkSendPacketNative(pkt_ptr: u32, payload_len: u16) i32 {
    const halfwords: i32 = @intCast(payload_len >> 1);
    var tail: u32 = mem.readU16(types.addr.link_send_tail_idx);
    var checksum: u16 = @truncate(@as(u32, @intCast(halfwords)) +% 0x4FFF);

    mem.writeU16(types.addr.link_send_ring_buf +% (tail << 1), 0x4FFF);
    tail = (tail +% 1) & 0x1FF;
    if (tail == mem.readU16(types.addr.link_send_head_idx)) return -1;

    mem.writeU16(types.addr.link_send_ring_buf +% (tail << 1), @truncate(@as(u32, @intCast(halfwords))));
    tail = (tail +% 1) & 0x1FF;
    if (tail == mem.readU16(types.addr.link_send_head_idx)) return -1;

    if (halfwords > 0) {
        var i: i32 = 0;
        while (i < halfwords) : (i += 1) {
            const w = mem.readU16(pkt_ptr +% (@as(u32, @intCast(i)) << 1));
            checksum = @truncate(@as(u32, w) *% @as(u32, @intCast(i + 1)) +% checksum);
        }
    }

    mem.writeU16(types.addr.link_send_ring_buf +% (tail << 1), checksum);
    tail = (tail +% 1) & 0x1FF;
    if (tail == mem.readU16(types.addr.link_send_head_idx)) return -1;

    if (halfwords > 0) {
        var i: i32 = 0;
        while (i < halfwords) : (i += 1) {
            const w = mem.readU16(pkt_ptr +% (@as(u32, @intCast(i)) << 1));
            mem.writeU16(types.addr.link_send_ring_buf +% (tail << 1), w);
            tail = (tail +% 1) & 0x1FF;
            if (tail == mem.readU16(types.addr.link_send_head_idx)) return -1;
        }
    }

    mem.writeU16(types.addr.link_send_tail_idx, @truncate(tail));
    return halfwords;
}
/// Enqueue packet into `link_send_ring_buf` (`0x0803093C`).
pub fn enqueueLinkSendPacket() callconv(.c) void {
    if (!abi.enter(0x0803093C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(enqueueLinkSendPacketNative(rt.r[0], @truncate(rt.r[1])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[1] << 16;
            rt.r[3] = types.addr.link_send_tail_idx;
            rt.cpuAdd(&rt.r[5], abi.read16(rt.r[3]), 0x0, true);
            rt.r[6] = rt.r[1] >> 17;
            rt.r[1] = 0x4FFF;
            rt.cpuAdd(&rt.r[7], rt.r[6], rt.r[1], true);
            rt.r[2] = types.addr.link_send_ring_buf;
            abi.write16((rt.r[5] << 1) +% rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[4] = 0x1FF;
            rt.r[5] = rt.r[5] & rt.r[4];
            rt.r[0] = types.addr.link_send_head_idx;
            rt.r[1] = abi.read16(rt.r[0]);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 1, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(14);
            rt.r[0] = (rt.r[5] << 1) +% rt.r[8];
            abi.write16(rt.r[0], @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[5] = rt.r[5] & rt.r[4];
            rt.r[0] = abi.read16(rt.r[9]);
            rt.r[2] = rt.r[5] << 1;
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x1, true);
            rt.r[12] = rt.r[3];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(3);
            rt.r[3] = 0x0;
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(2);
            rt.r[4] = rt.r[10];
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0], @truncate(rt.r[7]));
            rt.r[1] = 0x1FF;
            rt.r[5] = rt.r[1] & rt.r[12];
            rt.r[0] = abi.read16(rt.r[9]);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 1;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            rt.r[0] = abi.read16(rt.r[4]) *% rt.r[1];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[7] = @as(u16, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 7;
            continue :blk 6;
        },
        8 => {
            abi.fetches(3);
            rt.r[3] = 0x0;
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 10;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[12] = rt.r[8];
            rt.r[8] = rt.r[1];
            rt.r[4] = rt.r[10];
            rt.r[7] = rt.r[9];
            continue :blk 11;
        },
        10 => {
            abi.fetches(2);
            rt.r[1] = types.addr.link_send_tail_idx;
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.r[0] = (rt.r[5] << 1) +% rt.r[12];
            rt.r[1] = abi.read16(rt.r[4]);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.write16(rt.r[1], @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            continue :blk 3;
        },
        13 => {
            abi.fetches(10);
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[5] = rt.r[5] & rt.r[8];
            rt.r[0] = abi.read16(rt.r[7]);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 11;
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Dequeue packet for `player_slot` into `out_buf`, verifying header & checksum; returns byte length or `-2`/`-3`/`-4` (`0x08030A20`).
pub fn dequeueLinkRecvPacketNative(player_slot: i8, out_buf: u32) i16 {
    const slot_off: u32 = @bitCast(@as(i32, player_slot) *% 2);
    const rd_addr = types.addr.link_recv_read_idx +% slot_off;
    const wr_addr = types.addr.link_recv_write_idx +% slot_off;
    const ring_base = types.addr.link_recv_ring_buf +% slot_off;

    if (mem.readU16(rd_addr) == mem.readU16(wr_addr)) return -2;

    if (mem.readU16(ring_base +% (@as(u32, mem.readU16(rd_addr)) << 3)) != 0x4FFF) {
        if (mem.readU16(rd_addr) == mem.readU16(wr_addr)) return -4;
        while (true) {
            const next_rd = (mem.readU16(rd_addr) +% 1) & 0x3FF;
            mem.writeU16(rd_addr, next_rd);
            if (mem.readU16(ring_base +% (@as(u32, next_rd) << 3)) == 0x4FFF) {
                if (next_rd != mem.readU16(wr_addr)) break;
            }
            if (next_rd == mem.readU16(wr_addr)) return -4;
        }
    }

    const rd = mem.readU16(rd_addr);
    const wr = mem.readU16(wr_addr);
    const diff: u16 = if (wr >= rd) wr -% rd else wr -% (rd +% 0xFC00);
    const avail: i32 = @as(i16, @bitCast(diff));
    if (avail <= 1) return -4;

    const len_idx: u16 = if (rd +% 1 > 0x3FF) 0 else rd +% 1;
    const word_count_u16 = mem.readU16(ring_base +% (@as(u32, len_idx) << 3));
    const word_count: i32 = @as(i16, @bitCast(word_count_u16));
    if (word_count > 0x80) {
        mem.writeU16(rd_addr, (mem.readU16(rd_addr) +% 1) & 0x3FF);
        return -4;
    }

    if (word_count + 3 > avail) return -2;

    var cur_rd: u16 = (mem.readU16(rd_addr) +% 2) & 0x3FF;
    mem.writeU16(rd_addr, cur_rd);
    const expected_csum = mem.readU16(ring_base +% (@as(u32, cur_rd) << 3));
    cur_rd = (cur_rd +% 1) & 0x3FF;
    mem.writeU16(rd_addr, cur_rd);

    var csum: u16 = @truncate(@as(u32, @bitCast(word_count +% 0x4FFF)));
    if (word_count > 0) {
        var i: i32 = 0;
        while (i < word_count) : (i += 1) {
            const w = mem.readU16(ring_base +% (@as(u32, cur_rd) << 3));
            csum = @truncate(@as(u32, w) *% @as(u32, @intCast(i + 1)) +% csum);
            mem.writeU16(out_buf +% (@as(u32, @intCast(i)) << 1), w);
            cur_rd = (cur_rd +% 1) & 0x3FF;
            mem.writeU16(rd_addr, cur_rd);
        }
    }

    if (csum != expected_csum) return -3;
    return @bitCast(@as(u16, @truncate(@as(u32, word_count_u16) << 1)));
}
/// Dequeue packet from `link_recv_ring_buf` (`0x08030A20`).
pub fn dequeueLinkRecvPacket() callconv(.c) void {
    if (!abi.enter(0x08030A20)) return;
    if (comptime hal.config.is_native) {
        const res = dequeueLinkRecvPacketNative(@bitCast(@as(u8, @truncate(rt.r[0]))), rt.r[1]);
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.write32(rt.r[13], rt.r[1]);
            rt.r[0] = rt.r[0] << 24;
            rt.r[8] = 0x0;
            rt.r[3] = types.addr.link_recv_read_idx;
            rt.r[10] = rt.r[0] >> 24;
            rt.r[4] = rt.asrConst(rt.r[0], 23);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[6], rt.r[4], types.addr.link_recv_write_idx, true);
            rt.r[2] = abi.read16(rt.r[5]);
            rt.r[0] = abi.read16(rt.r[6]);
            rt.r[9] = rt.r[3];
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read16(rt.r[5]) << 3;
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], types.addr.link_recv_ring_buf, true);
            rt.r[1] = abi.read16(rt.r[1]);
            rt.r[7] = 0x4FFF;
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[5]);
            rt.r[0] = abi.read16(rt.r[6]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        4 => {
            abi.fetches(12);
            rt.r[2] = rt.r[10] << 24;
            rt.r[0] = rt.asrConst(rt.r[2], 23);
            rt.cpuAdd(&rt.r[4], rt.r[0], types.addr.link_recv_write_idx, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[9], true);
            rt.r[1] = abi.read16(rt.r[4]);
            rt.r[0] = abi.read16(rt.r[3]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) continue :blk 9;
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 2, true);
            continue :blk 10;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.r[12] = types.addr.link_recv_ring_buf;
            rt.r[5] = 0x3FF;
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 4, true);
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFFFFFC00, true);
            rt.r[0] = abi.read16(rt.r[4]);
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            rt.r[0] = abi.read16(rt.r[4]);
            rt.r[1] = abi.read16(rt.r[3]);
            continue :blk 13;
        },
        10 => {
            abi.fetches(12);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        11 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x1, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[0] = rt.r[5] & abi.read16(rt.r[2]);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[0] = (abi.read16(rt.r[2]) << 3) +% rt.r[3] +% rt.r[12];
            rt.cpuSub(null, abi.read16(rt.r[0]), rt.r[7], true);
            if (!rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        12 => {
            continue :blk 10;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = @as(u32, @as(u16, @truncate(rt.r[0]))) << 16;
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 11;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.r[1] = rt.asrConst(rt.r[0], 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 18;
            continue :blk 7;
        },
        17 => {
            continue :blk 7;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = rt.asrConst(rt.r[2], 23);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[9], true);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[4]), 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x3FF, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 20;
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[4]), 0x1, true);
            rt.r[0] = @as(u16, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(2);
            rt.r[0] = 0x0;
            continue :blk 21;
        },
        21 => {
            abi.fetches(11);
            rt.r[4] = rt.asrConst(rt.r[2], 23);
            rt.r[0] = (rt.r[0] << 3) +% rt.r[4] +% types.addr.link_recv_ring_buf;
            rt.r[0] = abi.read16(rt.r[0]);
            rt.r[10] = rt.r[0];
            rt.r[6] = rt.asrConst(rt.r[0] << 16, 16);
            rt.cpuSub(null, rt.r[6], 0x80, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 23;
            continue :blk 22;
        },
        22 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[9], true);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[1]), 0x1, true);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[0] = 0x3FF & abi.read16(rt.r[1]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            continue :blk 7;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x3, true);
            rt.r[0] = rt.asrConst(rt.r[5], 16);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 24;
            continue :blk 5;
        },
        24 => {
            abi.fetches(26);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[9], true);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x2, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[12] = 0x3FF;
            rt.r[0] = rt.r[12] & abi.read16(rt.r[2]);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[9] = abi.read16((abi.read16(rt.r[2]) << 3) +% rt.r[4] +% types.addr.link_recv_ring_buf);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x1, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[0] = rt.r[12] & abi.read16(rt.r[2]);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x4FFF, true);
            rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[8])));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = @as(u16, @truncate(rt.r[0]));
            rt.r[1] = 0x0;
            rt.cpuSub(null, rt.r[1], rt.r[6], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 26;
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            rt.r[7] = types.addr.link_recv_ring_buf;
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.r[4] = abi.read32(rt.r[13]);
            continue :blk 27;
        },
        26 => {
            abi.fetches(2);
            rt.cpuSub(null, rt.r[8], rt.r[9], true);
            if (!rt.CPU_Z) continue :blk 29;
            continue :blk 28;
        },
        27 => {
            abi.fetches(23);
            rt.r[0] = abi.read16((abi.read16(rt.r[3]) << 3) +% rt.r[5] +% rt.r[7]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            rt.r[0] = (rt.r[0] *% rt.r[2]) +% rt.r[8];
            rt.r[8] = @as(u16, @truncate(rt.r[0]));
            rt.r[0] = abi.read16((abi.read16(rt.r[3]) << 3) +% rt.r[5] +% rt.r[7]);
            abi.write16(rt.r[4], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[3]), 0x1, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.r[0] = rt.r[12] & abi.read16(rt.r[3]);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[6], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 27;
            continue :blk 26;
        },
        28 => {
            abi.fetches(4);
            rt.r[0] = rt.asrConst(rt.r[10] << 17, 16);
            continue :blk 10;
        },
        29 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 3, true);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn sendLinkSyncWordValueNative(word: u16, start_tm3: i32) i32 {
    if (@as(i32, @bitCast(mem.readU32(types.addr.link_sio_status))) > 3) return -4;
    while (true) {
        mem.writeU16(types.addr.reg_siomlt_send, word);
        if (mem.readU16(types.addr.reg_siomlt_send) == word) break;
    }
    if (mem.readU32(types.addr.link_sio_status) == 0) {
        const cfg = mem.readU32(types.addr.link_sio_cfg_ptr);
        const should_kick = (mem.readU16(cfg +% 0xA) == 0) or
            (mem.readU32(types.addr.link_sio_state_88) == 0) or
            (start_tm3 < 0);
        if (should_kick) {
            const reload: u32 = if ((mem.readU32(types.addr.link_sio_flags) & 0x800) != 0)
                mem.readU32(types.addr.link_timeout_table +% (mem.readU32(types.addr.link_sio_state_98) << 2))
            else
                0;
            if (reload != 0) {
                startLinkTm3TimerNative(@truncate(reload));
            } else {
                mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | 0x6080));
            }
        }
    }
    mem.writeU32(types.addr.link_sio_state_88, 1);
    return 5;
}

/// Write `*word_ptr` to `REG_SIOMLT_SEND` (polling echo) and kick `REG_SIOCNT` or TM3 (`0x08030C28`).
pub fn sendLinkSyncWordNative(word_ptr: u32, start_tm3: i32) i32 {
    if (@as(i32, @bitCast(mem.readU32(types.addr.link_sio_status))) > 3) return -4;
    return sendLinkSyncWordValueNative(mem.readU16(word_ptr), start_tm3);
}
/// Send link sync word via `REG_SIOMLT_SEND` (`0x08030C28`).
pub fn sendLinkSyncWord() callconv(.c) void {
    if (!abi.enter(0x08030C28)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(sendLinkSyncWordNative(rt.r[0], @bitCast(rt.r[1])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[3] = types.addr.link_sio_status;
            rt.r[1] = abi.read32(rt.r[3]);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(2);
            rt.r[1] = types.addr.reg_siomlt_send;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, 4, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1]);
            rt.r[5] = abi.read16(rt.r[2]);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = 0x0;
            rt.r[0] = abi.read16(abi.read32(types.addr.link_sio_cfg_ptr) +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = 0x1;
            abi.write32(types.addr.link_sio_state_88, rt.r[0]);
            rt.r[0] = 0x5;
            continue :blk 4;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(types.addr.link_sio_state_88);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        9 => {
            abi.fetches(2);
            rt.r[1] = 0x1;
            continue :blk 12;
        },
        10 => {
            abi.fetches(2);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 12;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(types.addr.link_sio_flags);
            rt.r[1] = 0x80 << 4;
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        12 => {
            abi.fetches(2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 11;
        },
        13 => {
            continue :blk 11;
        },
        14 => {
            abi.fetches(7);
            rt.r[1] = types.addr.link_timeout_table;
            rt.r[0] = abi.read32(types.addr.link_sio_state_98) << 2;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0]);
            continue :blk 16;
        },
        15 => {
            abi.fetches(2);
            rt.r[1] = 0x0;
            continue :blk 16;
        },
        16 => {
            abi.fetches(2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(startLinkTm3Timer, 0x08030CBD)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(9);
            rt.r[2] = types.addr.reg_siocnt;
            rt.r[0] = abi.read32(types.addr.link_sio_baud_bits);
            rt.r[3] = 0xC1 << 7;
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = rt.r[0] | rt.r[1];
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            continue :blk 7;
        },
        19 => {
            continue :blk 7;
        },
        else => unreachable,
    }
}

/// Read 4 player words from `link_recv_ring_buf` (or `0x7FFF` if `link_sio_state_90 == 1` / ring empty) (`0x08030CE8`).
pub fn readLinkRecvFrameWordsNative(unused_r0: u32, out_words_ptr: u32) i32 {
    _ = unused_r0;
    if (mem.readU32(types.addr.link_sio_state_90) == 1) {
        for (0..4) |i| mem.writeU16(out_words_ptr +% (@as(u32, @intCast(i)) << 1), 0x7FFF);
        return 5;
    }
    for (0..4) |i| {
        const off: u32 = @as(u32, @intCast(i)) << 1;
        if (mem.readU16(types.addr.link_recv_read_idx +% off) == mem.readU16(types.addr.link_recv_write_idx +% off)) {
            for (0..4) |j| mem.writeU16(out_words_ptr +% (@as(u32, @intCast(j)) << 1), 0x7FFF);
            return -1;
        }
    }
    for (0..4) |i| {
        const off: u32 = @as(u32, @intCast(i)) << 1;
        const rd_addr = types.addr.link_recv_read_idx +% off;
        const rd = mem.readU16(rd_addr);
        const w = mem.readU16(types.addr.link_recv_ring_buf +% off +% (@as(u32, rd) << 3));
        mem.writeU16(out_words_ptr +% off, w);
        mem.writeU16(rd_addr, (rd +% 1) & 0x3FF);
    }
    return 5;
}
/// Read 4 link frame words from receive rings (`0x08030CE8`).
pub fn readLinkRecvFrameWords() callconv(.c) void {
    if (!abi.enter(0x08030CE8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(readLinkRecvFrameWordsNative(rt.r[0], rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(types.addr.link_sio_state_90);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[4] = 0x0;
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x2, true);
            rt.r[5] = types.addr.link_recv_write_idx;
            rt.r[2] = types.addr.link_recv_read_idx;
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = 0x7FFF;
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = abi.read16(rt.r[5]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 6;
        },
        4 => {
            abi.fetches(2);
            rt.r[0] = 0x5;
            continue :blk 7;
        },
        5 => {
            abi.fetches(12);
            rt.r[1] = 0x7FFF;
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write16(rt.r[3], @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], 0, 1, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        8 => {
            abi.fetches(5);
            rt.r[4] = 0x0;
            rt.r[5] = types.addr.link_recv_ring_buf;
            rt.r[6] = 0x3FF;
            rt.r[2] = types.addr.link_recv_read_idx;
            continue :blk 9;
        },
        9 => {
            abi.fetches(18);
            rt.r[1] = (rt.r[4] << 1) +% (abi.read16(rt.r[2]) << 3) +% rt.r[5];
            abi.write16(rt.r[3], abi.read16(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2]), 0x1, true);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.r[0] = rt.r[6] & abi.read16(rt.r[2]);
            abi.write16(rt.r[2], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 9;
            continue :blk 4;
        },
        else => unreachable,
    }
}

fn spawnWaitProcAndEnterPhase2(comptime ret_addr: u32) void {
    rt.r[0] = types.addr.link_wait_proc_def;
    rt.r[1] = 0;
    _ = callAbiPreservingLr(low_peel_3.func_080131E0, ret_addr);
    mem.writeU16(mem.readU32(types.addr.turn_mode_ptr) +% 4, 2);
}

/// Poll link watchdog, dequeue & dispatch incoming packets (`0x04`/`0x2C`/`0x35..0x3F`/`0x84`/`0x86`), and send local actions (`0x08030DF8`).
pub fn processLinkIncomingPacketsNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    if (mem.readU16(tm +% 4) <= 4 or mem.readU8(tm +% 1) == 0) return;

    mem.writeU8(tm +% 0x1A, mem.readU8(tm +% 0x1A) +% 1);
    const tm1 = mem.readU32(types.addr.turn_mode_ptr);
    if (mem.readU16(tm1 +% 4) == 6) {
        if (mem.readU8(tm1 +% 0x1A) > 60) {
            const slot: i8 = @bitCast(mem.readU8(tm1 +% 6));
            mem.writeU8(tm1 +% 0xA +% @as(u32, @bitCast(@as(i32, slot))), 0);
            spawnWaitProcAndEnterPhase2(0x08031345);
            return;
        }
        if (mem.readU8(tm1 +% 1) != 0) {
            const ok = tickLinkConnectionWatchdogNative();
            if (ok == 0) {
                const tm_w = mem.readU32(types.addr.turn_mode_ptr);
                const slot: i8 = @bitCast(mem.readU8(tm_w +% 6));
                mem.writeU8(tm_w +% 0xA +% @as(u32, @bitCast(@as(i32, slot))), 0);
                spawnWaitProcAndEnterPhase2(0x08031345);
                return;
            }
        }
        const tm_chk = mem.readU32(types.addr.turn_mode_ptr);
        if (mem.readU8(tm_chk +% 1) == 2) {
            const rb = mem.readU32(types.addr.link_ring_buf_ptr);
            if (mem.readU8(tm_chk +% 0x1B) > 120 or mem.readU8(rb +% 4) == mem.readU8(rb +% 5)) {
                const slot: i8 = @bitCast(mem.readU8(tm_chk +% 6));
                mem.writeU8(tm_chk +% 0xA +% @as(u32, @bitCast(@as(i32, slot))), 0);
                spawnWaitProcAndEnterPhase2(0x08031345);
                return;
            }
        }
        for (0..4) |p_usize| {
            const p: u32 = @intCast(p_usize);
            if (mem.readU8(tm_chk +% 0x16 +% p) > 60) {
                mem.writeU8(tm_chk +% 0xA +% p, 0);
                spawnWaitProcAndEnterPhase2(0x08031345);
                return;
            }
        }
    }

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    const submode = mem.readU8(tm2 +% 1);
    if (submode == 1) {
        const local_slot: i8 = @bitCast(mem.readU8(tm2 +% 6));
        const local_shift: u32 = @as(u32, @bitCast(@as(i32, local_slot))) & 0xFF;
        mem.writeU8(tm2 +% 0x1C, mem.readU8(tm2 +% 0x1C) | @as(u8, @truncate(rt.armLsl(1, local_shift))));

        for (0..4) |p_usize| {
            const p: i8 = @intCast(p_usize);
            while (true) {
                const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
                const pkt = tm_cur +% 0x2C;
                const pkt_len = dequeueLinkRecvPacketNative(p, pkt);
                if (pkt_len <= 0) break;

                if (pkt_len == 0x1A or pkt_len == 0x86) {
                    const tag = mem.readU8(pkt);
                    if (tag == 0x2C) {
                        const name_dst = types.addr.link_lobby_player_names +% (@as(u32, @intCast(p_usize)) *% 13);
                        for (0..13) |b| {
                            mem.writeU8(name_dst +% @as(u32, @intCast(b)), mem.readU8(tm_cur +% 0x32 +% @as(u32, @intCast(b))));
                        }
                        if (!isLinkPlayerConnectedNative(p)) {
                            const tm_h = mem.readU32(types.addr.turn_mode_ptr);
                            if (mem.readU8(tm_h +% 0) == mem.readU8(pkt +% 2) and mem.readU16(tm_h +% 4) <= 5) {
                                if (mem.readU8(tm_h +% 6) == 0) {
                                    mem.writeU8(types.addr.link_pkt_scratch_buf, 0x36);
                                    mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_h +% 6));
                                    mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, @intCast(p_usize));
                                    _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                                }
                                break;
                            }
                        }
                        if (!isLinkPlayerConnectedNative(p)) {
                            const tm_h = mem.readU32(types.addr.turn_mode_ptr);
                            if (mem.readU8(tm_h +% 6) == 0) {
                                const reply_tag: u8 = if (mem.readU8(tm_h +% 0) == mem.readU8(pkt +% 2)) 0x35 else 0x37;
                                mem.writeU8(types.addr.link_pkt_scratch_buf, reply_tag);
                                mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_h +% 6));
                                mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, @intCast(p_usize));
                                _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                            }
                        } else {
                            const tm_h = mem.readU32(types.addr.turn_mode_ptr);
                            if (mem.readU8(tm_h +% 6) == 0) {
                                mem.writeU8(types.addr.link_pkt_scratch_buf, 0x36);
                                mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_h +% 6));
                                mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, @intCast(p_usize));
                                _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                            }
                        }
                    } else if (tag == 0x3F) {
                        const sender = mem.readU8(pkt +% 1);
                        const my_slot: i8 = @bitCast(mem.readU8(tm_cur +% 6));
                        if (@as(i32, sender) != @as(i32, my_slot)) {
                            const seq = mem.readU16(pkt +% 2);
                            const expected = mem.readU16(tm_cur +% 0x24 +% (@as(u32, sender) << 1));
                            if (seq == expected) {
                                turn.cycle.enqueueRemoteActionCommandPacketNative(pkt);
                                const tm_a = mem.readU32(types.addr.turn_mode_ptr);
                                mem.writeU8(types.addr.link_pkt_scratch_buf, 0x3E);
                                mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_a +% 6));
                                mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, mem.readU16(tm_a +% 0x24 +% (@as(u32, sender) << 1)) +% 1);
                                _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                            } else {
                                mem.writeU8(types.addr.link_pkt_scratch_buf, 0x3E);
                                mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm_cur +% 6));
                                mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, expected);
                                _ = enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
                                continue;
                            }
                        }
                    }
                } else if (pkt_len == 0x84) {
                    if (mem.readU8(pkt) == 0x3B) {
                        mergeLinkArmySaveRecordsNative(@intCast(p_usize), pkt +% 4);
                        const sender = mem.readU8(pkt +% 1);
                        const ack_bit: u8 = @truncate(rt.armLsl(1, sender));
                        mem.writeU8(types.addr.link_player_ack_mask, mem.readU8(types.addr.link_player_ack_mask) | ack_bit);
                    }
                } else if (pkt_len == 4) {
                    const tag = mem.readU8(pkt);
                    if (tag >= 0x35 and tag <= 0x3E) {
                        switch (tag) {
                            0x35 => {
                                const target_s: i8 = @bitCast(mem.readU8(pkt +% 2));
                                if (!isLinkPlayerConnectedNative(target_s)) {
                                    const tm_p = mem.readU32(types.addr.turn_mode_ptr);
                                    mem.writeU8(tm_p +% 0xA +% mem.readU16(pkt +% 2), 2);
                                }
                            },
                            0x36 => {
                                const target = mem.readU16(pkt +% 2);
                                mem.writeU8(tm_cur +% 0xA +% target, 5);
                                mem.writeU8(tm_cur +% 9, mem.readU8(tm_cur +% 9) | @as(u8, @truncate(rt.armLsl(1, target & 0xFF))));
                                mem.writeU8(tm_cur +% 0x16 +% target, 0);
                            },
                            0x37 => {
                                const target_s: i8 = @bitCast(mem.readU8(pkt +% 2));
                                if (!isLinkPlayerConnectedNative(target_s)) {
                                    const tm_p = mem.readU32(types.addr.turn_mode_ptr);
                                    const host_slot = (mem.readU16(tm_p +% 2) & 0x30) >> 4;
                                    mem.writeU8(tm_p +% 0xA +% host_slot, 2);
                                    mem.writeU8(tm_p +% 0xA +% mem.readU16(pkt +% 2), 2);
                                }
                            },
                            0x38 => {
                                mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
                                const sender = mem.readU8(pkt +% 1);
                                mem.writeU8(tm_cur +% 0xA +% sender, 0);
                                mem.writeU8(tm_cur +% 9, mem.readU8(tm_cur +% 9) & ~@as(u8, @truncate(rt.armLsl(1, sender))));
                            },
                            0x39 => {
                                if (mem.readU16(types.addr.turn_phase) == 5) {
                                    rt.r[0] = mem.readU8(pkt +% 1);
                                    _ = callAbiPreservingLr(battle.legacy_wrap.func_08030DC8, 0x080310BB);
                                }
                            },
                            0x3A => {
                                const ready_bit: u8 = @truncate(rt.armLsl(1, @intCast(p_usize)));
                                mem.writeU8(types.addr.link_player_ready_mask, mem.readU8(types.addr.link_player_ready_mask) | ready_bit);
                            },
                            0x3B, 0x3C, 0x3D => {},
                            0x3E => {
                                const sender = mem.readU8(pkt +% 1);
                                const my_slot: i8 = @bitCast(mem.readU8(tm_cur +% 6));
                                if (mem.readU8(types.addr.ai_turn_flag_48c4) != 0 and @as(i32, sender) != @as(i32, my_slot)) {
                                    if (mem.readU16(pkt +% 2) == mem.readU16(tm_cur +% 0x22) +% 1) {
                                        const ack_bit: u8 = @truncate(rt.armLsl(1, @intCast(p_usize)));
                                        mem.writeU8(tm_cur +% 0x1C, mem.readU8(tm_cur +% 0x1C) | ack_bit);
                                    }
                                }
                                if (@as(i32, sender) == @as(i32, my_slot)) continue;
                            },
                            else => unreachable,
                        }
                    }
                }
                break;
            }
        }

        const tm3 = mem.readU32(types.addr.turn_mode_ptr);
        const timer_1d = mem.readU8(tm3 +% 0x1D);
        if (timer_1d == 0) {
            if (mem.readU8(tm3 +% 0x1E) > 60) {
                spawnWaitProcAndEnterPhase2(0x0803121D);
                return;
            }
            rt.r[13] -%= 4;
            const seq_ptr = rt.r[13];
            const out_pkt = turn.cycle.popLocalActionCommandPacketNative(seq_ptr);
            const out_len: u16 = @truncate(mem.readU32(seq_ptr) +% 6);
            rt.r[13] +%= 4;
            if (out_pkt != 0) {
                const sent = enqueueLinkSendPacketNative(out_pkt, out_len);
                const tm4 = mem.readU32(types.addr.turn_mode_ptr);
                mem.writeU8(tm4 +% 0x1D, timer_1d);
                mem.writeU8(tm4 +% 0x1E, mem.readU8(tm4 +% 0x1E) +% 1);
                if (@as(i16, @truncate(sent)) > 0) {
                    mem.writeU8(types.addr.ai_turn_flag_48c4, 1);
                }
            }
        }

        if (mem.readU8(types.addr.ai_turn_flag_48c4) != 0) {
            const tm5 = mem.readU32(types.addr.turn_mode_ptr);
            const conn_mask = mem.readU8(tm5 +% 9);
            if ((mem.readU8(tm5 +% 0x1C) & conn_mask) == conn_mask) {
                mem.writeU16(tm5 +% 0x22, mem.readU16(tm5 +% 0x22) +% 1);
                const tx_head = mem.readU8(tm5 +% 0x1AAC);
                mem.writeU8(tm5 +% (@as(u32, tx_head) *% 0x88) +% 0x12C, 0);
                mem.writeU8(tm5 +% 0x1AAC, (tx_head +% 1) & 0x1F);
                mem.writeU8(types.addr.ai_turn_flag_48c4, 0);
                mem.writeU8(tm5 +% 0x1C, 0);
                mem.writeU8(tm5 +% 0x1E, 0);
                mem.writeU8(tm5 +% 0x1D, 0);
                return;
            }
        }
        const tm6 = mem.readU32(types.addr.turn_mode_ptr);
        mem.writeU8(tm6 +% 0x1D, (mem.readU8(tm6 +% 0x1D) +% 1) & 0xF);
    } else if (submode == 2 or submode == 3) {
        if (mem.readU8(tm2 +% 6) == 0) {
            const rb = mem.readU32(types.addr.link_ring_buf_ptr);
            _ = sendLinkSyncWordNative(rb +% 6, 1);
            mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 6, 0x5FFF);
        }
    }
}
/// Poll watchdog and dispatch incoming link packets (`0x08030DF8`).
pub fn processLinkIncomingPackets() callconv(.c) void {
    if (!abi.enter(0x08030DF8)) return;
    if (comptime hal.config.is_native) {
        processLinkIncomingPacketsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{7});
            rt.r[13] -%= 0x4;
            rt.r[7] = types.addr.turn_mode_ptr;
            rt.r[2] = abi.read32(rt.r[7]);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            continue :blk 5;
        },
        3 => {
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[2] +% 0x1A), 0x1, true);
            abi.write8(rt.r[2] +% 0x1A, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7]);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(12);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1A);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7]);
            rt.cpuAdd(&rt.r[2], abi.read8(rt.r[1] +% 0x1), 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[1] +% 0x6)));
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 14;
            continue :blk 13;
        },
        10 => {
            continue :blk 15;
        },
        11 => {
            abi.fetches(10);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[1] +% 0x6)));
            rt.r[2] = rt.armLsl(rt.r[2], rt.r[0] & 0xFF);
            rt.r[2] = rt.r[2] | abi.read8(rt.r[1] +% 0x1C);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[2]));
            rt.r[6] = 0x0;
            continue :blk 16;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = 0x0;
            abi.write8(rt.r[1], 0);
            continue :blk 17;
        },
        13 => {
            abi.fetches(2);
            if (!abi.call(tickLinkConnectionWatchdog, 0x08030E43)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(8);
            rt.r[7] = types.addr.turn_mode_ptr;
            rt.r[2] = abi.read32(rt.r[7]);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) continue :blk 22;
            continue :blk 21;
        },
        16 => {
            abi.fetches(9);
            rt.r[4] = rt.r[6] << 24;
            rt.r[0] = rt.asrConst(rt.r[4], 24);
            rt.r[5] = types.addr.turn_mode_ptr;
            rt.cpuAdd(&rt.r[1], abi.read32(rt.r[5]), 0x2C, true);
            if (!abi.call(dequeueLinkRecvPacket, 0x08030EDF)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = types.addr.link_wait_proc_def;
            rt.r[1] = 0x0;
            if (!abi.call(low_peel_3.func_080131E0, 0x08031345)) return;
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.r[2] = rt.r[0] >> 24;
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) continue :blk 14;
            continue :blk 25;
        },
        19 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 27;
            continue :blk 26;
        },
        20 => {
            abi.fetches(6);
            rt.r[6] = 0x0;
            rt.r[2] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x16, true);
            continue :blk 28;
        },
        21 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 29;
        },
        23 => {
            abi.fetches(6);
            rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[8] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 31;
            continue :blk 30;
        },
        24 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            continue :blk 32;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7]);
            rt.r[1] = @bitCast(abi.signExtend8(abi.read8(rt.r[0] +% 0x6)));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0], @truncate(rt.r[2]));
            continue :blk 17;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[2] +% 0x6)));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 12;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 34;
            continue :blk 33;
        },
        29 => {
            abi.fetches(6);
            rt.r[4] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[4]), 0x6, true);
            rt.r[1] = 0x1;
            if (!abi.call(sendLinkSyncWord, 0x0803131F)) return;
            continue :blk 35;
        },
        30 => {
            continue :blk 36;
        },
        31 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x1A, true);
            if (rt.CPU_Z) continue :blk 38;
            continue :blk 37;
        },
        32 => {
            abi.fetches(5);
            rt.r[0] = 0x2;
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 5;
        },
        33 => {
            continue :blk 39;
        },
        34 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 28;
            continue :blk 7;
        },
        35 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4]);
            abi.write16(rt.r[1] +% 0x6, 0x5FFF);
            continue :blk 5;
        },
        36 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 41;
            continue :blk 40;
        },
        37 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x1A, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 43;
            continue :blk 42;
        },
        38 => {
            abi.fetches(7);
            rt.r[5] = types.addr.turn_mode_ptr;
            rt.r[2] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x2C, true);
            if (rt.CPU_Z) continue :blk 45;
            continue :blk 44;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = 0x0;
            abi.write8(rt.r[0], 0);
            continue :blk 17;
        },
        40 => {
            continue :blk 16;
        },
        41 => {
            abi.fetches(8);
            rt.r[1] = types.addr.turn_mode_ptr;
            rt.r[2] = abi.read32(rt.r[1]);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1D);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) continue :blk 47;
            continue :blk 46;
        },
        42 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) continue :blk 49;
            continue :blk 48;
        },
        43 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x84, true);
            if (!rt.CPU_Z) continue :blk 51;
            continue :blk 50;
        },
        44 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if (rt.CPU_Z) continue :blk 53;
            continue :blk 52;
        },
        45 => {
            abi.fetches(8);
            rt.r[3] = 0x0;
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x32, true);
            rt.cpuAdd(&rt.r[2], rt.r[6] *% 0xD, types.addr.link_lobby_player_names, true);
            continue :blk 54;
        },
        46 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 56;
            continue :blk 55;
        },
        47 => {
            abi.fetches(6);
            rt.r[5] = types.addr.ai_turn_flag_48c4;
            rt.r[0] = abi.read8(rt.r[5]);
            rt.r[7] = types.addr.turn_mode_ptr;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 58;
            continue :blk 57;
        },
        48 => {
            continue :blk 59;
        },
        49 => {
            continue :blk 36;
        },
        50 => {
            continue :blk 60;
        },
        51 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[0], 0x86, true);
            if (rt.CPU_Z) continue :blk 38;
            continue :blk 61;
        },
        52 => {
            continue :blk 36;
        },
        53 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[2] +% 0x6)));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 63;
            continue :blk 62;
        },
        54 => {
            abi.fetches(8);
            abi.write8(rt.r[2], abi.read8(rt.r[5] +% rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 64;
        },
        55 => {
            abi.fetches(5);
            rt.r[0] = types.addr.link_wait_proc_def;
            rt.r[1] = 0x0;
            if (!abi.call(low_peel_3.func_080131E0, 0x0803121D)) return;
            continue :blk 65;
        },
        56 => {
            abi.fetches(4);
            rt.r[0] = rt.r[13];
            if (!abi.call(turn.cycle.popLocalActionCommandPacket, 0x0803122F)) return;
            continue :blk 66;
        },
        57 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(rt.r[7]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1C);
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            rt.r[2] = rt.r[1];
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) continue :blk 58;
            continue :blk 67;
        },
        58 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[7]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1D), 0x1, true);
            abi.write8(rt.r[1] +% 0x1D, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7]);
            rt.r[0] = 0xF & abi.read8(rt.r[1] +% 0x1D);
            abi.write8(rt.r[1] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 5;
        },
        59 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], abi.read32(rt.r[5]), 0x2C, true);
            rt.r[0] = abi.read8(rt.r[5]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x35, true);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 69;
            continue :blk 68;
        },
        60 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x2C, true);
            rt.r[2] = abi.read8(rt.r[4]);
            rt.cpuSub(null, rt.r[2], 0x3B, true);
            if (rt.CPU_Z) continue :blk 71;
            continue :blk 70;
        },
        61 => {
            continue :blk 36;
        },
        62 => {
            continue :blk 36;
        },
        63 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x24, true);
            rt.r[0] = abi.read16(rt.r[3] +% (rt.r[1] << 1));
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 73;
            continue :blk 72;
        },
        64 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[3], 0xC, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 54;
            continue :blk 74;
        },
        65 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(rt.r[7]);
            continue :blk 32;
        },
        66 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) continue :blk 47;
            continue :blk 75;
        },
        67 => {
            abi.fetches(30);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[4] +% 0x22), 0x1, true);
            rt.r[3] = 0x0;
            abi.write16(rt.r[4] +% 0x22, @truncate(rt.r[0]));
            rt.r[2] = 0x1AAC;
            rt.r[1] = abi.read8(rt.r[4] +% rt.r[2]);
            rt.r[0] = ((rt.r[1] << 4) +% rt.r[1]) << 3;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x96 << 1, true);
            abi.write8(rt.r[0], 0);
            rt.r[1] = abi.read32(rt.r[7]) +% rt.r[2];
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1]), 0x1, true);
            abi.write8(rt.r[1], @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7]) +% rt.r[2];
            rt.r[0] = 0x1F & abi.read8(rt.r[1]);
            abi.write8(rt.r[1], @truncate(rt.r[0]));
            abi.write8(rt.r[5], 0);
            rt.r[0] = abi.read32(rt.r[7]);
            abi.write8(rt.r[0] +% 0x1C, 0);
            abi.write8(rt.r[0] +% 0x1E, 0);
            abi.write8(rt.r[0] +% 0x1D, 0);
            continue :blk 5;
        },
        68 => {
            continue :blk 36;
        },
        69 => {
            abi.fetches(6);
            rt.r[0] = abi.read32((rt.r[0] << 2) +% 0x08031080);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803119C => continue :blk 81,
                0x080311C8 => continue :blk 82,
                0x08031160 => continue :blk 80,
                0x08031128 => continue :blk 79,
                0x080310A8 => continue :blk 76,
                0x08031114 => continue :blk 78,
                0x080311F8 => continue :blk 36,
                0x080310C0 => continue :blk 77,
                else => unreachable,
            }
        },
        70 => {
            continue :blk 36;
        },
        71 => {
            abi.fetches(5);
            rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[6])));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            if (!abi.call(mergeLinkArmySaveRecords, 0x0803104D)) return;
            continue :blk 83;
        },
        72 => {
            abi.fetches(12);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.write8(rt.r[0], 0x3E);
            abi.write8(rt.r[0] +% 0x1, abi.read8(rt.r[2] +% 0x6));
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.r[1] = abi.read16(rt.r[3] +% (rt.r[4] << 1));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.r[1] = 0x4;
            if (!abi.call(enqueueLinkSendPacket, 0x08030F5B)) return;
            continue :blk 84;
        },
        73 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(turn.cycle.enqueueRemoteActionCommandPacket, 0x08030F6B)) return;
            continue :blk 85;
        },
        74 => {
            abi.fetches(4);
            rt.r[0] = rt.asrConst(rt.r[8], 24);
            if (!abi.call(isLinkPlayerConnected, 0x08030FB5)) return;
            continue :blk 86;
        },
        75 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], abi.read32(rt.r[13]), 0x6, true);
            rt.r[1] = @as(u16, @truncate(rt.r[1]));
            if (!abi.call(enqueueLinkSendPacket, 0x08031241)) return;
            continue :blk 87;
        },
        76 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[0] = abi.read16(types.addr.turn_phase);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            continue :blk 88;
        },
        77 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(types.addr.ai_turn_flag_48c4);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 90;
            continue :blk 89;
        },
        78 => {
            abi.fetches(6);
            rt.r[0] = types.addr.link_player_ready_mask;
            rt.r[1] = rt.armLsl(0x1, rt.r[6] & 0xFF) | abi.read8(rt.r[0]);
            abi.write8(rt.r[0], @truncate(rt.r[1]));
            continue :blk 91;
        },
        79 => {
            abi.fetches(18);
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(types.addr.link_send_tail_idx, @truncate(rt.r[0]));
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[2]) +% 0xA +% abi.read8(rt.r[5] +% 0x1);
            abi.write8(rt.r[0], 0);
            rt.r[2] = abi.read32(rt.r[2]);
            rt.r[5] = abi.read8(rt.r[5] +% 0x1);
            rt.r[0] = rt.armLsl(0x1, rt.r[5] & 0xFF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x9) & ~rt.r[0];
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[1]));
            continue :blk 91;
        },
        80 => {
            abi.fetches(4);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[5] +% 0x2)));
            if (!abi.call(isLinkPlayerConnected, 0x08031169)) return;
            continue :blk 92;
        },
        81 => {
            abi.fetches(4);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[5] +% 0x2)));
            if (!abi.call(isLinkPlayerConnected, 0x080311A5)) return;
            continue :blk 93;
        },
        82 => {
            abi.fetches(18);
            rt.r[3] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[3]) +% 0xA +% abi.read16(rt.r[5] +% 0x2);
            rt.r[4] = 0x0;
            abi.write8(rt.r[1], 0x5);
            rt.r[2] = abi.read32(rt.r[3]);
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            rt.r[1] = rt.armLsl(0x1, rt.r[0] & 0xFF) | abi.read8(rt.r[2] +% 0x9);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[3]) +% 0x16 +% abi.read16(rt.r[5] +% 0x2);
            abi.write8(rt.r[0], 0);
            continue :blk 91;
        },
        83 => {
            abi.fetches(8);
            rt.r[2] = types.addr.link_player_ack_mask;
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.r[0] = rt.armLsl(0x1, rt.r[4] & 0xFF) | abi.read8(rt.r[2]);
            abi.write8(rt.r[2], @truncate(rt.r[0]));
            continue :blk 36;
        },
        84 => {
            continue :blk 16;
        },
        85 => {
            abi.fetches(11);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.write8(rt.r[0], 0x3E);
            rt.r[2] = abi.read32(rt.r[5]);
            abi.write8(rt.r[0] +% 0x1, abi.read8(rt.r[2] +% 0x6));
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuAdd(&rt.r[1], abi.read16(rt.r[2] +% 0x24 +% (rt.r[4] << 1)), 0x1, true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            continue :blk 94;
        },
        86 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 96;
            continue :blk 95;
        },
        87 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 16;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 98;
            continue :blk 97;
        },
        88 => {
            abi.fetches(2);
            if (rt.CPU_Z) continue :blk 100;
            continue :blk 99;
        },
        89 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(rt.r[2] +% 0x6)));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 90;
            continue :blk 101;
        },
        90 => {
            abi.fetches(6);
            rt.r[0] = @bitCast(abi.signExtend8(abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 0x6)));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 103;
            continue :blk 102;
        },
        91 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            continue :blk 36;
        },
        92 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 36;
            continue :blk 104;
        },
        93 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 36;
            continue :blk 105;
        },
        94 => {
            abi.fetches(3);
            rt.r[1] = 0x4;
            if (!abi.call(enqueueLinkSendPacket, 0x08031029)) return;
            continue :blk 106;
        },
        95 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[1]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) continue :blk 96;
            continue :blk 107;
        },
        96 => {
            abi.fetches(4);
            rt.r[0] = rt.asrConst(rt.r[8], 24);
            if (!abi.call(isLinkPlayerConnected, 0x08030FD5)) return;
            continue :blk 108;
        },
        97 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7]);
            abi.write8(rt.r[0] +% 0x1D, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(rt.r[7]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1E), 0x1, true);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.write8(types.addr.ai_turn_flag_48c4, 0x1);
            continue :blk 47;
        },
        98 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7]);
            abi.write8(rt.r[0] +% 0x1D, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(rt.r[7]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1E), 0x1, true);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 47;
        },
        99 => {
            continue :blk 36;
        },
        100 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            if (!abi.call(battle.legacy_wrap.func_08030DC8, 0x080310BB)) return;
            continue :blk 109;
        },
        101 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[2] +% 0x22), 0x1, true);
            rt.r[0] = @as(u16, @truncate(rt.r[0]));
            rt.r[5] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 90;
            continue :blk 110;
        },
        102 => {
            continue :blk 16;
        },
        103 => {
            continue :blk 91;
        },
        104 => {
            abi.fetches(17);
            rt.r[3] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[3]);
            rt.r[0] = (0x30 & abi.read16(rt.r[1] +% 0x2)) >> 4;
            rt.r[2] = 0x2;
            abi.write8(rt.r[1] +% 0xA +% rt.r[0], 0x2);
            rt.r[0] = abi.read32(rt.r[3]) +% 0xA +% abi.read16(rt.r[5] +% 0x2);
            abi.write8(rt.r[0], 0x2);
            rt.r[0] = abi.read16(abi.read32(rt.r[3]) +% 0x4);
            continue :blk 36;
        },
        105 => {
            abi.fetches(10);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[2]) +% 0xA +% abi.read16(rt.r[5] +% 0x2);
            abi.write8(rt.r[0], 0x2);
            rt.r[0] = abi.read16(abi.read32(rt.r[2]) +% 0x4);
            continue :blk 36;
        },
        106 => {
            continue :blk 36;
        },
        107 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 111;
            continue :blk 96;
        },
        108 => {
            abi.fetches(4);
            rt.r[0] = @as(u8, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 112;
            continue :blk 111;
        },
        109 => {
            continue :blk 36;
        },
        110 => {
            abi.fetches(7);
            rt.r[0] = rt.armLsl(0x1, rt.r[6] & 0xFF) | abi.read8(rt.r[2] +% 0x1C);
            abi.write8(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 91;
        },
        111 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[2] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 114;
            continue :blk 113;
        },
        112 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 116;
            continue :blk 115;
        },
        113 => {
            continue :blk 36;
        },
        114 => {
            abi.fetches(5);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.write8(rt.r[0], 0x36);
            rt.r[1] = abi.read8(rt.r[2] +% 0x6);
            continue :blk 117;
        },
        115 => {
            continue :blk 36;
        },
        116 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[1]);
            rt.r[2] = 0x35;
            rt.r[4] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) continue :blk 119;
            continue :blk 118;
        },
        117 => {
            abi.fetches(4);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[6]));
            continue :blk 94;
        },
        118 => {
            abi.fetches(2);
            rt.r[2] = 0x37;
            continue :blk 119;
        },
        119 => {
            abi.fetches(4);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.write8(rt.r[0], @truncate(rt.r[2]));
            rt.r[1] = abi.read8(rt.r[1] +% 0x6);
            continue :blk 117;
        },
        else => unreachable,
    }
}

/// Merge incoming save bitmasks and 3x32-byte army/CO records from `pkt_ptr` into `link_merged_save_buf` (`0x08031364`).
pub fn mergeLinkArmySaveRecordsNative(slot: u16, pkt_ptr: u32) void {
    const dst_base = types.addr.link_merged_save_buf;
    for (0..3) |i_usize| {
        const i: u32 = @intCast(i_usize);
        mem.writeU8(dst_base +% i, mem.readU8(dst_base +% i) | mem.readU8(pkt_ptr +% i));
    }
    for (0..3) |i_usize| {
        const i: u32 = @intCast(i_usize);
        mem.writeU8(dst_base +% 3 +% i, mem.readU8(dst_base +% 3 +% i) | mem.readU8(pkt_ptr +% 3 +% i));
    }
    for (0..23) |i_usize| {
        const i: u32 = @intCast(i_usize);
        mem.writeU8(dst_base +% 6 +% i, mem.readU8(dst_base +% 6 +% i) | mem.readU8(pkt_ptr +% 6 +% i));
    }

    const slot_base: u32 = @as(u32, slot) *% 3;
    for (0..3) |entry_usize| {
        const entry: u32 = @intCast(entry_usize);
        const dst_off = (slot_base +% entry) << 5;
        const src_off = entry << 5;
        const dst_rec = dst_base +% dst_off;
        const src_rec = pkt_ptr +% src_off;
        mem.writeU16(dst_rec +% 0x20, mem.readU16(src_rec +% 0x20));
        mem.writeU16(dst_rec +% 0x22, mem.readU16(src_rec +% 0x22));
        mem.writeU8(dst_rec +% 0x35, mem.readU8(src_rec +% 0x35));
        mem.writeU8(dst_rec +% 0x3B, mem.readU8(src_rec +% 0x3B));
        mem.writeU8(dst_rec +% 0x3C, mem.readU8(src_rec +% 0x3C));
        for (0..17) |b_usize| {
            const b: u32 = @intCast(b_usize);
            mem.writeU8(dst_rec +% 0x24 +% b, mem.readU8(src_rec +% 0x24 +% b));
        }
        for (0..5) |b_usize| {
            const b: u32 = @intCast(b_usize);
            mem.writeU8(dst_rec +% 0x36 +% b, mem.readU8(src_rec +% 0x36 +% b));
        }
    }
}
/// Merge link army save flags and records (`0x08031364`).
pub fn mergeLinkArmySaveRecords() callconv(.c) void {
    if (!abi.enter(0x08031364)) return;
    if (comptime hal.config.is_native) {
        mergeLinkArmySaveRecordsNative(@truncate(rt.r[0]), rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[5] = @as(u16, @truncate(rt.r[0]));
            rt.r[4] = 0x0;
            rt.r[3] = types.addr.link_merged_save_buf;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[2]) | abi.read8(rt.r[7] +% rt.r[4]);
            abi.write8(rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[4] = 0x0;
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x6, true);
            rt.r[8] = rt.r[5] << 16;
            rt.r[12] = 0x24 +% rt.r[7];
            abi.write32(rt.r[13] +% 0x4, rt.r[7] +% 0x36);
            rt.r[5] = types.addr.link_merged_save_buf +% 3;
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x3, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[2]) | abi.read8(rt.r[3] +% rt.r[4]);
            abi.write8(rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[4] = 0x0;
            rt.r[5] = types.addr.link_merged_save_buf +% 6;
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[2]) | abi.read8(rt.r[3] +% rt.r[4]);
            abi.write8(rt.r[2], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x16, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[5] = 0x0;
            rt.r[9] = types.addr.link_merged_save_buf;
            rt.r[0] = rt.asrConst(rt.r[8], 16);
            rt.cpuAdd(&rt.r[1], rt.r[0] << 1, rt.r[0], true);
            abi.write32(rt.r[13], rt.r[1]);
            rt.r[10] = rt.r[12];
            rt.r[8] = rt.r[0];
            continue :blk 7;
        },
        7 => {
            abi.fetches(29);
            rt.r[2] = (abi.read32(rt.r[13]) +% rt.r[5]) << 5;
            rt.r[4] = rt.r[2] +% rt.r[9];
            rt.r[3] = rt.r[5] << 5;
            rt.r[12] = rt.r[7] +% rt.r[3];
            abi.write16(rt.r[4] +% 0x20, abi.read16(rt.r[12] +% 0x20));
            abi.write16(rt.r[4] +% 0x22, abi.read16(rt.r[12] +% 0x22));
            abi.write8(rt.r[4] +% 0x35, abi.read8(rt.r[12] +% 0x35));
            abi.write8(rt.r[4] +% 0x3B, abi.read8(rt.r[12] +% 0x3B));
            abi.write8(rt.r[4] +% 0x3C, abi.read8(rt.r[12] +% 0x3C));
            rt.r[4] = 0x0;
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            rt.r[2] = rt.r[2] +% (rt.r[9] +% 0x24);
            rt.r[1] = rt.r[3] +% rt.r[10];
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[2], abi.read8(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x10, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.r[4] = 0x0;
            rt.r[0] = (((rt.r[8] << 1) +% rt.r[8]) +% rt.r[5]) << 5;
            rt.cpuAdd(&rt.r[1], rt.r[0], types.addr.link_merged_save_buf +% 0x36, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], abi.read32(rt.r[13] +% 0x4), true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.write8(rt.r[1], abi.read8(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 10;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 7;
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Reset link input sync ring buffers and frame parity (`0x08031488`).
pub fn resetLinkInputSyncBuffersNative() void {
    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    mem.writeU16(rb, (mem.readU16(rb) +% 1) & 7);
    _ = callAbiPreservingLr(clusters_low_2.func_0801114C, 0x080314A7);
    mem.writeU16(types.addr.reg_ime, 0);
    for (0..4) |i| {
        const rb2 = mem.readU32(types.addr.link_ring_buf_ptr);
        const cell = rb2 +% 8 +% (@as(u32, @intCast(i)) << 1);
        mem.writeU16(cell, mem.readU16(cell) | 0xFFFF);
    }
    const rb3 = mem.readU32(types.addr.link_ring_buf_ptr);
    mem.writeU16(rb3 +% 6, 0x5FFF);
    mem.writeU8(rb3 +% 5, 0);
    mem.writeU8(rb3 +% 4, 1);
    mem.writeU16(types.addr.reg_ime, 1);
}
/// Reset link input sync buffers (`0x08031488`).
pub fn resetLinkInputSyncBuffers() callconv(.c) void {
    if (!abi.enter(0x08031488)) return;
    if (comptime hal.config.is_native) {
        resetLinkInputSyncBuffersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = types.addr.link_ring_buf_ptr;
            rt.r[1] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[0], abi.read16(rt.r[1]), 0x1, true);
            rt.r[4] = 0x0;
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[0] = 0x7 & abi.read16(rt.r[1]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            if (!abi.call(clusters_low_2.func_0801114C, 0x080314A7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.write16(types.addr.reg_ime, 0);
            rt.r[2] = 0x0;
            rt.r[3] = 0xFFFF;
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5]) +% 0x8 +% (rt.r[2] << 1);
            rt.r[1] = abi.read16(rt.r[0]) | rt.r[3];
            abi.write16(rt.r[0], @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[4]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[1] +% 0x6, 0x5FFF);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            abi.write16(types.addr.reg_ime, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Copy 4 player input words from `link_ring_buf[+8]` ring to `link_ring_buf[+0x208]` and advance read cursor (`0x080314F8`).
pub fn pushLinkInputFrameNative() void {
    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    const rd = mem.readU8(rb +% 5);
    for (0..4) |i| {
        const off: u32 = @as(u32, @intCast(i)) << 1;
        const val = mem.readU16(rb +% 8 +% (@as(u32, rd) << 3) +% off);
        mem.writeU16(rb +% 0x208 +% off, val);
    }
    mem.writeU8(rb +% 5, (rd +% 1) & 0x3F);
}
/// Push next input frame from link ring buffer (`0x080314F8`).
pub fn pushLinkInputFrame() callconv(.c) void {
    if (!abi.enter(0x080314F8)) return;
    if (comptime hal.config.is_native) {
        pushLinkInputFrameNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[4] = 0x0;
            rt.r[5] = types.addr.link_ring_buf_ptr;
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.r[6] = 0x82 << 2;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[7]);
            rt.r[2] = rt.r[4] << 1;
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x5) << 3;
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[3], abi.read16(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[5]);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x5), 0x1, true);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[5]);
            rt.r[0] = 0x3F & abi.read8(rt.r[1] +% 0x5);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Resolve per-player keymasks from `link_ring_buf[+0x208]` and apply to `frame_input_state[0..3]` via `0x080111A8` (`0x08031544`).
pub fn applyLinkInputFrameToPlayersNative() void {
    var any_special: u32 = 0;
    var any_mismatch: u32 = 0;
    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const local_slot: i8 = @bitCast(mem.readU8(tm +% 6));
    const local_seq = (mem.readU16(rb +% 0x208 +% @as(u32, @bitCast(@as(i32, local_slot) *% 2))) & 0x1C00) >> 10;

    var keys: [4]u16 = .{ 0, 0, 0, 0 };
    for (0..4) |p_usize| {
        const p: i8 = @intCast(p_usize);
        keys[p_usize] = 0;
        if (isLinkPlayerConnectedNative(p)) {
            const rb_cur = mem.readU32(types.addr.link_ring_buf_ptr);
            const w = mem.readU16(rb_cur +% 0x208 +% (@as(u32, @intCast(p_usize)) << 1));
            const is_special = (w == 0xFFFF or w == 0x5FFF or w == 0x7FFF or (w & 0x8000) == 0);
            if (is_special) any_special +%= 1;
            const p_seq = (w & 0x1C00) >> 10;
            if (p_seq != local_seq) any_mismatch +%= 1;
        }
    }

    for (0..4) |p_usize| {
        const p: i8 = @intCast(p_usize);
        if (isLinkPlayerConnectedNative(p)) {
            if (any_mismatch != 0) {
                keys[p_usize] = 0;
            } else if (any_special == 0) {
                const rb_cur = mem.readU32(types.addr.link_ring_buf_ptr);
                keys[p_usize] = mem.readU16(rb_cur +% 0x208 +% (@as(u32, @intCast(p_usize)) << 1)) & 0x3FF;
            } else {
                keys[p_usize] = mem.readU16(types.addr.frame_input_state +% (@as(u32, @intCast(p_usize)) *% 0x14) +% 6);
            }
        }
    }

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    if (any_mismatch != 0) {
        mem.writeU8(tm2 +% 0x1B, mem.readU8(tm2 +% 0x1B) +% 1);
    } else {
        mem.writeU8(tm2 +% 0x1B, 0);
    }

    for (0..4) |p_usize| {
        rt.r[0] = types.addr.frame_input_state +% (@as(u32, @intCast(p_usize)) *% 0x14);
        rt.r[1] = keys[p_usize];
        _ = callAbiPreservingLr(low_peel_6.func_080111A8, 0x08031693);
    }
}
/// Apply link input frame to per-player `frame_input_state` (`0x08031544`).
pub fn applyLinkInputFrameToPlayers() callconv(.c) void {
    if (!abi.enter(0x08031544)) return;
    if (comptime hal.config.is_native) {
        applyLinkInputFrameToPlayersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[9] = 0x0;
            rt.r[8] = 0x0;
            rt.r[1] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = rt.asrConst(@as(u32, abi.read8(rt.r[0] +% 0x6)) << 24, 23);
            rt.r[2] = 0x82 << 2;
            rt.r[1] = abi.read16(rt.r[1] +% rt.r[2] +% rt.r[0]);
            rt.r[0] = 0xE0 << 5;
            rt.r[7] = (rt.r[0] & rt.r[1]) >> 10;
            rt.r[6] = 0x0;
            rt.r[4] = rt.r[13];
            rt.r[5] = 0x0;
            rt.r[10] = 0x5FFF;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.write16(rt.r[4], 0);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[6])));
            if (!abi.call(isLinkPlayerConnected, 0x0803158D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = types.addr.link_ring_buf_ptr;
            rt.r[2] = abi.read32(rt.r[0]) +% (0x82 << 2) +% rt.r[5];
            rt.r[1] = abi.read16(rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = 0xFFFF;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.cpuSub(null, rt.r[0], rt.r[10], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.r[9] +%= 0x1;
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[6] = 0x0;
            rt.r[7] = types.addr.frame_input_state;
            rt.r[4] = rt.r[13];
            rt.r[5] = 0x0;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 11;
        },
        9 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(abi.read32(rt.r[3]) +% (0x82 << 2) +% rt.r[5]);
            rt.r[2] = 0xE0 << 5;
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[0] = (rt.r[0] & rt.r[1]) >> 10;
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[6])));
            if (!abi.call(isLinkPlayerConnected, 0x08031601)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.r[2] = 0x80 << 8;
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 9;
            continue :blk 6;
        },
        12 => {
            abi.fetches(3);
            rt.r[8] +%= 0x1;
            continue :blk 4;
        },
        13 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) continue :blk 17;
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 10;
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            rt.r[2] = rt.r[8];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 21;
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 23;
            continue :blk 22;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(abi.read32(types.addr.link_ring_buf_ptr) +% (0x82 << 2) +% rt.r[5]);
            rt.cpuAdd(&rt.r[1], 0x3FF, 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            continue :blk 24;
        },
        20 => {
            abi.fetches(2);
            rt.r[0] = 0x0;
            continue :blk 24;
        },
        21 => {
            abi.fetches(2);
            rt.r[0] = abi.read16(rt.r[7] +% 0x6);
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1B), 0x1, true);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1B, @truncate(rt.r[2]));
            continue :blk 25;
        },
        24 => {
            abi.fetches(2);
            abi.write16(rt.r[4], @truncate(rt.r[0]));
            continue :blk 15;
        },
        25 => {
            abi.fetches(5);
            rt.r[4] = rt.r[13];
            rt.r[5] = 0x0;
            rt.r[7] = types.addr.frame_input_state;
            rt.r[6] = 0x3;
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.r[1] = abi.read16(rt.r[4]);
            if (!abi.call(low_peel_6.func_080111A8, 0x08031693)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x14, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 26;
            continue :blk 28;
        },
        28 => {
            abi.fetches(12);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Return whether link replay input mode is active (`turn_mode_ptr[+1] == 2`) (`0x080316B4`).
pub fn isLinkReplayInputActiveNative() bool {
    return mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 1) == 2;
}
/// Return whether link replay input mode is active (`0x080316B4`).
pub fn isLinkReplayInputActive() callconv(.c) void {
    if (!abi.enter(0x080316B4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isLinkReplayInputActiveNative());
        abi.retLr();
        return;
    }
    abi.fetches(8);
    const val = abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 1);
    rt.cpuSub(null, val, 0x2, true);
    rt.r[0] = @intFromBool(val == 2);
    abi.fetches(3);
    abi.retLr();
}

/// Poll `REG_KEYINPUT`, exchange via `link_ring_buf`, check frame parity across connected players, and return combined keymask (`0x080316CC`).
pub fn pollAndSyncLinkInputFrameNative() u16 {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    if (mem.readU8(types.addr.battle_ui_state +% 0x32) == 0 or mem.readU8(tm +% 1) != 2) {
        mem.writeU8(tm +% 0x1B, 0);
        return mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 6);
    }

    if (mem.readU8(tm +% 6) != 0) {
        while (mem.readU32(types.addr.link_sio_active_flag) == 0) {
            if (mem.readU16(mem.readU32(types.addr.turn_mode_ptr) +% 4) == 2) break;
        }
    }

    mem.writeU16(types.addr.reg_ime, 0);
    mem.writeU32(types.addr.link_sio_active_flag, 0);
    mem.writeU16(types.addr.reg_ime, 1);
    pushLinkInputFrameNative();

    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    const pressed: u16 = 0x3FF & ~mem.readU16(types.addr.reg_keyinput);
    const seq_bits: u16 = mem.readU16(rb) << 10;
    const mode_bits: u16 = mem.readU16(rb +% 2) << 13;
    mem.writeU16(rb +% 6, pressed | seq_bits | 0x8000 | mode_bits);

    var combined: u16 = 0;
    for (0..4) |p_usize| {
        if (isLinkPlayerConnectedNative(@intCast(p_usize))) {
            const rb_cur = mem.readU32(types.addr.link_ring_buf_ptr);
            const w = mem.readU16(rb_cur +% 0x208 +% (@as(u32, @intCast(p_usize)) << 1));
            if (w == 0xFFFF or w == 0x5FFF or w == 0x7FFF or (w & 0x8000) == 0) {
                mem.writeU16(rb_cur +% 0x210, mem.readU16(rb_cur +% 0x210) | 0xFFFF);
                mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1B, 0);
                return mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 6);
            }
            if (((w & 0x1C00) >> 10) != mem.readU16(rb_cur)) {
                const tm2 = mem.readU32(types.addr.turn_mode_ptr);
                mem.writeU8(tm2 +% 0x1B, mem.readU8(tm2 +% 0x1B) +% 1);
                mem.writeU16(rb_cur +% 0x210, mem.readU16(rb_cur +% 0x210) | 0xFFFF);
                return 0;
            }
            combined |= (w & 0x3FF);
        }
    }

    const rb_end = mem.readU32(types.addr.link_ring_buf_ptr);
    mem.writeU16(rb_end +% 0x210, combined);
    mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1B, 0);
    return mem.readU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 0x210);
}
/// Poll and sync link input frame (`0x080316CC`).
pub fn pollAndSyncLinkInputFrame() callconv(.c) void {
    if (!abi.enter(0x080316CC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = pollAndSyncLinkInputFrameNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[8] = 0x0;
            rt.r[0] = abi.read8(types.addr.battle_ui_state +% 0x32);
            rt.r[1] = types.addr.turn_mode_ptr;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[1]);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            continue :blk 5;
        },
        3 => {
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x6);
            rt.r[3] = types.addr.link_sio_active_flag;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[1]);
            abi.write8(rt.r[1] +% 0x1B, 0);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = types.addr.reg_ime;
            abi.write16(rt.r[1], 0);
            abi.write32(rt.r[3], 0);
            abi.write16(rt.r[1], 1);
            if (!abi.call(pushLinkInputFrame, 0x08031723)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(abi.read32(types.addr.ai_input_state_ptr_31b4) +% 0x6);
            continue :blk 11;
        },
        9 => {
            abi.fetches(2);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            continue :blk 12;
        },
        10 => {
            abi.fetches(23);
            rt.r[3] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.r[0] = abi.read16(types.addr.reg_keyinput);
            rt.cpuAdd(&rt.r[1], 0x3FF, 0x0, true);
            rt.r[1] = rt.r[1] & ~rt.r[0];
            rt.r[0] = (abi.read16(rt.r[3]) << 10) | (0x80 << 8);
            rt.r[1] = rt.r[1] | rt.r[0] | (abi.read16(rt.r[3] +% 0x2) << 13);
            abi.write16(rt.r[3] +% 0x6, @truncate(rt.r[1]));
            rt.r[4] = 0x0;
            rt.r[10] = 0xFFFF0000;
            rt.r[7] = 0x5FFF;
            rt.r[9] = 0x5FFF;
            continue :blk 13;
        },
        11 => {
            abi.fetches(11);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        12 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[4])));
            if (!abi.call(isLinkPlayerConnected, 0x0803175B)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(abi.read32(rt.r[1]) +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 7;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = rt.r[0] << 24;
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 17;
            continue :blk 16;
        },
        16 => {
            abi.fetches(13);
            rt.r[6] = types.addr.link_ring_buf_ptr;
            rt.r[3] = abi.read32(rt.r[6]);
            rt.r[0] = rt.r[4] << 1;
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x82 << 2, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.r[5] = rt.r[10] >> 16;
            rt.r[12] = rt.r[5];
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[12], true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 19;
        },
        17 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 13;
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5]) +% (0x84 << 2);
            rt.r[0] = abi.read16(rt.r[1]) | 0xFFFF;
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            continue :blk 8;
        },
        19 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.cpuSub(null, rt.r[0], rt.r[9], true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 21;
        },
        20 => {
            abi.fetches(14);
            rt.r[3] = types.addr.link_ring_buf_ptr;
            rt.r[2] = 0x84 << 2;
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[3]), rt.r[2], true);
            rt.r[1] = 0x0;
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[0], @truncate(rt.r[4]));
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            abi.write8(rt.r[0] +% 0x1B, 0);
            rt.r[0] = abi.read16(abi.read32(rt.r[3]) +% rt.r[2]);
            continue :blk 11;
        },
        21 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[2]);
            rt.r[0] = 0x7FFF;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.r[7] = 0x80 << 8;
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 23;
            continue :blk 18;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.r[5] = 0xE0 << 5;
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[0] = (rt.r[0] & rt.r[1]) >> 10;
            rt.r[1] = abi.read16(rt.r[3]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 25;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2]);
            rt.cpuAdd(&rt.r[1], 0x3FF, 0x0, true);
            rt.r[0] = rt.r[0] & rt.r[1];
            rt.r[1] = rt.r[8] | rt.r[0];
            rt.r[8] = rt.r[1];
            continue :blk 17;
        },
        25 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], abi.read8(rt.r[1] +% 0x1B), 0x1, true);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            rt.r[5] = 0x84 << 2;
            rt.r[1] = abi.read32(rt.r[6]) +% rt.r[5];
            rt.r[0] = rt.r[12] | abi.read16(rt.r[1]);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            rt.r[0] = 0x0;
            continue :blk 11;
        },
        else => unreachable,
    }
}

/// Set `turn_mode_ptr[+4] = 5` (`0x08031870`).
pub fn setLinkStateToPhase5Native() void {
    mem.writeU16(mem.readU32(types.addr.turn_mode_ptr) +% 4, 5);
}
/// Set link state phase to `5` (`0x08031870`).
pub fn setLinkStateToPhase5() callconv(.c) void {
    if (!abi.enter(0x08031870)) return;
    if (comptime hal.config.is_native) {
        setLinkStateToPhase5Native();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    const tm = abi.read32(types.addr.turn_mode_ptr);
    rt.r[1] = tm;
    abi.setRegNz(&rt.r[0], 5);
    abi.write16(tm +% 4, 5);
    abi.retLr();
}


test "entity table stride matches GBA layout" {
    try std.testing.expectEqual(@as(u32, 0x0201_AB59), entityFieldAddr(0x0201_AB34, 0, 0x25));
    try std.testing.expectEqual(@as(u32, 0x0201_ABC1), entityFieldAddr(0x0201_AB34, 1, 0x25));
    try std.testing.expectEqual(@as(u32, 0x0300_4310), types.addr.battle_ui_state);
    try std.testing.expect(@TypeOf(stepLinkSioBaudOrTimeoutNative) == fn () void);
    try std.testing.expect(@TypeOf(checkLinkSioWordsAndAdvanceNative) == fn (u16, u16, u16, u16) void);
    try std.testing.expect(@TypeOf(startLinkTm3TimerNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(onLinkSioIrqTimerRearmNative) == fn () void);
    try std.testing.expect(@TypeOf(onLinkMultiplayIrqNative) == fn () void);
    try std.testing.expect(@TypeOf(resetLinkSessionStateNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkSessionAfterHandshakeNative) == fn () void);
    try std.testing.expect(@TypeOf(tickLinkConnectionWatchdogNative) == fn () u8);
    try std.testing.expect(@TypeOf(isLinkPlayerConnectedNative) == fn (i8) bool);
    try std.testing.expect(@TypeOf(isLinkPlayerMask8BitSetNative) == fn (i8) bool);
    try std.testing.expect(@TypeOf(areAllConnectedPlayersReadyNative) == fn () bool);
    try std.testing.expect(@TypeOf(getLocalLinkPlayerSlotNative) == fn () i8);
    try std.testing.expect(@TypeOf(buildConnectedLinkMaskFrom8Native) == fn () i8);
    try std.testing.expect(@TypeOf(countConnectedLinkPlayersNative) == fn () i8);
    try std.testing.expect(@TypeOf(enqueueLinkSendPacketNative) == fn (u32, u16) i32);
    try std.testing.expect(@TypeOf(dequeueLinkRecvPacketNative) == fn (i8, u32) i16);
    try std.testing.expect(@TypeOf(sendLinkSyncWordNative) == fn (u32, i32) i32);
    try std.testing.expect(@TypeOf(readLinkRecvFrameWordsNative) == fn (u32, u32) i32);
    try std.testing.expect(@TypeOf(processLinkIncomingPacketsNative) == fn () void);
    try std.testing.expect(@TypeOf(mergeLinkArmySaveRecordsNative) == fn (u16, u32) void);
    try std.testing.expect(@TypeOf(resetLinkInputSyncBuffersNative) == fn () void);
    try std.testing.expect(@TypeOf(pushLinkInputFrameNative) == fn () void);
    try std.testing.expect(@TypeOf(applyLinkInputFrameToPlayersNative) == fn () void);
    try std.testing.expect(@TypeOf(isLinkReplayInputActiveNative) == fn () bool);
    try std.testing.expect(@TypeOf(pollAndSyncLinkInputFrameNative) == fn () u16);
    try std.testing.expect(@TypeOf(setLinkStateToPhase5Native) == fn () void);
}

/// Load mission COs and rules from `tile_info_table` into `battle_ui_state` (`0x080380B0`).
pub fn loadBattleMissionCoAndRulesNative() void {
    _ = abi.call(clusters_low_2.func_08018290, 0x080380BB);
    const ui_base = types.addr.battle_ui_state;
    const mode = mem.readU8(ui_base +% 1);
    const map_id: u32 = mem.readU8(ui_base +% 2);
    const entry_off = map_id *% 0x3C;
    const table = types.addr.tile_info_table;

    if (mode == 0) {
        var i: u32 = 1;
        while (i <= 4) : (i += 1) {
            mem.writeU8(ui_base +% 0x3D +% i, mem.readU8(table +% entry_off +% 0x2F +% i));
        }
    } else if (mode <= 2) {
        var i: u32 = 1;
        while (i <= 4) : (i += 1) {
            mem.writeU8(ui_base +% 0x42 +% i, mem.readU8(table +% entry_off +% 0x37 +% i));
            mem.writeU8(ui_base +% 0x33 +% i, mem.readU8(table +% entry_off +% 0x33 +% i));
            if (i != 1) {
                mem.writeU8(ui_base +% 0x3D +% i, mem.readU8(table +% entry_off +% 0x2F +% i));
            }
        }
    }

    const script_ptr = mem.readU32(table +% entry_off +% 8);
    if (script_ptr == 0 or mem.readU16(table +% entry_off +% 0x1E) > 2) {
        _ = abi.call(map.legacy_wrap.func_0803809C, 0x080381A9);
    } else {
        rt.r[0] = script_ptr;
        _ = abi.call(low_peel_6.func_08018400, 0x0803819F);
    }
}
/// Load mission COs and rules from `tile_info_table` into `battle_ui_state` (`0x080380B0`).
pub fn loadBattleMissionCoAndRules() callconv(.c) void {
    if (!abi.enter(0x080380B0)) return;
    const saved_lr = rt.r[14];
    loadBattleMissionCoAndRulesNative();
    if (rt.g_ret == 0) {
        rt.r[0] = saved_lr;
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Set active VBlank callback pointer `[0x0300_4460] = cb` (`0x0803826C`).
pub fn setVBlankCallbackNative(cb: u32) void {
    mem.writeU32(0x0300_4460, cb);
}
/// Set active scene callback pointer `[0x0300_4478] = cb` (`0x08038260`).
pub fn setActiveSceneCallbackNative(cb: u32) void {
    mem.writeU32(0x0300_4478, cb);
}
/// Set active VBlank callback pointer `[0x0300_4460] = r0` (`0x0803826C`).
pub fn setVBlankCallback() callconv(.c) void {
    if (!abi.enter(0x0803826C)) return;
    setVBlankCallbackNative(rt.r[0]);
    abi.retLr();
}

/// Read active main-loop callback pointer `[0x0300_4478]` (`0x08038278`).
pub fn getMainLoopCallbackNative() u32 {
    return mem.readU32(0x0300_4478);
}
/// Read active main-loop callback pointer `[0x0300_4478]` (`0x08038278`).
pub fn getMainLoopCallback() callconv(.c) void {
    if (!abi.enter(0x08038278)) return;
    rt.r[0] = getMainLoopCallbackNative();
    abi.retLr();
}

/// Dispatch active VBlank callback `[0x0300_4460]` if non-zero (`0x08038290`).
pub fn dispatchVBlankCallbackNative() void {
    const cb = mem.readU32(0x0300_4460);
    if (cb == 0) return;
    rt.r[0] = cb;
    _ = abi.call(tail_low.func_0807B44C, 0x0803829F);
}
/// Dispatch active VBlank callback `[0x0300_4460]` if non-zero (`0x08038290`).
pub fn dispatchVBlankCallback() callconv(.c) void {
    if (!abi.enter(0x08038290)) return;
    const saved_lr = rt.r[14];
    dispatchVBlankCallbackNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

fn copyAutoDirect(src: u32, dst: u32, len: u32, comptime ret_addr: u32) void {
    rt.r[0] = src;
    rt.r[1] = dst;
    rt.r[2] = len;
    _ = dma.copyAutoAbiCall(ret_addr);
}

/// Animate title banner BG tiles in VRAM based on `frame_gate_mask % 46` (`0x080382A8`).
pub fn animateTitleBannerTilesNative() void {
    const m = mem.readU32(types.addr.frame_gate_mask) % 0x2E;
    const stage: u32 = if (m <= 0xB) 0 else if (m <= 0x11 or m > 0x27) 1 else 2;
    const base: u32 = 0x0809_4D6C;
    copyAutoDirect(base +% (stage << 5), 0x0600_3920, 0x20, 0x080382E1);
    copyAutoDirect(base +% 0x60 +% (stage << 6), 0x0600_3940, 0x40, 0x080382EF);
}
/// Animate title banner BG tiles in VRAM based on `frame_gate_mask % 46` (`0x080382A8`).
pub fn animateTitleBannerTiles() callconv(.c) void {
    if (!abi.enter(0x080382A8)) return;
    const saved_lr = rt.r[14];
    animateTitleBannerTilesNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Animate menu overlay BG tiles in VRAM based on `frame_gate_mask % 50` (`0x08038300`).
pub fn animateMenuOverlayTilesNative() void {
    const m = mem.readU32(types.addr.frame_gate_mask) % 0x32;
    if (m == 0) {
        const src: u32 = 0x080C_573C;
        copyAutoDirect(src, 0x0600_E5A0, 0x20, 0x08038333);
        copyAutoDirect(src +% 0x20, 0x0600_E5C0, 0x20, 0x0803833F);
        copyAutoDirect(src +% 0x20, 0x0600_E5E0, 0x20, 0x0803835F);
    } else if (m == 0x14) {
        copyAutoDirect(0x080C_573C, 0x0600_E5E0, 0x20, 0x0803835F);
    } else if (m == 0x28) {
        const src: u32 = 0x0808_1EF4;
        copyAutoDirect(src, 0x0600_E5A0, 0x20, 0x08038375);
        copyAutoDirect(src, 0x0600_E5C0, 0x20, 0x0803837F);
        copyAutoDirect(src, 0x0600_E5E0, 0x20, 0x08038389);
    }
}
/// Animate menu overlay BG tiles in VRAM based on `frame_gate_mask % 50` (`0x08038300`).
pub fn animateMenuOverlayTiles() callconv(.c) void {
    if (!abi.enter(0x08038300)) return;
    const saved_lr = rt.r[14];
    animateMenuOverlayTilesNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

fn runVBlankCoreNative(immediate_dma: bool, with_sprite_anim: bool) void {
    abi.fetches(14);
    if (immediate_dma) mem.writeU16(types.addr.dma_immediate_flag, 1);
    if (!abi.call(sound.func_0803D79C, 0x080383A7)) return;
    processLinkIncomingPacketsNative();
    if (!abi.call(low_peel_3.func_0800FCD4, 0x080383AF)) return;
    if (!abi.call(hw.func_08015A54, 0x080383B3)) return;
    if (!abi.call(hw.resetPaletteFadeState, 0x080383B7)) return;
    if (mem.readU8(types.addr.frame_tick_done) != 0) {
        abi.fetches(12);
        mem.writeU8(types.addr.frame_tick_done, 0);
        if (!abi.call(hw.func_08015A38, 0x080383C7)) return;
        if (!abi.call(low_peel_6.func_08010974, 0x080383CB)) return;
        if (!abi.call(low_peel_14.func_08010144, 0x080383CF)) return;
        if (!abi.call(low_peel_10.func_08011844, 0x080383D3)) return;
        if (!abi.call(low_peel_6.func_0800FC18, 0x080383D7)) return;
        if (with_sprite_anim) {
            if (!abi.call(sprite_anim.func_080159CC, 0x08038543)) return;
        }
    }
    abi.fetches(12);
    if (!abi.call(hw.flushOamQueueB, 0x080383E3)) return;
    mem.writeU32(types.addr.frame_gate_mask, mem.readU32(types.addr.frame_gate_mask) +% 1);
    if (!abi.call(sound.func_0803D7AC, 0x080383EF)) return;
    if (immediate_dma) mem.writeU16(types.addr.dma_immediate_flag, 0);
}

/// Standard VBlank frame handler (`0x080383A0`).
pub fn vblankHandlerStandardNative() void { runVBlankCoreNative(false, false); }
/// Standard VBlank frame handler (`0x080383A0`).
pub fn vblankHandlerStandard() callconv(.c) void {
    if (!abi.enter(0x080383A0)) return;
    const saved_lr = rt.r[14];
    vblankHandlerStandardNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Immediate-DMA VBlank frame handler (`0x08038430`).
pub fn vblankHandlerImmediateDmaNative() void { runVBlankCoreNative(true, false); }
/// Immediate-DMA VBlank frame handler (`0x08038430`).
pub fn vblankHandlerImmediateDma() callconv(.c) void {
    if (!abi.enter(0x08038430)) return;
    const saved_lr = rt.r[14];
    vblankHandlerImmediateDmaNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// VBlank frame handler with sprite-anim update (`0x08038508`).
pub fn vblankHandlerWithSpriteAnimNative() void { runVBlankCoreNative(false, true); }
/// VBlank frame handler with sprite-anim update (`0x08038508`).
pub fn vblankHandlerWithSpriteAnim() callconv(.c) void {
    if (!abi.enter(0x08038508)) return;
    const saved_lr = rt.r[14];
    vblankHandlerWithSpriteAnimNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Main-loop frame tick: poll input, step procs/OAM/sound, and set `frame_tick_done = 1` (`0x08038564`).
pub fn runFrameLoopStepNative() void {
    abi.fetches(12);
    if (mem.readU8(types.addr.frame_tick_done) != 0) return;
    if ((mem.readU32(types.addr.frame_gate_mask) & @as(u32, mem.readU16(types.addr.frame_gate_flags))) != 0) return;
    abi.fetches(14);
    _ = abi.call(hw.pollKeypadInput, 0x08038581);
    _ = abi.call(main_loop.snapshotFrameInput, 0x08038585);
    _ = abi.call(low_peel_10.func_08018530, 0x08038589);
    _ = abi.call(low_peel_6.func_080138F8, 0x0803858D);
    _ = abi.call(hw.flushOamQueueA, 0x08038591);
    _ = abi.call(low_peel_6.func_08015874, 0x08038595);
    _ = abi.call(sound.func_0803D7A8, 0x08038599);
    mem.writeU8(types.addr.frame_tick_done, 1);
}
/// Main-loop frame tick (`0x08038564`).
pub fn runFrameLoopStep() callconv(.c) void {
    if (!abi.enter(0x08038564)) return;
    const saved_lr = rt.r[14];
    runFrameLoopStepNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Infinite halt loop on fatal init error (`0x080385C8`).
pub fn haltInfiniteLoop() callconv(.c) void {
    if (!abi.enter(0x080385C8)) return;
    while (true) {}
}

/// Full engine/graphics/sound reset and enter title (`0x080385CC`).
pub fn resetEngineAndEnterTitleNative() void {
    abi.fetches(50);
    mem.writeU32(0x0300_4440, 0);
    _ = abi.call(low_peel_1.func_0800F1B0, 0x080385D9);
    setActiveSceneCallbackNative(0);
    setVBlankCallbackNative(0);
    mem.writeU8(types.addr.frame_tick_done, 0);
    mem.writeU32(types.addr.frame_gate_mask, 0);
    mem.writeU32(types.addr.shoreline_anim_counter, 0);
    mem.writeU32(types.addr.unit_anim_counter, 0);
    mem.writeU32(types.addr.terrain_anim_counter, 0);
    mem.writeU16(0x0300_36B0, 0);
    mem.writeU16(types.addr.frame_gate_flags, 0);
    _ = abi.call(clusters_low.func_0801B820, 0x08038605);
    _ = abi.call(turn.legacy_wrap.func_08034C98, 0x08038609);
    _ = abi.call(turn.legacy_wrap.func_08034C74, 0x0803860D);
    _ = abi.call(clusters_low_2.func_080149E0, 0x08038611);
    _ = abi.call(clusters_low_2.func_080134D4, 0x08038615);
    _ = abi.call(clusters_low_2.func_0800FD54, 0x08038619);
    _ = abi.call(clusters_low_2.func_0800FC58, 0x0803861D);
    _ = abi.call(clusters_low_2.func_0800FBC4, 0x08038621);
    _ = abi.call(clusters_low_2.func_08018290, 0x08038625);
    _ = abi.call(clusters_low_2.func_080130A0, 0x08038629);
    turn.missions.resetMapAnimSlotsAndTilesNative();
    _ = abi.call(clusters_low_2.func_0800F164, 0x08038631);
    _ = abi.call(clusters_low_2.func_0801114C, 0x08038635);
    _ = abi.call(func_0801CCF0, 0x08038639);
    _ = abi.call(clusters_low_2.func_08010A00, 0x0803863D);
    _ = abi.call(low_peel_6.func_08010974, 0x08038641);
    _ = abi.call(sound.func_0803D72C, 0x08038645);
    rt.r[0] = 3;
    _ = abi.call(sound.func_0803D760, 0x0803864B);
    _ = abi.call(turn.legacy_wrap.func_08030708, 0x0803864F);
    _ = abi.call(clusters_low_2.func_08042E24, 0x08038653);
}
/// Full engine/graphics/sound reset and enter title (`0x080385CC`).
pub fn resetEngineAndEnterTitle() callconv(.c) void {
    if (!abi.enter(0x080385CC)) return;
    const saved_lr = rt.r[14];
    resetEngineAndEnterTitleNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// GBA entry point main (`0x080386E4`).
pub fn gbaEntryPointMain() callconv(.c) void {
    if (!abi.enter(0x080386E4)) return;
    abi.fetches(60);
    const saved_sp = rt.r[13];
    rt.r[13] -%= 0x10;
    mem.writeU32(rt.r[13] +% 8, 0);
    mem.writeU32(types.addr.reg_dma3_sad, rt.r[13] +% 8);
    mem.writeU32(types.addr.reg_dma3_sad +% 4, 0x0300_0000);
    mem.writeU32(types.addr.reg_dma3_sad +% 8, 0x8500_1FE0);
    _ = mem.readU32(types.addr.reg_dma3_sad +% 8);
    mem.writeU16(rt.r[13] +% 0xC, 0);
    mem.writeU32(types.addr.reg_dma3_sad, rt.r[13] +% 0xC);
    mem.writeU32(types.addr.reg_dma3_sad +% 4, 0x0200_0000);
    mem.writeU32(types.addr.reg_dma3_sad +% 8, 0x8101_6800);
    _ = mem.readU32(types.addr.reg_dma3_sad +% 8);
    mem.writeU16(0x0400_0204, 0x45B4);
    const keys: u16 = (~mem.readU16(types.addr.reg_keyinput)) & 0x3FF;
    mem.writeU16(rt.r[13] +% 4, keys);
    if (!abi.call(hw.func_0807AE14, 0x0803872B)) return;
    rt.r[0] = 0x0200_8000;
    rt.r[1] = 0x8000;
    if (!abi.call(low_peel_3.func_08012CF0, 0x08038735)) return;
    gbaPostSramMainBody(rt.r[0], saved_sp);
}

/// Post-SRAM entry point main (`0x08038734`).
pub fn gbaPostSramMain() callconv(.c) void {
    if (!abi.enter(0x08038734)) return;
    gbaPostSramMainBody(rt.r[0], rt.r[13]);
}

fn gbaPostSramMainBody(sram_res: u32, saved_sp: u32) void {
    _ = saved_sp;
    if (sram_res == 0xFFFF_FFFF) while (true) {};
    rt.r[0] = 0x0801_5CA9;
    rt.r[1] = 0x0801_5B79;
    rt.r[2] = types.addr.link_map_preview_buf;
    rt.r[3] = 2;
    mem.writeU32(rt.r[13], 0x0300_3314);
    if (!abi.call(clusters_low.func_0801A768, 0x08038751)) return;
    if (!abi.call(low_peel_3.func_08015FB4, 0x08038755)) return;
    if (!abi.call(low_peel_4.func_0803F87C, 0x08038759)) return;
    rt.r[0] = 0x0A6B_99CD;
    if (!abi.call(low_peel_1.func_08010A78, 0x0803875F)) return;
    if (!abi.call(low_peel_1.func_08010968, 0x08038763)) return;
    if (!abi.call(low_peel_6.func_08010974, 0x08038767)) return;
    rt.r[0] = 0;
    rt.r[1] = 0x0803_8291;
    if (!abi.call(hw.registerIrqHandler, 0x0803876F)) return;
    const ent = mem.readU32(types.addr.entity_table_ptr);
    mem.writeU8(ent +% 0x85, 0);
    mem.writeU8(ent +% 0xD0 +% 0x1D, 3);
    mem.writeU8(ent +% 0x138 +% 0x1D, 8);
    mem.writeU8(ent +% 0x1A0 +% 0x1D, 6);
    const keys = mem.readU16(rt.r[13] +% 4);
    const debug_boot = (keys & 0xF) != 0xF and keys == 0x214;
    if (debug_boot) {
        if (!abi.call(func_08038848, 0x080387BD)) return;
    } else {
        if (!abi.call(func_080386B4, 0x08038801)) return;
    }
    rt.r[0] = 2;
    rt.r[1] = 0x12001;
    if (!abi.call(low_peel_9.func_0807AE60, 0x08038809)) return;
    while (true) {
        abi.fetches(12);
        const cb = mem.readU32(0x0300_4478);
        if (cb != 0) {
            rt.r[0] = cb;
            if (!abi.call(tail_low.func_0807B44C, 0x08038815)) return;
        }
        if (!abi.call(main_loop.checkSoftResetCombo, 0x08038819)) return;
    }
}

/// Install standard VBlank (`0x080383A1`) and Main (`0x080383F9`) callbacks if proc `0x083BA5B0` allocates (`0x08038BF4`).
pub fn installStandardVBlankAndMainLoopNative() void {
    rt.r[0] = 0x083B_A5B0;
    _ = proc.allocProcSlotCall(0x08038BFD);
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) != -1) {
        setVBlankCallbackNative(0x0803_83A1);
        setActiveSceneCallbackNative(0x0803_83F9);
    }
}
/// Install standard VBlank and Main callbacks (`0x08038BF4`).
pub fn installStandardVBlankAndMainLoop() callconv(.c) void {
    if (!abi.enter(0x08038BF4)) return;
    const saved_lr = rt.r[14];
    installStandardVBlankAndMainLoopNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Draw decimal number `val` right-aligned at `(x, y)` using OAM digit sprites (`0x08038C90`).
pub fn drawDecimalNumberOamNative(x: i16, y: i16, val: i16, pal_attr: u16) void {
    var cur_x: i16 = x;
    var cur_val: i16 = val;
    const y_hi: u32 = @as(u8, @truncate(@as(u16, @bitCast(y))));
    while (true) {
        const x_masked: u32 = @as(u32, @bitCast(@as(i32, cur_x) -% 8)) & 0x1FF;
        rt.r[0] = @as(u32, @bitCast(@as(i32, cur_val)));
        rt.r[1] = 10;
        if (!abi.call(bios.func_080796CC, 0x08038CC1)) return;
        const digit = rt.r[0];
        const attr2: u16 = @truncate((digit << 1) +% @as(u32, pal_attr) +% 0x1000);
        rt.r[0] = x_masked;
        rt.r[1] = y_hi;
        rt.r[2] = 0x0828_1AE8;
        rt.r[3] = attr2;
        if (!hw.drawDispatchCall(0x08038CDB)) return;
        cur_val = @divTrunc(cur_val, 10);
        if (cur_val == 0) break;
        cur_x -%= 8;
    }
}
/// Draw decimal number right-aligned via OAM digit sprites (`0x08038C90`).
pub fn drawDecimalNumberOam() callconv(.c) void {
    if (!abi.enter(0x08038C90)) return;
    const saved_lr = rt.r[14];
    drawDecimalNumberOamNative(
        @bitCast(@as(u16, @truncate(rt.r[0]))),
        @bitCast(@as(u16, @truncate(rt.r[1]))),
        @bitCast(@as(u16, @truncate(rt.r[2]))),
        @truncate(rt.r[3]),
    );
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Set `[tile_info_proc_ptr] = ptr` (`0x080395A8`).
pub fn setTileInfoProcPtrNative(ptr: u32) void {
    mem.writeU32(types.addr.tile_info_proc_ptr, ptr);
}
/// Set `[tile_info_proc_ptr] = r0` (`0x080395A8`).
pub fn setTileInfoProcPtr() callconv(.c) void {
    if (!abi.enter(0x080395A8)) return;
    setTileInfoProcPtrNative(rt.r[0]);
    abi.retLr();
}

/// Load battle tilemaps, menu icons, palette, and refresh map/units (`0x08039814`).
pub fn loadBattleTilemapsAndUiGfxNative() void {
    rt.r[0] = 0x082E_21D8;
    _ = abi.call(low_peel_14.func_08010D00, 0x0803981D);
    _ = abi.call(clusters_low_2.func_08010A00, 0x08039821);
    _ = abi.call(low_peel_6.func_08010974, 0x08039825);
    const mode = mem.readU8(types.addr.battle_ui_state +% 1);
    if (mode <= 4) {
        rt.r[0] = 0;
        if (mode == 0) {
            _ = abi.call(sprite_anim.func_080126CC, 0x0803985F);
        } else if (mode == 1 or mode == 2) {
            _ = abi.call(low_peel_6.func_0801272C, 0x08039867);
        }
    }
    const sz: u32 = 0x800;
    copyAutoDirect(types.addr.bg2_reach_tilemap_buf, 0x0600_7000, sz, 0x0803987D);
    copyAutoDirect(types.addr.bg_tilemap_buffer, 0x0600_F000, sz, 0x08039887);
    copyAutoDirect(0x0201_3B40, 0x0600_7800, sz, 0x08039891);
    copyAutoDirect(types.addr.ai_map_overlay_buf, 0x0600_F800, sz, 0x0803989B);
    copyAutoDirect(0x080B_C750, types.addr.vram_battle_menu_icons_dst, 0x200, 0x080398A7);
    rt.r[0] = 0x080B_C950;
    rt.r[1] = 0x20;
    rt.r[2] = 0x20;
    _ = dma.copyPaletteCall(0x080398B1);
    _ = abi.call(map.legacy_wrap.func_080204B4, 0x080398B5);
    rt.r[0] = 0;
    _ = abi.call(map.legacy_wrap.func_080199A0, 0x080398BB);
}
/// Load battle tilemaps, menu icons, palette, and refresh map/units (`0x08039814`).
pub fn loadBattleTilemapsAndUiGfx() callconv(.c) void {
    if (!abi.enter(0x08039814)) return;
    const saved_lr = rt.r[14];
    loadBattleTilemapsAndUiGfxNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Scroll BG2 diagonally (`vofs -= 1`, `hofs += 1`) on odd frames (`0x080399E0`).
pub fn scrollBg2DiagonalStepNative() void {
    if ((mem.readU32(types.addr.frame_gate_mask) & 1) == 0) return;
    mem.writeU16(types.addr.bg2_vofs_shadow, mem.readU16(types.addr.bg2_vofs_shadow) -% 1);
    mem.writeU16(types.addr.bg2_hofs_shadow, mem.readU16(types.addr.bg2_hofs_shadow) +% 1);
}
/// Scroll BG2 diagonally on odd frames (`0x080399E0`).
pub fn scrollBg2DiagonalStep() callconv(.c) void {
    if (!abi.enter(0x080399E0)) return;
    scrollBg2DiagonalStepNative();
    abi.retLr();
}

/// Resolve battle end scores, par bonuses, link phase 5, and victory/defeat outcome (`0x08039A68`).
pub fn resolveBattleEndAndRankingsNative(proc_ptr: u32) void {
    const ui_base = types.addr.battle_ui_state;
    const map_id = mem.readU8(ui_base +% 2);
    var army: u8 = 1;
    while (army <= 4) : (army += 1) {
        if (unit.records.isArmyAliveNative(army) != 0) {
            unit.actions.awardArmyParDaysBonusNative(army, @bitCast(map_id));
        }
    }
    turn.cycle.computeAllArmyScoresNative();
    const mode = mem.readU8(ui_base +% 1);
    const ent_base = mem.readU32(types.addr.entity_table_ptr);
    if (mode == 2 and mem.readU8(ent_base +% 0x83) == 1 and unit.records.isArmyAliveNative(1) != 0) {
        rt.r[0] = mem.readU8(ent_base +% 0x85);
        rt.r[1] = map_id;
        rt.r[2] = mem.readU16(ent_base +% 0x9A);
        rt.r[3] = mem.readU16(types.addr.day_counter);
        mem.writeU32(rt.r[13], 0);
        _ = abi.call(low_peel_10.func_080169E4, 0x08039AD7);
    }
    setLinkStateToPhase5Native();
    if (mode <= 2) {
        mem.writeU16(proc_ptr +% 0x1E, 1);
        if (unit.records.isArmyAliveNative(1) != 0) {
            rt.r[0] = 1;
            _ = abi.call(func_08039A34, 0x08039B13);
        } else {
            _ = abi.call(func_08039A54, 0x08039C23);
        }
        return;
    }
    if (mode != 3) return;
    // Check if multiple opposing teams still have alive non-eliminated armies
    var a1: u32 = 1;
    while (a1 <= 4) : (a1 += 1) {
        const e1 = ent_base +% (a1 *% entity_stride);
        if (mem.readU8(e1 +% 0x1B) != 0 and mem.readU16(e1 +% 0x14) == 0) {
            var a2: u32 = 1;
            while (a2 <= 4) : (a2 += 1) {
                if (a1 == a2) continue;
                const e2 = ent_base +% (a2 *% entity_stride);
                if (mem.readU8(e2 +% 0x1B) != 0 and mem.readU16(e2 +% 0x14) == 0 and mem.readU8(e1 +% 0x26) != mem.readU8(e2 +% 0x26)) {
                    _ = abi.call(func_08039A54, 0x08039C23);
                    return;
                }
            }
        }
    }
    var last_human: u8 = 0;
    var last_ai: u8 = 0;
    var last_nonhuman: u8 = 0;
    var a: u8 = 1;
    while (a <= 4) : (a += 1) {
        const kind = mem.readU8(ent_base +% (@as(u32, a) *% entity_stride) +% 0x1B);
        if (kind == 1 and unit.records.isArmyAliveNative(a) != 0) {
            last_human = a;
        } else if (kind == 2 and unit.records.isArmyAliveNative(a) != 0) {
            last_ai = a;
            last_nonhuman = a;
        } else if (kind == 0 and unit.records.isArmyAliveNative(a) != 0) {
            last_nonhuman = a;
        }
    }
    const is_fog_or_link = mem.readU8(ui_base +% 0x32) != 0;
    const winner: u8 = if (is_fog_or_link) last_human else if (last_ai != 0) (if (last_human == 0) last_nonhuman else last_human) else last_nonhuman;
    if (winner != 0) {
        rt.r[0] = winner;
        _ = abi.call(func_08039A34, 0x08039C31);
    } else {
        _ = abi.call(func_08039A54, 0x08039C4F);
    }
}
/// Resolve battle end scores, par bonuses, and rankings (`0x08039A68`).
pub fn resolveBattleEndAndRankings() callconv(.c) void {
    if (!abi.enter(0x08039A68)) return;
    const saved_lr = rt.r[14];
    resolveBattleEndAndRankingsNative(rt.r[0]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Update `co_power_proc_flag_31f4` for Field Training continue (`0x08039C60`).
pub fn updateFieldTrainingContinueFlagNative() void {
    const ui_word = mem.readU32(types.addr.battle_ui_state);
    var flag: u16 = 0;
    if ((ui_word & 0xFFFF00) == 0x800000) {
        if (mem.readU8(types.addr.result_summary_buf +% 0x1D) <= 1) {
            _ = abi.call(low_peel_8.func_0803A664, 0x08039C7F);
            if ((rt.r[0] & 0xFF) != 0) flag = 1;
        }
    }
    mem.writeU16(types.addr.co_power_proc_flag_31f4, flag);
}
/// Update `co_power_proc_flag_31f4` for Field Training continue (`0x08039C60`).
pub fn updateFieldTrainingContinueFlag() callconv(.c) void {
    if (!abi.enter(0x08039C60)) return;
    const saved_lr = rt.r[14];
    updateFieldTrainingContinueFlagNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Set `co_power_proc_flag_31f4 = 1` if in Field Training mode (`battle_ui_state[1] == 0`) (`0x08039CAC`).
pub fn setCoPowerProcFlagIfFieldTrainingNative() void {
    if (mem.readU8(types.addr.battle_ui_state +% 1) == 0) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
    }
}
/// Set `co_power_proc_flag_31f4 = 1` if in Field Training mode (`0x08039CAC`).
pub fn setCoPowerProcFlagIfFieldTraining() callconv(.c) void {
    if (!abi.enter(0x08039CAC)) return;
    setCoPowerProcFlagIfFieldTrainingNative();
    abi.retLr();
}

/// Return 1 if battle clear / Field Training medal is eligible, else 0 (`0x08039CC4`).
pub fn isBattleClearEligibleNative() u8 {
    const ui_base = types.addr.battle_ui_state;
    if (mem.readU8(ui_base +% 0x32) != 0) return 1;
    if (mem.readU8(ui_base +% 1) != 3) {
        _ = abi.call(low_peel_8.func_0803A664, 0x08039CDF);
        return if ((rt.r[0] & 0xFF) != 0) 1 else 0;
    }
    const ent_base = mem.readU32(types.addr.entity_table_ptr);
    var humans: u8 = 0;
    var first_human: u8 = 0;
    var a: u8 = 1;
    while (a <= 4) : (a += 1) {
        if (mem.readU8(ent_base +% (@as(u32, a) *% entity_stride) +% 0x1B) == 1) {
            if (humans == 0) first_human = a;
            humans += 1;
        }
    }
    if (humans == 1 and mem.readU8(ent_base +% (@as(u32, first_human) *% entity_stride) +% 0x2D) == 1) return 0;
    return 1;
}
/// Return 1 if battle clear / Field Training medal is eligible (`0x08039CC4`).
pub fn isBattleClearEligible() callconv(.c) void {
    if (!abi.enter(0x08039CC4)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = isBattleClearEligibleNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Record battle result, rank, days, and score into `0x0201FDA0` (`0x08039D44`).
pub fn recordBattleResultAndRankNative() void {
    setVBlankCallbackNative(0x0803_83A1);
    setActiveSceneCallbackNative(0x0803_83F9);
    _ = abi.call(clusters_low_2.func_0800FC58, 0x08039D5D);
    if (isBattleClearEligibleNative() == 0) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        return;
    }
    const res_buf: u32 = 0x0201_FDA0;
    var i: u32 = 0;
    while (i <= 3) : (i += 1) {
        mem.writeU8(res_buf +% i, 0xFF);
        mem.writeU8(res_buf +% 4 +% i, 0xFF);
    }
    var win_idx: u8 = 0;
    var lose_idx: u8 = 0;
    var a: u8 = 1;
    const ent_base = mem.readU32(types.addr.entity_table_ptr);
    while (a <= 4) : (a += 1) {
        if (mem.readU8(ent_base +% (@as(u32, a) *% entity_stride) +% 0x1B) == 0) continue;
        const co_id = mem.readU8(0x0808_1F1C +% @as(u32, a));
        if (unit.records.isArmyAliveNative(a) != 0) {
            if (win_idx <= 3) {
                mem.writeU8(res_buf +% win_idx, co_id);
                win_idx += 1;
            }
        } else {
            if (lose_idx <= 3) {
                mem.writeU8(res_buf +% 4 +% lose_idx, co_id);
                lose_idx += 1;
            }
        }
    }
    var rank_grade: u16 = 0;
    if (mem.readU8(types.addr.battle_ui_state +% 1) != 3) {
        const total_score: i16 = mem.readI16(ent_base +% 0x9A);
        rank_grade = @intCast(@divTrunc(total_score, 100));
        if (turn.cycle.scoreToRankGradeNative(total_score) == 5) rank_grade +%= 3;
        if (mem.readU8(res_buf +% 1) == 1 and mem.readU8(types.addr.result_summary_buf +% 0x21) != 0) {
            rank_grade <<= 1;
        }
    }
    mem.writeU16(res_buf +% 0xA, rank_grade);
    const sum = types.addr.result_summary_buf;
    mem.writeU16(res_buf +% 0xC, @truncate(mem.readU32(sum +% 0x10)));
    const raw_pct = mem.readU32(sum +% 0x14) / 20;
    const pct: u8 = if (raw_pct +% 1 > 0x5F) 0x60 else @truncate(raw_pct +% 1);
    mem.writeU8(res_buf +% 9, pct);
    rt.r[0] = rank_grade;
    _ = abi.call(low_peel_3.func_08016950, 0x08039EAB);
    mem.writeU8(res_buf +% 8, pct);
}
/// Record battle result, rank, days, and score (`0x08039D44`).
pub fn recordBattleResultAndRank() callconv(.c) void {
    if (!abi.enter(0x08039D44)) return;
    const saved_lr = rt.r[14];
    recordBattleResultAndRankNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Dispatch post-battle flow based on `battle_ui_state[1]` (`0x08039F00`).
pub fn dispatchPostBattleModeNative(arg: u32) void {
    const mode = mem.readU8(types.addr.battle_ui_state +% 1);
    if (mode > 4) return;
    _ = abi.call(low_peel_2.func_0803A6B4, 0x08039F2B);
    rt.r[0] = arg;
    switch (mode) {
        0 => advanceFieldTrainingNextMissionNative(),
        1 => _ = abi.call(low_peel_11.func_0803A140, 0x08039F3D),
        2 => _ = abi.call(func_0803A224, 0x08039F49),
        3, 4 => _ = abi.call(low_peel_4.func_0803A244, 0x08039F55),
        else => unreachable,
    }
}
/// Dispatch post-battle flow based on `battle_ui_state[1]` (`0x08039F00`).
pub fn dispatchPostBattleMode() callconv(.c) void {
    if (!abi.enter(0x08039F00)) return;
    const saved_lr = rt.r[14];
    dispatchPostBattleModeNative(rt.r[0]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Advance Field Training mission index and transition to next mission or graduation (`0x08039F5C`).
pub fn advanceFieldTrainingNextMissionNative() void {
    var graduated = false;
    _ = abi.call(low_peel_8.func_0803A664, 0x08039F65);
    if ((rt.r[0] & 0xFF) != 0) {
        const ui_base = types.addr.battle_ui_state;
        const ent = mem.readU32(types.addr.entity_table_ptr);
        rt.r[0] = mem.readU8(ui_base +% 2);
        rt.r[1] = mem.readU8(ent +% 0x96);
        _ = abi.call(low_peel_3.func_080169B8, 0x08039F7B);
    }
    _ = abi.call(low_peel_8.func_0803A664, 0x08039F7F);
    const sum = types.addr.result_summary_buf;
    const ui_base = types.addr.battle_ui_state;
    const map_id = mem.readU8(ui_base +% 2);
    if ((rt.r[0] & 0xFF) == 0 or mem.readU8(sum +% 0x1D) > 1) {
        mem.writeU8(sum +% 0x1F, map_id -% 0x74);
    } else if (map_id == 0x80) {
        mem.writeU8(sum +% 0x1D, 2);
        graduated = true;
        mem.writeU8(sum +% 0x1F, 0xD);
    } else if (map_id > 0x80) {
        // leave 0x1F unchanged
    } else {
        mem.writeU8(sum +% 0x1F, map_id -% 0x73);
        mem.writeU8(ui_base +% 2, map_id +% 1);
    }
    if (mem.readU8(sum +% 0x1F) > 0xC) {
        mem.writeU8(sum +% 0x1E, mem.readU8(sum +% 0x1F));
    }
    turn.missions.initBattleUiModeAndSettingsNative();
    if (graduated) {
        _ = abi.call(ui.legacy_wrap_1.func_0803DB00, 0x08039FE1);
    } else {
        rt.r[0] = mem.readU8(ui_base +% 1);
        _ = abi.call(low_peel_6.func_08015E3C, 0x08039FF5);
        rt.r[0] = @as(u32, @bitCast(@as(i32, @as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))))));
        rt.r[1] = 0x0803_DE29;
        _ = abi.call(low_peel_4.func_0803FB84, 0x08039FFF);
    }
}
/// Advance Field Training mission index and transition (`0x08039F5C`).
pub fn advanceFieldTrainingNextMission() callconv(.c) void {
    if (!abi.enter(0x08039F5C)) return;
    const saved_lr = rt.r[14];
    advanceFieldTrainingNextMissionNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}
