//! Lifted Advance Wars Credits & Gallery UI (`0x080720A8..0x08076D2C`).

const std = @import("std");
const rt = @import("runtime");
const link = @import("../link.zig");
const save_flash = @import("../save_flash.zig");
const proc = @import("../proc.zig");
const cutscene = @import("../cutscene.zig");
const intel = @import("intel.zig");
const screens = @import("screens.zig");
const shop = @import("shop.zig");
const clusters = @import("../clusters.zig");
const text = @import("text.zig");
const crt = @import("../crt.zig");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const proc_mod = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const unit = @import("../unit.zig");

const facade = @import("../ui.zig");
const shared = @import("shared.zig");


const dialogs = @import("dialogs.zig");
const world_map = @import("world_map.zig");
const design_maps = @import("design_maps.zig");


/// Call `0x080114B0(-2)` and set `u16(r0+0x44) = 0x10` (`0x08070EB8`).
pub fn uiDlgCreditsGalleryStep1Abi() callconv(.c) void {
    if (!abi.enter(0x08070EB8)) return;
    shared.setUIWait114B0(2, 0x10, 0x08070EC5);
}


/// Reset UI screens via `0x0806CDD0(0)` and `0x0806CD78(0)` (`0x08072130`).
pub fn uiDlgCreditsGalleryStep4Abi() callconv(.c) void {
    if (!abi.enter(0x08072130)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerBAbi, 0x08072139)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x0807213F)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Signal UI proc `[0x08073000]` via `0x08013BD0` (`0x08072FF0`).
pub fn uiDlgCreditsGalleryStep20Abi() callconv(.c) void {
    if (!abi.enter(0x08072FF0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x08073000));
    if (!proc_mod.clearProcSlotCall(0x08072FFB)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Set `u16(r0+0x44) = 0x20` and clear `0x0801163C(1)` (`0x0807388C`).
pub fn uiDlgCreditsGalleryStep29Abi() callconv(.c) void {
    if (!abi.enter(0x0807388C)) return;
    abi.fetches(9);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x44, 0x20);
    abi.setRegNz(&rt.r[1], 0x20);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(proc.bgLayerBlendCommitAbi, 0x0807389B)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Dismiss UI menu via `0x08075A90` and signal `[0x08073C64]` via `0x08013BD0` (`0x08073C50`).
pub fn uiDlgCreditsGalleryStep34Abi() callconv(.c) void {
    if (!abi.enter(0x08073C50)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(world_map.uiDlgProcSpawn22Abi, 0x08073C57)) return;

    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08073C64));
    if (!proc_mod.clearProcSlotCall(0x08073C5F)) return;

    abi.fetches(4);
    abi.popReturn();
}


/// Reset UI via `0x0801163C(1)` and set `u16(r0+0x44) = 8` (`0x08073E6C`).
pub fn uiDlgCreditsGalleryStep39Abi() callconv(.c) void {
    if (!abi.enter(0x08073E6C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = rt.r[0];
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(proc.bgLayerBlendCommitAbi, 0x08073E77)) return;

    abi.fetches(8);
    rt.r[4] +%= 0x44;
    abi.setRegNz(&rt.r[0], 8);
    abi.write16(rt.r[4], 8);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Call `0x080114B0(-1)` and set `u16(r0+0x44) = 0x80` (`0x08074C34`).
pub fn uiDlgCreditsGalleryStep57Abi() callconv(.c) void {
    if (!abi.enter(0x08074C34)) return;
    shared.setUIWait114B0(1, 0x80, 0x08074C41);
}


/// Call `0x080114B0(-1)` and set `u16(r0+0x44) = 0x20` (`0x08075914`).
pub fn uiDlgCreditsGalleryStep75Abi() callconv(.c) void {
    if (!abi.enter(0x08075914)) return;
    shared.setUIWait114B0(1, 0x20, 0x08075921);
}


/// Forward UI close via `0x0806A8E4` (`0x0807753C`).
pub fn uiDlgCreditsGalleryStep107Abi() callconv(.c) void {
    if (!abi.enter(0x0807753C)) return;
    shared.callVoidForward(facade.screens.uiEndProc6A8F0Abi, 0x08077543);
}


/// Run summary screen trio `0x080651AC`, `0x08065300`, `0x08066040` (`0x080648EC`).
pub fn uiDlgSummaryCreditsStep1Abi() callconv(.c) void {
    if (!abi.enter(0x080648EC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(ai.actions.guardEmptyFriendlyProperty, 0x080648F3)) return;
    abi.fetches(4);
    if (!abi.call(ai.actions.selectAndCommitBestAiAttack, 0x080648F7)) return;
    abi.fetches(4);
    if (!abi.call(ai.actions.advanceAiUnitByState, 0x080648FB)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Focus procs `[0x08074274]` and `[0x08074278]` via `0x0801329C` (`0x08074260`).
pub fn uiDlgCreditsGalleryStep45Abi() callconv(.c) void {
    if (!abi.enter(0x08074260)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08074274);
    if (!proc_mod.killProcByCallbackCall(0x08074269)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08074278);
    if (!proc_mod.killProcByCallbackCall(0x0807426F)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Query unlocked count `0x0803A128`, pass `5 - val` to `0x080501DC(0xF0, ...)`, and store `[0x08075300]+4 = r4` (`0x080752E0`).
pub fn uiDlgCreditsGalleryStep67Abi() callconv(.c) void {
    if (!abi.enter(0x080752E0)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(state_mod.init.stateCalcCampaignRankScoreAbi, 0x080752E7)) return;

    abi.fetches(10);
    const cnt = rt.r[0];
    rt.r[4] = cnt;
    abi.setRegNz(&rt.r[0], 0xF0);
    rt.r[1] = (5 -% cnt) & 0xFFFF;
    rt.updateNz(rt.r[1]);
    if (!abi.call(design_maps.uiDlgDesignCardStep8Abi, 0x080752F7)) return;

    abi.fetches(7);
    abi.write8(abi.read32(0x08075300) +% 4, @truncate(cnt));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Initialize 11-entry UI icon/sprite overlay bar via `0x08071350` (`0x0807138C`).
pub fn uiDlgCreditsGalleryStep2Abi() callconv(.c) void {
    if (!abi.enter(0x0807138C)) return;
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const base_r5 = abi.read32(0x08071438);
    const items = [_]struct { x: i32, y: i32, pool: u32, flag: i32, f: u32, ret: u32 }{
        .{ .x = -0x68, .y = -0x14, .pool = 0, .flag = -0xA9, .f = 0, .ret = 0x080713A5 },
        .{ .x = -0x48, .y = -0x14, .pool = 0x0807143C, .flag = -0xA4, .f = 10, .ret = 0x080713B5 },
        .{ .x = -0x28, .y = -0x14, .pool = 0x08071440, .flag = -0x99, .f = 10, .ret = 0x080713C5 },
        .{ .x = -0x08, .y = -0x14, .pool = 0, .flag = -0x6F, .f = 10, .ret = 0x080713D5 },
        .{ .x = 0x18, .y = -0x14, .pool = 0x08071444, .flag = -0x27, .f = 9, .ret = 0x080713E3 },
        .{ .x = 0x38, .y = -0x14, .pool = 0x08071448, .flag = -0x13, .f = 9, .ret = 0x080713F1 },
        .{ .x = 0x58, .y = -0x14, .pool = 0x0807144C, .flag = -0x0C, .f = 9, .ret = 0x080713FF },
        .{ .x = -0x30, .y = 0x14, .pool = 0x08071450, .flag = 0x9D, .f = 9, .ret = 0x0807140D },
        .{ .x = -0x10, .y = 0x14, .pool = 0, .flag = 0x80, .f = 9, .ret = 0x0807141B },
        .{ .x = 0x10, .y = 0x14, .pool = 0x08071454, .flag = 0x33, .f = 8, .ret = 0x08071427 },
        .{ .x = 0x30, .y = 0x14, .pool = 0x08071458, .flag = 0x16, .f = 8, .ret = 0x08071433 },
    };
    inline for (items) |it| {
        if (it.f > 0) abi.fetches(it.f);
        rt.r[0] = @bitCast(it.x);
        rt.r[1] = @bitCast(it.y);
        rt.r[2] = if (it.pool == 0) base_r5 else abi.read32(it.pool);
        rt.r[3] = @bitCast(it.flag);
        rt.updateNz(rt.r[1]);
        if (!abi.call(world_map.uiDlgProcSpawn20Abi, it.ret)) return;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}


/// Initialize alternate credits/ending sequence state (`0x08075968`).
pub fn uiDlgSummaryCreditsStep2Abi() callconv(.c) void {
    if (!abi.enter(0x08075968)) return;
    abi.fetches(30);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const state = rt.r[0];

    const disp_ptr = abi.read32(0x08075A18);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) | 0x1C);
    abi.write8(disp_ptr +% 0, (abi.read8(disp_ptr +% 0) & 0x28) | 0x44);
    if (!abi.call(proc.fadeChannelInitAbi, 0x080759A1)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x080759A5)) return;
    abi.fetches(4);
    if (!abi.call(dialogs.uiDlgBgTileSetup20Abi, 0x080759A9)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(0x08075A1C);
    rt.r[1] = 0x80 << 2;
    abi.setRegNz(&rt.r[2], 0xC0);
    if (!dma.copyPaletteCall(0x080759B7)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08075A20);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = 0x80 << 2;
    rt.updateNz(rt.r[2]);
    if (!dma.copyPaletteCall(0x080759C1)) return;

    abi.fetches(6);
    rt.r[0] = 0 -% @as(u32, 1);
    rt.updateNz(rt.r[0]);
    if (!abi.call(proc.bgLayerPaletteCommitAbi, 0x080759C9)) return;
    abi.fetches(4);
    if (!abi.call(hw.fadePaletteChannels, 0x080759CD)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, 0x080759D1)) return;

    abi.fetches(9);
    abi.write16(state +% 0x44, 0x3F);
    const work_buf: u32 = 0x80 << 18;
    rt.r[0] = abi.read32(0x08075A24);
    rt.r[1] = work_buf;
    if (!abi.call(bios.lz77UnCompWramAbi, 0x080759DF)) return;

    abi.fetches(14);
    const dma_blk = abi.read32(0x08075A28);
    const dma_cnt = abi.read32(0x08075A2C);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, 0xC0 << 19);
    abi.write32(dma_blk +% 8, dma_cnt);
    rt.r[0] = abi.read32(0x08075A30);
    rt.r[1] = work_buf;
    if (!abi.call(bios.lz77UnCompWramAbi, 0x080759F7)) return;

    abi.fetches(9);
    abi.write32(dma_blk +% 0, work_buf);
    abi.write32(dma_blk +% 4, abi.read32(0x08075A34));
    abi.write32(dma_blk +% 8, dma_cnt);
    if (!abi.call(dialogs.uiDlgDmaPaletteUpload36Abi, 0x08075A05)) return;

    abi.fetches(4);
    if (!abi.call(sound.startWarRoomMusicProcAbi, 0x08075A09)) return;

    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08075A38));
    if (!proc_mod.clearProcSlotCall(0x08075A11)) return;

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}



pub fn uiDlgCreditsGalleryStep48Abi() callconv(.c) void {
    if (!abi.enter(0x08074442)) return;
    abi.fetches(11);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    abi.setRegNz(&rt.r[3], rt.r[1] << 1);
    rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
    abi.setRegNz(&rt.r[3], rt.r[3] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    abi.setRegNz(&rt.r[1], 0xA);
    if (!math.divSigned32Call(0x08074455)) return;
    abi.fetches(14);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 17);
    abi.setRegNz(&rt.r[0], rt.r[0] << 10);
    abi.setRegNz(&rt.r[2], rt.r[1] << 5);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.zeroExt16(1);
    abi.copyRegFlags(&rt.r[0], rt.r[1]);
    abi.popReturnTo(1);
}

pub fn uiDlgCreditsGalleryStep8Abi() callconv(.c) void {
    if (!abi.enter(0x080725CC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[8];
    abi.pushRegs(&.{ 7 });
    rt.r[13] -%= 4;
    rt.r[5] = rt.r[0];

    const r0_24: i32 = @bitCast(abi.read32(rt.r[5] +% 0x24));
    const r1_30: i32 = @bitCast(abi.read32(rt.r[5] +% 0x30));
    rt.r[6] = abi.read32(0x08072688);
    const scale: i32 = @bitCast(rt.sext16(abi.read16(rt.r[6])));
    const prod = (r0_24 -% r1_30) *% scale;
    rt.r[4] = @bitCast((prod >> 8) +% r1_30);

    rt.r[0] = 0;
    if (!math.cosDegCall(0x080725EF)) return;
    const cos1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    rt.r[0] = @bitCast(cos1 << 2);
    const s = @as(i32, @bitCast(rt.sext16(abi.read16(rt.r[6]))));
    rt.r[1] = @bitCast(((s << 3) +% s) >> 3);
    if (!math.divSigned32Call(0x08072601)) return;
    rt.r[8] = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0807260D)) return;
    const sin1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    var neg_sin = -(sin1 << 2);
    if (neg_sin < 0) neg_sin += 0xFF;
    rt.r[7] = @bitCast(neg_sin >> 8);

    rt.r[0] = 0;
    if (!math.sinDegCall(0x08072621)) return;
    const sin2: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    rt.r[0] = @bitCast(sin2 << 2);
    const s2 = @as(i32, @bitCast(rt.sext16(abi.read16(rt.r[6]))));
    rt.r[1] = @bitCast(((s2 << 3) +% s2) >> 3);
    if (!math.divSigned32Call(0x08072633)) return;
    rt.r[6] = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.cosDegCall(0x0807263D)) return;
    var c2: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    if (c2 < 0) c2 += 0x3F;
    abi.write32(rt.r[13], @bitCast(c2 >> 6));
    rt.r[0] = abi.read8(rt.r[5] +% 0x48);
    rt.r[1] = rt.r[8];
    rt.r[2] = rt.r[7];
    rt.r[3] = rt.r[6];
    if (!sprite_anim.stepSpriteAnimCall(0x0807265B)) return;

    const mask_c: u32 = @as(u32, 0x80) << 2;
    rt.r[0] = (rt.r[4] +% mask_c) & (mask_c -% 1);
    rt.r[1] = (abi.read32(rt.r[5] +% 0x28) +% ((mask_c -% 1) -% 0xFF)) & 0xFF;
    rt.r[2] = abi.read32(rt.r[5] +% 0x3C);
    rt.r[3] = abi.read16(rt.r[5] +% 0x40);
    if (!hw.drawDispatchCall(0x0807267D)) return;

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

fn fillCreditsGalleryPaletteRamp(
    pal_base_ptr: u32,
    tail_off_ptr: u32,
    tail_val_ptr: u32,
    comptime ret_flush: u32,
) void {
    const pal_base = abi.read32(pal_base_ptr);
    var row: u32 = 1;
    while (row <= 0xF) : (row += 1) {
        const pal_row = row +% 0x10;
        var src = pal_base +% (@as(u32, 0x80) << 2);
        var dst = pal_base +% (pal_row << 5);
        var i: i32 = 0xF;
        while (i >= 0) : (i -= 1) {
            abi.write16(dst, abi.read16(src));
            src +%= 2;
            dst +%= 2;
        }
        const c = 0x1F -% row;
        const color: u16 = @truncate((c << 10) +% (c << 5) +% 0x1F -% row);
        abi.write16(pal_base +% (((pal_row << 4) +% 1) << 1), color);
    }
    abi.write16(pal_base +% abi.read32(tail_off_ptr), @truncate(abi.read32(tail_val_ptr)));
    _ = hw.flushShadowPalette;
    if (!abi.call(hw.flushShadowPalette, ret_flush)) return;
}

fn initCreditsGalleryScreenCommon(
    counter_ptr: u32,
    comptime ret_fade: u32,
    comptime ret_win: u32,
    comptime ret_irq: u32,
    comptime ret_clear: u32,
) bool {
    if (!abi.call(proc.fadeChannelInitAbi, ret_fade)) return false;
    if (!abi.call(hw.clearWindowShadows, ret_win)) return false;
    rt.r[0] = 0;
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, ret_irq)) return false;
    const cnt_addr = abi.read32(counter_ptr);
    const cur = abi.read8(cnt_addr);
    abi.write8(cnt_addr, cur +% 1);
    rt.r[0] = cur;
    if (!abi.call(text.textClearAiOverlayBufferAbi, ret_clear)) return false;
    return true;
}

pub fn uiDlgCreditsGalleryStep9Abi() callconv(.c) void {
    if (!abi.enter(0x0807268C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 4;
    rt.r[4] = rt.r[0];
    if (!initCreditsGalleryScreenCommon(0x08072774, 0x08072699, 0x0807269D, 0x080726A3, 0x080726B3)) return;

    abi.write16(rt.r[4] +% 0x42, @truncate(rt.r[0]));
    abi.write16(abi.read32(0x08072778), @as(u16, 0x80) << 1);
    abi.write16(rt.r[13], @truncate(abi.read32(0x0807277C)));
    const dma_ptr = abi.read32(0x08072780);
    abi.write32(dma_ptr, rt.r[13]);
    abi.write32(dma_ptr +% 4, abi.read32(0x08072784));
    abi.write32(dma_ptr +% 8, abi.read32(0x08072788));
    _ = abi.read32(dma_ptr +% 8);

    var idx: i32 = 0xE;
    var val4: u32 = @as(u32, 0x8C) << 2;
    var val6: u32 = 0;
    while (idx >= 0) : (idx -= 1) {
        rt.r[0] = abi.read32(0x0807278C);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x080726E7)) return;
        const child = rt.r[0];
        const uidx: u32 = @bitCast(idx);
        abi.write32(child +% 0x24, uidx << 4);
        abi.write32(child +% 0x28, 0);
        abi.write32(child +% 0x2C, 0);
        abi.write16(child +% 0x40, @truncate(val4));
        abi.write16(child +% 0x44, @truncate(val6 << 2));
        val6 +%= 1;
        abi.write8(child +% 0x48, @truncate(uidx));
        abi.write32(child +% 0x3C, abi.read32(abi.read32(0x08072790) +% (uidx << 2)));
        abi.write32(child +% 0x30, 0x64);
        val4 -%= 0x28;
    }

    fillCreditsGalleryPaletteRamp(0x08072794, 0x08072798, 0x0807279C, 0x0807276D);
    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep18Abi() callconv(.c) void {
    if (!abi.enter(0x08072E8C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 4;
    rt.r[4] = rt.r[0];
    if (!initCreditsGalleryScreenCommon(0x08072F40, 0x08072E97, 0x08072E9B, 0x08072EA1, 0x08072EB1)) return;

    abi.write16(rt.r[4] +% 0x42, @truncate(rt.r[0]));
    abi.write16(abi.read32(0x08072F44), 0);
    rt.r[0] = abi.read32(0x08072F48);
    rt.r[1] = @as(u32, 0x80) << 2;
    rt.r[2] = 0xC0;
    if (!dma.copyPaletteCall(0x08072EC7)) return;

    abi.write16(rt.r[13], @truncate(abi.read32(0x08072F4C)));
    const dma_ptr = abi.read32(0x08072F50);
    abi.write32(dma_ptr, rt.r[13]);
    abi.write32(dma_ptr +% 4, abi.read32(0x08072F54));
    abi.write32(dma_ptr +% 8, abi.read32(0x08072F58));
    _ = abi.read32(dma_ptr +% 8);

    rt.r[0] = abi.read32(0x08072F5C);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x08072EE7)) return;

    fillCreditsGalleryPaletteRamp(0x08072F60, 0x08072F64, 0x08072F68, 0x08072F39);
    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep26Abi() callconv(.c) void {
    if (!abi.enter(0x08073544)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[5] = rt.r[0];
    const p44 = rt.r[5] +% 0x44;
    if (abi.read16(p44) == 0x11) {
        const ptr1 = abi.read32(0x08073618);
        abi.write8(ptr1, abi.read8(ptr1) | 0xC0);
    }

    const s_p44: i32 = @bitCast(rt.sext16(abi.read16(p44)));
    if (s_p44 <= 0x76) {
        rt.r[4] = @bitCast(s_p44);
        rt.r[0] = @bitCast(s_p44);
        rt.r[1] = 0x11;
        if (!math.modSigned32Call(0x0807356D)) return;
        if (@as(u16, @truncate(rt.r[0])) == 0) {
            rt.r[0] = rt.r[4];
            rt.r[1] = 0x11;
            if (!math.divSigned32Call(0x0807357B)) return;
            const d: u32 = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))));
            rt.r[0] = abi.read32(0x0807361C);
            rt.r[1] = 0;
            if (!proc.spawnProcCall(0x08073589)) return;
            const val = abi.read8(d +% abi.read32(0x08073620));
            abi.write16(rt.r[0] +% 0x1C, val);
            abi.write32(rt.r[0] +% 0x30, 1 & ~d);
        }
    }

    if ((abi.read32(abi.read32(0x08073624)) & 1) != 0) {
        const ptr28 = abi.read32(0x08073628);
        abi.write16(ptr28, abi.read16(ptr28) +% 1);
        const ptr2c = abi.read32(0x0807362C);
        abi.write16(ptr2c, abi.read16(ptr2c) -% 1);
    }

    const ptr30 = abi.read32(0x08073630);
    abi.write16(ptr30, abi.read16(ptr30) -% 0x18);
    const ptr34 = abi.read32(0x08073634);
    abi.write16(ptr34, abi.read16(ptr34) +% 0x18);
    abi.write16(p44, abi.read16(p44) +% 1);

    const p42 = rt.r[5] +% 0x42;
    const rem = abi.read16(p42) -% 1;
    abi.write16(p42, rem);
    if (rem == 0) {
        if (!abi.call(proc.winBoxStyleInitAAbi, 0x080735E1)) return;
        if (!abi.call(proc.winBoxStyleInitBAbi, 0x080735E5)) return;
        if (!abi.call(proc.winBoxStyleInitCAbi, 0x080735E9)) return;
        if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x080735ED)) return;
        if (!hw.markDisplayDirtyCall(0x080735F1)) return;
        if (!hw.markBgDirtyCall(0x080735F5)) return;
        if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080735F9)) return;
        if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x080735FD)) return;
    }

    if (@as(i16, @bitCast(abi.read16(p42))) < 0) {
        if (!abi.call(uiDlgCreditsGalleryStep36Abi, 0x08073609)) return;
        rt.r[0] = abi.read8(abi.read32(0x08073638));
        if (!proc.clearProcSlotCall(0x08073611)) return;
    }

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep28Abi() callconv(.c) void {
    if (!abi.enter(0x080736DC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    rt.r[13] -%= 0x20;
    rt.r[8] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[7] = @as(u32, 0x80) << 18;

    const tbl1 = abi.read32(0x080737BC);
    for (0..4) |i| {
        abi.write32(rt.r[13] +% @as(u32, @intCast(i * 4)), abi.read32(tbl1 +% @as(u32, @intCast(i * 4))));
    }
    rt.r[9] = rt.r[13] +% 0x10;
    const tbl2 = abi.read32(0x080737C0);
    for (0..4) |i| {
        abi.write32(rt.r[9] +% @as(u32, @intCast(i * 4)), abi.read32(tbl2 +% @as(u32, @intCast(i * 4))));
    }

    const pos = @as(u32, 0x88) << 1;
    abi.write32(rt.r[8] +% 0x24, pos);
    abi.write32(rt.r[8] +% 0x28, pos);
    abi.write16(rt.r[8] +% 0x44, 0xD);
    abi.write16(rt.r[8] +% 0x42, if (rt.r[5] == 3) 0x40 else 0xD);

    rt.r[0] = abi.read32(0x080737C4);
    rt.r[1] = 0;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08073735)) return;

    const slot_off = rt.r[5] << 2;
    const src_ptr = rt.r[13] +% slot_off;
    rt.r[0] = abi.read32(src_ptr);
    rt.r[1] = rt.r[7];
    if (!abi.call(bios.lz77UnCompWramAbi, 0x08073743)) return;

    const dma_ptr = abi.read32(0x080737C8);
    abi.write32(dma_ptr, rt.r[7]);
    abi.write32(dma_ptr +% 4, @as(u32, 0xC0) << 19);
    rt.r[0] = abi.read32(src_ptr);
    if (!abi.call(battle.fx.linkFxIrqHookStateResetAbi, 0x08073753)) return;

    const sz: i32 = @bitCast(rt.r[0]);
    const half: u32 = @bitCast(@divTrunc(sz, 2));
    abi.write32(dma_ptr +% 8, half | (@as(u32, 0x80) << 24));
    _ = abi.read32(dma_ptr +% 8);

    rt.r[0] = abi.read32(rt.r[9] +% slot_off);
    rt.r[1] = rt.r[7];
    if (!abi.call(bios.lz77UnCompWramAbi, 0x0807376D)) return;

    const dst_base = abi.read32(0x080737CC);
    var dst = dst_base;
    var src = rt.r[7];
    for (0..20) |_| {
        for (0..15) |_| {
            abi.write16(dst, abi.read16(src));
            src +%= 2;
            dst +%= 2;
        }
        dst +%= 2;
    }

    rt.r[0] = dst_base;
    rt.r[1] = abi.read32(0x080737D0);
    rt.r[2] = @as(u32, 0xA0) << 2;
    if (!dma.enqueueOrCopyAbiCall(0x08073799)) return;

    rt.r[0] = rt.r[8];
    if (!abi.call(uiDlgCreditsGalleryStep27Abi, 0x0807379F)) return;

    const ptr = abi.read32(0x080737D4);
    abi.write8(ptr +% 1, abi.read8(ptr +% 1) | 4 | 8);

    rt.r[13] +%= 0x20;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep31Abi() callconv(.c) void {
    if (!abi.enter(0x08073A50)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    const p44 = rt.r[0] +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(p44)));

    if (step == 0) {
        rt.r[0] = abi.read32(0x08073A84);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08073A7B)) return;
        rt.r[1] = 0;
        if (!abi.call(uiDlgCreditsGalleryStep28Abi, 0x08073A81)) return;
    } else if (step == 0x13) {
        rt.r[0] = abi.read32(0x08073A98);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08073A91)) return;
        rt.r[1] = 1;
        if (!abi.call(uiDlgCreditsGalleryStep28Abi, 0x08073A97)) return;
    } else if (step == 0x25) {
        rt.r[0] = abi.read32(0x08073AAC);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08073AA5)) return;
        rt.r[1] = 2;
        if (!abi.call(uiDlgCreditsGalleryStep28Abi, 0x08073AAB)) return;
    } else if (step == 0x35) {
        rt.r[0] = abi.read32(0x08073AEC);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08073AB9)) return;
        rt.r[1] = 3;
        if (!abi.call(uiDlgCreditsGalleryStep28Abi, 0x08073ABF)) return;
        rt.r[0] = abi.read32(0x08073AF0);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08073AC7)) return;
    }

    abi.write16(p44, abi.read16(p44) +% 1);
    const p42 = rt.r[4] +% 0x42;
    const rem = abi.read16(p42) -% 1;
    abi.write16(p42, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08073AF4));
        if (!proc.clearProcSlotCall(0x08073AE7)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep33Abi() callconv(.c) void {
    if (!abi.enter(0x08073B38)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 0xC;
    rt.r[5] = rt.r[0];

    var cnt: i32 = @bitCast(abi.read32(0x08073C18));
    var ptr = abi.read32(0x08073C1C) +% abi.read32(0x08073C24);
    const fill_val: u16 = @truncate(abi.read32(0x08073C20));
    while (cnt >= 0) : (cnt -= 1) {
        abi.write16(ptr, fill_val);
        ptr -%= 2;
    }

    if (!abi.call(hw.flushShadowPalette, 0x08073B57)) return;
    if (!abi.call(hw.clearWindowShadows, 0x08073B5B)) return;
    if (!abi.call(proc.fadeChannelInitAbi, 0x08073B5F)) return;

    rt.r[4] = abi.read32(0x08073C28);
    abi.write8(rt.r[4] +% 1, abi.read8(rt.r[4] +% 1) | 1 | 2 | 4 | 8);

    if (abi.read8(rt.r[5] +% 0x48) != 0) {
        rt.r[0] = abi.read32(0x08073C2C);
        abi.write32(rt.r[13], 0x14);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[1] = 0x14;
        rt.r[2] = 0;
        rt.r[3] = 0x20;
        if (!hw.fillTileRectCall(0x08073B91)) return;
        if (!hw.markBgDirtyCall(0x08073B95)) return;
    }

    if (!abi.call(screens.uiCheckProc38C40ActiveAbi, 0x08073B99)) return;
    if (@as(u8, @truncate(rt.r[0])) != 0) {
        var mask = abi.read8(rt.r[4] +% 1) | 1;
        mask &= @truncate(0 -% @as(u32, 3));
        mask &= @truncate(0 -% @as(u32, 5));
        mask &= @truncate(0 -% @as(u32, 9));
        abi.write8(rt.r[4] +% 1, mask);

        const fade_ptr = abi.read32(0x08073C30);
        rt.r[0] = fade_ptr;
        rt.r[1] = @as(u32, 0xC0) << 8;
        if (!abi.call(proc.fadeParamShiftRight14Abi, 0x08073BBF)) return;
        rt.r[0] = fade_ptr;
        rt.r[1] = @as(u32, 0xF8) << 8;
        if (!abi.call(proc.fadeParamShiftRight11Abi, 0x08073BC9)) return;

        const tmp = rt.r[13] +% 8;
        abi.write16(tmp, @truncate(abi.read32(0x08073C34)));
        const dma_ptr = abi.read32(0x08073C38);
        abi.write32(dma_ptr, tmp);
        abi.write32(dma_ptr +% 4, abi.read32(0x08073C3C));
        abi.write32(dma_ptr +% 8, abi.read32(0x08073C40));
        _ = abi.read32(dma_ptr +% 8);

        rt.r[0] = abi.read32(0x08073C44);
        abi.write32(rt.r[13], 0x14);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[1] = 0x14;
        rt.r[2] = 0;
        rt.r[3] = 0x20;
        if (!hw.fillTileRectCall(0x08073BF3)) return;
    }

    if (!abi.call(campaign.briefings.campaignChildProcsTeardownAbi, 0x08073BF7)) return;
    rt.r[0] = 0;
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerBAbi, 0x08073BFD)) return;
    rt.r[0] = 0;
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08073C03)) return;
    rt.r[0] = abi.read32(0x08073C48);
    if (!abi.call(battle.fx.linkFxPanelReleaseSlotAbi, 0x08073C09)) return;
    rt.r[0] = abi.read8(abi.read32(0x08073C4C));
    if (!proc.clearProcSlotCall(0x08073C11)) return;

    rt.r[13] +%= 0xC;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep38Abi() callconv(.c) void {
    if (!abi.enter(0x08073DC0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    const delta_base = abi.read32(0x08073E60);
    const dst_base = abi.read32(0x08073E64);
    const src_base = abi.read32(0x08073E68);

    var row: i32 = 0x1F;
    while (row >= 0) : (row -= 1) {
        const urow: u32 = @bitCast(row);
        const delta_byte = abi.read8(delta_base +% urow);
        if (delta_byte != 0) {
            var col: i32 = 0xF;
            while (col >= 0) : (col -= 1) {
                const idx = (urow << 4) +% @as(u32, @bitCast(col));
                const off = idx *% 3;
                const r_ptr = src_base +% off;
                const r_new = abi.read8(r_ptr) +% delta_byte;
                abi.write8(r_ptr, r_new);

                var r_val: i32 = @as(i8, @bitCast(r_new)) - 0x20;
                if (r_val > 0x1F) r_val = 0x1F;
                if (r_val < 0) r_val = 0;

                const g_val: i32 = @as(i8, @bitCast(abi.read8(src_base +% off +% 1))) - 0x20;
                const b_val: i32 = @as(i8, @bitCast(abi.read8(src_base +% off +% 2))) - 0x20;
                const color = (b_val << 10) + (g_val << 5) + r_val;
                abi.write16(dst_base +% (idx << 1), @truncate(@as(u32, @bitCast(color))));
            }
        }
    }

    if (!abi.call(hw.flushShadowPalette, 0x08073E53)) return;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep42Abi() callconv(.c) void {
    if (!abi.enter(0x08073F04)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[5] = rt.r[0];
    rt.r[4] = rt.r[1];
    rt.r[6] = rt.r[2];

    rt.r[0] = abi.read32(0x08073FAC);
    rt.r[1] = abi.read32(0x08073FB0);
    rt.r[2] = @as(u32, 0x80) << 4;
    if (!dma.enqueueOrCopyAbiCall(0x08073F19)) return;

    rt.r[0] = abi.read32(0x08073FB4);
    rt.r[1] = @as(u32, 0x98) << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08073F25)) return;

    var ptr = abi.read32(0x08073FB8) +% abi.read32(0x08073FBC);
    for (0..16) |_| {
        abi.write16(ptr, 0);
        ptr -%= 2;
    }

    abi.write32(rt.r[5] +% 0x2C, rt.r[4] << 12);
    abi.write32(rt.r[5] +% 0x30, rt.r[6] << 12);
    abi.write32(rt.r[5] +% 0x24, (0xF0 -% rt.r[4]) << 12);
    abi.write32(rt.r[5] +% 0x28, (rt.r[6] -% 0x80) << 12);
    abi.write16(rt.r[5] +% 0x4C, @as(u16, 0x80) << 2);
    const p4e = rt.r[5] +% 0x4E;
    abi.write16(p4e, 0x33);

    const sx = abi.read32(rt.r[5] +% 0x24);
    abi.write32(rt.r[5] +% 0x34, sx);
    const sy = abi.read32(rt.r[5] +% 0x28);
    abi.write32(rt.r[5] +% 0x38, sy);

    const denom = rt.sext16(abi.read16(p4e));
    rt.r[0] = abi.read32(rt.r[5] +% 0x2C) -% sx;
    rt.r[1] = denom;
    if (!math.divSigned32Call(0x08073F77)) return;
    abi.write32(rt.r[5] +% 0x3C, rt.r[0]);

    rt.r[0] = abi.read32(rt.r[5] +% 0x30) -% sy;
    rt.r[1] = denom;
    if (!math.divSigned32Call(0x08073F85)) return;
    abi.write32(rt.r[5] +% 0x40, rt.r[0]);

    rt.r[0] = abi.read32(0x08073FC0);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x08073F8F)) return;
    abi.write32(rt.r[0] +% 0x20, rt.r[5]);

    const cur = abi.read32(abi.read32(0x08073FC4));
    abi.write16(rt.r[5] +% 0x52, abi.read16(cur +% 4));
    abi.write16(rt.r[5] +% 0x54, abi.read16(cur +% 6));

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep43Abi() callconv(.c) void {
    if (!abi.enter(0x08073FC8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[8];
    abi.pushRegs(&.{ 7 });
    rt.r[13] -%= 4;
    rt.r[7] = rt.r[0];

    abi.write32(rt.r[7] +% 0x34, abi.read32(rt.r[7] +% 0x34) +% abi.read32(rt.r[7] +% 0x3C));
    abi.write32(rt.r[7] +% 0x38, abi.read32(rt.r[7] +% 0x38) +% abi.read32(rt.r[7] +% 0x40));
    rt.r[6] = rt.r[7] +% 0x4C;
    abi.write16(rt.r[6], abi.read16(rt.r[6]) -% 5);

    rt.r[0] = 0;
    if (!math.cosDegCall(0x08073FF3)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = rt.sext16(abi.read16(rt.r[6]));
    if (!math.divSigned32Call(0x08073FFF)) return;
    rt.r[8] = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0807400F)) return;
    rt.r[0] = @bitCast(-(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2));
    rt.r[1] = rt.sext16(abi.read16(rt.r[6]));
    if (!math.divSigned32Call(0x0807401D)) return;
    rt.r[5] = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.sinDegCall(0x08074029)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = rt.sext16(abi.read16(rt.r[6]));
    if (!math.divSigned32Call(0x08074035)) return;
    rt.r[4] = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.cosDegCall(0x08074041)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
    rt.r[1] = rt.sext16(abi.read16(rt.r[6]));
    if (!math.divSigned32Call(0x0807404D)) return;
    abi.write32(rt.r[13], rt.sext16(@truncate(rt.r[0])));

    rt.r[0] = 0;
    rt.r[1] = rt.r[8];
    rt.r[2] = rt.r[5];
    rt.r[3] = rt.r[4];
    if (!sprite_anim.stepSpriteAnimCall(0x0807405F)) return;

    const y_asr: i32 = @as(i32, @bitCast(abi.read32(rt.r[7] +% 0x38))) >> 12;
    if (y_asr > -0x40) {
        const mask_c: u32 = @as(u32, 0x80) << 2;
        const x_asr: u32 = @bitCast(@as(i32, @bitCast(abi.read32(rt.r[7] +% 0x34))) >> 12);
        rt.r[0] = (x_asr +% mask_c) & (mask_c -% 1);
        rt.r[1] = (@as(u32, @bitCast(y_asr)) +% ((mask_c -% 1) -% 0xFF)) & 0xFF;
        rt.r[2] = abi.read32(0x080740C8);
        rt.r[3] = 0;
        if (!hw.drawDispatchCall(0x0807408B)) return;
    }

    abi.write16(abi.read32(0x080740CC), @truncate(@as(u32, @bitCast(@as(i32, @bitCast(abi.read32(rt.r[7] +% 0x2C))) >> 12))));
    abi.write16(abi.read32(0x080740D0), @truncate(@as(u32, @bitCast(@as(i32, @bitCast(abi.read32(rt.r[7] +% 0x30))) >> 12))));
    const p4e = rt.r[7] +% 0x4E;
    const rem = abi.read16(p4e) -% 1;
    abi.write16(p4e, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        abi.write16(p4e, 0);
        abi.write16(p4e +% 2, 0x30);
        rt.r[0] = abi.read8(abi.read32(0x080740D4));
        if (!proc.clearProcSlotCall(0x080740BD)) return;
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep44Abi() callconv(.c) void {
    if (!abi.enter(0x080740D8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[6] = rt.r[0];
    const p50 = rt.r[6] +% 0x50;
    const rem = abi.read16(p50) -% 1;
    abi.write16(p50, rem);
    if (rem == 0) {
        rt.r[0] = abi.read32(0x08074130);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x080740F5)) return;
    }

    if ((abi.read32(abi.read32(0x08074134)) & 1) == 0) {
        const tbl = abi.read32(0x08074138);
        const p4e = rt.r[6] +% 0x4E;
        const off = @as(u32, @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(p4e)))) << 1));
        var r5: i32 = @as(i8, @bitCast(abi.read8(tbl +% off)));
        var r4: i32 = @as(i8, @bitCast(abi.read8(tbl +% off +% 1)));
        if (r4 > 0x5A) {
            r4 = 0;
            r5 = 0;
            rt.r[0] = abi.read8(abi.read32(0x0807413C));
            if (!proc.clearProcSlotCall(0x0807412D)) return;
        } else {
            abi.write16(p4e, abi.read16(p4e) +% 1);
        }

        const cam = abi.read32(abi.read32(0x080741A4));
        const ur5: u32 = @bitCast(r5);
        const ur4: u32 = @bitCast(r4);
        abi.write16(cam +% 4, abi.read16(rt.r[6] +% 0x52) +% @as(u16, @truncate(ur5)));
        abi.write16(cam +% 6, abi.read16(rt.r[6] +% 0x54) +% @as(u16, @truncate(ur4)));
        if (!abi.call(map.cursor_fog.syncCameraScrollRegisters, 0x08074163)) return;
        if (!abi.call(proc.fadeChannelInitAbi, 0x08074167)) return;

        const p1 = abi.read32(0x080741A8);
        abi.write8(p1 +% 1, abi.read8(p1 +% 1) | 0x20);
        const p2 = abi.read32(0x080741AC);
        abi.write8(p2, abi.read8(p2) | 1 | 2 | 4 | 8 | 0x10 | 0x20);

        if (r5 > 0) {
            abi.write8(abi.read32(0x080741E0), 0);
            abi.write8(abi.read32(0x080741E4), @truncate(@as(u32, @bitCast(-0x10 - r5))));
        } else {
            const val: u32 = if (r5 >= 0) @bitCast(r5) else @bitCast(-r5);
            abi.write8(abi.read32(0x080741B0), @truncate(val));
            abi.write8(abi.read32(0x080741B4), 0xF0);
        }

        if (r4 > 0) {
            abi.write8(abi.read32(0x08074248), 0);
            abi.write8(abi.read32(0x0807424C), @truncate(@as(u32, @bitCast(-0x60 - r4))));
        } else {
            const val: u32 = if (r4 >= 0) @bitCast(r4) else @bitCast(-r4);
            abi.write8(abi.read32(0x080741E8), @truncate(val));
            abi.write8(abi.read32(0x080741EC), 0xA0);
        }

        abi.write32(rt.r[6] +% 0x34, abi.read32(rt.r[6] +% 0x2C) -% (ur5 << 12));
        abi.write32(rt.r[6] +% 0x38, abi.read32(rt.r[6] +% 0x30) -% (ur4 << 12));
    }

    const x_asr: u32 = @bitCast(@as(i32, @bitCast(abi.read32(rt.r[6] +% 0x34))) >> 12);
    const y_asr: u32 = @bitCast(@as(i32, @bitCast(abi.read32(rt.r[6] +% 0x38))) >> 12);
    abi.write16(abi.read32(0x08074250), @truncate(x_asr));
    abi.write16(abi.read32(0x08074254), @truncate(y_asr));

    const mask = abi.read32(0x08074258);
    rt.r[0] = (x_asr +% (@as(u32, 0x80) << 2)) & mask;
    rt.r[1] = (y_asr +% (@as(u32, 0x80) << 1)) & 0xFF;
    rt.r[2] = abi.read32(0x0807425C);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08074241)) return;

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep46Abi() callconv(.c) void {
    if (!abi.enter(0x080742E0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const cnt_ptr = abi.read32(0x080743DC);
    rt.r[7] = abi.read32(0x080743E0);
    abi.write16(cnt_ptr, abi.read16(rt.r[7]) >> 2);
    abi.write16(abi.read32(0x080743E4), abi.read16(cnt_ptr));

    if ((abi.read32(abi.read32(0x080743E8)) & 2) != 0) {
        const idx_ptr = abi.read32(0x080743EC);
        if (abi.read16(idx_ptr) <= 0xE) {
            abi.write16(idx_ptr, abi.read16(idx_ptr) +% 2);
        }
    }

    const r6_val: u32 = @as(u32, 0xC0) << 1;
    const expected = (@as(u32, abi.read8(rt.r[7] +% 3)) << 9) +% r6_val;
    if (abi.read16(rt.r[7]) == expected) {
        rt.r[0] = (@as(u32, abi.read8(rt.r[7] +% 2)) << 2) +% abi.read32(0x080743F0);
        if (!abi.call(uiDlgCreditsGalleryStep53Abi, 0x0807432D)) return;
    }

    const masked = abi.read32(0x080743F4) & abi.read16(rt.r[7]);
    if (masked == r6_val) {
        const base_r4 = abi.read32(0x080743FC);
        rt.r[0] = abi.read32(0x080743F8);
        rt.r[1] = base_r4;
        rt.r[2] = @as(u32, 0x80) << 2;
        rt.r[3] = 0;
        if (!abi.call(proc.fadeActiveMaskSetAbi, 0x08074347)) return;
        const dma_ptr = abi.read32(0x08074400);
        abi.write32(dma_ptr, base_r4);
        abi.write32(dma_ptr +% 4, abi.read32(0x08074404));
        abi.write32(dma_ptr +% 8, abi.read32(0x08074408));
        _ = abi.read32(dma_ptr +% 8);
    }

    if (masked == (@as(u32, 0xA0) << 2)) {
        const base_r4 = abi.read32(0x08074410);
        rt.r[0] = abi.read32(0x0807440C);
        rt.r[1] = base_r4;
        rt.r[2] = @as(u32, 0x80) << 2;
        rt.r[3] = 0;
        if (!abi.call(proc.fadeActiveMaskSetAbi, 0x0807436D)) return;
        writeCreditsGalleryFadeDma(base_r4, 0x08074414);
    }

    if (masked == (@as(u32, 0xE0) << 2)) {
        const base_r4 = abi.read32(0x0807441C);
        rt.r[0] = abi.read32(0x08074418);
        rt.r[1] = base_r4;
        rt.r[2] = @as(u32, 0x80) << 2;
        rt.r[3] = 0;
        if (!abi.call(proc.fadeActiveMaskSetAbi, 0x08074397)) return;
        writeCreditsGalleryFadeDma(base_r4, 0x08074420);
    }

    if (masked == 0x80) {
        const base_r4 = abi.read32(0x08074428);
        rt.r[0] = abi.read32(0x08074424);
        rt.r[1] = base_r4;
        rt.r[2] = @as(u32, 0x80) << 2;
        rt.r[3] = 0;
        if (!abi.call(proc.fadeActiveMaskSetAbi, 0x080743BD)) return;
        writeCreditsGalleryFadeDma(base_r4, 0x0807442C);
    }

    abi.write16(rt.r[7], abi.read16(rt.r[7]) +% 1);
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

fn convertCreditsPaletteGreyscale(
    src_start: u32,
    idx_start: u32,
    idx_end: u32,
    dst_base: u32,
    comptime ret_addr: u32,
) bool {
    var src = src_start;
    var idx = idx_start;
    while (idx <= idx_end) : (idx += 1) {
        rt.r[0] = @as(u16, @bitCast(@as(i16, @as(i8, @bitCast(abi.read8(src))))));
        rt.r[1] = @as(u16, @bitCast(@as(i16, @as(i8, @bitCast(abi.read8(src +% 1))))));
        rt.r[2] = @as(u16, @bitCast(@as(i16, @as(i8, @bitCast(abi.read8(src +% 2))))));
        if (!abi.call(hw.rgb555ToGreyscaleAbi, ret_addr)) return false;
        abi.write16(dst_base +% (idx << 1), @truncate(rt.r[0]));
        src +%= 3;
    }
    return true;
}

pub fn uiDlgCreditsGalleryStep49Abi() callconv(.c) void {
    if (!abi.enter(0x0807446C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });

    rt.r[0] = abi.read32(0x08074510);
    rt.r[1] = 1;
    rt.r[2] = 6;
    rt.r[3] = 1;
    if (!abi.call(proc.bgShadowStateClearAbi, 0x0807447B)) return;

    rt.r[0] = abi.read32(0x08074514);
    rt.r[1] = 0x10;
    rt.r[2] = 0x10;
    rt.r[3] = 1;
    if (!abi.call(proc.bgShadowStateClearAbi, 0x08074487)) return;

    const src_base = abi.read32(0x08074518);
    const dst_base = abi.read32(0x0807451C);
    if (!convertCreditsPaletteGreyscale(src_base +% 0x30, 0x10, 0x6F, dst_base, 0x080744AD)) return;
    if (!convertCreditsPaletteGreyscale(src_base +% (@as(u32, 0xC0) << 2), @as(u32, 0x80) << 1, abi.read32(0x08074520), dst_base, 0x080744E5)) return;

    abi.write16(dst_base, 0);
    const dma_ptr = abi.read32(0x08074524);
    abi.write32(dma_ptr, dst_base);
    abi.write32(dma_ptr +% 4, @as(u32, 0xA0) << 19);
    abi.write32(dma_ptr +% 8, abi.read32(0x08074528));
    _ = abi.read32(dma_ptr +% 8);

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep50Abi() callconv(.c) void {
    if (!abi.enter(0x0807452C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 4;
    rt.r[5] = rt.r[0];
    rt.r[6] = rt.r[1];

    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x08074560);
    rt.r[2] = 4;
    if (!abi.call(crt.cMemcpy, 0x0807453F)) return;

    const state_ptr = abi.read32(0x08074564);
    rt.r[0] = abi.read16(state_ptr);
    rt.r[1] = 0xA;
    if (!abi.call(math.udivsi3Abi, 0x08074549)) return;

    const q: i32 = @as(i32, @intCast(@as(u16, @truncate(rt.r[0]))));
    const kind = abi.read8(state_ptr +% rt.r[5] +% 4);
    var entry_ptr: u32 = 0;
    if (kind == 3) {
        const rem4: u32 = @bitCast(q - ((q >> 2) << 2));
        entry_ptr = abi.read32(0x08074588) +% (rem4 << 2);
    } else if (kind == 2) {
        rt.r[0] = @bitCast(q);
        rt.r[1] = 3;
        if (!math.modSigned32Call(0x08074597)) return;
        entry_ptr = abi.read32(0x080745BC) +% (rt.r[0] << 2);
    } else if (kind > 3 and kind <= 5) {
        rt.r[0] = @bitCast(q);
        rt.r[1] = 5;
        if (!math.modSigned32Call(0x08074597)) return;
        entry_ptr = abi.read32(0x08074574) +% (rt.r[0] << 2);
    }

    if (entry_ptr != 0) {
        const arg0 = abi.read32(entry_ptr);
        const slot = abi.read16(rt.r[13] +% (rt.r[5] << 1));
        rt.r[0] = arg0;
        rt.r[1] = rt.r[6] +% (slot << 5) +% (@as(u32, 0xC0) << 19);
        if (!hw.syncDisplayRegCall(0x080745B3)) return;
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep54Abi() callconv(.c) void {
    if (!abi.enter(0x080748B4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[6] = rt.r[0];
    const ptr0 = abi.read32(0x08074960);
    abi.write16(ptr0, 0);

    const v42: i32 = @bitCast(rt.sext16(abi.read16(rt.r[6] +% 0x42)));
    if (v42 <= 0x40) {
        const adj = if (v42 < 0) v42 + 3 else v42;
        abi.write16(ptr0, @truncate(@as(u32, @bitCast(0x10 - (adj >> 2)))));
        const ptr1 = abi.read32(0x08074964);
        abi.write16(ptr1, abi.read16(ptr1) -% 1);
    }

    const p44 = rt.r[6] +% 0x44;
    const v44: i32 = @bitCast(rt.sext16(abi.read16(p44)));
    if (v44 <= 0x40) {
        const adj = if (v44 < 0) v44 + 3 else v44;
        abi.write16(ptr0, @truncate(@as(u32, @bitCast(0x10 - (adj >> 2)))));
        const ptr1 = abi.read32(0x08074964);
        abi.write16(ptr1, abi.read16(ptr1) -% 1);
    }

    if (abi.read16(p44) == 0) {
        if (!abi.call(campaign.briefings.campaignChildProcsTeardownAbi, 0x08074919)) return;
        abi.write16(p44, 0x3C);
        rt.r[0] = abi.read8(abi.read32(0x08074968));
        if (!proc.clearProcSlotCall(0x08074925)) return;
    }

    abi.write16(rt.r[6] +% 0x42, abi.read16(rt.r[6] +% 0x42) +% 1);
    abi.write16(p44, abi.read16(p44) -% 1);
    const ptr_c = abi.read32(0x0807496C);
    abi.write8(ptr_c +% 1, abi.read8(ptr_c +% 1) & @as(u8, @truncate(0 -% @as(u32, 0x41))));
    abi.write8(abi.read32(0x08074970), 8);
    abi.write8(abi.read32(0x08074974), 0);
    abi.write8(abi.read32(0x08074978), 0x88);
    abi.write8(abi.read32(0x0807497C), 0xA0);

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep62Abi() callconv(.c) void {
    if (!abi.enter(0x08074F90)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    rt.r[13] -%= 4;
    rt.r[7] = rt.r[0];

    const p42 = rt.r[7] +% 0x42;
    const rem = abi.read16(p42);
    if (rem == 0) {
        const p46 = rt.r[7] +% 0x46;
        const scale_base: u32 = @as(u32, 0x80) << 1;

        rt.r[0] = 0;
        if (!math.cosDegCall(0x08074FB7)) return;
        rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
        rt.r[1] = rt.sext16(abi.read16(p46)) +% scale_base;
        if (!math.divSigned32Call(0x08074FD1)) return;
        rt.r[6] = rt.sext16(@truncate(rt.r[0]));

        rt.r[0] = 0;
        if (!math.sinDegCall(0x08074FDD)) return;
        rt.r[0] = @bitCast(-(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2));
        rt.r[1] = rt.sext16(abi.read16(p46)) +% scale_base;
        if (!math.divSigned32Call(0x08074FEF)) return;
        rt.r[5] = rt.sext16(@truncate(rt.r[0]));

        rt.r[0] = 0;
        if (!math.sinDegCall(0x08074FFB)) return;
        rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
        rt.r[1] = rt.sext16(abi.read16(p46)) +% scale_base;
        if (!math.divSigned32Call(0x0807500B)) return;
        rt.r[4] = rt.sext16(@truncate(rt.r[0]));

        rt.r[0] = 0;
        if (!math.cosDegCall(0x08075017)) return;
        rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))) << 2);
        rt.r[1] = rt.sext16(abi.read16(p46)) +% scale_base;
        if (!math.divSigned32Call(0x08075027)) return;
        abi.write32(rt.r[13], rt.sext16(@truncate(rt.r[0])));

        rt.r[0] = abi.read8(rt.r[7] +% 0x48);
        rt.r[1] = rt.r[6];
        rt.r[2] = rt.r[5];
        rt.r[3] = rt.r[4];
        if (!sprite_anim.stepSpriteAnimCall(0x0807503F)) return;

        const is_zero = abi.read16(p46) == 0;
        rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% 0x24));
        rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% 0x28));
        rt.r[2] = if (is_zero) abi.read32(0x08075060) else abi.read32(rt.r[7] +% 0x3C);
        rt.r[3] = abi.read16(rt.r[7] +% 0x40);
        if (is_zero) {
            if (!hw.drawDispatchCall(0x0807505F)) return;
        } else {
            if (!hw.drawDispatchCall(0x08075079)) return;
        }

        const v46: i16 = @bitCast(abi.read16(p46));
        abi.write16(p46, @bitCast(@as(i16, @intCast(@as(i32, v46) >> 1))));
    } else {
        abi.write16(p42, rem -% 1);
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep64Abi() callconv(.c) void {
    if (!abi.enter(0x080750E4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0x100;

    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x08075170);
    rt.r[2] = 0x68;
    if (!abi.call(crt.cMemcpy, 0x080750F3)) return;

    const alt_tbl = rt.r[13] +% 0x68;
    rt.r[0] = alt_tbl;
    rt.r[1] = abi.read32(0x08075174);
    rt.r[2] = 0x98;
    if (!abi.call(crt.cMemcpy, 0x080750FF)) return;

    const flag = abi.read8(abi.read32(0x08075178) +% 0x21);
    rt.r[5] = if (flag == 0) rt.r[13] else alt_tbl;
    rt.r[7] = abi.read32(0x0807517C);
    rt.r[6] = 0;

    while (@as(i16, @bitCast(abi.read16(rt.r[5]))) >= 0) {
        rt.r[0] = abi.read32(0x08075180);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08075121)) return;
        const child = rt.r[0];
        abi.write32(child +% 0x24, rt.sext16(abi.read16(rt.r[5])));
        abi.write32(child +% 0x28, rt.sext16(abi.read16(rt.r[5] +% 2)));

        rt.r[0] = rt.r[6];
        rt.r[1] = 0xC;
        if (!math.modSigned32Call(0x08075137)) return;
        const mod_idx = rt.r[0];

        abi.write32(child +% 0x3C, abi.read32(rt.r[7] +% (mod_idx << 2)));
        abi.write16(child +% 0x40, abi.read16(rt.r[5] +% 4));
        abi.write16(child +% 0x42, abi.read16(rt.r[5] +% 6));
        abi.write8(child +% 0x48, @truncate(mod_idx));
        abi.write16(child +% 0x46, @as(u16, 0x80) << 1);

        rt.r[5] +%= 8;
        rt.r[6] +%= 1;
    }

    rt.r[13] +%= 0x100;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep66Abi() callconv(.c) void {
    if (!abi.enter(0x08075210)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[5] = rt.r[0];
    rt.r[4] = abi.read32(0x080752B8);
    rt.r[6] = rt.r[5] +% 0x44;
    const step_off = @as(u32, @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(rt.r[6])))) << 1));
    const x_base = rt.sext16(abi.read16(rt.r[4] +% step_off));
    abi.write32(rt.r[5] +% 0x24, x_base);

    const sx: i16 = @truncate(@as(i32, @bitCast(x_base)));
    const sy: i16 = @truncate(@as(i32, @bitCast(abi.read32(rt.r[5] +% 0x28))));

    rt.r[0] = @bitCast(@as(i32, sx +% 4));
    rt.r[1] = @bitCast(@as(i32, sy -% 1));
    rt.r[2] = abi.read32(rt.r[5] +% 0x3C);
    rt.r[3] = abi.read16(rt.r[5] +% 0x40);
    if (!hw.drawDispatchCall(0x08075243)) return;

    rt.r[0] = @bitCast(@as(i32, sx +% 0x58));
    rt.r[1] = @bitCast(@as(i32, sy +% 8));
    rt.r[2] = abi.read32(0x080752BC);
    rt.r[3] = abi.read32(0x080752C0);
    if (!hw.drawDispatchCall(0x0807525B)) return;

    rt.r[0] = @bitCast(@as(i32, sx +% 0x29));
    rt.r[1] = @bitCast(@as(i32, sy +% 0x14));
    rt.r[2] = abi.read32(0x080752C4);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08075273)) return;

    const val = 0x68 -% abi.read16(rt.r[4] +% step_off);
    const dst2 = abi.read32(0x080752CC);
    abi.write16(dst2, val);
    abi.write16(abi.read32(0x080752C8), abi.read16(dst2));
    abi.write8(abi.read32(0x080752D0), @truncate(x_base));
    abi.write8(abi.read32(0x080752D4), 0);
    abi.write8(abi.read32(0x080752D8), 0xF0);
    abi.write8(abi.read32(0x080752DC), 0xA0);

    const rem = abi.read16(rt.r[6]);
    if (rem != 0) {
        abi.write16(rt.r[6], rem -% 1);
    }

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

fn spawnCreditsGalleryLetterProc(
    comptime ret_addr: u32,
    x: u32,
    tile_off: u8,
    base_tile: u8,
    delay: u16,
    slot_byte_off: u32,
) bool {
    rt.r[0] = abi.read32(0x0807548C);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(ret_addr)) return false;
    const child = rt.r[0];
    abi.write32(child +% 0x24, x);
    abi.write32(child +% 0x28, 0x34);
    abi.write32(child +% 0x2C, 0x96);
    abi.write16(child +% 0x1C, abi.read8(rt.r[13] +% slot_byte_off));
    abi.write8(child +% 0x48, base_tile);
    abi.write16(child +% 0x44, 0x10);
    abi.write16(child +% 0x42, delay);
    _ = tile_off;
    return true;
}

pub fn uiDlgCreditsGalleryStep70Abi() callconv(.c) void {
    if (!abi.enter(0x080753CC)) return;
    abi.pushLr();
    rt.r[13] -%= 4;
    if (!abi.call(campaign.world_map.campaignFlowScoringDivAbi, 0x080753D5)) return;
    rt.r[1] = rt.r[13];
    rt.r[2] = rt.r[13] +% 1;
    rt.r[3] = rt.r[13] +% 2;
    if (!abi.call(battle.fx.linkFxDivModGridCalcAbi, 0x080753E3)) return;

    if (abi.read8(rt.r[13]) != 0xFF) {
        if (!spawnCreditsGalleryLetterProc(0x080753F3, 0 -% @as(u32, 6), 0, 0xD, 0x14, 0)) return;
    }
    if (abi.read8(rt.r[13] +% 1) != 0xFF) {
        if (!spawnCreditsGalleryLetterProc(0x0807542D, 6, 0, 0xE, 0x19, 1)) return;
    }
    if (!spawnCreditsGalleryLetterProc(0x0807545D, 0x12, 0, 0xF, 0x1E, 2)) return;

    rt.r[13] +%= 4;
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep72Abi() callconv(.c) void {
    if (!abi.enter(0x080756BC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0x34;
    const idx = rt.r[0];
    rt.r[5] = abi.read32(0x080756F0) +% (idx << 3);
    const b1 = abi.read8(rt.r[5] +% 1);
    const r7_val: u32 = if (b1 == 3) 1 else 0;
    const r4_val: u32 = if (b1 == 3) 1 else b1;
    const b4 = abi.read8(rt.r[5] +% 4);
    const r6_val: u32 = if (b4 == 3) 1 else b4;

    rt.r[0] = switch (idx) {
        0 => @as(u32, 0x80) << 1,
        1 => 0x66,
        else => 0,
    };
    if (!abi.call(sound.writeAudioStatus00E8Abi, 0x08075701)) return;

    abi.write32(rt.r[13] +% 0x0, r4_val);
    abi.write32(rt.r[13] +% 0x4, 0x64);
    abi.write32(rt.r[13] +% 0x8, 0);
    abi.write32(rt.r[13] +% 0xC, 0);
    abi.write32(rt.r[13] +% 0x10, 2);
    abi.write32(rt.r[13] +% 0x14, abi.read8(rt.r[5] +% 5));
    abi.write32(rt.r[13] +% 0x18, abi.read8(rt.r[5] +% 3));
    abi.write32(rt.r[13] +% 0x1C, r6_val);
    abi.write32(rt.r[13] +% 0x20, 0x64);
    abi.write32(rt.r[13] +% 0x24, 0x64);
    abi.write32(rt.r[13] +% 0x28, r7_val);
    abi.write32(rt.r[13] +% 0x2C, 0);
    abi.write32(rt.r[13] +% 0x30, abi.read32(0x08075744));

    rt.r[0] = 0;
    rt.r[1] = 1;
    rt.r[2] = abi.read8(rt.r[5] +% 2);
    rt.r[3] = abi.read8(rt.r[5] +% 0);
    if (!abi.call(campaign.briefings.campaignPreBattleCompareSetupAbi, 0x08075733)) return;

    const flag_ptr = abi.read32(0x08075748);
    abi.write8(flag_ptr, abi.read8(flag_ptr) & 0x7F);
    rt.r[13] +%= 0x34;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep73Abi() callconv(.c) void {
    if (!abi.enter(0x0807574C)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[13] -%= 4;
    rt.r[4] = rt.r[0];
    abi.write16(abi.read32(0x08075770), 0);

    const state = abi.read8(abi.read32(0x08075774) +% 1);
    const v20: i16 = @bitCast(abi.read16(rt.r[4] +% 0x20));
    if (state != 2 and v20 <= 0x1D) {
        abi.write16(rt.r[4] +% 0x20, @bitCast(v20 +% 1));
    } else {
        const p1e = rt.r[4] +% 0x1E;
        const step: i16 = @bitCast(abi.read16(p1e));
        switch (step) {
            0x1E => {
                abi.write32(rt.r[13], abi.read32(0x080757CC));
                rt.r[0] = 0xB0;
                rt.r[1] = 0x82;
                rt.r[2] = 0xF0;
                rt.r[3] = 0xE;
                if (!abi.call(dialogs.uiDlgAnimSlotSpawn8Abi, 0x080757C9)) return;
            },
            0 => {
                const pal_idx = abi.read8(abi.read32(0x080757B0) +% (@as(u32, 0x9F) << 2));
                rt.r[0] = (@as(u32, pal_idx) << 5) +% abi.read32(0x080757B4);
                rt.r[1] = @as(u32, 0xF0) << 2;
                rt.r[2] = 0x20;
                if (!dma.copyPaletteCall(0x080757AF)) return;
            },
            0x23 => {
                if (!sound.playSfxCall(0x79, 0x080757D7)) return;
            },
            0x28 => {
                abi.write32(rt.r[13], abi.read32(0x08075800));
                rt.r[0] = 0xB0;
                rt.r[1] = 0x8A;
                rt.r[2] = @as(u32, 0x80) << 1;
                rt.r[3] = 0xE;
                if (!abi.call(dialogs.uiDlgAnimSlotSpawn8Abi, 0x080757EB)) return;
                rt.r[0] = abi.read8(abi.read32(0x08075804));
                if (!proc.clearProcSlotCall(0x080757F3)) return;
            },
            else => {},
        }
        abi.write16(p1e, abi.read16(p1e) +% 1);
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep79Abi() callconv(.c) void {
    if (!abi.enter(0x08075BCC)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];

    const p42 = rt.r[4] +% 0x42;
    const old42 = abi.read16(p42);
    abi.write16(p42, old42 -% 1);
    const old42_s: i32 = @as(i16, @bitCast(old42));
    if ((old42_s & 3) == 0 and abi.read16(rt.r[4] +% 0x1C) != 0) {
        const idx: u32 = @bitCast((old42_s >> 2) & 0xF);
        rt.r[0] = (idx << 1) +% abi.read32(0x08075C58);
        rt.r[1] = @as(u32, 0xB0) << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x08075C03)) return;
    }

    const p44 = rt.r[4] +% 0x44;
    abi.write16(p44, abi.read16(p44) +% 1);
    const v44: i32 = @bitCast(rt.sext16(abi.read16(p44)));
    var alpha: i32 = (@divTrunc(v44, 2)) & 0x3F;
    if (alpha > 0x1F) alpha = 0x40 - alpha;
    if (alpha > 0x10) alpha = 0x10;
    const ualpha: u16 = @truncate(@as(u32, @bitCast(alpha)));

    abi.write16(abi.read32(0x08075C5C), ualpha);
    abi.write16(abi.read32(0x08075C60), 0x10 -% ualpha);

    rt.r[0] = 0x4B;
    rt.r[1] = 0x6B;
    rt.r[2] = abi.read32(0x08075C64);
    rt.r[3] = @as(u32, 0x88) << 6;
    if (!hw.drawDispatchCall(0x08075C43)) return;

    rt.r[0] = 0x38;
    rt.r[1] = 0x6F;
    rt.r[2] = abi.read32(0x08075C68);
    rt.r[3] = @as(u32, 0xC4) << 7;
    if (!hw.drawDispatchCall(0x08075C51)) return;

    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep82Abi() callconv(.c) void {
    if (!abi.enter(0x08075D88)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[8];
    abi.pushRegs(&.{ 7 });
    rt.r[7] = rt.r[0];

    const v34 = abi.read32(rt.r[7] +% 0x34) +% abi.read32(rt.r[7] +% 0x38);
    abi.write32(rt.r[7] +% 0x34, v34);
    const v30 = abi.read32(rt.r[7] +% 0x30) +% v34;
    abi.write32(rt.r[7] +% 0x30, v30);
    const limit: i32 = @as(i32, 0x80) << 4;
    if (@as(i32, @bitCast(v30)) <= limit) {
        abi.write32(rt.r[7] +% 0x30, @bitCast(limit));
        rt.r[0] = 0 -% v34;
        rt.r[1] = 6;
        if (!math.divSigned32Call(0x08075DB1)) return;
        abi.write32(rt.r[7] +% 0x34, rt.r[0]);
        if (abi.read16(rt.r[7] +% 0x1C) == 0) {
            if (!sound.playSfxCall(0x78, 0x08075DBF)) return;
            abi.write16(rt.r[7] +% 0x1C, 1);
        }
    }

    const x_base: u32 = @bitCast(@as(i32, @bitCast(abi.read32(rt.r[7] +% 0x30))) >> 8);
    const y_base = abi.read32(rt.r[7] +% 0x28);
    const mask_c: u32 = @as(u32, 0x80) << 2;
    const x_mask = mask_c -% 1;

    rt.r[0] = (x_base +% mask_c) & x_mask;
    rt.r[1] = (y_base +% (x_mask -% 0xFF)) & 0xFF;
    rt.r[2] = abi.read32(0x08075E24);
    rt.r[3] = @as(u32, 0x90) << 5;
    if (!hw.drawDispatchCall(0x08075DE9)) return;

    rt.r[0] = (x_base +% abi.read32(0x08075E28)) & x_mask;
    rt.r[1] = (y_base +% (@as(u32, 0x95) << 1)) & 0xFF;
    rt.r[2] = abi.read32(0x08075E2C);
    rt.r[3] = @as(u32, 0x80) << 2;
    if (!hw.drawDispatchCall(0x08075E03)) return;

    const p44 = rt.r[7] +% 0x44;
    const rem = abi.read16(p44) -% 1;
    abi.write16(p44, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08075E30));
        if (!proc.clearProcSlotCall(0x08075E1B)) return;
    }

    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep84Abi() callconv(.c) void {
    if (!abi.enter(0x08075EE8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[5] = rt.r[0];

    if ((abi.read32(abi.read32(0x08075F70)) & 3) == 0) {
        const p44 = rt.r[5] +% 0x44;
        if (abi.read16(p44) != 0) {
            if (!abi.call(hw.fadePaletteChannels, 0x08075F09)) return;
            if (!abi.call(hw.flushShadowPalette, 0x08075F0D)) return;
            abi.write16(p44, abi.read16(p44) -% 1);
        }
    }

    const p42 = rt.r[5] +% 0x42;
    const rem = abi.read16(p42) -% 1;
    abi.write16(p42, rem);
    if (rem == 0) {
        rt.r[0] = 0xE0;
        if (!abi.call(sound.switchBgmAndSyncVolume, 0x08075F29)) return;
    }

    const x_base: u32 = @bitCast(@as(i32, @bitCast(abi.read32(rt.r[5] +% 0x30))) >> 8);
    const y_base = abi.read32(rt.r[5] +% 0x28);
    const x_mask = abi.read32(0x08075F74);

    rt.r[0] = (x_base +% (@as(u32, 0x80) << 2)) & x_mask;
    rt.r[1] = (y_base +% (@as(u32, 0x80) << 1)) & 0xFF;
    rt.r[2] = abi.read32(0x08075F78);
    rt.r[3] = @as(u32, 0x90) << 5;
    if (!hw.drawDispatchCall(0x08075F4F)) return;

    rt.r[0] = (x_base +% abi.read32(0x08075F7C)) & x_mask;
    rt.r[1] = (y_base +% (@as(u32, 0x95) << 1)) & 0xFF;
    rt.r[2] = abi.read32(0x08075F80);
    rt.r[3] = @as(u32, 0x80) << 2;
    if (!hw.drawDispatchCall(0x08075F69)) return;

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep90Abi() callconv(.c) void {
    if (!abi.enter(0x080762A0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });

    var val6: u32 = 7;
    var val5: u32 = 0x54;
    const step6: u32 = 0x20;
    const step5: u32 = 0 -% @as(u32, 8);
    const base_attr = @as(u32, 0xC0) << 7;
    const state_ptr = abi.read32(0x08076368);

    var idx: u32 = 0;
    while (idx <= 6) : (idx += 1) {
        rt.r[0] = abi.read32(0x0807636C);
        rt.r[1] = 3;
        if (!proc.spawnProcCall(0x080762CD)) return;
        const child = rt.r[0];
        const st = abi.read32(state_ptr);
        abi.write32(st +% 0x58 +% (idx << 2), child);
        abi.write8(child +% 0x46, 0);
        abi.write32(child +% 0x2C, val6);
        abi.write16(child +% 0x2A, @truncate(val5));
        val6 +%= step6;
        val5 +%= step5;
        abi.write16(child +% 0x24, @truncate(6 -% idx));
        const off2 = idx << 1;
        abi.write16(child +% 0x3E, @truncate(base_attr +% abi.read16(abi.read32(0x08076370) +% off2)));
        abi.write16(child +% 0x40, @truncate(base_attr +% abi.read16(abi.read32(0x08076374) +% off2)));
        abi.write8(child +% 0x4B, @truncate(abi.read16(abi.read32(0x08076378) +% off2)));
        abi.write8(child +% 0x48, abi.read8(st +% 0x88 +% idx));
        abi.write32(child +% 0x4C, abi.read32(abi.read32(0x0807637C) +% (idx << 2)));
        abi.write8(child +% 0x47, abi.read8(abi.read32(0x08076380) +% idx));
    }

    const st = abi.read32(state_ptr);
    const p68 = abi.read32(st +% 0x68);
    abi.write8(p68 +% 0x4B, abi.read8(st +% 0x16) -% abi.read8(st +% 0x15) +% 2);

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep92Abi() callconv(.c) void {
    if (!abi.enter(0x080763E0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[7] = rt.r[0];

    rt.r[4] = abi.read32(rt.r[7] +% 0x20);
    if (abi.read32(rt.r[4]) == 0) {
        rt.r[0] = abi.read8(abi.read32(0x0807645C));
        if (!proc.clearProcSlotCall(0x080763FD)) return;
    }

    const p48 = rt.r[4] +% 0x48;
    const cur_b = abi.read8(rt.r[4] +% 0x49);
    if (abi.read8(p48) != cur_b) {
        abi.write16(rt.r[7] +% 0x26, 3);
        abi.write8(rt.r[7] +% 0x4A, cur_b);
    }

    const p20 = abi.read32(rt.r[7] +% 0x20);
    const x0 = rt.sext16(abi.read16(p20 +% 0x28));
    const y0 = rt.sext16(abi.read16(p20 +% 0x2A));
    const v26: i16 = @bitCast(abi.read16(rt.r[7] +% 0x26));
    if (v26 == 0) {
        const mask = abi.read32(0x08076460);
        rt.r[0] = (x0 +% (@as(u32, 0x82) << 2)) & mask;
        rt.r[1] = (y0 +% (@as(u32, 0x93) << 1)) & 0xFF;
        rt.r[2] = abi.read32(0x08076464);
        rt.r[3] = ((@as(u32, abi.read8(p20 +% 0x48)) << 20) +% abi.read32(0x08076468)) >> 16;
        if (!hw.drawDispatchCall(0x0807645B)) return;
    } else {
        const x_draw = (x0 +% (@as(u32, 0x82) << 2)) & abi.read32(0x080764DC);
        const y_base = y0 +% (@as(u32, @bitCast(@as(i32, v26) << 3))) +% (@as(u32, 0x80) << 1);
        const draw_tbl = abi.read32(0x080764E0);
        const attr_base = abi.read32(0x080764E4);

        rt.r[0] = x_draw;
        rt.r[1] = y_base & 0xFF;
        rt.r[2] = draw_tbl;
        rt.r[3] = attr_base +% (@as(u32, abi.read8(rt.r[7] +% 0x4A)) << 4);
        if (!hw.drawDispatchCall(0x080764A5)) return;

        rt.r[0] = x_draw;
        rt.r[1] = (y0 +% (@as(u32, 0x93) << 1)) & 0xFF;
        rt.r[2] = draw_tbl;
        rt.r[3] = attr_base +% (@as(u32, abi.read8(p48)) << 4);
        if (!hw.drawDispatchCall(0x080764BF)) return;

        if (v26 != 0) {
            abi.write16(rt.r[7] +% 0x26, @bitCast(v26 -% 1));
        }
    }

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep95Abi() callconv(.c) void {
    if (!abi.enter(0x08076688)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });

    const st_ptr = abi.read32(0x0807673C);
    var idx: i32 = 0;
    while (idx < @as(i32, abi.read8(abi.read32(st_ptr) +% 8))) : (idx += 1) {
        const uidx: u32 = @bitCast(idx);
        rt.r[0] = abi.read32(0x08076740);
        rt.r[1] = 3;
        if (!proc.spawnProcCall(0x080766AD)) return;
        const child = rt.r[0];
        abi.write16(child +% 0x1C, @truncate(uidx));
        const st = abi.read32(st_ptr);
        const off4 = uidx << 2;
        abi.write32(st +% 0x38 +% off4, child);
        abi.write8(child +% 0x46, 0);

        rt.r[0] = uidx;
        if (!abi.call(text.textDivHelperAbi, 0x080766CB)) return;
        abi.write32(child +% 0x2C, rt.r[0]);
        abi.write16(child +% 0x2A, 0x28);
        abi.write16(child +% 0x24, @truncate(uidx << 1));
        const tile_off = uidx << 4;
        abi.write16(child +% 0x44, @truncate((@as(u32, 0xC8) << 1) +% tile_off +% (uidx << 12)));
        abi.write16(child +% 0x3E, @truncate(off4 +% abi.read32(0x08076744)));

        const co_id = abi.read8(abi.read32(st_ptr) +% 0x20 +% uidx);
        rt.r[0] = co_id;
        rt.r[1] = off4 +% (@as(u32, 0xE8) << 1);
        if (!abi.call(battle.fx.linkFxPushOamAffineAndDmaAbi, 0x08076705)) return;

        rt.r[0] = co_id;
        rt.r[1] = (@as(u32, 0xC8) << 1) +% tile_off;
        if (!abi.call(co.coTagTilesMaskedUploadAbi, 0x08076711)) return;

        rt.r[0] = co_id;
        rt.r[1] = uidx;
        if (!abi.call(co.coObjPaletteBankUploadAbi, 0x08076719)) return;

        abi.write16(child +% 0x40, @truncate(off4 +% abi.read32(0x08076748)));
        const flag9 = abi.read8(abi.read32(st_ptr) +% 9 +% uidx);
        const val42: u16 = if (flag9 == 2)
            @truncate(abi.read32(0x0807674C))
        else
            @truncate(off4 +% abi.read32(0x08076774));
        abi.write16(child +% 0x42, val42);
    }

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep97Abi() callconv(.c) void {
    if (!abi.enter(0x080767E0)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[4] = rt.r[0];

    const st_ptr = abi.read32(0x080767FC);
    const flag34 = abi.read8(abi.read32(st_ptr) +% 0x34);
    const p44 = rt.r[4] +% 0x44;
    if (abi.read32(rt.r[4] +% 0x2C) != flag34) {
        abi.write32(rt.r[4] +% 0x3C, if (flag34 == 0) abi.read32(0x08076800) else abi.read32(0x08076830));
        abi.write16(p44, 0xE);
    }

    const cur34 = abi.read8(abi.read32(st_ptr) +% 0x34);
    const off = @as(u32, @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(p44)))) << 1));
    const x_val: i32 = if (cur34 == 0)
        @bitCast(rt.sext16(abi.read16(abi.read32(0x08076834) +% off)))
    else
        0xC0 - @as(i32, @bitCast(rt.sext16(abi.read16(abi.read32(0x08076890) +% off))));

    abi.write32(rt.r[4] +% 0x24, @bitCast(x_val));
    const y_val: i32 = @divTrunc(0xC0 - x_val, 16) + 0x14;
    abi.write32(rt.r[4] +% 0x28, @bitCast(y_val));

    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(x_val))));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(y_val))));
    rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08076873)) return;

    abi.write32(rt.r[4] +% 0x2C, abi.read8(abi.read32(st_ptr) +% 0x34));
    const rem = abi.read16(p44);
    if (rem != 0) {
        abi.write16(p44, rem -% 1);
    }

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep101Abi() callconv(.c) void {
    if (!abi.enter(0x080769AC)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const st_ptr = abi.read32(0x080769BC);
    const st0 = abi.read32(st_ptr);
    if (abi.read8(st0) > 1 or
        abi.read8(st0 +% 1) > 1 or
        abi.read8(st0 +% 6) > 3 or
        abi.read8(st0 +% 3) > 0x63)
    {
        while (true) {}
    }

    rt.r[0] = rt.sext16(abi.read16(st0 +% 4));
    rt.r[1] = @as(u32, 0xFA) << 1;
    if (!math.modSigned32Call(0x080769ED)) return;
    if (@as(u16, @truncate(rt.r[0])) != 0) while (true) {};

    const st1 = abi.read32(st_ptr);
    if (abi.read8(st1 +% 0x15) > abi.read8(st1 +% 0x16)) while (true) {};

    abi.write8(st1 +% 0x88, if (abi.read8(st1) == 0) 1 else 0);
    abi.write8(st1 +% 0x89, abi.read8(st1 +% 6));

    rt.r[0] = rt.sext16(abi.read16(st1 +% 4));
    rt.r[1] = @as(u32, 0xFA) << 1;
    if (!math.divSigned32Call(0x08076A29)) return;
    abi.write8(st1 +% 0x8A, @truncate(rt.r[0] -% 2));

    const b3 = abi.read8(st1 +% 3);
    abi.write8(st1 +% 0x8B, if (b3 == 0) 0 else b3 -% 4);

    const b7 = abi.read8(st1 +% 7);
    abi.write8(st1 +% 0x8C, if (b7 == 0) 0 else (b7 +% 1) -% abi.read8(st1 +% 0x15));

    abi.write8(st1 +% 0x8D, if (abi.read8(st1 +% 1) == 0) 1 else 0);
    abi.write8(st1 +% 0x8E, abi.read8(st1 +% 2));

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep104Abi() callconv(.c) void {
    if (!abi.enter(0x08076D94)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 0x20;

    const tbl = abi.read32(0x08076E50);
    for (0..8) |i| {
        const off: u32 = @intCast(i * 4);
        abi.write32(rt.r[13] +% off, abi.read32(tbl +% off));
    }

    const st = abi.read32(abi.read32(0x08076E54));
    const idx: i32 = @as(i8, @bitCast(abi.read8(st +% 0x36)));
    const procs_base = st +% 0x38;
    const p5 = abi.read32(procs_base +% ((@as(u32, @bitCast(idx)) & 3) << 2));
    const row: u32 = @bitCast(idx >> 2);
    const y_extra: u32 = if (idx > 3)
        @as(u32, abi.read8(abi.read32(procs_base +% (@as(u32, @bitCast(idx - 4)) << 2)) +% 0x48)) << 2
    else
        0;

    const entry = rt.r[13] +% (row << 4);
    const px = rt.sext16(abi.read16(p5 +% 0x28));
    const py = rt.sext16(abi.read16(p5 +% 0x2A));

    rt.r[0] = px +% rt.sext16(abi.read16(entry));
    rt.r[1] = py +% rt.sext16(abi.read16(entry +% 2)) +% y_extra;
    if (!abi.call(uiDlgCreditsGalleryStep85Abi, 0x08076E07)) return;

    rt.r[0] = px +% rt.sext16(abi.read16(entry));
    rt.r[1] = py +% rt.sext16(abi.read16(entry +% 2)) +% rt.sext16(abi.read16(entry +% 4)) +% y_extra;
    if (!abi.call(uiDlgCreditsGalleryStep86Abi, 0x08076E27)) return;

    rt.r[0] = px +% rt.sext16(abi.read16(entry +% 6));
    rt.r[1] = py +% rt.sext16(abi.read16(entry +% 8)) +% y_extra;
    rt.r[2] = rt.sext16(abi.read16(entry +% 0xA));
    rt.r[3] = rt.sext16(abi.read16(entry +% 0xC));
    if (!abi.call(dialogs.uiDlgScrollAffineStep4Abi, 0x08076E49)) return;

    rt.r[13] +%= 0x20;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep105Abi() callconv(.c) void {
    if (!abi.enter(0x08076E58)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[8];
    abi.pushRegs(&.{ 7 });

    const st_ptr = abi.read32(0x08076F14);
    const st = abi.read32(st_ptr);
    const idx: i32 = @as(i8, @bitCast(abi.read8(st +% 0x36)));
    const slot_addr = st +% 0x1C +% @as(u32, @bitCast(idx));
    var val5: u32 = abi.read8(slot_addr);
    const keys = abi.read16(abi.read32(abi.read32(0x08076F18)) +% 2);
    const count = abi.read8(st +% 0x17);

    if ((keys & 0x40) != 0) {
        rt.r[0] = val5 +% (count -% 1);
        rt.r[1] = count;
        if (!math.modSigned32Call(0x08076E8B)) return;
        val5 = rt.r[0];
    }
    if ((keys & 0x80) != 0) {
        rt.r[0] = val5 +% (count +% 1);
        rt.r[1] = count;
        if (!math.modSigned32Call(0x08076E9F)) return;
        val5 = rt.r[0];
    }

    if (val5 != abi.read8(slot_addr)) {
        if (!sound.playSfxCall(0x64, 0x08076EAD)) return;
        const st1 = abi.read32(st_ptr);
        const co_id = abi.read8(abi.read32(st1 +% 0x18) +% val5);
        const sidx: i32 = @as(i8, @bitCast(abi.read8(st1 +% 0x36)));

        rt.r[0] = co_id;
        rt.r[1] = (@as(u32, @bitCast(sidx << 2))) +% (@as(u32, 0xE8) << 1);
        if (!abi.call(battle.fx.linkFxPushOamAffineAndDmaAbi, 0x08076ECD)) return;

        rt.r[0] = co_id;
        rt.r[1] = (@as(u32, @bitCast(sidx << 4))) +% (@as(u32, 0xC8) << 1);
        if (!abi.call(co.coTagTilesMaskedUploadAbi, 0x08076EE5)) return;

        rt.r[0] = co_id;
        rt.r[1] = @bitCast(sidx);
        if (!abi.call(co.coObjPaletteBankUploadAbi, 0x08076EF5)) return;

        const st2 = abi.read32(st_ptr);
        const sidx2: i32 = @as(i8, @bitCast(abi.read8(st2 +% 0x36)));
        abi.write8(st2 +% 0x1C +% @as(u32, @bitCast(sidx2)), @truncate(val5));
    }

    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

fn stepCreditsGalleryCoSlot(
    st_ptr: u32,
    delta: i32,
    comptime ret_mod1: u32,
    comptime ret_mod2: u32,
    comptime ret_sfx: u32,
) bool {
    const st = abi.read32(st_ptr);
    const proc_ptr = abi.read32(st +% 0x38 +% ((@as(u32, abi.read8(st +% 0x36)) & 3) << 2));
    const count: u32 = abi.read8(st +% 8);
    const step: u32 = @bitCast(@as(i32, @intCast(count)) + delta);
    const slot_addr = proc_ptr +% 0x48;

    rt.r[0] = abi.read8(slot_addr) +% step;
    rt.r[1] = count;
    if (!math.modSigned32Call(ret_mod1)) return false;
    var val: u8 = @truncate(rt.r[0]);
    abi.write8(slot_addr, val);

    const st1 = abi.read32(st_ptr);
    const n: u32 = abi.read8(st1 +% 8);
    var match_cnt: u32 = 0;
    for (0..n) |i| {
        const p = abi.read32(st1 +% 0x38 +% (@as(u32, @intCast(i)) << 2));
        if (abi.read8(p +% 0x48) == val) match_cnt += 1;
    }
    if (match_cnt == n) {
        rt.r[0] = @as(u32, abi.read8(slot_addr)) +% step;
        rt.r[1] = count;
        if (!math.modSigned32Call(ret_mod2)) return false;
        val = @truncate(rt.r[0]);
        abi.write8(slot_addr, val);
    }

    if (!sound.playSfxCall(0x64, ret_sfx)) return false;
    return true;
}

pub fn uiDlgCreditsGalleryStep106Abi() callconv(.c) void {
    if (!abi.enter(0x08076F1C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });

    const st_ptr = abi.read32(0x0807702C);
    const keys_ptr = abi.read32(0x08077030);
    if ((abi.read16(abi.read32(keys_ptr) +% 2) & 0x40) != 0) {
        if (!stepCreditsGalleryCoSlot(st_ptr, -1, 0x08076F67, 0x08076FA9, 0x08076FB1)) return;
    }
    if ((abi.read16(abi.read32(keys_ptr) +% 2) & 0x80) != 0) {
        if (!stepCreditsGalleryCoSlot(st_ptr, 1, 0x08076FD1, 0x08077015, 0x0807701D)) return;
    }

    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep7Abi() callconv(.c) void {
    if (!abi.enter(0x08072454)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    rt.r[13] -%= 4;
    rt.r[6] = rt.r[0];

    const v0 = rt.sext16(abi.read16(abi.read32(0x08072544)));
    const v1 = rt.sext16(abi.read16(rt.r[6] +% 0x44));
    var t: i32 = @bitCast(v0 -% v1);
    if (t < 0) t = 0;
    if (t > 0x5A) t = 0x5A;
    const ut: u32 = @bitCast(t);
    abi.write32(rt.r[6] +% 0x2C, ut);

    rt.r[0] = ut;
    if (!math.cosDegCall(0x0807248B)) return;
    const cos_t1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    var rx: i32 = @as(i32, @bitCast(abi.read32(rt.r[6] +% 0x24))) + (cos_t1 >> 8) - 0x40;

    rt.r[0] = ut;
    if (!math.cosDegCall(0x0807249B)) return;
    const cos_t2: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const ry: i32 = @as(i32, @bitCast(abi.read32(rt.r[6] +% 0x28))) + (cos_t2 >> 11) - 8;
    if (t == 0x5A) {
        rx = rx + 0x5A - @as(i32, @bitCast(v0 -% v1));
    }

    rt.r[0] = 0;
    if (!math.cosDegCall(0x080724B9)) return;
    const c0: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    rt.r[0] = ut << 1;
    if (!math.cosDegCall(0x080724C3)) return;
    const d0: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    rt.r[0] = @bitCast(c0 << 2);
    rt.r[1] = @bitCast(d0 >> 6);
    if (!math.divSigned32Call(0x080724D3)) return;
    const m0 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.sinDegCall(0x080724DF)) return;
    const s0: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    var neg_s = -(s0 << 2);
    if (neg_s < 0) neg_s += 0xFF;
    const m1: u32 = @bitCast(neg_s >> 8);

    rt.r[0] = 0;
    if (!math.sinDegCall(0x080724F3)) return;
    const s1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    rt.r[0] = ut << 1;
    if (!math.cosDegCall(0x080724FD)) return;
    const d1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    rt.r[0] = @bitCast(s1 << 2);
    rt.r[1] = @bitCast(d1 >> 6);
    if (!math.divSigned32Call(0x0807250D)) return;
    const m2 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.cosDegCall(0x08072517)) return;
    var c1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    if (c1 < 0) c1 += 0x3F;
    abi.write32(rt.r[13], @bitCast(c1 >> 6));

    rt.r[0] = abi.read8(rt.r[6] +% 0x48);
    rt.r[1] = m0;
    rt.r[2] = m1;
    rt.r[3] = m2;
    if (!sprite_anim.stepSpriteAnimCall(0x08072535)) return;

    const t_cur: i32 = @bitCast(abi.read32(rt.r[6] +% 0x2C));
    var attr: u32 = if (t_cur > 0x2C) @as(u32, 0x96) << 2 else abi.read16(rt.r[6] +% 0x40);
    if (t_cur > 0x2C) {
        attr +%= @as(u32, 0xF0) << 8;
    } else {
        rt.r[0] = @bitCast(t_cur);
        rt.r[1] = 3;
        if (!math.divSigned32Call(0x0807255B)) return;
        attr +%= rt.r[0] << 12;
    }

    const mask_c: u32 = @as(u32, 0x80) << 2;
    const is_edge = (t_cur == 0 or t_cur == 0x5A);
    const draw_mask = if (is_edge) abi.read32(0x08072590) else abi.read32(0x080725C8);
    rt.r[0] = (@as(u32, @bitCast(rx)) +% mask_c) & draw_mask;
    rt.r[1] = (@as(u32, @bitCast(ry)) +% (@as(u32, 0x80) << 1)) & 0xFF;
    rt.r[2] = if (is_edge) abi.read32(0x08072594) else abi.read32(rt.r[6] +% 0x3C);
    rt.r[3] = @as(u16, @truncate(attr));
    if (is_edge) {
        if (!hw.drawDispatchCall(0x0807258D)) return;
    } else {
        if (!hw.drawDispatchCall(0x080725B9)) return;
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

fn stepCreditsGalleryAffinePanel(
    idx: u32,
    denom: i32,
    comptime ret_cos0: u32,
    comptime ret_div0: u32,
    comptime ret_sin0: u32,
    comptime ret_sin1: u32,
    comptime ret_div1: u32,
    comptime ret_cos1: u32,
    comptime ret_step: u32,
) bool {
    rt.r[0] = 0;
    if (!math.cosDegCall(ret_cos0)) return false;
    const c0: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    rt.r[0] = @bitCast(c0 << 2);
    rt.r[1] = @bitCast(denom);
    if (!math.divSigned32Call(ret_div0)) return false;
    const m0 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.sinDegCall(ret_sin0)) return false;
    const s0: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    var neg_s = -(s0 << 2);
    if (neg_s < 0) neg_s += 0xFF;
    const m1: u32 = @bitCast(neg_s >> 8);

    rt.r[0] = 0;
    if (!math.sinDegCall(ret_sin1)) return false;
    const s1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    rt.r[0] = @bitCast(s1 << 2);
    rt.r[1] = @bitCast(denom);
    if (!math.divSigned32Call(ret_div1)) return false;
    const m2 = rt.sext16(@truncate(rt.r[0]));

    rt.r[0] = 0;
    if (!math.cosDegCall(ret_cos1)) return false;
    var c1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    if (c1 < 0) c1 += 0x3F;
    abi.write32(rt.r[13], @bitCast(c1 >> 6));

    rt.r[0] = idx;
    rt.r[1] = m0;
    rt.r[2] = m1;
    rt.r[3] = m2;
    if (!sprite_anim.stepSpriteAnimCall(ret_step)) return false;
    return true;
}

pub fn uiDlgCreditsGalleryStep13Abi() callconv(.c) void {
    if (!abi.enter(0x080728F4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 4;

    const base = rt.r[0];
    var x_acc: i32 = 0;
    const keys = abi.read16(abi.read32(abi.read32(0x080729F8)));
    const p5c = base +% 0x5C;
    if ((keys & 0x20) != 0) {
        abi.write16(p5c, abi.read16(p5c) +% 4);
    }
    if ((keys & 0x10) != 0) {
        abi.write16(p5c, abi.read16(p5c) -% 4);
    }

    var idx: u32 = 0;
    while (idx <= 0xE) : (idx += 1) {
        const child = abi.read32(base +% 0x20 +% (idx << 2));
        const v5c: i32 = @bitCast(rt.sext16(abi.read16(p5c)));
        const v44: i32 = @bitCast(rt.sext16(abi.read16(child +% 0x44)));
        var t: i32 = v5c - v44;
        if (t < 0) t = 0;
        if (t > 0xB4) t = 0xB4;
        abi.write32(child +% 0x2C, @bitCast(t));

        rt.r[0] = @bitCast(t);
        if (!math.cosDegCall(0x0807296D)) return;
        const cos_val: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
        const d_r2 = cos_val >> 10;
        var half = (0x10 - d_r2) >> 1;
        if (half < 0) half = -half;
        abi.write32(child +% 0x24, @bitCast(x_acc - half));
        abi.write32(child +% 0x28, @bitCast((cos_val >> 11) - 8));
        x_acc += d_r2;
        const r5_val = cos_val >> 6;
        abi.write32(child +% 0x38, @bitCast(r5_val));

        if (t <= 0x59) {
            if (!stepCreditsGalleryAffinePanel(idx, r5_val + 0x18, 0x0807299B, 0x080729A9, 0x080729B3, 0x080729C7, 0x080729D1, 0x080729DB, 0x080729F5)) return;
        } else {
            if (!stepCreditsGalleryAffinePanel(idx, r5_val - 0x30, 0x08072A03, 0x08072A11, 0x08072A1B, 0x08072A2F, 0x08072A39, 0x08072A43, 0x08072A5D)) return;
        }
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep15Abi() callconv(.c) void {
    if (!abi.enter(0x08072ACC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 4;

    const base = rt.r[0];
    var x_acc: i32 = 0xF0;
    const keys = abi.read16(abi.read32(abi.read32(0x08072BE8)));
    const p5c = base +% 0x5C;
    if ((keys & 0x20) != 0) {
        abi.write16(p5c, abi.read16(p5c) +% 4);
    }
    if ((keys & 0x10) != 0) {
        abi.write16(p5c, abi.read16(p5c) -% 4);
    }

    var idx: i32 = 0xE;
    while (idx >= 0) : (idx -= 1) {
        const uidx: u32 = @bitCast(idx);
        const slot_ptr = base +% 0x58 +% (uidx << 2);
        const child = abi.read32(slot_ptr);
        const v5c: i32 = @bitCast(rt.sext16(abi.read16(p5c)));
        const v44: i32 = @bitCast(rt.sext16(abi.read16(child +% 0x44)));
        var t: i32 = v5c - v44;
        if (t < 0) t = 0;
        if (t > 0xB4) t = 0xB4;
        abi.write32(child +% 0x2C, @bitCast(t));

        rt.r[0] = @bitCast(t);
        if (!math.cosDegCall(0x08072B43)) return;
        const cos_val: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
        const d_r1 = cos_val >> 10;
        x_acc -= d_r1;
        if (t <= 0x5A) {
            const next_t: i32 = @bitCast(abi.read32(abi.read32(slot_ptr +% 4) +% 0x2C));
            if (next_t <= 0x59) x_acc -= 1;
        }
        var half = (0x10 - d_r1) >> 1;
        if (half < 0) half = -half;
        abi.write32(child +% 0x24, @bitCast(x_acc - half));
        abi.write32(child +% 0x28, @bitCast((cos_val >> 11) - 8));
        const r5_val = cos_val >> 6;
        abi.write32(child +% 0x38, @bitCast(r5_val));

        if (t <= 0x59) {
            if (!stepCreditsGalleryAffinePanel(uidx, r5_val + 0x18, 0x08072B8B, 0x08072B99, 0x08072BA3, 0x08072BB7, 0x08072BC1, 0x08072BCB, 0x08072BE5)) return;
        } else {
            if (!stepCreditsGalleryAffinePanel(uidx, r5_val - 0x30, 0x08072BF3, 0x08072C01, 0x08072C0B, 0x08072C1F, 0x08072C29, 0x08072C33, 0x08072C4D)) return;
        }
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep21Abi() callconv(.c) void {
    if (!abi.enter(0x08073004)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    rt.r[13] -%= 8;
    rt.r[7] = rt.r[0];

    var r12_val: u32 = 0;
    var r6_val: u32 = 0;
    var r8_val: u32 = 0;
    var r9_val: u32 = 0;
    var last_ptr: u32 = 0;
    var last_val: u32 = 0;

    if (abi.read32(rt.r[7] +% 0x30) != 0) {
        r12_val = abi.read32(0x08073200);
        r6_val = 2;
        r8_val = abi.read32(0x08073204);
        r9_val = abi.read32(0x08073208);

        const p20c = abi.read32(0x0807320C);
        const mask_n4: u8 = @truncate(0 -% @as(u32, 4));
        abi.write8(p20c, (abi.read8(p20c) & mask_n4) | 2);
        const p210 = abi.read32(0x08073210);
        abi.write8(p210, abi.read8(p210) | 3);
        const p214 = abi.read32(0x08073214);
        abi.write8(p214, abi.read8(p214) & mask_n4);
        const p218 = abi.read32(0x08073218);
        abi.write8(p218, (abi.read8(p218) & mask_n4) | 1);
        abi.write8(abi.read32(0x0807321C), 0);
        abi.write8(abi.read32(0x08073220), 0);
        abi.write8(abi.read32(0x08073224), 0);
        abi.write8(abi.read32(0x08073228), 0);
        const p22c = abi.read32(0x0807322C);
        abi.write8(p22c +% 1, abi.read8(p22c +% 1) | 0x20);
        const p230 = abi.read32(0x08073230);
        const m2: u8 = @truncate(0 -% @as(u32, 2));
        const m3: u8 = @truncate(0 -% @as(u32, 3));
        abi.write8(p230, (abi.read8(p230) & m2 & m3) | 4 | 8 | 0x10);
        const p234 = abi.read32(0x08073234);
        const m5: u8 = @truncate(0 -% @as(u32, 5));
        const m9: u8 = @truncate(0 -% @as(u32, 9));
        abi.write8(p234, ((abi.read8(p234) | 1 | 2) & m5 & m9) | 0x10);
        abi.write16(abi.read32(0x08073238), @truncate(abi.read32(0x0807323C)));
        last_ptr = abi.read32(0x08073240);
        last_val = 0;
    } else {
        r12_val = 0x41;
        r6_val = 0;
        r8_val = abi.read32(0x080730B4);
        r9_val = abi.read32(0x080730B8);

        const mask_n4: u8 = @truncate(0 -% @as(u32, 4));
        const p0bc = abi.read32(0x080730BC);
        abi.write8(p0bc, abi.read8(p0bc) & mask_n4);
        const p0c0 = abi.read32(0x080730C0);
        abi.write8(p0c0, (abi.read8(p0c0) & mask_n4) | 1);
        const p0c4 = abi.read32(0x080730C4);
        abi.write8(p0c4, (abi.read8(p0c4) & mask_n4) | 2);
        const p0c8 = abi.read32(0x080730C8);
        abi.write8(p0c8, abi.read8(p0c8) | 3);
        abi.write8(abi.read32(0x080730CC), 0);
        abi.write8(abi.read32(0x080730D0), 0);
        abi.write8(abi.read32(0x080730D4), 0);
        abi.write8(abi.read32(0x080730D8), 0);
        const p0dc = abi.read32(0x080730DC);
        abi.write8(p0dc +% 1, abi.read8(p0dc +% 1) | 0x20);
        const p0e0 = abi.read32(0x080730E0);
        const m5: u8 = @truncate(0 -% @as(u32, 5));
        const m9: u8 = @truncate(0 -% @as(u32, 9));
        abi.write8(p0e0, ((abi.read8(p0e0) | 1 | 2) & m5 & m9) | 0x10);
        const p0e4 = abi.read32(0x080730E4);
        const m2: u8 = @truncate(0 -% @as(u32, 2));
        const m3: u8 = @truncate(0 -% @as(u32, 3));
        abi.write8(p0e4, (abi.read8(p0e4) & m2 & m3) | 4 | 8 | 0x10);
        abi.write16(abi.read32(0x080730E8), @truncate(abi.read32(0x080730EC)));
        last_ptr = abi.read32(0x080730F0);
        last_val = abi.read32(0x080730F4);
    }

    abi.write16(last_ptr, @truncate(last_val));
    rt.r[0] = abi.read16(rt.r[7] +% 0x1C);
    rt.r[1] = r12_val;
    rt.r[2] = r6_val;
    if (!abi.call(co.coAssetLz77AndPaletteUploadAbi, 0x080731A1)) return;

    abi.write32(rt.r[13], (r6_val << 12) +% 0x41);
    rt.r[0] = r8_val;
    rt.r[1] = abi.read32(0x08073244);
    rt.r[2] = 0;
    rt.r[3] = 6;
    if (!hw.copyTileRectCall(0x080731B3)) return;

    const r4_bank = r6_val +% 1;
    rt.r[0] = (@as(u32, abi.read16(rt.r[7] +% 0x1C)) << 5) +% abi.read32(0x08073248);
    rt.r[1] = r4_bank << 5;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080731C5)) return;

    abi.write32(rt.r[13], 8);
    abi.write32(rt.r[13] +% 4, r4_bank << 12);
    rt.r[0] = r9_val;
    rt.r[1] = abi.read32(0x0807324C);
    rt.r[2] = 0;
    rt.r[3] = 6;
    if (!abi.call(battle.fx.linkFxIrqHookQueryAbi, 0x080731D9)) return;

    if (!hw.markDisplayDirtyCall(0x080731DD)) return;
    if (!hw.markBgDirtyCall(0x080731E1)) return;
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x080731E5)) return;
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x080731E9)) return;
    abi.write16(rt.r[7] +% 0x44, 0);

    rt.r[13] +%= 8;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep53Abi() callconv(.c) void {
    if (!abi.enter(0x0807465C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[10];
    rt.r[6] = rt.r[9];
    rt.r[5] = rt.r[8];
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0x1C;
    rt.r[7] = rt.r[0];

    rt.r[0] = rt.r[13] +% 8;
    rt.r[1] = abi.read32(0x080746AC);
    rt.r[2] = 4;
    if (!abi.call(crt.cMemcpy, 0x08074675)) return;

    rt.r[0] = rt.r[13] +% 0xC;
    rt.r[1] = abi.read32(0x080746B0);
    rt.r[2] = 4;
    if (!abi.call(crt.cMemcpy, 0x08074681)) return;

    const st_ptr = abi.read32(0x080746B4);
    const col_idx: u32 = abi.read8(st_ptr +% 3) & 1;
    abi.write32(rt.r[13] +% 0x14, col_idx);
    const col_bg = (col_idx << 10) +% abi.read32(0x080746B8);
    abi.write32(rt.r[13] +% 0x18, col_bg);
    const col_x = col_idx << 4;

    rt.r[0] = abi.read32(rt.r[7]) >> 20;
    if (!abi.call(turn.cycle.scoreToRankGrade, 0x080746A1)) return;
    const rank: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    if (rank > 5) while (true) {};

    const ptr_6f8 = abi.read32(0x080746F8);
    abi.write8(ptr_6f8 +% 3, abi.read8(ptr_6f8 +% 3) +% 1);
    abi.write8(col_idx +% ptr_6f8 +% 4, 0);
    abi.write32(rt.r[13], 0);
    rt.r[0] = col_bg;
    rt.r[1] = abi.read32(0x080746FC);
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!hw.copyTileRectCall(0x080746D9)) return;

    const mid_val = (abi.read32(rt.r[7]) << 12) >> 20;
    if (mid_val == 0) {
        abi.write32(rt.r[13], 0x10);
        abi.write32(rt.r[13] +% 4, 0);
        rt.r[0] = col_bg;
        rt.r[1] = 1;
        rt.r[2] = 0;
        rt.r[3] = 0x10;
        if (!hw.fillTileRectCall(0x080746F5)) return;
    } else {
        const col_off2 = col_idx << 1;
        const slot_val = abi.read16(rt.r[13] +% col_off2 +% 8);
        rt.r[0] = abi.read8(rt.r[7]);
        rt.r[1] = slot_val;
        if (!abi.call(co.coIconLoadAndDecompressAbi, 0x08074713)) return;

        abi.write32(rt.r[13], @as(u16, @truncate(slot_val +% (@as(u32, 0xF0) << 8))));
        rt.r[0] = col_bg;
        rt.r[1] = abi.read32(0x080747B4);
        rt.r[2] = 1;
        rt.r[3] = 1;
        if (!hw.copyTileRectCall(0x0807472D)) return;

        const d0 = rt.r[13] +% 0x10;
        const d1 = rt.r[13] +% 0x11;
        const d2 = rt.r[13] +% 0x12;

        rt.r[0] = abi.read8(ptr_6f8 +% 2) +% 1;
        rt.r[1] = d0;
        rt.r[2] = d1;
        rt.r[3] = d2;
        if (!abi.call(battle.fx.linkFxDivModGridCalcAbi, 0x08074747)) return;

        rt.r[0] = 0xB;
        rt.r[1] = col_x;
        rt.r[2] = abi.read8(d0 +% 1);
        if (!abi.call(uiDlgCreditsGalleryStep52Abi, 0x08074751)) return;

        rt.r[0] = 0xC;
        rt.r[1] = col_x;
        rt.r[2] = abi.read8(d0 +% 2);
        if (!abi.call(uiDlgCreditsGalleryStep52Abi, 0x0807475B)) return;

        rt.r[0] = (abi.read32(rt.r[7]) << 12) >> 20;
        rt.r[1] = d0;
        rt.r[2] = d1;
        rt.r[3] = d2;
        if (!abi.call(battle.fx.linkFxDivModGridCalcAbi, 0x0807476B)) return;

        const num_x = col_x +% 6;
        rt.r[0] = 2;
        rt.r[1] = num_x;
        rt.r[2] = abi.read8(d0);
        if (!abi.call(uiDlgCreditsGalleryStep51Abi, 0x08074779)) return;

        rt.r[0] = 3;
        rt.r[1] = num_x;
        rt.r[2] = abi.read8(d0 +% 1);
        if (!abi.call(uiDlgCreditsGalleryStep51Abi, 0x08074783)) return;

        rt.r[0] = 4;
        rt.r[1] = num_x;
        rt.r[2] = abi.read8(d0 +% 2);
        if (!abi.call(uiDlgCreditsGalleryStep51Abi, 0x0807478D)) return;

        const urank: u32 = @bitCast(rank);
        rt.r[0] = 0xB;
        rt.r[1] = num_x;
        rt.r[2] = urank;
        if (!abi.call(screens.uiWriteVerticalTilePair2B40Abi, 0x08074797)) return;

        const tile12 = abi.read16(rt.r[13] +% col_off2 +% 0xC);
        rt.r[0] = urank;
        rt.r[1] = tile12;
        if (!abi.call(dialogs.uiDlgLz77Decompress2Abi, 0x080747A3)) return;

        const pal_off: u32 = if (urank == 5) @as(u32, 0xC0) << 8 else @as(u32, 0xB0) << 8;
        abi.write32(rt.r[13], @as(u16, @truncate(tile12 +% pal_off)));
        rt.r[0] = col_bg;
        rt.r[1] = abi.read32(0x080747B8);
        rt.r[2] = 0xD;
        rt.r[3] = 5;
        if (!hw.copyTileRectCall(0x080747D3)) return;

        const ptr_7f4 = abi.read32(0x080747F4);
        abi.write8(col_idx +% ptr_7f4 +% 4, @truncate(urank));
        abi.write8(ptr_7f4 +% 2, abi.read8(ptr_7f4 +% 2) +% 1);
    }

    rt.r[13] +%= 0x1C;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep60Abi() callconv(.c) void {
    if (!abi.enter(0x08074D78)) return;
    const proc_ptr = rt.r[0];

    rt.r[0] = abi.read32(0x08074DF8);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08074D83)) return;

    const dispcnt_lo = abi.read32(0x08074DFC);
    abi.write8(dispcnt_lo +% 0x1, @as(u8, @truncate(abi.read8(dispcnt_lo +% 0x1))) & 0xEC);
    if (!abi.call(proc.fadeChannelInitAbi, 0x08074D9D)) return;
    if (!abi.call(hw.clearWindowShadows, 0x08074DA1)) return;

    rt.r[0] = abi.read32(0x08074E00);
    rt.r[1] = abi.read32(0x08074E04);
    if (!hw.syncDisplayRegCall(0x08074DA9)) return;

    rt.r[0] = abi.read32(0x08074E08);
    rt.r[1] = abi.read32(0x08074E0C);
    if (!hw.syncDisplayRegCall(0x08074DB1)) return;

    const pal_src = abi.read32(0x08074E10);
    rt.r[0] = pal_src;
    rt.r[1] = 0x88 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08074DBF)) return;

    rt.r[0] = pal_src;
    rt.r[1] = 0xA8 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08074DCB)) return;

    if (!abi.call(hw.clearPaletteDirtyFlags, 0x08074DCF)) return;

    const mode_flag = abi.read8(abi.read32(0x08074E14) +% 0x21);
    if (mode_flag == 0) {
        rt.r[0] = abi.read32(0x08074F14);
        rt.r[1] = 0;
        rt.r[2] = 1;
        rt.r[3] = 1;
        if (!abi.call(proc.bgShadowStateClearAbi, 0x08074E29)) return;

        rt.r[0] = abi.read32(0x08074F18);
        rt.r[1] = 0x80 << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x08074E35)) return;
    } else {
        const bg_src = abi.read32(0x08074E18);
        rt.r[0] = bg_src;
        rt.r[1] = 0;
        rt.r[2] = 1;
        rt.r[3] = 1;
        if (!abi.call(proc.bgShadowStateClearAbi, 0x08074DE7)) return;

        rt.r[0] = bg_src +% 0x20;
        rt.r[1] = 0x80 << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x08074DF5)) return;
    }

    if (!abi.call(proc.shadowPaletteFlushAllAbi, 0x08074E39)) return;

    rt.r[0] = abi.read32(0x08074F1C);
    if (!abi.call(hw.uploadObjTiles580Abi, 0x08074E3F)) return;

    rt.r[0] = abi.read32(0x08074F20);
    rt.r[1] = 0;
    if (!abi.call(battle.fx.linkFxPanelAudioResetAbi, 0x08074E47)) return;

    const map_base = abi.read32(0x08074F24);
    var tile: u16 = 0;
    for (0..20) |row| {
        const row_addr = map_base +% @as(u32, @intCast(row * 0x40));
        for (0..16) |col| {
            abi.write16(row_addr +% @as(u32, @intCast(col * 2)), tile);
            tile +%= 1;
        }
    }
    for (0..20) |row| {
        const row_addr = map_base +% @as(u32, @intCast(row * 0x40)) +% 0x20;
        for (0..16) |col| {
            abi.write16(row_addr +% @as(u32, @intCast(col * 2)), tile);
            tile +%= 1;
        }
    }

    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08074E95)) return;

    rt.r[0] = 0;
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x08074E9B)) return;

    rt.r[0] = 0xD;
    rt.r[1] = 0xD;
    rt.r[2] = 0x10;
    rt.r[3] = 0x6;
    if (!abi.call(state_mod.init.stateDrawFramedWindowBoxAAbi, 0x08074EA7)) return;
    if (!hw.markDisplayDirtyCall(0x08074EAB)) return;

    abi.write8(abi.read32(0x08074F28), 0xF0);
    abi.write8(abi.read32(0x08074F2C), 0);
    abi.write8(abi.read32(0x08074F30), 0xF0);
    abi.write8(abi.read32(0x08074F34), 0xA0);

    const reg_a = abi.read32(0x08074F38);
    abi.write8(reg_a +% 0x1, (@as(u8, @truncate(abi.read8(reg_a +% 0x1))) | 0x20) & 0xBF);
    const reg_b = abi.read32(0x08074F3C);
    abi.write8(reg_b, @as(u8, @truncate(abi.read8(reg_b))) | 0x1F);
    const reg_c = abi.read32(0x08074F40);
    abi.write8(reg_c, (@as(u8, @truncate(abi.read8(reg_c))) & 0xF8) | 0x18);

    abi.write16(proc_ptr +% 0x44, 0x40);
    abi.write16(proc_ptr +% 0x42, 0);
    rt.r[0] = 0x100;
    if (!abi.call(sound.writeAudioStatus00E8Abi, 0x08074F0F)) return;

    abi.retLr();
}

pub fn uiDlgCreditsGalleryStep71Abi() callconv(.c) void {
    if (!abi.enter(0x08075574)) return;
    const proc_ptr = rt.r[0];
    const ctrl = abi.read32(abi.read32(0x080755BC));
    const buttons = abi.read16(ctrl +% 0x4);

    if ((buttons & 0x8) != 0) {
        rt.r[0] = abi.read32(0x080755C4);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x080755B1)) return;
        rt.r[0] = abi.read8(abi.read32(0x080755C8));
        if (!proc.clearProcSlotCall(0x080755B9)) return;
        abi.retLr();
        return;
    }

    const p44_addr = proc_ptr +% 0x44;
    const counter: i32 = @as(i16, @bitCast(@as(u16, abi.read16(p44_addr))));
    if (counter == 0) {
        const table = abi.read32(0x080755C0);
        const idx = abi.read16(proc_ptr +% 0x1C);
        const entry = abi.read32(table +% (idx << 3));
        if (entry == 0) {
            rt.r[0] = abi.read32(0x080755C4);
            if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x080755B1)) return;
            rt.r[0] = abi.read8(abi.read32(0x080755C8));
            if (!proc.clearProcSlotCall(0x080755B9)) return;
            abi.retLr();
            return;
        }

        rt.r[0] = 0x80 << 3;
        if (!abi.call(proc.winFrameTileApplyAbi, 0x080755D5)) return;
        const dst = rt.r[0];

        const idx2 = abi.read16(proc_ptr +% 0x1C);
        rt.r[0] = abi.read32(table +% (idx2 << 3));
        rt.r[1] = dst;
        if (!abi.call(bios.lz77UnCompWramAbi, 0x080755E5)) return;

        const vram_dst = abi.read32(0x080756AC);
        rt.r[13] -%= 0x4;
        abi.write32(rt.r[13], 0x90 << 8);
        rt.r[0] = vram_dst;
        rt.r[1] = dst;
        rt.r[2] = 0x12;
        rt.r[3] = 0x0;
        const ok_rect = hw.copyTileRectCall(0x080755F9);
        rt.r[13] +%= 0x4;
        if (!ok_rect) return;

        rt.r[0] = vram_dst;
        rt.r[1] = abi.read32(0x080756B0);
        rt.r[2] = 0xA0 << 3;
        if (!dma.enqueueOrCopyAbiCall(0x08075605)) return;

        rt.r[0] = dst;
        if (!abi.call(proc.winFrameAttrApplyAbi, 0x0807560B)) return;

        abi.write16(proc_ptr +% 0x42, @truncate(@as(u32, @bitCast(counter))));
    }

    const p42_addr = proc_ptr +% 0x42;
    const val44_u16: u16 = abi.read16(p44_addr);
    var advance_counter = true;
    if ((val44_u16 & 0x3) == 0) {
        const val44_s16: i32 = @as(i16, @bitCast(val44_u16));
        if (val44_s16 <= 0x7F) {
            const v42: i32 = @as(i16, @bitCast(@as(u16, abi.read16(p42_addr))));
            if (v42 <= 0x1F) {
                if (!abi.call(hw.clearPaletteDirtyFlags, 0x08075635)) return;
                abi.write8(abi.read32(0x080756B4) +% 0x9, 0x1);
                if (!abi.call(hw.fadePaletteChannels, 0x0807563F)) return;
                if (!abi.call(hw.flushShadowPalette, 0x08075643)) return;
                abi.write16(p42_addr, abi.read16(p42_addr) +% 0x1);
            }
        }
        const cur44: i32 = @as(i16, @bitCast(@as(u16, abi.read16(p44_addr))));
        const tbl2 = abi.read32(0x080756B8);
        const idx3 = abi.read16(proc_ptr +% 0x1C);
        const fade_start: i32 = @as(i32, abi.read16(tbl2 +% (idx3 << 3) +% 0x4)) -% 0x90;
        if (cur44 >= fade_start) {
            const v42b: i32 = @as(i16, @bitCast(@as(u16, abi.read16(p42_addr))));
            if (v42b > 0) {
                if (!abi.call(hw.clearPaletteDirtyFlags, 0x0807566D)) return;
                abi.write8(abi.read32(0x080756B4) +% 0x9, 0xFF);
                if (!abi.call(hw.fadePaletteChannels, 0x08075677)) return;
                if (!abi.call(hw.flushShadowPalette, 0x0807567B)) return;
                abi.write16(p42_addr, abi.read16(p42_addr) -% 0x1);
            }
        } else {
            advance_counter = true;
        }
    }

    if (advance_counter) {
        abi.write16(p44_addr, abi.read16(p44_addr) +% 0x1);
        const new_val: i32 = @as(i16, @bitCast(@as(u16, abi.read16(p44_addr))));
        const tbl2 = abi.read32(0x080756B8);
        const idx3 = abi.read16(proc_ptr +% 0x1C);
        const limit: i32 = @as(i32, abi.read16(tbl2 +% (idx3 << 3) +% 0x4));
        if (new_val >= limit) {
            abi.write16(proc_ptr +% 0x1C, idx3 +% 0x1);
            abi.write16(p44_addr, 0);
        }
    }

    abi.retLr();
}

pub fn uiDlgCreditsGalleryStep102Abi() callconv(.c) void {
    if (!abi.enter(0x08076A78)) return;
    const state = abi.read32(abi.read32(0x08076A98));
    if ((state & 1) != 0) {
        const ptr1 = abi.read32(0x08076A9C);
        abi.write16(ptr1, abi.read16(ptr1) +% 1);
        const ptr2 = abi.read32(0x08076AA0);
        abi.write16(ptr2, abi.read16(ptr2) -% 1);
    }
    abi.retLr();
}

pub fn uiDlgCreditsGalleryStep5Abi() callconv(.c) void {
    if (!abi.enter(0x08072144)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    rt.r[0] = 0;
    rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% 0x34));
    rt.r[2] = abi.read32(0x08072174);
    rt.r[3] = @as(u32, 0xB8) << 7;
    if (!hw.drawDispatchCall(0x08072159)) return;

    const ptr = rt.r[4] +% 0x44;
    const rem = abi.read16(ptr) -% 1;
    abi.write16(ptr, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08072178));
        if (!proc.clearProcSlotCall(0x0807216F)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep16Abi() callconv(.c) void {
    if (!abi.enter(0x08072CC0)) return;
    abi.pushLr();
    const val = abi.read32(rt.r[0] +% 0x30) +% abi.read32(rt.r[0] +% 0x34);
    abi.write32(rt.r[0] +% 0x30, val);
    abi.write16(abi.read32(0x08072CE0), @truncate(val));
    if (val == abi.read32(rt.r[0] +% 0x38)) {
        rt.r[0] = abi.read8(abi.read32(0x08072CE4));
        if (!proc.clearProcSlotCall(0x08072CDD)) return;
    }
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep23Abi() callconv(.c) void {
    if (!abi.enter(0x080732BC)) return;
    abi.pushLr();
    const base = rt.r[0];
    const rem = abi.read16(base +% 0x42) -% 1;
    abi.write16(base +% 0x42, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        const ptr1 = abi.read32(0x080732F8);
        abi.write8(ptr1 +% 1, abi.read8(ptr1 +% 1) & @as(u8, @truncate((0 -% @as(u32, 0x21)))));
        abi.write16(abi.read32(0x080732FC), 0);
        abi.write16(base +% 0x44, 0x10);
        rt.r[0] = abi.read8(abi.read32(0x08073300));
        if (!proc.clearProcSlotCall(0x080732F3)) return;
    }
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep24Abi() callconv(.c) void {
    if (!abi.enter(0x08073304)) return;
    abi.pushLr();
    const ptr = rt.r[0] +% 0x44;
    const rem = abi.read16(ptr) -% 1;
    abi.write16(ptr, rem);
    abi.write16(abi.read32(0x08073328), 0x10 -% rem);
    if (rem == 0) {
        rt.r[0] = abi.read8(abi.read32(0x0807332C));
        if (!proc.clearProcSlotCall(0x08073325)) return;
    }
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep25Abi() callconv(.c) void {
    if (!abi.enter(0x08073330)) return;
    abi.pushLr();
    const ptr = abi.read32(0x08073358);
    abi.write16(ptr, abi.read16(ptr) -% 1);
    if (abi.read16(ptr) == 0) {
        const ptr1 = abi.read32(0x0807335C);
        abi.write8(ptr1, abi.read8(ptr1) & @as(u8, @truncate((0 -% @as(u32, 0x21)))));
        rt.r[0] = abi.read8(abi.read32(0x08073360));
        if (!proc.clearProcSlotCall(0x08073355)) return;
    }
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep30Abi() callconv(.c) void {
    if (!abi.enter(0x080738A0)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    if (!abi.call(hw.fadePaletteChannels, 0x080738A9)) return;
    if (!abi.call(hw.flushShadowPalette, 0x080738AD)) return;
    const ptr = rt.r[4] +% 0x44;
    const rem = abi.read16(ptr) -% 1;
    abi.write16(ptr, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x080738C8));
        if (!proc.clearProcSlotCall(0x080738C3)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep32Abi() callconv(.c) void {
    if (!abi.enter(0x08073B14)) return;
    abi.pushLr();
    const flags = abi.read16(abi.read32(abi.read32(0x08073B30)) +% 4);
    if ((flags & 9) != 0) {
        rt.r[0] = abi.read8(abi.read32(0x08073B34));
        if (!proc.clearProcSlotCall(0x08073B2D)) return;
    }
    abi.popReturnTo(0);
}

fn runCreditsGalleryPanelStep(comptime ret_addr: u32, addr_ptr: u32, delta: i8) void {
    abi.pushLr();
    rt.r[0] = abi.read32(addr_ptr);
    if (!abi.call(battle.fx.linkFxPanelStateReadAbi, ret_addr)) return;
    if (rt.r[0] != 0) {
        const ptr = rt.r[0] +% 0x48;
        const cur: i8 = @bitCast(abi.read8(ptr));
        abi.write8(ptr, @bitCast(cur +% delta));
    }
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep35Abi() callconv(.c) void {
    if (!abi.enter(0x08073C68)) return;
    runCreditsGalleryPanelStep(0x08073C71, 0x08073C84, 1);
}

pub fn uiDlgCreditsGalleryStep36Abi() callconv(.c) void {
    if (!abi.enter(0x08073C88)) return;
    runCreditsGalleryPanelStep(0x08073C91, 0x08073CA4, -1);
}

pub fn uiDlgCreditsGalleryStep37Abi() callconv(.c) void {
    if (!abi.enter(0x08073D80)) return;
    abi.pushLr();
    const base_20 = abi.read32(rt.r[0] +% 0x20);
    var v: i32 = @bitCast(rt.sext16(abi.read16(base_20 +% 0x4E)));
    if (v < 0) v += 3;
    const shifted: i32 = v >> 2;
    if (shifted <= 4) {
        const idx: u32 = @bitCast(shifted);
        abi.write16(abi.read32(0x08073DB4), @truncate(4 -% idx));
        abi.write16(abi.read32(0x08073DB8), @truncate(idx +% 0xC));
        rt.r[0] = abi.read32(0x08073DBC);
        rt.r[1] = 0x7F;
        if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x08073DAF)) return;
    }
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep40Abi() callconv(.c) void {
    if (!abi.enter(0x08073E84)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    if ((abi.read32(abi.read32(0x08073EBC)) & 1) == 0) {
        if (!abi.call(uiDlgCreditsGalleryStep38Abi, 0x08073E99)) return;
        const ptr = rt.r[4] +% 0x44;
        const rem = abi.read16(ptr) -% 1;
        abi.write16(ptr, rem);
        if (rem == 0) {
            abi.write16(ptr, 0x20);
            rt.r[0] = abi.read8(abi.read32(0x08073EC0));
            if (!proc.clearProcSlotCall(0x08073EB5)) return;
        }
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep51Abi() callconv(.c) void {
    if (!abi.enter(0x080745C0)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[5] = rt.r[0];
    rt.r[4] = rt.r[1];
    const tile: u8 = @truncate(rt.r[2]);
    if (tile != 0xFF) {
        const base = abi.read32(0x080745F0);
        const off1 = ((rt.r[4] << 5) +% rt.r[5]) << 1;
        const val1: u16 = @as(u16, tile) +% 1;
        abi.write16(base +% off1, val1);
        const off2 = (((rt.r[4] +% 1) << 5) +% rt.r[5]) << 1;
        abi.write16(base +% off2, val1 +% 0x10);
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep55Abi() callconv(.c) void {
    if (!abi.enter(0x08074980)) return;
    abi.pushLr();
    const ptr = rt.r[0] +% 0x44;
    const rem = abi.read16(ptr) -% 1;
    abi.write16(ptr, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x0807499C));
        if (!proc.clearProcSlotCall(0x08074999)) return;
    }
    abi.popReturnTo(0);
}

fn runCreditsGalleryFadeStep(
    slot_addr_ptr: u32,
    comptime ret_clear: u32,
    comptime ret_fade: u32,
    comptime ret_flush: u32,
) void {
    abi.pushRegs(&.{ 4, 14 });
    const ptr = rt.r[0] +% 0x44;
    const rem = abi.read16(ptr) -% 1;
    abi.write16(ptr, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        rt.r[0] = abi.read8(abi.read32(slot_addr_ptr));
        if (!proc.clearProcSlotCall(ret_clear)) return;
    }
    if ((abi.read16(ptr) & 3) == 0) {
        if (!abi.call(hw.fadePaletteChannels, ret_fade)) return;
        if (!abi.call(hw.flushShadowPalette, ret_flush)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep58Abi() callconv(.c) void {
    if (!abi.enter(0x08074C4C)) return;
    runCreditsGalleryFadeStep(0x08074C80, 0x08074C67, 0x08074C75, 0x08074C79);
}

pub fn uiDlgCreditsGalleryStep59Abi() callconv(.c) void {
    if (!abi.enter(0x08074D40)) return;
    runCreditsGalleryFadeStep(0x08074D74, 0x08074D5B, 0x08074D69, 0x08074D6D);
}

pub fn uiDlgCreditsGalleryStep98Abi() callconv(.c) void {
    if (!abi.enter(0x08076898)) return;
    const state = abi.read8(abi.read32(abi.read32(0x080768B0)) +% 0x34);
    if (state != 0) {
        abi.write32(rt.r[0] +% 0x34, 0);
        abi.write32(rt.r[0] +% 0x38, 2);
    } else {
        abi.write32(rt.r[0] +% 0x34, 0);
        abi.write32(rt.r[0] +% 0x38, 0 -% @as(u32, 2));
    }
    abi.retLr();
}

pub fn uiDlgCreditsGalleryStep3Abi() callconv(.c) void {
    if (!abi.enter(0x080720A8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[5] = rt.r[0];
    rt.r[6] = rt.r[5] +% 0x44;
    const rem_init: i32 = @bitCast(rt.sext16(abi.read16(rt.r[6])));
    const offset = rt.sext16(abi.read16(abi.read32(0x08072124) +% @as(u32, @bitCast(rem_init << 1))));
    const y0 = rt.sext16(abi.read16(rt.r[5] +% 0x34));
    rt.r[4] = abi.read32(0x08072128);
    rt.r[0] = 0;
    rt.r[1] = y0;
    rt.r[2] = rt.r[4];
    rt.r[3] = if (rem_init <= 4) @as(u32, 0xA0) << 7 else @as(u32, 0x80) << 6;
    if (!hw.drawDispatchCall(0x080720DD)) return;

    const base_y = abi.read32(rt.r[5] +% 0x34);
    rt.r[0] = 0;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(base_y -% offset))))));
    rt.r[2] = rt.r[4];
    rt.r[3] = @as(u32, 0x80) << 5;
    if (!hw.drawDispatchCall(0x080720F1)) return;

    rt.r[0] = 0;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(base_y +% offset))))));
    rt.r[2] = rt.r[4];
    rt.r[3] = @as(u32, 0xC0) << 6;
    if (!hw.drawDispatchCall(0x08072105)) return;

    const rem = abi.read16(rt.r[6]) -% 1;
    abi.write16(rt.r[6], rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x0807212C));
        if (!proc.clearProcSlotCall(0x08072119)) return;
        abi.write16(rt.r[6], 0xF);
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep6Abi() callconv(.c) void {
    if (!abi.enter(0x080723E8)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    const ptr0 = abi.read32(0x08072408);
    abi.write16(ptr0, abi.read16(ptr0) -% 1);
    const step: i32 = @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x44)));
    if (step == 0x13) {
        rt.r[0] = abi.read32(0x08072418);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08072415)) return;
    } else if (step == 0x2E) {
        rt.r[0] = abi.read32(0x0807244C);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08072425)) return;
    }
    const p44 = rt.r[4] +% 0x44;
    abi.write16(p44, abi.read16(p44) +% 1);
    const p42 = rt.r[4] +% 0x42;
    const rem = abi.read16(p42) -% 1;
    abi.write16(p42, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08072450));
        if (!proc.clearProcSlotCall(0x08072445)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep10Abi() callconv(.c) void {
    if (!abi.enter(0x080727A0)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    const input_ptr = abi.read32(0x08072800);
    const val_ptr = abi.read32(0x08072804);
    if ((abi.read16(abi.read32(input_ptr)) & 0x20) != 0) {
        abi.write16(val_ptr, abi.read16(val_ptr) +% 4);
    }
    if ((abi.read16(abi.read32(input_ptr)) & 0x10) != 0) {
        abi.write16(val_ptr, abi.read16(val_ptr) -% 4);
    }
    abi.write16(val_ptr, abi.read16(val_ptr) -% 1);
    const p42 = rt.r[4] +% 0x42;
    const rem = abi.read16(p42) -% 1;
    abi.write16(p42, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        var i: i32 = 0xE;
        while (i >= 0) : (i -= 1) {
            rt.r[0] = abi.read32(0x08072808);
            if (!proc.killProcByCallbackCall(0x080727EB)) return;
        }
        rt.r[0] = abi.read8(abi.read32(0x0807280C));
        if (!proc.clearProcSlotCall(0x080727F9)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep11Abi() callconv(.c) void {
    if (!abi.enter(0x08072810)) return;
    abi.pushRegs(&.{ 4, 14 });
    const base = rt.r[0];
    if (abi.read32(base +% 0x38) != 0) {
        const idx: i32 = @bitCast(abi.read32(base +% 0x2C));
        const r4_val: u32 = if (idx > 0x59)
            abi.read32(0x08072864)
        else blk: {
            const p40 = abi.read16(base +% 0x40);
            const adj = if (idx < 0) idx + 0xF else idx;
            break :blk @as(u32, p40) +% (@as(u32, @bitCast(adj >> 4)) << 12);
        };
        const y_base = abi.read32(base +% 0x24) +% (@as(u32, 0x80) << 2);
        const mask = if (idx == 0 or idx == 0x5A) abi.read32(0x08072868) else abi.read32(0x08072898);
        rt.r[0] = y_base & mask;
        rt.r[1] = (abi.read32(base +% 0x28) +% (mask -% 0xFF)) & 0xFF;
        rt.r[2] = if (idx == 0 or idx == 0x5A) abi.read32(0x0807286C) else abi.read32(base +% 0x3C);
        rt.r[3] = @as(u16, @truncate(r4_val));
        if (idx == 0 or idx == 0x5A) {
            if (!hw.drawDispatchCall(0x08072863)) return;
        } else {
            if (!hw.drawDispatchCall(0x08072893)) return;
        }
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

fn runCreditsGallerySpawnLoop(
    proc_ptr: u32,
    table_ptr: u32,
    comptime ret_addr: u32,
    reverse: bool,
) void {
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[0];
    var idx: i32 = if (reverse) 0xE else 0;
    var val6: u32 = if (reverse) @as(u32, 0x8C) << 2 else 0;
    var val5: u32 = 0;
    while (if (reverse) idx >= 0 else idx <= 0xE) {
        rt.r[0] = abi.read32(proc_ptr);
        rt.r[1] = 1;
        if (!proc.spawnProcCall(ret_addr)) return;
        const child = rt.r[0];
        const uidx: u32 = @bitCast(idx);
        abi.write32(child +% 0x24, uidx << 4);
        abi.write32(child +% 0x28, 0);
        abi.write32(child +% 0x2C, 0);
        const off = uidx << 2;
        abi.write32(child +% 0x3C, abi.read32(abi.read32(table_ptr) +% off));
        abi.write16(child +% 0x40, @truncate(val6));
        abi.write8(child +% 0x48, @truncate(uidx));
        abi.write16(child +% 0x44, @truncate(val5));
        val5 +%= 0x14;
        abi.write32(rt.r[7] +% 0x20 +% off, child);
        if (reverse) {
            val6 -%= 0x28;
            idx -= 1;
        } else {
            val6 +%= 0x28;
            idx += 1;
        }
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep12Abi() callconv(.c) void {
    if (!abi.enter(0x0807289C)) return;
    runCreditsGallerySpawnLoop(0x080728EC, 0x080728F0, 0x080728B1, true);
}

pub fn uiDlgCreditsGalleryStep14Abi() callconv(.c) void {
    if (!abi.enter(0x08072A74)) return;
    runCreditsGallerySpawnLoop(0x08072AC4, 0x08072AC8, 0x08072A87, false);
}

pub fn uiDlgCreditsGalleryStep17Abi() callconv(.c) void {
    if (!abi.enter(0x08072E3C)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0] +% 0x42;
    const rem = abi.read16(rt.r[4]) -% 1;
    abi.write16(rt.r[4], rem);
    const srem: i16 = @bitCast(rem);
    if (srem == 0xA) {
        rt.r[0] = abi.read32(0x08072E84);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08072E59)) return;
        rt.r[1] = 0;
        rt.r[2] = 0x10;
        rt.r[3] = 2;
        if (!abi.call(screens.uiConfigFullBlendMaskStore3Abi, 0x08072E63)) return;
    }
    const cur: i16 = @bitCast(abi.read16(rt.r[4]));
    if (cur == 0) {
        if (!abi.call(campaign.briefings.campaignChildProcsTeardownAbi, 0x08072E6F)) return;
    }
    if (@as(i16, @bitCast(abi.read16(rt.r[4]))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08072E88));
        if (!proc.clearProcSlotCall(0x08072E7F)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep19Abi() callconv(.c) void {
    if (!abi.enter(0x08072F6C)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0] +% 0x42;
    const rem = abi.read16(rt.r[4]) -% 1;
    abi.write16(rt.r[4], rem);
    if (@as(i16, @bitCast(rem)) == 0x10) {
        if (!abi.call(campaign.briefings.campaignChildProcsTeardownAbi, 0x08072F85)) return;
        const ptr = abi.read32(0x08072FE0);
        var mask: u8 = abi.read8(ptr +% 1);
        mask &= @truncate(0 -% @as(u32, 2));
        mask &= @truncate(0 -% @as(u32, 3));
        mask &= @truncate(0 -% @as(u32, 5));
        mask &= @truncate(0 -% @as(u32, 9));
        abi.write8(ptr +% 1, mask);
        if (!abi.call(proc.winBoxStyleInitAAbi, 0x08072FA3)) return;
        if (!abi.call(proc.winBoxStyleInitBAbi, 0x08072FA7)) return;
        if (!abi.call(proc.winBoxStyleInitCAbi, 0x08072FAB)) return;
        if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08072FAF)) return;
        if (!hw.markDisplayDirtyCall(0x08072FB3)) return;
        if (!hw.markBgDirtyCall(0x08072FB7)) return;
        if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08072FBB)) return;
        if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08072FBF)) return;
    }
    if (@as(i16, @bitCast(abi.read16(rt.r[4]))) < 0) {
        rt.r[0] = abi.read32(0x08072FE4);
        if (!proc.killProcByCallbackCall(0x08072FCD)) return;
        rt.r[0] = abi.read32(0x08072FE8);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x08072FD3)) return;
        rt.r[0] = abi.read8(abi.read32(0x08072FEC));
        if (!proc.clearProcSlotCall(0x08072FDB)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep22Abi() callconv(.c) void {
    if (!abi.enter(0x08073250)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[5] = rt.r[0];
    const p44 = rt.r[0] +% 0x44;
    const step = abi.read16(p44) +% 1;
    abi.write16(p44, step);
    const off: u32 = @bitCast(@as(i32, @as(i16, @bitCast(step))) << 1);
    const val: u32 = rt.sext16(abi.read16(abi.read32(0x080732A4) +% off));
    abi.write8(abi.read32(0x080732A8), 0);
    abi.write8(abi.read32(0x080732AC), @truncate(0x50 -% val));
    abi.write8(abi.read32(0x080732B0), 0xF0);
    abi.write8(abi.read32(0x080732B4), @truncate(val +% 0x50));
    if (step > 7) {
        abi.write16(rt.r[5] +% 0x42, 3);
        rt.r[0] = abi.read8(abi.read32(0x080732B8));
        if (!proc.clearProcSlotCall(0x0807329D)) return;
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep27Abi() callconv(.c) void {
    if (!abi.enter(0x0807363C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[13] -%= 0x18;
    rt.r[4] = rt.r[0];
    abi.write32(rt.r[13], @as(u32, 0xF0) << 7);
    abi.write32(rt.r[13] +% 4, @as(u32, 0xA0) << 7);
    abi.write16(rt.r[13] +% 8, 0x78);
    abi.write16(rt.r[13] +% 0xA, 0x50);
    rt.r[5] = rt.r[4] +% 0x44;
    const step_scaled: u32 = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(rt.r[5])))) *% 3);
    abi.write16(rt.r[13] +% 0xC, @truncate(abi.read16(rt.r[4] +% 0x24) -% step_scaled));
    abi.write16(rt.r[13] +% 0xE, @truncate(abi.read16(rt.r[4] +% 0x28) -% step_scaled));
    abi.write16(rt.r[13] +% 0x10, 0);
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x080736C4);
    rt.r[2] = 1;
    if (!abi.call(bios.bgAffineSetAbi, 0x08073689)) return;

    abi.write16(rt.r[5], abi.read16(rt.r[5]) -% 1);
    const p42 = rt.r[4] +% 0x42;
    const rem = abi.read16(p42) -% 1;
    abi.write16(p42, rem);
    if (@as(i16, @bitCast(rem)) < 0) {
        const tmp = rt.r[13] +% 0x14;
        abi.write16(tmp, @truncate(abi.read32(0x080736C8)));
        const dma_ptr = abi.read32(0x080736CC);
        abi.write32(dma_ptr, tmp);
        abi.write32(dma_ptr +% 4, abi.read32(0x080736D0));
        abi.write32(dma_ptr +% 8, abi.read32(0x080736D4));
        _ = abi.read32(dma_ptr +% 8);
        rt.r[0] = abi.read8(abi.read32(0x080736D8));
        if (!proc.clearProcSlotCall(0x080736BB)) return;
    }
    rt.r[13] +%= 0x18;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep41Abi() callconv(.c) void {
    if (!abi.enter(0x08073EC4)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    if ((abi.read32(abi.read32(0x08073EFC)) & 1) == 0) {
        if (!abi.call(hw.fadePaletteChannels, 0x08073ED9)) return;
        if (!abi.call(hw.flushShadowPalette, 0x08073EDD)) return;
        const p44 = rt.r[4] +% 0x44;
        const rem = abi.read16(p44) -% 1;
        abi.write16(p44, rem);
        if (rem == 0) {
            rt.r[0] = abi.read8(abi.read32(0x08073F00));
            if (!proc.clearProcSlotCall(0x08073EF5)) return;
        }
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

fn writeCreditsGalleryFadeDma(base_r4: u32, add_ptr: u32) void {
    const dma_ptr = abi.read32(0x08074400);
    abi.write32(dma_ptr, base_r4 +% abi.read32(add_ptr));
    abi.write32(dma_ptr +% 4, abi.read32(0x08074404));
    abi.write32(dma_ptr +% 8, abi.read32(0x08074408));
    _ = abi.read32(dma_ptr +% 8);
}

pub fn uiDlgCreditsGalleryStep47Abi() callconv(.c) void {
    if (!abi.enter(0x08074362)) return;
    rt.r[1] = rt.r[4];
    rt.r[2] = rt.r[2] << 2;
    rt.r[3] = 0;
    if (!abi.call(proc.fadeActiveMaskSetAbi, 0x0807436D)) return;
    writeCreditsGalleryFadeDma(rt.r[4], 0x08074414);

    if (rt.r[5] == (@as(u32, 0xE0) << 2)) {
        const new_r4 = abi.read32(0x0807441C);
        rt.r[0] = abi.read32(0x08074418);
        rt.r[1] = new_r4;
        rt.r[2] = @as(u32, 0x80) << 2;
        rt.r[3] = 0;
        if (!abi.call(proc.fadeActiveMaskSetAbi, 0x08074397)) return;
        writeCreditsGalleryFadeDma(new_r4, 0x08074420);
    }

    if (rt.r[5] == 0x80) {
        const new_r4 = abi.read32(0x08074428);
        rt.r[0] = abi.read32(0x08074424);
        rt.r[1] = new_r4;
        rt.r[2] = @as(u32, 0x80) << 2;
        rt.r[3] = 0;
        if (!abi.call(proc.fadeActiveMaskSetAbi, 0x080743BD)) return;
        writeCreditsGalleryFadeDma(new_r4, 0x0807442C);
    }

    abi.write16(rt.r[7], abi.read16(rt.r[7]) +% 1);
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep52Abi() callconv(.c) void {
    if (!abi.enter(0x080745F4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 0x14;
    rt.r[6] = rt.r[0];
    rt.r[5] = rt.r[1];
    rt.r[4] = @as(u8, @truncate(rt.r[2]));
    rt.r[0] = rt.r[13];
    rt.r[1] = abi.read32(0x08074628);
    rt.r[2] = 0x14;
    if (!abi.call(crt.cMemcpy, 0x0807460B)) return;

    if (rt.r[4] != 0xFF) {
        const dst = abi.read32(0x0807462C) +% (((rt.r[5] << 5) +% rt.r[6]) << 1);
        abi.write16(dst, abi.read16(rt.r[13] +% (rt.r[4] << 1)));
    }
    rt.r[13] +%= 0x14;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep56Abi() callconv(.c) void {
    if (!abi.enter(0x08074BC0)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[4] = rt.r[0];
    rt.r[5] = abi.read32(0x08074C28);
    rt.r[0] = rt.r[5];
    if (!proc.allocProcSlotCall(0x08074BCD)) return;
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) == -1) {
        const cur = abi.read16(rt.r[4] +% 0x1C);
        abi.write16(rt.r[4] +% 0x1C, cur +% 1);
        rt.r[0] = cur;
        if (!abi.call(uiDlgCreditsGalleryStep72Abi, 0x08074BE7)) return;
        rt.r[0] = rt.r[5];
        rt.r[1] = 0x80;
        if (!proc.spawnProcCall(0x08074BEF)) return;
    }

    const ptr = abi.read32(0x08074C2C);
    var mask: u8 = abi.read8(ptr) | 1 | 2;
    mask &= @truncate(0 -% @as(u32, 5));
    mask &= @truncate(0 -% @as(u32, 9));
    mask &= @truncate(0 -% @as(u32, 0x11));
    abi.write8(ptr, mask);

    rt.r[0] = 0;
    rt.r[1] = 0;
    if (!abi.call(uiDlgCreditsGalleryStep50Abi, 0x08074C13)) return;
    rt.r[0] = 1;
    rt.r[1] = 0;
    if (!abi.call(uiDlgCreditsGalleryStep50Abi, 0x08074C1B)) return;
    abi.write8(abi.read32(0x08074C30), 0x88);

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep61Abi() callconv(.c) void {
    if (!abi.enter(0x08074F44)) return;
    abi.pushRegs(&.{ 4, 14 });
    const p42 = rt.r[0] +% 0x42;
    const step = abi.read16(p42) +% 1;
    abi.write16(p42, step);
    rt.r[4] = rt.r[0] +% 0x44;
    const rem = abi.read16(rt.r[4]) -% 1;
    abi.write16(rt.r[4], rem);
    if ((abi.read16(p42) & 1) == 0) {
        if (!abi.call(proc.shadowPaletteFlushAllAbi, 0x08074F69)) return;
    }
    if (@as(i16, @bitCast(abi.read16(rt.r[4]))) < 0) {
        const ptr1 = abi.read32(0x08074F88);
        abi.write8(ptr1 +% 1, abi.read8(ptr1 +% 1) | 0x10);
        rt.r[0] = abi.read8(abi.read32(0x08074F8C));
        if (!proc.clearProcSlotCall(0x08074F83)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep63Abi() callconv(.c) void {
    if (!abi.enter(0x08075098)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[5] = rt.r[0] +% 0x44;
    const idx_off: u32 = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(rt.r[5])))) << 1);
    const dy = rt.sext16(abi.read16(abi.read32(0x080750DC) +% idx_off));
    const y = abi.read32(rt.r[0] +% 0x28) +% dy;
    abi.write32(rt.r[0] +% 0x2C, y);
    rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% 0x24));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(y))))));
    rt.r[2] = abi.read32(0x080750E0);
    rt.r[3] = abi.read16(rt.r[0] +% 0x40);
    rt.r[0] = rt.r[4];
    if (!hw.drawDispatchCall(0x080750C7)) return;

    const rem = abi.read16(rt.r[5]);
    if (rem != 0) {
        abi.write16(rt.r[5], rem -% 1);
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep65Abi() callconv(.c) void {
    if (!abi.enter(0x08075194)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[4] = rt.r[0];
    if (!abi.call(state_mod.init.stateCalcCampaignRankScoreAbi, 0x0807519D)) return;
    rt.r[5] = rt.r[0];
    abi.write32(rt.r[4] +% 0x24, 0xF0);
    abi.write32(rt.r[4] +% 0x28, 0x68);
    abi.write32(rt.r[4] +% 0x3C, abi.read32(0x080751EC));
    const flag = abi.read8(abi.read32(0x080751F0) +% 0x21);
    const tile: u32 = if (flag == 0) @as(u32, 0x84) << 2 else @as(u32, 0x88) << 2;
    abi.write16(rt.r[4] +% 0x40, @truncate(tile));
    abi.write16(rt.r[4] +% 0x44, 0xF);
    rt.r[0] = rt.r[5];
    rt.r[1] = @as(u32, 0x8E) << 4;
    if (!abi.call(dialogs.uiDlgLz77Decompress2Abi, 0x080751D9)) return;

    if (rt.r[5] == 5) {
        rt.r[0] = abi.read32(0x080751F4);
        rt.r[1] = @as(u32, 0x90) << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x080751E9)) return;
    } else {
        rt.r[0] = abi.read32(0x0807520C);
        rt.r[1] = @as(u32, 0x90) << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x08075205)) return;
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep68Abi() callconv(.c) void {
    if (!abi.enter(0x08075304)) return;
    abi.pushLr();
    const base = rt.r[0];
    const flags = abi.read16(abi.read32(abi.read32(0x08075350)) +% 4);
    if ((flags & 0xB) != 0) {
        abi.write16(base +% 0x44, @as(u16, 0x80) << 1);
        rt.r[0] = 0 -% @as(u32, 1);
        if (!abi.call(proc.bgShadowRectClearAbi, 0x08075329)) return;
        rt.r[0] = abi.read8(abi.read32(0x08075354));
        if (!proc.clearProcSlotCall(0x08075331)) return;
        rt.r[0] = abi.read32(0x08075358);
        rt.r[1] = 0x10;
        if (!abi.call(sound.forwardChannelCountAbi, 0x08075339)) return;
    }
    const ptr = abi.read32(0x0807535C);
    abi.write16(ptr, abi.read16(ptr) +% 1);
    rt.r[0] = 0;
    rt.r[1] = @as(u32, 0x80) << 9;
    if (!abi.call(uiDlgCreditsGalleryStep50Abi, 0x0807534B)) return;
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep69Abi() callconv(.c) void {
    if (!abi.enter(0x08075360)) return;
    abi.pushRegs(&.{ 4, 14 });
    const r4_p = rt.r[0] +% 0x44;
    const next = abi.read16(r4_p) -% 1;
    abi.write16(r4_p, next);
    if ((next & 7) == 0) {
        if (!abi.call(proc.shadowPaletteFlushAllAbi, 0x08075379)) return;
    }
    if (@as(i32, @bitCast(rt.sext16(abi.read16(r4_p)))) < 0) {
        var i: u32 = 0;
        while (i < 3) : (i += 1) {
            rt.r[0] = abi.read32(0x080753B8);
            if (!proc.killProcByCallbackCall(0x08075389)) return;
        }
        rt.r[0] = abi.read32(0x080753BC);
        if (!proc.killProcByCallbackCall(0x08075395)) return;
        rt.r[0] = abi.read32(0x080753C0);
        if (!proc.killProcByCallbackCall(0x0807539B)) return;
        rt.r[0] = abi.read32(0x080753C4);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x080753A1)) return;
        if (!abi.call(sound.resetM4aDriverChannelsAbi, 0x080753A5)) return;
        rt.r[0] = 3;
        if (!abi.call(sound.playSongTableEntryAbi, 0x080753AB)) return;
        rt.r[0] = abi.read8(abi.read32(0x080753C8));
        if (!proc.clearProcSlotCall(0x080753B3)) return;
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep74Abi() callconv(.c) void {
    if (!abi.enter(0x08075898)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5_obj = rt.r[0];
    if (!abi.call(math.advanceRngOrZeroAbi, 0x080758A1)) return;
    if ((rt.r[0] & 0xFF) == 1) {
        abi.popRegsSeq(&.{ 4, 5 });
        abi.popReturnTo(0);
        return;
    }

    const r4_p = r5_obj +% 0x42;
    const next = abi.read16(r4_p) -% 1;
    abi.write16(r4_p, next);
    if (@as(i16, @bitCast(next)) < 0) {
        rt.r[0] = abi.read32(0x08075904);
        if (!abi.call(battle.fx.linkFxPanelStateReadAbi, 0x080758BF)) return;
        abi.write16(rt.r[0] +% 0x1C, 0);
        rt.r[0] = abi.read8(abi.read32(0x08075908));
        if (!proc.clearProcSlotCall(0x080758CB)) return;
        if (!abi.call(sound.startWarRoomMusicProcAbi, 0x080758CF)) return;
    }

    if (@as(i32, @bitCast(rt.sext16(abi.read16(r4_p)))) <= @as(i32, @as(u32, 0xFF) << 2)) {
        if ((abi.read16(abi.read32(abi.read32(0x0807590C)) +% 4) & 9) != 0) {
            if (!sound.playSfxCall(0x71, 0x080758EF)) return;
            if (!abi.call(turn.phase_ui.turnClearIrqDmaFlagsAndUpdateAbi, 0x080758F3)) return;
            rt.r[0] = r5_obj;
            rt.r[1] = abi.read32(0x08075910);
            if (!abi.call(battle.fx.linkFxPanelMaskClearAbi, 0x080758FB)) return;
            if (!abi.call(sound.startWarRoomMusicProcAbi, 0x080758FF)) return;
        }
    }

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep76Abi() callconv(.c) void {
    if (!abi.enter(0x0807592C)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    if ((abi.read32(abi.read32(0x08075964)) & 1) == 0) {
        if (!abi.call(hw.fadePaletteChannels, 0x08075941)) return;
        if (!abi.call(hw.flushShadowPalette, 0x08075945)) return;
        const p44 = rt.r[4] +% 0x44;
        const next = abi.read16(p44) -% 1;
        abi.write16(p44, next);
        if (next == 0) {
            if (!abi.call(proc.procCallbackStepPrimaryAbi, 0x08075959)) return;
            if (!abi.call(dialogs.uiDlgAudioCueStep1Abi, 0x0807595D)) return;
        }
    }
    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep77Abi() callconv(.c) void {
    if (!abi.enter(0x08075A3C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r5_obj = rt.r[0];
    const r4_p = r5_obj +% 0x44;
    const cur: i32 = @bitCast(rt.sext16(abi.read16(r4_p)));
    if (cur >= 0) {
        if ((cur & 1) != 0) {
            if (!abi.call(hw.fadePaletteChannels, 0x08075A5B)) return;
            if (!abi.call(hw.flushShadowPalette, 0x08075A5F)) return;
        }
        abi.write16(r4_p, abi.read16(r4_p) -% 1);
    }
    if (abi.read16(r4_p) == 0xA) {
        rt.r[0] = abi.read32(0x08075A88);
        rt.r[1] = 3;
        if (!proc.spawnProcCall(0x08075A77)) return;
        rt.r[0] = abi.read32(0x08075A8C);
        rt.r[1] = 2;
        if (!proc.spawnProcCall(0x08075A7F)) return;
    }
    if (!abi.call(hw.drawFixedPosObj388CAbi, 0x08075A83)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep78Abi() callconv(.c) void {
    if (!abi.enter(0x08075ACC)) return;
    abi.pushLr();
    if (!abi.call(screens.uiCheckProc3D4ECActiveAbi, 0x08075AD3)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = 0x37;
        rt.r[1] = 0x2C;
        rt.r[2] = abi.read32(0x08075B08);
        rt.r[3] = @as(u32, 0x80) << 2;
        if (!hw.drawDispatchCall(0x08075AE7)) return;

        rt.r[0] = 0x8;
        rt.r[1] = 0x8;
        rt.r[2] = abi.read32(0x08075B0C);
        rt.r[3] = @as(u32, 0x90) << 5;
        if (!hw.drawDispatchCall(0x08075AF5)) return;

        rt.r[0] = 0x8;
        rt.r[1] = 0x8;
        rt.r[2] = abi.read32(0x08075B10);
        rt.r[3] = @as(u32, 0xC8) << 6;
        if (!hw.drawDispatchCall(0x08075B03)) return;
    }
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep80Abi() callconv(.c) void {
    if (!abi.enter(0x08075C8C)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];

    const r2_v = abi.read32(rt.r[4] +% 0x34) +% abi.read32(rt.r[4] +% 0x38);
    abi.write32(rt.r[4] +% 0x34, r2_v);
    const r0_30 = abi.read32(rt.r[4] +% 0x30) +% r2_v;
    abi.write32(rt.r[4] +% 0x30, r0_30);
    if (@as(i32, @bitCast(r0_30)) > @as(i32, @bitCast(abi.read32(0x08075CF8)))) {
        abi.write32(rt.r[4] +% 0x30, @as(u32, 0x80) << 4);
        rt.r[0] = 0 -% r2_v;
        rt.r[1] = 6;
        if (!math.divSigned32Call(0x08075CB3)) return;
        abi.write32(rt.r[4] +% 0x34, rt.r[0]);
    }

    const r0_x: u32 = @bitCast(@as(i32, @bitCast(abi.read32(rt.r[4] +% 0x30))) >> 8);
    rt.r[0] = (r0_x +% (@as(u32, 0x80) << 2)) & abi.read32(0x08075CFC);
    rt.r[1] = (abi.read32(rt.r[4] +% 0x28) +% (@as(u32, 0x80) << 1)) & 0xFF;
    rt.r[2] = abi.read32(0x08075D00);
    rt.r[3] = @as(u32, 0xC8) << 6;
    if (!hw.drawDispatchCall(0x08075CDB)) return;

    const p44 = rt.r[4] +% 0x44;
    const next44 = abi.read16(p44) -% 1;
    abi.write16(p44, next44);
    if (@as(i16, @bitCast(next44)) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08075D04));
        if (!proc.clearProcSlotCall(0x08075CF3)) return;
    }

    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep81Abi() callconv(.c) void {
    if (!abi.enter(0x08075D08)) return;
    abi.pushLr();
    const r2_obj = rt.r[0];

    if ((abi.read32(abi.read32(0x08075D54)) & 1) != 0) {
        abi.write32(r2_obj +% 0x28, abi.read32(r2_obj +% 0x28) -% 1);
    }
    if (@as(i32, @bitCast(abi.read32(r2_obj +% 0x28))) <= 7) {
        abi.write32(r2_obj +% 0x28, 8);
    }

    const r0_x: u32 = @bitCast(@as(i32, @bitCast(abi.read32(r2_obj +% 0x30))) >> 8);
    rt.r[0] = (r0_x +% (@as(u32, 0x80) << 2)) & abi.read32(0x08075D58);
    rt.r[1] = (abi.read32(r2_obj +% 0x28) +% (@as(u32, 0x80) << 1)) & 0xFF;
    rt.r[2] = abi.read32(0x08075D5C);
    rt.r[3] = @as(u32, 0xC8) << 6;
    if (!hw.drawDispatchCall(0x08075D4F)) return;

    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep83Abi() callconv(.c) void {
    if (!abi.enter(0x08075E34)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[5] = rt.r[0];

    if ((abi.read32(abi.read32(0x08075EA0)) & 1) != 0) {
        abi.write32(rt.r[5] +% 0x28, abi.read32(rt.r[5] +% 0x28) -% 1);
    }
    if (@as(i32, @bitCast(abi.read32(rt.r[5] +% 0x28))) <= 7) {
        abi.write32(rt.r[5] +% 0x28, 8);
        rt.r[0] = abi.read8(abi.read32(0x08075EA4));
        if (!proc.clearProcSlotCall(0x08075E5D)) return;
    }

    const r4_x: u32 = @bitCast(@as(i32, @bitCast(abi.read32(rt.r[5] +% 0x30))) >> 8);
    const r7_y = abi.read32(rt.r[5] +% 0x28);
    const r6_mask = abi.read32(0x08075EA8);

    rt.r[0] = (r4_x +% (@as(u32, 0x80) << 2)) & r6_mask;
    rt.r[1] = (r7_y +% (r6_mask -% 0xFF)) & 0xFF;
    rt.r[2] = abi.read32(0x08075EAC);
    rt.r[3] = @as(u32, 0x90) << 5;
    if (!hw.drawDispatchCall(0x08075E81)) return;

    rt.r[0] = (r4_x +% abi.read32(0x08075EB0)) & r6_mask;
    rt.r[1] = (r7_y +% (@as(u32, 0x95) << 1)) & 0xFF;
    rt.r[2] = abi.read32(0x08075EB4);
    rt.r[3] = @as(u32, 0x80) << 2;
    if (!hw.drawDispatchCall(0x08075E9B)) return;

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

fn runCreditsGalleryShakeStep(
    p7: u32,
    p6: u32,
    p_x: u32,
    p_y: u32,
    p_tbl: u32,
    p_cb: u32,
    comptime lr: u32,
    comptime add_tbl: bool,
) void {
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    var r4_x = rt.r[0];
    var r5_y = rt.r[1];
    const r7_ptr = abi.read32(p7);
    const r6_ptr = abi.read32(p6);
    const r2_v = abi.read32(r6_ptr);
    if (abi.read32(r7_ptr) == r2_v -% 1) {
        const cur_x: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(p_x))));
        const sx = cur_x +% @as(i32, @bitCast(r4_x));
        r4_x = @bitCast(@divTrunc(sx, 2));
        const cur_y: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(p_y))));
        const sy = cur_y +% @as(i32, @bitCast(r5_y));
        r5_y = @bitCast(@divTrunc(sy, 2));
    }

    const tbl_off = (r2_v >> 3) & 3;
    const tbl_v = abi.read8(abi.read32(p_tbl) +% tbl_off);
    rt.r[0] = @bitCast(@as(i32, @bitCast(rt.asrConst(r4_x << 16, 16))));
    const y_raw = if (add_tbl) r5_y +% tbl_v else r5_y -% tbl_v;
    rt.r[1] = @bitCast(@as(i32, @bitCast(rt.asrConst(y_raw << 16, 16))));
    rt.r[2] = abi.read32(p_cb);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(lr)) return;

    abi.write32(r7_ptr, abi.read32(r6_ptr));
    abi.write16(abi.read32(p_x), @truncate(r4_x));
    abi.write16(abi.read32(p_y), @truncate(r5_y));
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep85Abi() callconv(.c) void {
    if (!abi.enter(0x08075F84)) return;
    runCreditsGalleryShakeStep(0x08075FE4, 0x08075FE8, 0x08075FEC, 0x08075FF0, 0x08075FF4, 0x08075FF8, 0x08075FD3, false);
}

pub fn uiDlgCreditsGalleryStep86Abi() callconv(.c) void {
    if (!abi.enter(0x08075FFC)) return;
    runCreditsGalleryShakeStep(0x0807605C, 0x08076060, 0x08076064, 0x08076068, 0x0807606C, 0x08076070, 0x0807604B, true);
}

pub fn uiDlgCreditsGalleryStep87Abi() callconv(.c) void {
    if (!abi.enter(0x08076138)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[4] = rt.r[0];
    rt.r[1] = abi.read32(rt.r[4] +% 0x4C);
    if (!abi.call(math.callViaR1, 0x08076143)) return;

    const r5_off: u32 = @as(u32, 0x80) << 2;
    const r6_mask = abi.read32(0x0807618C);
    rt.r[0] = (r5_off +% abi.read16(rt.r[4] +% 0x28)) & r6_mask;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(rt.r[4] +% 0x2A) -% 8))));
    rt.r[2] = abi.read32(0x08076190);
    rt.r[3] = abi.read16(rt.r[4] +% 0x3E);
    if (!hw.drawDispatchCall(0x08076163)) return;

    const flag46 = abi.read8(rt.r[4] +% 0x46) != 0;
    rt.r[0] = (r5_off +% abi.read16(rt.r[4] +% 0x28)) & r6_mask;
    rt.r[1] = (abi.read16(rt.r[4] +% 0x2A) +% (@as(u32, 0x80) << 1)) & 0xFF;
    rt.r[2] = abi.read32(if (flag46) 0x080761BC else 0x08076194);
    rt.r[3] = abi.read16(rt.r[4] +% 0x40);
    if (flag46) {
        if (!hw.drawDispatchCall(0x080761B7)) return;
    } else {
        if (!hw.drawDispatchCall(0x0807618B)) return;
    }

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep88Abi() callconv(.c) void {
    if (!abi.enter(0x080761D4)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];

    const r1_24 = abi.read16(rt.r[4] +% 0x24);
    if (@as(i32, @bitCast(rt.sext16(r1_24))) != 0) {
        abi.write16(rt.r[4] +% 0x24, r1_24 -% 1);
    } else {
        const s = abi.read32(rt.r[4] +% 0x30) +% abi.read32(rt.r[4] +% 0x34);
        abi.write32(rt.r[4] +% 0x30, s);
        abi.write16(rt.r[4] +% 0x28, abi.read16(rt.r[4] +% 0x28) +% @as(u16, @truncate(s)));
    }

    rt.r[0] = rt.r[4];
    if (!abi.call(uiDlgCreditsGalleryStep87Abi, 0x080761FD)) return;

    if (@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x28)))) > 0xF0) {
        const p2d = abi.read32(abi.read32(0x08076220)) +% 0x2D;
        abi.write8(p2d, abi.read8(p2d) -% 1);
        rt.r[0] = abi.read8(abi.read32(0x08076224));
        if (!proc.clearProcSlotCall(0x08076219)) return;
    }

    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep89Abi() callconv(.c) void {
    if (!abi.enter(0x08076240)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];

    const r1_24 = abi.read16(rt.r[4] +% 0x24);
    if (@as(i32, @bitCast(rt.sext16(r1_24))) != 0) {
        abi.write16(rt.r[4] +% 0x24, r1_24 -% 1);
        abi.popRegsSeq(&.{ 4 });
        abi.popReturnTo(0);
        return;
    }

    const r2_26: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x26)))));
    const tbl_v = abi.read16((r2_26 << 1) +% abi.read32(0x08076294));
    abi.write16(rt.r[4] +% 0x28, abi.read16(rt.r[4] +% 0x2C) +% tbl_v);
    rt.r[0] = rt.r[4];
    if (!abi.call(uiDlgCreditsGalleryStep87Abi, 0x0807626D)) return;

    const next26 = abi.read16(rt.r[4] +% 0x26) -% 1;
    abi.write16(rt.r[4] +% 0x26, next26);
    if (@as(i16, @bitCast(next26)) < 0) {
        const p2d = abi.read32(abi.read32(0x08076298)) +% 0x2D;
        abi.write8(p2d, abi.read8(p2d) -% 1);
        rt.r[0] = abi.read8(abi.read32(0x0807629C));
        if (!proc.clearProcSlotCall(0x0807628D)) return;
    }

    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep91Abi() callconv(.c) void {
    if (!abi.enter(0x08076384)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const r4_p = abi.read32(0x080763D8);
    rt.r[0] = r4_p;
    if (!proc.allocProcSlotCall(0x0807638F)) return;
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) == -1) {
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        abi.popReturnTo(0);
        return;
    }

    const r7_ptr = abi.read32(0x080763DC);
    var r3_i: u32 = 0;
    while (r3_i <= 6) : (r3_i += 1) {
        const r1_st = abi.read32(r7_ptr);
        const r2_item = abi.read32(r1_st +% 0x58 +% (r3_i << 2));
        abi.write8(r1_st +% 0x88 +% r3_i, abi.read8(r2_item +% 0x48));
        abi.write16(r2_item +% 0x24, @truncate(6 -% r3_i));
        abi.write32(r2_item +% 0x34, 5);
        abi.write32(r2_item +% 0x30, 0);
    }

    rt.r[0] = r4_p;
    if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x080763D3)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep93Abi() callconv(.c) void {
    if (!abi.enter(0x080765B8)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];

    const r1_24 = abi.read16(rt.r[4] +% 0x24);
    if (@as(i32, @bitCast(rt.sext16(r1_24))) != 0) {
        abi.write16(rt.r[4] +% 0x24, r1_24 -% 1);
    } else {
        const s = abi.read32(rt.r[4] +% 0x30) +% abi.read32(rt.r[4] +% 0x34);
        abi.write32(rt.r[4] +% 0x30, s);
        abi.write16(rt.r[4] +% 0x28, abi.read16(rt.r[4] +% 0x28) +% @as(u16, @truncate(s)));
    }

    rt.r[0] = rt.r[4];
    if (!abi.call(dialogs.uiDlgTextPanelDraw10Abi, 0x080765E1)) return;

    if (@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x28)))) < 0) {
        const p2d = abi.read32(abi.read32(0x08076604)) +% 0x2D;
        abi.write8(p2d, abi.read8(p2d) -% 1);
        rt.r[0] = abi.read8(abi.read32(0x08076608));
        if (!proc.clearProcSlotCall(0x080765FD)) return;
    }

    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep94Abi() callconv(.c) void {
    if (!abi.enter(0x08076628)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];

    const r1_24 = abi.read16(rt.r[4] +% 0x24);
    if (@as(i32, @bitCast(rt.sext16(r1_24))) != 0) {
        abi.write16(rt.r[4] +% 0x24, r1_24 -% 1);
        abi.popRegsSeq(&.{ 4 });
        abi.popReturnTo(0);
        return;
    }

    const r2_26: u32 = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(rt.r[4] +% 0x26)))));
    const tbl_val = abi.read16((r2_26 << 1) +% abi.read32(0x0807667C));
    abi.write16(rt.r[4] +% 0x28, abi.read16(rt.r[4] +% 0x2C) -% tbl_val);
    rt.r[0] = rt.r[4];
    if (!abi.call(dialogs.uiDlgTextPanelDraw10Abi, 0x08076655)) return;

    const next26 = abi.read16(rt.r[4] +% 0x26) -% 1;
    abi.write16(rt.r[4] +% 0x26, next26);
    if (@as(i16, @bitCast(next26)) < 0) {
        const p2d = abi.read32(abi.read32(0x08076680)) +% 0x2D;
        abi.write8(p2d, abi.read8(p2d) -% 1);
        rt.r[0] = abi.read8(abi.read32(0x08076684));
        if (!proc.clearProcSlotCall(0x08076675)) return;
    }

    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep96Abi() callconv(.c) void {
    if (!abi.enter(0x08076778)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const r4_p = abi.read32(0x080767D8);
    rt.r[0] = r4_p;
    if (!proc.allocProcSlotCall(0x08076783)) return;
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) == -1) {
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        abi.popReturnTo(0);
        return;
    }

    const st_ptr = abi.read32(0x080767DC);
    const st0 = abi.read32(st_ptr);
    const cnt = @as(i32, abi.read8(st0 +% 0x8));
    var r3_i: i32 = 0;
    while (r3_i < cnt) : (r3_i += 1) {
        const st = abi.read32(st_ptr);
        const item = abi.read32(st +% 0x38 +% (@as(u32, @bitCast(r3_i)) << 2));
        var v: i32 = @bitCast(rt.sext16(abi.read16(item +% 0x28)));
        if (v < 0) v += 0x1F;
        abi.write16(item +% 0x24, @truncate(@as(u32, @bitCast(v >> 5))));
        abi.write32(item +% 0x34, @bitCast(@as(i32, -5)));
        abi.write32(item +% 0x30, 0);
    }

    rt.r[0] = r4_p;
    if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x080767D3)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep99Abi() callconv(.c) void {
    if (!abi.enter(0x080768C0)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];

    const r1_34 = abi.read32(rt.r[4] +% 0x34) +% abi.read32(rt.r[4] +% 0x38);
    abi.write32(rt.r[4] +% 0x34, r1_34);
    const r0_24 = abi.read32(rt.r[4] +% 0x24) +% r1_34;
    abi.write32(rt.r[4] +% 0x24, r0_24);

    const r2_mask = abi.read32(0x0807690C);
    rt.r[0] = (r0_24 +% (@as(u32, 0x80) << 2)) & r2_mask;
    rt.r[1] = (abi.read32(rt.r[4] +% 0x28) +% (r2_mask -% 0xFF)) & 0xFF;
    rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x080768F1)) return;

    if (abi.read32(rt.r[4] +% 0x24) +% 0x30 > (@as(u32, 0x90) << 1)) {
        rt.r[0] = abi.read8(abi.read32(0x08076910));
        if (!proc.clearProcSlotCall(0x08076905)) return;
    }

    abi.popRegsSeq(&.{ 4 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep100Abi() callconv(.c) void {
    if (!abi.enter(0x08076944)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const r4_p = abi.read32(0x080769A4);
    abi.write8(abi.read32(r4_p) +% 0x2C, abi.read8(abi.read32(0x080769A8)));
    rt.r[0] = abi.read32(r4_p);
    if (!abi.call(campaign.world_map.campaignResolveCoAndMapMetaAbi, 0x08076959)) return;
    if (!abi.call(uiDlgCreditsGalleryStep101Abi, 0x0807695D)) return;

    const r1_p = abi.read32(0x080769A4);
    abi.write8(abi.read32(r1_p) +% 0x34, 0);
    abi.write8(abi.read32(r1_p) +% 0x37, 0);
    abi.write8(abi.read32(r1_p) +% 0x36, 0xFF);
    abi.write8(abi.read32(r1_p) +% 0x2D, 0);

    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn uiDlgCreditsGalleryStep103Abi() callconv(.c) void {
    if (!abi.enter(0x08076D2C)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    var r4_sel: u32 = @bitCast(rt.sext8(abi.read8(abi.read32(abi.read32(0x08076D8C)) +% 0x36)));
    const r6_p = abi.read32(0x08076D90);

    if ((abi.read16(abi.read32(r6_p) +% 0x2) & 0x20) != 0) {
        if (!sound.playSfxCall(0x64, 0x08076D51)) return;
        while (true) {
            r4_sel = (r4_sel -% 1) & 7;
            if (abi.read8(r4_sel) != 0) break;
        }
    }
    if ((abi.read16(abi.read32(r6_p) +% 0x2) & 0x10) != 0) {
        if (!sound.playSfxCall(0x64, 0x08076D71)) return;
        while (true) {
            r4_sel = (r4_sel +% 1) & 7;
            if (abi.read8(r4_sel) != 0) break;
        }
    }

    abi.write8(abi.read32(abi.read32(0x08076D8C)) +% 0x36, @truncate(r4_sel));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturnTo(0);
}
