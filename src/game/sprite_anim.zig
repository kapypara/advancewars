//! Lifted proc sprite/animator pool (`0x0300_2320`, stride `0x4C`) and OAM queue helpers.

const std = @import("std");
const rt = @import("runtime");
const math = @import("math.zig");
const sprite_anim = @import("sprite_anim.zig");
const state = @import("state.zig");
const campaign = @import("campaign.zig");
const dispatch = @import("dispatch.zig");
const clusters = @import("clusters.zig");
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
    abi.popReturnTo(0);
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
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6 });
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
    abi.signExt16(0);
    rt.r[8] = rt.r[0];
    abi.setRegNz(&rt.r[1], 0x4);
    rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
    if (!math.sinDegCall(0x08014C31)) return;
    abi.fetches(9);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
    abi.negNzcv(0, rt.r[0]);
    abi.setRegNz(&rt.r[2], 0x2);
    rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
    if (!math.divSigned32Call(0x08014C3F)) return;
    abi.fetches(9);
    abi.copyRegFlags(&rt.r[6], rt.r[0]);
    abi.signExt16(6);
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
    abi.signExt16(5);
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
    abi.signExt16(0);
    abi.write32(rt.r[13] +% 0x0, rt.r[0]);
    rt.r[0] = rt.r[9];
    rt.r[1] = rt.r[8];
    abi.copyRegFlags(&rt.r[2], rt.r[6]);
    abi.copyRegFlags(&rt.r[3], rt.r[5]);
    if (!sprite_anim.stepSpriteAnimCall(0x08014C85)) return;
    abi.fetches(9);
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn oamPoolInitAbi() callconv(.c) void {
    if (!abi.enter(0x080149E0)) return;
    oamPoolInitBody(0);
}

pub fn oamQueuePushWrapperAbi() callconv(.c) void {
    if (!abi.enter(0x080157E4)) return;
    abi.fetches(3);
    rt.r[13] -%= 0x4;
    oamQueuePushEntryAbi();
    return;
}

pub fn spritePoolResetCursorAbi() callconv(.c) void {
    if (!abi.enter(0x08015A6C)) return;
    const addr = mem.readU32(0x08015A80) +% mem.readU32(0x08015A84);
    if (mem.readU8(addr) == 0) {
        mem.writeU8(addr, 1);
    }
    abi.retLr();
}

pub fn spritePoolCountActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08015FD4)) return;
    const addr = mem.readU32(0x08015FE4) +% mem.readU32(0x08015FE8);
    rt.r[0] = if (mem.readU8(addr) == 0) 1 else 0;
    abi.retLr();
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
    rt.recompReturn(rt.r[14]);
    return;
}

fn callMathUnary(func: anytype, val: u32, ret_addr: u32) u32 {
    rt.r[0] = val;
    _ = abi.call(func, ret_addr);
    return rt.r[0];
}

fn callMathBinary(func: anytype, a: u32, b: u32, ret_addr: u32) u32 {
    rt.r[0] = a;
    rt.r[1] = b;
    _ = abi.call(func, ret_addr);
    return rt.r[0];
}

fn initEaseStepXY(slot_id: u8, slot_addr: u32) void {
    rt.r[13] -%= 4;
    const sp = rt.r[13];
    rt.r[0] = slot_id;
    rt.r[1] = sp;
    rt.r[2] = sp +% 2;
    _ = abi.call(animStepProcSlotAbi, 0x08014191);
    const x_i: u32 = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(sp)))));
    const y_i: u32 = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(sp +% 2)))));
    rt.r[13] +%= 4;
    mem.writeU32(slot_addr +% 0x3C, callMathUnary(math.fixunssfsiAbi, x_i, 0x080141A1));
    mem.writeU32(slot_addr +% 0x40, callMathUnary(math.fixunssfsiAbi, y_i, 0x080141B1));
}

pub fn animFloatEaseStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08014158)) return;
    const saved_lr = rt.r[14];
    const slot_id: u8 = @truncate(rt.r[0]);
    const pool_base = mem.readU32(0x080141E0);
    const slot_addr = pool_base +% (@as(u32, slot_id) *% 0x60);

    if (@as(i16, @bitCast(mem.readU16(slot_addr +% 0x38))) == 0) {
        initEaseStepXY(slot_id, slot_addr);
    }

    const step_idx: i16 = @bitCast(mem.readU16(slot_addr +% 0x38));
    const cmd_ptr = mem.readU32(slot_addr +% 0x04);
    const key_ptr = mem.readU32(cmd_ptr) +% @as(u32, @bitCast(@as(i32, step_idx) << 2));
    const dx_s16: i16 = @bitCast(mem.readU16(key_ptr));
    if (dx_s16 == -1) {
        mem.writeU32(slot_addr +% 0x04, cmd_ptr +% 8);
        mem.writeU16(slot_addr +% 0x38, 0);
    } else {
        const dx_f = callMathUnary(math.fixunssfsiAbi, @bitCast(@as(i32, dx_s16)), 0x080141F3);
        const cur_xf = mem.readU32(slot_addr +% 0x3C);
        const x_out: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, callMathBinary(math.addsf3Abi, cur_xf, dx_f, 0x080141FB), 0x080141FF)))))));

        const dy_s16: i16 = @bitCast(mem.readU16(key_ptr +% 2));
        const dy_f = callMathUnary(math.fixunssfsiAbi, @bitCast(@as(i32, dy_s16)), 0x08014213);
        const cur_yf = mem.readU32(slot_addr +% 0x40);
        const y_out: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, callMathBinary(math.addsf3Abi, cur_yf, dy_f, 0x0801421B), 0x0801421F)))))));

        rt.r[0] = slot_id;
        rt.r[1] = x_out;
        rt.r[2] = y_out;
        _ = sprite_anim.updateSpriteAnimCall(0x0801422D);
        mem.writeU16(slot_addr +% 0x38, mem.readU16(slot_addr +% 0x38) +% 1);
    }
    rt.r[0] = 0;
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn animFloatScaleAddAbi() callconv(.c) void {
    if (!abi.enter(0x08014248)) return;
    const saved_lr = rt.r[14];
    const slot_id: u8 = @truncate(rt.r[0]);
    const pool_base = mem.readU32(0x08014310);
    const slot_addr = pool_base +% (@as(u32, slot_id) *% 0x60);

    const x_f = callMathBinary(math.addsf3Abi, mem.readU32(slot_addr +% 0x3C), mem.readU32(slot_addr +% 0x4C), 0x0801427B);
    mem.writeU32(slot_addr +% 0x3C, x_f);
    const y_f = callMathBinary(math.addsf3Abi, mem.readU32(slot_addr +% 0x40), mem.readU32(slot_addr +% 0x50), 0x08014297);
    mem.writeU32(slot_addr +% 0x40, y_f);

    const vx_f = callMathBinary(math.addsf3Abi, mem.readU32(slot_addr +% 0x4C), mem.readU32(slot_addr +% 0x54), 0x080142A9);
    mem.writeU32(slot_addr +% 0x4C, vx_f);
    const vy_f = callMathBinary(math.addsf3Abi, mem.readU32(slot_addr +% 0x50), mem.readU32(slot_addr +% 0x58), 0x080142B9);
    mem.writeU32(slot_addr +% 0x50, vy_f);

    const x_i: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, x_f, 0x080142C3)))))));
    const y_i: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, y_f, 0x080142D1)))))));
    rt.r[0] = slot_id;
    rt.r[1] = x_i;
    rt.r[2] = y_i;
    _ = sprite_anim.updateSpriteAnimCall(0x080142DF);

    const rem = mem.readU32(slot_addr +% 0x5C);
    mem.writeU32(slot_addr +% 0x5C, rem -% 1);
    if (rem == 0) {
        mem.writeU16(slot_addr +% 0x38, @truncate(x_i));
        mem.writeU32(slot_addr +% 0x04, mem.readU32(slot_addr +% 0x04) +% 8);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

const EaseStepMode = enum { vec2_vel, x_only, y_only };

fn animFloatEaseStepCommon(pool_ptr_addr: u32, mode: EaseStepMode) void {
    const saved_lr = rt.r[14];
    const slot_id: u8 = @truncate(rt.r[0]);
    const pool_base = mem.readU32(pool_ptr_addr);
    const slot_addr = pool_base +% (@as(u32, slot_id) *% 0x60);

    if (@as(i16, @bitCast(mem.readU16(slot_addr +% 0x38))) == 0) {
        initEaseStepXY(slot_id, slot_addr);
        const cmd = mem.readU32(mem.readU32(slot_addr +% 0x04));
        switch (mode) {
            .vec2_vel => {
                mem.writeU32(slot_addr +% 0x4C, mem.readU32(cmd +% 0x00));
                mem.writeU32(slot_addr +% 0x50, mem.readU32(cmd +% 0x04));
                mem.writeU32(slot_addr +% 0x54, mem.readU32(cmd +% 0x08));
                mem.writeU32(slot_addr +% 0x58, mem.readU32(cmd +% 0x0C));
                mem.writeU32(slot_addr +% 0x5C, callMathUnary(math.floatsisfAbi, mem.readU32(cmd +% 0x10), 0x080143AB));
            },
            .x_only => {
                mem.writeU32(slot_addr +% 0x4C, callMathUnary(math.fixunssfsiAbi, mem.readU32(cmd +% 0x00), 0x08014437));
                const zero_f = mem.readU32(0x08014480);
                mem.writeU32(slot_addr +% 0x50, zero_f);
                mem.writeU32(slot_addr +% 0x54, zero_f);
                mem.writeU32(slot_addr +% 0x58, zero_f);
                mem.writeU32(slot_addr +% 0x5C, mem.readU16(cmd +% 0x04));
            },
            .y_only => {
                const zero_f = mem.readU32(0x0801453C);
                mem.writeU32(slot_addr +% 0x4C, zero_f);
                mem.writeU32(slot_addr +% 0x50, callMathUnary(math.fixunssfsiAbi, mem.readU32(cmd +% 0x00), 0x080144FD));
                mem.writeU32(slot_addr +% 0x54, zero_f);
                mem.writeU32(slot_addr +% 0x58, zero_f);
                mem.writeU32(slot_addr +% 0x5C, mem.readU16(cmd +% 0x04));
            },
        }
        mem.writeU16(slot_addr +% 0x38, mem.readU16(slot_addr +% 0x38) +% 1);
    }

    rt.r[0] = slot_id;
    _ = abi.call(animFloatScaleAddAbi, 0x080143BB);
    rt.r[0] = 0;
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn animFloatEaseStepBAbi() callconv(.c) void {
    if (!abi.enter(0x08014314)) return;
    animFloatEaseStepCommon(0x080143CC, .vec2_vel);
}

pub fn animFloatEaseStepCAbi() callconv(.c) void {
    if (!abi.enter(0x080143D0)) return;
    animFloatEaseStepCommon(0x0801447C, .x_only);
}

pub fn animFloatEaseStepDAbi() callconv(.c) void {
    if (!abi.enter(0x08014484)) return;
    animFloatEaseStepCommon(0x08014538, .y_only);
}

pub fn oamRenderQueueFlushAbi() callconv(.c) void {
    if (!abi.enter(0x08014A34)) return;
    const saved_lr = rt.r[14];
    const count_ptr = mem.readU32(0x08014A64);
    const src_mask = mem.readU32(0x08014A68);

    while (true) {
        _ = abi.call(proc.procTaskQueuePopHeadAbi, 0x08014A3D);
        const node = rt.r[0];
        if (node == 0) {
            mem.writeU32(mem.readU32(0x08014AEC), 0);
            _ = abi.call(state.init.stateProcFadeStepClusterAbi, 0x08014AE5);
            break;
        }
        const raw_word = mem.readU32(node +% 4);
        const tag = raw_word & 0xC0000000;
        const src_ptr = raw_word & src_mask;
        const arg0: u32 = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(count_ptr)))));
        const arg1: u32 = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(node +% 0)))));
        const arg2: u32 = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(node +% 2)))));

        if (tag == 0) {
            rt.r[13] -%= 12;
            mem.writeU32(rt.r[13] +% 0, mem.readU32(node +% 0xC));
            mem.writeU32(rt.r[13] +% 4, mem.readU32(node +% 0x10));
            mem.writeU32(rt.r[13] +% 8, @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(node +% 0xA))))));
            rt.r[0] = arg0;
            rt.r[1] = arg1;
            rt.r[2] = arg2;
            rt.r[3] = src_ptr;
            _ = abi.call(oamSpriteListBuildAbi, 0x08014A99);
            rt.r[13] +%= 12;
        } else if (tag == 0x80000000) {
            rt.r[13] -%= 4;
            mem.writeU32(rt.r[13] +% 0, @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(node +% 8))))));
            rt.r[0] = mem.readU16(count_ptr);
            rt.r[1] = arg1;
            rt.r[2] = arg2;
            rt.r[3] = src_ptr;
            _ = abi.call(oamCompositeSpriteEmitAbi, 0x08014AC9);
            rt.r[13] +%= 4;
        } else if (tag == 0x40000000) {
            rt.r[13] -%= 4;
            mem.writeU32(rt.r[13] +% 0, @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(node +% 8))))));
            rt.r[0] = mem.readU16(count_ptr);
            rt.r[1] = arg1;
            rt.r[2] = arg2;
            rt.r[3] = src_ptr;
            _ = abi.call(oamQueueSortAndEmitAbi, 0x08014AB1);
            rt.r[13] +%= 4;
        }
        mem.writeU16(count_ptr, mem.readU16(count_ptr) +% mem.readU16(src_ptr));
    }

    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamAffineTransformCalcAbi() callconv(.c) void {
    if (!abi.enter(0x08014D10)) return;
    const saved_lr = rt.r[14];
    const base = mem.readU32(0x08014D9C);

    var i: u32 = 0;
    while (i <= 0x1F) : (i += 1) {
        const entry = base +% (i << 4);
        var dirty = false;
        const t1: i16 = @bitCast(mem.readU16(entry +% 6));
        if (t1 != 0) {
            const d0 = @as(i32, @as(i16, @bitCast(mem.readU16(entry +% 8)))) - @as(i32, @as(i16, @bitCast(mem.readU16(entry +% 0))));
            rt.r[0] = @bitCast(d0);
            rt.r[1] = @bitCast(@as(i32, t1));
            _ = math.divSigned32Call(0x08014D39);
            mem.writeU16(entry +% 0, mem.readU16(entry +% 0) +% @as(u16, @truncate(rt.r[0])));

            const d2 = @as(i32, @as(i16, @bitCast(mem.readU16(entry +% 0xA)))) - @as(i32, @as(i16, @bitCast(mem.readU16(entry +% 2))));
            rt.r[0] = @bitCast(d2);
            rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(entry +% 6)))));
            _ = math.divSigned32Call(0x08014D51);
            mem.writeU16(entry +% 2, mem.readU16(entry +% 2) +% @as(u16, @truncate(rt.r[0])));

            mem.writeU16(entry +% 6, @as(u16, @bitCast(t1)) -% 1);
            dirty = true;
        }
        const t2: i16 = @bitCast(mem.readU16(entry +% 0xC));
        if (t2 != 0) {
            const d4 = @as(i32, @as(i16, @bitCast(mem.readU16(entry +% 0xE)))) - @as(i32, @as(i16, @bitCast(mem.readU16(entry +% 4))));
            rt.r[0] = @bitCast(d4);
            rt.r[1] = @bitCast(@as(i32, t2));
            _ = math.divSigned32Call(0x08014D79);
            mem.writeU16(entry +% 4, mem.readU16(entry +% 4) +% @as(u16, @truncate(rt.r[0])));

            mem.writeU16(entry +% 0xC, @as(u16, @bitCast(t2)) -% 1);
            dirty = true;
        }
        if (dirty) {
            rt.r[0] = i;
            _ = abi.call(oamAffineEntryRefreshAbi, 0x08014D8F);
        }
    }

    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamQueueSortAndEmitAbi() callconv(.c) void {
    if (!abi.enter(0x08014E54)) return;
    const start_idx = rt.r[0];
    const dx = rt.r[1];
    const dy = rt.r[2];
    var src = rt.r[3];
    const pal_arg = mem.readU32(rt.r[13]);

    var count = mem.readU16(src);
    src +%= 2;
    if (@as(i32, @bitCast(start_idx +% count)) > 0x80) {
        rt.r[0] = 1;
        abi.retLr();
        return;
    }
    if (count == 0) {
        rt.r[0] = 0;
        abi.retLr();
        return;
    }

    var dst = mem.readU32(0x08014ECC) +% (start_idx << 3);
    const affine_val = mem.readU16(mem.readU32(0x08014ED0) +% (pal_arg << 1));
    const mask_x = mem.readU32(0x08014ED4);
    const mask_attr0 = mem.readU32(0x08014ED8);
    const mask_attr1_aff = mem.readU32(0x08014EDC);
    const mask_attr1_hi = mem.readU32(0x08014F18);

    while (count != 0) : (count -= 1) {
        const w0 = mem.readU16(src);
        src +%= 2;
        mem.writeU16(dst, @truncate((w0 & mask_attr0) | (((w0 & 0xFF) +% dy) & 0xFF)));
        dst +%= 2;

        var w1: u32 = mem.readU16(src);
        src +%= 2;
        if ((w0 & 0x100) != 0) {
            w1 = (w1 & mask_attr1_aff) | affine_val;
        }
        mem.writeU16(dst, @truncate((w1 & mask_attr1_hi) | (((w1 & mask_x) +% dx) & mask_x)));
        dst +%= 2;

        mem.writeU16(dst, mem.readU16(src));
        src +%= 2;
        dst +%= 4;
    }

    rt.r[0] = 0;
    abi.retLr();
}

pub fn oamWindowMaskBuildAbi() callconv(.c) void {
    if (!abi.enter(0x080158E4)) return;
    const x_base: u32 = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))))));
    const y_base: u32 = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[1]))))));
    var src = rt.r[2];
    const tile_off: u16 = @truncate(rt.r[3]);

    const cnt_ptr = mem.readU32(0x080159B4);
    const obj_cnt = mem.readU16(cnt_ptr);
    var elem_cnt: i16 = @bitCast(mem.readU16(src));
    if (@as(i32, obj_cnt) + @as(i32, elem_cnt) > 0x10 or elem_cnt == 0) {
        abi.retLr();
        return;
    }

    var dst = (obj_cnt << 3) +% mem.readU32(0x080159B8);
    src +%= 2;

    const y_off = y_base & 0xFF;
    const mask_x_lo = mem.readU32(0x080159BC);
    const flag_y = mem.readU32(0x080159C0) & y_base;
    const flag_x = mem.readU32(0x080159C4) & x_base;

    while (elem_cnt != 0) : (elem_cnt -= 1) {
        const w0 = mem.readU16(src);
        mem.writeU16(dst, @truncate((w0 & 0xFF00) | (((w0 & 0xFF) +% y_off) & 0xFF) | flag_y));
        dst +%= 2;

        const w1 = mem.readU16(src +% 2);
        mem.writeU16(dst, @truncate((w1 & 0xFE00) | (((w1 & mask_x_lo) +% (x_base & mask_x_lo)) & mask_x_lo) | flag_x));
        dst +%= 2;

        mem.writeU16(dst, mem.readU16(src +% 4) +% tile_off);
        dst +%= 4;

        mem.writeU16(cnt_ptr, mem.readU16(cnt_ptr) +% 1);
        src +%= 6;
    }

    abi.retLr();
}

fn spritePoolSpawnTail(start_slot: u8, start_sub: u8) void {
    const saved_lr = rt.r[14];
    const neg_one: u32 = @bitCast(@as(i32, -1));
    const steps = [_]struct { flag: u32, alt: u32, ret: u32 }{
        .{ .flag = 1, .alt = 0, .ret = 0x08015BEB },
        .{ .flag = 2, .alt = 0, .ret = 0x08015BF7 },
        .{ .flag = 4, .alt = 0, .ret = 0x08015C03 },
        .{ .flag = 1, .alt = 1, .ret = 0x08015C0F },
        .{ .flag = 2, .alt = 1, .ret = 0x08015C1B },
        .{ .flag = 4, .alt = 1, .ret = 0x08015C27 },
    };

    var slot: u8 = start_slot;
    var sub: usize = start_sub;
    while (slot <= 0x21) {
        while (sub < steps.len) : (sub += 1) {
            rt.r[0] = slot;
            rt.r[1] = steps[sub].flag;
            rt.r[2] = neg_one;
            rt.r[3] = steps[sub].alt;
            _ = abi.call(spritePoolAllocWithCallbackAbi, steps[sub].ret);
        }
        sub = 0;
        slot += 1;
    }

    const mask_ptr = mem.readU32(0x08015C9C);
    var i: u8 = 0;
    while (i <= 0xD) : (i += 1) {
        mem.writeU8(mask_ptr +% i, mem.readU8(mask_ptr +% i) | 0xFF);
    }

    const tbl_base = mem.readU32(0x08015CA0);
    var row: u8 = 0;
    while (row <= 0x13) : (row += 1) {
        var col: u8 = 0;
        while (col <= 4) : (col += 1) {
            const entry = tbl_base +% ((@as(u32, row) *% 5 +% @as(u32, col)) << 3);
            mem.writeU16(entry +% 2, 0);
            mem.writeU16(entry +% 4, 0);
            mem.writeU8(entry +% 0, 0);
        }
    }

    _ = abi.call(campaign.world_map.campaignUnlockBitUpdateAllAAbi, 0x08015C7D);

    const base = mem.readU32(0x08015C8C);
    mem.writeU8(base +% mem.readU32(0x08015CA4), 0);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn spritePoolSpawnPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x08015B78)) return;
    const base = mem.readU32(0x08015C8C);
    const src = mem.readU32(0x08015C90);
    mem.writeU32(base +% 0, mem.readU32(src +% 0));
    mem.writeU32(base +% 4, mem.readU32(src +% 4));
    mem.writeU8(base +% 0x1E, 0xC);
    mem.writeU8(base +% 0x1F, 0);
    mem.writeU8(base +% 0x20, 0);
    mem.writeU32(base +% 0x10, 0);
    mem.writeU32(base +% 0x14, 0);
    mem.writeU16(base +% 0xAC, 0);
    mem.writeU16(base +% 0xAE, 0);
    mem.writeU8(base +% 0x1D, 0);

    const off_a: u32 = 0xE0 << 1;
    const off_b = mem.readU32(0x08015C94);
    mem.writeU8(base +% off_a, 0);
    mem.writeU8(base +% off_b, 0);
    mem.writeU8(base +% off_a +% 2, 0);
    mem.writeU8(base +% off_b +% 2, 0);

    mem.writeU8(base +% 0x1C, 0);
    mem.writeU16(base +% 0x18, 9);
    mem.writeU16(base +% 0x1A, 1);
    mem.writeU8(base +% 0x21, 0);
    mem.writeU8(base +% 0x24, 0);
    mem.writeU32(base +% 0x24, mem.readU32(base +% 0x24) & mem.readU32(0x08015C98));

    spritePoolSpawnTail(0, 0);
}

pub fn spritePoolSpawnVariantAAbi() callconv(.c) void {
    if (!abi.enter(0x08015C0E)) return;
    spritePoolSpawnTail(@truncate(rt.r[4]), 4);
}

pub fn spritePoolSpawnVariantBAbi() callconv(.c) void {
    if (!abi.enter(0x08015C1A)) return;
    spritePoolSpawnTail(@truncate(rt.r[4]), 5);
}

pub fn spritePoolSpawnVariantCAbi() callconv(.c) void {
    if (!abi.enter(0x08015C26)) return;
    spritePoolSpawnTail(@as(u8, @truncate(rt.r[4])) +% 1, 0);
}

fn copyEntryCommon(buf: u32, to_buf: bool) void {
    const saved_lr = rt.r[14];
    const grid_ext = mem.readU32(if (to_buf) 0x08015D10 else 0x08015D9C);
    var row: u8 = 0;
    while (row <= 0x13) : (row += 1) {
        var col: u8 = 0;
        while (col <= 4) : (col += 1) {
            const off = (@as(u32, row) *% 5 +% @as(u32, col)) << 3;
            const src = if (to_buf) grid_ext +% off else buf +% off;
            const dst = if (to_buf) buf +% off else grid_ext +% off;
            mem.writeU32(dst +% 0, mem.readU32(src +% 0));
            mem.writeU32(dst +% 4, mem.readU32(src +% 4));
        }
    }

    const blk_ext = mem.readU32(if (to_buf) 0x08015D0C else 0x08015D98);
    const buf_blk = buf +% (0xC8 << 2);
    rt.r[0] = if (to_buf) buf_blk else blk_ext;
    rt.r[1] = if (to_buf) blk_ext else buf_blk;
    rt.r[2] = 0xEA << 1;
    _ = abi.call(crt.cMemcpy, if (to_buf) 0x08015CF1 else 0x08015D69);

    if (!to_buf and mem.readU16(blk_ext +% 0x1A) > 3) {
        mem.writeU16(blk_ext +% 0x1A, 1);
    }

    const tail_buf = buf +% mem.readU32(if (to_buf) 0x08015D14 else 0x08015DA4);
    const tail_ext = mem.readU32(if (to_buf) 0x08015D18 else 0x08015DA0);
    const tail_src = if (to_buf) tail_ext else tail_buf;
    const tail_dst = if (to_buf) tail_buf else tail_ext;
    var w: u32 = 0;
    while (w < 9) : (w += 1) {
        mem.writeU32(tail_dst +% w *% 4, mem.readU32(tail_src +% w *% 4));
    }

    rt.r[0] = 0xA3 << 3;
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn spritePoolCopyEntryAAbi() callconv(.c) void {
    if (!abi.enter(0x08015CA8)) return;
    copyEntryCommon(rt.r[0], true);
}

pub fn spritePoolCopyEntryBAbi() callconv(.c) void {
    if (!abi.enter(0x08015D1C)) return;
    copyEntryCommon(rt.r[0], false);
}

pub fn spritePoolFrameUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08015E70)) return;
    const saved_lr = rt.r[14];
    const slot_arg: u16 = @truncate(rt.r[0]);
    const actor_flag: u8 = @truncate(rt.r[1]);
    if (slot_arg == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
        return;
    }

    const base = mem.readU32(0x08015EE4);
    if (mem.readU8(base +% 0x32) != 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
        return;
    }

    _ = abi.call(spritePoolResetCursorAbi, 0x08015E8F);
    const slot_s8: i8 = @bitCast(@as(u8, @truncate(slot_arg)));
    const slot_s32: u32 = @bitCast(@as(i32, slot_s8));
    rt.r[0] = slot_s32;
    _ = abi.call(state.init.stateReadPoolSlotByteAbi, 0x08015E99);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        rt.r[0] = slot_s32;
        rt.r[1] = 1;
        _ = abi.call(state.init.stateWritePoolSlotByteAbi, 0x08015EA7);
    }

    if ((mem.readU8(base +% 2) +% 0x5C) <= 0xB) {
        rt.r[0] = 3;
        rt.r[1] = mem.readU32(mem.readU32(0x08015EE8)) +% mem.readU32(0x08015EEC);
        rt.r[2] = 1;
        _ = abi.call(campaign.scoring.campaignWarRoomSetupAndDispatchAbi, 0x08015EC3);
    }

    rt.r[0] = actor_flag;
    _ = abi.call(cutscene.cutsceneActorsTickAbi, 0x08015EC9);

    rt.r[0] = @as(u8, @truncate(slot_arg));
    rt.r[1] = mem.readU32(0x08015EF0);
    rt.r[2] = mem.readU32(0x08015EF4);
    _ = abi.call(state.init.stateSaveFlashEraseAndSyncAbi, 0x08015ED3);

    if (mem.readU8(base +% 1) == 1) {
        _ = abi.call(spritePoolGetBasePtrAbi, 0x08015EDD);
    }

    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn animFloatBezierStepAbi() callconv(.c) void {
    if (!abi.enter(0x08014540)) return;
    const saved_lr = rt.r[14];
    const slot_id: u8 = @truncate(rt.r[0]);
    const pool_base = mem.readU32(0x08014754);
    const slot_addr = pool_base +% (@as(u32, slot_id) *% 0x60);

    if (@as(i16, @bitCast(mem.readU16(slot_addr +% 0x38))) == 0) {
        initEaseStepXY(slot_id, slot_addr);
        const cmd = mem.readU32(mem.readU32(slot_addr +% 0x04));
        const tx_f = callMathBinary(math.addsf3Abi, mem.readU32(cmd +% 0x0), mem.readU32(slot_addr +% 0x3C), 0x080145B9);
        mem.writeU32(slot_addr +% 0x44, tx_f);
        const ty_f = callMathBinary(math.addsf3Abi, mem.readU32(cmd +% 0x4), mem.readU32(slot_addr +% 0x40), 0x080145CF);
        mem.writeU32(slot_addr +% 0x48, ty_f);

        const vx_f = mem.readU32(cmd +% 0x8);
        mem.writeU32(slot_addr +% 0x4C, vx_f);
        mem.writeU32(slot_addr +% 0x54, mem.readU32(0x08014758));
        const c_val = mem.readU32(cmd +% 0xC);
        mem.writeU32(slot_addr +% 0x58, c_val);

        const dx_f = callMathBinary(math.subsf3Abi, tx_f, mem.readU32(slot_addr +% 0x3C), 0x080145FF);
        const t_s16: i16 = @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, callMathBinary(math.divsf3Abi, dx_f, vx_f, 0x08014605), 0x08014609))));
        const abs_t: i32 = if (t_s16 < 0) -@as(i32, t_s16) else t_s16;
        const abs_t_u32: u32 = @bitCast(abs_t);

        const v0 = callMathUnary(math.truncdfsf2Abi, c_val, 0x08014625);
        const v1 = callMathUnary(math.fixunssfsiAbi, @bitCast(abs_t - 1), 0x08014631);
        const p0 = callMathBinary(math.addFloatPartsAbi, v0, v1, 0x08014639);
        const p1 = callMathBinary(math.addFloatPartsAbi, p0, mem.readU32(0x0801475C), 0x0801463F);

        const dy_f = callMathBinary(math.subsf3Abi, ty_f, mem.readU32(slot_addr +% 0x40), 0x0801464D);
        const t_f = callMathUnary(math.fixunssfsiAbi, abs_t_u32, 0x08014655);
        const vy_f = callMathBinary(math.addsf3Abi, p1, callMathBinary(math.divsf3Abi, dy_f, t_f, 0x0801465D), 0x08014665);
        mem.writeU32(slot_addr +% 0x50, vy_f);
        mem.writeU32(slot_addr +% 0x5C, abs_t_u32);
        mem.writeU16(slot_addr +% 0x38, mem.readU16(slot_addr +% 0x38) +% 1);
    }

    const x_f = callMathBinary(math.addsf3Abi, mem.readU32(slot_addr +% 0x3C), mem.readU32(slot_addr +% 0x4C), 0x08014697);
    mem.writeU32(slot_addr +% 0x3C, x_f);
    const y_f = callMathBinary(math.addsf3Abi, mem.readU32(slot_addr +% 0x40), mem.readU32(slot_addr +% 0x50), 0x080146AF);
    mem.writeU32(slot_addr +% 0x40, y_f);

    mem.writeU32(slot_addr +% 0x4C, callMathBinary(math.addsf3Abi, mem.readU32(slot_addr +% 0x4C), mem.readU32(slot_addr +% 0x54), 0x080146BF));
    mem.writeU32(slot_addr +% 0x50, callMathBinary(math.addsf3Abi, mem.readU32(slot_addr +% 0x50), mem.readU32(slot_addr +% 0x58), 0x080146CF));

    const x_i: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, x_f, 0x080146D9)))))));
    const y_i: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, y_f, 0x080146E5)))))));
    rt.r[0] = slot_id;
    rt.r[1] = x_i;
    rt.r[2] = y_i;
    _ = sprite_anim.updateSpriteAnimCall(0x080146F3);

    const rem = mem.readU32(slot_addr +% 0x5C);
    mem.writeU32(slot_addr +% 0x5C, rem -% 1);
    if (rem == 0) {
        mem.writeU16(slot_addr +% 0x38, @truncate(x_i));
        mem.writeU32(slot_addr +% 0x04, mem.readU32(slot_addr +% 0x04) +% 8);
        const tx: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, mem.readU32(slot_addr +% 0x44), 0x08014723)))))));
        const ty: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(callMathUnary(math.floatsisfAbi, mem.readU32(slot_addr +% 0x48), 0x08014735)))))));
        rt.r[0] = slot_id;
        rt.r[1] = tx;
        rt.r[2] = ty;
        _ = sprite_anim.updateSpriteAnimCall(0x08014743);
    }

    rt.r[0] = 0;
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn allocSpriteDim(attr: u32) i32 {
    rt.r[0] = attr;
    _ = abi.call(oamAffineSlotAllocAbi, 0x08015043);
    return @bitCast(rt.r[0]);
}

pub fn oamCompositeSpriteEmitAbi() callconv(.c) void {
    if (!abi.enter(0x08014F74)) return;
    const saved_lr = rt.r[14];
    const start_idx = rt.r[0];
    const dx = rt.r[1];
    const dy = rt.r[2];
    const src = rt.r[3];
    const aff_idx = mem.readU32(rt.r[13]);

    var count: u32 = mem.readU16(src);
    var src_ptr = src +% 2;
    if (@as(i32, @bitCast(start_idx +% count)) > 0x80) {
        rt.r[0] = 1;
        rt.r[14] = saved_lr;
        abi.retLr();
        return;
    }
    if (count == 0) {
        rt.r[0] = 0;
        rt.r[14] = saved_lr;
        abi.retLr();
        return;
    }

    var dst = mem.readU32(0x08014FFC) +% (start_idx << 3);
    const aff_entry = mem.readU32(0x08015000) +% (aff_idx << 4);
    const pal_tbl = mem.readU32(0x0801500C);
    const mask_x9 = mem.readU32(0x08015174);
    const mask_w1_aff = mem.readU32(0x08015008);
    const sign_y = mem.readU32(0x08015004);
    const sign_x = mem.readU32(0x08015178);
    const mask_oam0 = mem.readU32(0x08015338);
    const mask_oam1 = mem.readU32(0x0801533C);
    const mask_oam1_x = mem.readU32(0x08015340);

    while (count != 0) : (count -= 1) {
        const w0: u32 = mem.readU16(src_ptr);
        src_ptr +%= 2;
        var y_raw: u32 = w0 & 0xFF;
        if ((y_raw & 0x80) != 0) y_raw |= sign_y;

        var w1: u32 = mem.readU16(src_ptr);
        src_ptr +%= 2;
        if ((w0 & 0x100) != 0) {
            w1 = (w1 & mask_w1_aff) | mem.readU16(pal_tbl +% (aff_idx << 1));
        }
        var x_raw: u32 = w1 & mask_x9;
        if ((x_raw & 0x100) != 0) x_raw |= sign_x;

        const double_size = (w0 & 0x300) == 0x300;
        const dim_x0 = allocSpriteDim(w1);
        const x_c: u32 = x_raw +% @as(u32, @bitCast(if (double_size) dim_x0 else @divTrunc(dim_x0, 2)));
        const dim_y0 = allocSpriteDim(w0);
        const y_c: u32 = y_raw +% @as(u32, @bitCast(if (double_size) dim_y0 else @divTrunc(dim_y0, 2)));
        const dim_x1 = allocSpriteDim(w1);
        const sub_w: u32 = @bitCast(if (double_size) dim_x1 else @divTrunc(dim_x1, 2));

        const pa_f = callMathUnary(math.fixunssfsiAbi, @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(aff_entry +% 0))))), 0x08015083);
        const pb_f = callMathUnary(math.fixunssfsiAbi, @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(aff_entry +% 2))))), 0x08015121);
        const pc_s32: u32 = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(aff_entry +% 4)))));
        const pc_sci = callMathUnary(math.formatFloatSciAbi, callMathUnary(math.fixunssfsiAbi, pc_s32, 0x0801506B), 0x0801506F);
        const pc_buf = callMathUnary(math.formatFloatToBufAbi, callMathUnary(math.fixunssfsiAbi, pc_s32, 0x0801509F), 0x080150A3);

        const tx1 = callMathBinary(math.divsf3Abi, callMathBinary(math.addFloatPartsAbi, callMathUnary(math.fixunssfsiAbi, x_c, 0x0801505F), pc_sci, 0x08015077), pa_f, 0x0801508B);
        const tx2 = callMathBinary(math.divsf3Abi, callMathBinary(math.addFloatPartsAbi, callMathUnary(math.fixunssfsiAbi, y_c, 0x08015093), pc_buf, 0x080150AB), pa_f, 0x080150BF);
        const x_sum = callMathBinary(math.addsf3Abi, callMathBinary(math.addsf3Abi, tx1, tx2, 0x080150C7), callMathUnary(math.fixunssfsiAbi, dx, 0x080150CF), 0x080150D7);
        const x_out = callMathUnary(math.floatsisfAbi, callMathBinary(math.subsf3Abi, x_sum, callMathUnary(math.fixunssfsiAbi, sub_w, 0x080150DF), 0x080150E7), 0x080150EB);

        const dim_y1 = allocSpriteDim(w0);
        const sub_h: u32 = @bitCast(if (double_size) dim_y1 else @divTrunc(dim_y1, 2));

        const ty1 = callMathBinary(math.divsf3Abi, callMathBinary(math.addFloatPartsAbi, callMathUnary(math.fixunssfsiAbi, 0 -% x_c, 0x080150FD), pc_buf, 0x08015115), pb_f, 0x08015129);
        const ty2 = callMathBinary(math.divsf3Abi, callMathBinary(math.addFloatPartsAbi, callMathUnary(math.fixunssfsiAbi, y_c, 0x08015135), pc_sci, 0x08015141), pb_f, 0x08015155);
        const y_sum = callMathBinary(math.addsf3Abi, callMathBinary(math.addsf3Abi, ty1, ty2, 0x0801515D), callMathUnary(math.fixunssfsiAbi, dy, 0x08015165), 0x0801516D);
        const y_out = callMathUnary(math.floatsisfAbi, callMathBinary(math.subsf3Abi, y_sum, callMathUnary(math.fixunssfsiAbi, sub_h, 0x080152CD), 0x080152D5), 0x080152D9);

        mem.writeU16(dst, @truncate((w0 & mask_oam0) | (y_out & 0xFF)));
        dst +%= 2;
        mem.writeU16(dst, @truncate((w1 & mask_oam1) | (x_out & mask_oam1_x)));
        dst +%= 2;
        mem.writeU16(dst, mem.readU16(src_ptr));
        src_ptr +%= 2;
        dst +%= 4;
    }

    rt.r[0] = 0;
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamSpriteListBuildAbi() callconv(.c) void {
    if (!abi.enter(0x0801541C)) return;
    const saved_lr = rt.r[14];
    const start_idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const dx: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const dy: i16 = @bitCast(@as(u16, @truncate(rt.r[2])));
    var src_ptr = rt.r[3];
    const off_x = mem.readU16(rt.r[13] +% 0);
    const off_y = mem.readU16(rt.r[13] +% 2);
    const off_tile = mem.readU16(rt.r[13] +% 4);
    const anim_slot_id: i16 = @bitCast(@as(u16, @truncate(mem.readU32(rt.r[13] +% 8))));

    const count: i16 = @bitCast(mem.readU16(src_ptr));
    src_ptr +%= 2;
    if (@as(i32, start_idx) + @as(i32, count) > 0x80) {
        rt.r[0] = 1;
        rt.r[14] = saved_lr;
        abi.retLr();
        return;
    }

    mem.writeU16(mem.readU32(0x080155C4), @bitCast(anim_slot_id));
    var scale_x: i16 = 0;
    var scale_y: i16 = 0;
    if (anim_slot_id != -1) {
        const proc_slot_addr = mem.readU32(0x080155CC) +% (@as(u32, @bitCast(@as(i32, anim_slot_id))) *% 0x60);
        const anim_idx = mem.readU16(proc_slot_addr +% 0x26);
        const anim_addr = mem.readU32(0x080155C8) +% (@as(u32, anim_idx) *% 0x4C);
        scale_x = @bitCast(mem.readU16(anim_addr +% 0x3C));
        scale_y = @bitCast(mem.readU16(anim_addr +% 0x3E));
    }

    var dst = mem.readU32(0x080155D0) +% (@as(u32, @bitCast(@as(i32, start_idx))) << 3);
    if (count > 0) {
        const scratch = mem.readU32(0x080155D4);
        const mask_w1 = mem.readU32(0x080155D8);
        const mask_x9 = mem.readU32(0x08015748);
        const tbl_flip_y = mem.readU32(0x080155DC);
        const tbl_flip_x = mem.readU32(0x080155E4);
        const tbl_aff_w = mem.readU32(0x08015648);
        const tbl_aff_h = mem.readU32(0x0801564C);
        const tbl_aff_w2 = mem.readU32(0x080156B8);
        const tbl_aff_h2 = mem.readU32(0x080156BC);

        var idx: i16 = 0;
        while (idx < count) : (idx += 1) {
            const w0: u32 = mem.readU16(src_ptr +% 0);
            const w1: u32 = mem.readU16(src_ptr +% 2);
            const w2: u32 = mem.readU16(src_ptr +% 4);

            const out0: u32 = ((w0 & 0xFF00) +% (off_x & 0xFF00)) | (((w0 & 0xFF) +% (off_x & 0xFF)) & 0xFF);
            mem.writeU16(scratch +% 0, @truncate(out0));

            const out1: u32 = ((w1 & 0xCE00) +% (off_y & 0xCE00)) |
                (((w1 & mask_w1) +% (off_y & mask_w1)) & mask_w1) |
                ((w1 ^ off_y) & 0x3000);
            mem.writeU16(scratch +% 2, @truncate(out1));
            mem.writeU16(scratch +% 4, @truncate(w2 +% off_tile));

            var flip_bits: u32 = out1 & 0x3000;
            const affine_on = (off_x & 0x200) != 0;
            if (affine_on) flip_bits = 0;

            var y_s: i32 = @as(i8, @bitCast(@as(u8, @truncate(out0))));
            if (!affine_on and (off_y & 0x2000) != 0) {
                const tbl_idx = ((out1 & 0xC000) >> 12) +% ((out0 & 0xC000) >> 10);
                y_s = -(y_s + @as(i16, @bitCast(mem.readU16(tbl_flip_y +% tbl_idx))));
            }

            const raw_x_lo: u32 = mem.readU8(scratch +% 2);
            const raw_x_hi: u32 = mem.readU16(scratch +% 2);
            var x_s: i32 = @bitCast(if ((raw_x_hi & 0x100) != 0) (raw_x_lo | mem.readU32(0x080155E0)) else raw_x_lo);

            if (!affine_on) {
                if ((off_y & 0x1000) != 0) {
                    const tbl_idx = ((out1 & 0xC000) >> 12) +% ((mem.readU16(scratch +% 0) & 0xC000) >> 10);
                    x_s = -(x_s + @as(i16, @bitCast(mem.readU16(tbl_flip_x +% tbl_idx))));
                }
                y_s += dy;
                x_s += dx;
            } else {
                const tbl_idx = ((out1 & 0xC000) >> 12) +% ((mem.readU16(scratch +% 0) & 0xC000) >> 10);
                const use_full = (off_x & 0x400) != 0;
                const half_w: i32 = if (use_full)
                    @as(i16, @bitCast(mem.readU16(tbl_aff_w +% tbl_idx)))
                else
                    @divTrunc(@as(i32, @as(i16, @bitCast(mem.readU16(tbl_aff_w2 +% tbl_idx)))), 2);
                const half_h: i32 = if (use_full)
                    @as(i16, @bitCast(mem.readU16(tbl_aff_h +% tbl_idx)))
                else
                    @divTrunc(@as(i32, @as(i16, @bitCast(mem.readU16(tbl_aff_h2 +% tbl_idx)))), 2);

                x_s += half_w;
                y_s += half_h;
                x_s = @divTrunc(@as(i32, scale_x) * x_s, 256) + dx - half_w;
                y_s = @divTrunc(@as(i32, scale_y) * y_s, 256) + dy - half_h;
            }

            mem.writeU16(scratch +% 0, @truncate((mem.readU16(scratch +% 0) & 0xFF00) | (@as(u32, @bitCast(y_s)) & 0xFF)));
            mem.writeU16(scratch +% 2, @truncate((mem.readU16(scratch +% 2) & 0xFE00) | (@as(u32, @bitCast(x_s)) & mask_x9) | flip_bits));

            rt.r[0] = @bitCast(@as(i32, anim_slot_id));
            rt.r[1] = scratch;
            _ = abi.call(oamCallbackInvokeAbi, 0x08015707);

            mem.writeU16(dst +% 0, mem.readU16(scratch +% 0));
            mem.writeU16(dst +% 2, mem.readU16(scratch +% 2));
            mem.writeU16(dst +% 4, mem.readU16(scratch +% 4));
            src_ptr +%= 6;
            dst +%= 8;
        }
    }

    rt.r[0] = 0;
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn animProcCallbackBindAbi() callconv(.c) void {
    if (!abi.enter(0x08014030)) return;
    const slot_id: u8 = @truncate(rt.r[0]);
    const flag_ptr = mem.readU32(0x08014050);
    if (mem.readU16(flag_ptr) != 0) {
        mem.writeU16(flag_ptr, 0);
        const p = mem.readU32(0x08014074) +% (@as(u32, slot_id) *% 0x60) +% 4;
        mem.writeU32(p, mem.readU32(mem.readU32(p)));
    } else {
        const p = mem.readU32(0x08014054) +% (@as(u32, slot_id) *% 0x60) +% 4;
        mem.writeU32(p, mem.readU32(p) +% 8);
    }
    rt.r[0] = 1;
    abi.retLr();
}

pub fn oamCallbackInvokeAbi() callconv(.c) void {
    if (!abi.enter(0x0801493C)) return;
    const saved_lr = rt.r[14];
    const slot: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const arg = rt.r[1];
    if (slot != -1) {
        const slot_s32: u32 = @bitCast(@as(i32, slot));
        const anim_idx = mem.readU16(mem.readU32(0x0801497C) +% (slot_s32 *% 0x60) +% 0x26);
        const cb = mem.readU32(mem.readU32(0x08014978) +% (@as(u32, anim_idx) *% 0x4C) +% 0x44);
        if (cb != 0) {
            rt.r[0] = slot_s32;
            rt.r[1] = arg;
            rt.r[2] = cb;
            _ = abi.call(math.callViaR2, 0x08014971);
        }
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamQueueBindSubAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08014980)) return;
    const saved_lr = rt.r[14];
    const base = mem.readU32(0x080149A8);
    var i: u8 = 0;
    while (i <= 0x27) : (i += 1) {
        if (mem.readU32(base +% (@as(u32, i) *% 0x4C)) != 0) {
            rt.r[0] = i;
            _ = abi.call(state.init.stateReleaseAnimatorSlotWrapAbi, 0x08014999);
        }
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamAffineSlotAllocAbi() callconv(.c) void {
    if (!abi.enter(0x08014E20)) return;
    rt.r[0] = switch (rt.r[0] & 0xC000) {
        0x4000 => 0x10,
        0x8000 => 0x20,
        0xC000 => 0x40,
        else => 0x8,
    };
    abi.retLr();
}

pub fn spritePoolFindFreeSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08015A88)) return;
    rt.r[0] = switch (rt.r[0]) {
        1 => 0,
        2 => 1,
        4 => 2,
        else => @bitCast(@as(i32, -1)),
    };
    abi.retLr();
}

pub fn spritePoolSpawnFromDescAbi() callconv(.c) void {
    if (!abi.enter(0x08015DA8)) return;
    const saved_lr = rt.r[14];
    const arg: u8 = @truncate(rt.r[0]);
    if (arg != 0) {
        _ = abi.call(spritePoolResetCursorAbi, 0x08015DB7);
        rt.r[0] = arg;
        _ = abi.call(state.init.stateSaveFlashInvokeR1Abi, 0x08015DBD);
        if (mem.readU8(mem.readU32(0x08015DD0) +% 1) == 1) {
            _ = abi.call(spritePoolGetBasePtrAbi, 0x08015DC9);
        }
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn spritePoolClearSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08015DD4)) return;
    const id: i8 = @bitCast(@as(u8, @truncate(rt.r[0])));
    switch (id) {
        1 => rt.r[0] = mem.readU32(0x08015DF4),
        2 => rt.r[0] = mem.readU32(0x08015DFC),
        3 => rt.r[0] = mem.readU32(0x08015E04),
        4 => rt.r[0] = mem.readU32(0x08015E0C),
        else => rt.r[0] = @bitCast(@as(i32, id)),
    }
    abi.retLr();
}

pub fn spritePoolCloneToSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08015FB4)) return;
    const saved_lr = rt.r[14];
    const slot_ptr = mem.readU32(0x08015FD0);
    rt.r[0] = 0;
    rt.r[1] = slot_ptr;
    _ = abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08015FC1);
    if (rt.r[0] == 0) {
        rt.r[0] = slot_ptr;
        _ = abi.call(spritePoolCopyEntryBAbi, 0x08015FCB);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn oamEnqueueAnchorPush(cnt_ptr: u32, depth: u32, ret_addr: u32) u32 {
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(depth))))));
    _ = abi.call(state.init.stateOamQueueAnchorPushAbi, ret_addr);
    if (@as(i16, @bitCast(@as(u16, @truncate(rt.r[0])))) == -1) return 1;
    mem.writeU32(cnt_ptr, mem.readU32(cnt_ptr) +% 1);
    return 0;
}

pub fn oamEnqueueEntryBlendDepthAbi() callconv(.c) void {
    if (!abi.enter(0x08014DA4)) return;
    const saved_lr = rt.r[14];
    const depth = rt.r[0];
    const x: u16 = @truncate(rt.r[1]);
    const y: u16 = @truncate(rt.r[2]);
    const attr = rt.r[3];
    const arg_c = mem.readU32(rt.r[13] +% 0);
    const arg_10 = mem.readU32(rt.r[13] +% 4);
    const arg_a: u16 = @truncate(mem.readU32(rt.r[13] +% 8));

    const queue_base = mem.readU32(0x08014E08);
    const cnt_ptr = mem.readU32(0x08014E0C);
    const entry = queue_base +% (mem.readU32(cnt_ptr) *% 20);
    mem.writeU16(entry +% 0x0, x);
    mem.writeU16(entry +% 0x2, y);
    mem.writeU32(entry +% 0x4, attr);
    mem.writeU16(entry +% 0x8, 0);
    mem.writeU32(entry +% 0xC, arg_c);
    mem.writeU32(entry +% 0x10, arg_10);
    mem.writeU16(entry +% 0xA, arg_a);

    rt.r[0] = oamEnqueueAnchorPush(cnt_ptr, depth, 0x08014DF1);
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn oamEnqueueEntrySimpleCommon(queue_ptr_addr: u32, cnt_ptr_addr: u32, attr_hi: u32, ret_addr: u32) void {
    const saved_lr = rt.r[14];
    const depth = rt.r[0];
    const x: u16 = @truncate(rt.r[1]);
    const y: u16 = @truncate(rt.r[2]);
    const attr = attr_hi | rt.r[3];
    const f8 = mem.readU16(rt.r[13]);

    const queue_base = mem.readU32(queue_ptr_addr);
    const cnt_ptr = mem.readU32(cnt_ptr_addr);
    const entry = queue_base +% (mem.readU32(cnt_ptr) *% 20);
    mem.writeU16(entry +% 0x0, x);
    mem.writeU16(entry +% 0x2, y);
    mem.writeU32(entry +% 0x4, attr);
    mem.writeU16(entry +% 0x8, f8);

    rt.r[0] = oamEnqueueAnchorPush(cnt_ptr, depth, ret_addr);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamEnqueueEntrySimpleAbi() callconv(.c) void {
    if (!abi.enter(0x08014F1C)) return;
    oamEnqueueEntrySimpleCommon(0x08014F64, 0x08014F68, 0x80 << 23, 0x08014F4F);
}

pub fn oamEnqueueEntryOffsetAbi() callconv(.c) void {
    if (!abi.enter(0x08015344)) return;
    oamEnqueueEntrySimpleCommon(0x0801538C, 0x08015390, 0x80 << 24, 0x08015377);
}

pub fn oamEnqueueLayeredEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0801574C)) return;
    const saved_lr = rt.r[14];
    const depth = rt.r[0];
    const x: u16 = @truncate(rt.r[1]);
    const y: u16 = @truncate(rt.r[2]);
    const attr = rt.r[3];
    const arg_c = mem.readU32(rt.r[13] +% 0) & mem.readU32(0x080157C8) & mem.readU32(0x080157CC);
    const arg_10 = mem.readU32(rt.r[13] +% 4);
    const arg_a: u16 = @truncate(mem.readU32(rt.r[13] +% 8));

    const queue_base = mem.readU32(0x080157C0);
    const cnt_ptr = mem.readU32(0x080157C4);
    const entry = queue_base +% (mem.readU32(cnt_ptr) *% 20);
    mem.writeU16(entry +% 0x0, x);
    mem.writeU16(entry +% 0x2, y);
    mem.writeU32(entry +% 0x4, attr);
    mem.writeU16(entry +% 0x8, 0);
    mem.writeU32(entry +% 0xC, arg_c);
    mem.writeU32(entry +% 0x10, arg_10);
    mem.writeU16(entry +% 0xA, arg_a);

    rt.r[0] = oamEnqueueAnchorPush(cnt_ptr, depth, 0x080157A9);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamQueuePushEntryAbi() callconv(.c) void {
    if (!abi.enter(0x080157E6)) return;
    const saved_lr = rt.r[14];
    const a0 = rt.r[0];
    const a1 = rt.r[1];
    const a2 = rt.r[2];
    const a3 = rt.r[3];
    const s4 = mem.readU32(rt.r[13] +% 4);
    const s8: u32 = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(mem.readU32(rt.r[13] +% 8)))))));
    const neg_one: u32 = @bitCast(@as(i32, -1));

    rt.r[13] -%= 12;
    mem.writeU32(rt.r[13] +% 0, a3);
    mem.writeU32(rt.r[13] +% 4, s4);
    mem.writeU32(rt.r[13] +% 8, neg_one);
    rt.r[0] = s8;
    rt.r[1] = a0;
    rt.r[2] = a1;
    rt.r[3] = a2;
    _ = abi.call(oamEnqueueLayeredEntryAbi, 0x08015811);
    rt.r[13] +%= 16;

    rt.r[0] = if (rt.r[0] != 0) neg_one else 0;
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamQueuePushIndexedAbi() callconv(.c) void {
    if (!abi.enter(0x08015824)) return;
    const saved_lr = rt.r[14];
    const attr_lo = rt.r[0];
    const depth: u32 = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[1]))))));
    const neg_one: u32 = @bitCast(@as(i32, -1));

    rt.r[13] -%= 12;
    mem.writeU32(rt.r[13] +% 0, 0);
    mem.writeU32(rt.r[13] +% 4, 0);
    mem.writeU32(rt.r[13] +% 8, neg_one);
    rt.r[0] = depth;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = (0x80 << 24) | attr_lo;
    _ = abi.call(oamEnqueueLayeredEntryAbi, 0x0801584B);
    rt.r[13] +%= 12;

    rt.r[0] = if (rt.r[0] != 0) neg_one else 0;
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn oamTaskQueueDrainAbi() callconv(.c) void {
    if (!abi.enter(0x08015874)) return;
    const saved_lr = rt.r[14];
    const count_ptr = mem.readU32(0x080158DC);
    const cb_mask = mem.readU32(0x0801588C);

    while (true) {
        _ = abi.call(proc.procTaskQueuePopHeadAbi, 0x080158C5);
        const node = rt.r[0];
        if (node == 0) {
            mem.writeU32(mem.readU32(0x080158E0), 0);
            _ = abi.call(state.init.stateProcFadeStepClusterAbi, 0x080158D5);
            break;
        }
        const word4 = mem.readU32(node +% 4);
        if (@as(i32, @bitCast(word4)) < 0) {
            rt.r[6] = word4 & cb_mask;
            _ = abi.call(math.callViaR6, 0x08015889);
        } else {
            rt.r[13] -%= 12;
            mem.writeU32(rt.r[13] +% 0, mem.readU32(node +% 0xC));
            mem.writeU32(rt.r[13] +% 4, mem.readU32(node +% 0x10));
            mem.writeU32(rt.r[13] +% 8, @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(node +% 0xA))))));
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(count_ptr)))));
            rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(node +% 0)))));
            rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(node +% 2)))));
            rt.r[3] = word4;
            _ = abi.call(oamSpriteListBuildAbi, 0x080158B5);
            rt.r[13] +%= 12;
            if (rt.r[0] == 0) {
                mem.writeU16(count_ptr, mem.readU16(count_ptr) +% mem.readU16(word4));
            }
        }
    }

    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn spritePoolAllocBasicAbi() callconv(.c) void {
    if (!abi.enter(0x08015AB0)) return;
    const saved_lr = rt.r[14];
    const slot_base = rt.r[0];
    const kind = rt.r[1];
    const mode = rt.r[2];

    rt.r[0] = kind;
    _ = abi.call(spritePoolFindFreeSlotAbi, 0x08015ABD);
    const sub_idx = rt.r[0];
    const neg_one: u32 = @bitCast(@as(i32, -1));
    if (sub_idx != neg_one) {
        const off = sub_idx +% (slot_base << 2);
        const addr = if (mode == 1)
            mem.readU32(0x08015AF8) +% (0x9C << 1) +% off
        else
            mem.readU32(0x08015ADC) +% 0xB0 +% off;
        const val: i8 = @bitCast(mem.readU8(addr));
        rt.r[0] = @bitCast(@as(i32, val));
    }

    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn spritePoolAllocWithCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x08015AFC)) return;
    const saved_lr = rt.r[14];
    const slot_base = rt.r[0];
    const kind = rt.r[1];
    const new_val: i32 = @bitCast(rt.r[2]);
    const mode = rt.r[3];

    rt.r[0] = kind;
    _ = abi.call(spritePoolFindFreeSlotAbi, 0x08015B0B);
    const sub_idx = rt.r[0];
    const neg_one: u32 = @bitCast(@as(i32, -1));
    if (sub_idx != neg_one) {
        const off = sub_idx +% (slot_base << 2);
        const addr = if (mode == 1)
            mem.readU32(0x08015B74) +% (0x9C << 1) +% off
        else
            mem.readU32(0x08015B40) +% 0xB0 +% off;
        const cur_val: i8 = @bitCast(mem.readU8(addr));
        if (new_val == 0 or new_val > @as(i32, cur_val)) {
            mem.writeU8(addr, @truncate(@as(u32, @bitCast(new_val))));
        }
    }

    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn spritePoolTickCallbacksAbi() callconv(.c) void {
    if (!abi.enter(0x08015E3C)) return;
    const v: u8 = @truncate(rt.r[0]);
    rt.r[0] = switch (v) {
        0 => 1,
        1 => 2,
        2 => 3,
        3 => 4,
        else => @bitCast(@as(i32, -1)),
    };
    abi.retLr();
}

pub fn spritePoolTeardownAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x08015EF8)) return;
    const saved_lr = rt.r[14];
    const slot_arg: u16 = @truncate(rt.r[0]);
    if (slot_arg != 0) {
        rt.r[0] = @as(u8, @truncate(slot_arg));
        rt.r[1] = mem.readU32(0x08015F34);
        _ = abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08015F0D);
        _ = abi.call(cutscene.cutsceneSceneTeardownAbi, 0x08015F11);
        if ((mem.readU8(mem.readU32(0x08015F38) +% 2) +% 0x5C) <= 0xB) {
            rt.r[0] = 3;
            rt.r[1] = mem.readU32(mem.readU32(0x08015F3C)) +% mem.readU32(0x08015F40);
            _ = abi.call(campaign.scoring.campaignWarRoomSlotResetAndBuildAbi, 0x08015F2D);
        }
        _ = abi.call(cutscene.cutsceneEntitiesReleaseAbi, 0x08015F31);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn spritePoolFindByNameAbi() callconv(.c) void {
    if (!abi.enter(0x08015F44)) return;
    const saved_lr = rt.r[14];
    const slot_arg: u16 = @truncate(rt.r[0]);
    const buf = mem.readU32(0x08015F78);
    var found: u32 = 0;
    if (slot_arg != 0) {
        const slot_id: u8 = @truncate(slot_arg);
        rt.r[0] = slot_id;
        _ = abi.call(state.init.stateSaveSlotReadPayloadCoreAbi, 0x08015F5B);
        if (rt.r[0] == 0) {
            rt.r[0] = slot_id;
            rt.r[1] = buf;
            _ = abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08015F67);
            rt.r[0] = buf +% mem.readU32(0x08015F7C);
            rt.r[1] = mem.readU32(0x08015F80);
            _ = abi.call(crt.cStrcmp, 0x08015F71);
            if (rt.r[0] == 0) found = 1;
        }
    }
    rt.r[0] = found;
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn oamPoolInitBody(_: u32) void {
    const saved_lr = rt.r[14];
    mem.writeU32(mem.readU32(0x08014A24), 0);
    _ = abi.call(state.init.stateProcFadeStepClusterAbi, 0x080149ED);
    mem.writeU16(mem.readU32(0x08014A28), 0x10);
    mem.writeU16(mem.readU32(0x08014A2C), 0);
    const mask_base = mem.readU32(0x08014A30);
    var i: u32 = 0;
    while (i <= 0x1F) : (i += 1) {
        mem.writeU8(mask_base +% i, 0);
        rt.r[0] = i;
        rt.r[1] = 0x100;
        rt.r[2] = 0x100;
        rt.r[3] = 0;
        _ = abi.call(sprite_anim.oamEntrySetPosAttrRefreshAbi, 0x08014A11);
    }
    _ = abi.call(sprite_anim.oamPoolClearAllAbi, 0x08014A1B);
    _ = abi.call(sprite_anim.oamBufferFastZeroAbi, 0x08014A1F);
    rt.r[14] = saved_lr;
    abi.retLr();
}
