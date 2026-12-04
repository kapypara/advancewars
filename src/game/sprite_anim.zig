//! Lifted proc sprite/animator pool (`0x0300_2320`, stride `0x4C`) and OAM queue helpers.

const std = @import("std");
const rt = @import("runtime");
const math = @import("math.zig");
const sprite_anim = @import("sprite_anim.zig");
const state = @import("state.zig");
const campaign = @import("campaign.zig");
const dispatch = @import("dispatch.zig");
const legacy_clusters = @import("legacy_clusters.zig");
const crt = @import("crt.zig");
const abi = @import("abi.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const mem = @import("mem.zig");
const proc = @import("proc.zig");
const cutscene = @import("cutscene.zig");
const types = @import("types.zig");

/// Typed cross-module bridge spawning a sprite animator (`proc.winPanelDrawAndInitAbi`).
pub inline fn spawnSpriteAnimCall(comptime ret_addr: u32) bool {
    return abi.call(proc.winPanelDrawAndInitAbi, ret_addr);
}

/// Typed cross-module bridge updating sprite animator state (`animSetProcSlotPosAbi`).
pub inline fn updateSpriteAnimCall(comptime ret_addr: u32) bool {
    return abi.call(animSetProcSlotPosAbi, ret_addr);
}

/// Typed cross-module bridge spawning an extended sprite animator (`proc.winPanelBoundsSetAbi`).
pub inline fn spawnSpriteAnimExCall(comptime ret_addr: u32) bool {
    return abi.call(proc.winPanelBoundsSetAbi, ret_addr);
}

/// Typed cross-module bridge stepping an active sprite animator (`oamAffineMatrixWriteAbi`).
pub inline fn stepSpriteAnimCall(comptime ret_addr: u32) bool {
    return abi.call(oamAffineMatrixWriteAbi, ret_addr);
}

/// Compute address of animator struct owned by proc `proc_idx` (`(proc.anim_slot) * 0x4C`).
pub inline fn resolveAnimAddr(proc_base: u32, anim_base: u32, proc_idx: i16) u32 {
    const proc_off: u32 = @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride));
    const slot_idx = abi.read16(proc_base +% proc_off +% @offsetOf(types.ProcSlot, "anim_slot"));
    if (anim_base == types.addr.anim_pool) return mem.animSlotAddr(slot_idx);
    return anim_base +% @as(u32, slot_idx) *% @as(u32, types.anim_slot_stride);
}

inline fn finishPoppedLr(comptime dst_reg: u2) void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[dst_reg] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Set animator `(x_vec, y_vec)` 32-bit words at `+0x30` and `+0x34` (`0x08013598`).
pub fn animSetVecPairAbi() callconv(.c) void {
    if (!abi.enter(0x08013598)) return;
    abi.fetches(21);
    const proc_base = abi.read32(0x080135C4);
    const proc_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const proc_off: u32 = @bitCast(@as(i32, proc_idx) *% 0x60);
    const slot_idx = abi.read16(proc_base +% proc_off +% 0x26);
    const anim = mem.animSlotAddr(slot_idx);
    const target = anim +% 0x30;
    abi.write32(target, rt.r[1]);
    abi.write32(target +% 4, rt.r[2]);
    rt.r[3] = slot_idx;
    rt.r[0] = rt.r[14];
    rt.recompReturn(rt.r[14]);
}

/// Copy animator `(x_vec, y_vec)` (`+0x30/+0x34`) for proc `r1` into `[r0]` (`0x080135C8`).
pub fn animCopyVecPairToPtrAbi() callconv(.c) void {
    if (!abi.enter(0x080135C8)) return;
    abi.fetches(23);
    const anim_base = abi.read32(0x080135F4);
    const proc_base = abi.read32(0x080135F8);
    const proc_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const anim = resolveAnimAddr(proc_base, anim_base, proc_idx);
    const src = anim +% 0x30;
    const v0 = abi.read32(src);
    const v1 = abi.read32(src +% 4);
    abi.write32(rt.r[0], v0);
    abi.write32(rt.r[0] +% 4, v1);
    rt.r[3] = anim_base +% 0x30;
    rt.r[1] = v0;
    rt.r[2] = rt.r[14];
    rt.recompReturn(rt.r[14]);
}

/// Copy animator `(x_vec, y_vec)` (`+0x30/+0x34`) for proc `r0` into `[r1]` (`0x080135FC`).
pub fn animReadVecPairAbi() callconv(.c) void {
    if (!abi.enter(0x080135FC)) return;
    abi.fetches(23);
    const anim_base = abi.read32(0x08013628);
    const proc_base = abi.read32(0x0801362C);
    const proc_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const anim = resolveAnimAddr(proc_base, anim_base, proc_idx);
    const src = anim +% 0x30;
    const v0 = abi.read32(src);
    const v1 = abi.read32(src +% 4);
    abi.write32(rt.r[1], v0);
    abi.write32(rt.r[1] +% 4, v1);
    rt.r[2] = v0;
    rt.r[3] = v1;
    rt.r[0] = rt.r[14];
    rt.recompReturn(rt.r[14]);
}

/// Reset timer `+0x1C = 0` and set animator `+0x04/+0x08 = r1` (`0x08013678`).
pub fn animResetTimerAndScriptAbi() callconv(.c) void {
    if (!abi.enter(0x08013678)) return;
    abi.fetches(19);
    const proc_base = abi.read32(0x0801369C);
    const anim_base = abi.read32(0x080136A0);
    const proc_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const anim = resolveAnimAddr(proc_base, anim_base, proc_idx);
    abi.write16(anim +% 0x1C, 0);
    abi.write32(anim +% 4, rt.r[1]);
    abi.write32(anim +% 8, rt.r[1]);
    rt.r[0] = anim;
    abi.setRegNz(&rt.r[2], 0);
    rt.r[3] = anim_base;
    rt.recompReturn(rt.r[14]);
}

/// Assign animation script table `r1` sub-entry `r2` onto proc `r0` animator (`0x080136D8`).
pub fn animAssignScriptSubEntryAbi() callconv(.c) void {
    if (!abi.enter(0x080136D8)) return;
    abi.fetches(29);
    const proc_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const table = rt.r[1];
    const sub_idx: u16 = @truncate(rt.r[2]);
    const proc_base = abi.read32(0x08013710);
    const anim_base = abi.read32(0x08013714);
    const anim = resolveAnimAddr(proc_base, anim_base, proc_idx);
    abi.write16(anim +% 0x1C, 0);
    const script_ptr = abi.read32(table +% (@as(u32, sub_idx) << 2) +% 4);
    abi.write32(anim +% 4, script_ptr);
    abi.write32(anim +% 8, script_ptr);
    abi.write32(anim +% 0x48, table);
    const param0 = abi.read32(table);
    abi.write32(anim +% 0x20, param0);
    rt.r[1] = param0;
    rt.r[2] = script_ptr;
    rt.r[3] = 0;
    rt.r[0] = rt.r[14];
    rt.recompReturn(rt.r[14]);
}

fn writeAnim32(comptime field_off: u32, comptime anim_pool_ref: u32, comptime proc_pool_ref: u32) void {
    abi.fetches(20);
    const anim_base = abi.read32(anim_pool_ref);
    const proc_base = abi.read32(proc_pool_ref);
    const proc_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const anim = resolveAnimAddr(proc_base, anim_base, proc_idx);
    const val = rt.r[1];
    abi.write32(anim +% field_off, val);
    rt.r[0] = anim +% field_off;
    rt.r[2] = abi.read16(proc_base +% @as(u32, @bitCast(@as(i32, proc_idx) *% 0x60)) +% 0x26);
    rt.r[3] = anim_base +% field_off;
    rt.r[0] = rt.r[14];
    rt.recompReturn(rt.r[14]);
}

fn writeAnim16(comptime field_off: u32, comptime anim_pool_ref: u32, comptime proc_pool_ref: u32, comptime add_after: bool) void {
    abi.fetches(if (add_after) 20 else 19);
    const anim_base = abi.read32(anim_pool_ref);
    const proc_base = abi.read32(proc_pool_ref);
    const proc_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const anim = resolveAnimAddr(proc_base, anim_base, proc_idx);
    const val16: u16 = @truncate(rt.r[1]);
    abi.write16(anim +% field_off, val16);
    rt.r[2] = abi.read16(proc_base +% @as(u32, @bitCast(@as(i32, proc_idx) *% 0x60)) +% 0x26);
    rt.r[3] = proc_base;
    rt.r[0] = rt.r[14];
    rt.recompReturn(rt.r[14]);
}

/// Set animator `+0x20` (`u32`) (`0x08013718`).
pub fn animSetField20Abi() callconv(.c) void {
    if (!abi.enter(0x08013718)) return;
    writeAnim32(0x20, 0x0801373C, 0x08013740);
}

/// Set animator X coordinate `+0x3C` (`u16`) (`0x08013744`).
pub fn animSetCoordXAbi() callconv(.c) void {
    if (!abi.enter(0x08013744)) return;
    writeAnim16(0x3C, 0x08013768, 0x0801376C, false);
}

/// Set animator Y coordinate `+0x3E` (`u16`) (`0x08013794`).
pub fn animSetCoordYAbi() callconv(.c) void {
    if (!abi.enter(0x08013794)) return;
    writeAnim16(0x3E, 0x080137B8, 0x080137BC, false);
}

/// Set animator `(x, y)` coordinates `+0x3C/+0x3E` (`0x080137E4`).
pub fn animSetCoordXYAbi() callconv(.c) void {
    if (!abi.enter(0x080137E4)) return;
    abi.fetches(25);
    const anim_base = abi.read32(0x08013814);
    const proc_base = abi.read32(0x08013818);
    const proc_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const anim = resolveAnimAddr(proc_base, anim_base, proc_idx);
    abi.write16(anim +% 0x3C, @truncate(rt.r[1]));
    abi.write16(anim +% 0x3E, @truncate(rt.r[2]));
    rt.r[3] = abi.read16(proc_base +% @as(u32, @bitCast(@as(i32, proc_idx) *% 0x60)) +% 0x26);
    rt.r[0] = rt.r[14];
    rt.recompReturn(rt.r[14]);
}

/// Set animator `+0x40` (`u16`) (`0x08013878`).
pub fn animSetField40Abi() callconv(.c) void {
    if (!abi.enter(0x08013878)) return;
    writeAnim16(0x40, 0x0801389C, 0x080138A0, true);
}

/// Set animator `+0x44` (`u32`) (`0x080138CC`).
pub fn animSetField44Abi() callconv(.c) void {
    if (!abi.enter(0x080138CC)) return;
    writeAnim32(0x44, 0x080138F0, 0x080138F4);
}

/// Set OAM queue entry fields `+0x6, +0x8, +0xA` at `0x0201_1D24[r0 * 16]` (`0x08014CE8`).
pub fn oamQueueSetFields6ToAAbi() callconv(.c) void {
    if (!abi.enter(0x08014CE8)) return;
    abi.fetches(12);
    hal.video.setOamQueueCoords(
        @as(usize, @as(u16, @truncate(rt.r[0]))),
        @truncate(rt.r[1]),
        @truncate(rt.r[2]),
        @truncate(rt.r[3]),
    );
    rt.r[0] = rt.r[14];
    rt.recompReturn(rt.r[14]);
}

/// Set OAM queue entry halfwords `+0xC` and `+0xE` at `0x0201_1D24[r0 * 16]` (`0x08014D00`).
pub fn oamQueueSetFieldsCToEAbi() callconv(.c) void {
    if (!abi.enter(0x08014D00)) return;
    abi.fetches(8);
    const idx: usize = @as(u16, @truncate(rt.r[0]));
    rt.r[3] = types.addr.oam_queue;
    abi.setRegNz(&rt.r[0], rt.r[0] << 4);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    hal.video.setOamQueueTail(idx, @truncate(rt.r[1]), @truncate(rt.r[2]));
    abi.retLr();
}

/// Read halfword at `[r0]` (`0x08014DA0`).
pub fn oamReadHalfwordAbi() callconv(.c) void {
    if (!abi.enter(0x08014DA0)) return;
    abi.fetches(4);
    rt.r[0] = abi.read16(rt.r[0]);
    abi.retLr();
}

/// Allocate first free OAM queue slot in `0..31` and zero its `+0x6` and `+0xC` halfwords (`0x08014BA8`).
pub fn oamQueueSlotAllocAbi() callconv(.c) void {
    if (!abi.enter(0x08014BA8)) return;
    abi.fetches(8);
    var idx: u32 = 0;
    while (idx < hal.video.oam_queue_count) : (idx += 1) {
        abi.fetches(7);
        const flag_addr = hal.video.oamQueueUsedAddr(@intCast(idx));
        const used = hal.video.readOamQueueUsed(@intCast(idx));
        rt.cpuSub(null, used, 0, true);
        if (used == 0) {
            abi.fetches(13);
            hal.video.writeOamQueueUsed(@intCast(idx), 1);
            const entry = hal.video.resetOamQueueSlot(@intCast(idx));
            rt.r[1] = rt.r[14];
            rt.r[2] = flag_addr;
            rt.r[3] = entry +% 0x6;
            rt.cpuAdd(&rt.r[0], idx, 0, true);
            abi.retLr();
            return;
        }
        abi.fetches(6);
    }
    abi.fetches(9);
    rt.r[1] = rt.r[14];
    rt.r[2] = hal.video.oamQueueUsedAddr(hal.video.oam_queue_count - 1);
    rt.r[3] = hal.video.oamQueueAddr(hal.video.oam_queue_count) +% 0x6;
    abi.setRegNz(&rt.r[0], 1);
    rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
    abi.retLr();
}

/// Clear sprite entry `+0x3A = 0` and reset flag `+0x39 = 0xFE` (`0x08011CF0`).
pub fn spriteEntryClearFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x08011CF0)) return;
    abi.fetches(10);
    abi.write8(rt.r[0] +% 0x3A, 0);
    abi.write8(rt.r[0] +% 0x39, 0xFE);
    rt.r[2] = rt.r[0] +% 0x3A;
    abi.setRegNz(&rt.r[1], 0xFE);
    rt.r[0] +%= 0x39;
    abi.retLr();
}

/// Write 4 sprite OAM halfwords `(r1, r2, r3, sp[0])` into `0x0201_1924[(r0 << 4) + 3/7/11/15]` (`0x08014B54`).
pub fn oamAffineMatrixWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08014B54)) return;
    abi.fetches(42);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);

    const arg3: u16 = @truncate(abi.read32(rt.r[13] +% 0x18));
    const base_slot = rt.r[0] << 4;
    const affine_base: usize = @as(usize, @as(u16, @truncate(rt.r[0]))) * 4;
    const pad_off = @offsetOf(types.OamAttr, "affine_pad");

    abi.write16(mem.oamAttrAddr(affine_base + 0) +% pad_off, @truncate(rt.r[1]));
    abi.write16(mem.oamAttrAddr(affine_base + 1) +% pad_off, @truncate(rt.r[2]));
    const old2 = abi.read16(mem.oamAttrAddr(affine_base + 2) +% pad_off);
    abi.write16(mem.oamAttrAddr(affine_base + 2) +% pad_off, @truncate(rt.r[3]));
    const old3 = abi.read16(mem.oamAttrAddr(affine_base + 3) +% pad_off);
    abi.write16(mem.oamAttrAddr(affine_base + 3) +% pad_off, arg3);

    rt.r[1] = old3;
    rt.r[2] = old2;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[8] = rt.r[3];
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(((base_slot +% 15) << 1));
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Set animator 24.8 fixed-point offset `(i16(r1) << 8, i16(r2) << 8)` at `+0x14/+0x18` (`0x0801A0EC`).
pub fn animSetFixed248OffsetAbi() callconv(.c) void {
    if (!abi.enter(0x0801A0EC)) return;
    abi.fetches(13);
    const anim_base = types.addr.anim_pool;
    const slot = mem.animSlotAddr(@as(usize, @as(u16, @truncate(rt.r[0]))));
    const fx1: i32 = @as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[1]))))) << 8;
    const fx2: i32 = @as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[2]))))) << 8;
    const val_x: u32 = @bitCast(fx1);
    const val_y: u32 = @bitCast(fx2);
    abi.write32(slot +% 0x14, val_x);
    abi.write32(slot +% 0x18, val_y);
    rt.r[0] = anim_base;
    rt.r[1] = val_x;
    abi.setRegNz(&rt.r[2], val_y);
    rt.r[3] = slot;
    abi.retLr();
}

/// Read animator `+0x2C` word for slot `r0` (`0x0801A1AC`).
pub fn animReadStateWord2CAbi() callconv(.c) void {
    if (!abi.enter(0x0801A1AC)) return;
    abi.fetches(8);
    const slot = mem.animSlotAddr(@as(usize, @as(u16, @truncate(rt.r[0]))));
    rt.r[1] = types.addr.anim_pool;
    rt.r[0] = abi.read32(slot +% 0x2C);
    abi.retLr();
}

/// Read and clear animator `+0x2C` word for slot `r0` (`0x0801A1BC`).
pub fn animConsumeStateWord2CAbi() callconv(.c) void {
    if (!abi.enter(0x0801A1BC)) return;
    abi.fetches(10);
    const slot = mem.animSlotAddr(@as(usize, @as(u16, @truncate(rt.r[0]))));
    const prev = abi.read32(slot +% 0x2C);
    abi.write32(slot +% 0x2C, 0);
    rt.r[0] = prev;
    rt.r[1] = slot;
    abi.setRegNz(&rt.r[2], 0);
    abi.retLr();
}

fn allocOamSheetWithOffset(comptime pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(11);
    abi.pushLr();
    rt.r[1] = rt.r[0] & 0xFFFF;
    rt.r[0] = abi.read32(pool_ref);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(winPrimarySlotRegisterAbi, ret_addr)) return;
    abi.fetches(4);
    finishPoppedLr(1);
}

fn procSlotAnimHandle(comptime proc_pool_ref: u32, slot_reg: u32) u16 {
    const base = abi.read32(proc_pool_ref);
    const slot_i: u32 = @bitCast(abi.signExtend16(@truncate(slot_reg)));
    return abi.read16(base +% (slot_i * 96) +% 0x26);
}

/// Allocate sprite/OAM queue entry using palette/tile count from `0x08012568` (`0x0801253C`).
pub fn spriteOamQueueAllocAbi() callconv(.c) void {
    if (!abi.enter(0x0801253C)) return;
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;

    const tbl = abi.read32(0x08012568);
    const v0 = abi.read16(tbl) << 1;
    const v1 = abi.read16(tbl +% (0x81 << 3));
    rt.r[1] = (v1 +% v0) & 0xFFFF;
    abi.write32(rt.r[13], 0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(proc.winTextSlotQueryZeroAbi, 0x0801255F)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], rt.r[0] & 0xFFFF);
    rt.r[13] +%= 4;
    finishPoppedLr(1);
}

/// Bind/load sprite descriptor `0x080127AC` at offset `u16(r0)` (`0x08012794`).
pub fn spriteDescLoadSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x08012794)) return;
    allocOamSheetWithOffset(0x080127AC, 0x080127A7);
}

/// Bind/load sprite descriptor `0x08012A2C` at offset `u16(r0)` (`0x08012A14`).
pub fn spriteDescLoadSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x08012A14)) return;
    allocOamSheetWithOffset(0x08012A2C, 0x08012A27);
}

/// Bind/load sprite descriptor `0x08012A48` at offset `u16(r0)` (`0x08012A30`).
pub fn spriteDescLoadSlotCAbi() callconv(.c) void {
    if (!abi.enter(0x08012A30)) return;
    allocOamSheetWithOffset(0x08012A48, 0x08012A43);
}

/// Bind/load sprite descriptor `0x08012A64` at offset `u16(r0)` (`0x08012A4C`).
pub fn spriteDescLoadSlotDAbi() callconv(.c) void {
    if (!abi.enter(0x08012A4C)) return;
    allocOamSheetWithOffset(0x08012A64, 0x08012A5F);
}

/// Release/clear signed animator handle `i16(r0)` via `0x08019FD8` (`0x080134F8`).
pub fn animReleaseSignedHandleAbi() callconv(.c) void {
    if (!abi.enter(0x080134F8)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    if (!abi.call(state.init.stateReleaseAnimatorSlotCoreAbi, 0x08013503)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn any free animator (`0xFF`) with `(r0, r1, u8(r2))` via `0x08013508` (`0x08013530`).
pub fn animSpawnFreeSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08013530)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[3] = rt.r[2] & 0xFF;
    abi.setRegNz(&rt.r[0], 0xFF);
    rt.r[1] = rt.r[4];
    rt.r[2] = rt.r[5];
    if (!abi.call(proc.procSpriteListUpdateAbi, 0x08013545)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], @bitCast(abi.signExtend8(@truncate(rt.r[0]))));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    finishPoppedLr(1);
}

/// Set animator position `(i16(r1), i16(r2))` for proc slot `i16(r0)->+0x26` (`0x08013550`).
pub fn animSetProcSlotPosAbi() callconv(.c) void {
    if (!abi.enter(0x08013550)) return;
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = procSlotAnimHandle(0x08013574, rt.r[0]);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    rt.r[2] = @bitCast(abi.signExtend16(@truncate(rt.r[2])));
    if (!abi.call(animSetFixed248OffsetAbi, 0x0801356F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Step animator for proc slot `i16(r0)->+0x26` via `0x0801A15C` (`0x08013578`).
pub fn animStepProcSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08013578)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = procSlotAnimHandle(0x08013594, rt.r[0]);
    if (!abi.call(state.init.stateStepAnimatorSlotCoreAbi, 0x0801358F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Query signed animator state for proc slot `i16(r0)->+0x26` via `0x0801A1AC` (`0x08013630`).
pub fn animQueryProcSlotStateAbi() callconv(.c) void {
    if (!abi.enter(0x08013630)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[0] = procSlotAnimHandle(0x08013650, rt.r[0]);
    if (!abi.call(animReadStateWord2CAbi, 0x08013647)) return;
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], @bitCast(abi.signExtend16(@truncate(rt.r[0]))));
    finishPoppedLr(1);
}

/// Query and consume signed animator state for proc slot `i16(r0)->+0x26` via `0x0801A1BC` (`0x08013654`).
pub fn animConsumeProcSlotStateAbi() callconv(.c) void {
    if (!abi.enter(0x08013654)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[0] = procSlotAnimHandle(0x08013674, rt.r[0]);
    if (!abi.call(animConsumeStateWord2CAbi, 0x0801366B)) return;
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], @bitCast(abi.signExtend16(@truncate(rt.r[0]))));
    finishPoppedLr(1);
}

/// Clear all `0x80` OAM slots via `0x08014B14` and zero counter `0x08014B50` (`0x08014B3C`).
pub fn oamPoolClearAllAbi() callconv(.c) void {
    if (!abi.enter(0x08014B3C)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0x80);
    if (!abi.call(oamSlotRangeClearAbi, 0x08014B47)) return;
    abi.fetches(7);
    const dst = abi.read32(0x08014B50);
    rt.r[1] = dst;
    abi.write16(dst, 0);
    abi.popReturn();
}

/// Set `(x=r1, y=r2, attr=r3)` on 16-byte sprite entry `r0` and refresh via `0x08014BF8` (`0x08014C98`).
pub fn oamEntrySetPosAttrRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08014C98)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[5] = abi.read32(0x08014CB0);
    rt.r[4] = (rt.r[0] << 4) +% rt.r[5];
    abi.write16(rt.r[4], @truncate(rt.r[1]));
    abi.write16(rt.r[4] +% 2, @truncate(rt.r[2]));
    abi.write16(rt.r[4] +% 4, @truncate(rt.r[3]));
    if (!abi.call(oamAffineEntryRefreshAbi, 0x08014CAB)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Set `(x=r1, y=r2)` on 16-byte sprite entry `r0` and refresh via `0x08014BF8` (`0x08014CB4`).
pub fn oamEntrySetPosRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08014CB4)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(0x08014CCC);
    const entry = (rt.r[0] << 4) +% rt.r[4];
    abi.write16(entry, @truncate(rt.r[1]));
    abi.write16(entry +% 2, @truncate(rt.r[2]));
    if (!abi.call(oamAffineEntryRefreshAbi, 0x08014CC5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Set `attr=r1` on 16-byte sprite entry `r0` and refresh via `0x08014BF8` (`0x08014CD0`).
pub fn oamEntrySetAttrRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08014CD0)) return;
    abi.fetches(9);
    abi.pushLr();
    const entry = (rt.r[0] << 4) +% abi.read32(0x08014CE4);
    abi.write16(entry +% 4, @truncate(rt.r[1]));
    if (!abi.call(oamAffineEntryRefreshAbi, 0x08014CDF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Push default blend/depth args `(0, 0, -1)` and invoke `0x08014DA4` (`0x0801539C`).
pub fn oamEnqueueEntryDefaultAbi() callconv(.c) void {
    if (!abi.enter(0x0801539C)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0xC;

    abi.write32(rt.r[13], 0);
    abi.write32(rt.r[13] +% 4, 0);
    abi.write32(rt.r[13] +% 8, @bitCast(@as(i32, -1)));
    if (!abi.call(oamEnqueueEntryBlendDepthAbi, 0x080153B3)) return;

    abi.fetches(6);
    rt.r[13] +%= 0xC;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    finishPoppedLr(1);
}

/// Cache active animator's word `+0x44` to `0x08015408` and dispatch `0x0807B454` (`0x080153D4`).
pub fn oamActiveAnimatorDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x080153D4)) return;
    abi.fetches(25);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[5] = abi.read32(0x08015408);
    const anim_base = abi.read32(0x0801540C);
    const proc_base = abi.read32(0x08015410);
    rt.r[4] = abi.read32(0x08015414);
    const proc_slot: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[4])));
    const anim_slot = abi.read16(proc_base +% (proc_slot * 96) +% 0x26);
    const word_addr = anim_base +% 0x44 +% (@as(u32, anim_slot) * 0x4C);
    abi.write32(rt.r[5], abi.read32(word_addr));
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(rt.r[4])));
    rt.r[1] = abi.read32(0x08015418);
    if (!abi.call(math.callViaR2, 0x08015403)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Forward sprite queue call to `0x080157E4` with stack args `(0, i16(r3))` (`0x0801585C`).
pub fn oamQueuePushDefaultAbi() callconv(.c) void {
    if (!abi.enter(0x0801585C)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 8;
    abi.write32(rt.r[13] +% 4, @bitCast(abi.signExtend16(@truncate(rt.r[3]))));
    abi.write32(rt.r[13], 0);
    if (!abi.call(oamQueuePushWrapperAbi, 0x0801586F)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    finishPoppedLr(1);
}

/// Reset full `0x80`-entry OAM table, set limit `0x10` and zero count (`0x080159CC`).
pub fn oamTableResetAllAbi() callconv(.c) void {
    if (!abi.enter(0x080159CC)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0x80);
    if (!abi.call(oamSlotRangeClearAbi, 0x080159D7)) return;
    abi.fetches(10);
    abi.write16(abi.read32(0x080159E8), 0x10);
    const cnt_addr = abi.read32(0x080159EC);
    rt.r[1] = cnt_addr;
    abi.write16(cnt_addr, 0);
    abi.popReturn();
}

/// Reset upper `0x70` OAM slots `(0x10..0x80)` and set limit `0x10` (`0x080159F0`).
pub fn oamTableResetUpperAbi() callconv(.c) void {
    if (!abi.enter(0x080159F0)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0x10);
    abi.setRegNz(&rt.r[1], 0x70);
    if (!abi.call(oamSlotRangeClearAbi, 0x080159FB)) return;
    abi.fetches(7);
    const lim_addr = abi.read32(0x08015A04);
    rt.r[1] = lim_addr;
    abi.write16(lim_addr, 0x10);
    abi.popReturn();
}

/// Upload `1024`-byte OAM buffer `0x08015A34` to GBA hardware OAM `0x0700_0000` (`0x08015A20`).
pub fn oamShadowBufferUploadAbi() callconv(.c) void {
    if (!abi.enter(0x08015A20)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08015A34);
    abi.setRegNz(&rt.r[1], 0x0700_0000);
    abi.setRegNz(&rt.r[2], 0x400);
    if (!abi.call(dma.fastCopy32Abi, 0x08015A31)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Position animator `r0` relative to `0x60`-strided descriptor `[0x08049588]` and camera `[0x08049590]` via `0x08013550` (`0x08049554`).
pub fn animPositionRelativeToCameraAbi() callconv(.c) void {
    if (!abi.enter(0x08049554)) return;
    abi.fetches(25);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    abi.setRegNz(&rt.r[1], 0);
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08049588))));
    const entry = (((idx << 1) +% idx) << 5) +% abi.read32(0x0804958C);
    const cam = abi.read32(abi.read32(0x08049590));
    rt.r[4] = abi.read16(entry +% 0x1E);
    rt.r[5] = abi.read16(cam +% 0x1A);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[4] +% rt.r[5])));
    rt.r[2] = @bitCast(abi.signExtend16(@truncate(abi.read16(entry +% 0x20) +% abi.read16(cam +% 0x1E))));
    rt.r[3] = abi.read16(cam +% 0x1E);
    if (!abi.call(animSetProcSlotPosAbi, 0x08049583)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn callWin1256CStep(
    comptime p0_ref: u32,
    comptime a2: u32,
    comptime a3: u32,
    comptime ret_addr: u32,
    ptr_val: ?u32,
) bool {
    rt.r[0] = ptr_val orelse abi.read32(p0_ref);
    abi.setRegNz(&rt.r[2], a2);
    abi.setRegNz(&rt.r[3], a3);
    return abi.call(winPrimarySlotRegisterAbi, ret_addr);
}

fn runWin1256CChain2(
    comptime p0_ref: u32,
    comptime r0_addr: u32,
    comptime p1_ref: u32,
    comptime r1_addr: u32,
) void {
    abi.fetches(11);
    abi.pushLr();
    rt.r[1] = rt.r[0] & 0xFFFF;
    if (!callWin1256CStep(p0_ref, 0, 0, r0_addr, null)) return;

    abi.fetches(8);
    rt.r[1] = rt.r[0];
    if (!callWin1256CStep(p1_ref, 0, 0, r1_addr, null)) return;

    abi.fetches(6);
    rt.r[1] = rt.r[0];
    finishPoppedLr(1);
}

fn runWin1256CChain3(
    comptime p0_ref: u32,
    comptime r0_addr: u32,
    comptime p1_ref: u32,
    comptime a2_1: u32,
    comptime a3_1: u32,
    comptime r1_addr: u32,
    comptime p2_ref: u32,
    comptime a2_2: u32,
    comptime a3_2: u32,
    comptime r2_addr: u32,
    comptime reuse_p1_r4: bool,
) void {
    abi.fetches(11);
    abi.pushLr();
    if (reuse_p1_r4) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[4]);
    }
    rt.r[1] = rt.r[0] & 0xFFFF;
    if (!callWin1256CStep(p0_ref, 0, 0, r0_addr, null)) return;

    abi.fetches(if (reuse_p1_r4) 9 else 8);
    rt.r[1] = rt.r[0];
    const p1_cached = if (reuse_p1_r4) abi.read32(p1_ref) else 0;
    if (reuse_p1_r4) rt.r[4] = p1_cached;
    if (!callWin1256CStep(p1_ref, a2_1, a3_1, r1_addr, if (reuse_p1_r4) p1_cached else null)) return;

    abi.fetches(8);
    rt.r[1] = rt.r[0];
    if (!callWin1256CStep(p2_ref, a2_2, a3_2, r2_addr, if (reuse_p1_r4) rt.r[4] else null)) return;

    abi.fetches(if (reuse_p1_r4) 7 else 6);
    rt.r[1] = rt.r[0];
    if (reuse_p1_r4) {
        rt.r[4] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    finishPoppedLr(1);
}

fn updateAnimByteFlag(comptime use_arg_bit: bool, comptime bit_shift: u5, comptime mask_or: u8, comptime clear_only: bool, comptime ret_1: u32, comptime ret_2: u32) void {
    abi.fetches(if (use_arg_bit) 15 else 12);
    abi.pushLr();
    rt.r[13] -%= 4;
    if (use_arg_bit) {
        abi.write32(rt.r[13], rt.r[6]);
        rt.r[13] -%= 4;
    }
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const slot = rt.r[0];
    const bit_val: u8 = @truncate(rt.r[1] & 1);
    const anim_idx: u32 = @bitCast(abi.signExtend16(@truncate(slot)));
    if (use_arg_bit) {
        rt.r[4] = rt.r[1] & 0xFF;
        rt.r[5] = anim_idx;
        rt.r[6] = rt.r[13];
    } else {
        rt.r[4] = anim_idx;
        rt.r[5] = rt.r[13];
    }
    rt.r[0] = anim_idx;
    rt.r[1] = rt.r[13];
    if (!abi.call(animReadVecPairAbi, ret_1)) return;

    abi.fetches(if (use_arg_bit) 16 else if (clear_only) 12 else 11);
    const sp_base = rt.r[13];
    const old_b1 = abi.read8(sp_base +% 1);
    const new_b1: u8 = if (use_arg_bit)
        (old_b1 & ~mask_or) | (bit_val << bit_shift)
    else if (clear_only)
        old_b1 & ~mask_or
    else
        old_b1 | mask_or;
    abi.write8(sp_base +% 1, new_b1);
    rt.r[0] = anim_idx;
    rt.r[1] = abi.read32(sp_base);
    rt.r[2] = abi.read32(sp_base +% 4);
    if (!abi.call(animSetVecPairAbi, ret_2)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    if (use_arg_bit) {
        rt.r[6] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    abi.popReturn();
}

/// Initialize a `0x40`-byte window/sprite descriptor (`r0`) from `(r1..r3, stack args)` (`0x0801241C`).
pub fn winSpriteDescInitAbi() callconv(.c) void {
    if (!abi.enter(0x0801241C)) return;
    abi.fetches(49);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const obj = rt.r[0];
    rt.r[12] = obj;
    const arg4 = abi.read32(rt.r[13] +% 0x10);
    const arg5 = abi.read32(rt.r[13] +% 0x14);
    const arg6 = abi.read32(rt.r[13] +% 0x18) & 0xFFFF;
    const w = rt.r[1] & 0xFFFF;
    const h = rt.r[2] & 0xFFFF;
    rt.r[6] = obj;
    abi.write32(obj +% 0x20, arg4);
    abi.write32(obj +% 0x24, 0);
    abi.write32(obj +% 0x28, rt.r[3]);
    abi.write16(obj +% 0x2C, @truncate(arg5));
    abi.write16(obj +% 0x2E, 0);
    abi.write16(obj +% 0x36, @truncate(arg6));
    abi.write16(obj +% 0x34, @truncate(arg6));
    abi.write8(obj +% 0x38, 0);
    abi.write8(obj +% 0x30, @truncate(w));
    abi.write8(obj +% 0x31, @truncate(h));
    abi.write8(obj +% 0x32, @truncate(w));
    abi.write8(obj +% 0x33, @truncate(h));
    abi.write8(obj +% 0x39, 0xFF);
    abi.write8(obj +% 0x3A, 2);
    abi.write32(obj +% 0x3C, abi.read32(0x0801247C));
    abi.setRegNz(&rt.r[0], obj +% 0x40);
    abi.write8(rt.r[0], 0);
    abi.setRegNz(&rt.r[3], 0);
    abi.setRegNz(&rt.r[4], 0);
    abi.setRegNz(&rt.r[5], arg5);
    rt.r[1] = obj +% 0x3A;
    rt.r[2] = h;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// End all 3 UI/window proc pools `0x080124EC..0x080124F4` (`0x080124D4`).
pub fn winOverlayProcsKillAllAbi() callconv(.c) void {
    if (!abi.enter(0x080124D4)) return;
    abi.fetches(6);
    abi.pushLr();
    inline for ([_]struct { ref: u32, ret: u32 }{
        .{ .ref = 0x080124EC, .ret = 0x080124DD },
        .{ .ref = 0x080124F0, .ret = 0x080124E3 },
        .{ .ref = 0x080124F4, .ret = 0x080124E9 },
    }) |step| {
        if (step.ref != 0x080124EC) abi.fetches(5);
        rt.r[0] = abi.read32(step.ref);
        if (!abi.call(proc.procKillByScriptDefAbi, step.ret)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}

/// Look up glyph/window table word `[0x08012538][r1]` and invoke `0x080124F8` (`0x080124FC`).
pub fn winGlyphSlotQueryAbi() callconv(.c) void {
    if (!abi.enter(0x080124FC)) return;
    abi.fetches(26);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const tbl = abi.read32(0x08012538);
    const key = rt.r[1] & 0xFF;
    const len = abi.read16(tbl +% (key << 1)) << 1;
    const off = abi.read16(tbl +% (0x81 << 3) +% (key << 1));
    rt.r[5] = tbl;
    rt.r[6] = 0x81 << 3;
    rt.r[1] = (off +% len) & 0xFFFF;
    rt.r[2] &= 0xFF;
    rt.r[3] = key;
    abi.setRegNz(&rt.r[4], 0);
    abi.write32(rt.r[13], 0);
    if (!abi.call(proc.winTextSlotQueryZeroAbi, 0x0801252D)) return;

    abi.fetches(8);
    rt.r[0] &= 0xFFFF;
    rt.updateNz(rt.r[0]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    finishPoppedLr(1);
}

/// 3-segment tile/window setup chain starting at `0x08012650` (`0x0801261C`).
pub fn winTileChain3SegAAbi() callconv(.c) void {
    if (!abi.enter(0x0801261C)) return;
    runWin1256CChain3(0x08012650, 0x0801262F, 0x08012654, 1, 1, 0x0801263B, 0x08012658, 0, 0, 0x08012647, false);
}

/// 3-segment tile/window setup chain starting at `0x08012694` (`0x0801265C`).
pub fn winTileChain3SegBAbi() callconv(.c) void {
    if (!abi.enter(0x0801265C)) return;
    runWin1256CChain3(0x08012694, 0x0801266F, 0x08012698, 1, 1, 0x0801267D, 0, 0, 0, 0x08012689, true);
}

/// 2-segment tile/window setup chain (`0x080126C4 -> 0x080126C8`) (`0x0801269C`).
pub fn winTileChain2SegAAbi() callconv(.c) void {
    if (!abi.enter(0x0801269C)) return;
    runWin1256CChain2(0x080126C4, 0x080126AF, 0x080126C8, 0x080126BB);
}

/// 2-segment tile/window setup chain (`0x080126F4 -> 0x080126F8`) (`0x080126CC`).
pub fn winTileChain2SegBAbi() callconv(.c) void {
    if (!abi.enter(0x080126CC)) return;
    runWin1256CChain2(0x080126F4, 0x080126DF, 0x080126F8, 0x080126EB);
}

/// 2-segment tile/window setup chain (`0x08012724 -> 0x08012728`) (`0x080126FC`).
pub fn winTileChain2SegCAbi() callconv(.c) void {
    if (!abi.enter(0x080126FC)) return;
    runWin1256CChain2(0x08012724, 0x0801270F, 0x08012728, 0x0801271B);
}

/// 3-segment tile/window setup chain starting at `0x080127E4` (`0x080127B0`).
pub fn winTileChain3SegCAbi() callconv(.c) void {
    if (!abi.enter(0x080127B0)) return;
    runWin1256CChain3(0x080127E4, 0x080127C3, 0x080127E8, 1, 1, 0x080127CF, 0x080127EC, 0, 0, 0x080127DB, false);
}

/// 3-segment tile/window setup chain starting at `0x08012824` (`0x080127F0`).
pub fn winTileChain3SegDAbi() callconv(.c) void {
    if (!abi.enter(0x080127F0)) return;
    runWin1256CChain3(0x08012824, 0x08012803, 0x08012828, 1, 1, 0x0801280F, 0x0801282C, 0, 0, 0x0801281B, false);
}

/// 3-segment tile/window setup chain starting at `0x08012868` (`0x08012834`).
pub fn winTileChain3SegEAbi() callconv(.c) void {
    if (!abi.enter(0x08012834)) return;
    runWin1256CChain3(0x08012868, 0x08012847, 0x0801286C, 1, 1, 0x08012853, 0x08012870, 0, 0, 0x0801285F, false);
}

/// 3-segment tile/window setup chain starting at `0x080128A8` (`0x08012874`).
pub fn winTileChain3SegFAbi() callconv(.c) void {
    if (!abi.enter(0x08012874)) return;
    runWin1256CChain3(0x080128A8, 0x08012887, 0x080128AC, 0, 0, 0x08012893, 0x080128B0, 1, 1, 0x0801289F, false);
}

/// 2-segment tile/window setup chain (`0x080128DC -> 0x080128E0`) (`0x080128B4`).
pub fn winTileChain2SegDAbi() callconv(.c) void {
    if (!abi.enter(0x080128B4)) return;
    runWin1256CChain2(0x080128DC, 0x080128C7, 0x080128E0, 0x080128D3);
}

/// 2-segment tile/window setup chain (`0x0801290C -> 0x08012910`) (`0x080128E4`).
pub fn winTileChain2SegEAbi() callconv(.c) void {
    if (!abi.enter(0x080128E4)) return;
    runWin1256CChain2(0x0801290C, 0x080128F7, 0x08012910, 0x08012903);
}

/// 2-segment tile/window setup chain (`0x0801293C -> 0x08012940`) (`0x08012914`).
pub fn winTileChain2SegFAbi() callconv(.c) void {
    if (!abi.enter(0x08012914)) return;
    runWin1256CChain2(0x0801293C, 0x08012927, 0x08012940, 0x08012933);
}

/// 2-segment tile/window setup chain (`0x0801296C -> 0x08012970`) (`0x08012944`).
pub fn winTileChain2SegGAbi() callconv(.c) void {
    if (!abi.enter(0x08012944)) return;
    runWin1256CChain2(0x0801296C, 0x08012957, 0x08012970, 0x08012963);
}

/// 2-segment tile/window setup chain (`0x0801299C -> 0x080129A0`) (`0x08012974`).
pub fn winTileChain2SegHAbi() callconv(.c) void {
    if (!abi.enter(0x08012974)) return;
    runWin1256CChain2(0x0801299C, 0x08012987, 0x080129A0, 0x08012993);
}

/// 3-segment tile/window setup chain starting at `0x080129DC` (`0x080129A4`).
pub fn winTileChain3SegGAbi() callconv(.c) void {
    if (!abi.enter(0x080129A4)) return;
    runWin1256CChain3(0x080129DC, 0x080129B7, 0x080129E0, 1, 1, 0x080129C5, 0, 0, 0, 0x080129D1, true);
}

/// 2-segment tile/window setup chain (`0x08012A0C -> 0x08012A10`) (`0x080129E4`).
pub fn winTileChain2SegIAbi() callconv(.c) void {
    if (!abi.enter(0x080129E4)) return;
    runWin1256CChain2(0x08012A0C, 0x080129F7, 0x08012A10, 0x08012A03);
}

/// Set animator horizontal-flip bit (`0x10` in OAM byte `+1`) from `r1 & 1` (`0x08013454`).
pub fn animSetHFlipBitAbi() callconv(.c) void {
    if (!abi.enter(0x08013454)) return;
    updateAnimByteFlag(true, 4, 0x10, false, 0x0801346F, 0x0801348B);
}

/// Set animator vertical-flip bit (`0x20` in OAM byte `+1`) from `r1 & 1` (`0x08013494`).
pub fn animSetVFlipBitAbi() callconv(.c) void {
    if (!abi.enter(0x08013494)) return;
    updateAnimByteFlag(true, 5, 0x20, false, 0x080134AF, 0x080134CB);
}

/// Hide animator OAM (`byte[+1] |= 0x02`) (`0x080148DC`).
pub fn animHideOamAbi() callconv(.c) void {
    if (!abi.enter(0x080148DC)) return;
    updateAnimByteFlag(false, 0, 0x02, false, 0x080148F1, 0x08014903);
}

/// Unhide animator OAM (`byte[+1] &= ~0x02`) (`0x0801490C`).
pub fn animUnhideOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801490C)) return;
    updateAnimByteFlag(false, 0, 0x02, true, 0x08014921, 0x08014935);
}

/// Clear `oamReadHalfwordAbi(r1)` OAM slots starting at index `r0` via `0x08014B14` (`0x080153BC`).
pub fn oamQueueRangeClearAbi() callconv(.c) void {
    if (!abi.enter(0x080153BC)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = rt.r[1];
    if (!abi.call(oamReadHalfwordAbi, 0x080153C7)) return;

    abi.fetches(6);
    rt.r[1] = rt.r[0];
    rt.r[0] = rt.r[4];
    if (!abi.call(oamSlotRangeClearAbi, 0x080153CF)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn spawnAnimOverlayWindow(
    comptime work_ptr_ref: u32,
    comptime flag_ref: u32,
    comptime proc_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) void {
    abi.fetches(34);
    abi.pushLr();
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 0xC;

    const x: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const y: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    const style = rt.r[2];
    const a3 = rt.r[3];
    const s0 = abi.read32(rt.r[13] +% 0x24) & 0xFFFF;
    const s1 = abi.read32(rt.r[13] +% 0x28) & 0xFFFF;
    const work = abi.read32(work_ptr_ref);
    abi.write8(abi.read32(flag_ref), 0);
    abi.write32(rt.r[13], a3);
    abi.write32(rt.r[13] +% 4, s0);
    abi.write32(rt.r[13] +% 8, s1);

    rt.r[8] = work;
    rt.r[9] = style;
    rt.r[0] = work;
    rt.r[1] = x;
    rt.r[2] = y;
    rt.r[3] = style;
    if (!abi.call(winSpriteDescInitAbi, ret1)) return;

    abi.fetches(5);
    rt.r[0] = work;
    if (!abi.call(spriteEntryClearFlagsAbi, ret2)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnChildAbi, ret3)) return;

    abi.fetches(9);
    rt.r[13] +%= 0xC;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[9] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    finishPoppedLr(1);
}

fn commitAnimSlotTileWindow(comptime base_ref: u32, stack_mode: u32, comptime ret_addr: u32) void {
    abi.fetches(34);
    abi.pushLr();
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (stack_mode == 0) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], saved_r9);
    }
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 4;

    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    const base = abi.read32(base_ref);
    abi.write16(base +% (a3 << 1), 0);
    abi.write32(base +% 0x400 +% (a3 << 2), rt.r[0]);
    abi.write16(base +% 0x408 +% (a3 << 1), @truncate(a1));
    abi.write32(rt.r[13], stack_mode);
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    if (!abi.call(proc.winTextSlotQueryZeroAbi, ret_addr)) return;

    abi.fetches(if (stack_mode == 0) 11 else 10);
    rt.r[0] &= 0xFFFF;
    rt.updateNz(rt.r[0]);
    rt.r[13] +%= 4;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    if (stack_mode == 0) {
        rt.r[9] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    finishPoppedLr(1);
}

/// Spawn overlay window `0x0801241C` / `0x08011CF0` at `[0x08012334]` and activate proc `[0x0801233C]` (`0x080122D8`).
pub fn winOverlayPrimarySpawnAbi() callconv(.c) void {
    if (!abi.enter(0x080122D8)) return;
    spawnAnimOverlayWindow(0x08012334, 0x08012338, 0x0801233C, 0x08012319, 0x0801231F, 0x08012327);
}

/// Spawn overlay window `0x0801241C` / `0x08011CF0` at `[0x0801239C]` and activate proc `[0x080123A4]` (`0x08012340`).
pub fn winOverlaySecondarySpawnAbi() callconv(.c) void {
    if (!abi.enter(0x08012340)) return;
    spawnAnimOverlayWindow(0x0801239C, 0x080123A0, 0x080123A4, 0x08012381, 0x08012387, 0x0801238F);
}

/// Allocate overlay proc `[0x08012418]`, clear `[0x08012414]`, setup `0x0801241C`, and return proc pointer (`0x080123A8`).
pub fn winOverlayProcAllocAbi() callconv(.c) void {
    if (!abi.enter(0x080123A8)) return;
    abi.fetches(30);
    abi.pushLr();
    const saved_r10 = rt.r[10];
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r10);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 0x10;

    const ax = rt.r[0] & 0xFFFF;
    const ay = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2];
    const a3 = rt.r[3];
    const s0 = abi.read32(rt.r[13] +% 0x2C) & 0xFFFF;
    const s1 = abi.read32(rt.r[13] +% 0x30) & 0xFFFF;
    abi.write8(abi.read32(0x08012414), 0);
    abi.write32(rt.r[13] +% 0xC, s1);
    rt.r[0] = abi.read32(0x08012418);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x080123E1)) return;

    abi.fetches(18);
    const proc_ptr = rt.r[0];
    rt.r[8] = proc_ptr;
    abi.write32(rt.r[13], a3);
    abi.write32(rt.r[13] +% 4, s0);
    abi.write32(rt.r[13] +% 8, s1);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(ax)));
    rt.r[2] = @bitCast(abi.signExtend16(@truncate(ay)));
    rt.r[3] = a2;
    if (!abi.call(winSpriteDescInitAbi, 0x08012401)) return;

    abi.fetches(11);
    rt.r[0] = proc_ptr;
    rt.r[13] +%= 0x10;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[8] = rt.r[3];
    rt.r[13] +%= 4;
    rt.r[9] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[10] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    finishPoppedLr(1);
}

/// Register primary window slot `u16(r3)` in `[0x080125C4]` via `0x080124F8(..., 0)` (`0x0801256C`).
pub fn winPrimarySlotRegisterAbi() callconv(.c) void {
    if (!abi.enter(0x0801256C)) return;
    commitAnimSlotTileWindow(0x080125C4, 0, 0x080125B3);
}

/// Register secondary window slot `u16(r3)` in `[0x08012618]` via `0x080124F8(..., 1)` (`0x080125C8`).
pub fn winSecondarySlotRegisterAbi() callconv(.c) void {
    if (!abi.enter(0x080125C8)) return;
    commitAnimSlotTileWindow(0x08012618, 1, 0x08012609);
}


test "animator and OAM queue strides match GBA pool layout" {
    _ = finishPoppedLr;
    try std.testing.expectEqual(@as(usize, 0x4C), types.anim_slot_stride);
    try std.testing.expectEqual(@as(usize, 0x10), types.oam_queue_stride);
    try std.testing.expectEqual(@as(u32, 0x0300_2320), types.addr.anim_pool);
    try std.testing.expectEqual(@as(u32, 0x0201_1D24), types.addr.oam_queue);
    try std.testing.expectEqual(@as(u32, 0x0300_2320), mem.animSlotAddr(0));
    try std.testing.expectEqual(@as(u32, 0x0300_236C), mem.animSlotAddr(1));
    try std.testing.expectEqual(@as(u32, 0x0201_1924), mem.oamAttrAddr(0));
    try std.testing.expectEqual(@as(u32, 0x0201_192C), mem.oamAttrAddr(1));
    try std.testing.expectEqual(@as(u32, 0x0201_1D24), mem.oamQueueAddr(0));
    try std.testing.expectEqual(@as(u32, 0x0201_1D34), mem.oamQueueAddr(1));
}

test "sprite_anim typed call bridges have expected inline signatures" {
    inline for (.{ spawnSpriteAnimCall, updateSpriteAnimCall, spawnSpriteAnimExCall, stepSpriteAnimCall }) |bridge| {
        const info = @typeInfo(@TypeOf(bridge)).@"fn";
        try std.testing.expectEqual(@as(usize, 1), info.param_types.len);
        try std.testing.expect(info.param_types[0].? == u32);
        try std.testing.expect(info.return_type.? == bool);
    }
}

pub fn oamBufferFastZeroAbi() callconv(.c) void {
    if (!abi.enter(0x08014AF0)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08014B04);
    abi.setRegNz(&rt.r[1], 0xE0);
    abi.setRegNz(&rt.r[1], rt.r[1] << 19);
    abi.setRegNz(&rt.r[2], 0x80);
    abi.setRegNz(&rt.r[2], rt.r[2] << 3);
    if (!abi.call(dma.fastCopy32Abi, 0x08014B01)) return;
    abi.fetches(4);
    legacy_clusters.popReturnTo(0);
}

pub fn oamSlotRangeClearAbi() callconv(.c) void {
    if (!abi.enter(0x08014B14)) return;
    abi.fetches(7);
    rt.r[2] = abi.read32(0x08014B38);
    abi.setRegNz(&rt.r[0], rt.r[0] << 3);
    rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
    rt.cpuSub(null, rt.r[1], 0x0, true);
    if (!(rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
        abi.fetches(4);
        abi.setRegNz(&rt.r[3], 0xA0);
        abi.setRegNz(&rt.r[0], 0x0);
        while (true) {
            abi.fetches(11);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) break;
        }
    }
    abi.fetches(3);
    abi.retLr();
}

pub fn oamAffineEntryRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08014BF8)) return;
    abi.fetches(16);
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    legacy_clusters.pushRegs(&.{ 5, 6 });
    rt.r[13] -%= 0x4;
    rt.r[9] = rt.r[0];
    rt.r[0] = abi.read32(0x08014C94);
    rt.r[1] = rt.r[9];
    abi.setRegNz(&rt.r[4], rt.r[1] << 4);
    rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
    abi.setRegNz(&rt.r[2], 0x4);
    rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
    if (!math.cosDegCall(0x08014C15)) return;
    abi.fetches(8);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
    abi.setRegNz(&rt.r[2], 0x0);
    rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
    if (!math.divSigned32Call(0x08014C21)) return;
    abi.fetches(10);
    rt.r[8] = rt.r[0];
    legacy_clusters.signExt16(0);
    rt.r[8] = rt.r[0];
    abi.setRegNz(&rt.r[1], 0x4);
    rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
    if (!math.sinDegCall(0x08014C31)) return;
    abi.fetches(9);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
    legacy_clusters.negNzcv(0, rt.r[0]);
    abi.setRegNz(&rt.r[2], 0x2);
    rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
    if (!math.divSigned32Call(0x08014C3F)) return;
    abi.fetches(9);
    abi.copyRegFlags(&rt.r[6], rt.r[0]);
    legacy_clusters.signExt16(6);
    abi.setRegNz(&rt.r[1], 0x4);
    rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
    if (!math.sinDegCall(0x08014C4D)) return;
    abi.fetches(8);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
    abi.setRegNz(&rt.r[2], 0x0);
    rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
    if (!math.divSigned32Call(0x08014C59)) return;
    abi.fetches(9);
    abi.copyRegFlags(&rt.r[5], rt.r[0]);
    legacy_clusters.signExt16(5);
    abi.setRegNz(&rt.r[1], 0x4);
    rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
    if (!math.cosDegCall(0x08014C67)) return;
    abi.fetches(8);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
    abi.setRegNz(&rt.r[2], 0x2);
    rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
    if (!math.divSigned32Call(0x08014C73)) return;
    abi.fetches(11);
    legacy_clusters.signExt16(0);
    abi.write32(rt.r[13] +% 0x0, rt.r[0]);
    rt.r[0] = rt.r[9];
    rt.r[1] = rt.r[8];
    abi.copyRegFlags(&rt.r[2], rt.r[6]);
    abi.copyRegFlags(&rt.r[3], rt.r[5]);
    if (!sprite_anim.stepSpriteAnimCall(0x08014C85)) return;
    abi.fetches(9);
    rt.r[13] +%= 0x4;
    legacy_clusters.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
    legacy_clusters.popReturnTo(0);
}

pub fn oamPoolInitAbi() callconv(.c) void {
    if (!abi.enter(0x080149E0)) return;
    oamPoolInitBody(0);
}

pub fn oamQueuePushWrapperAbi() callconv(.c) void {
    if (!abi.enter(0x080157E4)) return;
    abi.fetches(3);
    rt.r[13] -%= 0x4;
    oamQueuePushEntryAbi(); return;
}

pub fn spritePoolResetCursorAbi() callconv(.c) void {
    if (!abi.enter(0x08015A6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08015A80);
            rt.r[2] = abi.read32(0x08015A84);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn spritePoolCountActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08015FD4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08015FE4);
            rt.r[1] = abi.read32(0x08015FE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn spritePoolGetBasePtrAbi() callconv(.c) void {
    if (!abi.enter(0x08015FF0)) return;
    abi.fetches(9);
    rt.r[2] = abi.read32(0x08016000);
    rt.r[1] = abi.read32(0x08016004);
    rt.r[0] = abi.read32(rt.r[1] +% 0x10);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.r[0] = abi.read32(rt.r[1] +% 0x14);
    abi.write32(rt.r[2] +% 0x4, rt.r[0]);
    rt.recompReturn(rt.r[14]); return;
}

pub fn animFloatEaseStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08014158)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[10] = rt.r[1];
            rt.r[0] = abi.read32(0x080141E0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[2] +%= rt.r[8];
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(18);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[6] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(animStepProcSlotAbi, 0x08014191)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            if (!abi.call(math.fixunssfsiAbi, 0x080141F3)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(10);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x080141A1)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x080141FB)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(math.fixunssfsiAbi, 0x080141B1)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(math.floatsisfAbi, 0x080141FF)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 1;
        },
        11 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            if (!abi.call(math.fixunssfsiAbi, 0x08014213)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x0801421B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(math.floatsisfAbi, 0x0801421F)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0801422D)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x38, @truncate(rt.r[0]));
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn animFloatScaleAddAbi() callconv(.c) void {
    if (!abi.enter(0x08014248)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            rt.r[0] = abi.read32(0x08014310);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[7], rt.r[0] << 5);
            abi.setRegNz(&rt.r[1], 0x3C);
            rt.r[1] +%= rt.r[10];
            rt.r[9] = rt.r[1];
            rt.r[9] +%= rt.r[7];
            rt.r[5] = rt.r[10];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4C, true);
            rt.cpuAdd(&rt.r[5], rt.r[7], rt.r[5], true);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x0801427B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[0] +%= rt.r[10];
            rt.r[8] = rt.r[0];
            rt.r[8] +%= rt.r[7];
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x08014297)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x080142A9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x080142B9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.floatsisfAbi, 0x080142C3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.floatsisfAbi, 0x080142D1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x080142DF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(10);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn animFloatEaseStepBAbi() callconv(.c) void {
    if (!abi.enter(0x08014314)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[10] = rt.r[1];
            rt.r[7] = abi.read32(0x080143CC);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[7], true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[2], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            if (!abi.call(animFloatScaleAddAbi, 0x080143BB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(animStepProcSlotAbi, 0x08014353)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[4], true);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            if (!abi.call(math.fixunssfsiAbi, 0x08014363)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x08014373)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(30);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0xC);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x5C, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x10);
            if (!abi.call(math.floatsisfAbi, 0x080143AB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[3] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x38, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn animFloatEaseStepCAbi() callconv(.c) void {
    if (!abi.enter(0x080143D0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[9] = rt.r[1];
            rt.r[7] = abi.read32(0x0801447C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[7], true);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[2], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            if (!abi.call(animFloatScaleAddAbi, 0x0801446B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(animStepProcSlotAbi, 0x08014403)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[4], true);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            if (!abi.call(math.fixunssfsiAbi, 0x08014413)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x08014423)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4C, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(math.fixunssfsiAbi, 0x08014437)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(25);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read32(0x08014480);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x4);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[2] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x38, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn animFloatEaseStepDAbi() callconv(.c) void {
    if (!abi.enter(0x08014484)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[10] = rt.r[1];
            rt.r[0] = abi.read32(0x08014538);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[2] +%= rt.r[8];
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            if (!abi.call(animFloatScaleAddAbi, 0x08014527)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(animStepProcSlotAbi, 0x080144BD)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(10);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x080144CD)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(math.fixunssfsiAbi, 0x080144DD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(18);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[5] = abi.read32(0x0801453C);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(math.fixunssfsiAbi, 0x080144FD)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(20);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[6] +% 0x4);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[3] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x38, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn oamRenderQueueFlushAbi() callconv(.c) void {
    if (!abi.enter(0x08014A34)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            if (!abi.call(proc.procTaskQueuePopHeadAbi, 0x08014A3D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08014AEC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            if (!abi.call(state.init.stateProcFadeStepClusterAbi, 0x08014AE5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.r[7] = abi.read32(0x08014A64);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(10);
            rt.r[6] = abi.read32(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[6]);
            rt.r[0] = abi.read32(0x08014A68);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(19);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            rt.r[3] = abi.read32(rt.r[5] +% 0xC);
            rt.r[4] = abi.read32(rt.r[5] +% 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(oamSpriteListBuildAbi, 0x08014A99)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 23);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            continue :blk 15;
        },
        12 => {
            abi.fetches(13);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(oamCompositeSpriteEmitAbi, 0x08014AC9)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            continue :blk 15;
        },
        14 => {
            abi.fetches(13);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(oamQueueSortAndEmitAbi, 0x08014AB1)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.procTaskQueuePopHeadAbi, 0x08014AD5)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            continue :blk 15;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn oamAffineTransformCalcAbi() callconv(.c) void {
    if (!abi.enter(0x08014D10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(0x08014D9C);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read16(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.divSigned32Call(0x08014D39)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[5] = abi.read16(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[1], 0xC);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(14);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.divSigned32Call(0x08014D51)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], 0xE);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xC);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.divSigned32Call(0x08014D79)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.write16(rt.r[4] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 3;
        },
        8 => {
            abi.fetches(8);
            rt.r[1] = abi.read16(rt.r[4] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 6;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(oamAffineEntryRefreshAbi, 0x08014D8F)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn oamQueueSortAndEmitAbi() callconv(.c) void {
    if (!abi.enter(0x08014E54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[10] = rt.r[1];
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x08014ECC);
            abi.setRegNz(&rt.r[0], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[5], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x08014ED0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x08014ED4);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(23);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[0] = abi.read32(0x08014ED8);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[0] = abi.read32(0x08014EDC);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08014F18);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[7]);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn oamWindowMaskBuildAbi() callconv(.c) void {
    if (!abi.enter(0x080158E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            rt.r[1] = abi.read32(0x080159B4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(0x080159B8);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[7], 0xFF);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[7] = abi.read32(0x080159BC);
            rt.r[12] = rt.r[7];
            rt.r[1] = abi.read32(0x080159C0);
            rt.r[8] = rt.r[1];
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[8] = rt.r[2];
            rt.r[7] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            continue :blk 4;
        },
        4 => {
            abi.fetches(49);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[7], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], 0xFE);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
            rt.r[0] = abi.read32(0x080159C4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x6, true);
            rt.r[0] = abi.read32(0x080159C8);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn spritePoolSpawnPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x08015B78)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(53);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[3] = abi.read32(0x08015C8C);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = abi.read32(0x08015C90);
            legacy_clusters.ldmRegs(0, &.{ 2, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 4 });
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.write8(rt.r[3] +% 0x1E, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1F, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.write32(rt.r[3] +% 0x10, rt.r[2]);
            abi.write32(rt.r[3] +% 0x14, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.write8(rt.r[3] +% 0x1D, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(0x08015C94);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write8(rt.r[3] +% 0x1C, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x9);
            abi.write16(rt.r[3] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[3] +% 0x1A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x24);
            rt.r[1] = abi.read32(0x08015C98);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015BEB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015BF7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C03)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C0F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C1B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C27)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x21, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = abi.read32(0x08015C9C);
            abi.setRegNz(&rt.r[2], 0xFF);
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x08015CA0);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            continue :blk 12;
        },
        12 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[5]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[5]));
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x13, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(campaign.scoring.campaignUnlockBitUpdateAllAAbi, 0x08015C7D)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08015C8C);
            rt.r[2] = abi.read32(0x08015CA4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn spritePoolSpawnVariantAAbi() callconv(.c) void {
    if (!abi.enter(0x08015C0E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C1B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C27)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x21, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015BEB)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = abi.read32(0x08015C9C);
            abi.setRegNz(&rt.r[2], 0xFF);
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015BF7)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C03)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x08015CA0);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C0F)) return;
            continue :blk 0;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[5]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[5]));
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x13, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(campaign.scoring.campaignUnlockBitUpdateAllAAbi, 0x08015C7D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08015C8C);
            rt.r[2] = abi.read32(0x08015CA4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn spritePoolSpawnVariantBAbi() callconv(.c) void {
    if (!abi.enter(0x08015C1A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C27)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x21, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015BEB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = abi.read32(0x08015C9C);
            abi.setRegNz(&rt.r[2], 0xFF);
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015BF7)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C03)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x08015CA0);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C0F)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C1B)) return;
            continue :blk 0;
        },
        11 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[5]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[5]));
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x13, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(campaign.scoring.campaignUnlockBitUpdateAllAAbi, 0x08015C7D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08015C8C);
            rt.r[2] = abi.read32(0x08015CA4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn spritePoolSpawnVariantCAbi() callconv(.c) void {
    if (!abi.enter(0x08015C26)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x21, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015BEB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = abi.read32(0x08015C9C);
            abi.setRegNz(&rt.r[2], 0xFF);
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015BF7)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C03)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x08015CA0);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C0F)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C1B)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[5]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[5]));
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(spritePoolAllocWithCallbackAbi, 0x08015C27)) return;
            continue :blk 0;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x13, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(campaign.scoring.campaignUnlockBitUpdateAllAAbi, 0x08015C7D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08015C8C);
            rt.r[2] = abi.read32(0x08015CA4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn spritePoolCopyEntryAAbi() callconv(.c) void {
    if (!abi.enter(0x08015CA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x08015D0C);
            rt.r[12] = rt.r[0];
            rt.r[7] = abi.read32(0x08015D10);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x13, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xEA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[1] = rt.r[12];
            if (!abi.call(crt.cMemcpy, 0x08015CF1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08015D14);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            rt.r[0] = abi.read32(0x08015D18);
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            abi.setRegNz(&rt.r[0], 0xA3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn spritePoolCopyEntryBAbi() callconv(.c) void {
    if (!abi.enter(0x08015D1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x08015D98);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x08015D9C);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x13, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0xC8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xEA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[0] = rt.r[8];
            if (!abi.call(crt.cMemcpy, 0x08015D69)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[3] +% 0x1A);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(0x08015DA0);
            rt.r[2] = abi.read32(0x08015DA4);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            abi.setRegNz(&rt.r[0], 0xA3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn spritePoolFrameUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08015E70)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 24);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(0x08015EE4);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(spritePoolResetCursorAbi, 0x08015E8F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[5], 24));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateReadPoolSlotByteAbi, 0x08015E99)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(state.init.stateWritePoolSlotByteAbi, 0x08015EA7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[6] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08015EE8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08015EEC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(campaign.scoring.campaignWarRoomSetupAndDispatchAbi, 0x08015EC3)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(cutscene.cutsceneActorsTickAbi, 0x08015EC9)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 24);
            rt.r[1] = abi.read32(0x08015EF0);
            rt.r[2] = abi.read32(0x08015EF4);
            if (!abi.call(state.init.stateSaveFlashEraseAndSyncAbi, 0x08015ED3)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[6] = abi.read8(rt.r[6] +% 0x1);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(spritePoolGetBasePtrAbi, 0x08015EDD)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn animFloatBezierStepAbi() callconv(.c) void {
    if (!abi.enter(0x08014540)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x08014754);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[7], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[0] = rt.r[10];
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(animStepProcSlotAbi, 0x08014583)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[6] = rt.r[9];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x3C, true);
            rt.cpuAdd(&rt.r[6], rt.r[7], rt.r[6], true);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            if (!abi.call(math.fixunssfsiAbi, 0x08014593)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(18);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[7], rt.r[0] << 5);
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.r[2] +%= rt.r[9];
            rt.r[8] = rt.r[2];
            rt.r[8] +%= rt.r[7];
            rt.r[5] = rt.r[9];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4C, true);
            rt.cpuAdd(&rt.r[5], rt.r[7], rt.r[5], true);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x08014697)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(11);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x080145A5)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[6] = rt.r[9];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x40, true);
            rt.cpuAdd(&rt.r[6], rt.r[7], rt.r[6], true);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x080146AF)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[5] = rt.r[9];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x44, true);
            rt.cpuAdd(&rt.r[5], rt.r[7], rt.r[5], true);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x080145B9)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x080146BF)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(13);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x080145CF)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.addsf3Abi, 0x080146CF)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(26);
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4C, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = abi.read32(0x08014758);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[2] +% 0xC);
            rt.r[8] = rt.r[2];
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(math.subsf3Abi, 0x080145FF)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(math.floatsisfAbi, 0x080146D9)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(math.divsf3Abi, 0x08014605)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(math.floatsisfAbi, 0x080146E5)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(math.floatsisfAbi, 0x08014609)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x080146F3)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(11);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[6] = rt.r[9];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x50, true);
            rt.cpuAdd(&rt.r[6], rt.r[7], rt.r[6], true);
            rt.r[0] = rt.r[8];
            if (!abi.call(math.truncdfsf2Abi, 0x08014625)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(17);
            rt.r[3] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[2]));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(math.floatsisfAbi, 0x08014723)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        23 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            if (!abi.call(math.fixunssfsiAbi, 0x08014631)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(math.floatsisfAbi, 0x08014735)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addFloatPartsAbi, 0x08014639)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x08014743)) return;
            continue :blk 22;
        },
        27 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0801475C);
            if (!abi.call(math.addFloatPartsAbi, 0x0801463F)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(9);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(math.subsf3Abi, 0x0801464D)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.fixunssfsiAbi, 0x08014655)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x0801465D)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = rt.r[8];
            if (!abi.call(math.addsf3Abi, 0x08014665)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(11);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.r[0] = abi.read16(rt.r[3] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x38, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn oamCompositeSpriteEmitAbi() callconv(.c) void {
    if (!abi.enter(0x08014F74)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x24;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08014FFC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08015000);
            rt.r[3] = abi.read32(rt.r[13] +% 0x44);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            continue :blk 7;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x24;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        7 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08015004);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            rt.r[10] = rt.r[3];
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            rt.r[0] = abi.read32(0x08015008);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.r[1] = abi.read32(0x0801500C);
            rt.r[3] = abi.read32(rt.r[13] +% 0x44);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[0]);
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 12;
        },
        12 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08015174);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08015178);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(oamAffineSlotAllocAbi, 0x08015043)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(oamAffineSlotAllocAbi, 0x08015183)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x10, rt.r[2]);
            rt.r[0] = rt.r[8];
            if (!abi.call(oamAffineSlotAllocAbi, 0x0801504F)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x10, rt.r[2]);
            rt.r[0] = rt.r[8];
            if (!abi.call(oamAffineSlotAllocAbi, 0x08015195)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.r[10] +%= rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(oamAffineSlotAllocAbi, 0x08015057)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[10] +%= rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(oamAffineSlotAllocAbi, 0x080151A3)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            if (!abi.call(math.fixunssfsiAbi, 0x0801505F)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            if (!abi.call(math.fixunssfsiAbi, 0x080151AB)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x0801506B)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x080151B7)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(math.formatFloatSciAbi, 0x0801506F)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(math.formatFloatSciAbi, 0x080151BB)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addFloatPartsAbi, 0x08015077)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addFloatPartsAbi, 0x080151C3)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!abi.call(math.fixunssfsiAbi, 0x08015083)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!abi.call(math.fixunssfsiAbi, 0x080151CF)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x0801508B)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x080151D7)) return;
            continue :blk 35;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = rt.r[10];
            if (!abi.call(math.fixunssfsiAbi, 0x08015093)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = rt.r[10];
            if (!abi.call(math.fixunssfsiAbi, 0x080151DF)) return;
            continue :blk 37;
        },
        36 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(math.fixunssfsiAbi, 0x0801509F)) return;
            continue :blk 38;
        },
        37 => {
            abi.fetches(8);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(math.fixunssfsiAbi, 0x080151EB)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(math.formatFloatToBufAbi, 0x080150A3)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(4);
            if (!abi.call(math.formatFloatToBufAbi, 0x080151EF)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(math.addFloatPartsAbi, 0x080150AB)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            if (!abi.call(math.addFloatPartsAbi, 0x080151F7)) return;
            continue :blk 43;
        },
        42 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x080150B7)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x08015203)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x080150BF)) return;
            continue :blk 46;
        },
        45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x0801520B)) return;
            continue :blk 47;
        },
        46 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.addsf3Abi, 0x080150C7)) return;
            continue :blk 48;
        },
        47 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(math.addsf3Abi, 0x08015213)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(math.fixunssfsiAbi, 0x080150CF)) return;
            continue :blk 50;
        },
        49 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(math.fixunssfsiAbi, 0x0801521B)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addsf3Abi, 0x080150D7)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addsf3Abi, 0x08015223)) return;
            continue :blk 53;
        },
        52 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            if (!abi.call(math.fixunssfsiAbi, 0x080150DF)) return;
            continue :blk 54;
        },
        53 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 31);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 1));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.fixunssfsiAbi, 0x08015231)) return;
            continue :blk 55;
        },
        54 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.subsf3Abi, 0x080150E7)) return;
            continue :blk 56;
        },
        55 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.subsf3Abi, 0x08015239)) return;
            continue :blk 57;
        },
        56 => {
            abi.fetches(4);
            if (!abi.call(math.floatsisfAbi, 0x080150EB)) return;
            continue :blk 58;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(math.floatsisfAbi, 0x0801523D)) return;
            continue :blk 59;
        },
        58 => {
            abi.fetches(6);
            rt.r[10] = rt.r[0];
            rt.r[0] = rt.r[8];
            if (!abi.call(oamAffineSlotAllocAbi, 0x080150F3)) return;
            continue :blk 60;
        },
        59 => {
            abi.fetches(6);
            rt.r[10] = rt.r[0];
            rt.r[0] = rt.r[8];
            if (!abi.call(oamAffineSlotAllocAbi, 0x08015245)) return;
            continue :blk 61;
        },
        60 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[2], true);
            if (!abi.call(math.fixunssfsiAbi, 0x080150FD)) return;
            continue :blk 62;
        },
        61 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[2], true);
            if (!abi.call(math.fixunssfsiAbi, 0x0801524F)) return;
            continue :blk 63;
        },
        62 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x08015109)) return;
            continue :blk 64;
        },
        63 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x0801525B)) return;
            continue :blk 65;
        },
        64 => {
            abi.fetches(4);
            if (!abi.call(math.formatFloatToBufAbi, 0x0801510D)) return;
            continue :blk 66;
        },
        65 => {
            abi.fetches(4);
            if (!abi.call(math.formatFloatToBufAbi, 0x0801525F)) return;
            continue :blk 67;
        },
        66 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addFloatPartsAbi, 0x08015115)) return;
            continue :blk 68;
        },
        67 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addFloatPartsAbi, 0x08015267)) return;
            continue :blk 69;
        },
        68 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!abi.call(math.fixunssfsiAbi, 0x08015121)) return;
            continue :blk 70;
        },
        69 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!abi.call(math.fixunssfsiAbi, 0x08015273)) return;
            continue :blk 71;
        },
        70 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x08015129)) return;
            continue :blk 72;
        },
        71 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x0801527B)) return;
            continue :blk 73;
        },
        72 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(math.fixunssfsiAbi, 0x08015135)) return;
            continue :blk 74;
        },
        73 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(math.fixunssfsiAbi, 0x08015287)) return;
            continue :blk 75;
        },
        74 => {
            abi.fetches(4);
            if (!abi.call(math.formatFloatSciAbi, 0x08015139)) return;
            continue :blk 76;
        },
        75 => {
            abi.fetches(4);
            if (!abi.call(math.formatFloatSciAbi, 0x0801528B)) return;
            continue :blk 77;
        },
        76 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(math.addFloatPartsAbi, 0x08015141)) return;
            continue :blk 78;
        },
        77 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            if (!abi.call(math.addFloatPartsAbi, 0x08015293)) return;
            continue :blk 79;
        },
        78 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x0801514D)) return;
            continue :blk 80;
        },
        79 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            if (!abi.call(math.fixunssfsiAbi, 0x0801529F)) return;
            continue :blk 81;
        },
        80 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x08015155)) return;
            continue :blk 82;
        },
        81 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.divsf3Abi, 0x080152A7)) return;
            continue :blk 83;
        },
        82 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.addsf3Abi, 0x0801515D)) return;
            continue :blk 84;
        },
        83 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(math.addsf3Abi, 0x080152AF)) return;
            continue :blk 85;
        },
        84 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(math.fixunssfsiAbi, 0x08015165)) return;
            continue :blk 86;
        },
        85 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(math.fixunssfsiAbi, 0x080152B7)) return;
            continue :blk 87;
        },
        86 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addsf3Abi, 0x0801516D)) return;
            continue :blk 88;
        },
        87 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.addsf3Abi, 0x080152BF)) return;
            continue :blk 89;
        },
        88 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            continue :blk 90;
        },
        89 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 31);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 1));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 90;
        },
        90 => {
            abi.fetches(4);
            if (!abi.call(math.fixunssfsiAbi, 0x080152CD)) return;
            continue :blk 91;
        },
        91 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.subsf3Abi, 0x080152D5)) return;
            continue :blk 92;
        },
        92 => {
            abi.fetches(4);
            if (!abi.call(math.floatsisfAbi, 0x080152D9)) return;
            continue :blk 93;
        },
        93 => {
            abi.fetches(39);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x08015338);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.r[1] = abi.read32(0x0801533C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.r[2] = abi.read32(0x08015340);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[3]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[2]);
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 94;
        },
        94 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn oamSpriteListBuildAbi() callconv(.c) void {
    if (!abi.enter(0x0801541C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(32);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x2C;
            rt.r[9] = rt.r[3];
            rt.r[3] = abi.read32(rt.r[13] +% 0x54);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x20, rt.r[1]);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x2);
            rt.r[9] +%= rt.r[4];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x080155C4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            rt.cpuSub(null, rt.r[4], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        3 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x080155C8);
            rt.r[1] = abi.read32(0x080155CC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x4C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x26);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x3C);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3E);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.r[1] = rt.r[13] +% 0x4C;
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            abi.write32(rt.r[13] +% 0x10, rt.r[2]);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.r[0] = abi.read32(0x080155D0);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x080155D4);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[10] = rt.r[1];
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x24, rt.r[0]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        9 => {
            abi.fetches(61);
            rt.r[4] = rt.r[9];
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x2);
            rt.r[0] = rt.r[9];
            rt.r[5] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[2]);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[2], 0xCE);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x080155D8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[4], rt.r[4] ^ rt.r[2]);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[5]));
            rt.r[12] = rt.r[3];
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write32(rt.r[13] +% 0x20, rt.r[1]);
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x7F);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x080155D4);
            rt.r[4] = abi.read16(rt.r[2] +% 0x2);
            rt.r[3] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(14);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 12);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x080155DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(&rt.r[5], 0, rt.r[0], true);
            continue :blk 15;
        },
        17 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080155E0);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(3);
            continue :blk 25;
        },
        22 => {
            abi.fetches(17);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 12);
            rt.r[1] = rt.r[10];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080155E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(&rt.r[3], 0, rt.r[0], true);
            continue :blk 25;
        },
        23 => {
            abi.fetches(26);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 12);
            rt.r[0] = rt.r[10];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x08015648);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read32(0x0801564C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(33);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[4]);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 12);
            rt.r[0] = rt.r[10];
            rt.r[4] = abi.read32(0x080156B4);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 10);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x080156B8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 1));
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read32(0x080156BC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 1));
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            continue :blk 30;
        },
        26 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 8));
            rt.r[4] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        28 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 29;
        },
        29 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 8));
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        30 => {
            abi.fetches(31);
            abi.setRegNz(&rt.r[4], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0xFE);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[2] = abi.read32(0x08015748);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[4] = rt.r[12];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            rt.r[0] = rt.r[8];
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            rt.r[1] = rt.r[8];
            if (!abi.call(oamCallbackInvokeAbi, 0x08015707)) return;
            continue :blk 35;
        },
        31 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 32;
        },
        32 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            rt.r[4] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            continue :blk 36;
        },
        33 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            rt.r[2] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            continue :blk 36;
        },
        35 => {
            abi.fetches(25);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x4);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x6);
            rt.r[9] +%= rt.r[4];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 37;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(&rt.r[5], rt.r[0], rt.r[1], true);
            continue :blk 30;
        },
        37 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn animProcCallbackBindAbi() callconv(.c) void {
    if (!abi.enter(0x08014030)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08014050);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08014074);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08014054);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn oamCallbackInvokeAbi() callconv(.c) void {
    if (!abi.enter(0x0801493C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08014978);
            rt.r[1] = abi.read32(0x0801497C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x4C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x26);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR2, 0x08014971)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn oamQueueBindSubAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08014980)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x080149A8);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateReleaseAnimatorSlotWrapAbi, 0x08014999)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn oamAffineSlotAllocAbi() callconv(.c) void {
    if (!abi.enter(0x08014E20)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x20);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x10);
            continue :blk 5;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x40);
            continue :blk 5;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn spritePoolFindFreeSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08015A88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 5;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn spritePoolSpawnFromDescAbi() callconv(.c) void {
    if (!abi.enter(0x08015DA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(spritePoolResetCursorAbi, 0x08015DB7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateSaveFlashInvokeR1Abi, 0x08015DBD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08015DD0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(spritePoolGetBasePtrAbi, 0x08015DC9)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn spritePoolClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08015DD4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08015DFC);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08015DF4);
            continue :blk 5;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08015E04);
            continue :blk 5;
        },
        10 => {
            abi.fetches(3);
            continue :blk 5;
        },
        11 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08015E0C);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn spritePoolCloneToSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08015FB4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08015FD0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08015FC1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(spritePoolCopyEntryBAbi, 0x08015FCB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn oamEnqueueEntryBlendDepthAbi() callconv(.c) void {
    if (!abi.enter(0x08014DA4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(40);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[12] = rt.r[0];
            rt.r[10] = rt.r[1];
            rt.r[0] = abi.read32(rt.r[13] +% 0x28);
            rt.r[9] = rt.r[0];
            rt.r[5] = abi.read32(0x08014E08);
            rt.r[7] = abi.read32(0x08014E0C);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            rt.r[1] = rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[3]);
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x20);
            rt.r[2] = abi.read32(rt.r[13] +% 0x24);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            abi.write32(rt.r[0] +% 0x10, rt.r[2]);
            rt.r[2] = rt.r[9];
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[2]));
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[6], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(state.init.stateOamQueueAnchorPushAbi, 0x08014DF1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn oamEnqueueEntrySimpleAbi() callconv(.c) void {
    if (!abi.enter(0x08014F1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08014F64);
            rt.r[7] = abi.read32(0x08014F68);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 23);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[1] +% 0x14);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(state.init.stateOamQueueAnchorPushAbi, 0x08014F4F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn oamEnqueueEntryOffsetAbi() callconv(.c) void {
    if (!abi.enter(0x08015344)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x0801538C);
            rt.r[7] = abi.read32(0x08015390);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[1] +% 0x14);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(state.init.stateOamQueueAnchorPushAbi, 0x08015377)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn oamEnqueueLayeredEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0801574C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(48);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[9] = rt.r[0];
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[5] = abi.read32(rt.r[13] +% 0x24);
            rt.r[6] = abi.read32(rt.r[13] +% 0x28);
            rt.r[0] = abi.read32(rt.r[13] +% 0x2C);
            rt.r[12] = rt.r[0];
            rt.r[3] = abi.read32(0x080157C0);
            rt.r[8] = rt.r[3];
            rt.r[7] = abi.read32(0x080157C4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[10] = rt.r[3];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[8] +%= rt.r[1];
            rt.r[4] +%= rt.r[8];
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            abi.write32(rt.r[4] +% 0x0, rt.r[3]);
            rt.r[1] = rt.r[10];
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x080157C8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = abi.read32(0x080157CC);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[2]);
            abi.write32(rt.r[0] +% 0xC, rt.r[5]);
            abi.write32(rt.r[0] +% 0x10, rt.r[6]);
            rt.r[3] = rt.r[12];
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[3]));
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[9] = rt.r[1];
            if (!abi.call(state.init.stateOamQueueAnchorPushAbi, 0x080157A9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn oamQueuePushEntryAbi() callconv(.c) void {
    if (!abi.enter(0x080157E6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.write32(rt.r[13] +% 0x20, rt.r[3]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x20);
            rt.r[2] = abi.read32(rt.r[13] +% 0x24);
            rt.r[0] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(oamEnqueueLayeredEntryAbi, 0x08015811)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[13] +%= 0x4;
            rt.r[15] = rt.r[3]; rt.recompReturn(rt.r[3]); return;
        },
        else => unreachable,
    }
}

pub fn oamQueuePushIndexedAbi() callconv(.c) void {
    if (!abi.enter(0x08015824)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(oamEnqueueLayeredEntryAbi, 0x0801584B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn oamTaskQueueDrainAbi() callconv(.c) void {
    if (!abi.enter(0x08015874)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(proc.procTaskQueuePopHeadAbi, 0x080158C5)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080158E0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            if (!abi.call(state.init.stateProcFadeStepClusterAbi, 0x080158D5)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[5] +% 0x4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0801588C);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            if (!abi.call(math.callViaR6, 0x08015889)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(20);
            rt.r[7] = abi.read32(0x080158DC);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            rt.r[3] = abi.read32(rt.r[5] +% 0xC);
            rt.r[4] = abi.read32(rt.r[5] +% 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(oamSpriteListBuildAbi, 0x080158B5)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 1;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn spritePoolAllocBasicAbi() callconv(.c) void {
    if (!abi.enter(0x08015AB0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            if (!abi.call(spritePoolFindFreeSlotAbi, 0x08015ABD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08015ADC);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB0, true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08015AF8);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x9C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn spritePoolAllocWithCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x08015AFC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            if (!abi.call(spritePoolFindFreeSlotAbi, 0x08015B0B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x08015B40);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x08015B74);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB0, true);
            continue :blk 11;
        },
        9 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[6], 0x9C);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x9C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn spritePoolTickCallbacksAbi() callconv(.c) void {
    if (!abi.enter(0x08015E3C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 5;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        11 => {
            abi.fetches(3);
            continue :blk 10;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn spritePoolTeardownAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x08015EF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08015F34);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08015F0D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneSceneTeardownAbi, 0x08015F11)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08015F38);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08015F3C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08015F40);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(campaign.scoring.campaignWarRoomSlotResetAndBuildAbi, 0x08015F2D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneEntitiesReleaseAbi, 0x08015F31)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn spritePoolFindByNameAbi() callconv(.c) void {
    if (!abi.enter(0x08015F44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[5] = abi.read32(0x08015F78);
            rt.cpuSub(null, rt.r[0], 0x0, true);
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
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotReadPayloadCoreAbi, 0x08015F5B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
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
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08015F67)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08015F7C);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read32(0x08015F80);
            if (!abi.call(crt.cStrcmp, 0x08015F71)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}












fn oamPoolInitBody(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x08014A24);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            if (!abi.call(state.init.stateProcFadeStepClusterAbi, 0x080149ED)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08014A28);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08014A2C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08014A30);
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(sprite_anim.oamEntrySetPosAttrRefreshAbi, 0x08014A11)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            legacy_clusters.clusterHwOamDmaFlush(4); return;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

