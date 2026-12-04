//! Title screen, menus, sound cues, and pre-battle UI initialization.

const std = @import("std");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
const link = @import("../link.zig");
const ai = @import("../ai.zig");
const save_flash = @import("../save_flash.zig");
const math = @import("../math.zig");
const crt = @import("../crt.zig");
const dispatch = @import("../dispatch.zig");
const sprite_anim = @import("../sprite_anim.zig");
const turn = @import("../turn.zig");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const mem = @import("../mem.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const state = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

/// Typed cross-module bridge refreshing a BG tile cell (`func_0800E738`).
pub inline fn refreshTileCellCall(comptime ret_addr: u32) bool {
    return abi.call(setup.menuTileTableWriteStepAbi, ret_addr);
}

/// [Phase 4 API — uncalled while func_08018B68 preserves exact loop fetches/flags]
/// Look up `key` in an `0xFF`-terminated array of 8-byte menu guard entries.
pub fn lookupGuardTable(entries: []const [8]u8, key: u8, fallback: u8) u8 {
    for (entries) |entry| {
        if (entry[0] == 0xFF) break;
        if (entry[1] == key) return entry[0];
    }
    return fallback;
}

const setup = @import("setup.zig");

/// Spawn `0x080036BC` intro proc and write mode word `[state+0x42]` (`0x080036A4`).
pub fn menuSpawnIntroProcAndModeAbi() callconv(.c) void {
    if (!abi.enter(0x080036A4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080036BC);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x080036AF)) return;
    abi.fetches(9);
    const dst = abi.read32(abi.read32(0x080036C0)) +% 0x42;
    abi.write16(dst, @truncate(abi.read32(0x080036C4)));
    abi.popReturn();
}

/// Set flag bit `0x8` in menu display control and upload tile strip via `0x08011330` (`0x080036C8`).
pub fn menuSetDisplayBit8AndPalAbi() callconv(.c) void {
    if (!abi.enter(0x080036C8)) return;
    abi.fetches(15);
    abi.pushLr();
    const reg_ptr = abi.read32(abi.read32(0x080036E8));
    abi.write16(reg_ptr, abi.read16(reg_ptr) | 8);
    rt.r[0] = abi.read32(0x080036EC);
    abi.setRegNz(&rt.r[1], 0xE8 << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x080036E3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Run menu controller step `0x0800378C` (`0x08003708`).
pub fn menuRunControllerStepAbi() callconv(.c) void {
    if (!abi.enter(0x08003708)) return;
    setup.callVoidFn(menuConfigPpuWindowBlendAbi, 0x0800370F);
}

/// Spawn `0x08003774` menu proc (`0x08003764`).
pub fn menuSpawnControllerProcAAbi() callconv(.c) void {
    if (!abi.enter(0x08003764)) return;
    setup.spawnProcZero(0x08003774, 0x0800376F);
}

/// Spawn `0x08003788` menu proc (`0x08003778`).
pub fn menuSpawnControllerProcBAbi() callconv(.c) void {
    if (!abi.enter(0x08003778)) return;
    setup.spawnProcZero(0x08003788, 0x08003783);
}

/// Start top-level game state `1` via `0x080001FC` (`0x08000280`).
pub fn menuStartTopLevelState1Abi() callconv(.c) void {
    if (!abi.enter(0x08000280)) return;
    setup.callSingleU32(crt.setMainLoopMode, 1, 6, 0x08000289, false);
}

/// Set flag `[0x08000C70] = 1`, spawn `0x08000C74` proc storing `u16(r0)` at `+0x1E` (`0x08000C54`).
pub fn menuSetFlagAndSpawnProcAbi() callconv(.c) void {
    if (!abi.enter(0x08000C54)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    abi.write32(abi.read32(0x08000C70), 1);
    rt.r[0] = abi.read32(0x08000C74);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08000C67)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Look up 16-bit table entry at `(col=r0, row=r1)` and dispatch `0x08001304` (`0x080012D0`).
pub fn menuTileTableLookupDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x080012D0)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const base = abi.read32(abi.read32(0x080012F8));
    const row_off = abi.read16(base +% abi.read32(0x080012FC) +% (rt.r[1] << 1));
    const idx = (row_off +% rt.r[0]) << 1;
    rt.r[2] = abi.read16(base +% abi.read32(0x08001300) +% idx);
    if (!abi.call(menuTileTableEntryStepAAbi, 0x080012F1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    setup.popReturnValue();
}

pub fn callMenu19608Then45CC(comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, ret1)) return;
    abi.fetches(4);
    if (!abi.call(setup.menuOpenPromptAndPlaySfxAbi, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn callMenu19608Spawn02E4(comptime def_ref: u32, comptime r0_ret: u32, comptime r1_ret: u32, comptime r2_ret: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, r0_ret)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnChildAbi, r1_ret)) return;
    abi.fetches(4);
    if (!abi.call(menuBootFlagOneAbi, r2_ret)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn finishWithMenu01FC(comptime ret_addr: u32) void {
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(crt.setMainLoopMode, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn menuRefreshIconsAndBackdropAbi() callconv(.c) void {
    if (!abi.enter(0x08002CC0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(menuUploadFactionUiPalettesAbi, 0x08002CC7)) return;
    abi.fetches(4);
    if (!abi.call(menuUploadUnitIconsAndPalAbi, 0x08002CCB)) return;
    abi.fetches(4);
    if (!abi.call(menuEnqueueBackdropDmaAbi, 0x08002CCF)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn menuDrawTitleDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x080034AC)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[1] = 0x83 << 3;
    rt.r[2] = abi.read32(0x080034E4);
    abi.setRegNz(&rt.r[4], @as(u32, 0xD0) << 8);
    abi.setRegNz(&rt.r[0], 0x18);
    rt.r[3] = rt.r[4];
    if (!hw.drawDispatchCall(0x080034C1)) return;

    abi.fetches(9);
    rt.r[1] = 0x85 << 3;
    rt.r[2] = abi.read32(0x080034E8);
    abi.setRegNz(&rt.r[0], 0x18);
    rt.r[3] = rt.r[4];
    if (!hw.drawDispatchCall(0x080034CF)) return;

    abi.fetches(9);
    rt.r[1] = 0x89 << 3;
    rt.r[2] = abi.read32(0x080034EC);
    abi.setRegNz(&rt.r[0], 0x17);
    rt.r[3] = rt.r[4];
    if (!hw.drawDispatchCall(0x080034DD)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload 4 menu unit icon tiles `0..3` via `0x0802FC70` and palette slice `(read8([0x08002AE8]+4)<<5)+[0x08002AEC]` at `0x280` (`0x08002A9C`).
pub fn menuUploadUnitIconsAndPalAbi() callconv(.c) void {
    if (!abi.enter(0x08002A9C)) return;
    abi.fetches(7);
    abi.pushLr();
    const entries = [_]struct { ref: u32, ret: u32 }{
        .{ .ref = 0x08002AD8, .ret = 0x08002AA7 },
        .{ .ref = 0x08002ADC, .ret = 0x08002AAF },
        .{ .ref = 0x08002AE0, .ret = 0x08002AB7 },
        .{ .ref = 0x08002AE4, .ret = 0x08002ABF },
    };
    inline for (entries, 0..) |ent, idx| {
        if (idx > 0) abi.fetches(6);
        rt.r[0] = abi.read32(ent.ref);
        abi.setRegNz(&rt.r[1], @intCast(idx));
        if (!abi.call(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, ent.ret)) return;
    }

    abi.fetches(12);
    const pal_idx = abi.read8(abi.read32(0x08002AE8) +% 4);
    rt.r[0] = (@as(u32, pal_idx) << 5) +% abi.read32(0x08002AEC);
    abi.setRegNz(&rt.r[1], @as(u32, 0xA0) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08002AD3)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Upload selected menu faction palette and 4 menu UI palette banks `[0x08002B4C]` via `0x08011330` (`0x08002AF0`).
pub fn menuUploadFactionUiPalettesAbi() callconv(.c) void {
    if (!abi.enter(0x08002AF0)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const pal_idx = abi.read8(abi.read32(0x08002B44) +% 4);
    rt.r[0] = (@as(u32, pal_idx) << 5) +% abi.read32(0x08002B48);
    abi.setRegNz(&rt.r[1], @as(u32, 0xA0) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08002B07)) return;

    const base = abi.read32(0x08002B4C);
    const slots = [_]struct { off: u32, dst: u32, ret: u32 }{
        .{ .off = 0x00, .dst = @as(u32, 0xB8) << 2, .ret = 0x08002B15 },
        .{ .off = 0x20, .dst = @as(u32, 0xB0) << 2, .ret = 0x08002B23 },
        .{ .off = 0x40, .dst = @as(u32, 0xF0) << 2, .ret = 0x08002B31 },
        .{ .off = 0x60, .dst = @as(u32, 0xF8) << 2, .ret = 0x08002B3F },
    };
    inline for (slots) |s| {
        abi.fetches(9);
        rt.r[4] = base +% s.off;
        rt.r[0] = rt.r[4];
        abi.setRegNz(&rt.r[1], s.dst);
        abi.setRegNz(&rt.r[2], 0x20);
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, s.ret)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Dispatch 4 menu icon rows `0..3` via `0x08002EE0(idx, r0, r1)` (`0x08002EAC`).
pub fn menuDispatchFourIconRowsAbi() callconv(.c) void {
    if (!abi.enter(0x08002EAC)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a0 = rt.r[0];
    const a1 = rt.r[1];
    rt.r[4] = a0;
    rt.r[5] = a1;
    const rets = [_]u32{ 0x08002EBD, 0x08002EC7, 0x08002ED1, 0x08002EDB };
    inline for (rets, 0..) |ret_addr, i| {
        if (i > 0) abi.fetches(7);
        abi.setRegNz(&rt.r[0], @intCast(i));
        abi.copyRegFlags(&rt.r[1], a0);
        abi.copyRegFlags(&rt.r[2], a1);
        if (!abi.call(menuDrawIconRowEntryAbi, ret_addr)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA 3 menu icon blocks `0x80` bytes via `0x0800FFA8` and upload palette `[0x080035C8]` at `0x3A0` (`0x08003580`).
pub fn menuDmaThreeIconBlocksAbi() callconv(.c) void {
    if (!abi.enter(0x08003580)) return;
    abi.fetches(8);
    abi.pushLr();
    const pairs = [_]struct { src: u32, dst: u32, ret: u32 }{
        .{ .src = 0x080035B0, .dst = 0x080035B4, .ret = 0x0800358D },
        .{ .src = 0x080035B8, .dst = 0x080035BC, .ret = 0x08003597 },
        .{ .src = 0x080035C0, .dst = 0x080035C4, .ret = 0x080035A1 },
    };
    inline for (pairs, 0..) |p, idx| {
        if (idx > 0) abi.fetches(7);
        rt.r[0] = abi.read32(p.src);
        rt.r[1] = abi.read32(p.dst);
        abi.setRegNz(&rt.r[2], 0x80);
        if (!abi.call(dma.enqueueOrCopyVblank, p.ret)) return;
    }

    abi.fetches(8);
    rt.r[0] = abi.read32(0x080035C8);
    abi.setRegNz(&rt.r[1], @as(u32, 0xE8) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x080035AD)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Configure menu PPU display/window/blend registers after `0x080104B0` (`0x0800378C`).
pub fn menuConfigPpuWindowBlendAbi() callconv(.c) void {
    if (!abi.enter(0x0800378C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x08003793)) return;

    abi.fetches(58);
    const disp = abi.read32(0x08003804);
    const mask_fe: u8 = @truncate(0 -% @as(u32, 2));
    abi.write8(disp, ((abi.read8(disp) | 0xC0) & mask_fe) | 0x1E);
    const mask_lo: u8 = @truncate((((0 -% @as(u32, 3)) -% 2) -% 4) -% 8);
    abi.write8(disp +% 1, abi.read8(disp +% 1) & mask_fe & mask_lo);
    abi.write16(abi.read32(0x08003808), 0);
    abi.write16(abi.read32(0x0800380C), 0x10);
    abi.write16(abi.read32(0x08003810), 0);
    const win = abi.read32(0x08003814);
    const w_mask: u8 = @truncate((0 -% @as(u32, 0x21)) & (0 -% @as(u32, 0x41)));
    abi.write8(win +% 1, abi.read8(win +% 1) & w_mask);
    abi.write8(abi.read32(0x08003818), 0);
    abi.write8(abi.read32(0x0800381C), 0);
    abi.write8(abi.read32(0x08003820), 0xA0);
    abi.write8(abi.read32(0x08003824), 0xA0);
    abi.popReturn();
}

/// Configure display blend/window registers and screen offsets `(x0, x1, y0, y1)` (`0x08003828`).
pub fn menuConfigBlendOffsetsAbi() callconv(.c) void {
    if (!abi.enter(0x08003828)) return;
    abi.fetches(14);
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
    abi.write32(rt.r[13], rt.r[10]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[9]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);
    rt.r[13] -%= 8;

    rt.r[10] = rt.r[0];
    rt.r[7] = rt.r[1];
    abi.write32(rt.r[13] +% 0x0, rt.r[2]);
    abi.write32(rt.r[13] +% 0x4, rt.r[3]);
    if (!abi.call(hw.clearWindowShadows, 0x08003841)) return;

    abi.fetches(87);
    const dispcnt = abi.read32(0x080038EC);
    abi.write8(dispcnt +% 0, @truncate(((0xC0 | @as(u32, abi.read8(dispcnt))) & ~@as(u32, 6)) | 0x18));
    abi.write8(dispcnt +% 1, @truncate(@as(u32, abi.read8(dispcnt +% 1)) | 0x1E));
    abi.write16(abi.read32(0x080038F0), 0);
    abi.write16(abi.read32(0x080038F4), 0x10);
    abi.write16(abi.read32(0x080038F8), 0);
    const win_ctrl = abi.read32(0x080038FC);
    abi.write8(win_ctrl +% 1, @truncate(@as(u32, abi.read8(win_ctrl +% 1)) | 0x20));
    abi.write8(abi.read32(0x08003900), @truncate(rt.r[10]));
    abi.write8(abi.read32(0x08003904), @truncate(rt.r[7]));
    abi.write8(abi.read32(0x08003908), abi.read8(rt.r[13] +% 0x0));
    abi.write8(abi.read32(0x0800390C), abi.read8(rt.r[13] +% 0x4));
    const winin = abi.read32(0x08003910);
    abi.write8(winin, @truncate(@as(u32, abi.read8(winin)) | 0x3F));
    const winout = abi.read32(0x08003914);
    abi.write16(winout, 0);
    abi.write8(winout, @truncate((1 | @as(u32, abi.read8(winout)) | 0x1E) & ~@as(u32, 0x20)));

    rt.r[13] +%= 8;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Transfer three 0x80-word backdrop strips and 0x20 tileset words at tile offset `0x3A0` (`0x080034F0`).
pub fn menuUploadBackdropAndTilesAbi() callconv(.c) void {
    if (!abi.enter(0x080034F0)) return;
    abi.fetches(8);
    abi.pushLr();
    const pairs = [_]struct { src_pool: u32, dst_pool: u32, ret: u32 }{
        .{ .src_pool = 0x08003520, .dst_pool = 0x08003524, .ret = 0x080034FD },
        .{ .src_pool = 0x08003528, .dst_pool = 0x0800352C, .ret = 0x08003507 },
        .{ .src_pool = 0x08003530, .dst_pool = 0x08003534, .ret = 0x08003511 },
    };
    inline for (pairs, 0..) |p, idx| {
        if (idx == 1) abi.fetches(5);
        if (idx == 2) abi.fetches(7);
        rt.r[0] = abi.read32(p.src_pool);
        rt.r[1] = abi.read32(p.dst_pool);
        rt.r[2] = 0x80;
        rt.updateNz(0x80);
        if (idx == 1) abi.fetches(4);
        if (!abi.call(dma.enqueueOrCopyVblank, p.ret)) return;
    }
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08003538);
    rt.r[1] = 0xE8 << 2;
    rt.r[2] = 0x20;
    rt.updateNz(0x20);
    if (!dma.copyPaletteCall(0x0800351D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw 3 menu title OAM strips at `(0x18, 0x420/0x430/0x440)` with attr `0xD000` (`0x0800353C`).
pub fn menuDrawTitleOamStripsAAbi() callconv(.c) void {
    if (!abi.enter(0x0800353C)) return;
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(4);
    const items = [_]struct { y: u32, pool: u32, ret: u32 }{
        .{ .y = 0x84 << 3, .pool = 0x08003574, .ret = 0x08003551 },
        .{ .y = 0x86 << 3, .pool = 0x08003578, .ret = 0x0800355F },
        .{ .y = 0x88 << 3, .pool = 0x0800357C, .ret = 0x0800356D },
    };
    rt.r[4] = 0xD0 << 8;
    inline for (items) |it| {
        abi.fetches(9);
        rt.r[0] = 0x18;
        rt.r[1] = it.y;
        rt.r[2] = abi.read32(it.pool);
        rt.r[3] = 0xD0 << 8;
        rt.updateNz(0x18);
        if (!abi.call(hw.callIwramHandler6725Abi, it.ret)) return;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

const ScreenUiAccumCfg = struct {
    ptr_pool: u32,
    init_sum: u32,
    save_r9_zero: bool,
    pal_index_pool: u32,
    pal_base_pool: u32,
    pal_use_r5: bool,
    rets: [12]u32,
    ret_dma0: u32,
    ret_dma1: u32,
};

pub fn runUiMetricAccumAndPalDma(comptime cfg: ScreenUiAccumCfg) bool {
    const slot_ids = [_]u32{ 0x00, 0x01, 0x02, 0x03, 0x62, 0x63, 0x64, 0x65, 0x68, 0x67, 0x45 };
    const ptr_holder = abi.read32(cfg.ptr_pool);
    const base_obj = abi.read32(ptr_holder);
    if (cfg.save_r9_zero) rt.r[9] = 0;
    abi.write16(base_obj +% 0x28, @truncate(cfg.init_sum));
    rt.r[0] = cfg.init_sum;
    rt.r[1] = 0;
    rt.updateNz(0);
    if (!abi.call(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, cfg.rets[0])) return false;

    inline for (slot_ids, 0..) |_, i| {
        const is_last = (i == slot_ids.len - 1);
        abi.fetches(if (is_last) (if (cfg.save_r9_zero) 15 else 18) else 10);
        const obj = abi.read32(ptr_holder);
        const total = rt.r[0] +% abi.read16(obj +% 0x28);
        abi.write16(obj +% 0x28, @truncate(total));
        if (!is_last) {
            rt.r[0] = total & 0xFFFF;
            rt.r[1] = slot_ids[i + 1];
            rt.updateNz(rt.r[1]);
            if (!abi.call(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, cfg.rets[i + 1])) return false;
        }
    }

    const idx_tbl = abi.read32(cfg.pal_index_pool);
    const vram_base = abi.read32(cfg.pal_base_pool);
    if (!cfg.pal_use_r5) rt.r[4] = vram_base;
    const off0: u32 = @as(u32, abi.read8(idx_tbl +% (0xD3 << 2))) << 5;
    rt.r[0] = off0 +% vram_base;
    rt.r[1] = (0xD3 << 2) -% 0xCC;
    if (!cfg.save_r9_zero) abi.fetches(0);
    if (cfg.save_r9_zero) abi.fetches(5);
    rt.r[2] = 0x80;
    rt.updateNz(0x80);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, cfg.ret_dma0)) return false;

    abi.fetches(10);
    const off1: u32 = @as(u32, abi.read8(idx_tbl +% 4)) << 5;
    rt.r[0] = off1 +% vram_base;
    rt.r[1] = 0xC0 << 2;
    rt.r[2] = 0x20;
    rt.updateNz(0x20);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, cfg.ret_dma1)) return false;
    return true;
}

pub fn resetScreenTileLayers(rets: [7]u32) bool {
    const clears = [_]fn () callconv(.c) void{
        proc.winBoxStyleInitAAbi,
        proc.winBoxStyleInitBAbi,
        proc.winBoxStyleInitCAbi,
        proc.bg0OffsetShadowSetAbi,
        proc.bg1OffsetShadowSetAbi,
        proc.bg2OffsetShadowSetAbi,
        proc.bg3OffsetShadowSetAbi,
    };
    inline for (clears, 0..) |fn_ptr, i| {
        if (i > 0) abi.fetches(4);
        if (!abi.call(fn_ptr, rets[i])) return false;
    }
    return true;
}

/// Shared credits / ending screen setup (`0x0806EC18` and `0x08076AA4`).
pub fn initCreditsOrEndingScreen(comptime is_ending: bool) void {
    abi.fetches(if (is_ending) @as(u32, 9) else 10);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    if (!is_ending) abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 4;

    const pools = if (is_ending) .{
        .c0 = 0x08076CCC,
        .c1 = 0x08076CD0,
        .c2 = 0x08076CD4,
        .disp = 0x08076CD8,
        .bg0 = 0x08076CDC,
        .bg1 = 0x08076CE0,
        .zeros = .{ 0x08076CE4, 0x08076CE8, 0x08076CEC, 0x08076CF0, 0x08076CF4, 0x08076CF8 },
        .state = 0x08076CFC,
        .dma_dst0 = 0x08076D00,
        .dma_src0 = 0x08076D04,
        .pal0 = 0x08076D08,
        .pal1 = 0x08076D0C,
        .map_base = 0x08076D10,
        .map0 = 0x08076D14,
        .map_buf = 0x08076D18,
        .map1 = 0x08076D1C,
        .metrics = 0x08076D20,
        .idx = 0x08076D24,
        .vram = 0x08076D28,
        .rets_pre = .{ 0x08076AB3, 0x08076AB9, 0x08076ABF },
        .rets_clr = .{ 0x08076B0F, 0x08076B13, 0x08076B17, 0x08076B1B, 0x08076B1F, 0x08076B23, 0x08076B27 },
        .ret_st0 = 0x08076B4B,
        .ret_lz = 0x08076B59,
        .ret_46e00 = 0x08076B75,
        .ret_43c64 = 0x08076B7D,
        .ret_pal0 = 0x08076B87,
        .ret_pal1 = 0x08076B91,
        .ret_map0 = 0x08076BA3,
        .ret_map1 = 0x08076BB1,
        .ret_6cb34 = 0x08076BB7,
        .ret_sub = 0x08076BBB,
        .rets_acc = .{ 0x08076BCB, 0x08076BDB, 0x08076BEB, 0x08076BFB, 0x08076C0B, 0x08076C1B, 0x08076C2B, 0x08076C3B, 0x08076C4B, 0x08076C5B, 0x08076C6B, 0 },
        .ret_dma0 = 0x08076C8B,
        .ret_dma1 = 0x08076C9B,
    } else .{
        .c0 = 0x0806EE54,
        .c1 = 0x0806EE58,
        .c2 = 0x0806EE5C,
        .disp = 0x0806EE60,
        .bg0 = 0x0806EE64,
        .bg1 = 0x0806EE68,
        .zeros = .{ 0x0806EE6C, 0x0806EE70, 0x0806EE74, 0x0806EE78, 0x0806EE7C, 0x0806EE80 },
        .state = 0x0806EE84,
        .dma_dst0 = 0x0806EE88,
        .dma_src0 = 0x0806EE8C,
        .pal0 = 0x0806EE90,
        .pal1 = 0x0806EE94,
        .map_base = 0x0806EE98,
        .map0 = 0x0806EE9C,
        .map_buf = 0x0806EEA0,
        .map1 = 0x0806EEA4,
        .metrics = 0x0806EEAC,
        .idx = 0x0806EEB0,
        .vram = 0x0806EEB4,
        .rets_pre = .{ 0x0806EC29, 0x0806EC2F, 0x0806EC35 },
        .rets_clr = .{ 0x0806EC89, 0x0806EC8D, 0x0806EC91, 0x0806EC95, 0x0806EC99, 0x0806EC9D, 0x0806ECA1 },
        .ret_st0 = 0x0806ECC5,
        .ret_lz = 0x0806ECD3,
        .ret_46e00 = 0x0806ECEF,
        .ret_43c64 = 0x0806ECF7,
        .ret_pal0 = 0x0806ED01,
        .ret_pal1 = 0x0806ED0B,
        .ret_map0 = 0x0806ED1D,
        .ret_map1 = 0x0806ED2B,
        .ret_6cb34 = 0x0806ED31,
        .ret_sub = 0x0806ED35,
        .rets_acc = .{ 0x0806ED51, 0x0806ED61, 0x0806ED71, 0x0806ED81, 0x0806ED91, 0x0806EDA1, 0x0806EDB1, 0x0806EDC1, 0x0806EDD1, 0x0806EDE1, 0x0806EDF1, 0 },
        .ret_dma0 = 0x0806EE11,
        .ret_dma1 = 0x0806EE21,
    };

    rt.r[0] = abi.read32(pools.c0);
    if (!abi.call(state.loop.setVBlankCallback, pools.rets_pre[0])) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(pools.c1);
    if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, pools.rets_pre[1])) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(pools.c2);
    if (!abi.call(proc.fadeBgResetAndStartAbi, pools.rets_pre[2])) return;

    if (!is_ending) {
        abi.fetches(4);
        if (!abi.call(proc.fadeChannelInitAbi, 0x0806EC39)) return;
    }

    abi.fetches(42);
    const disp = abi.read32(pools.disp);
    abi.write8(disp +% 0, (abi.read8(disp +% 0) & 0x20) | 0x42);
    abi.write8(disp +% 1, (abi.read8(disp +% 1) | 0x1D) & 0xFD);
    abi.write16(abi.read32(pools.bg0), 0x000F);
    abi.write16(abi.read32(pools.bg1), 0x0006);
    if (!resetScreenTileLayers(pools.rets_clr)) return;

    abi.fetches(20);
    inline for (pools.zeros) |zpool| {
        abi.write16(abi.read32(zpool), 0);
    }
    const ui_state = abi.read32(pools.state);
    rt.r[0] = ui_state;
    if (!abi.call(link.linkFxIrqHookStateResetAbi, pools.ret_st0)) return;

    abi.fetches(9);
    const dec_size = rt.r[0];
    const work_buf: u32 = 0x80 << 18;
    rt.r[0] = ui_state;
    rt.r[1] = work_buf;
    if (!abi.call(bios.lz77UnCompWramAbi, pools.ret_lz)) return;

    abi.fetches(16);
    const dma_blk = abi.read32(pools.dma_dst0);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, abi.read32(pools.dma_src0));
    const sx = @as(i32, @bitCast(dec_size));
    const dma_ctrl = ((@as(u32, @bitCast(sx >> 1))) +% 0) | (0x80 << 24);
    const exact_ctrl = @as(u32, @bitCast(@divTrunc(sx, 2))) | (0x80 << 24);
    _ = dma_ctrl;
    abi.write32(dma_blk +% 8, exact_ctrl);
    rt.r[0] = abi.read32(dma_blk +% 8);
    if (!abi.call(ui.legacy_wrap_2.func_08046E00, pools.ret_46e00)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(ui.legacy_wrap_2.func_08043C64, pools.ret_43c64)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(pools.pal0);
    rt.r[1] = 0x60;
    rt.r[2] = 0x20;
    rt.updateNz(0x20);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, pools.ret_pal0)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(pools.pal1);
    rt.r[1] = 0x20;
    rt.r[2] = 0x20;
    rt.updateNz(0x20);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, pools.ret_pal1)) return;

    abi.fetches(11);
    const map_base = abi.read32(pools.map_base);
    const map_buf = abi.read32(pools.map_buf);
    abi.write32(rt.r[13], map_buf);
    rt.r[0] = map_base;
    rt.r[1] = abi.read32(pools.map0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 1);
    if (!abi.call(proc.fadeWindowRangeConfigAbi, pools.ret_map0)) return;

    abi.fetches(9);
    abi.write32(rt.r[13], map_buf);
    rt.r[0] = map_base;
    rt.r[1] = abi.read32(pools.map1);
    abi.setRegNz(&rt.r[2], 1);
    abi.setRegNz(&rt.r[3], 0x10);
    if (!abi.call(proc.fadeWindowRangeConfigAbi, pools.ret_map1)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0xE);
    if (!abi.call(hw.uploadObjPaletteBankAbi, pools.ret_6cb34)) return;

    abi.fetches(4);
    if (is_ending) {
        if (!abi.call(ui.legacy_wrap_2.func_08076944, pools.ret_sub)) return;
        abi.fetches(10);
    } else {
        if (!abi.call(ui.text.textResolveCoMetaLinkSlotAbi, pools.ret_sub)) return;
        abi.fetches(6);
        rt.r[0] = abi.read32(0x0806EEA8);
        abi.setRegNz(&rt.r[1], 3);
        if (!proc.spawnProcCall(0x0806ED3D)) return;
        abi.fetches(12);
    }

    if (!runUiMetricAccumAndPalDma(.{
        .ptr_pool = pools.metrics,
        .init_sum = 0x84 << 2,
        .save_r9_zero = !is_ending,
        .pal_index_pool = pools.idx,
        .pal_base_pool = pools.vram,
        .pal_use_r5 = !is_ending,
        .rets = pools.rets_acc,
        .ret_dma0 = pools.ret_dma0,
        .ret_dma1 = pools.ret_dma1,
    })) return;

    if (is_ending) {
        abi.fetches(4);
        if (!abi.call(ui.legacy_wrap_2.func_08076914, 0x08076C9F)) return;
        abi.fetches(4);
        if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x08076CA3)) return;
        abi.fetches(8);
        rt.r[0] = 7;
        rt.r[1] = 0xF0 << 1;
        rt.r[2] = 0xF;
        rt.updateNz(0xF);
        if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x08076CAF)) return;
        abi.fetches(4);
        if (!abi.call(ui.legacy_wrap_2.func_08076778, 0x08076CB3)) return;
        abi.fetches(4);
        if (!abi.call(ui.legacy_wrap_2.func_080762A0, 0x08076CB7)) return;
        abi.fetches(12);
        abi.write8(abi.read32(abi.read32(pools.metrics)) +% 0x34, 0);
    } else {
        abi.fetches(13);
        abi.write8(abi.read32(abi.read32(pools.metrics)) +% 0x34, 0);
        const timer_ptr = abi.read32(0x0806EEB8);
        abi.write16(abi.read32(timer_ptr) +% 4, 0x80 << 2);
        if (!abi.call(ui.text.textUploadCoPortraitTagsAAbi, 0x0806EE37)) return;
        abi.fetches(16);
        abi.write8(abi.read32(abi.read32(pools.metrics)) +% 0x34, 1);
        rt.r[1] = 0;
        abi.write16(abi.read32(timer_ptr) +% 4, 0);
    }

    rt.r[13] +%= 4;
    rt.r[3] = abi.popReg();
    rt.r[8] = rt.r[3];
    if (!is_ending) rt.r[9] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    _ = saved_r9;
    _ = saved_r8;
    abi.popReturn();
}

pub fn menuUploadBackdropTailAbi() callconv(.c) void {
    if (!abi.enter(0x08003502)) return;
    abi.fetches(4);
    if (!dma.enqueueOrCopyAbiCall(0x08003507)) return;
    abi.fetches(7);
    rt.r[0] = abi.read32(0x08003530);
    rt.r[1] = abi.read32(0x08003534);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!dma.enqueueOrCopyAbiCall(0x08003511)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08003538);
    abi.setRegNz(&rt.r[1], 0xE8);
    abi.setRegNz(&rt.r[1], rt.r[1] << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0800351D)) return;
    abi.fetches(4);
    legacy_clusters.popReturnTo(0);
}

pub fn menuDrawTitleOamStripsBAbi() callconv(.c) void {
    if (!abi.enter(0x08003542)) return;
    abi.fetches(9);
    rt.r[2] = abi.read32(0x08003574);
    abi.setRegNz(&rt.r[4], 0xD0);
    abi.setRegNz(&rt.r[4], rt.r[4] << 8);
    abi.setRegNz(&rt.r[0], 0x18);
    abi.copyRegFlags(&rt.r[3], rt.r[4]);
    if (!hw.drawDispatchCall(0x08003551)) return;
    abi.fetches(9);
    abi.setRegNz(&rt.r[1], 0x86);
    abi.setRegNz(&rt.r[1], rt.r[1] << 3);
    rt.r[2] = abi.read32(0x08003578);
    abi.setRegNz(&rt.r[0], 0x18);
    abi.copyRegFlags(&rt.r[3], rt.r[4]);
    if (!hw.drawDispatchCall(0x0800355F)) return;
    abi.fetches(9);
    abi.setRegNz(&rt.r[1], 0x88);
    abi.setRegNz(&rt.r[1], rt.r[1] << 3);
    rt.r[2] = abi.read32(0x0800357C);
    abi.setRegNz(&rt.r[0], 0x18);
    abi.copyRegFlags(&rt.r[3], rt.r[4]);
    if (!hw.drawDispatchCall(0x0800356D)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    legacy_clusters.popReturnTo(0);
}

pub fn menuBootFlagZeroAbi() callconv(.c) void {
    if (!abi.enter(0x080002E0)) return;
    abi.fetches(3);
    rt.recompReturn(rt.r[14]); return;
}

pub fn menuBootFlagOneAbi() callconv(.c) void {
    if (!abi.enter(0x080002E4)) return;
    abi.fetches(7);
    rt.r[0] = abi.read32(0x080002F0);
    rt.r[1] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn menuBootNoopReturnBAbi() callconv(.c) void {
    if (!abi.enter(0x08000406)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuBackdropCopyModeBAbi() callconv(.c) void {
    if (!abi.enter(0x08000908)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0800092C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            if (!abi.call(menuBackdropDmaUpdateAbi, 0x0800091D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuBackdropCopyModeCAbi() callconv(.c) void {
    if (!abi.enter(0x08000930)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            if (!abi.call(map.render.mapRenderCursorStateSyncAbi, 0x0800093D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(menuBackdropDmaUpdateAbi, 0x08000941)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDmaCopyBlockAAbi() callconv(.c) void {
    if (!abi.enter(0x080009FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08000A14);
            abi.setRegNz(&rt.r[2], 0x8C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!dma.enqueueOrCopyAbiCall(0x08000A07)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDmaCopyBlockBAbi() callconv(.c) void {
    if (!abi.enter(0x08000A02)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!dma.enqueueOrCopyAbiCall(0x08000A07)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuStateResetHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08000D34)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        3 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuTileGridTailCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08000DF6)) return;
    abi.fetches(5);
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
    legacy_clusters.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
}

pub fn menuTileRowHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08001170)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[0] << 7);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn menuTextScratchResetAbi() callconv(.c) void {
    if (!abi.enter(0x08001904)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0800190C);
            abi.setRegNz(&rt.r[0], 0xE);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuCursorFlagsClearAbi() callconv(.c) void {
    if (!abi.enter(0x0800198C)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08001998);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
    abi.setRegNz(&rt.r[1], 0xA);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn menuCursorFlagsSetAbi() callconv(.c) void {
    if (!abi.enter(0x0800199C)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x080019A8);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn menuResourceResolveStubAbi() callconv(.c) void {
    if (!abi.enter(0x08002E64)) return;
    abi.fetches(17);
    rt.r[2] = abi.read32(0x08002E84);
    rt.r[0] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x73, true);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x75, true);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn menuClearFrameCounterAbi() callconv(.c) void {
    if (!abi.enter(0x08003434)) return;
    abi.fetches(6);
    rt.r[10] = rt.r[5];
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
    legacy_clusters.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
}

pub fn menuInitPromptCoordsAbi() callconv(.c) void {
    if (!abi.enter(0x080036F0)) return;
    abi.fetches(9);
    rt.r[0] = abi.read32(0x08003700);
    rt.r[1] = abi.read32(rt.r[0] +% 0x0);
    rt.r[0] = abi.read32(0x08003704);
    rt.r[2] = abi.read16(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn menuClearProcSlotFlagBit1Abi() callconv(.c) void {
    if (!abi.enter(0x08003742)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x08003760);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(proc.procSlotFlagsClearBit1Abi, 0x08003753)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuMapSelectConfirmAAbi() callconv(.c) void {
    if (!abi.enter(0x0800070C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08000713)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08000744);
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(crt.setMainLoopMode, 0x08000795)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(sound.playSignedSfxAbi, 0x080007A7)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            if (!sound.playSfxCall(rt.asrConst(rt.r[0], 16), 0x080007BB)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08000814);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x11);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.write8(rt.r[3] +% 0x11, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800081C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000818);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        16 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000820);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08000824);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000828);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(crt.setMainLoopMode, 0x08000813)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            continue :blk 16;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(crt.setMainLoopMode, 0x08000859)) return;
            continue :blk 28;
        },
        26 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 25;
        },
        27 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 16;
        },
        28 => {
            abi.fetches(3);
            continue :blk 16;
        },
        else => unreachable,
    }
}

pub fn menuMapSelectConfirmBAbi() callconv(.c) void {
    if (!abi.enter(0x08000714)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(crt.setMainLoopMode, 0x08000795)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(sound.playSignedSfxAbi, 0x080007A7)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            if (!sound.playSfxCall(rt.asrConst(rt.r[0], 16), 0x080007BB)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08000814);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x11);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.write8(rt.r[3] +% 0x11, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800081C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000818);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        14 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000820);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08000824);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000828);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(crt.setMainLoopMode, 0x08000813)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            continue :blk 14;
        },
        21 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(crt.setMainLoopMode, 0x08000859)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 23;
        },
        25 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 14;
        },
        26 => {
            abi.fetches(3);
            continue :blk 14;
        },
        else => unreachable,
    }
}

pub fn menuMapSelectConfirmCAbi() callconv(.c) void {
    if (!abi.enter(0x08000742)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000764);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(setup.menuCacheModeFactionValuesAbi, 0x0800075F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(menuSyncMapCursorStateAbi, 0x08000763)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 6;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(crt.setMainLoopMode, 0x08000795)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(sound.playSignedSfxAbi, 0x080007A7)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            if (!sound.playSfxCall(rt.asrConst(rt.r[0], 16), 0x080007BB)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08000814);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x11);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.write8(rt.r[3] +% 0x11, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800081C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000818);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        18 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000820);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08000824);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000828);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(crt.setMainLoopMode, 0x08000813)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(3);
            continue :blk 18;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 27;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(crt.setMainLoopMode, 0x08000859)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 27;
        },
        29 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 18;
        },
        30 => {
            abi.fetches(3);
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn menuBackdropDmaUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08000948)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x0800099C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(menuStateBufferInitAbi, 0x0800095F)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 6));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(menuStateBufferInitAbi, 0x080009B7)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x3, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xE, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(setup.menuVersusIndirectStepAbi, 0x0800097D)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x13, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(setup.menuVersusIndirectStepAbi, 0x080009D5)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[2], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[2], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[0], 0x6, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080009A0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[3] +% 0x2A, @truncate(rt.r[2]));
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[0], 0x5, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08000A0C);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[0]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08000A10);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08000A14);
            abi.setRegNz(&rt.r[2], 0x8C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            if (!dma.enqueueOrCopyAbiCall(0x08000A07)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuCursorBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08000C78)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08000C9C);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08000D24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 4);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[1] = abi.read32(0x08000D28);
            rt.r[2] = abi.read32(0x08000D2C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.r[5] = abi.read16(rt.r[7] +% 0x2);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08000D30);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.r[0] = rt.r[8];
            continue :blk 5;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x6A);
            rt.r[8] = rt.r[3];
            continue :blk 4;
        },
        10 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08000D30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[5] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.write16(rt.r[7] +% 0x2, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x6A);
            rt.r[8] = rt.r[2];
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn menuTileTableEntryStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08001304)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[3] = abi.read32(0x08001330);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x62, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08001364);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(0x08001368);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x0800136C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[0], 0x8B, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08001370);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080015A4 => continue :blk 11,
                0x080015E4 => { continue :blk 6; },
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            continue :blk 18;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            continue :blk 18;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x21, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(menuTileGridDispatchCoreAbi, 0x080015BF)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            continue :blk 18;
        },
        23 => {
            abi.fetches(3);
            continue :blk 17;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 22;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn menuTileTableEntryStepCAbi() callconv(.c) void {
    if (!abi.enter(0x08001604)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[4] = abi.read32(0x08001630);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x62, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08001660);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[6] = abi.read32(0x08001664);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[2] = abi.read32(0x08001668);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[0], 0x8B, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800166C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080018A0 => continue :blk 7,
                0x080018C8 => { continue :blk 6; },
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            continue :blk 18;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            continue :blk 19;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        20 => {
            abi.fetches(3);
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn menuDrawDigitsAndPanelCAbi() callconv(.c) void {
    if (!abi.enter(0x08002006)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x0800201D)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[1], 0x50);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(19);
            rt.r[4] = abi.read32(0x080020B8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 20));
            rt.r[2] = abi.read32(0x080020BC);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(0x080020C0);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x0800208F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[3] = rt.sext8(abi.read8(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020AD)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020E5)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuPanelDmaDrawCAbi() callconv(.c) void {
    if (!abi.enter(0x08002532)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read32(0x08002578);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0800257C);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x08002580);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08002551)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08002584);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08002588);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0800256F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x8);
            rt.r[9] +%= rt.r[7];
            rt.r[1] = abi.read32(0x08002614);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002648);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[3], rt.r[0] << 12);
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xE0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08002657)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuPanelDmaDrawDAbi() callconv(.c) void {
    if (!abi.enter(0x08002664)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(menuIndirectDispatchAAbi, 0x08002673)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x080026D0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08002688);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x080026D4);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x080026D8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 5);
            rt.r[2] = abi.read32(0x080026DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x080026AF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x080026E0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[4]);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08002700);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080026FB)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuPanelDmaDrawEAbi() callconv(.c) void {
    if (!abi.enter(0x08002704)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[4], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read32(0x080027B8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            continue :blk 13;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 13;
        },
        9 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08002730);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 5);
            rt.r[0] = abi.read32(0x08002734);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08002748);
            continue :blk 14;
        },
        11 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08002764);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 5);
            rt.r[0] = abi.read32(0x08002768);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            continue :blk 15;
        },
        12 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x080027AC);
            continue :blk 15;
        },
        13 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080027D8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080027D3)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0800274C);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x08002745)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x080027B0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x080027B4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x08002785)) return;
            continue :blk 1;
        },
        16 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        17 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuPanelSpawnAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08002960)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[4] = abi.read32(0x080029C0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08002A94);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080029C4);
            rt.r[2] = abi.read32(0x080029C8);
            abi.setRegNz(&rt.r[0], 0x78);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08002985)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08002A98);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[8] +%= rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0xE0);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[8] +%= rt.r[1];
            rt.cpuSub(&rt.r[7], rt.r[7], 0x8, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[7], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[9] +%= rt.r[0];
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[7], rt.r[0], 0x5, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080029CC);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[2] = abi.read32(rt.r[6] +% 0x10);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x21, true);
            rt.r[3] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x20);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(menuPanelDmaDrawEAbi, 0x08002A39)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(9);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(setup.menuReleaseSlotHandleAbi, 0x080029D5)) return;
            continue :blk 1;
        },
        17 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.r[2] = abi.read32(rt.r[6] +% 0x10);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.r[3] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x10);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            if (!abi.call(menuPanelDmaDrawBAbi, 0x08002A6F)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(setup.menuSpawnSlotRecordHandleAbi, 0x080029BD)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuEnqueueBackdropDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08002BE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x08002C68);
            rt.r[1] = abi.read32(0x08002C6C);
            abi.setRegNz(&rt.r[2], 0x8C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            if (!dma.enqueueOrCopyAbiCall(0x08002BEF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08002C70);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[2] = abi.read32(0x08002C74);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08002C7C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08002C0B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08002C78);
            continue :blk 2;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08002C80);
            rt.r[1] = abi.read32(0x08002C84);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.enqueueOrCopyAbiCall(0x08002C19)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002C88);
            rt.r[1] = abi.read32(0x08002C8C);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x08002C23)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002C90);
            rt.r[1] = abi.read32(0x08002C94);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.enqueueOrCopyAbiCall(0x08002C2D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002C98);
            rt.r[1] = abi.read32(0x08002C9C);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08002C37)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002CA0);
            rt.r[1] = abi.read32(0x08002CA4);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.enqueueOrCopyAbiCall(0x08002C41)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002CA8);
            rt.r[1] = abi.read32(0x08002CAC);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.enqueueOrCopyAbiCall(0x08002C4B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002CB0);
            rt.r[1] = abi.read32(0x08002CB4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.enqueueOrCopyAbiCall(0x08002C55)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08002CB8);
            rt.r[1] = abi.read32(0x08002CBC);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x08002C61)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawStatsDigitsPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08002D04)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x38;
            rt.r[1] = abi.read32(0x08002DD8);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x28);
            if (!abi.call(crt.cMemcpy, 0x08002D1B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08002DDC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[2] = abi.read32(0x08002DE0);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x08002D37)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x13);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[1], 0x4C);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x19, true);
            abi.write32(rt.r[13] +% 0x2C, rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[9] = rt.r[1];
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[5] = abi.read16(rt.r[7] +% 0x0);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8, true);
            rt.r[0] = abi.read32(0x08002DE4);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapMinimapBoundsCheckAbi, 0x08002D7B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] >> 16);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x08002D87)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.r[0] = abi.read32(0x08002DE4);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[1] = abi.read32(0x08002DE8);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.write32(rt.r[13] +% 0x34, rt.r[2]);
            if (!abi.call(menuTextScratchResetAbi, 0x08002D9F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 28);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x34);
            if (!hw.drawDispatchCall(0x08002DB1)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[8] +%= rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x28, rt.r[1]);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x2C);
            rt.r[2] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.r[13] +%= 0x38;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawTrigBadgeBAbi() callconv(.c) void {
    if (!abi.enter(0x08003302)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x08003309)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.sinDegCall(0x0800331F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x08003335)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.cosDegCall(0x08003349)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x0800335D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08003373)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = rt.r[13];
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x080033C8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[13];
            rt.r[1] +%= rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.r[2] +%= rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            if (!hw.drawDispatchCall(0x080033B5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[13] +%= 0x3C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuBuildRandomMapGridAbi() callconv(.c) void {
    if (!abi.enter(0x08003938)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            if (!abi.call(unit.records.clearAllUnitSlots, 0x0800393F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08003990);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[0] +% 0x13, @truncate(rt.r[2]));
            rt.r[3] = abi.read32(0x08003994);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.r[3] = abi.read32(0x08003998);
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[4]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0800399C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(menuMapGenCopyAndBorderAbi, 0x08003989)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(menuMapTileOverlayWrapAbi, 0x0800398D)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(menuMapGenTerrainPassAAbi, 0x080039CD)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(menuMapGenTerrainPassBAbi, 0x080039B5)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(math.advanceRngAbi, 0x080039BF)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(menuMapTileOverlayWrapAbi, 0x080039D1)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x080039DF)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(menuMapTileOverlayWrapAbi, 0x080039B9)) return;
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!abi.call(bios.modAbi, 0x080039C5)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(3);
            continue :blk 13;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapColStepAbi, 0x080039E3)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            continue :blk 13;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1D, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 8;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapStateInitAbi, 0x080039E7)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(menuMapGenTerrainPassBAbi, 0x080039D7)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080039F4);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x12, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(menuMapTileOverlayWrapAbi, 0x080039DB)) return;
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn menuMapTileOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x08003B6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapTileOverlayChainBAbi, 0x08003C69)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[4]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08003BE0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08003BE4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[3] = abi.read32(0x08003BE8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08003C54);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[3] = abi.read32(0x08003C58);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x08003C5C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08003C54);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(setup.menuTileGridCommitWriteAbi, 0x08003BB7)) return;
            continue :blk 11;
        },
        16 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08003BE0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08003BE4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08003BE8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(setup.menuTileGridCommitWriteAbi, 0x08003C21)) return;
            continue :blk 13;
        },
        19 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[3] = abi.read32(0x08003C58);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read32(0x08003C5C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            continue :blk 24;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(setup.menuTileGridCommitWriteAbi, 0x08003C53)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn menuMapMinimapBorderStepAbi() callconv(.c) void {
    if (!abi.enter(0x08003CD4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x1D, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x13, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1D);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x13);
            continue :blk 4;
        },
        4 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x08003D20);
            rt.r[9] = rt.r[0];
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.r[10] = rt.r[1];
            rt.r[2] = abi.read32(0x08003D24);
            rt.r[8] = rt.r[2];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read32(0x08003D28);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuSub(null, rt.r[4], 0x20, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x20, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[7] = abi.read32(0x08003D58);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x2A, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(0x08003D44);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 9;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x87, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(setup.menuTileGridOverlayRenderAbi, 0x08003D9D)) return;
            continue :blk 9;
        },
        14 => {
            abi.fetches(3);
            continue :blk 9;
        },
        15 => {
            abi.fetches(10);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(0x08003D90);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] +%= rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(map.render.mapMinimapBorderAndTilesDrawAbi, 0x08003D8F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn menuMapMinimapBorderWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08003DAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[3];
            rt.r[0] = abi.read32(rt.r[13] +% 0x28);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 1));
            rt.cpuSub(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[7] = rt.r[9];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 1;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 1));
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(&rt.r[5], rt.r[2], rt.r[0], true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(rt.r[13] +% 0x4);
            rt.r[0] = abi.read32(0x08003E54);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[9], true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[10];
            if (!abi.call(menuMapMinimapBorderStepAbi, 0x08003E05)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read32(0x08003E54);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[10];
            if (!abi.call(menuMapMinimapBorderStepAbi, 0x08003E21)) return;
            continue :blk 16;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        19 => {
            abi.fetches(3);
            continue :blk 16;
        },
        20 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn menuMapGenRngStepCAbi() callconv(.c) void {
    if (!abi.enter(0x080043A6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043B3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043BF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x080043CF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x0800439F)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[7], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043A9)) return;
            continue :blk 0;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043E7)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!math.nextRngCall(0x08004425)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043F1)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043FB)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004433)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08004407)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x0800443D)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08004417)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!map.terrain.readTileGridCall(0x08004465)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x0800446F)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn menuMapGenCopyAndBorderAbi() callconv(.c) void {
    if (!abi.enter(0x0800449C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[1] = abi.read32(0x080044C0);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x8);
            if (!abi.call(crt.cMemcpy, 0x080044B3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080044C4);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x080044C8);
            rt.r[10] = rt.r[1];
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0800452C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            abi.write32(rt.r[13] +% 0x8, rt.r[5]);
            rt.r[5] = abi.read32(0x08004530);
            rt.r[8] = rt.r[5];
            rt.r[0] = abi.read32(0x08004534);
            rt.r[12] = rt.r[0];
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[10];
            continue :blk 2;
        },
        7 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08004584);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(27);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[5] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x2A);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[5] = abi.read32(0x08004538);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 6;
        },
        9 => {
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
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[13];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] +%= rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            continue :blk 7;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuMapMinimapBorderStepAbi, 0x0800455B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x08004584);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn menuCampaignSelectInitAbi() callconv(.c) void {
    if (!abi.enter(0x08000340)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[4] = abi.read32(0x08000390);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            if (!abi.call(menuCursorFlagsSetAbi, 0x0800035D)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(menuInitPromptCoordsAbi, 0x08000361)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x5A);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x0800042F)) return;
            continue :blk 15;
        },
        9 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[1] +% 0xC, rt.r[0]);
            if (!abi.call(menuSpawnControllerProcBAbi, 0x0800036B)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080003F8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0800048C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 22;
        },
        15 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08000454);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x08000445)) return;
            continue :blk 23;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x76, 0x08000371)) return;
            continue :blk 1;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080003FC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaign.scoring.campaignWarRoomBadgePopulateAbi, 0x080003E5)) return;
            continue :blk 28;
        },
        20 => {
            abi.fetches(3);
            continue :blk 29;
        },
        21 => {
            abi.fetches(3);
            continue :blk 9;
        },
        22 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(0x08000490);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08000494);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08000498);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0800049C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0800048B)) return;
            continue :blk 30;
        },
        23 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08000449)) return;
            continue :blk 31;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        25 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(3);
            continue :blk 9;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000418);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 36;
        },
        28 => {
            abi.fetches(3);
            continue :blk 9;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(menuCursorFlagsClearAbi, 0x080004A9)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(3);
            continue :blk 9;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(menuSpawnControllerProcAAbi, 0x0800044D)) return;
            continue :blk 38;
        },
        32 => {
            abi.fetches(3);
            continue :blk 9;
        },
        33 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080003E8);
            rt.r[3] = abi.read32(0x080003EC);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080003F0);
            rt.r[4] = abi.read32(0x080003F4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x3C);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 12;
        },
        34 => {
            abi.fetches(3);
            continue :blk 9;
        },
        35 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x32);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 9;
        },
        36 => {
            abi.fetches(6);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(menuSetDisplayBit8AndPalAbi, 0x080004AD)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08000453)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            continue :blk 9;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(crt.setMainLoopMode, 0x080004B3)) return;
            continue :blk 9;
        },
        41 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn menuMapSelectMainTickAbi() callconv(.c) void {
    if (!abi.enter(0x0800060E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0800067F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x6);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080006BC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000764);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderUnitsAndOverlayAbi, 0x080006C5)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(setup.menuCacheModeFactionValuesAbi, 0x0800075F)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderViewportPassAAbi, 0x0800069D)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08000740);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(menuSyncMapCursorStateAbi, 0x08000763)) return;
            continue :blk 23;
        },
        16 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.redrawFullViewportTerrain, 0x080006A1)) return;
            continue :blk 26;
        },
        19 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08000713)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08000744);
            continue :blk 27;
        },
        21 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[8] = rt.r[1];
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x3F);
            rt.r[3] = abi.read16(rt.r[3] +% 0x24);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            if (!abi.call(ui.menus.spawnMapAnimSlotProc, 0x080006E9)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(3);
            continue :blk 17;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(crt.setMainLoopMode, 0x08000795)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080006A5)) return;
            continue :blk 32;
        },
        27 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 13;
        },
        30 => {
            abi.fetches(4);
            if (!abi.call(sound.playSignedSfxAbi, 0x080007A7)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        32 => {
            abi.fetches(3);
            continue :blk 29;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D)) return;
            continue :blk 37;
        },
        34 => {
            abi.fetches(3);
            continue :blk 36;
        },
        35 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            if (!sound.playSfxCall(rt.asrConst(rt.r[0], 16), 0x080007BB)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08000814);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x11);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(3);
            continue :blk 17;
        },
        38 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.write8(rt.r[3] +% 0x11, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        39 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800081C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 42;
        },
        40 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000818);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        41 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        42 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000820);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08000824);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000828);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 44;
        },
        44 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(crt.setMainLoopMode, 0x08000813)) return;
            continue :blk 47;
        },
        46 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        47 => {
            abi.fetches(3);
            continue :blk 41;
        },
        48 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 50;
        },
        49 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        50 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(crt.setMainLoopMode, 0x08000859)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 50;
        },
        52 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 41;
        },
        53 => {
            abi.fetches(3);
            continue :blk 41;
        },
        else => unreachable,
    }
}

pub fn menuEnterWorldMapSceneAbi() callconv(.c) void {
    if (!abi.enter(0x08000AC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[6] = abi.read32(0x08000C1C);
            rt.r[1] = abi.read32(0x08000C20);
            abi.write32(rt.r[6] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9C, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateClearTurnSubCounterAAbi, 0x08000AFB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xB0);
            if (!abi.call(menuStateResetHelperAbi, 0x08000AE5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08000C28);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x08000C2C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x08000C30);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08000C34);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(unit.records.resetAllArmyEntities, 0x08000B15)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08000C24);
            abi.setRegNz(&rt.r[1], 0x9A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!abi.call(menuStateResetHelperAbi, 0x08000AEF)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(turn.missions.resetBattleUiStateDefaults, 0x08000B19)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(setup.menuVersusIndirectBranchBAbi, 0x08000AF7)) return;
            continue :blk 1;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(unit.records.initAllArmyEntitiesAndCounts, 0x08000B1D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000C38);
            abi.write8(rt.r[0] +% 0x4, @truncate(rt.r[7]));
            rt.r[0] = abi.read32(0x08000C3C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x08000C40);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(turn.cycle.advanceActiveArmyAndDay, 0x08000B2F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(menuInitTerrainAndHudAbi, 0x08000B35)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(unit.records.clearAllUnitSlots, 0x08000B39)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleBeginArmyTurnForwardAbi, 0x08000B3D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08000B41)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x08000B45)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x28, @truncate(rt.r[4]));
            abi.write8(rt.r[1] +% 0x12, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(campaign.scoring.campaignWorldBgLayersInitAbi, 0x08000BA5)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x17, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000C44);
            if (!abi.call(state.loop.setVBlankCallback, 0x08000BAB)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], 0xFC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], 0x91);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[2] +% 0x3E, @truncate(rt.r[0]));
            continue :blk 16;
        },
        20 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000C48);
            if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x08000BB1)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08000BB7)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(menuRefreshIconsAndBackdropAbi, 0x08000BBB)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!abi.call(map.terrain.setMapCursorTileAndPixel, 0x08000BC3)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(28);
            rt.r[2] = abi.read32(0x08000C1C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4E, true);
            rt.r[0] = abi.read32(0x08000C4C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0xB8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[3] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(setup.menuSetupVersusTailStateAbi, 0x08000BF7)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(crt.setMainLoopMode, 0x08000BFD)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000C50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x08000C05)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x28);
            if (!abi.call(menuBackdropDmaUpdateAbi, 0x08000C0B)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(menuSpawnIntroProcAndModeAbi, 0x08000C0F)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xD8);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08000C15)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawDigitsAndPanelBAbi() callconv(.c) void {
    if (!abi.enter(0x08001F10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08001F1B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        4 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08001F90);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x64, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        13 => {
            abi.fetches(3);
            continue :blk 23;
        },
        14 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x60, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.r[1] = abi.read32(0x080020B0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x080020B4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x0800201D)) return;
            continue :blk 25;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[1], 0x50);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        17 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        19 => {
            abi.fetches(3);
            continue :blk 23;
        },
        20 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xBF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08001FA9)) return;
            continue :blk 27;
        },
        22 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(19);
            rt.r[4] = abi.read32(0x080020B8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 20));
            rt.r[2] = abi.read32(0x080020BC);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(0x080020C0);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x0800208F)) return;
            continue :blk 30;
        },
        24 => {
            abi.fetches(8);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 16;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(3);
            continue :blk 35;
        },
        29 => {
            abi.fetches(9);
            rt.r[3] = abi.read32(0x08001FD8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        30 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x32);
            continue :blk 32;
        },
        32 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        33 => {
            abi.fetches(3);
            continue :blk 35;
        },
        34 => {
            abi.fetches(3);
            continue :blk 29;
        },
        35 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        36 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 37;
        },
        37 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[1] = abi.read32(0x08001FDC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        38 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[3] = rt.sext8(abi.read8(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020AD)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020E5)) return;
            continue :blk 35;
        },
        40 => {
            abi.fetches(3);
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn menuUploadPalAndMinimapAAbi() callconv(.c) void {
    if (!abi.enter(0x080020EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[0] = abi.read32(0x08002110);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x5A);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xD6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(7);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[2] = rt.r[12];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5A, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002123)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002179)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002271)) return;
            continue :blk 20;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(3);
            continue :blk 7;
        },
        16 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x95);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002204);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        21 => {
            abi.fetches(3);
            continue :blk 32;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x080021C9)) return;
            continue :blk 35;
        },
        24 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 36;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800219C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x1E);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 7;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002213)) return;
            continue :blk 39;
        },
        28 => {
            abi.fetches(3);
            continue :blk 40;
        },
        29 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[1] = abi.read32(0x08002318);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0800231C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 41;
        },
        30 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 42;
        },
        31 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08002294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x50);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 40;
        },
        32 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0xA);
            continue :blk 34;
        },
        34 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        36 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 25;
        },
        37 => {
            abi.fetches(3);
            continue :blk 40;
        },
        38 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002268);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        40 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08002320);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x080022F3)) return;
            continue :blk 48;
        },
        41 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x080022BD)) return;
            continue :blk 49;
        },
        42 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 31;
        },
        43 => {
            abi.fetches(3);
            continue :blk 32;
        },
        44 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 40;
        },
        46 => {
            abi.fetches(3);
            continue :blk 32;
        },
        47 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        48 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08002324);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xEC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!dma.copyPaletteCall(0x08002313)) return;
            continue :blk 32;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 53;
        },
        50 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        51 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 52;
        },
        52 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[1] = abi.read32(0x08002238);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 40;
        },
        53 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 56;
        },
        54 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 55;
        },
        55 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 7;
        },
        56 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 58;
        },
        58 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 40;
        },
        else => unreachable,
    }
}

pub fn menuUploadPalAndMinimapBAbi() callconv(.c) void {
    if (!abi.enter(0x080020FA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xD6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(7);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[2] = rt.r[12];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5A, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 6;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002123)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002179)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002271)) return;
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(3);
            continue :blk 6;
        },
        15 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x95);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002204);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        20 => {
            abi.fetches(3);
            continue :blk 31;
        },
        21 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        22 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x080021C9)) return;
            continue :blk 34;
        },
        23 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 35;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800219C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x1E);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 6;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002213)) return;
            continue :blk 38;
        },
        27 => {
            abi.fetches(3);
            continue :blk 39;
        },
        28 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[1] = abi.read32(0x08002318);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0800231C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        29 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 41;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08002294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x50);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 39;
        },
        31 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0xA);
            continue :blk 33;
        },
        33 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 6;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        35 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 24;
        },
        36 => {
            abi.fetches(3);
            continue :blk 39;
        },
        37 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002268);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08002320);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x080022F3)) return;
            continue :blk 47;
        },
        40 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x080022BD)) return;
            continue :blk 48;
        },
        41 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 30;
        },
        42 => {
            abi.fetches(3);
            continue :blk 31;
        },
        43 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 49;
        },
        44 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        45 => {
            abi.fetches(3);
            continue :blk 31;
        },
        46 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        47 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08002324);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xEC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!dma.copyPaletteCall(0x08002313)) return;
            continue :blk 31;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 52;
        },
        49 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        50 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 51;
        },
        51 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[1] = abi.read32(0x08002238);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 39;
        },
        52 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 55;
        },
        53 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 54;
        },
        54 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 6;
        },
        55 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        56 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 57;
        },
        57 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 39;
        },
        else => unreachable,
    }
}

pub fn menuUploadPalAndMinimapCAbi() callconv(.c) void {
    if (!abi.enter(0x080021A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x95);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002204);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x080021C9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5A, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002271)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08002213)) return;
            continue :blk 23;
        },
        15 => {
            abi.fetches(3);
            continue :blk 24;
        },
        16 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[1] = abi.read32(0x08002318);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0800231C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        17 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 26;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08002294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x50);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 24;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 2;
        },
        21 => {
            abi.fetches(3);
            continue :blk 24;
        },
        22 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002268);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08002320);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x080022F3)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x080022BD)) return;
            continue :blk 31;
        },
        26 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 18;
        },
        27 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        28 => {
            abi.fetches(3);
            continue :blk 11;
        },
        29 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        30 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08002324);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xEC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!dma.copyPaletteCall(0x08002313)) return;
            continue :blk 11;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 33;
        },
        33 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[1] = abi.read32(0x08002238);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 24;
        },
        34 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 24;
        },
        else => unreachable,
    }
}

pub fn menuPanelDmaDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x08002328)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x48, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x6);
            continue :blk 9;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x48, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 12;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.r[5] << 2);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x68, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.r[5] << 2);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        13 => {
            abi.fetches(3);
            continue :blk 25;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x5);
            continue :blk 9;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x7);
            continue :blk 25;
        },
        17 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.r[1] = abi.read32(0x080023F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080023F4);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x080023F8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x080023ED)) return;
            continue :blk 28;
        },
        18 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x8, true);
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x28, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 12;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x88, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 12;
        },
        23 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.r[1] = abi.read32(0x08002394);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08002398);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x0800239C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x08002393)) return;
            continue :blk 33;
        },
        24 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 9;
        },
        26 => {
            abi.fetches(3);
            continue :blk 25;
        },
        27 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0xC);
            continue :blk 9;
        },
        28 => {
            abi.fetches(3);
            continue :blk 37;
        },
        29 => {
            abi.fetches(3);
            continue :blk 12;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 12;
        },
        31 => {
            abi.fetches(3);
            continue :blk 12;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x3);
            continue :blk 12;
        },
        33 => {
            abi.fetches(3);
            continue :blk 24;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08002470);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        35 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080024B8);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(menuIndirectDispatchAAbi, 0x08002403)) return;
            continue :blk 42;
        },
        37 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 43;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 5);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 44;
        },
        39 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 44;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 5);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 45;
        },
        41 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 45;
        },
        42 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[6], rt.r[5] << 2);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 46;
        },
        43 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08002468);
            rt.r[1] = abi.read32(0x08002460);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x0800246C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.enqueueOrCopyAbiCall(0x0800243F)) return;
            continue :blk 18;
        },
        44 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[0]);
            rt.r[0] = abi.read32(0x080024A0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[8];
            if (!abi.call(menuTextScratchResetAbi, 0x0800248F)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[0]);
            rt.r[0] = abi.read32(0x080024F4);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[8];
            if (!abi.call(menuTextScratchResetAbi, 0x080024D7)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.r[1] = abi.read32(0x0800245C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08002460);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x08002464);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x08002425)) return;
            continue :blk 37;
        },
        47 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 28);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0800249F)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 28);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080024E7)) return;
            continue :blk 50;
        },
        49 => {
            abi.fetches(3);
            continue :blk 50;
        },
        50 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuPanelDmaDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x080024F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[1];
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            rt.r[0] = abi.read32(0x08002570);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.cpuSub(null, rt.r[6], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08002574);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            abi.setRegNz(&rt.r[1], 0x32);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[4]);
            continue :blk 9;
        },
        6 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08002584);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08002588);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0800256F)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(31);
            rt.r[3] = abi.read32(0x08002600);
            abi.setRegNz(&rt.r[4], 0xD4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08002604);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08002608);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0800260C);
            rt.cpuAdd(&rt.r[7], rt.r[7], rt.r[1], true);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[1], 0xD5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3, true);
            rt.r[1] = abi.read8(rt.r[4] +% rt.r[3]);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[1] = rt.r[10];
            if (!dma.enqueueOrCopyAbiCall(0x080025CD)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08002600);
            abi.setRegNz(&rt.r[4], 0xD6);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08002610);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080025E7)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read32(0x08002578);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0800257C);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x08002580);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08002551)) return;
            continue :blk 6;
        },
        10 => {
            abi.fetches(3);
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x8);
            rt.r[9] +%= rt.r[7];
            rt.r[1] = abi.read32(0x08002614);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(12);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002648);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[3], rt.r[0] << 12);
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xE0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08002657)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuPanelCompositeUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x080027DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[4] = abi.read32(0x08002840);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08002954);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x9);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08002844);
            rt.r[2] = abi.read32(0x08002848);
            abi.setRegNz(&rt.r[0], 0x78);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08002801)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08002958);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1C);
            rt.r[8] +%= rt.r[2];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800295C);
            rt.r[8] +%= rt.r[0];
            rt.cpuSub(&rt.r[7], rt.r[7], 0xA, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x3, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(setup.menuReleaseSlotHandleAbi, 0x08002899)) return;
            continue :blk 1;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[9] +%= rt.r[0];
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x4, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[2] = abi.read32(rt.r[6] +% 0x10);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x21, true);
            rt.r[3] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x20);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(menuPanelDmaDrawDAbi, 0x080028FB)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(9);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[7], rt.r[7], 0xA, true);
            continue :blk 17;
        },
        17 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0800284C);
            abi.setRegNz(&rt.r[1], rt.r[7] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.r[2] = abi.read32(rt.r[6] +% 0x10);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.r[3] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x10);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            if (!abi.call(menuPanelDmaDrawAAbi, 0x08002931)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 10;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08002850);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08002878 => continue :blk 21,
                0x08002898 => { continue :blk 1; },
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        21 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08002890);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(setup.menuSpawnSlotRecordHandleAbi, 0x0800288F)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuDrawIconRowEntryAbi() callconv(.c) void {
    if (!abi.enter(0x08002EE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x08002F0C);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x8);
            if (!abi.call(crt.cMemcpy, 0x08002EF1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08002F10);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7A, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(20);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xBE);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xCC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08003020);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            continue :blk 5;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[3], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x32);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        14 => {
            abi.fetches(7);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[3], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        17 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0xA);
            continue :blk 20;
        },
        20 => {
            abi.fetches(20);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7A, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            continue :blk 5;
        },
        22 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x8C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0800301C);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 32;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            rt.r[0] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            continue :blk 5;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        27 => {
            abi.fetches(3);
            continue :blk 29;
        },
        28 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08003108);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0800310C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 37;
        },
        29 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 20));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x6A);
            if (!abi.call(menuDrawTrigIconStripAAbi, 0x080030FF)) return;
            continue :blk 38;
        },
        30 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x4, true);
            continue :blk 31;
        },
        31 => {
            abi.fetches(7);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        32 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(3);
            continue :blk 29;
        },
        34 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 40;
        },
        35 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3C);
            continue :blk 36;
        },
        36 => {
            abi.fetches(17);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x08003060);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7A, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        37 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 43;
        },
        38 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        39 => {
            abi.fetches(8);
            rt.r[3] = rt.r[12];
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        40 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 46;
        },
        41 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x4, true);
            continue :blk 42;
        },
        42 => {
            abi.fetches(7);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        43 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        44 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x32);
            continue :blk 45;
        },
        45 => {
            abi.fetches(3);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        46 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        47 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x32);
            continue :blk 48;
        },
        48 => {
            abi.fetches(3);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        else => unreachable,
    }
}

pub fn menuDrawTrigBadgeAAbi() callconv(.c) void {
    if (!abi.enter(0x08003276)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.r[8];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[7] = abi.read32(0x080033C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(13);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x38, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!math.cosDegCall(0x080032C3)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[13] +%= 0x3C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x080032D9)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            rt.r[9] = rt.r[0];
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[9] = rt.r[3];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.sinDegCall(0x080032F1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x08003309)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(13);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.sinDegCall(0x0800331F)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x08003335)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.cosDegCall(0x08003349)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x0800335D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08003373)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = rt.r[13];
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x080033C8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[13];
            rt.r[1] +%= rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.r[2] +%= rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            if (!hw.drawDispatchCall(0x080033B5)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn menuGenerateMapLayoutPassAbi() callconv(.c) void {
    if (!abi.enter(0x080039F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(unit.records.clearAllUnitSlots, 0x08003A13)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(menuBuildRandomMapGridAbi, 0x08003A0D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08003A78);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x13, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x08003A7C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[3] = abi.read32(0x08003A80);
            continue :blk 8;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08003A7C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[4]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[10] = rt.r[7];
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x08003B3B)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[1] +%= rt.r[8];
            rt.r[9] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapColStepAbi, 0x08003B3F)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            rt.r[7] = abi.read32(0x08003A7C);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[6], rt.r[0] << 1);
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[8] = rt.r[9];
            rt.r[1] = abi.read32(0x08003B64);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapMinimapStateInitAbi, 0x08003B43)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08003B68);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x12, @truncate(rt.r[0]));
            continue :blk 7;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.readTileGridCall(0x08003AEF)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.mapTileOverlayWriteAndDispatchAbi, 0x08003AF7)) return;
            continue :blk 27;
        },
        23 => {
            abi.fetches(3);
            continue :blk 28;
        },
        24 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(0x08003AD8);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08003ADC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] +%= rt.r[12];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read32(0x08003AE0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read32(0x08003B58);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08003B5C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[12] = rt.r[1];
            rt.r[12] +%= rt.r[0];
            abi.setRegNz(&rt.r[0], 0x87);
            continue :blk 30;
        },
        27 => {
            abi.fetches(3);
            continue :blk 28;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 14;
        },
        29 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read32(0x08003AA8);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08003AAC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[12] = rt.r[1];
            rt.r[12] +%= rt.r[0];
            abi.setRegNz(&rt.r[0], 0x2A);
            continue :blk 30;
        },
        30 => {
            abi.fetches(10);
            rt.r[1] = rt.r[12];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read32(0x08003B60);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[5]));
            continue :blk 28;
        },
        else => unreachable,
    }
}

pub fn menuMapGenRngStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08004302)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!math.nextRngCall(0x08004307)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004313)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08004323)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x080042F3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x5A);
            if (!math.nextRngCall(0x08004331)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x080042FD)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.r[8] = rt.r[0];
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x4);
            continue :blk 0;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1D);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x0800433F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x13);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x08004349)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.readTileGridCall(0x08004371)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x0800437B)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.nextRngCall(0x0800438F)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 14;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[7];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x0800439F)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[7], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043A9)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043E7)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!math.nextRngCall(0x08004425)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            continue :blk 28;
        },
        26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043F1)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 30;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043B3)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043FB)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004433)) return;
            continue :blk 33;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043BF)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08004407)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x0800443D)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x080043CF)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08004417)) return;
            continue :blk 38;
        },
        36 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        38 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!map.terrain.readTileGridCall(0x08004465)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x0800446F)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        44 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 40;
        },
        else => unreachable,
    }
}

pub fn menuMapGenRngStepBAbi() callconv(.c) void {
    if (!abi.enter(0x08004332)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1D);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x0800433F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x13);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x08004349)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.readTileGridCall(0x08004371)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x0800437B)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.nextRngCall(0x0800438F)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 5;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[7];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x0800439F)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[7], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043A9)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043E7)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!math.nextRngCall(0x08004425)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            continue :blk 19;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043F1)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 21;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043B3)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043FB)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004433)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043BF)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08004407)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x0800443D)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x080043CF)) return;
            continue :blk 28;
        },
        26 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08004417)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        29 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!map.terrain.readTileGridCall(0x08004465)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x0800446F)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        35 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 31;
        },
        else => unreachable,
    }
}

pub fn menuMapCameraStepAAbi() callconv(.c) void {
    if (!abi.enter(0x080004BC)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[4] = abi.read32(0x0800050C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08000510);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            if (!abi.call(menuEnqueueUiTilesetDmaAbi, 0x080004E5)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0800051F)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            if (!abi.call(menuEnqueueBackdropDmaAbi, 0x080004E9)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(menuCursorBoundsCheckAbi, 0x08000523)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x08000529)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(menuUploadUnitIconsAndPalAbi, 0x080004ED)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0800054C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(setup.menuDmaSixGraphicBlocksAbi, 0x080004F1)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.r[4] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08000550);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(menuCursorFlagsClearAbi, 0x080004F5)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[0] +% 0x4);
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08000598);
            rt.r[5] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(menuSetDisplayBit8AndPalAbi, 0x080004F9)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read16(rt.r[5] +% 0x2A);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(5);
            rt.r[6] = abi.read16(rt.r[5] +% 0x24);
            rt.cpuSub(null, rt.r[6], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(setup.menuCacheModeFactionValuesAbi, 0x080004FD)) return;
            continue :blk 1;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(map.render.mapTileAttrLookupCheckedAbi, 0x0800057B)) return;
            continue :blk 26;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x5);
            continue :blk 29;
        },
        25 => {
            abi.fetches(39);
            rt.r[4] = abi.read32(0x080006A8);
            rt.r[0] = abi.read32(0x080006AC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080006B0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x080006B4);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x080006B8);
            abi.setRegNz(&rt.r[1], 0x3F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x6);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(map.render.mapTileCompositeDispatchAbi, 0x080005AD)) return;
            continue :blk 33;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0800067F)) return;
            continue :blk 36;
        },
        30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 29;
        },
        31 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            if (!abi.call(map.render.mapTileAttrEvalPrimaryAbi, 0x0800058D)) return;
            continue :blk 37;
        },
        32 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x6);
            continue :blk 29;
        },
        33 => {
            abi.fetches(3);
            continue :blk 38;
        },
        34 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            if (!abi.call(map.render.mapTileWindowBoundsResetAbi, 0x080005BF)) return;
            continue :blk 39;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 32;
        },
        39 => {
            abi.fetches(3);
            continue :blk 38;
        },
        40 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            continue :blk 45;
        },
        41 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        42 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080006BC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        43 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000764);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        44 => {
            abi.fetches(3);
            continue :blk 32;
        },
        45 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderTileScanLoopAAbi, 0x080005FF)) return;
            continue :blk 38;
        },
        46 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x08000608);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[4] = abi.read32(0x0800060C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read32(0x08000610);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 52;
        },
        47 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 53;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        49 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderUnitsAndOverlayAbi, 0x080006C5)) return;
            continue :blk 56;
        },
        50 => {
            abi.fetches(4);
            if (!abi.call(setup.menuCacheModeFactionValuesAbi, 0x0800075F)) return;
            continue :blk 57;
        },
        51 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        52 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            continue :blk 45;
        },
        53 => {
            abi.fetches(3);
            continue :blk 32;
        },
        54 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderViewportPassAAbi, 0x0800069D)) return;
            continue :blk 60;
        },
        55 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08000740);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        56 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(menuSyncMapCursorStateAbi, 0x08000763)) return;
            continue :blk 65;
        },
        58 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 59;
        },
        59 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        60 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.redrawFullViewportTerrain, 0x080006A1)) return;
            continue :blk 68;
        },
        61 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08000713)) return;
            continue :blk 62;
        },
        62 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08000744);
            continue :blk 69;
        },
        63 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[8] = rt.r[1];
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x3F);
            rt.r[3] = abi.read16(rt.r[3] +% 0x24);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            if (!abi.call(ui.menus.spawnMapAnimSlotProc, 0x080006E9)) return;
            continue :blk 64;
        },
        64 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        65 => {
            abi.fetches(3);
            continue :blk 59;
        },
        66 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(crt.setMainLoopMode, 0x08000795)) return;
            continue :blk 67;
        },
        67 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        68 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080006A5)) return;
            continue :blk 74;
        },
        69 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 59;
            }
            continue :blk 75;
        },
        70 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 71;
        },
        71 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 55;
        },
        72 => {
            abi.fetches(4);
            if (!abi.call(sound.playSignedSfxAbi, 0x080007A7)) return;
            continue :blk 76;
        },
        73 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 78;
            }
            continue :blk 77;
        },
        74 => {
            abi.fetches(3);
            continue :blk 71;
        },
        75 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D)) return;
            continue :blk 79;
        },
        76 => {
            abi.fetches(3);
            continue :blk 78;
        },
        77 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            if (!sound.playSfxCall(rt.asrConst(rt.r[0], 16), 0x080007BB)) return;
            continue :blk 78;
        },
        78 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08000814);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x11);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 81;
            }
            continue :blk 80;
        },
        79 => {
            abi.fetches(3);
            continue :blk 59;
        },
        80 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.write8(rt.r[3] +% 0x11, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 81;
            }
            continue :blk 82;
        },
        81 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800081C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 83;
        },
        82 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000818);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 81;
        },
        83 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000820);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08000824);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 84;
        },
        84 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000828);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 85;
        },
        85 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        86 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(crt.setMainLoopMode, 0x08000813)) return;
            continue :blk 88;
        },
        87 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 90;
            }
            continue :blk 89;
        },
        88 => {
            abi.fetches(3);
            continue :blk 6;
        },
        89 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 91;
        },
        90 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 93;
            }
            continue :blk 92;
        },
        91 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(crt.setMainLoopMode, 0x08000859)) return;
            continue :blk 94;
        },
        92 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 91;
        },
        93 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 6;
        },
        94 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn menuMapCameraStepBAbi() callconv(.c) void {
    if (!abi.enter(0x080004E6)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(menuUploadUnitIconsAndPalAbi, 0x080004ED)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(setup.menuDmaSixGraphicBlocksAbi, 0x080004F1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(menuCursorFlagsClearAbi, 0x080004F5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(menuSetDisplayBit8AndPalAbi, 0x080004F9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(setup.menuCacheModeFactionValuesAbi, 0x080004FD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0800051F)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(menuCursorBoundsCheckAbi, 0x08000523)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x08000529)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0800054C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.r[4] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08000550);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[0] +% 0x4);
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08000598);
            rt.r[5] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read16(rt.r[5] +% 0x2A);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            rt.r[6] = abi.read16(rt.r[5] +% 0x24);
            rt.cpuSub(null, rt.r[6], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(map.render.mapTileAttrLookupCheckedAbi, 0x0800057B)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x5);
            continue :blk 26;
        },
        22 => {
            abi.fetches(39);
            rt.r[4] = abi.read32(0x080006A8);
            rt.r[0] = abi.read32(0x080006AC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080006B0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x080006B4);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x080006B8);
            abi.setRegNz(&rt.r[1], 0x3F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x6);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(map.render.mapTileCompositeDispatchAbi, 0x080005AD)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0800067F)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 26;
        },
        28 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            if (!abi.call(map.render.mapTileAttrEvalPrimaryAbi, 0x0800058D)) return;
            continue :blk 34;
        },
        29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x6);
            continue :blk 26;
        },
        30 => {
            abi.fetches(3);
            continue :blk 35;
        },
        31 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            if (!abi.call(map.render.mapTileWindowBoundsResetAbi, 0x080005BF)) return;
            continue :blk 36;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 41;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 29;
        },
        36 => {
            abi.fetches(3);
            continue :blk 35;
        },
        37 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            continue :blk 42;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        39 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080006BC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        40 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000764);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        41 => {
            abi.fetches(3);
            continue :blk 29;
        },
        42 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderTileScanLoopAAbi, 0x080005FF)) return;
            continue :blk 35;
        },
        43 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x08000608);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[4] = abi.read32(0x0800060C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read32(0x08000610);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 49;
        },
        44 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        46 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderUnitsAndOverlayAbi, 0x080006C5)) return;
            continue :blk 53;
        },
        47 => {
            abi.fetches(4);
            if (!abi.call(setup.menuCacheModeFactionValuesAbi, 0x0800075F)) return;
            continue :blk 54;
        },
        48 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        49 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            continue :blk 42;
        },
        50 => {
            abi.fetches(3);
            continue :blk 29;
        },
        51 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderViewportPassAAbi, 0x0800069D)) return;
            continue :blk 57;
        },
        52 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08000740);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        53 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        54 => {
            abi.fetches(4);
            if (!abi.call(menuSyncMapCursorStateAbi, 0x08000763)) return;
            continue :blk 62;
        },
        55 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 56;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.redrawFullViewportTerrain, 0x080006A1)) return;
            continue :blk 65;
        },
        58 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08000713)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08000744);
            continue :blk 66;
        },
        60 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[8] = rt.r[1];
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x3F);
            rt.r[3] = abi.read16(rt.r[3] +% 0x24);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            if (!abi.call(ui.menus.spawnMapAnimSlotProc, 0x080006E9)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        62 => {
            abi.fetches(3);
            continue :blk 56;
        },
        63 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(crt.setMainLoopMode, 0x08000795)) return;
            continue :blk 64;
        },
        64 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 70;
            }
            continue :blk 69;
        },
        65 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080006A5)) return;
            continue :blk 71;
        },
        66 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 72;
        },
        67 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 68;
        },
        68 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 52;
        },
        69 => {
            abi.fetches(4);
            if (!abi.call(sound.playSignedSfxAbi, 0x080007A7)) return;
            continue :blk 73;
        },
        70 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        71 => {
            abi.fetches(3);
            continue :blk 68;
        },
        72 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D)) return;
            continue :blk 76;
        },
        73 => {
            abi.fetches(3);
            continue :blk 75;
        },
        74 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            if (!sound.playSfxCall(rt.asrConst(rt.r[0], 16), 0x080007BB)) return;
            continue :blk 75;
        },
        75 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08000814);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x11);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 78;
            }
            continue :blk 77;
        },
        76 => {
            abi.fetches(3);
            continue :blk 56;
        },
        77 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.write8(rt.r[3] +% 0x11, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 78;
            }
            continue :blk 79;
        },
        78 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800081C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 80;
        },
        79 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000818);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 78;
        },
        80 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000820);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08000824);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 81;
        },
        81 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000828);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 82;
        },
        82 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 84;
            }
            continue :blk 83;
        },
        83 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(crt.setMainLoopMode, 0x08000813)) return;
            continue :blk 85;
        },
        84 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        85 => {
            abi.fetches(3);
            continue :blk 9;
        },
        86 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 88;
        },
        87 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 90;
            }
            continue :blk 89;
        },
        88 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(crt.setMainLoopMode, 0x08000859)) return;
            continue :blk 91;
        },
        89 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 88;
        },
        90 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 9;
        },
        91 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn menuMapCameraStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0800050C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xA4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0800051F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(menuCursorBoundsCheckAbi, 0x08000523)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x08000529)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0800054C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.r[4] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08000550);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[0] +% 0x4);
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08000598);
            rt.r[5] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read16(rt.r[5] +% 0x2A);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            rt.r[6] = abi.read16(rt.r[5] +% 0x24);
            rt.cpuSub(null, rt.r[6], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(map.render.mapTileAttrLookupCheckedAbi, 0x0800057B)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x5);
            continue :blk 18;
        },
        14 => {
            abi.fetches(39);
            rt.r[4] = abi.read32(0x080006A8);
            rt.r[0] = abi.read32(0x080006AC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080006B0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x080006B4);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = abi.read32(0x080006B8);
            abi.setRegNz(&rt.r[1], 0x3F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x6);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!abi.call(map.render.mapTileCompositeDispatchAbi, 0x080005AD)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0800067F)) return;
            continue :blk 25;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 18;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            if (!abi.call(map.render.mapTileAttrEvalPrimaryAbi, 0x0800058D)) return;
            continue :blk 26;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x6);
            continue :blk 18;
        },
        22 => {
            abi.fetches(3);
            continue :blk 27;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            if (!abi.call(map.render.mapTileWindowBoundsResetAbi, 0x080005BF)) return;
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 33;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 21;
        },
        28 => {
            abi.fetches(3);
            continue :blk 27;
        },
        29 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            continue :blk 34;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080006BC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        32 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000764);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(3);
            continue :blk 21;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderTileScanLoopAAbi, 0x080005FF)) return;
            continue :blk 27;
        },
        35 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x08000608);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[3] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[4] = abi.read32(0x0800060C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read32(0x08000610);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 41;
        },
        36 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderUnitsAndOverlayAbi, 0x080006C5)) return;
            continue :blk 45;
        },
        39 => {
            abi.fetches(4);
            if (!abi.call(setup.menuCacheModeFactionValuesAbi, 0x0800075F)) return;
            continue :blk 46;
        },
        40 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        41 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            continue :blk 34;
        },
        42 => {
            abi.fetches(3);
            continue :blk 21;
        },
        43 => {
            abi.fetches(4);
            if (!abi.call(map.render.mapRenderViewportPassAAbi, 0x0800069D)) return;
            continue :blk 49;
        },
        44 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08000740);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        46 => {
            abi.fetches(4);
            if (!abi.call(menuSyncMapCursorStateAbi, 0x08000763)) return;
            continue :blk 54;
        },
        47 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        49 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.redrawFullViewportTerrain, 0x080006A1)) return;
            continue :blk 57;
        },
        50 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08000713)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08000744);
            continue :blk 58;
        },
        52 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[8] = rt.r[1];
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x3F);
            rt.r[3] = abi.read16(rt.r[3] +% 0x24);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            if (!abi.call(ui.menus.spawnMapAnimSlotProc, 0x080006E9)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        54 => {
            abi.fetches(3);
            continue :blk 48;
        },
        55 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(crt.setMainLoopMode, 0x08000795)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080006A5)) return;
            continue :blk 63;
        },
        58 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 64;
        },
        59 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 60;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 44;
        },
        61 => {
            abi.fetches(4);
            if (!abi.call(sound.playSignedSfxAbi, 0x080007A7)) return;
            continue :blk 65;
        },
        62 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        63 => {
            abi.fetches(3);
            continue :blk 60;
        },
        64 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D)) return;
            continue :blk 68;
        },
        65 => {
            abi.fetches(3);
            continue :blk 67;
        },
        66 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            if (!sound.playSfxCall(rt.asrConst(rt.r[0], 16), 0x080007BB)) return;
            continue :blk 67;
        },
        67 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08000814);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x11);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 70;
            }
            continue :blk 69;
        },
        68 => {
            abi.fetches(3);
            continue :blk 48;
        },
        69 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.write8(rt.r[3] +% 0x11, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 70;
            }
            continue :blk 71;
        },
        70 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800081C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 72;
            }
            continue :blk 73;
        },
        71 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000818);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 70;
        },
        72 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        73 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000820);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08000824);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 72;
            }
            continue :blk 74;
        },
        74 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000828);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 75;
        },
        75 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        76 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(crt.setMainLoopMode, 0x08000813)) return;
            continue :blk 78;
        },
        77 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        78 => {
            abi.fetches(3);
            continue :blk 72;
        },
        79 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 81;
        },
        80 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        81 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(crt.setMainLoopMode, 0x08000859)) return;
            continue :blk 84;
        },
        82 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 81;
        },
        83 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 72;
        },
        84 => {
            abi.fetches(3);
            continue :blk 72;
        },
        else => unreachable,
    }
}

pub fn menuOverviewRenderCompositeAbi() callconv(.c) void {
    if (!abi.enter(0x080019AC)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.r[2] = abi.read32(0x080019E8);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            rt.r[0] = abi.read32(0x080019EC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(&rt.r[5], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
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
            abi.fetches(3);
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
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 10;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x54, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x54, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4A, true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(15);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xB7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(15);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6A, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0xB8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            rt.r[7] = rt.r[13];
            rt.r[7] = abi.read16(rt.r[7] +% 0xC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            continue :blk 10;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x6A);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6E, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        22 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write16(rt.r[0] +% 0x3E, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            abi.setRegNz(&rt.r[1], 0x64);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(17);
            rt.r[6] = abi.read32(0x08001BD0);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4E, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 20));
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[3] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        25 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4E, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x8C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 3));
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08001AD4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        27 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4E, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 3));
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xCA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 35;
        },
        28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        29 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 40;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08001AD8);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x14);
            continue :blk 43;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        35 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x78);
            continue :blk 43;
        },
        36 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x7, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x2A);
            rt.r[7] = rt.r[10];
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(menuPanelDmaDrawDAbi, 0x08001BB9)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2A);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        38 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x7, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x24);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(menuPanelDmaDrawEAbi, 0x08001BFD)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 49;
        },
        40 => {
            abi.fetches(3);
            continue :blk 23;
        },
        41 => {
            abi.fetches(3);
            continue :blk 23;
        },
        42 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4E, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xA0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 3));
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 50;
        },
        43 => {
            abi.fetches(3);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        44 => {
            abi.fetches(3);
            continue :blk 23;
        },
        45 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4E, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08001B38);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x08001B3C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 51;
        },
        46 => {
            abi.fetches(3);
            continue :blk 23;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 52;
        },
        48 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x6, true);
            continue :blk 49;
        },
        49 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08001C2C);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x65, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        50 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1E);
            continue :blk 43;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x6E);
            continue :blk 43;
        },
        52 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x3E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA);
            continue :blk 43;
        },
        53 => {
            abi.fetches(3);
            continue :blk 55;
        },
        54 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x66, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x9, true);
            if (rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        55 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(menuPlaySfxAndSyncCursorAbi, 0x08001C53)) return;
            continue :blk 62;
        },
        58 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        59 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(menuDispatchFourIconRowsAbi, 0x08001DC9)) return;
            continue :blk 65;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        61 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        62 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08001D4C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x66, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 69;
        },
        63 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            continue :blk 70;
        },
        64 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(menuPanelDmaDrawBAbi, 0x08001DC1)) return;
            continue :blk 59;
        },
        65 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x08001E54);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            rt.cpuSub(null, rt.r[0], 0x9F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 71;
        },
        66 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 72;
        },
        67 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x67, true);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x66, true);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 73;
        },
        68 => {
            abi.fetches(3);
            continue :blk 73;
        },
        69 => {
            abi.fetches(13);
            rt.r[6] = abi.read32(0x08001D4C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        70 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(menuPanelDmaDrawAAbi, 0x08001D9F)) return;
            continue :blk 76;
        },
        71 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x26);
            if (!abi.call(menuUploadPalAndMinimapAAbi, 0x08001DDF)) return;
            continue :blk 77;
        },
        72 => {
            abi.fetches(3);
            continue :blk 73;
        },
        73 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08001D4C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 78;
        },
        74 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 75;
        },
        75 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.cosDegCall(0x08001C91)) return;
            continue :blk 79;
        },
        76 => {
            abi.fetches(3);
            continue :blk 59;
        },
        77 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 81;
            }
            continue :blk 80;
        },
        78 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        79 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x08001CA1)) return;
            continue :blk 84;
        },
        80 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(menuDrawDigitsAndPanelAAbi, 0x08001DFB)) return;
            continue :blk 85;
        },
        81 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 86;
        },
        82 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x2A);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[2] = rt.r[10];
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            continue :blk 70;
        },
        83 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x24);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(menuPanelDmaDrawBAbi, 0x08001D69)) return;
            continue :blk 87;
        },
        84 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.sinDegCall(0x08001CAD)) return;
            continue :blk 88;
        },
        85 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[7] = abi.read32(0x08001E58);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x08001E5C);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x08001E19)) return;
            continue :blk 89;
        },
        86 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08001E64);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08001E43)) return;
            continue :blk 5;
        },
        87 => {
            abi.fetches(3);
            continue :blk 59;
        },
        88 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        89 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08001E60);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08001E2F)) return;
            continue :blk 81;
        },
        90 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 91;
        },
        91 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[9] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.sinDegCall(0x08001CC3)) return;
            continue :blk 92;
        },
        92 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x08001CD3)) return;
            continue :blk 93;
        },
        93 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.cosDegCall(0x08001CDF)) return;
            continue :blk 94;
        },
        94 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 96;
            }
            continue :blk 95;
        },
        95 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 96;
        },
        96 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.r[2] = rt.r[9];
            rt.r[3] = rt.r[8];
            if (!sprite_anim.stepSpriteAnimCall(0x08001CF9)) return;
            continue :blk 97;
        },
        97 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x67, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x67, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 73;
            }
            continue :blk 98;
        },
        98 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x66, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x65, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 73;
        },
        else => unreachable,
    }
}

pub fn menuDrawDigitsAndPanelAAbi() callconv(.c) void {
    if (!abi.enter(0x08001E68)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[5] = abi.read32(0x08001E88);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x64, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xBE);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xCC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08001F90);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x64, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        9 => {
            abi.fetches(3);
            continue :blk 4;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08001EA5)) return;
            continue :blk 31;
        },
        18 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        19 => {
            abi.fetches(3);
            continue :blk 4;
        },
        20 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x60, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x8C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08001F8C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 34;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            continue :blk 35;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        25 => {
            abi.fetches(3);
            continue :blk 42;
        },
        26 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x60, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.r[1] = abi.read32(0x080020B0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x080020B4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 43;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x0800201D)) return;
            continue :blk 44;
        },
        28 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[1], 0x50);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 42;
        },
        29 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 42;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        32 => {
            abi.fetches(3);
            continue :blk 47;
        },
        33 => {
            abi.fetches(9);
            rt.r[3] = abi.read32(0x08001ED8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        34 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        36 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        38 => {
            abi.fetches(3);
            continue :blk 42;
        },
        39 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xBF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 54;
        },
        40 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08001FA9)) return;
            continue :blk 55;
        },
        41 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        42 => {
            abi.fetches(19);
            rt.r[4] = abi.read32(0x080020B8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 20));
            rt.r[2] = abi.read32(0x080020BC);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(0x080020C0);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x0800208F)) return;
            continue :blk 58;
        },
        43 => {
            abi.fetches(8);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 28;
        },
        45 => {
            abi.fetches(3);
            continue :blk 47;
        },
        46 => {
            abi.fetches(3);
            continue :blk 33;
        },
        47 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        48 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0xA);
            continue :blk 49;
        },
        49 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        50 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x32);
            continue :blk 51;
        },
        51 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        52 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08001F1B)) return;
            continue :blk 61;
        },
        53 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        54 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 42;
        },
        55 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        56 => {
            abi.fetches(3);
            continue :blk 47;
        },
        57 => {
            abi.fetches(9);
            rt.r[3] = abi.read32(0x08001FD8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        58 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        59 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x32);
            continue :blk 60;
        },
        60 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 42;
        },
        61 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 53;
        },
        62 => {
            abi.fetches(3);
            continue :blk 47;
        },
        63 => {
            abi.fetches(3);
            continue :blk 57;
        },
        64 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 65;
        },
        65 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[1] = abi.read32(0x08001FDC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 42;
        },
        66 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[3] = rt.sext8(abi.read8(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020AD)) return;
            continue :blk 68;
        },
        67 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020E5)) return;
            continue :blk 47;
        },
        68 => {
            abi.fetches(3);
            continue :blk 47;
        },
        else => unreachable,
    }
}

pub fn menuDrawTrigIconStripAAbi() callconv(.c) void {
    if (!abi.enter(0x08003110)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x3C;
            rt.r[10] = rt.r[0];
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            rt.r[1] = abi.read32(0x08003174);
            rt.r[0] = rt.r[13] +% 0x4;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x8);
            if (!abi.call(crt.cMemcpy, 0x0800312D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write32(rt.r[13] +% 0x34, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08003178);
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[5] = rt.r[13] +% 0x1C;
            rt.r[1] = abi.read32(0x0800317C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x0800314B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[4] = rt.r[13] +% 0x20;
            rt.r[1] = abi.read32(0x08003180);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x08003157)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08003184);
            rt.r[9] = rt.r[0];
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(13);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[3], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0xA4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(12);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xA, true);
            rt.cpuSub(null, rt.r[2], 0xFF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            continue :blk 17;
        },
        12 => {
            abi.fetches(12);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[1] << 1);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[13] +% 0x24;
            rt.r[2] = rt.r[13] +% 0x28;
            if (!abi.call(map.render.mapMinimapRowComputeAbi, 0x080031A7)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(12);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[13] +% 0x24;
            rt.r[2] = rt.r[13] +% 0x28;
            if (!abi.call(map.render.mapMinimapRowComputeAbi, 0x0800322F)) return;
            continue :blk 21;
        },
        15 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[4] = rt.r[8];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 22;
        },
        17 => {
            abi.fetches(10);
            rt.r[7] = abi.read32(0x080033C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(3);
            continue :blk 17;
        },
        20 => {
            abi.fetches(13);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 28;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 17;
        },
        23 => {
            abi.fetches(3);
            continue :blk 29;
        },
        24 => {
            abi.fetches(13);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x38, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!math.cosDegCall(0x080032C3)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(18);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x92, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[7]));
            continue :blk 17;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0xA4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 31;
        },
        28 => {
            abi.fetches(20);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        29 => {
            abi.fetches(10);
            rt.r[13] +%= 0x3C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        30 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x080032D9)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(14);
            rt.r[9] = rt.r[0];
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[9] = rt.r[3];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.sinDegCall(0x080032F1)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.r[8];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 22;
        },
        35 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 36;
        },
        36 => {
            abi.fetches(5);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x08003309)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(13);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.sinDegCall(0x0800331F)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x08003335)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(3);
            continue :blk 40;
        },
        40 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.cosDegCall(0x08003349)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x0800335D)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08003373)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = rt.r[13];
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x080033C8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[13];
            rt.r[1] +%= rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.r[2] +%= rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            if (!hw.drawDispatchCall(0x080033B5)) return;
            continue :blk 29;
        },
        else => unreachable,
    }
}

pub fn menuDrawTrigIconStripBAbi() callconv(.c) void {
    if (!abi.enter(0x08003126)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x8);
            if (!abi.call(crt.cMemcpy, 0x0800312D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write32(rt.r[13] +% 0x34, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08003178);
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[5] = rt.r[13] +% 0x1C;
            rt.r[1] = abi.read32(0x0800317C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x0800314B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[4] = rt.r[13] +% 0x20;
            rt.r[1] = abi.read32(0x08003180);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x08003157)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08003184);
            rt.r[9] = rt.r[0];
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(13);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[3], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0xA4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xA, true);
            rt.cpuSub(null, rt.r[2], 0xFF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 16;
        },
        11 => {
            abi.fetches(12);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[1] << 1);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[13] +% 0x24;
            rt.r[2] = rt.r[13] +% 0x28;
            if (!abi.call(map.render.mapMinimapRowComputeAbi, 0x080031A7)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(12);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[13] +% 0x24;
            rt.r[2] = rt.r[13] +% 0x28;
            if (!abi.call(map.render.mapMinimapRowComputeAbi, 0x0800322F)) return;
            continue :blk 20;
        },
        14 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[4] = rt.r[8];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 21;
        },
        16 => {
            abi.fetches(10);
            rt.r[7] = abi.read32(0x080033C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(3);
            continue :blk 16;
        },
        19 => {
            abi.fetches(13);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 27;
        },
        21 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 16;
        },
        22 => {
            abi.fetches(3);
            continue :blk 28;
        },
        23 => {
            abi.fetches(13);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x38, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!math.cosDegCall(0x080032C3)) return;
            continue :blk 29;
        },
        24 => {
            abi.fetches(18);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x92, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[7]));
            continue :blk 16;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0xA4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 30;
        },
        27 => {
            abi.fetches(20);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        28 => {
            abi.fetches(10);
            rt.r[13] +%= 0x3C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        29 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x080032D9)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(14);
            rt.r[9] = rt.r[0];
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[9] = rt.r[3];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.sinDegCall(0x080032F1)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.r[8];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 21;
        },
        34 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 35;
        },
        35 => {
            abi.fetches(5);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x08003309)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(13);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.sinDegCall(0x0800331F)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x08003335)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(3);
            continue :blk 39;
        },
        39 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.cosDegCall(0x08003349)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x0800335D)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08003373)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = rt.r[13];
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x080033C8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[13];
            rt.r[1] +%= rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.r[2] +%= rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            if (!hw.drawDispatchCall(0x080033B5)) return;
            continue :blk 28;
        },
        else => unreachable,
    }
}

pub fn menuMapGenTerrainPassAAbi() callconv(.c) void {
    if (!abi.enter(0x08003E58)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x080040D0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!math.nextRngCall(0x08003ED5)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[9] = rt.r[2];
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[8] = rt.r[0];
            rt.r[7] = rt.r[8];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x1, true);
            rt.r[10] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08003EE5)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!math.nextRngCall(0x08003F23)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x080040D0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            rt.r[2] = abi.read32(0x080040D4);
            rt.r[8] = rt.r[2];
            rt.r[7] = abi.read32(0x080040D8);
            continue :blk 11;
        },
        8 => {
            abi.fetches(8);
            rt.r[6] = rt.r[10];
            rt.r[1] = abi.read32(0x080040D0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08003EEF)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[8] = rt.r[0];
            rt.r[7] = rt.r[8];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(25);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x2A);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[3] = abi.read32(0x080040DC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = rt.r[12];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 8;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08003EF9)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08003F33)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x32);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!math.nextRngCall(0x08003F71)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08003F05)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08003F3D)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 20;
        },
        18 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08003F15)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08003F47)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08003F7F)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        22 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08003F53)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08003F89)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08003F63)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080040D0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080040D4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x080040DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        27 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.readTileGridCall(0x08003FB1)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x08003FBB)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.nextRngCall(0x08003FCF)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 28;
        },
        33 => {
            abi.fetches(7);
            rt.r[8] = rt.r[0];
            rt.r[7] = rt.r[8];
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08003FE1)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[1] = rt.r[8];
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[1];
            rt.r[7] = rt.r[8];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        36 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08003FEB)) return;
            continue :blk 39;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x0800402D)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x32);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!math.nextRngCall(0x0800406B)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!math.nextRngCall(0x08003FF5)) return;
            continue :blk 42;
        },
        40 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08004037)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x32);
            continue :blk 44;
        },
        42 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!math.nextRngCall(0x08004001)) return;
            continue :blk 45;
        },
        43 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08004041)) return;
            continue :blk 46;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004079)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08004011)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x0800404D)) return;
            continue :blk 49;
        },
        47 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004083)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 35;
        },
        49 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x0800405D)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080040D0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080040D4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x080040DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        51 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 38;
        },
        52 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!map.terrain.readTileGridCall(0x080040AB)) return;
            continue :blk 54;
        },
        53 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        54 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x080040B5)) return;
            continue :blk 57;
        },
        55 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 56;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x32);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!math.nextRngCall(0x080040C9)) return;
            continue :blk 58;
        },
        57 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 53;
        },
        58 => {
            abi.fetches(6);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 59;
        },
        59 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080040EF)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080040F9)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapTileBufferZeroFillAbi, 0x08004103)) return;
            continue :blk 62;
        },
        62 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        63 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x13);
            if (!map.terrain.readTileGridCall(0x08004111)) return;
            continue :blk 65;
        },
        64 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 66;
            }
            continue :blk 67;
        },
        65 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xB4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x0800411D)) return;
            continue :blk 68;
        },
        66 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 67;
            }
            continue :blk 59;
        },
        67 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 69;
        },
        68 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 64;
        },
        69 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08004210);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 70;
            }
            continue :blk 71;
        },
        70 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x1, true);
            rt.r[10] = rt.r[3];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        71 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        72 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.nextRngCall(0x0800413F)) return;
            continue :blk 74;
        },
        73 => {
            abi.fetches(3);
            rt.r[6] = rt.r[10];
            continue :blk 69;
        },
        74 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x95, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        75 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x08004210);
            rt.r[9] = rt.r[2];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[6] << 1);
            rt.r[7] = abi.read32(0x08004214);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[5], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08004218);
            rt.r[8] = rt.r[1];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 77;
        },
        76 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            rt.r[0] = abi.read32(0x08004210);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 72;
            }
            continue :blk 73;
        },
        77 => {
            abi.fetches(11);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        78 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(map.render.mapTileGridAndMenuSyncAbi, 0x08004183)) return;
            continue :blk 79;
        },
        79 => {
            abi.fetches(15);
            rt.r[2] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 81;
            }
            continue :blk 80;
        },
        80 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!abi.call(map.render.mapTileGridAndMenuSyncAbi, 0x080041A5)) return;
            continue :blk 81;
        },
        81 => {
            abi.fetches(14);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        82 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(map.render.mapTileGridAndMenuSyncAbi, 0x080041C5)) return;
            continue :blk 83;
        },
        83 => {
            abi.fetches(14);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 84;
        },
        84 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(map.render.mapTileGridAndMenuSyncAbi, 0x080041E5)) return;
            continue :blk 76;
        },
        else => unreachable,
    }
}

pub fn menuMapGenTerrainPassBAbi() callconv(.c) void {
    if (!abi.enter(0x0800421C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x08004234);
            rt.r[9] = rt.r[2];
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x19);
            if (!math.nextRngCall(0x08004299)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = abi.read32(0x0800448C);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[1] << 1);
            rt.r[0] = abi.read32(0x08004490);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08004494);
            rt.r[12] = rt.r[1];
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.r[2] = rt.r[9];
            continue :blk 1;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x080042A7)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x19);
            if (!math.nextRngCall(0x080042E5)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x2A);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[3] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[7] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 6;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x080042B1)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.nextRngCall(0x080042BB)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x080042F3)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x5A);
            if (!math.nextRngCall(0x08004331)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.nextRngCall(0x080042C7)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x080042FD)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            rt.r[8] = rt.r[0];
            continue :blk 20;
        },
        18 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x080042D7)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x4);
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 23;
        },
        21 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        22 => {
            abi.fetches(4);
            if (!math.nextRngCall(0x08004307)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1D);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x0800433F)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004313)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x13);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x08004349)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08004323)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.readTileGridCall(0x08004371)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x0800437B)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.nextRngCall(0x0800438F)) return;
            continue :blk 35;
        },
        34 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 30;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[7];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x0800439F)) return;
            continue :blk 38;
        },
        37 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[7], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043A9)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043E7)) return;
            continue :blk 42;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!math.nextRngCall(0x08004425)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(3);
            continue :blk 44;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043F1)) return;
            continue :blk 45;
        },
        43 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 46;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043B3)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043FB)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004433)) return;
            continue :blk 49;
        },
        47 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043BF)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08004407)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x0800443D)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x080043CF)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuMapMinimapBorderWrapAbi, 0x08004417)) return;
            continue :blk 54;
        },
        52 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        53 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 37;
        },
        54 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        55 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!map.terrain.readTileGridCall(0x08004465)) return;
            continue :blk 57;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        57 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!abi.call(setup.menuTileGridFullRefreshAbi, 0x0800446F)) return;
            continue :blk 60;
        },
        58 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 59;
        },
        59 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        60 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 56;
        },
        else => unreachable,
    }
}

pub fn menuBootDrawFramePairBAbi() callconv(.c) void {
    if (!abi.enter(0x08000302)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            if (!abi.call(menuCopyAndDmaFrameTilesAbi, 0x0800030F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0800033C);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x0800032F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(menuDrawFrameHeaderAAbi, 0x08000333)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn menuBootNoopReturnAAbi() callconv(.c) void {
    if (!abi.enter(0x08000400)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000418);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuBackdropCopyModeAAbi() callconv(.c) void {
    if (!abi.enter(0x08000904)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0800092C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            if (!abi.call(menuBackdropDmaUpdateAbi, 0x0800091D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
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

pub fn menuClearSlotAndBootAbi() callconv(.c) void {
    if (!abi.enter(0x08000A3C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuBootFlowDispatchAbi, 0x08000A43)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(menuRebuildOverviewScreenAbi, 0x08000A47)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08000A68);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000A6C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08000A5F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08000A70);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn menuIndirectDispatchAAbi() callconv(.c) void {
    if (!abi.enter(0x08000E40)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08000E54);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08000EA4 => continue :blk 3,
                0x08000EA8 => continue :blk 4,
                0x08000EAC => continue :blk 5,
                0x08000EB0 => continue :blk 6,
                0x08000EB4 => continue :blk 7,
                0x08000EB8 => continue :blk 8,
                0x08000EBC => continue :blk 9,
                0x08000EC0 => continue :blk 10,
                0x08000EC4 => continue :blk 11,
                0x08000EC8 => continue :blk 12,
                0x08000ECC => continue :blk 13,
                0x08000ED0 => continue :blk 14,
                0x08000ED4 => continue :blk 15,
                0x08000ED8 => continue :blk 16,
                0x08000EE0 => continue :blk 2,
                0x08000EDC => continue :blk 17,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 18;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 18;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 18;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 18;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 18;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x6);
            continue :blk 18;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x7);
            continue :blk 18;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 18;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x9);
            continue :blk 18;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xA);
            continue :blk 18;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xB);
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xC);
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xD);
            continue :blk 18;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xE);
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x13);
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn menuIndirectDispatchBAbi() callconv(.c) void {
    if (!abi.enter(0x08000EE4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x88, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08000EF8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08001120 => continue :blk 4,
                0x080011DC => continue :blk 3,
                0x08001146 => continue :blk 9,
                0x0800116A => continue :blk 14,
                0x08001194 => continue :blk 19,
                0x080011BA => continue :blk 24,
                0x08001126 => continue :blk 5,
                0x0800114C => continue :blk 10,
                0x08001174 => continue :blk 15,
                0x0800119A => continue :blk 20,
                0x080011C4 => continue :blk 25,
                0x08001130 => continue :blk 6,
                0x08001154 => continue :blk 11,
                0x0800117A => continue :blk 16,
                0x080011A4 => continue :blk 21,
                0x080011CA => continue :blk 26,
                0x08001136 => continue :blk 7,
                0x0800115A => continue :blk 12,
                0x08001184 => continue :blk 17,
                0x080011AA => continue :blk 22,
                0x080011D4 => continue :blk 27,
                0x08001140 => continue :blk 8,
                0x08001164 => continue :blk 13,
                0x0800118A => continue :blk 18,
                0x080011B4 => continue :blk 23,
                0x080011DA => continue :blk 28,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.recompReturn(rt.r[14]); return;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE1);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800112C);
            continue :blk 3;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE6);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        7 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0800113C);
            continue :blk 3;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xEB);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        10 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08001150);
            continue :blk 3;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE5);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        12 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08001160);
            continue :blk 3;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xEA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        14 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08001170);
            continue :blk 3;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        16 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08001180);
            continue :blk 3;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE9);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        18 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08001190);
            continue :blk 3;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE2);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        20 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x080011A0);
            continue :blk 3;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE7);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        22 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x080011B0);
            continue :blk 3;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xEC);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        24 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x080011C0);
            continue :blk 3;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE3);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        26 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x080011D0);
            continue :blk 3;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xE8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 3;
        },
        28 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x080011E0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn menuTileCoordQueryAAbi() callconv(.c) void {
    if (!abi.enter(0x0800124C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08001280);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x08001284);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x08001288);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x7, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x13);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[2]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuTileCoordQueryBAbi() callconv(.c) void {
    if (!abi.enter(0x0800128C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x080012C4);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x080012C8);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x080012CC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x7, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[2]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuTileTableEntryStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0800135A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08001370);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080015A4 => continue :blk 2,
                0x080015E4 => { continue :blk 1; },
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x21, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x30, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(menuTileGridDispatchCoreAbi, 0x080015BF)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            continue :blk 10;
        },
        13 => {
            abi.fetches(3);
            continue :blk 9;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 12;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn menuRebuildOverviewScreenAbi() callconv(.c) void {
    if (!abi.enter(0x08002CD4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuOverviewRenderCompositeAbi, 0x08002CDB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08002CF8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(menuPanelCompositeUpdateAbi, 0x08002CF5)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(menuPanelSpawnAndDrawAbi, 0x08002D01)) return;
            continue :blk 2;
        },
        6 => {
            abi.fetches(3);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuDrawDigitsOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x08003602)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xE);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0800360D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0800361D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuClearProcSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x08003714)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x08003734);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x6);
            rt.r[0] = abi.read32(0x08003738);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0800372B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuClearProcSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x0800373C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0800375C);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x08003760);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08003753)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuBootTextLookupAbi() callconv(.c) void {
    if (!abi.enter(0x0800028C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[2] = abi.read32(0x080002D4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write32(rt.r[1] +% 0xC, rt.r[0]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(setup.menuInitWorkspaceWrapAbi, 0x080002C1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080002D8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080002DC);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080002CF)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn menuBootDrawFramePairAAbi() callconv(.c) void {
    if (!abi.enter(0x080002F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08000338);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            if (!abi.call(menuCopyAndDmaFrameTilesAbi, 0x0800030F)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0800033C);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x0800032F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(menuDrawFrameHeaderAAbi, 0x08000333)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn menuEnterMainLoopModeAbi() callconv(.c) void {
    if (!abi.enter(0x08000802)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(crt.setMainLoopMode, 0x08000813)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(crt.setMainLoopMode, 0x08000859)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 7;
        },
        9 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 6;
        },
        10 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn menuSyncMapCursorStateAbi() callconv(.c) void {
    if (!abi.enter(0x08000874)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x080008B4);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = abi.read16(rt.r[3] +% 0x24);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            if (!abi.call(map.render.mapRenderCursorStateSyncAbi, 0x080008D3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x080008B8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x080008BC);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x080008C0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[3] +% 0x2A);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x65, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn menuPlaySfxAndSyncCursorAbi() callconv(.c) void {
    if (!abi.enter(0x080008E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            if (!sound.playSfxCall(0x65, 0x080008ED)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000920);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            if (!abi.call(map.render.mapRenderCursorStateSyncAbi, 0x0800093D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000924);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x08000928);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(menuBackdropDmaUpdateAbi, 0x08000941)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0800092C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            if (!abi.call(menuBackdropDmaUpdateAbi, 0x0800091D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn menuInitTerrainAndHudAbi() callconv(.c) void {
    if (!abi.enter(0x08000A74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x08000AB4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(map.terrain.initDefaultTerrainLookupTable, 0x08000A83)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000ABC);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08000AC0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            if (!abi.call(ui.hud.initHudPanelState, 0x08000AAD)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08000AB8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0xC, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[4]));
            if (!abi.call(menuBuildRandomMapGridAbi, 0x08000A9B)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuTileGridDispatchCoreAbi() callconv(.c) void {
    if (!abi.enter(0x08000DAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000DD4);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[6] = abi.read32(0x08000DFC);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[4] = abi.read32(0x08000E00);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn menuStateBufferInitAbi() callconv(.c) void {
    if (!abi.enter(0x08001924)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08001954);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[4], 0x3F);
            rt.r[3] = abi.read32(0x08001988);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[4], 0x1F);
            rt.r[3] = abi.read32(0x08001958);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[5] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[5] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x12, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0xD, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn menuEnqueueUiTilesetDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08002B50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08002BA8);
            rt.r[1] = abi.read32(0x08002BAC);
            abi.setRegNz(&rt.r[2], 0x8C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            if (!dma.enqueueOrCopyAbiCall(0x08002B5F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08002BB0);
            rt.r[1] = abi.read32(0x08002BB4);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.enqueueOrCopyAbiCall(0x08002B6B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08002BB8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[2] = abi.read32(0x08002BBC);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08002BC4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08002B87)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08002BC0);
            continue :blk 3;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002BC8);
            rt.r[1] = abi.read32(0x08002BCC);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08002B91)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002BD0);
            rt.r[1] = abi.read32(0x08002BD4);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.enqueueOrCopyAbiCall(0x08002B9B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002BD8);
            rt.r[1] = abi.read32(0x08002BDC);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.enqueueOrCopyAbiCall(0x08002BA5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuTitleBootTransitionAbi() callconv(.c) void {
    if (!abi.enter(0x08002DEC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[1] = abi.read32(0x08002E4C);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x08002DFB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[2], 0xB);
            abi.setRegNz(&rt.r[3], 0x11);
            if (!abi.call(state.init.stateDrawFramedWindowBoxAAbi, 0x08002E07)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(proc.bgControlShadowSetAbi, 0x08002E0D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x08002E50);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read32(0x08002E54);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x08002E58);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x08002E2F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            legacy_clusters.ldmRegs(5, &.{ 1 });
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[0] = abi.read32(0x08002E5C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x08002E60);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.enqueueOrCopyAbiCall(0x08002E3F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuStepTrigSpriteAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08003332)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.cosDegCall(0x08003349)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x0800335D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08003373)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = rt.r[13];
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x080033C8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[13];
            rt.r[1] +%= rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.r[2] +%= rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            if (!hw.drawDispatchCall(0x080033B5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x3C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawFrameHeaderAAbi() callconv(.c) void {
    if (!abi.enter(0x080033CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x0800343C);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x8);
            if (!abi.call(crt.cMemcpy, 0x080033E3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[10] = rt.r[1];
            rt.r[7] = rt.r[13];
            rt.r[2] = abi.read32(0x08003440);
            rt.r[9] = rt.r[2];
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.r[1] +%= rt.r[9];
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(menuTextScratchResetAbi, 0x08003413)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 28);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08003425)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x11);
            rt.r[8] +%= rt.r[2];
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawFrameHeaderBAbi() callconv(.c) void {
    if (!abi.enter(0x08003402)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.r[1] +%= rt.r[9];
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(menuTextScratchResetAbi, 0x08003413)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 28);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08003425)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x11);
            rt.r[8] +%= rt.r[2];
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            continue :blk 0;
        },
        5 => {
            abi.fetches(6);
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuCopyAndDmaFrameTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08003444)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[1] = abi.read32(0x08003494);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x08003453)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x08003498);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read32(0x0800349C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x080034A0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x08003477)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            legacy_clusters.ldmRegs(5, &.{ 1 });
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[0] = abi.read32(0x080034A4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x080034A8);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.enqueueOrCopyAbiCall(0x08003487)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawDigitsDispatchAAbi() callconv(.c) void {
    if (!abi.enter(0x080035CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = abi.read32(0x08003624);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], 0xCE);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08003628);
            abi.setRegNz(&rt.r[5], 0xD0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xE);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x080035EF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 1;
        },
        3 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x0800362C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x18);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x080035FB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x18, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xE);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0800360D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0800361D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawDigitsDispatchBAbi() callconv(.c) void {
    if (!abi.enter(0x08003630)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[1] = abi.read32(0x08003658);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0xD0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x20);
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x080036A0);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x08003699)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(menuDrawDigitsDispatchAAbi, 0x0800369D)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn menuMapTileOverlayWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08003C70)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08003CC8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x08003CC8);
            abi.setRegNz(&rt.r[6], rt.r[7] << 1);
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.r[7] = rt.r[8];
            continue :blk 1;
        },
        6 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x08003CCC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08003CD0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(menuMapTileOverlayStepAbi, 0x08003CA9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn menuMapGenFinishBorderAbi() callconv(.c) void {
    if (!abi.enter(0x08004554)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuMapMinimapBorderStepAbi, 0x0800455B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x08004584);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[13];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] +%= rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 0;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08004584);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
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
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuBootFlowDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0800020C)) return;
    abi.fetches(8);
    abi.pushLr();
    const mode = abi.read16(abi.read32(abi.read32(0x08000224)) +% 4);
    rt.r[0] = mode;
    rt.cpuSub(null, mode, 9, true);
    if (!(rt.CPU_C and !rt.CPU_Z)) {
        abi.fetches(7);
        abi.setRegNz(&rt.r[0], mode << 2);
        rt.r[1] = abi.read32(0x08000228);
        rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
        const target = abi.read32(rt.r[0]);
        rt.r[0] = target;
        switch (target & ~@as(u32, 1)) {
            0x08000254 => {
                abi.fetches(4);
                if (!abi.call(menuBootTextLookupAbi, 0x08000259)) return;
                abi.fetches(3);
            },
            0x0800025A => {
                abi.fetches(4);
                if (!abi.call(menuMapCameraStepAAbi, 0x0800025F)) return;
                abi.fetches(3);
            },
            0x08000260 => {
                abi.fetches(4);
                if (!abi.call(setup.menuSetupVersusScreenAAbi, 0x08000265)) return;
                abi.fetches(3);
            },
            0x08000266 => {
                abi.fetches(4);
                if (!abi.call(setup.menuBuildFieldSetupScreenAbi, 0x0800026B)) return;
                abi.fetches(3);
            },
            0x0800026C => {
                abi.fetches(4);
                if (!abi.call(menuCampaignSelectInitAbi, 0x08000271)) return;
                abi.fetches(3);
            },
            0x08000272 => {
                abi.fetches(4);
                if (!abi.call(menuBootFlagZeroAbi, 0x08000277)) return;
                abi.fetches(3);
            },
            0x08000278 => {
                abi.fetches(4);
                if (!abi.call(menuBootDrawFramePairAAbi, 0x0800027D)) return;
            },
            0x0800027C => {},
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }
    abi.fetches(4);
    const lr = abi.popReg();
    rt.r[0] = lr;
    rt.r[15] = lr;
    rt.recompReturn(lr);
}

