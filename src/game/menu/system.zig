//! Title screen, menus, sound cues, and pre-battle UI initialization.

const std = @import("std");
const rt = @import("runtime");
const clusters = @import("../clusters.zig");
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
    if (!abi.call(battle.fx.linkFxIrqHookStateResetAbi, pools.ret_st0)) return;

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
    if (!abi.call(ui.dialogs.uiDlgDmaPaletteUpload11Abi, pools.ret_46e00)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(ui.dialogs.uiDlgDmaPaletteUpload10Abi, pools.ret_43c64)) return;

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
        if (!abi.call(ui.credits.uiDlgCreditsGalleryStep100Abi, pools.ret_sub)) return;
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
        if (!abi.call(ui.world_map.uiDlgProcSpawn23Abi, 0x08076C9F)) return;
        abi.fetches(4);
        if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x08076CA3)) return;
        abi.fetches(8);
        rt.r[0] = 7;
        rt.r[1] = 0xF0 << 1;
        rt.r[2] = 0xF;
        rt.updateNz(0xF);
        if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, 0x08076CAF)) return;
        abi.fetches(4);
        if (!abi.call(ui.credits.uiDlgCreditsGalleryStep96Abi, 0x08076CB3)) return;
        abi.fetches(4);
        if (!abi.call(ui.credits.uiDlgCreditsGalleryStep90Abi, 0x08076CB7)) return;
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
    abi.popReturnTo(0);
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
    abi.popReturnTo(0);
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
    if ((rt.r[0] & abi.read16(rt.r[1])) == 0) {
        abi.write16(rt.r[2] +% 0x2, 0x50);
        abi.write32(rt.r[2] +% 0xC, 0xA);
    }
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuBackdropCopyModeBAbi() callconv(.c) void {
    if (!abi.enter(0x08000908)) return;
    const off: i32 = @as(i16, @bitCast(abi.read16(rt.r[3] +% 0x8)));
    const idx = abi.read16(rt.r[1]) +% @as(u32, @bitCast(off));
    rt.r[0] = abi.read8(rt.r[2] +% abi.read32(0x0800092C) +% idx);
    _ = abi.call(menuBackdropDmaUpdateAbi, 0x0800091D);
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuBackdropCopyModeCAbi() callconv(.c) void {
    if (!abi.enter(0x08000930)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(rt.r[3] +% 0x8)))));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(rt.r[3] +% 0xA)))));
    _ = abi.call(map.viewport.mapRenderCursorStateSyncAbi, 0x0800093D);
    _ = abi.call(menuBackdropDmaUpdateAbi, 0x08000941);
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuDmaCopyBlockAAbi() callconv(.c) void {
    if (!abi.enter(0x080009FC)) return;
    rt.r[1] = abi.read32(0x08000A14);
    rt.r[2] = 0x8C << 3;
    _ = dma.enqueueOrCopyAbiCall(0x08000A07);
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuDmaCopyBlockBAbi() callconv(.c) void {
    if (!abi.enter(0x08000A02)) return;
    _ = dma.enqueueOrCopyAbiCall(0x08000A07);
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuStateResetHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08000D34)) return;
    var ptr = rt.r[0];
    var count: i32 = @bitCast(rt.r[1]);
    while (count > 0) : (count -= 1) {
        abi.write8(ptr, 0);
        ptr +%= 1;
    }
    rt.recompReturn(rt.r[14]);
}

pub fn menuTextScratchResetAbi() callconv(.c) void {
    if (!abi.enter(0x08001904)) return;
    const target = rt.r[0];
    var table = abi.read32(0x0800190C);
    var result: u32 = 0xE;
    while (true) {
        const entry = abi.read8(table);
        if (entry == target) {
            result = abi.read8(table +% 0x1);
            break;
        }
        if (entry == 0xFF) break;
        table +%= 0x2;
    }
    rt.r[0] = result;
    rt.recompReturn(rt.r[14]);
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
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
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
    var next_val: i32 = @as(i32, @bitCast(rt.r[0])) - 1;
    if (next_val <= 0) {
        next_val = 0;
        rt.r[0] = abi.read8(abi.read32(0x08003760));
        _ = abi.call(proc.procSlotFlagsClearBit1Abi, 0x08003753);
    }
    abi.write16(rt.r[5], @truncate(@as(u32, @bitCast(next_val))));
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn mapSelectConfirmTail() void {
    if ((rt.r[7] & 0x8) != 0) {
        rt.r[0] = 0x5;
        _ = abi.call(crt.setMainLoopMode, 0x08000795);
    }
    if (abi.read8(abi.read32(abi.read32(0x080007A8)) +% 0x6A) != 0) {
        _ = abi.call(sound.playSignedSfxAbi, 0x080007A7);
    } else if (rt.r[8] != 0) {
        _ = sound.playSfxCall(rt.asrConst(rt.r[8] << 16, 16), 0x080007BB);
    }
    const ptr1 = abi.read32(0x08000814);
    const s3 = abi.read32(ptr1);
    const v11: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s3 +% 0x11)))));
    if (v11 > 0) {
        abi.write8(s3 +% 0x11, @truncate(@as(u32, @bitCast(v11 - 1))));
        const s1 = abi.read32(ptr1);
        if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(s1 +% 0x11))))) == 0) {
            abi.write16(s1, @truncate(abi.read32(0x08000818) & abi.read16(s1)));
        }
    }
    if ((abi.read16(abi.read32(abi.read32(0x0800081C)) +% 0x10) & 0xF) == 0 and
        (abi.read32(abi.read32(0x08000820)) & abi.read32(0x08000824)) == 0)
    {
        const f4 = abi.read16(abi.read32(abi.read32(0x08000828)) +% 0x4);
        if ((f4 & 0x4) != 0) {
            rt.r[0] = 0x3;
            _ = abi.call(crt.setMainLoopMode, 0x08000813);
        } else {
            const masked = f4 & abi.read32(0x08000840);
            if (masked == 0x100 or masked == 0x200) {
                abi.write8(abi.read32(ptr1) +% 0x7, if (masked == 0x100) 0 else 1);
                rt.r[0] = 0x2;
                _ = abi.call(crt.setMainLoopMode, 0x08000859);
            } else {
                const st = abi.read32(ptr1);
                const src = abi.read32(0x08000870);
                abi.write16(st +% 0x8, @truncate(abi.read16(src)));
                abi.write16(st +% 0xA, @truncate(abi.read16(src +% 0x2)));
            }
        }
    }
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuMapSelectConfirmAAbi() callconv(.c) void {
    if (!abi.enter(0x0800070C)) return;
    _ = sound.playSfxCall(0x68, 0x08000713);
    rt.r[2] = abi.read32(0x08000744);
    const base = abi.read32(rt.r[2]);
    abi.write8(base +% 0x58, @truncate(abi.read8(base +% 0x58) +% 1));
    abi.write8(base +% 0x59, 0xC);
    const step_ptr = abi.read32(rt.r[2]) +% 0x58;
    const v58: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(step_ptr)))));
    if (v58 > 0x31) {
        abi.write8(step_ptr, 0);
        _ = abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D);
    }
    mapSelectConfirmTail();
}

pub fn menuMapSelectConfirmBAbi() callconv(.c) void {
    if (!abi.enter(0x08000714)) return;
    const base = abi.read32(rt.r[2]);
    abi.write8(base +% 0x58, @truncate(abi.read8(base +% 0x58) +% 1));
    abi.write8(base +% 0x59, 0xC);
    const step_ptr = abi.read32(rt.r[2]) +% 0x58;
    const v58: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(step_ptr)))));
    if (v58 > 0x31) {
        abi.write8(step_ptr, 0);
        _ = abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D);
    }
    mapSelectConfirmTail();
}

pub fn menuMapSelectConfirmCAbi() callconv(.c) void {
    if (!abi.enter(0x08000742)) return;
    const flag2 = abi.read16(abi.read32(abi.read32(0x08000764)) +% 0x4) & 0x2;
    if (flag2 != 0) {
        _ = abi.call(setup.menuCacheModeFactionValuesAbi, 0x0800075F);
        _ = abi.call(menuSyncMapCursorStateAbi, 0x08000763);
    } else {
        const p4 = abi.read32(0x080007A8);
        const s = abi.read32(p4);
        const cur: u8 = @truncate(abi.read8(s +% 0x59));
        abi.write8(s +% 0x59, cur -% 1);
        if (@as(i8, @bitCast(cur)) <= 0) {
            abi.write8(abi.read32(p4) +% 0x59, 0);
            abi.write8(abi.read32(p4) +% 0x58, 0);
        }
    }
    mapSelectConfirmTail();
}

pub fn menuBackdropDmaUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08000948)) return;
    const saved_lr = rt.r[14];
    const input = rt.r[0];
    const p5 = abi.read32(0x0800099C);
    const s = abi.read32(p5);
    const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(s +% 0x7))));

    if (f7 == 0) {
        rt.r[0] = input;
        _ = abi.call(menuStateBufferInitAbi, 0x0800095F);
        const idx: i32 = @bitCast(rt.r[0]);
        const v36 = if (idx >= 4) idx - 4 else idx + 10;
        abi.write8(abi.read32(p5) +% 0x36, @truncate(@as(u32, @bitCast(v36))));
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(@as(u8, @truncate(abi.read8(abi.read32(p5) +% 0x7)))))));
        rt.r[1] = input;
        _ = abi.call(setup.menuVersusIndirectStepAbi, 0x0800097D);
        const s3 = abi.read32(p5);
        const v3a: i32 = @as(i16, @bitCast(abi.read16(s3 +% 0x3A)));
        const row = if (v3a + 4 > 9) v3a - 6 else v3a + 4;
        const val = abi.read16(abi.read32(0x080009A0) +% @as(u32, @bitCast(row * 28)) +% 0x4);
        abi.write16(s3 +% 0x2A, @truncate(val));
    } else {
        if (input != 0x19) {
            abi.write8(s +% 0x2F, @truncate(rt.asrConst(input, 6) +% 1));
        }
        rt.r[0] = input;
        _ = abi.call(menuStateBufferInitAbi, 0x080009B7);
        const idx: i32 = @bitCast(rt.r[0]);
        const v38 = if (idx >= 3) idx - 3 else idx + 16;
        abi.write8(abi.read32(p5) +% 0x38, @truncate(@as(u32, @bitCast(v38))));
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(@as(u8, @truncate(abi.read8(abi.read32(p5) +% 0x7)))))));
        rt.r[1] = input;
        _ = abi.call(setup.menuVersusIndirectStepAbi, 0x080009D5);
        const s3 = abi.read32(p5);
        const v3a: i32 = @as(i16, @bitCast(abi.read16(s3 +% 0x3A)));
        const row = if (v3a + 3 > 7) v3a - 5 else v3a + 3;
        const tbl_val = abi.read16(abi.read32(0x08000A0C) +% @as(u32, @bitCast(row * 28)) +% 0x4);
        abi.write16(s3 +% 0x24, @truncate((tbl_val & 0x3F) | (input & 0xC0)));
    }

    rt.r[0] = abi.read32(0x08000A10);
    rt.r[1] = abi.read32(0x08000A14);
    rt.r[2] = 0x8C << 3;
    _ = dma.enqueueOrCopyAbiCall(0x08000A07);
    rt.recompReturn(saved_lr);
}

pub fn menuCursorBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08000C78)) return;
    const map_info = abi.read32(abi.read32(0x08000C9C));
    if ((abi.read16(map_info +% 0x10) & 0xF) != 0) {
        rt.r[0] = 0;
        rt.recompReturn(rt.r[14]);
        return;
    }

    const dpad = (abi.read16(abi.read32(abi.read32(0x08000D24)) +% 0x2) >> 4) & 0xF;
    const cur_pos_ptr = abi.read32(0x08000D28);
    const delta_tbl = abi.read32(0x08000D2C);
    const screen_pos_ptr = abi.read32(0x08000D30);
    var sfx: u32 = 0;

    const dx: i32 = @as(i16, @bitCast(abi.read16(delta_tbl +% dpad * 4)));
    const next_x = @as(i32, @intCast(abi.read16(cur_pos_ptr))) + dx;
    if (next_x >= 0 and next_x < @as(i32, @intCast(abi.read16(map_info)))) {
        abi.write16(screen_pos_ptr, @truncate(abi.read16(screen_pos_ptr) +% @as(u32, @bitCast(dx << 2))));
        abi.write16(cur_pos_ptr, @truncate(@as(u32, @bitCast(next_x))));
        if (dx != 0) sfx = 0x6A;
    }

    const dy: i32 = @as(i16, @bitCast(abi.read16(delta_tbl +% dpad * 4 +% 0x2)));
    const next_y = @as(i32, @intCast(abi.read16(cur_pos_ptr +% 0x2))) + dy;
    if (next_y >= 0 and next_y < @as(i32, @intCast(abi.read16(map_info +% 0x2)))) {
        abi.write16(screen_pos_ptr +% 0x2, @truncate(abi.read16(screen_pos_ptr +% 0x2) +% @as(u32, @bitCast(dy << 2))));
        abi.write16(cur_pos_ptr +% 0x2, @truncate(@as(u32, @bitCast(next_y))));
        if (dy != 0) sfx = 0x6A;
    }

    rt.r[0] = sfx;
    rt.recompReturn(rt.r[14]);
}

pub fn menuDrawDigitsAndPanelCAbi() callconv(.c) void {
    if (!abi.enter(0x08002006)) return;
    const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(rt.r[2] +% 0x7))));
    const f3e: i16 = @bitCast(@as(u16, @truncate(abi.read16(rt.r[2] +% 0x3E))));
    if (f7 == 0) {
        var clear_flag = f3e != 0;
        if (!clear_flag) {
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x0800201D);
            clear_flag = rt.r[0] == 0;
        }
        if (clear_flag) {
            abi.write8(abi.read32(rt.r[5]) +% 0x64, 0x50);
        }
    } else if (f3e != 0 or abi.read16(rt.r[2] +% 0x24) == 0x19) {
        abi.write8(rt.r[4], 0x50);
    }

    const p4 = abi.read32(0x080020B8);
    const x_val = rt.asrConst(@as(u32, abi.read16(abi.read32(p4) +% 0x60)) << 16, 20);
    const mask = abi.read32(0x080020BC);
    const y_shifted = rt.r[6] << 16;
    rt.r[0] = x_val & mask;
    rt.r[1] = rt.asrConst(y_shifted, 16);
    rt.r[2] = abi.read32(0x080020C0);
    rt.r[3] = 0xD0 << 8;
    _ = hw.drawDispatchCall(0x0800208F);

    const s = abi.read32(p4);
    const s_f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(s +% 0x7))));
    rt.r[0] = (x_val +% 0x1A) & mask;
    rt.r[1] = y_shifted >> 16;
    if (s_f7 == 0) {
        const n: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% 0x12)))));
        rt.r[2] = @bitCast(0x3C - n);
        _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020AD);
    } else {
        const off2f: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% 0x2F)))));
        const n: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% @as(u32, @bitCast(off2f)) +% 0x12)))));
        rt.r[2] = @bitCast(0x32 - n);
        _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020E5);
    }

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn panelDmaDrawTail(x: u32, p2: u32, arg0: u32, table_addr: u32, idx: u32, comptime call_pc: u32) void {
    var y = (p2 & 0xFF) | 0x400;
    if (arg0 != 0) y |= 0x100;
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = abi.read32(abi.read32(table_addr) +% (idx << 2));
    rt.r[3] = 0x1000;
    _ = hw.drawDispatchCall(call_pc);
}

pub fn menuPanelDmaDrawCAbi() callconv(.c) void {
    if (!abi.enter(0x08002532)) return;
    const tbl_v = abi.read16(rt.r[0] +% rt.r[1] +% rt.r[2]);
    rt.r[0] = (tbl_v << 7) +% abi.read32(0x08002578);
    rt.r[1] = (abi.read32(rt.r[5] +% abi.read32(0x0800257C)) << 5) +% abi.read32(0x08002580);
    rt.r[2] = 0x80;
    _ = dma.enqueueOrCopyAbiCall(0x08002551);

    const slot_off = abi.read8((0x68 *% rt.r[4]) +% abi.read32(abi.read32(0x08002584)) +% 0x1A);
    rt.r[0] = ((slot_off -% 1) << 5) +% abi.read32(0x08002588);
    rt.r[1] = 0xB0 << 2;
    rt.r[2] = 0x20;
    _ = dma.copyPaletteCall(0x0800256F);

    var x = rt.r[8] & abi.read32(0x08002614);
    if (abi.read32(rt.r[13] +% 0x24) != 0) x |= 0x1000;
    var y = ((rt.r[9] +% 0x10) & 0xFF) | 0x400;
    if (abi.read32(rt.r[13] +% 0x20) != 0) y |= 0x100;
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = abi.read32(rt.r[5] +% abi.read32(0x08002648));
    rt.r[3] = if (rt.r[6] == 0x19) (0xE0 << 8) else (0x6 << 12);
    _ = hw.drawDispatchCall(0x08002657);

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuPanelDmaDrawDAbi() callconv(.c) void {
    if (!abi.enter(0x08002664)) return;
    const saved_lr = rt.r[14];
    const p0 = rt.r[0];
    const p1 = rt.r[1];
    const p2 = rt.r[2];
    const arg0 = abi.read32(rt.r[13]);
    const arg4 = abi.read32(rt.r[13] +% 0x4);
    rt.r[0] = rt.r[3];
    _ = abi.call(menuIndirectDispatchAAbi, 0x08002673);
    const idx3 = rt.r[0];
    const v2 = if (p0 == 0) abi.read32(0x080026D0) else (((p0 -% 1) *% 6) +% abi.read32(0x08002688));
    if (arg4 != 0) {
        rt.r[0] = (abi.read16(abi.read32(0x080026D4) +% (idx3 << 2)) << 5) +% abi.read32(0x080026D8);
        rt.r[1] = (v2 << 5) +% abi.read32(0x080026DC);
        rt.r[2] = 0xC0;
        _ = dma.enqueueOrCopyAbiCall(0x080026AF);
    }
    panelDmaDrawTail(abi.read32(0x080026E0) & p1, p2, arg0, 0x08002700, p0, 0x080026FB);
    rt.recompReturn(saved_lr);
}

pub fn menuPanelDmaDrawEAbi() callconv(.c) void {
    if (!abi.enter(0x08002704)) return;
    const saved_lr = rt.r[14];
    const p0 = rt.r[0];
    const p1 = rt.r[1];
    const p2 = rt.r[2];
    const p3 = rt.r[3] & 0x3F;
    const arg0 = abi.read32(rt.r[13]);
    const arg4 = abi.read32(rt.r[13] +% 0x4);
    if (arg4 != 0) {
        if (p0 == 0) {
            rt.r[0] = if (p3 == 0x19) abi.read32(0x08002748) else ((abi.read16(abi.read32(0x08002730) +% (p3 << 2)) << 5) +% abi.read32(0x08002734));
            rt.r[1] = abi.read32(0x0800274C);
            rt.r[2] = 0x100;
            _ = dma.enqueueOrCopyAbiCall(0x08002745);
        } else {
            rt.r[0] = if (p3 == 0x19) abi.read32(0x080027AC) else ((abi.read16(abi.read32(0x08002764) +% (p3 << 2)) << 5) +% abi.read32(0x08002768));
            rt.r[1] = ((((p0 -% 1) << 3) +% abi.read32(0x080027B0)) << 5) +% abi.read32(0x080027B4);
            rt.r[2] = 0x100;
            _ = dma.enqueueOrCopyAbiCall(0x08002785);
        }
    }
    const x_off: u32 = if (p3 != 0x19) @bitCast(@as(i32, -4)) else 0;
    panelDmaDrawTail((p1 +% x_off) & abi.read32(0x080027B8), p2, arg0, 0x080027D8, p0, 0x080027D3);
    rt.recompReturn(saved_lr);
}

inline fn enqueuePoolDma(src_pool: u32, dst_pool: u32, size: u32, comptime ret_pc: u32) void {
    rt.r[0] = abi.read32(src_pool);
    rt.r[1] = abi.read32(dst_pool);
    rt.r[2] = size;
    _ = dma.enqueueOrCopyAbiCall(ret_pc);
}

pub fn menuPanelSpawnAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08002960)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0xC;

    const r4_ptr = abi.read32(0x080029C0);
    if ((abi.read16(abi.read32(r4_ptr)) & 0x10) != 0) {
        rt.r[0] = 0x78;
        rt.r[1] = abi.read32(0x080029C4);
        rt.r[2] = abi.read32(0x080029C8);
        rt.r[3] = 0;
        _ = hw.drawDispatchCall(0x08002985);

        const s2 = abi.read32(r4_ptr);
        if (abi.read16(s2 +% 0x2) == 0x33) {
            const v3a: i32 = @as(i16, @bitCast(abi.read16(s2 +% 0x3A)));
            const row = if (v3a + 3 > 7) v3a - 5 else v3a + 3;
            const f4 = abi.read16(abi.read32(0x080029CC) +% @as(u32, @bitCast(row * 28)) +% 0x4);
            if (f4 == 0x19) {
                _ = abi.call(setup.menuReleaseSlotHandleAbi, 0x080029D5);
            } else if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(s2 +% 0x6B))))) == -1) {
                _ = abi.call(setup.menuSpawnSlotRecordHandleAbi, 0x080029BD);
            }
        }
    }

    var idx: i32 = @as(i16, @bitCast(abi.read16(abi.read32(abi.read32(0x08002A94)) +% 0x3A)));
    var offset: i32 = idx * 28;
    const table = abi.read32(0x08002A98);
    var count: i32 = 7;
    while (count >= 0) : (count -= 1) {
        const entry = table +% @as(u32, @bitCast(offset));
        offset += 0x1C;
        idx += 1;
        if (idx > 7) {
            offset -= 0xE0;
            idx -= 8;
        }
        var flags = abi.read32(entry);
        if ((flags & 0x1) == 0) continue;

        if ((flags & 0x80) == 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 0x6)))) + 1);
            rt.r[1] = rt.asrConst(abi.read32(entry +% 0xC), 8) -% 4;
            rt.r[2] = rt.asrConst(abi.read32(entry +% 0x10), 8) +% 0x21;
            rt.r[3] = abi.read16(entry +% 0x4);
            abi.write32(rt.r[13], flags & 0x20);
            abi.write32(rt.r[13] +% 0x4, abi.read32(entry) & 0x8);
            _ = abi.call(menuPanelDmaDrawEAbi, 0x08002A39);
            flags = abi.read32(entry);
        }

        if ((flags & 0x40) == 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 0x6)))) + 1);
            rt.r[1] = rt.asrConst(abi.read32(entry +% 0xC), 8);
            rt.r[2] = rt.asrConst(abi.read32(entry +% 0x10), 8);
            rt.r[3] = abi.read16(entry +% 0x4);
            abi.write32(rt.r[13], flags & 0x10);
            abi.write32(rt.r[13] +% 0x4, abi.read32(entry) & 0x100);
            abi.write32(rt.r[13] +% 0x8, abi.read32(entry) & 0x8);
            _ = abi.call(menuPanelDmaDrawBAbi, 0x08002A6F);
            abi.write32(entry, abi.read32(entry) & ~@as(u32, 0x8));
        }
    }

    rt.r[13] +%= 0xC;
    rt.recompReturn(saved_lr);
}

pub fn menuEnqueueBackdropDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08002BE0)) return;
    const saved_lr = rt.r[14];
    enqueuePoolDma(0x08002C68, 0x08002C6C, 0x8C << 3, 0x08002BEF);

    const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(abi.read32(abi.read32(0x08002C70)) +% 0x7))));
    const src_pool: u32 = if (f7 == 0) 0x08002C78 else 0x08002C74;
    enqueuePoolDma(src_pool, 0x08002C7C, 0x80, 0x08002C0B);

    const sz400 = @as(u32, 0x80) << 2;
    enqueuePoolDma(0x08002C80, 0x08002C84, sz400, 0x08002C19);
    enqueuePoolDma(0x08002C88, 0x08002C8C, 0x20, 0x08002C23);
    enqueuePoolDma(0x08002C90, 0x08002C94, 0x20, 0x08002C2D);
    enqueuePoolDma(0x08002C98, 0x08002C9C, 0x80, 0x08002C37);
    enqueuePoolDma(0x08002CA0, 0x08002CA4, 0x40, 0x08002C41);
    enqueuePoolDma(0x08002CA8, 0x08002CAC, 0x40, 0x08002C4B);
    enqueuePoolDma(0x08002CB0, 0x08002CB4, sz400, 0x08002C55);
    enqueuePoolDma(0x08002CB8, 0x08002CBC, 0xC0 << 1, 0x08002C61);
    rt.recompReturn(saved_lr);
}

pub fn menuDrawStatsDigitsPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08002D04)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x38;

    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x08002DD8);
    rt.r[2] = 0x28;
    _ = abi.call(crt.cMemcpy, 0x08002D1B);

    const st = abi.read32(abi.read32(0x08002DDC));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(st +% 0x46)))));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(st +% 0x48)))));
    rt.r[2] = abi.read32(0x08002DE0);
    rt.r[3] = 0xD0 << 8;
    _ = hw.drawDispatchCall(0x08002D37);

    const mask = abi.read32(0x08002DE4);
    const tile_tbl = abi.read32(0x08002DE8);
    var buf_idx: u32 = 0;
    var row_y: u32 = 0x13;
    var outer: u32 = 0;
    while (outer < 5) : (outer += 1) {
        var col_x: u32 = 0x4C;
        var inner: u32 = 0;
        while (inner < 4) : (inner += 1) {
            const val = abi.read16(rt.r[13] +% (buf_idx << 1));
            rt.r[0] = val;
            _ = abi.call(map.minimap.mapMinimapBoundsCheckAbi, 0x08002D7B);
            rt.r[2] = rt.r[0];
            rt.r[0] = (col_x +% 0x8) & mask;
            rt.r[1] = row_y +% 0x12 +% 0x400;
            _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x08002D87);

            rt.r[0] = val;
            _ = abi.call(menuTextScratchResetAbi, 0x08002D9F);
            rt.r[3] = (rt.r[0] << 28) >> 16;
            rt.r[0] = col_x & mask;
            rt.r[1] = row_y | 0x400;
            rt.r[2] = abi.read32(tile_tbl +% ((inner + 1) << 2));
            _ = hw.drawDispatchCall(0x08002DB1);

            col_x +%= 0x14;
            buf_idx +%= 1;
        }
        row_y +%= 0x19;
    }

    rt.r[13] +%= 0x38;
    rt.recompReturn(saved_lr);
}

pub fn menuDrawTrigBadgeBAbi() callconv(.c) void {
    if (!abi.enter(0x08003302)) return;
    rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
    _ = math.divSigned32Call(0x08003309);
    const div0 = rt.asrConst(rt.r[0] << 16, 16);

    const off38 = abi.read32(rt.r[13] +% 0x38);
    rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% 0x92 +% off38));
    _ = math.sinDegCall(0x0800331F);
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    const s7 = abi.read32(rt.r[7]);
    rt.r[1] = rt.sext16(abi.read16(s7 +% 0x8A +% off38));
    _ = math.divSigned32Call(0x08003335);
    const sin_div = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = rt.sext16(abi.read16(s7 +% 0x92 +% off38));
    _ = math.cosDegCall(0x08003349);
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    const off38_b = abi.read32(rt.r[13] +% 0x38);
    rt.r[1] = rt.sext16(abi.read16(abi.read32(rt.r[7]) +% 0x8A +% off38_b));
    _ = math.divSigned32Call(0x0800335D);
    const cos_div = rt.asrConst(rt.r[0] << 16, 16);

    abi.write32(rt.r[13], cos_div);
    rt.r[0] = rt.r[10] +% 0x1;
    rt.r[1] = rt.r[9];
    rt.r[2] = div0;
    rt.r[3] = sin_div;
    _ = sprite_anim.stepSpriteAnimCall(0x08003373);

    const x_off: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(rt.r[13] +% rt.r[10] +% 0x1C)))));
    const y_off: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(rt.r[13] +% rt.r[10] +% 0x20)))));
    const base_x: i32 = @bitCast(abi.read32(rt.r[13] +% 0x2C));
    const base_y: i32 = @bitCast(abi.read32(rt.r[13] +% 0x30));
    rt.r[0] = @as(u32, @bitCast(x_off +% base_x)) & abi.read32(0x080033C8);
    rt.r[1] = (@as(u32, @bitCast(y_off +% base_y)) & 0xFF) | (0xC0 << 2);
    rt.r[2] = abi.read32(rt.r[13] +% (rt.r[10] << 2) +% 0xC);
    rt.r[3] = 0x80 << 7;
    _ = hw.drawDispatchCall(0x080033B5);

    rt.r[13] +%= 0x3C;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuCampaignSelectInitAbi() callconv(.c) void {
    if (!abi.enter(0x08000340)) return;
    const saved_lr = rt.r[14];
    const ptr = abi.read32(0x08000390);
    var st = abi.read32(ptr);
    if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(st +% 0x6))))) != 0) {
        abi.write8(st +% 0x6, 0);
        abi.write16(abi.read32(ptr) +% 0x2, 0);
        _ = abi.call(menuCursorFlagsSetAbi, 0x0800035D);
        _ = abi.call(menuInitPromptCoordsAbi, 0x08000361);
        abi.write32(abi.read32(ptr) +% 0xC, 0x2);
        _ = abi.call(menuSpawnControllerProcBAbi, 0x0800036B);
        _ = sound.playSfxCall(0x76, 0x08000371);
        st = abi.read32(ptr);
    }

    const step = abi.read16(st +% 0x2);
    switch (step) {
        0 => {
            const cnt: i32 = @bitCast(abi.read32(st +% 0xC) -% 1);
            abi.write32(st +% 0xC, @bitCast(cnt));
            if (cnt <= 0) abi.write16(st +% 0x2, 0x32);
        },
        0x32, 0x3C => {
            if (step == 0x32) {
                abi.write16(abi.read32(0x080003E8), @truncate(abi.read32(0x080003EC)));
                abi.write16(abi.read32(0x080003F0), @truncate(abi.read32(0x080003F4)));
                abi.write16(st +% 0x2, 0x3C);
            }
            if (@as(i32, @intCast(abi.read16(abi.read32(0x080003F8)))) > 5) {
                abi.write16(abi.read32(abi.read32(0x080003FC)) +% 0x2, 0x46);
                rt.r[0] = 0;
                rt.r[1] = 0;
                _ = abi.call(campaign.scoring.campaignWarRoomBadgePopulateAbi, 0x080003E5);
            }
        },
        0x46 => {
            if ((abi.read16(abi.read32(abi.read32(0x08000418))) & 0x8) == 0) {
                abi.write16(st +% 0x2, 0x50);
                abi.write32(st +% 0xC, 0xA);
            }
        },
        0x50 => {
            const cnt: i32 = @bitCast(abi.read32(st +% 0xC) -% 1);
            abi.write32(st +% 0xC, @bitCast(cnt));
            if (cnt < 0) {
                abi.write16(st +% 0x2, 0x5A);
                _ = abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x0800042F);
                rt.r[13] -%= 0x8;
                abi.write32(rt.r[13], 0xA);
                abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
                rt.r[0] = abi.read32(0x08000454);
                rt.r[1] = 0;
                rt.r[2] = 0;
                rt.r[3] = 0xF;
                _ = hw.fillTileRectCall(0x08000445);
                rt.r[13] +%= 0x8;
                _ = hw.markDisplayDirtyCall(0x08000449);
                _ = abi.call(menuSpawnControllerProcAAbi, 0x0800044D);
                _ = sound.playSfxCall(0x66, 0x08000453);
            }
        },
        0x5A => {
            if (abi.read16(abi.read32(0x0800048C)) == 0) {
                abi.write8(abi.read32(0x08000490), 0xA0);
                abi.write16(st +% 0x2, 0x64);
                const mask: u32 = @bitCast(@as(i32, -0x41));
                const p2 = abi.read32(0x08000494);
                abi.write8(p2, @truncate(abi.read8(p2) & mask));
                const p0 = abi.read32(0x08000498);
                abi.write8(p0, @truncate(abi.read8(p0) & mask));
                abi.write8(abi.read32(0x0800049C), 0);
                _ = abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0800048B);
            }
        },
        0x64 => {
            abi.write16(st +% 0x2, 0x28);
            _ = abi.call(menuCursorFlagsClearAbi, 0x080004A9);
            _ = abi.call(menuSetDisplayBit8AndPalAbi, 0x080004AD);
            rt.r[0] = 0x1;
            _ = abi.call(crt.setMainLoopMode, 0x080004B3);
        },
        else => {},
    }
    rt.recompReturn(saved_lr);
}

fn mapSelectConfirmStepB() void {
    const base = abi.read32(rt.r[2]);
    abi.write8(base +% 0x58, @truncate(abi.read8(base +% 0x58) +% 1));
    abi.write8(base +% 0x59, 0xC);
    const step_ptr = abi.read32(rt.r[2]) +% 0x58;
    const v58: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(step_ptr)))));
    if (v58 > 0x31) {
        abi.write8(step_ptr, 0);
        _ = abi.call(setup.menuResolveTextAndStepAbi, 0x0800073D);
    }
}

fn mapSelectConfirmStepC() void {
    const flag2 = abi.read16(abi.read32(abi.read32(0x08000764)) +% 0x4) & 0x2;
    if (flag2 != 0) {
        _ = abi.call(setup.menuCacheModeFactionValuesAbi, 0x0800075F);
        _ = abi.call(menuSyncMapCursorStateAbi, 0x08000763);
    } else {
        const p4 = abi.read32(0x080007A8);
        const s = abi.read32(p4);
        const cur: u8 = @truncate(abi.read8(s +% 0x59));
        abi.write8(s +% 0x59, cur -% 1);
        if (@as(i8, @bitCast(cur)) <= 0) {
            abi.write8(abi.read32(p4) +% 0x59, 0);
            abi.write8(abi.read32(p4) +% 0x58, 0);
        }
    }
}

pub fn menuMapSelectMainTickAbi() callconv(.c) void {
    if (!abi.enter(0x0800060E)) return;
    rt.r[2] = rt.asrConst(rt.r[6], 16);
    const r6_val: u32 = if ((abi.read16(rt.r[5]) & (0x80 << 6)) != 0) 0x6 else rt.r[6];
    rt.r[0] = r6_val;
    _ = abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0800067F);

    if ((rt.r[7] & 0x1) != 0) {
        const r4_ptr = abi.read32(0x080006BC);
        const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(abi.read32(r4_ptr) +% 0x7))));
        if (f7 != 0) {
            _ = abi.call(map.viewport.mapRenderUnitsAndOverlayAbi, 0x080006C5);
            const res: i32 = @bitCast(rt.r[0]);
            if (res == 1) {
                const s = abi.read32(r4_ptr);
                abi.write8(s +% 0x6A, 0);
                rt.r[8] = 0;
                rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(s +% 0x8)))));
                rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(s +% 0xA)))));
                rt.r[2] = 0x3F & abi.read16(s +% 0x24);
                _ = abi.call(ui.menus.spawnMapAnimSlotProc, 0x080006E9);
            }
            if (res > 0) {
                const s = abi.read32(r4_ptr);
                abi.write16(s, @truncate((0x80 << 5) | abi.read16(s)));
            }
            if (r6_val == 0x6) {
                if ((abi.read16(abi.read32(abi.read32(0x08000740)) +% 0x4) & 0x1) != 0) {
                    _ = sound.playSfxCall(0x68, 0x08000713);
                }
                rt.r[2] = abi.read32(0x08000744);
                mapSelectConfirmStepB();
            }
        } else if (r6_val == 0x6) {
            if ((abi.read16(abi.read32(abi.read32(0x08000740)) +% 0x4) & 0x1) != 0) {
                _ = sound.playSfxCall(0x68, 0x08000713);
            }
            rt.r[2] = abi.read32(0x08000744);
            mapSelectConfirmStepB();
        } else {
            _ = abi.call(map.viewport.mapRenderViewportPassAAbi, 0x0800069D);
            _ = abi.call(map.terrain.redrawFullViewportTerrain, 0x080006A1);
            _ = abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080006A5);
        }
    } else {
        mapSelectConfirmStepC();
    }
    mapSelectConfirmTail();
}

pub fn menuEnterWorldMapSceneAbi() callconv(.c) void {
    if (!abi.enter(0x08000AC4)) return;
    const saved_lr = rt.r[14];
    const mode = rt.sext16(abi.read16(rt.r[0] +% 0x1E));
    const p6 = abi.read32(0x08000C1C);
    const s = abi.read32(0x08000C20);
    abi.write32(p6, s);
    abi.write8(s +% 0x9C, 0);

    if (mode == 0) {
        rt.r[0] = s;
        rt.r[1] = 0xB0;
        _ = abi.call(menuStateResetHelperAbi, 0x08000AE5);
        rt.r[0] = abi.read32(0x08000C24);
        rt.r[1] = 0x9A << 1;
        _ = abi.call(menuStateResetHelperAbi, 0x08000AEF);
        rt.r[0] = 0;
        rt.r[1] = 1;
        _ = abi.call(setup.menuVersusIndirectBranchBAbi, 0x08000AF7);
    }

    _ = abi.call(state.init.stateClearTurnSubCounterAAbi, 0x08000AFB);
    abi.write16(abi.read32(0x08000C28), 0);
    abi.write16(abi.read32(0x08000C2C), 0);
    abi.write8(abi.read32(abi.read32(0x08000C30)) +% abi.read32(0x08000C34), 4);
    _ = abi.call(unit.records.resetAllArmyEntities, 0x08000B15);
    _ = abi.call(turn.missions.resetBattleUiStateDefaults, 0x08000B19);
    _ = abi.call(unit.records.initAllArmyEntitiesAndCounts, 0x08000B1D);
    abi.write8(abi.read32(0x08000C38) +% 0x4, 0);
    abi.write16(abi.read32(0x08000C3C), 0);
    abi.write16(abi.read32(0x08000C40), 1);
    _ = abi.call(turn.cycle.advanceActiveArmyAndDay, 0x08000B2F);
    rt.r[0] = mode;
    _ = abi.call(menuInitTerrainAndHudAbi, 0x08000B35);
    _ = abi.call(unit.records.clearAllUnitSlots, 0x08000B39);
    _ = abi.call(battle.scene_ui.battleBeginArmyTurnForwardAbi, 0x08000B3D);
    _ = abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08000B41);
    _ = abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x08000B45);

    if (mode == 0) {
        const st1 = abi.read32(p6);
        abi.write16(st1, @truncate(abi.read16(st1) | (0x80 << 5)));
        abi.write16(st1 +% 0x28, 0);
        abi.write8(st1 +% 0x12, 0);
        var i: u32 = 0;
        while (i <= 3) : (i += 1) {
            const st_i = abi.read32(p6);
            abi.write8(st_i +% 0x17 +% i, 0xFF);
            abi.write8(st_i +% 0x1B +% i, 0xFF);
        }
        const st2 = abi.read32(p6);
        abi.write8(st2 +% 0x6B, 0xFF);
        abi.write16(st2 +% 0x60, @truncate(0xFC << 8));
        abi.write16(st2 +% 0x5C, @truncate(0x91 << 5));
        abi.write16(st2 +% 0x3E, 1);
    }

    _ = abi.call(campaign.world_map.campaignWorldBgLayersInitAbi, 0x08000BA5);
    rt.r[0] = abi.read32(0x08000C44);
    _ = abi.call(state.loop.setVBlankCallback, 0x08000BAB);
    rt.r[0] = abi.read32(0x08000C48);
    _ = abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x08000BB1);
    rt.r[0] = 0;
    _ = unit.records.lookupUnitRecordCall(0x08000BB7);
    _ = abi.call(menuRefreshIconsAndBackdropAbi, 0x08000BBB);
    rt.r[0] = 7;
    rt.r[1] = 4;
    _ = abi.call(map.terrain.setMapCursorTileAndPixel, 0x08000BC3);

    const st3 = abi.read32(p6);
    abi.write8(st3 +% 0x10, 0xFF);
    abi.write16(st3 +% 0x4E, @truncate(abi.read32(0x08000C4C)));
    abi.write16(st3 +% 0x50, 0xB8);
    abi.write16(st3 +% 0x4A, 0x64);
    abi.write16(st3 +% 0x2A, 1);
    abi.write8(st3 +% 0x2E, 1);
    abi.write8(st3 +% 0x2F, 1);
    _ = abi.call(setup.menuSetupVersusTailStateAbi, 0x08000BF7);
    rt.r[0] = 0;
    _ = abi.call(crt.setMainLoopMode, 0x08000BFD);
    rt.r[0] = abi.read32(0x08000C50);
    rt.r[1] = 0;
    _ = abi.call(proc.procSpawnRootAbi, 0x08000C05);
    rt.r[0] = 0x28;
    _ = abi.call(menuBackdropDmaUpdateAbi, 0x08000C0B);
    _ = abi.call(menuSpawnIntroProcAndModeAbi, 0x08000C0F);
    rt.r[0] = 0xD8;
    _ = abi.call(sound.switchBgmAndSyncVolume, 0x08000C15);
    rt.recompReturn(saved_lr);
}

fn drawDigitsAndPanelPopRet() void {
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn drawDigitsAndPanelTail() void {
    const p4 = abi.read32(0x080020B8);
    const x_val = rt.asrConst(@as(u32, abi.read16(abi.read32(p4) +% 0x60)) << 16, 20);
    const mask = abi.read32(0x080020BC);
    const y_shifted = rt.r[6] << 16;
    rt.r[0] = x_val & mask;
    rt.r[1] = rt.asrConst(y_shifted, 16);
    rt.r[2] = abi.read32(0x080020C0);
    rt.r[3] = 0xD0 << 8;
    _ = hw.drawDispatchCall(0x0800208F);

    const s = abi.read32(p4);
    const s_f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(s +% 0x7))));
    rt.r[0] = (x_val +% 0x1A) & mask;
    rt.r[1] = y_shifted >> 16;
    if (s_f7 == 0) {
        const n: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% 0x12)))));
        rt.r[2] = @bitCast(0x3C - n);
        _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020AD);
    } else {
        const off2f: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% 0x2F)))));
        const n: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% @as(u32, @bitCast(off2f)) +% 0x12)))));
        rt.r[2] = @bitCast(0x32 - n);
        _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020E5);
    }
    drawDigitsAndPanelPopRet();
}

pub fn menuDrawDigitsAndPanelBAbi() callconv(.c) void {
    if (!abi.enter(0x08001F10)) return;
    var set_1e = rt.r[0] == 0;
    if (!set_1e) {
        rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
        _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x08001F1B);
        set_1e = rt.r[0] == 0;
    }
    if (set_1e) {
        abi.write8(abi.read32(rt.r[5]) +% 0x64, 0x1E);
    }

    const p5 = abi.read32(0x08001F90);
    const st = abi.read32(p5);
    const step = abi.read8(st +% 0x64);
    switch (step) {
        0x32 => {
            const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(st +% 0x7))));
            if (f7 == 0) {
                rt.r[0] = abi.read16(st +% 0x2A);
                _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x08001FA9);
                if (rt.r[0] == 0) {
                    drawDigitsAndPanelPopRet();
                    return;
                }
            } else if (abi.read16(st +% 0x24) == 0x19) {
                drawDigitsAndPanelPopRet();
                return;
            }
            const p3 = abi.read32(0x08001FD8);
            const s1 = abi.read32(p3);
            const f3e: i16 = @bitCast(@as(u16, @truncate(abi.read16(s1 +% 0x3E))));
            abi.write8(s1 +% 0x64, if (f3e == 0) 0x3C else 0);
            abi.write16(abi.read32(p3) +% 0x60, @truncate(abi.read32(0x08001FDC)));
        },
        0x3C => {
            const p60 = st +% 0x60;
            const v: i32 = @as(i16, @bitCast(abi.read16(p60)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0xC8 << 2) - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            abi.write16(p60, @truncate(@as(u32, @bitCast(next))));
            if (next <= 0xBF) {
                abi.write16(p60, 0xC0);
                abi.write8(st +% 0x64, 0x46);
            }
        },
        0x46 => {
            const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(st +% 0x7))));
            const f3e: i16 = @bitCast(@as(u16, @truncate(abi.read16(st +% 0x3E))));
            if (f7 == 0) {
                var clear_flag = f3e != 0;
                if (!clear_flag) {
                    rt.r[0] = abi.read16(st +% 0x2A);
                    _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x0800201D);
                    clear_flag = rt.r[0] == 0;
                }
                if (clear_flag) {
                    abi.write8(abi.read32(p5) +% 0x64, 0x50);
                }
            } else if (f3e != 0 or abi.read16(st +% 0x24) == 0x19) {
                abi.write8(st +% 0x64, 0x50);
            }
        },
        0x50 => {
            const p60 = st +% 0x60;
            const v: i32 = @as(i16, @bitCast(abi.read16(p60)));
            const target: i32 = @bitCast(abi.read32(0x080020B0));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast(target - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            const limit: i32 = @bitCast(abi.read32(0x080020B4));
            if (next <= limit) {
                const f3e: i16 = @bitCast(@as(u16, @truncate(abi.read16(st +% 0x3E))));
                abi.write16(p60, @truncate(@as(u32, @bitCast(limit))));
                abi.write8(st +% 0x64, if (f3e == 0) 0x32 else 0);
            } else {
                abi.write16(p60, @truncate(@as(u32, @bitCast(next))));
            }
        },
        else => {},
    }
    drawDigitsAndPanelTail();
}

fn uploadPalAndMinimapPopRet() void {
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn uploadPalAndMinimapPart1(p5_in: u32, st: u32, force_step30: bool) ?u32 {
    var p5 = p5_in;
    const step1: u8 = if (force_step30) 0x1E else @truncate(abi.read8(st +% 0x5A));
    switch (step1) {
        0 => {
            _ = abi.call(map.minimap.mapMinimapRenderWithUnitsAbi, 0x08002123);
            if (rt.r[0] == 0) return null;
            const s1 = abi.read32(p5);
            const f3e = rt.sext16(abi.read16(s1 +% 0x3E));
            abi.write8(s1 +% 0x5A, if (f3e == 0) 0xA else 0x32);
            abi.write16(abi.read32(p5) +% 0x5C, @truncate(0x8C << 5));
        },
        0xA => {
            const p5c = st +% 0x5C;
            const v: i32 = @as(i16, @bitCast(abi.read16(p5c)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0xB4 << 4) - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            if (next <= (0xD6 << 4)) {
                abi.write16(p5c, @truncate(0xD6 << 4));
                abi.write8(st +% 0x5A, 0x14);
            } else {
                abi.write16(p5c, @truncate(@as(u32, @bitCast(next))));
            }
        },
        0x14 => {
            _ = abi.call(map.minimap.mapMinimapRenderWithUnitsAbi, 0x08002179);
            const s1 = abi.read32(p5);
            if (rt.r[0] == 0 or (rt.sext16(abi.read16(s1 +% 0x3E)) == 0 and abi.read16(s1 +% 0x4) != 1)) {
                p5 = abi.read32(0x0800219C);
                abi.write8(abi.read32(p5) +% 0x5A, 0x1E);
            }
        },
        0x1E => {
            const p5c = st +% 0x5C;
            const v: i32 = @as(i16, @bitCast(abi.read16(p5c)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0x95 << 5) - v)), 3));
            const next: u32 = @as(u16, @truncate(@as(u32, @bitCast(v + delta))));
            abi.write16(p5c, @truncate(next));
            if (@as(i32, @bitCast(next << 16)) < @as(i32, @bitCast(abi.read32(0x08002204)))) {
                abi.write16(p5c, @truncate(0x87 << 5));
                _ = abi.call(map.minimap.mapMinimapRenderWithUnitsAbi, 0x080021C9);
                if (rt.r[0] == 0) return null;
                const s1 = abi.read32(p5);
                if (abi.read16(s1 +% 0x4) == 1) {
                    const f3e = rt.sext16(abi.read16(s1 +% 0x3E));
                    abi.write8(s1 +% 0x5A, if (f3e == 0) 0x32 else 0);
                }
            }
        },
        else => {},
    }
    return p5;
}

fn uploadPalAndMinimapPart2(p5_in: u32, y_val: u32) void {
    var p5 = p5_in;
    const st = abi.read32(p5);
    switch (abi.read8(st +% 0x5A)) {
        0x32 => {
            _ = abi.call(map.minimap.mapMinimapRenderWithUnitsAbi, 0x08002213);
            if (rt.r[0] == 0) return;
            const s1 = abi.read32(p5);
            const f3e = rt.sext16(abi.read16(s1 +% 0x3E));
            abi.write8(s1 +% 0x5A, if (f3e == 0) 0x3C else 0);
            abi.write16(abi.read32(p5) +% 0x5C, @truncate(abi.read32(0x08002238)));
        },
        0x3C => {
            const p5c = st +% 0x5C;
            const v: i32 = @as(i16, @bitCast(abi.read16(p5c)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0xF0 << 2) - v)), 3));
            const next: u32 = @as(u16, @truncate(@as(u32, @bitCast(v + delta))));
            abi.write16(p5c, @truncate(next));
            if (@as(i32, @bitCast(next << 16)) < @as(i32, @bitCast(abi.read32(0x08002268)))) {
                abi.write16(p5c, @truncate(0xD0 << 1));
                abi.write8(st +% 0x5A, 0x46);
            }
        },
        0x46 => {
            _ = abi.call(map.minimap.mapMinimapRenderWithUnitsAbi, 0x08002271);
            const s1 = abi.read32(p5);
            if (rt.r[0] == 0 or (rt.sext16(abi.read16(s1 +% 0x3E)) == 0 and abi.read16(s1 +% 0x4) != 1)) {
                p5 = abi.read32(0x08002294);
                abi.write8(abi.read32(p5) +% 0x5A, 0x50);
            }
        },
        0x50 => {
            const p5c = st +% 0x5C;
            const v: i32 = @as(i16, @bitCast(abi.read16(p5c)));
            const target: i32 = @bitCast(abi.read32(0x08002318));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast(target - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            const limit: i32 = @bitCast(abi.read32(0x0800231C));
            if (next <= limit) {
                abi.write16(p5c, @truncate(@as(u32, @bitCast(limit))));
                _ = abi.call(map.minimap.mapMinimapRenderWithUnitsAbi, 0x080022BD);
                if (rt.r[0] == 0) return;
                const s1 = abi.read32(p5);
                if (abi.read16(s1 +% 0x4) == 1) {
                    const f3e = rt.sext16(abi.read16(s1 +% 0x3E));
                    abi.write8(s1 +% 0x5A, if (f3e == 0) 0x32 else 0);
                }
            } else {
                abi.write16(p5c, @truncate(@as(u32, @bitCast(next))));
            }
        },
        else => {},
    }

    const s_fin = abi.read32(p5);
    rt.r[0] = (@as(u32, abi.read16(s_fin +% 0x5C)) << 19) >> 23;
    rt.r[1] = rt.asrConst(y_val << 16, 16);
    rt.r[2] = abi.read32(0x08002320);
    rt.r[3] = 0xD0 << 8;
    _ = hw.drawDispatchCall(0x080022F3);

    const p5b = abi.read32(p5) +% 0x5B;
    const v5b = (abi.read8(p5b) +% 1) & 0x3F;
    abi.write8(p5b, @truncate(v5b));
    rt.r[0] = (rt.asrConst(v5b, 2) << 1) +% abi.read32(0x08002324);
    rt.r[1] = 0xEC << 2;
    rt.r[2] = 0x2;
    _ = dma.copyPaletteCall(0x08002313);
}

pub fn menuUploadPalAndMinimapAAbi() callconv(.c) void {
    if (!abi.enter(0x080020EC)) return;
    const saved_lr = rt.r[14];
    const y_val = rt.r[1] & 0xFF;
    const p5_init = abi.read32(0x08002110);
    const st_init = abi.read32(p5_init);
    if (uploadPalAndMinimapPart1(p5_init, st_init, false)) |p5| {
        uploadPalAndMinimapPart2(p5, y_val);
    }
    rt.recompReturn(saved_lr);
}

pub fn menuUploadPalAndMinimapBAbi() callconv(.c) void {
    if (!abi.enter(0x080020FA)) return;
    const y_val = rt.r[4];
    if (uploadPalAndMinimapPart1(rt.r[0], rt.r[3], false)) |p5| {
        uploadPalAndMinimapPart2(p5, y_val);
    }
    uploadPalAndMinimapPopRet();
}

pub fn menuUploadPalAndMinimapCAbi() callconv(.c) void {
    if (!abi.enter(0x080021A0)) return;
    const y_val = rt.r[4];
    if (uploadPalAndMinimapPart1(rt.r[5], rt.r[3], true)) |p5| {
        uploadPalAndMinimapPart2(p5, y_val);
    }
    uploadPalAndMinimapPopRet();
}

pub fn menuPanelDmaDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x08002328)) return;
    const saved_lr = rt.r[14];
    const p0 = rt.r[0];
    const p1 = rt.r[1];
    var p2 = rt.r[2];
    const p3 = rt.r[3];
    const arg0 = abi.read32(rt.r[13]);
    const arg1 = abi.read32(rt.r[13] +% 0x4);
    const arg2 = abi.read32(rt.r[13] +% 0x8);

    const low5 = p3 & 0x1F;
    if (low5 == 0x8) {
        const slot: u32 = switch (p3) {
            0x8 => 4,
            0x28 => 0,
            0x48 => 1,
            0x68 => 2,
            0x88 => 3,
            else => 0,
        };
        if (arg2 != 0) {
            rt.r[0] = (slot << 8) +% abi.read32(0x08002394);
            rt.r[1] = (abi.read32((p0 << 2) +% abi.read32(0x08002398)) << 5) +% abi.read32(0x0800239C);
            rt.r[2] = 0x80 << 1;
            _ = dma.enqueueOrCopyAbiCall(0x08002393);
        }
    } else {
        const slot: i32 = switch (low5) {
            0x6 => 5,
            0xA => 6,
            0xB => 7,
            0xE => 12,
            else => 0,
        };
        if (slot <= 0) {
            rt.r[0] = p3;
            _ = abi.call(menuIndirectDispatchAAbi, 0x08002403);
            const s_idx: u32 = rt.r[0] -% 1;
            if (arg2 != 0) {
                rt.r[0] = (s_idx << 8) +% abi.read32(0x0800245C);
                rt.r[1] = (abi.read32((p0 << 2) +% abi.read32(0x08002460)) << 5) +% abi.read32(0x08002464);
                rt.r[2] = 0xC0;
                _ = dma.enqueueOrCopyAbiCall(0x08002425);
                rt.r[0] = abi.read32(0x08002468);
                rt.r[1] = (abi.read32((p0 << 2) +% abi.read32(0x08002460)) << 5) +% abi.read32(0x0800246C);
                rt.r[2] = 0x40;
                _ = dma.enqueueOrCopyAbiCall(0x0800243F);
            }
        } else if (arg2 != 0) {
            rt.r[0] = (@as(u32, @bitCast(slot)) << 8) +% abi.read32(0x080023F0);
            rt.r[1] = (abi.read32((p0 << 2) +% abi.read32(0x080023F4)) << 5) +% abi.read32(0x080023F8);
            rt.r[2] = 0xC0;
            _ = dma.enqueueOrCopyAbiCall(0x080023ED);
            rt.r[0] = abi.read32(0x08002468);
            rt.r[1] = (abi.read32((p0 << 2) +% abi.read32(0x08002460)) << 5) +% abi.read32(0x0800246C);
            rt.r[2] = 0x40;
            _ = dma.enqueueOrCopyAbiCall(0x0800243F);
        }
        p2 +%= 0x8;
    }

    const x_mask = abi.read32(if (arg0 != 0) @as(u32, 0x08002470) else @as(u32, 0x080024B8));
    const y_hi: u32 = if (arg0 != 0) (0xA0 << 3) else (0x80 << 3);
    const tile_tbl = abi.read32(if (arg0 != 0) @as(u32, 0x080024A0) else @as(u32, 0x080024F4));
    var x = x_mask & p1;
    if (arg1 != 0) x |= (0x80 << 5);
    const y = (p2 & 0xFF) | y_hi;
    const tile_ptr = abi.read32((p0 << 2) +% tile_tbl);
    rt.r[0] = p3;
    if (arg0 != 0) {
        _ = abi.call(menuTextScratchResetAbi, 0x0800248F);
    } else {
        _ = abi.call(menuTextScratchResetAbi, 0x080024D7);
    }
    rt.r[3] = (rt.r[0] << 28) >> 16;
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = tile_ptr;
    if (arg0 != 0) {
        _ = hw.drawDispatchCall(0x0800249F);
    } else {
        _ = hw.drawDispatchCall(0x080024E7);
    }
    rt.recompReturn(saved_lr);
}

pub fn menuPanelDmaDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x080024F8)) return;
    const saved_lr = rt.r[14];
    const p0_4 = rt.r[0] << 2;
    const p1 = rt.r[1];
    var p2 = rt.r[2];
    const p3 = rt.r[3] & 0x3F;
    const arg0 = abi.read32(rt.r[13]);
    const arg1 = abi.read32(rt.r[13] +% 0x4);
    const arg2 = abi.read32(rt.r[13] +% 0x8);

    var f2f: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(abi.read32(abi.read32(0x08002570)) +% 0x2F)))));
    if (f2f == 0) f2f = 1;

    if (arg2 != 0) {
        if (p3 == 0x19) {
            const t_base = abi.read32(0x08002600);
            const v_tile = abi.read16(t_base +% (0xD4 << 1));
            const dst_idx = abi.read32(p0_4 +% abi.read32(0x08002608));
            const b0 = abi.read8(t_base +% (0xD4 << 1) +% 0x3);
            const b1 = abi.read8(t_base +% (0xD5 << 1));
            rt.r[0] = (@as(u32, v_tile) << 5) +% abi.read32(0x08002604);
            rt.r[1] = (dst_idx << 5) +% abi.read32(0x0800260C);
            rt.r[2] = ((@as(u32, b0) *% @as(u32, b1)) << 21) >> 16;
            _ = dma.enqueueOrCopyAbiCall(0x080025CD);
            rt.r[0] = (@as(u32, abi.read8(abi.read32(0x08002600) +% (0xD6 << 1))) << 5) +% abi.read32(0x08002610);
            rt.r[1] = 0xF0 << 2;
            rt.r[2] = 0x20;
            _ = dma.copyPaletteCall(0x080025E7);
        } else {
            const tbl_v = abi.read16(abi.read32(0x08002574) +% (p3 << 1) +% @as(u32, @bitCast(0x32 * f2f)));
            rt.r[0] = (@as(u32, tbl_v) << 7) +% abi.read32(0x08002578);
            rt.r[1] = (abi.read32(p0_4 +% abi.read32(0x0800257C)) << 5) +% abi.read32(0x08002580);
            rt.r[2] = 0x80;
            _ = dma.enqueueOrCopyAbiCall(0x08002551);
            const slot_off = abi.read8((0x68 *% @as(u32, @bitCast(f2f))) +% abi.read32(abi.read32(0x08002584)) +% 0x1A);
            rt.r[0] = ((@as(u32, slot_off) -% 1) << 5) +% abi.read32(0x08002588);
            rt.r[1] = 0xB0 << 2;
            rt.r[2] = 0x20;
            _ = dma.copyPaletteCall(0x0800256F);
        }
    }

    p2 +%= 0x8;
    var x = p1 & abi.read32(0x08002614);
    if (arg1 != 0) x |= (0x80 << 5);
    var y = ((p2 +% 0x8) & 0xFF) | (0x80 << 3);
    if (arg0 != 0) y |= (0x80 << 1);
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = abi.read32(p0_4 +% abi.read32(0x08002648));
    rt.r[3] = if (p3 == 0x19) (0xE0 << 8) else (0x6 << 12);
    _ = hw.drawDispatchCall(0x08002657);
    rt.recompReturn(saved_lr);
}

pub fn menuPanelCompositeUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x080027DC)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0xC;

    const r4_ptr = abi.read32(0x08002840);
    if ((abi.read16(abi.read32(r4_ptr)) & 0x10) != 0) {
        rt.r[0] = 0x78;
        rt.r[1] = abi.read32(0x08002844);
        rt.r[2] = abi.read32(0x08002848);
        rt.r[3] = 0;
        _ = hw.drawDispatchCall(0x08002801);

        const s = abi.read32(r4_ptr);
        if (abi.read16(s +% 0x2) == 0x33) {
            const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(s +% 0x7))));
            const v3a: i32 = @as(i16, @bitCast(abi.read16(s +% 0x3A)));
            var row = v3a + (if (f7 == 0) @as(i32, 4) else @as(i32, 3));
            if (row > 9) row -= 10;
            const f4 = abi.read16(abi.read32(0x0800284C) +% @as(u32, @bitCast(row * 28)) +% 0x4);
            const key = (f4 & 0x1F) -% 0x6;
            if (key <= 0x8) {
                const target = abi.read32(abi.read32(0x08002850) +% (key << 2));
                switch (target & ~@as(u32, 1)) {
                    0x08002878 => {
                        if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(abi.read32(abi.read32(0x08002890)) +% 0x6B))))) == -1) {
                            _ = abi.call(setup.menuSpawnSlotRecordHandleAbi, 0x0800288F);
                        }
                    },
                    0x08002898 => {},
                    else => {
                        dispatch.awre_cpu_bx(target | 1);
                        return;
                    },
                }
            }
        } else {
            _ = abi.call(setup.menuReleaseSlotHandleAbi, 0x08002899);
        }
    }

    var idx: i32 = @as(i16, @bitCast(abi.read16(abi.read32(abi.read32(0x08002954)) +% 0x3A)));
    var offset: i32 = idx * 28;
    const table = abi.read32(0x08002958);
    const wrap_off: i32 = @bitCast(abi.read32(0x0800295C));
    var count: i32 = 9;
    while (count >= 0) : (count -= 1) {
        const entry = table +% @as(u32, @bitCast(offset));
        offset +%= 0x1C;
        idx += 1;
        if (idx > 9) {
            offset +%= wrap_off;
            idx -= 10;
        }
        var flags = abi.read32(entry);
        if ((flags & 0x1) == 0) continue;

        if ((flags & 0x80) == 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 0x6)))) + 1);
            rt.r[1] = rt.asrConst(abi.read32(entry +% 0xC), 8) -% 4;
            rt.r[2] = rt.asrConst(abi.read32(entry +% 0x10), 8) +% 0x21;
            rt.r[3] = abi.read16(entry +% 0x4);
            abi.write32(rt.r[13], flags & 0x20);
            abi.write32(rt.r[13] +% 0x4, abi.read32(entry) & 0x8);
            _ = abi.call(menuPanelDmaDrawDAbi, 0x080028FB);
            flags = abi.read32(entry);
        }

        if ((flags & 0x40) == 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(entry +% 0x6)))) + 1);
            rt.r[1] = rt.asrConst(abi.read32(entry +% 0xC), 8);
            rt.r[2] = rt.asrConst(abi.read32(entry +% 0x10), 8);
            rt.r[3] = abi.read16(entry +% 0x4);
            abi.write32(rt.r[13], flags & 0x10);
            abi.write32(rt.r[13] +% 0x4, abi.read32(entry) & 0x100);
            abi.write32(rt.r[13] +% 0x8, abi.read32(entry) & 0x8);
            _ = abi.call(menuPanelDmaDrawAAbi, 0x08002931);
            abi.write32(entry, abi.read32(entry) & ~@as(u32, 0x8));
        }
    }

    rt.r[13] +%= 0xC;
    rt.recompReturn(saved_lr);
}

pub fn menuDrawIconRowEntryAbi() callconv(.c) void {
    if (!abi.enter(0x08002EE0)) return;
    const saved_lr = rt.r[14];
    const idx = rt.r[0];
    const offset = idx << 1;
    rt.r[13] -%= 0x8;
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x08002F0C);
    rt.r[2] = 0x8;
    _ = abi.call(crt.cMemcpy, 0x08002EF1);

    const st1 = abi.read32(abi.read32(0x08002F10));
    const p72_1 = st1 +% 0x72 +% idx;
    switch (abi.read8(p72_1)) {
        0 => {
            const f3e = rt.sext16(abi.read16(st1 +% 0x3E));
            abi.write8(p72_1, if (f3e == 0) 0xA else 0x32);
            abi.write16(st1 +% 0x82 +% offset, @truncate(0x8C << 5));
            const buf_idx = if (f3e == 0) idx +% 0x4 else idx;
            abi.write16(st1 +% 0x7A +% offset, abi.read8(rt.r[13] +% buf_idx));
        },
        0xA => {
            const p7a = st1 +% 0x7A +% offset;
            const timer: i32 = @as(i16, @bitCast(@as(u16, @truncate(abi.read16(p7a) -% 1))));
            abi.write16(p7a, @truncate(@as(u32, @bitCast(timer))));
            if (timer <= 0) {
                const p82 = st1 +% 0x82 +% offset;
                const v: i32 = @as(i16, @bitCast(abi.read16(p82)));
                const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0xBE << 4) - v)), 3));
                const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
                if (next <= (0xCC << 4)) {
                    abi.write16(p82, @truncate(0xCC << 4));
                    abi.write8(p72_1, 0x14);
                } else {
                    abi.write16(p82, @truncate(@as(u32, @bitCast(next))));
                }
            }
        },
        0x14 => {
            if (rt.sext16(abi.read16(st1 +% 0x3E)) == 0 and abi.read16(st1 +% 0x4) != 1) {
                abi.write8(p72_1, 0x1E);
            }
        },
        0x1E => {
            const p82 = st1 +% 0x82 +% offset;
            const v: i32 = @as(i16, @bitCast(abi.read16(p82)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0x8C << 5) - v)), 3));
            const next: u32 = @as(u16, @truncate(@as(u32, @bitCast(v + delta))));
            abi.write16(p82, @truncate(next));
            if (@as(i32, @bitCast(next << 16)) < @as(i32, @bitCast(abi.read32(0x0800301C)))) {
                abi.write16(p82, @truncate(0x87 << 5));
                if (abi.read16(st1 +% 0x4) == 1) {
                    const f3e = rt.sext16(abi.read16(st1 +% 0x3E));
                    abi.write8(p72_1, if (f3e == 0) 0x32 else 0);
                }
            }
        },
        else => {},
    }

    const p_st2 = abi.read32(0x08003020);
    const st2 = abi.read32(p_st2);
    const p72_2 = st2 +% 0x72 +% idx;
    switch (abi.read8(p72_2)) {
        0x32 => {
            const f3e = rt.sext16(abi.read16(st2 +% 0x3E));
            abi.write8(p72_2, if (f3e == 0) 0x3C else 0);
            abi.write16(st2 +% 0x82 +% offset, @truncate(abi.read32(0x08003060)));
            const buf_idx = if (f3e == 0) idx +% 0x4 else idx;
            abi.write16(st2 +% 0x7A +% offset, abi.read8(rt.r[13] +% buf_idx));
        },
        0x3C => {
            const p7a = st2 +% 0x7A +% offset;
            const timer: i32 = @as(i16, @bitCast(@as(u16, @truncate(abi.read16(p7a) -% 1))));
            abi.write16(p7a, @truncate(@as(u32, @bitCast(timer))));
            if (timer <= 0) {
                const p82 = st2 +% 0x82 +% offset;
                const v: i32 = @as(i16, @bitCast(abi.read16(p82)));
                const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0xA0 << 1) - v)), 3));
                const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
                if (next <= 0x1F) {
                    abi.write16(p82, 0x20);
                    abi.write8(p72_2, 0x46);
                } else {
                    abi.write16(p82, @truncate(@as(u32, @bitCast(next))));
                }
            }
        },
        0x46 => {
            if (rt.sext16(abi.read16(st2 +% 0x3E)) == 0 and abi.read16(st2 +% 0x4) != 1) {
                abi.write8(p72_2, 0x50);
            }
        },
        0x50 => {
            const p82 = st2 +% 0x82 +% offset;
            const v: i32 = @as(i16, @bitCast(abi.read16(p82)));
            const target: i32 = @bitCast(abi.read32(0x08003108));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast(target - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            const limit: i32 = @bitCast(abi.read32(0x0800310C));
            if (next <= limit) {
                abi.write16(p82, @truncate(@as(u32, @bitCast(limit))));
                if (abi.read16(st2 +% 0x4) == 1) {
                    const f3e = rt.sext16(abi.read16(st2 +% 0x3E));
                    abi.write8(p72_2, if (f3e == 0) 0x32 else 0);
                }
            } else {
                abi.write16(p82, @truncate(@as(u32, @bitCast(next))));
            }
        },
        else => {},
    }

    const st_fin = abi.read32(p_st2);
    rt.r[0] = idx;
    rt.r[1] = rt.asrConst(@as(u32, abi.read16(st_fin +% 0x82 +% offset)) << 16, 20);
    rt.r[2] = 0x6A;
    _ = abi.call(menuDrawTrigIconStripAAbi, 0x080030FF);
    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

pub fn menuDrawTrigBadgeAAbi() callconv(.c) void {
    if (!abi.enter(0x08003276)) return;
    const cur_v: i32 = @as(i16, @bitCast(abi.read16(rt.r[6] +% 0x8A +% rt.r[1])));
    const next_v: u32 = if (cur_v <= 0x20) blk: {
        abi.write8(rt.r[8], 0);
        break :blk 1;
    } else @bitCast(cur_v);
    abi.write16(abi.read32(rt.r[9]) +% 0x8A +% rt.r[1], @truncate(next_v));

    const p7 = abi.read32(0x080033C4);
    const s0 = abi.read32(p7);
    if (abi.read8(s0 +% 0x76 +% rt.r[10]) != 0) {
        const off38 = rt.r[10] << 1;
        abi.write32(rt.r[13] +% 0x38, off38);

        rt.r[0] = rt.sext16(abi.read16(s0 +% 0x92 +% off38));
        _ = math.cosDegCall(0x080032C3);
        rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
        const s1 = abi.read32(p7);
        rt.r[1] = rt.sext16(abi.read16(s1 +% 0x8A +% off38));
        _ = math.divSigned32Call(0x080032D9);
        const r9_val = rt.asrConst(rt.r[0] << 16, 16);

        rt.r[0] = rt.sext16(abi.read16(s1 +% 0x92 +% off38));
        _ = math.sinDegCall(0x080032F1);
        rt.r[0] = @bitCast(-@as(i32, @bitCast(rt.asrConst(rt.r[0] << 16, 14))));
        const s2 = abi.read32(p7);
        rt.r[1] = rt.sext16(abi.read16(s2 +% 0x8A +% off38));
        _ = math.divSigned32Call(0x08003309);
        const div0 = rt.asrConst(rt.r[0] << 16, 16);

        rt.r[0] = rt.sext16(abi.read16(s2 +% 0x92 +% off38));
        _ = math.sinDegCall(0x0800331F);
        rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
        const s3 = abi.read32(p7);
        rt.r[1] = rt.sext16(abi.read16(s3 +% 0x8A +% off38));
        _ = math.divSigned32Call(0x08003335);
        const sin_div = rt.asrConst(rt.r[0] << 16, 16);

        rt.r[0] = rt.sext16(abi.read16(s3 +% 0x92 +% off38));
        _ = math.cosDegCall(0x08003349);
        rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
        const s4 = abi.read32(p7);
        rt.r[1] = rt.sext16(abi.read16(s4 +% 0x8A +% off38));
        _ = math.divSigned32Call(0x0800335D);
        const cos_div = rt.asrConst(rt.r[0] << 16, 16);

        abi.write32(rt.r[13], cos_div);
        rt.r[0] = rt.r[10] +% 0x1;
        rt.r[1] = r9_val;
        rt.r[2] = div0;
        rt.r[3] = sin_div;
        _ = sprite_anim.stepSpriteAnimCall(0x08003373);

        const x_off: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(rt.r[13] +% rt.r[10] +% 0x1C)))));
        const y_off: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(rt.r[13] +% rt.r[10] +% 0x20)))));
        const base_x: i32 = @bitCast(abi.read32(rt.r[13] +% 0x2C));
        const base_y: i32 = @bitCast(abi.read32(rt.r[13] +% 0x30));
        rt.r[0] = @as(u32, @bitCast(x_off +% base_x)) & abi.read32(0x080033C8);
        rt.r[1] = (@as(u32, @bitCast(y_off +% base_y)) & 0xFF) | (0xC0 << 2);
        rt.r[2] = abi.read32(rt.r[13] +% (rt.r[10] << 2) +% 0xC);
        rt.r[3] = 0x80 << 7;
        _ = hw.drawDispatchCall(0x080033B5);
    }

    rt.r[13] +%= 0x3C;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn mapCameraStepInitTail() void {
    _ = abi.call(menuEnqueueBackdropDmaAbi, 0x080004E9);
    _ = abi.call(menuUploadUnitIconsAndPalAbi, 0x080004ED);
    _ = abi.call(setup.menuDmaSixGraphicBlocksAbi, 0x080004F1);
    _ = abi.call(menuCursorFlagsClearAbi, 0x080004F5);
    _ = abi.call(menuSetDisplayBit8AndPalAbi, 0x080004F9);
    _ = abi.call(setup.menuCacheModeFactionValuesAbi, 0x080004FD);
}

fn mapCameraStepMainTick(r6_val: u32, r7_val: u32) void {
    rt.r[7] = r7_val;
    rt.r[0] = r6_val;
    _ = abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0800067F);

    if ((r7_val & 0x1) != 0) {
        const r4_ptr = abi.read32(0x080006BC);
        const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(abi.read32(r4_ptr) +% 0x7))));
        if (f7 != 0) {
            _ = abi.call(map.viewport.mapRenderUnitsAndOverlayAbi, 0x080006C5);
            const res: i32 = @bitCast(rt.r[0]);
            if (res == 1) {
                const s = abi.read32(r4_ptr);
                abi.write8(s +% 0x6A, 0);
                rt.r[8] = 0;
                rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(s +% 0x8)))));
                rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(s +% 0xA)))));
                rt.r[2] = 0x3F & abi.read16(s +% 0x24);
                _ = abi.call(ui.menus.spawnMapAnimSlotProc, 0x080006E9);
            }
            if (res > 0) {
                const s = abi.read32(r4_ptr);
                abi.write16(s, @truncate((0x80 << 5) | abi.read16(s)));
            }
            if (r6_val == 0x6) {
                if ((abi.read16(abi.read32(abi.read32(0x08000740)) +% 0x4) & 0x1) != 0) {
                    _ = sound.playSfxCall(0x68, 0x08000713);
                }
                rt.r[2] = abi.read32(0x08000744);
                mapSelectConfirmStepB();
            }
        } else if (r6_val == 0x6) {
            if ((abi.read16(abi.read32(abi.read32(0x08000740)) +% 0x4) & 0x1) != 0) {
                _ = sound.playSfxCall(0x68, 0x08000713);
            }
            rt.r[2] = abi.read32(0x08000744);
            mapSelectConfirmStepB();
        } else {
            _ = abi.call(map.viewport.mapRenderViewportPassAAbi, 0x0800069D);
            _ = abi.call(map.terrain.redrawFullViewportTerrain, 0x080006A1);
            _ = abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080006A5);
        }
    } else {
        mapSelectConfirmStepC();
    }

    if ((rt.r[7] & 0x8) != 0) {
        rt.r[0] = 0x5;
        _ = abi.call(crt.setMainLoopMode, 0x08000795);
    }
    if (abi.read8(abi.read32(abi.read32(0x080007A8)) +% 0x6A) != 0) {
        _ = abi.call(sound.playSignedSfxAbi, 0x080007A7);
    } else if (rt.r[8] != 0) {
        _ = sound.playSfxCall(rt.asrConst(rt.r[8] << 16, 16), 0x080007BB);
    }
    const ptr1 = abi.read32(0x08000814);
    const s3 = abi.read32(ptr1);
    const v11: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s3 +% 0x11)))));
    if (v11 > 0) {
        abi.write8(s3 +% 0x11, @truncate(@as(u32, @bitCast(v11 - 1))));
        const s1 = abi.read32(ptr1);
        if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(s1 +% 0x11))))) == 0) {
            abi.write16(s1, @truncate(abi.read32(0x08000818) & abi.read16(s1)));
        }
    }
    if ((abi.read16(abi.read32(abi.read32(0x0800081C)) +% 0x10) & 0xF) == 0 and
        (abi.read32(abi.read32(0x08000820)) & abi.read32(0x08000824)) == 0)
    {
        const f4 = abi.read16(abi.read32(abi.read32(0x08000828)) +% 0x4);
        if ((f4 & 0x4) != 0) {
            rt.r[0] = 0x3;
            _ = abi.call(crt.setMainLoopMode, 0x08000813);
        } else {
            const masked = f4 & abi.read32(0x08000840);
            if (masked == 0x100 or masked == 0x200) {
                abi.write8(abi.read32(ptr1) +% 0x7, if (masked == 0x100) 0 else 1);
                rt.r[0] = 0x2;
                _ = abi.call(crt.setMainLoopMode, 0x08000859);
            } else {
                const st = abi.read32(ptr1);
                const src = abi.read32(0x08000870);
                abi.write16(st +% 0x8, @truncate(abi.read16(src)));
                abi.write16(st +% 0xA, @truncate(abi.read16(src +% 0x2)));
            }
        }
    }
}

fn mapCameraStepRun(p4_in: u32, st_in: u32) void {
    abi.write8(st_in +% 0x6A, 0);
    _ = abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0800051F);
    _ = abi.call(menuCursorBoundsCheckAbi, 0x08000523);
    rt.r[8] = rt.r[0];
    _ = abi.call(map.cursor_fog.updateCameraFollowCursor, 0x08000529);

    const p2 = abi.read32(0x0800054C);
    const s1 = abi.read32(p4_in);
    const x2 = abi.read16(p2);
    const y2 = abi.read16(p2 +% 0x2);
    var r7_val: u32 = undefined;
    if (x2 == abi.read16(s1 +% 0x8) and y2 == abi.read16(s1 +% 0xA)) {
        r7_val = abi.read16(abi.read32(abi.read32(0x08000594)) +% 0x4);
    } else {
        r7_val = abi.read16(abi.read32(abi.read32(0x08000550)));
        abi.write16(s1 +% 0x8, @truncate(x2));
        abi.write16(s1 +% 0xA, @truncate(y2));
    }

    const r4_ptr = abi.read32(0x08000598);
    const r5_st = abi.read32(r4_ptr);
    const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(r5_st +% 0x7))));
    var r6_val: u32 = 0x6;
    if (f7 != 0) {
        const v24 = abi.read16(r5_st +% 0x24);
        if (v24 == 0x19) {
            r6_val = 0x5;
        } else {
            const base = abi.read32(abi.read32(0x080006AC));
            const x_cur = rt.sext16(abi.read16(r5_st +% 0x8));
            const y_cur = rt.sext16(abi.read16(r5_st +% 0xA));
            const row_off = abi.read16(base +% abi.read32(0x080006B0) +% (y_cur << 1));
            const tile_b = abi.read8(base +% abi.read32(0x080006B4) +% (row_off +% x_cur)) & 0x1F;
            const f63 = v24 & 0x3F;
            const b60 = abi.read8(abi.read32(0x080006B8) +% ((f63 *% 7) << 4) +% 0x60);
            const tbl_idx = tile_b +% (b60 *% 20);
            const val = abi.read8(abi.read32(0x080006A8) +% tbl_idx);
            r6_val = if (val == 0xFF) 0x6 else 0x1;
        }
    } else {
        r6_val = 0x1;
        switch (abi.read16(r5_st +% 0x2A)) {
            0xD => {
                rt.r[0] = rt.sext16(abi.read16(r5_st +% 0x8));
                rt.r[1] = rt.sext16(abi.read16(r5_st +% 0xA));
                _ = abi.call(map.viewport.mapTileAttrLookupCheckedAbi, 0x0800057B);
                if (@as(i32, @bitCast(rt.r[0])) < 0) {
                    r6_val = 0x6;
                } else {
                    const s1b = abi.read32(r4_ptr);
                    rt.r[0] = rt.sext16(abi.read16(s1b +% 0x8));
                    rt.r[1] = rt.sext16(abi.read16(s1b +% 0xA));
                    _ = abi.call(map.viewport.mapTileAttrEvalPrimaryAbi, 0x0800058D);
                    if (@as(i32, @bitCast(rt.r[0] << 16)) < 0) r6_val = 0x6;
                }
            },
            0x2 => {
                rt.r[0] = rt.sext16(abi.read16(r5_st +% 0x8));
                rt.r[1] = rt.sext16(abi.read16(r5_st +% 0xA));
                _ = abi.call(map.viewport.mapTileCompositeDispatchAbi, 0x080005AD);
                if (rt.r[0] == 0) r6_val = 0x6;
            },
            0x13 => {
                rt.r[0] = rt.sext16(abi.read16(r5_st +% 0x8));
                rt.r[1] = rt.sext16(abi.read16(r5_st +% 0xA));
                _ = abi.call(map.viewport.mapTileWindowBoundsResetAbi, 0x080005BF);
                if (rt.r[0] == 0) r6_val = 0x6;
            },
            0xC => {
                rt.r[0] = rt.sext16(abi.read16(r5_st +% 0x8));
                rt.r[1] = rt.sext16(abi.read16(r5_st +% 0xA));
                _ = abi.call(map.viewport.mapRenderTileScanLoopAAbi, 0x080005FF);
                if (rt.r[0] == 0) r6_val = 0x6;
            },
            0x5 => {
                const base = abi.read32(abi.read32(0x08000608));
                const x_cur = rt.sext16(abi.read16(r5_st +% 0x8));
                const y_cur = rt.sext16(abi.read16(r5_st +% 0xA));
                const row_off = abi.read16(base +% abi.read32(0x0800060C) +% (y_cur << 1));
                if (abi.read8(base +% abi.read32(0x08000610) +% (row_off +% x_cur)) == 2) {
                    rt.r[0] = x_cur;
                    rt.r[1] = y_cur;
                    _ = abi.call(map.viewport.mapRenderTileScanLoopAAbi, 0x080005FF);
                    if (rt.r[0] == 0) r6_val = 0x6;
                }
            },
            else => {
                if ((abi.read16(r5_st) & (0x80 << 6)) != 0) r6_val = 0x6;
            },
        }
    }
    mapCameraStepMainTick(r6_val, r7_val);
}

fn mapCameraStepPopRet() void {
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuMapCameraStepAAbi() callconv(.c) void {
    if (!abi.enter(0x080004BC)) return;
    const saved_lr = rt.r[14];
    const saved_r8 = rt.r[8];
    const p4 = abi.read32(0x0800050C);
    const st0 = abi.read32(p4);
    if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(st0 +% 0x6))))) != 0) {
        abi.write8(st0 +% 0x6, 0);
        const st1 = abi.read32(p4);
        abi.write16(st1 +% 0x2, 0);
        const src = abi.read32(0x08000510);
        abi.write16(st1 +% 0x8, @truncate(abi.read16(src)));
        abi.write16(st1 +% 0xA, @truncate(abi.read16(src +% 0x2)));
        _ = abi.call(menuEnqueueUiTilesetDmaAbi, 0x080004E5);
        mapCameraStepInitTail();
    }
    const st = abi.read32(p4);
    if (abi.read16(st +% 0x2) != 0) {
        mapCameraStepRun(p4, st);
    } else {
        abi.write16(st +% 0x2, 1);
    }
    rt.r[8] = saved_r8;
    rt.recompReturn(saved_lr);
}

pub fn menuMapCameraStepBAbi() callconv(.c) void {
    if (!abi.enter(0x080004E6)) return;
    mapCameraStepInitTail();
    const st = abi.read32(rt.r[4]);
    if (abi.read16(st +% 0x2) != 0) {
        mapCameraStepRun(rt.r[4], st);
    } else {
        abi.write16(st +% 0x2, 1);
    }
    mapCameraStepPopRet();
}

pub fn menuMapCameraStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0800050C)) return;
    const r1_in = (rt.r[6] << 2) << 8;
    mapCameraStepRun(rt.r[4], r1_in);
    mapCameraStepPopRet();
}

fn overviewStep66Anim() void {
    const p6_d = abi.read32(0x08001D4C);
    const p68 = abi.read32(p6_d) +% 0x68;
    var v68: i32 = @as(i16, @bitCast(@as(u16, @truncate(abi.read16(p68) +% 0x20))));
    if (v68 > 0xFF) v68 = 0x80 << 1;
    abi.write16(p68, @truncate(@as(u32, @bitCast(v68))));

    const angle = rt.asrConst(@as(u32, @bitCast((0x80 << 1) - v68)), 4);
    rt.r[0] = angle;
    _ = math.cosDegCall(0x08001C91);
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    rt.r[1] = rt.sext16(abi.read16(abi.read32(p6_d) +% 0x68));
    _ = math.divSigned32Call(0x08001CA1);
    const p10 = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = angle;
    _ = math.sinDegCall(0x08001CAD);
    var sin_v: i32 = -@as(i32, @bitCast(rt.asrConst(rt.r[0] << 16, 14)));
    if (sin_v < 0) sin_v += 0xFF;
    const r9_v = rt.asrConst(@as(u32, @bitCast(sin_v)), 8);

    rt.r[0] = angle;
    _ = math.sinDegCall(0x08001CC3);
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    rt.r[1] = rt.sext16(abi.read16(abi.read32(p6_d) +% 0x68));
    _ = math.divSigned32Call(0x08001CD3);
    const r8_v = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = angle;
    _ = math.cosDegCall(0x08001CDF);
    var cos_v: i32 = @bitCast(rt.asrConst(rt.r[0] << 16, 16));
    if (cos_v < 0) cos_v += 0x3F;
    abi.write32(rt.r[13], rt.asrConst(@as(u32, @bitCast(cos_v)), 6));

    rt.r[0] = 0;
    rt.r[1] = p10;
    rt.r[2] = r9_v;
    rt.r[3] = r8_v;
    _ = sprite_anim.stepSpriteAnimCall(0x08001CF9);

    const p67 = abi.read32(p6_d) +% 0x67;
    abi.write8(p67, @truncate(abi.read8(p67) -% 1));
    const s_next = abi.read32(p6_d);
    if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(s_next +% 0x67))))) < 0) {
        abi.write8(s_next +% 0x66, 0);
        abi.write8(abi.read32(p6_d) +% 0x65, 0);
    }
}

pub fn menuOverviewRenderCompositeAbi() callconv(.c) void {
    if (!abi.enter(0x080019AC)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x14;
    const p2 = abi.read32(0x080019E8);
    const s3 = abi.read32(p2);
    const x_cur = rt.sext16(abi.read16(s3 +% 0x8));
    const cam_x = rt.asrConst(@as(u32, abi.read16(abi.read32(abi.read32(0x080019EC)) +% 0x4)) << 16, 20);
    const rel_x: i32 = @bitCast(x_cur -% cam_x);
    var r13_0c: u32 = 1;

    switch (abi.read16(s3 +% 0x4C)) {
        1 => {
            rt.r[13] +%= 0x14;
            rt.recompReturn(saved_lr);
            return;
        },
        0 => {
            const p54 = s3 +% 0x54;
            var v54: i32 = @as(i16, @bitCast(abi.read16(p54))) + 2;
            if (v54 > 7) v54 = 8;
            abi.write16(p54, @truncate(@as(u32, @bitCast(v54))));
            const p50 = s3 +% 0x50;
            const v50: i32 = @as(i16, @bitCast(abi.read16(p50))) + v54;
            if (v50 > 0xB7) {
                abi.write16(p50, 0xB8);
                abi.write16(s3 +% 0x4C, @truncate(r13_0c));
            } else {
                abi.write16(p50, @truncate(@as(u32, @bitCast(v50))));
            }
            r13_0c = 0;
        },
        0xA => {
            const p54 = s3 +% 0x54;
            var v54: i32 = @as(i16, @bitCast(abi.read16(p54))) + 1;
            if (v54 > 7) v54 = 8;
            abi.write16(p54, @truncate(@as(u32, @bitCast(v54))));
            const p50 = s3 +% 0x50;
            const v50: i32 = @as(i16, @bitCast(abi.read16(p50))) - v54;
            if (v50 < 0x6A) {
                abi.write16(p50, 0x6A);
                abi.write16(s3 +% 0x4C, 0xB);
            } else {
                abi.write16(p50, @truncate(@as(u32, @bitCast(v50))));
            }
        },
        else => {},
    }

    const st_b = abi.read32(p2);
    const p4a = st_b +% 0x4A;
    switch (abi.read16(p4a)) {
        0 => {
            if (rel_x < 0x7) {
                abi.write16(st_b +% 0x3E, 1);
                abi.write16(p4a, 0x64);
            }
        },
        0xA => {
            const p4e = st_b +% 0x4E;
            const v: i32 = @as(i16, @bitCast(abi.read16(p4e)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0x8C << 5) - v)), 3));
            const next: u32 = @as(u16, @truncate(@as(u32, @bitCast(v + delta))));
            if (@as(i32, @bitCast(next << 16)) < @as(i32, @bitCast(abi.read32(0x08001AD4)))) {
                abi.write16(p4e, @truncate(abi.read32(0x08001AD8)));
                abi.write16(p4a, 0x14);
            } else {
                abi.write16(p4e, @truncate(next));
            }
        },
        0x14 => {
            const p4e = st_b +% 0x4E;
            const v: i32 = @as(i16, @bitCast(abi.read16(p4e)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast(0xA0 - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            if (next >= 0) {
                abi.write16(p4e, @truncate(@as(u32, @bitCast(next))));
            } else {
                abi.write16(p4e, 0);
                abi.write16(p4a, 0x1E);
            }
        },
        0x1E => {
            if (rel_x >= 0x7) {
                abi.write16(st_b +% 0x3E, 1);
                abi.write16(p4a, 0x64);
            }
        },
        0x64 => {
            const p4e = st_b +% 0x4E;
            const v: i32 = @as(i16, @bitCast(abi.read16(p4e)));
            const target: i32 = @bitCast(abi.read32(0x08001B38));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast(target - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            const limit: i32 = @bitCast(abi.read32(0x08001B3C));
            if (next < limit) {
                abi.write16(p4e, @truncate(0x8D << 5));
                abi.write16(p4a, 0x6E);
            } else {
                abi.write16(p4e, @truncate(@as(u32, @bitCast(next))));
            }
        },
        0x6E => {
            const p4e = st_b +% 0x4E;
            const v: i32 = @as(i16, @bitCast(abi.read16(p4e)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0xB4 << 4) - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            if (next <= (0xCA << 4)) {
                abi.write16(p4e, @truncate(0xCA << 4));
                abi.write16(p4a, 0x78);
            } else {
                abi.write16(p4e, @truncate(@as(u32, @bitCast(next))));
            }
        },
        0x78 => {
            if (rel_x <= 0x7) {
                abi.write16(st_b +% 0x3E, 0);
                abi.write16(p4a, 0xA);
            }
        },
        else => {},
    }

    const p6 = abi.read32(0x08001BD0);
    const s_c = abi.read32(p6);
    const x_panel: u32 = @bitCast(rt.asrConst(@as(u32, abi.read16(s_c +% 0x4E)) << 16, 20));
    const f7_nonzero = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s_c +% 0x7))))) != 0;
    const f7_u32: u32 = @intFromBool(f7_nonzero);
    var r7_val: i32 = undefined;
    if (!f7_nonzero) {
        if ((abi.read16(s_c) & 0x40) == 0) {
            rt.r[0] = 0;
            rt.r[1] = x_panel +% 0x7;
            rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(s_c +% 0x50)))) + 0x26);
            rt.r[3] = abi.read16(s_c +% 0x2A);
            abi.write32(rt.r[13], f7_u32);
            abi.write32(rt.r[13] +% 0x4, r13_0c);
            _ = abi.call(menuPanelDmaDrawDAbi, 0x08001BB9);
        }
        const s1 = abi.read32(p6);
        r7_val = @as(i16, @bitCast(abi.read16(s1 +% 0x50)));
        if ((abi.read16(s1 +% 0x2A) & 0x1F) == 0x8) r7_val += 0x6;
    } else {
        if ((abi.read16(s_c) & 0x40) == 0) {
            rt.r[0] = 0;
            rt.r[1] = x_panel +% 0x7;
            rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(s_c +% 0x50)))) + 0x26);
            rt.r[3] = abi.read16(s_c +% 0x24);
            abi.write32(rt.r[13], 0x40);
            abi.write32(rt.r[13] +% 0x4, r13_0c);
            _ = abi.call(menuPanelDmaDrawEAbi, 0x08001BFD);
        }
        r7_val = @as(i16, @bitCast(abi.read16(abi.read32(p6) +% 0x50)));
    }

    const p4_d = abi.read32(0x08001C2C);
    const s_d = abi.read32(p4_d);
    if (abi.read8(s_d +% 0x65) != 0) {
        const st66 = abi.read8(s_d +% 0x66);
        switch (st66) {
            0 => {
                abi.write8(s_d +% 0x67, 0xA);
                abi.write8(s_d +% 0x66, 0x8);
                abi.write16(s_d +% 0x68, 0);
            },
            0x8, 0x9 => {
                if (st66 == 0x9) _ = abi.call(menuPlaySfxAndSyncCursorAbi, 0x08001C53);
                const p66 = abi.read32(abi.read32(0x08001D4C)) +% 0x66;
                abi.write8(p66, @truncate(abi.read8(p66) +% 1));
                overviewStep66Anim();
            },
            0xA => overviewStep66Anim(),
            else => {},
        }
    }

    const s_e = abi.read32(abi.read32(0x08001D4C));
    if ((abi.read16(s_e) & 0x40) == 0) {
        rt.r[0] = 0;
        rt.r[1] = x_panel +% 0xB;
        rt.r[2] = @bitCast(r7_val);
        abi.write32(rt.r[13], 1);
        abi.write32(rt.r[13] +% 0x4, f7_u32);
        abi.write32(rt.r[13] +% 0x8, r13_0c);
        if (!f7_nonzero) {
            rt.r[3] = abi.read16(s_e +% 0x2A);
            _ = abi.call(menuPanelDmaDrawAAbi, 0x08001D9F);
        } else {
            rt.r[3] = abi.read16(s_e +% 0x24);
            _ = abi.call(menuPanelDmaDrawBAbi, 0x08001D69);
        }
    }

    rt.r[0] = x_panel;
    rt.r[1] = @bitCast(r7_val);
    _ = abi.call(menuDispatchFourIconRowsAbi, 0x08001DC9);

    const p6_f = abi.read32(0x08001E54);
    const v50_f = @as(i16, @bitCast(abi.read16(abi.read32(p6_f) +% 0x50)));
    if (v50_f <= 0x9F) {
        rt.r[0] = x_panel;
        rt.r[1] = 0x26;
        _ = abi.call(menuUploadPalAndMinimapAAbi, 0x08001DDF);

        const s_f = abi.read32(p6_f);
        if ((abi.read16(s_f) & 0x40) == 0) {
            rt.r[0] = x_panel;
            rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(s_f +% 0x50)))) - 0xA);
            _ = abi.call(menuDrawDigitsAndPanelAAbi, 0x08001DFB);

            const mask = abi.read32(0x08001E58);
            rt.r[0] = (x_panel +% 0x2) & mask;
            rt.r[1] = (abi.read16(abi.read32(p6_f) +% 0x50) -% 1) & 0xFF;
            rt.r[2] = abi.read32(0x08001E5C);
            rt.r[3] = 0xD0 << 8;
            _ = hw.drawDispatchCall(0x08001E19);

            rt.r[0] = x_panel & mask;
            rt.r[1] = rt.sext16(abi.read16(abi.read32(p6_f) +% 0x50));
            rt.r[2] = abi.read32(0x08001E60);
            rt.r[3] = 0xC0 << 6;
            _ = hw.drawDispatchCall(0x08001E2F);
        }
        if (abi.read16(abi.read32(p6_f) +% 0x4) != 0x4) {
            rt.r[0] = abi.read32(0x08001E64);
            rt.r[1] = 0x98 << 2;
            rt.r[2] = 0x20;
            _ = dma.copyPaletteCall(0x08001E43);
        }
    }

    rt.r[13] +%= 0x14;
    rt.recompReturn(saved_lr);
}

pub fn menuDrawDigitsAndPanelAAbi() callconv(.c) void {
    if (!abi.enter(0x08001E68)) return;
    const saved_lr = rt.r[14];
    const y_val = rt.r[1] & 0xFF;
    const p5_init = abi.read32(0x08001E88);
    const st = abi.read32(p5_init);
    switch (abi.read8(st +% 0x64)) {
        0 => {
            const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(st +% 0x7))));
            var enter_a = false;
            if (f7 == 0) {
                rt.r[0] = abi.read16(st +% 0x2A);
                _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x08001EA5);
                enter_a = rt.r[0] != 0;
            } else {
                enter_a = abi.read16(st +% 0x24) != 0x19;
            }
            if (enter_a) {
                const s1 = abi.read32(0x08001ED8);
                const st1 = abi.read32(s1);
                const f3e = rt.sext16(abi.read16(st1 +% 0x3E));
                abi.write8(st1 +% 0x64, if (f3e == 0) 0xA else 0x32);
                abi.write16(abi.read32(s1) +% 0x60, @truncate(0x8C << 5));
            }
        },
        0xA => {
            const p60 = st +% 0x60;
            const v: i32 = @as(i16, @bitCast(abi.read16(p60)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0xBE << 4) - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            if (next <= (0xCC << 4)) {
                abi.write16(p60, @truncate(0xCC << 4));
                abi.write8(st +% 0x64, 0x14);
            } else {
                abi.write16(p60, @truncate(@as(u32, @bitCast(next))));
            }
        },
        0x14 => {
            const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(st +% 0x7))));
            var set_1e = false;
            if (f7 == 0) {
                rt.r[0] = abi.read16(st +% 0x2A);
                _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x08001F1B);
                set_1e = rt.r[0] == 0;
            } else {
                set_1e = abi.read16(st +% 0x24) == 0x19;
            }
            if (set_1e) abi.write8(abi.read32(p5_init) +% 0x64, 0x1E);
        },
        0x1E => {
            const p60 = st +% 0x60;
            const v: i32 = @as(i16, @bitCast(abi.read16(p60)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0x8C << 5) - v)), 3));
            const next: u32 = @as(u16, @truncate(@as(u32, @bitCast(v + delta))));
            abi.write16(p60, @truncate(next));
            if (@as(i32, @bitCast(next << 16)) < @as(i32, @bitCast(abi.read32(0x08001F8C)))) {
                abi.write16(p60, @truncate(0x87 << 5));
                const f3e = rt.sext16(abi.read16(st +% 0x3E));
                if (f3e == 0) {
                    if (abi.read16(st +% 0x4) == 1) abi.write8(st +% 0x64, 0x32);
                } else {
                    abi.write8(st +% 0x64, 0);
                }
            }
        },
        else => {},
    }

    const p5 = abi.read32(0x08001F90);
    const st2 = abi.read32(p5);
    switch (abi.read8(st2 +% 0x64)) {
        0x32 => {
            const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(st2 +% 0x7))));
            if (f7 == 0) {
                rt.r[0] = abi.read16(st2 +% 0x2A);
                _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x08001FA9);
                if (rt.r[0] == 0) {
                    rt.recompReturn(saved_lr);
                    return;
                }
            } else if (abi.read16(st2 +% 0x24) == 0x19) {
                rt.recompReturn(saved_lr);
                return;
            }
            const p3 = abi.read32(0x08001FD8);
            const s1 = abi.read32(p3);
            const f3e = rt.sext16(abi.read16(s1 +% 0x3E));
            abi.write8(s1 +% 0x64, if (f3e == 0) 0x3C else 0);
            abi.write16(abi.read32(p3) +% 0x60, @truncate(abi.read32(0x08001FDC)));
        },
        0x3C => {
            const p60 = st2 +% 0x60;
            const v: i32 = @as(i16, @bitCast(abi.read16(p60)));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast((0xC8 << 2) - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            abi.write16(p60, @truncate(@as(u32, @bitCast(next))));
            if (next <= 0xBF) {
                abi.write16(p60, 0xC0);
                abi.write8(st2 +% 0x64, 0x46);
            }
        },
        0x46 => {
            const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(st2 +% 0x7))));
            const f3e = rt.sext16(abi.read16(st2 +% 0x3E));
            if (f7 == 0) {
                var clear_flag = f3e != 0;
                if (!clear_flag) {
                    rt.r[0] = abi.read16(st2 +% 0x2A);
                    _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x0800201D);
                    clear_flag = rt.r[0] == 0;
                }
                if (clear_flag) abi.write8(abi.read32(p5) +% 0x64, 0x50);
            } else if (f3e != 0 or abi.read16(st2 +% 0x24) == 0x19) {
                abi.write8(st2 +% 0x64, 0x50);
            }
        },
        0x50 => {
            const p60 = st2 +% 0x60;
            const v: i32 = @as(i16, @bitCast(abi.read16(p60)));
            const target: i32 = @bitCast(abi.read32(0x080020B0));
            const delta: i32 = @bitCast(rt.asrConst(@as(u32, @bitCast(target - v)), 3));
            const next: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(v + delta))))));
            const limit: i32 = @bitCast(abi.read32(0x080020B4));
            if (next <= limit) {
                const f3e = rt.sext16(abi.read16(st2 +% 0x3E));
                abi.write16(p60, @truncate(@as(u32, @bitCast(limit))));
                abi.write8(st2 +% 0x64, if (f3e == 0) 0x32 else 0);
            } else {
                abi.write16(p60, @truncate(@as(u32, @bitCast(next))));
            }
        },
        else => {},
    }

    const p4 = abi.read32(0x080020B8);
    const x_val = rt.asrConst(@as(u32, abi.read16(abi.read32(p4) +% 0x60)) << 16, 20);
    const mask = abi.read32(0x080020BC);
    const y_shifted = y_val << 16;
    rt.r[0] = x_val & mask;
    rt.r[1] = rt.asrConst(y_shifted, 16);
    rt.r[2] = abi.read32(0x080020C0);
    rt.r[3] = 0xD0 << 8;
    _ = hw.drawDispatchCall(0x0800208F);

    const s = abi.read32(p4);
    const s_f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(s +% 0x7))));
    rt.r[0] = (x_val +% 0x1A) & mask;
    rt.r[1] = y_shifted >> 16;
    if (s_f7 == 0) {
        const n: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% 0x12)))));
        rt.r[2] = @bitCast(0x3C - n);
        _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020AD);
    } else {
        const off2f: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% 0x2F)))));
        const n: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(s +% @as(u32, @bitCast(off2f)) +% 0x12)))));
        rt.r[2] = @bitCast(0x32 - n);
        _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020E5);
    }
    rt.recompReturn(saved_lr);
}

fn drawTrigBadgeIfActive(idx: u32) void {
    const p7 = abi.read32(0x080033C4);
    const s0 = abi.read32(p7);
    if (abi.read8(s0 +% 0x76 +% idx) == 0) return;

    const off38 = idx << 1;
    abi.write32(rt.r[13] +% 0x38, off38);

    rt.r[0] = rt.sext16(abi.read16(s0 +% 0x92 +% off38));
    _ = math.cosDegCall(0x080032C3);
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    const s1 = abi.read32(p7);
    rt.r[1] = rt.sext16(abi.read16(s1 +% 0x8A +% off38));
    _ = math.divSigned32Call(0x080032D9);
    const r9_val = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = rt.sext16(abi.read16(s1 +% 0x92 +% off38));
    _ = math.sinDegCall(0x080032F1);
    rt.r[0] = @bitCast(-@as(i32, @bitCast(rt.asrConst(rt.r[0] << 16, 14))));
    const s2 = abi.read32(p7);
    rt.r[1] = rt.sext16(abi.read16(s2 +% 0x8A +% off38));
    _ = math.divSigned32Call(0x08003309);
    const div0 = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = rt.sext16(abi.read16(s2 +% 0x92 +% off38));
    _ = math.sinDegCall(0x0800331F);
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    const s3 = abi.read32(p7);
    rt.r[1] = rt.sext16(abi.read16(s3 +% 0x8A +% off38));
    _ = math.divSigned32Call(0x08003335);
    const sin_div = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = rt.sext16(abi.read16(s3 +% 0x92 +% off38));
    _ = math.cosDegCall(0x08003349);
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    const s4 = abi.read32(p7);
    rt.r[1] = rt.sext16(abi.read16(s4 +% 0x8A +% off38));
    _ = math.divSigned32Call(0x0800335D);
    const cos_div = rt.asrConst(rt.r[0] << 16, 16);

    abi.write32(rt.r[13], cos_div);
    rt.r[0] = idx +% 0x1;
    rt.r[1] = r9_val;
    rt.r[2] = div0;
    rt.r[3] = sin_div;
    _ = sprite_anim.stepSpriteAnimCall(0x08003373);

    const x_off: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(rt.r[13] +% idx +% 0x1C)))));
    const y_off: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(rt.r[13] +% idx +% 0x20)))));
    const base_x: i32 = @bitCast(abi.read32(rt.r[13] +% 0x2C));
    const base_y: i32 = @bitCast(abi.read32(rt.r[13] +% 0x30));
    rt.r[0] = @as(u32, @bitCast(x_off +% base_x)) & abi.read32(0x080033C8);
    rt.r[1] = (@as(u32, @bitCast(y_off +% base_y)) & 0xFF) | (0xC0 << 2);
    rt.r[2] = abi.read32(rt.r[13] +% (idx << 2) +% 0xC);
    rt.r[3] = 0x80 << 7;
    _ = hw.drawDispatchCall(0x080033B5);
}

fn drawTrigIconStripBody(idx: u32) void {
    rt.r[2] = 0x8;
    _ = abi.call(crt.cMemcpy, 0x0800312D);
    const p0c = rt.r[13] +% 0xC;
    abi.write32(rt.r[13] +% 0x34, p0c);
    const src0 = abi.read32(0x08003178);
    var k: u32 = 0;
    while (k < 16) : (k += 4) {
        abi.write32(p0c +% k, abi.read32(src0 +% k));
    }

    rt.r[0] = rt.r[13] +% 0x1C;
    rt.r[1] = abi.read32(0x0800317C);
    rt.r[2] = 0x4;
    _ = abi.call(crt.cMemcpy, 0x0800314B);

    rt.r[0] = rt.r[13] +% 0x20;
    rt.r[1] = abi.read32(0x08003180);
    rt.r[2] = 0x4;
    _ = abi.call(crt.cMemcpy, 0x08003157);

    const p9 = abi.read32(0x08003184);
    const st = abi.read32(p9);
    const off2 = idx << 1;
    const p76 = st +% 0x76 +% idx;
    switch (abi.read8(p76)) {
        0 => {
            rt.r[0] = abi.read16(rt.r[13] +% off2 +% 0x4);
            rt.r[1] = rt.r[13] +% 0x24;
            rt.r[2] = rt.r[13] +% 0x28;
            _ = abi.call(map.minimap.mapMinimapRowComputeAbi, 0x080031A7);
            if (rt.r[0] != 0) {
                const s1 = abi.read32(p9);
                abi.write8(s1 +% 0x76 +% idx, 0xA);
                abi.write16(s1 +% 0x8A +% off2, 0x5);
                abi.write16(s1 +% 0x92 +% off2, 0);
            }
        },
        0xA => {
            const p92 = st +% 0x92 +% off2;
            const v92: i32 = @as(i16, @bitCast(abi.read16(p92)));
            const next92 = if (v92 - 0x20 >= 0) v92 - 0x20 else v92 + (0xA4 << 1);
            abi.write16(p92, @truncate(@as(u32, @bitCast(next92))));

            const p8a = st +% 0x8A +% off2;
            const v8a: i32 = @as(i16, @bitCast(abi.read16(p8a)));
            var next8a: u32 = @bitCast(v8a + 0xA);
            if (@as(i32, @bitCast(next8a)) > 0xFF) {
                next8a = 0x80 << 1;
                abi.write8(p76, 0x14);
                abi.write16(abi.read32(p9) +% 0x92 +% off2, 0);
            }
            abi.write16(abi.read32(p9) +% 0x8A +% off2, @truncate(next8a));
        },
        0x14 => {
            rt.r[0] = abi.read16(rt.r[13] +% off2 +% 0x4);
            rt.r[1] = rt.r[13] +% 0x24;
            rt.r[2] = rt.r[13] +% 0x28;
            _ = abi.call(map.minimap.mapMinimapRowComputeAbi, 0x0800322F);
            if (rt.r[0] == 0) {
                const s1 = abi.read32(p9);
                abi.write8(s1 +% 0x76 +% idx, 0x1E);
                abi.write16(s1 +% 0x92 +% off2, 0);
                abi.write16(s1 +% 0x8A +% off2, @truncate(0x80 << 1));
            }
        },
        0x1E => {
            const p92 = st +% 0x92 +% off2;
            const v92: i32 = @as(i16, @bitCast(abi.read16(p92)));
            const next92 = if (v92 - 0x20 >= 0) v92 - 0x20 else v92 + (0xA4 << 1);
            abi.write16(p92, @truncate(@as(u32, @bitCast(next92))));

            const p8a = st +% 0x8A +% off2;
            const v8a: i32 = @as(i16, @bitCast(abi.read16(p8a)));
            var next8a: i32 = v8a - 0x20;
            if (next8a <= 0) {
                next8a = 1;
                abi.write8(p76, 0);
            }
            abi.write16(abi.read32(p9) +% 0x8A +% off2, @truncate(@as(u32, @bitCast(next8a))));
        },
        else => {},
    }
    drawTrigBadgeIfActive(idx);
}

pub fn menuDrawTrigIconStripAAbi() callconv(.c) void {
    if (!abi.enter(0x08003110)) return;
    const saved_lr = rt.r[14];
    const idx = rt.r[0];
    rt.r[13] -%= 0x3C;
    abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
    abi.write32(rt.r[13] +% 0x30, rt.r[2]);
    rt.r[1] = abi.read32(0x08003174);
    rt.r[0] = rt.r[13] +% 0x4;
    drawTrigIconStripBody(idx);
    rt.r[13] +%= 0x3C;
    rt.recompReturn(saved_lr);
}

pub fn menuDrawTrigIconStripBAbi() callconv(.c) void {
    if (!abi.enter(0x08003126)) return;
    drawTrigIconStripBody(rt.r[10]);
    rt.r[13] +%= 0x3C;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuBootDrawFramePairBAbi() callconv(.c) void {
    if (!abi.enter(0x08000302)) return;
    abi.write8(rt.r[2] +% 0x6, 0);
    abi.write16(abi.read32(rt.r[4]) +% 0x2, 0);
    _ = abi.call(menuCopyAndDmaFrameTilesAbi, 0x0800030F);
    const st = abi.read32(rt.r[4]);
    if (abi.read16(st +% 0x2) == 0) {
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(st +% 0x46)))));
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(st +% 0x48)))));
        rt.r[2] = abi.read32(0x0800033C);
        rt.r[3] = 0xD0 << 8;
        _ = hw.drawDispatchCall(0x0800032F);
        _ = abi.call(menuDrawFrameHeaderAAbi, 0x08000333);
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuBootNoopReturnAAbi() callconv(.c) void {
    if (!abi.enter(0x08000400)) return;
    if ((abi.read16(abi.read32(abi.read32(0x08000418))) & 0x8) == 0) {
        abi.write16(rt.r[2] +% 0x2, 0x50);
        abi.write32(rt.r[2] +% 0xC, 0xA);
    }
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuBackdropCopyModeAAbi() callconv(.c) void {
    if (!abi.enter(0x08000904)) return;
    const idx_ptr = rt.r[2] +% rt.r[4] +% rt.r[0];
    const off: i32 = @as(i16, @bitCast(abi.read16(rt.r[3] +% 0x8)));
    const idx = abi.read16(idx_ptr) +% @as(u32, @bitCast(off));
    rt.r[0] = abi.read8(rt.r[2] +% abi.read32(0x0800092C) +% idx);
    _ = abi.call(menuBackdropDmaUpdateAbi, 0x0800091D);
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuClearSlotAndBootAbi() callconv(.c) void {
    if (!abi.enter(0x08000A3C)) return;
    const saved_lr = rt.r[14];
    _ = abi.call(menuBootFlowDispatchAbi, 0x08000A43);
    _ = abi.call(menuRebuildOverviewScreenAbi, 0x08000A47);
    if ((abi.read16(abi.read32(abi.read32(0x08000A68))) & (0x80 << 7)) != 0) {
        rt.r[0] = abi.read8(abi.read32(0x08000A6C));
        _ = proc.clearProcSlotCall(0x08000A5F);
        abi.write32(abi.read32(0x08000A70), 0);
    }
    rt.recompReturn(saved_lr);
}

pub fn menuIndirectDispatchAAbi() callconv(.c) void {
    if (!abi.enter(0x08000E40)) return;
    const key = (rt.r[0] & 0x1F) -% 1;
    if (key > 0x12) {
        rt.r[0] = 0;
        rt.recompReturn(rt.r[14]);
        return;
    }
    const target = abi.read32(abi.read32(0x08000E54) +% (key << 2));
    rt.r[0] = switch (target & ~@as(u32, 1)) {
        0x08000EA4 => 0x1,
        0x08000EA8 => 0x2,
        0x08000EAC => 0x3,
        0x08000EB0 => 0x4,
        0x08000EB4 => 0x5,
        0x08000EB8 => 0x6,
        0x08000EBC => 0x7,
        0x08000EC0 => 0x8,
        0x08000EC4 => 0x9,
        0x08000EC8 => 0xA,
        0x08000ECC => 0xB,
        0x08000ED0 => 0xC,
        0x08000ED4 => 0xD,
        0x08000ED8 => 0xE,
        0x08000EDC => 0x13,
        0x08000EE0 => 0x0,
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
    };
    rt.recompReturn(rt.r[14]);
}

pub fn menuIndirectDispatchBAbi() callconv(.c) void {
    if (!abi.enter(0x08000EE4)) return;
    const key = rt.r[0] -% 0x6;
    if (key > 0x88) {
        rt.r[0] = 0;
        rt.recompReturn(rt.r[14]);
        return;
    }
    const target = abi.read32(abi.read32(0x08000EF8) +% (key << 2));
    rt.r[0] = switch (target & ~@as(u32, 1)) {
        0x08001120 => 0xE1 << 1,
        0x08001126 => abi.read32(0x0800112C),
        0x08001130 => 0xE6 << 1,
        0x08001136 => abi.read32(0x0800113C),
        0x08001140 => 0xEB << 1,
        0x08001146 => 0xE0 << 1,
        0x0800114C => abi.read32(0x08001150),
        0x08001154 => 0xE5 << 1,
        0x0800115A => abi.read32(0x08001160),
        0x08001164 => 0xEA << 1,
        0x0800116A => abi.read32(0x08001170),
        0x08001174 => 0xE4 << 1,
        0x0800117A => abi.read32(0x08001180),
        0x08001184 => 0xE9 << 1,
        0x0800118A => abi.read32(0x08001190),
        0x08001194 => 0xE2 << 1,
        0x0800119A => abi.read32(0x080011A0),
        0x080011A4 => 0xE7 << 1,
        0x080011AA => abi.read32(0x080011B0),
        0x080011B4 => 0xEC << 1,
        0x080011BA => abi.read32(0x080011C0),
        0x080011C4 => 0xE3 << 1,
        0x080011CA => abi.read32(0x080011D0),
        0x080011D4 => 0xE8 << 1,
        0x080011DA => abi.read32(0x080011E0),
        0x080011DC => 0,
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
    };
    rt.recompReturn(rt.r[14]);
}

pub fn menuRebuildOverviewScreenAbi() callconv(.c) void {
    if (!abi.enter(0x08002CD4)) return;
    const saved_lr = rt.r[14];
    _ = abi.call(menuOverviewRenderCompositeAbi, 0x08002CDB);
    const st = abi.read32(abi.read32(0x08002CF8));
    if ((abi.read16(st) & 0x20) == 0) {
        if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(st +% 0x7))))) == 0) {
            _ = abi.call(menuPanelCompositeUpdateAbi, 0x08002CF5);
        } else {
            _ = abi.call(menuPanelSpawnAndDrawAbi, 0x08002D01);
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn menuDrawDigitsOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x08003602)) return;
    rt.r[2] = rt.r[2] +% 0x1;
    rt.r[0] = rt.r[4];
    rt.r[1] = 0xE;
    _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0800360D);
    rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(abi.read32(rt.r[6]) +% 0xA)))) + 1);
    rt.r[0] = rt.r[4];
    rt.r[1] = 0x18;
    _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0800361D);
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuClearProcSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x08003714)) return;
    const saved_lr = rt.r[14];
    const ptr = abi.read32(0x08003734);
    var val: i32 = @as(i32, @intCast(abi.read16(ptr))) + 1;
    if (val > 6) {
        val = 6;
        rt.r[0] = abi.read8(abi.read32(0x08003738));
        _ = proc.clearProcSlotCall(0x0800372B);
    }
    abi.write16(ptr, @truncate(@as(u32, @bitCast(val))));
    rt.recompReturn(saved_lr);
}

pub fn menuClearProcSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x0800373C)) return;
    const saved_lr = rt.r[14];
    const ptr = abi.read32(0x0800375C);
    var val: i32 = @as(i32, @intCast(abi.read16(ptr))) - 1;
    if (val <= 0) {
        val = 0;
        rt.r[0] = abi.read8(abi.read32(0x08003760));
        _ = proc.clearProcSlotCall(0x08003753);
    }
    abi.write16(ptr, @truncate(@as(u32, @bitCast(val))));
    rt.recompReturn(saved_lr);
}

pub fn menuBootTextLookupAbi() callconv(.c) void {
    if (!abi.enter(0x0800028C)) return;
    const saved_lr = rt.r[14];
    const ptr = abi.read32(0x080002D4);
    var st = abi.read32(ptr);
    if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(st +% 0x6))))) != 0) {
        abi.write8(st +% 0x6, 0);
        st = abi.read32(ptr);
        abi.write16(st +% 0x2, 0);
        abi.write32(st +% 0xC, 0x1E);
    }
    if (abi.read16(st +% 0x2) == 0) {
        const cnt = abi.read32(st +% 0xC) -% 1;
        abi.write32(st +% 0xC, cnt);
        if (cnt == 0) {
            abi.write16(st +% 0x2, 1);
            _ = abi.call(setup.menuInitWorkspaceWrapAbi, 0x080002C1);
            rt.r[0] = abi.read32(if (rt.r[0] != 0) @as(u32, 0x080002D8) else @as(u32, 0x080002DC));
            _ = abi.call(state.init.stateLookupTextResourceAbi, 0x080002CF);
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn menuBootDrawFramePairAAbi() callconv(.c) void {
    if (!abi.enter(0x080002F4)) return;
    const saved_lr = rt.r[14];
    const ptr = abi.read32(0x08000338);
    const st0 = abi.read32(ptr);
    if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(st0 +% 0x6))))) != 0) {
        abi.write8(st0 +% 0x6, 0);
        abi.write16(abi.read32(ptr) +% 0x2, 0);
        _ = abi.call(menuCopyAndDmaFrameTilesAbi, 0x0800030F);
    }
    const st = abi.read32(ptr);
    if (abi.read16(st +% 0x2) == 0) {
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(st +% 0x46)))));
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(st +% 0x48)))));
        rt.r[2] = abi.read32(0x0800033C);
        rt.r[3] = 0xD0 << 8;
        _ = hw.drawDispatchCall(0x0800032F);
        _ = abi.call(menuDrawFrameHeaderAAbi, 0x08000333);
    }
    rt.recompReturn(saved_lr);
}

pub fn menuEnterMainLoopModeAbi() callconv(.c) void {
    if (!abi.enter(0x08000802)) return;
    if ((rt.r[0] & rt.r[3]) != 0) {
        rt.r[0] = 0x3;
        _ = abi.call(crt.setMainLoopMode, 0x08000813);
    } else {
        const masked = rt.r[3] & abi.read32(0x08000840);
        if (masked == (0x80 << 1) or masked == (0x80 << 2)) {
            abi.write8(abi.read32(rt.r[2]) +% 0x7, if (masked == (0x80 << 1)) 0 else 1);
            rt.r[0] = 0x2;
            _ = abi.call(crt.setMainLoopMode, 0x08000859);
        } else {
            const st = abi.read32(rt.r[2]);
            const src = abi.read32(0x08000870);
            abi.write16(st +% 0x8, @truncate(abi.read16(src)));
            abi.write16(st +% 0xA, @truncate(abi.read16(src +% 0x2)));
        }
    }
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuSyncMapCursorStateAbi() callconv(.c) void {
    if (!abi.enter(0x08000874)) return;
    const saved_lr = rt.r[14];
    const p5 = abi.read32(0x080008B4);
    const st = abi.read32(p5);
    const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(st +% 0x7))));
    const x: i32 = @as(i16, @bitCast(abi.read16(st +% 0x8)));
    const y: i32 = @as(i16, @bitCast(abi.read16(st +% 0xA)));
    if (f7 != 0) {
        const cur = abi.read16(st +% 0x24);
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        _ = abi.call(map.viewport.mapRenderCursorStateSyncAbi, 0x080008D3);
        if (cur != rt.r[0]) abi.write8(abi.read32(p5) +% 0x65, 1);
    } else {
        const base = abi.read32(abi.read32(0x080008B8));
        const row_off = abi.read16(base +% abi.read32(0x080008BC) +% @as(u32, @bitCast(y << 1)));
        const val = abi.read8(base +% abi.read32(0x080008C0) +% (row_off +% @as(u32, @bitCast(x))));
        if (abi.read16(st +% 0x2A) != val) abi.write8(st +% 0x65, 1);
    }
    rt.recompReturn(saved_lr);
}

pub fn menuPlaySfxAndSyncCursorAbi() callconv(.c) void {
    if (!abi.enter(0x080008E4)) return;
    const saved_lr = rt.r[14];
    _ = sound.playSfxCall(0x65, 0x080008ED);
    const st = abi.read32(abi.read32(0x08000920));
    const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(st +% 0x7))));
    const x: i32 = @as(i16, @bitCast(abi.read16(st +% 0x8)));
    const y: i32 = @as(i16, @bitCast(abi.read16(st +% 0xA)));
    if (f7 != 0) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        _ = abi.call(map.viewport.mapRenderCursorStateSyncAbi, 0x0800093D);
        _ = abi.call(menuBackdropDmaUpdateAbi, 0x08000941);
    } else {
        const base = abi.read32(abi.read32(0x08000924));
        const row_off = abi.read16(base +% abi.read32(0x08000928) +% @as(u32, @bitCast(y << 1)));
        rt.r[0] = abi.read8(base +% abi.read32(0x0800092C) +% (row_off +% @as(u32, @bitCast(x))));
        _ = abi.call(menuBackdropDmaUpdateAbi, 0x0800091D);
    }
    rt.recompReturn(saved_lr);
}

pub fn menuInitTerrainAndHudAbi() callconv(.c) void {
    if (!abi.enter(0x08000A74)) return;
    const saved_lr = rt.r[14];
    const mode = rt.r[0];
    abi.write16(abi.read32(0x08000AB4), 0);
    _ = abi.call(map.terrain.initDefaultTerrainLookupTable, 0x08000A83);
    if (mode == 0) {
        const st = abi.read32(abi.read32(0x08000AB8));
        inline for (.{ 0x4, 0x6, 0x8, 0xA, 0xC, 0xE }) |off| {
            abi.write16(st +% off, @truncate(mode));
        }
        _ = abi.call(map.map_gen.menuBuildRandomMapGridAbi, 0x08000A9B);
    }
    const p0 = abi.read32(0x08000ABC);
    abi.write16(p0, 0);
    abi.write16(p0 +% 0x2, 0);
    const p1 = abi.read32(0x08000AC0);
    abi.write16(p1, 0);
    abi.write16(p1 +% 0x2, 0);
    _ = abi.call(ui.hud.initHudPanelState, 0x08000AAD);
    rt.recompReturn(saved_lr);
}

pub fn menuStateBufferInitAbi() callconv(.c) void {
    if (!abi.enter(0x08001924)) return;
    const key = rt.r[0];
    const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(abi.read32(abi.read32(0x08001954)) +% 0x7))));
    const mask: u32 = if (f7 != 0) 0x3F else 0x1F;
    const tbl: u32 = abi.read32(if (f7 != 0) @as(u32, 0x08001988) else @as(u32, 0x08001958));
    const limit: u32 = if (f7 != 0) 0x12 else 0xD;
    const target = key & mask;
    var i: u32 = 0;
    while (i <= limit) : (i += 1) {
        if ((abi.read16(tbl +% (i << 2)) & mask) == target) {
            rt.r[0] = i;
            rt.recompReturn(rt.r[14]);
            return;
        }
    }
    rt.r[0] = @bitCast(@as(i32, -1));
    rt.recompReturn(rt.r[14]);
}

pub fn menuEnqueueUiTilesetDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08002B50)) return;
    const saved_lr = rt.r[14];
    enqueuePoolDma(0x08002BA8, 0x08002BAC, 0x8C << 3, 0x08002B5F);
    enqueuePoolDma(0x08002BB0, 0x08002BB4, 0x80 << 2, 0x08002B6B);
    const f7: i8 = @bitCast(@as(u8, @truncate(abi.read8(abi.read32(abi.read32(0x08002BB8)) +% 0x7))));
    const src_pool: u32 = if (f7 == 0) 0x08002BC0 else 0x08002BBC;
    enqueuePoolDma(src_pool, 0x08002BC4, 0x80, 0x08002B87);
    enqueuePoolDma(0x08002BC8, 0x08002BCC, 0x80, 0x08002B91);
    enqueuePoolDma(0x08002BD0, 0x08002BD4, 0x40, 0x08002B9B);
    enqueuePoolDma(0x08002BD8, 0x08002BDC, 0x40, 0x08002BA5);
    rt.recompReturn(saved_lr);
}

fn copyAndDmaFrameTilesLoop(
    src_bytes_ptr: u32,
    dst_tbl_ptr: u32,
    tile_base_ptr: u32,
    vram_base_a: u32,
    vram_base_b: u32,
    end_src_ptr: u32,
    sub_one: bool,
    comptime memcpy_pc: u32,
    comptime dma_a_pc: u32,
    comptime dma_b_pc: u32,
) void {
    rt.r[13] -%= 0x4;
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(src_bytes_ptr);
    rt.r[2] = 0x4;
    _ = abi.call(crt.cMemcpy, memcpy_pc);

    var dst_ptr = abi.read32(dst_tbl_ptr) +% 0x4;
    const tile_base = abi.read32(tile_base_ptr);
    const base_a = abi.read32(vram_base_a);
    const base_b = abi.read32(vram_base_b);
    const end_src = abi.read32(end_src_ptr);
    var i: u32 = 0;
    while (i < 4) : (i += 1) {
        var idx: u32 = abi.read8(rt.r[13] +% i);
        if (sub_one) idx -%= 1;
        rt.r[0] = (idx << 8) +% tile_base;
        rt.r[1] = (abi.read32(dst_ptr) << 5) +% base_a;
        rt.r[2] = 0xC0;
        _ = dma.enqueueOrCopyAbiCall(dma_a_pc);

        const dst_b = abi.read32(dst_ptr);
        dst_ptr +%= 0x4;
        rt.r[0] = end_src;
        rt.r[1] = (dst_b << 5) +% base_b;
        rt.r[2] = 0x40;
        _ = dma.enqueueOrCopyAbiCall(dma_b_pc);
    }
    rt.r[13] +%= 0x4;
}

pub fn menuTitleBootTransitionAbi() callconv(.c) void {
    if (!abi.enter(0x08002DEC)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = 0x9;
    rt.r[1] = 0x2;
    rt.r[2] = 0xB;
    rt.r[3] = 0x11;
    _ = abi.call(state.init.stateDrawFramedWindowBoxAAbi, 0x08002E07);
    rt.r[0] = 0x2;
    _ = abi.call(proc.bgControlShadowSetAbi, 0x08002E0D);
    copyAndDmaFrameTilesLoop(
        0x08002E4C,
        0x08002E50,
        0x08002E54,
        0x08002E58,
        0x08002E5C,
        0x08002E60,
        false,
        0x08002DFB,
        0x08002E2F,
        0x08002E3F,
    );
    rt.recompReturn(saved_lr);
}

pub fn menuStepTrigSpriteAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08003332)) return;
    const cos_arg = rt.asrConst(rt.r[0] << 16, 16);
    const s7 = abi.read32(rt.r[7]);
    const off38 = abi.read32(rt.r[13] +% 0x38);
    rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% 0x92 +% off38));
    _ = math.cosDegCall(0x08003349);
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    const off38_b = abi.read32(rt.r[13] +% 0x38);
    rt.r[1] = rt.sext16(abi.read16(s7 +% 0x8A +% off38_b));
    _ = math.divSigned32Call(0x0800335D);
    const cos_div = rt.asrConst(rt.r[0] << 16, 16);

    abi.write32(rt.r[13], cos_div);
    rt.r[0] = rt.r[10] +% 0x1;
    rt.r[1] = rt.r[9];
    rt.r[2] = rt.r[8];
    rt.r[3] = cos_arg;
    _ = sprite_anim.stepSpriteAnimCall(0x08003373);

    const x_off: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(rt.r[13] +% rt.r[10] +% 0x1C)))));
    const y_off: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(rt.r[13] +% rt.r[10] +% 0x20)))));
    const base_x: i32 = @bitCast(abi.read32(rt.r[13] +% 0x2C));
    const base_y: i32 = @bitCast(abi.read32(rt.r[13] +% 0x30));
    rt.r[0] = @as(u32, @bitCast(x_off +% base_x)) & abi.read32(0x080033C8);
    rt.r[1] = (@as(u32, @bitCast(y_off +% base_y)) & 0xFF) | (0xC0 << 2);
    rt.r[2] = abi.read32(rt.r[13] +% (rt.r[10] << 2) +% 0xC);
    rt.r[3] = 0x80 << 7;
    _ = hw.drawDispatchCall(0x080033B5);

    rt.r[13] +%= 0x3C;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn drawFrameHeaderIter(val_arg: u32, idx: u32, x_pos: u32, y_arg: u32, buf_ptr: u32, tbl: u32) void {
    var i = idx;
    var x = x_pos;
    var p = buf_ptr;
    var cur_val = rt.asrConst(val_arg << 16, 16);
    while (true) {
        i +%= 1;
        const tile_ptr = abi.read32(tbl +% (i << 2));
        rt.r[0] = abi.read16(p);
        _ = abi.call(menuTextScratchResetAbi, 0x08003413);
        rt.r[3] = (rt.r[0] << 28) >> 16;
        rt.r[0] = rt.asrConst(y_arg, 16);
        rt.r[1] = cur_val;
        rt.r[2] = tile_ptr;
        _ = hw.drawDispatchCall(0x08003425);
        x +%= 0x11;
        if (i > 3) break;
        p +%= 0x2;
        cur_val = rt.asrConst((x | (0x80 << 3)) << 16, 16);
    }
}

pub fn menuDrawFrameHeaderAAbi() callconv(.c) void {
    if (!abi.enter(0x080033CC)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x8;
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x0800343C);
    rt.r[2] = 0x8;
    _ = abi.call(crt.cMemcpy, 0x080033E3);
    const tbl = abi.read32(0x08003440);
    const first_x: u32 = 0xF;
    drawFrameHeaderIter(first_x | (0x80 << 3), 0, first_x, @as(u32, 0xC8) << 14, rt.r[13] +% 0x2, tbl);
    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

pub fn menuDrawFrameHeaderBAbi() callconv(.c) void {
    if (!abi.enter(0x08003402)) return;
    drawFrameHeaderIter(rt.r[4], rt.r[6], rt.r[8], rt.r[10], rt.r[7], rt.r[9]);
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuCopyAndDmaFrameTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08003444)) return;
    const saved_lr = rt.r[14];
    copyAndDmaFrameTilesLoop(
        0x08003494,
        0x08003498,
        0x0800349C,
        0x080034A0,
        0x080034A4,
        0x080034A8,
        true,
        0x08003453,
        0x08003477,
        0x08003487,
    );
    rt.recompReturn(saved_lr);
}

pub fn menuDrawDigitsDispatchAAbi() callconv(.c) void {
    if (!abi.enter(0x080035CC)) return;
    const saved_lr = rt.r[14];
    const p6 = abi.read32(0x08003624);
    const f3e: i16 = @bitCast(@as(u16, @truncate(abi.read16(abi.read32(p6) +% 0x3E))));
    var x: u32 = if (f3e == 0) 0x2 else 0xCE;
    const attr = @as(u32, 0xD0) << 8;
    rt.r[0] = x;
    rt.r[1] = 0xE;
    rt.r[2] = abi.read32(0x08003628);
    rt.r[3] = attr;
    _ = hw.drawDispatchCall(0x080035EF);
    rt.r[0] = x;
    rt.r[1] = 0x18;
    rt.r[2] = abi.read32(0x0800362C);
    rt.r[3] = attr;
    _ = hw.drawDispatchCall(0x080035FB);
    x +%= 0x18;
    rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(abi.read32(p6) +% 0x8)))) + 1);
    rt.r[0] = x;
    rt.r[1] = 0xE;
    _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0800360D);
    rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(abi.read32(p6) +% 0xA)))) + 1);
    rt.r[0] = x;
    rt.r[1] = 0x18;
    _ = abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0800361D);
    rt.recompReturn(saved_lr);
}

pub fn menuDrawDigitsDispatchBAbi() callconv(.c) void {
    if (!abi.enter(0x08003630)) return;
    const saved_lr = rt.r[14];
    const p1 = abi.read32(0x08003658);
    const st = abi.read32(p1);
    const cur_y: i32 = @as(i16, @bitCast(abi.read16(st +% 0x42)));
    const next_y: i32 = if ((abi.read16(st) & 0x8) == 0)
        (if (cur_y >= -0xA) cur_y - 1 else cur_y)
    else
        (if (cur_y < -2) cur_y + 1 else cur_y);
    abi.write16(st +% 0x42, @truncate(@as(u32, @bitCast(next_y))));
    if (next_y >= -3) {
        const s2 = abi.read32(p1);
        const f3e: i16 = @bitCast(@as(u16, @truncate(abi.read16(s2 +% 0x3E))));
        rt.r[0] = if (f3e == 0) 0x20 else 0xD0;
        rt.r[1] = abi.read8(s2 +% 0x42);
        rt.r[2] = abi.read32(0x080036A0);
        rt.r[3] = 0xD0 << 8;
        _ = hw.drawDispatchCall(0x08003699);
        _ = abi.call(menuDrawDigitsDispatchAAbi, 0x0800369D);
    }
    rt.recompReturn(saved_lr);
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

