//! Lifted text/font renderer (`0x0806E000..0x08071FFF`).

const std = @import("../std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const crt = @import("../crt.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const link = @import("../link.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const save_flash = @import("../save_flash.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");
const hud = @import("hud.zig");
const screens = @import("screens.zig");
const dialogs = @import("dialogs.zig");
const menus = @import("menus.zig");
const shared = @import("shared.zig");
const clusters = @import("../clusters.zig");











pub fn textCreditsScrollStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08070500)) return;
    abi.fetches(3);
    abi.setRegNz(&rt.r[7], rt.r[7] << 7);
    runCreditsScrollTailBody(0);
}

pub fn textCreditsScrollStepBAbi() callconv(.c) void {
    if (!abi.enter(0x08070502)) return;
    runCreditsScrollTailBody(0);
}

pub fn textCreditsScrollStepCAbi() callconv(.c) void {
    if (!abi.enter(0x08070504)) return;
    runCreditsScrollTailBody(1);
}

pub fn textCreditsScrollStepDAbi() callconv(.c) void {
    if (!abi.enter(0x08070506)) return;
    runCreditsScrollStepBody();
}

pub fn textWinOverlayStepAAbi() callconv(.c) void {
    if (!abi.enter(0x080700EE)) return;
    runWinOverlayStepBody(0);
}

pub fn textWinOverlayStepBAbi() callconv(.c) void {
    if (!abi.enter(0x080700FA)) return;
    runWinOverlayStepBody(1);
}

pub fn textNegateStateFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x08070B0C)) return;
    abi.fetches(36);
    abi.setRegNz(&rt.r[1], 0x8);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], 0x2);
    abi.negNzcv(0, rt.r[0]);
    rt.r[1] = abi.read8(rt.r[2] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x3);
    abi.negNzcv(1, rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
    rt.r[2] = abi.read32(0x08070B54);
    abi.setRegNz(&rt.r[0], 0x20);
    rt.r[1] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
    rt.r[1] = abi.read32(0x08070B58);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
    rt.r[4] = abi.popReg();
    abi.popReturnTo(0);
}

pub fn textScrollNoopAAbi() callconv(.c) void {
    if (!abi.enter(0x080703FE)) return;
    runScrollBoundsTailBody(1);
}

pub fn textScrollNoopBAbi() callconv(.c) void {
    if (!abi.enter(0x08070400)) return;
    runScrollBoundsTailBody(2);
}

pub fn textScrollNoopCAbi() callconv(.c) void {
    if (!abi.enter(0x08070402)) return;
    runScrollBoundsTailBody(3);
}

pub fn textScrollNoopDAbi() callconv(.c) void {
    if (!abi.enter(0x08070404)) return;
    runScrollBoundsTailBody(4);
}

pub fn textScrollStepResetAAbi() callconv(.c) void {
    if (!abi.enter(0x08070300)) return;
    runWindowShadowClearBody(1);
}

pub fn textScrollStepResetBAbi() callconv(.c) void {
    if (!abi.enter(0x08070302)) return;
    runWindowShadowClearBody(2);
}

pub fn textScrollStepNoopAbi() callconv(.c) void {
    if (!abi.enter(0x0806EE0A)) return;
    enterCreditsRollSetupBody(34);
}

fn runUploadCoPortraitTags(
    comptime ui_ret: u32,
    pool_ctx: u32,
    pool_proc: u32,
    comptime spawn_ret: u32,
    comptime div_ret: u32,
    pool_tag: u32,
    comptime dma_ret: u32,
    comptime mask_ret: u32,
    comptime pal_ret: u32,
    slot_38_val: u16,
    comptime bind_extra: bool,
) void {
    const saved_lr = rt.r[14];
    rt.r[0] = 0x8;
    rt.r[1] = 0x1E0;
    rt.r[2] = 0xF;
    if (!abi.call(ui.screens.uiSpawnProc6A8E0WithArgsAbi, ui_ret)) return;

    const count: i32 = abi.read8(abi.read32(abi.read32(pool_ctx)) +% 0x8);
    var idx: i32 = 0;
    while (idx < count) : (idx += 1) {
        const u_idx: u32 = @bitCast(idx);
        rt.r[0] = abi.read32(pool_proc);
        rt.r[1] = 0x3;
        if (!proc.spawnProcCall(spawn_ret)) return;
        const slot = rt.r[0];
        abi.write16(slot +% 0x1C, @truncate(u_idx));
        const ctx = abi.read32(abi.read32(pool_ctx));
        abi.write32(ctx +% 0x38 +% (u_idx << 2), slot);
        abi.write8(slot +% 0x46, 0);

        rt.r[0] = u_idx;
        if (!abi.call(textDivHelperAbi, div_ret)) return;
        abi.write16(slot +% 0x28, @truncate(rt.r[0]));
        abi.write16(slot +% 0x38, slot_38_val);
        abi.write16(slot +% 0x24, @truncate(u_idx << 1));
        abi.write16(slot +% 0x44, @truncate((u_idx << 4) +% 0x190 +% (u_idx << 12)));
        abi.write16(slot +% 0x3E, @truncate((u_idx << 2) +% abi.read32(pool_tag)));

        const ctx2 = abi.read32(abi.read32(pool_ctx));
        const co_id = abi.read8(abi.read32(ctx2 +% 0x18) +% abi.read8(ctx2 +% 0x1C +% u_idx));

        rt.r[0] = co_id;
        rt.r[1] = 0x1D0 +% (u_idx << 2);
        if (!abi.call(battle.fx.linkFxPushOamAffineAndDmaAbi, dma_ret)) return;

        rt.r[0] = co_id;
        rt.r[1] = 0x190 +% (u_idx << 4);
        if (!abi.call(co.coTagTilesMaskedUploadAbi, mask_ret)) return;

        rt.r[0] = co_id;
        rt.r[1] = u_idx;
        if (!abi.call(co.coObjPaletteBankUploadAbi, pal_ret)) return;

        if (bind_extra) {
            rt.r[0] = abi.read32(0x0806E674);
            rt.r[1] = 0x3;
            if (!proc.spawnProcCall(0x0806E637)) return;
            const slot2 = rt.r[0];
            rt.r[0] = u_idx;
            if (!abi.call(textDivHelperAbi, 0x0806E63F)) return;
            rt.r[1] = rt.r[0] +% 0x8;
            rt.r[0] = slot2;
            rt.r[2] = u_idx;
            rt.r[3] = u_idx << 1;
            if (!abi.call(ui.screens.uiBindActivePanelSlot4EAbi, 0x0806E64D)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn textUploadCoPortraitTagsAAbi() callconv(.c) void {
    if (!abi.enter(0x0806E4B8)) return;
    runUploadCoPortraitTags(
        0x0806E4CF,
        0x0806E57C,
        0x0806E580,
        0x0806E4F3,
        0x0806E511,
        0x0806E584,
        0x0806E54D,
        0x0806E555,
        0x0806E55D,
        0x40,
        false,
    );
}

pub fn textUploadCoPortraitTagsBAbi() callconv(.c) void {
    if (!abi.enter(0x0806E588)) return;
    runUploadCoPortraitTags(
        0x0806E59F,
        0x0806E668,
        0x0806E66C,
        0x0806E5B9,
        0x0806E5D7,
        0x0806E670,
        0x0806E61B,
        0x0806E627,
        0x0806E62F,
        0,
        true,
    );
}

pub fn textUploadCoPortraitTagsCAbi() callconv(.c) void {
    if (!abi.enter(0x0806E678)) return;
    runUploadCoPortraitTags(
        0x0806E68F,
        0x0806E73C,
        0x0806E740,
        0x0806E6B1,
        0x0806E6CF,
        0x0806E744,
        0x0806E70B,
        0x0806E713,
        0x0806E71B,
        0,
        false,
    );
}

pub fn textDrawDispatchPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0806E7F8)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const ctx_ptr_addr = abi.read32(0x0806E814);
    const mode = abi.read8(abi.read32(ctx_ptr_addr) +% 0x34);
    const timer_ptr = proc_ptr +% 0x44;
    if (abi.read32(proc_ptr +% 0x2C) != mode) {
        abi.write32(proc_ptr +% 0x3C, if (mode == 0) abi.read32(0x0806E818) else abi.read32(0x0806E848));
        abi.write16(timer_ptr, 0xE);
    }
    const mode_now = abi.read8(abi.read32(ctx_ptr_addr) +% 0x34);
    const step: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    const step_off: u32 = @bitCast(step << 1);
    const x: i32 = if (mode_now == 0)
        @bitCast(rt.sext16(abi.read16(abi.read32(0x0806E84C) +% step_off)))
    else
        @as(i32, 0xC0) -% @as(i32, @bitCast(rt.sext16(abi.read16(abi.read32(0x0806E8A8) +% step_off))));
    abi.write32(proc_ptr +% 0x24, @bitCast(x));

    var rem: i32 = @as(i32, 0xC0) -% x;
    if (rem < 0) rem +%= 0xF;
    const y: i32 = (rem >> 4) +% 0x14;
    abi.write32(proc_ptr +% 0x28, @bitCast(y));

    rt.r[0] = rt.sext16(@truncate(@as(u32, @bitCast(x))));
    rt.r[1] = rt.sext16(@truncate(@as(u32, @bitCast(y))));
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x0806E88B)) return;

    abi.write32(proc_ptr +% 0x2C, abi.read8(abi.read32(abi.read32(0x0806E8AC)) +% 0x34));
    const cur: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    if (cur != 0) {
        abi.write16(timer_ptr, @truncate(@as(u32, @bitCast(cur -% 1))));
    }
    rt.recompReturn(saved_lr);
}

pub fn textResolveCoMetaLinkSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0806E994)) return;
    const saved_lr = rt.r[14];
    const ctx_ptr_addr = abi.read32(0x0806E9C8);
    const ctx0 = abi.read32(ctx_ptr_addr);
    abi.write8(ctx0 +% 0x26, 0);
    abi.write8(ctx0 +% 0x2C, abi.read8(abi.read32(0x0806E9CC)));
    const flag = abi.read8(abi.read32(0x0806E9D0) +% 0x32);
    abi.write8(ctx0 +% 0x24, flag);
    if (flag == 0) {
        rt.r[0] = @as(u32, 0) -% 1;
    } else {
        if (!abi.call(state.link.getLocalLinkPlayerSlot, 0x0806E9C7)) return;
    }
    abi.write8(abi.read32(ctx_ptr_addr) +% 0x25, @truncate(rt.r[0]));

    const ctx_pool2 = abi.read32(0x0806E9F0);
    rt.r[0] = abi.read32(ctx_pool2);
    if (!abi.call(campaign.world_map.campaignResolveCoAndMapMetaAbi, 0x0806E9E9)) return;
    if (!abi.call(textDivModCoordsCalcAbi, 0x0806E9ED)) return;

    const count: i32 = abi.read8(abi.read32(ctx_pool2) +% 0x8);
    var i: i32 = 0;
    while (i < count) : (i += 1) {
        const ui32: u32 = @bitCast(i);
        const ctx = abi.read32(ctx_pool2);
        const co_id = abi.read8(abi.read32(ctx +% 0x18) +% abi.read8(ctx +% 0x1C +% ui32));
        abi.write8(ctx +% 0x20 +% ui32, co_id);
        abi.write8(ctx +% 0x9 +% ui32, if (i == 0) 1 else 2);
        if (abi.read8(ctx +% 0x24) == 1) {
            abi.write8(ctx +% 0x9 +% ui32, 1);
        }
    }

    const ctx_final = abi.read32(abi.read32(0x0806EA5C));
    abi.write8(ctx_final +% 0x34, 0);
    abi.write8(ctx_final +% 0x37, 0);
    abi.write8(ctx_final +% 0x36, 0);
    abi.write8(ctx_final +% 0x2D, 0);
    rt.recompReturn(saved_lr);
}

pub fn textDivModCoordsCalcAbi() callconv(.c) void {
    if (!abi.enter(0x0806EA60)) return;
    const saved_lr = rt.r[14];
    const ptr_addr = abi.read32(0x0806EA70);
    const s0 = abi.read32(ptr_addr);
    if (abi.read8(s0 +% 0x0) > 1) while (true) {};
    if (abi.read8(s0 +% 0x1) > 1) while (true) {};
    if (abi.read8(s0 +% 0x6) > 3) while (true) {};
    if (abi.read8(s0 +% 0x3) > 0x63) while (true) {};

    rt.r[0] = rt.sext16(abi.read16(s0 +% 0x4));
    rt.r[1] = 0xFA << 1;
    if (!math.modSigned32Call(0x0806EAA1)) return;
    if (@as(u16, @truncate(rt.r[0])) != 0) while (true) {};

    const s1 = abi.read32(ptr_addr);
    if (abi.read8(s1 +% 0x15) > abi.read8(s1 +% 0x16)) while (true) {};

    abi.write8(s1 +% 0x16, @truncate(abi.read8(s1 +% 0x16) -% 1));
    abi.write8(s1 +% 0x88, if (abi.read8(s1 +% 0x0) == 0) 1 else 0);
    abi.write8(s1 +% 0x89, abi.read8(s1 +% 0x6));

    rt.r[0] = rt.sext16(abi.read16(s1 +% 0x4));
    rt.r[1] = 0xFA << 1;
    if (!math.divSigned32Call(0x0806EAE5)) return;
    abi.write8(s1 +% 0x8A, @truncate(rt.r[0] -% 2));

    const s2 = abi.read32(ptr_addr);
    const f3 = abi.read8(s2 +% 0x3);
    abi.write8(s2 +% 0x8B, if (f3 == 0) 0 else f3 -% 4);

    const f7 = abi.read8(s2 +% 0x7);
    abi.write8(s2 +% 0x8C, if (f7 == 0) 0 else @truncate((f7 +% 1) -% abi.read8(s2 +% 0x15)));
    abi.write8(s2 +% 0x8D, if (abi.read8(s2 +% 0x1) == 0) 1 else 0);
    abi.write8(s2 +% 0x8E, abi.read8(s2 +% 0x2));
    rt.recompReturn(saved_lr);
}

pub fn textWindowStateHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806EB34)) return;
    const ptr_addr = abi.read32(0x0806EB98);
    const s = abi.read32(ptr_addr);
    abi.write8(s +% 0x0, if (abi.read8(s +% 0x88) == 0) 1 else 0);
    abi.write8(s +% 0x6, abi.read8(s +% 0x89));
    abi.write16(s +% 0x4, @truncate((@as(u32, abi.read8(s +% 0x8A)) +% 2) *% 500));
    abi.write8(s +% 0x1, if (abi.read8(s +% 0x8D) == 0) 1 else 0);
    abi.write8(s +% 0x2, abi.read8(s +% 0x8E));
    const b8 = abi.read8(s +% 0x8B);
    abi.write8(s +% 0x3, if (b8 == 0) 0 else b8 +% 4);
    const c8 = abi.read8(s +% 0x8C);
    abi.write8(s +% 0x7, if (c8 == 0) 0 else @truncate(abi.read8(s +% 0x15) +% c8 +% 0xFF));

    const ctx = abi.read32(abi.read32(0x0806EBE4));
    var i: u32 = 0;
    while (i <= 3) : (i += 1) {
        const co_id = abi.read8(abi.read32(ctx +% 0x18) +% abi.read8(ctx +% 0x1C +% i));
        abi.write8(ctx +% 0x20 +% i, co_id);
    }
    abi.retLr();
}

pub fn textModUploadCoTagsAbi() callconv(.c) void {
    if (!abi.enter(0x0806EFC4)) return;
    const saved_lr = rt.r[14];
    const slot = rt.r[0];
    const flags: u16 = @truncate(rt.r[1]);
    const play_sfx: u8 = @truncate(rt.r[2]);
    const ctx_pool = abi.read32(0x0806F070);
    const ctx0 = abi.read32(ctx_pool);
    const entry_ptr = ctx0 +% 0x1C +% slot;
    var val: u32 = abi.read8(entry_ptr);
    const mod_limit = abi.read8(ctx0 +% 0x17);

    if ((flags & 0x40) != 0) {
        rt.r[0] = val +% (mod_limit -% 1);
        rt.r[1] = mod_limit;
        if (!math.modSigned32Call(0x0806EFFF)) return;
        val = rt.r[0];
    }
    if ((flags & 0x80) != 0) {
        rt.r[0] = val +% (mod_limit +% 1);
        rt.r[1] = mod_limit;
        if (!math.modSigned32Call(0x0806F013)) return;
        val = rt.r[0];
    }

    if (val != abi.read8(entry_ptr)) {
        if (play_sfx != 0) {
            if (!sound.playSfxCall(0x64, 0x0806F029)) return;
        }
        const co_id = abi.read8(abi.read32(abi.read32(ctx_pool) +% 0x18) +% val);
        rt.r[0] = co_id;
        rt.r[1] = (slot << 2) +% 0x1D0;
        if (!abi.call(battle.fx.linkFxPushOamAffineAndDmaAbi, 0x0806F041)) return;
        rt.r[0] = co_id;
        rt.r[1] = (slot << 4) +% 0x190;
        if (!abi.call(co.coTagTilesMaskedUploadAbi, 0x0806F04F)) return;
        rt.r[0] = co_id;
        rt.r[1] = slot;
        if (!abi.call(co.coObjPaletteBankUploadAbi, 0x0806F057)) return;
        abi.write8(abi.read32(ctx_pool) +% 0x1C +% slot, @truncate(val));
    }
    rt.recompReturn(saved_lr);
}

fn calcScaledTrig(
    is_sin: bool,
    negate: bool,
    divisor: u32,
    comptime trig_ret: u32,
    comptime div_ret: u32,
) ?u32 {
    rt.r[0] = 0;
    if (is_sin) {
        if (!math.sinDegCall(trig_ret)) return null;
    } else {
        if (!math.cosDegCall(trig_ret)) return null;
    }
    var val: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    val <<= 2;
    if (negate) val = -val;
    rt.r[0] = @bitCast(val);
    rt.r[1] = divisor;
    if (!math.divSigned32Call(div_ret)) return null;
    return rt.sext16(@truncate(rt.r[0]));
}

pub fn textDrawTrigBadgeAAbi() callconv(.c) void {
    if (!abi.enter(0x0806F598)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const step: i32 = @bitCast(rt.sext16(abi.read16(proc_ptr +% 0x26)));
    const divisor: u32 = @bitCast((step << 6) +% 0x100);

    const a = calcScaledTrig(false, false, divisor, 0x0806F5B9, 0x0806F5C3) orelse return;
    const b = calcScaledTrig(true, true, divisor, 0x0806F5D3, 0x0806F5DF) orelse return;
    const c = calcScaledTrig(true, false, divisor, 0x0806F5EB, 0x0806F5F5) orelse return;
    const d = calcScaledTrig(false, false, divisor, 0x0806F601, 0x0806F60B) orelse return;

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], d);
    rt.r[0] = abi.read16(proc_ptr +% 0x1C);
    rt.r[1] = a;
    rt.r[2] = b;
    rt.r[3] = c;
    if (!sprite_anim.stepSpriteAnimCall(0x0806F61F)) {
        rt.r[13] +%= 0x4;
        return;
    }
    rt.r[13] +%= 0x4;

    const slot = abi.read16(proc_ptr +% 0x1C);
    rt.r[0] = (abi.read16(proc_ptr +% 0x28) +% 0x200) & abi.read32(0x0806F680);
    rt.r[1] = (abi.read16(proc_ptr +% 0x2A) +% 0x100) & 0xFF;
    rt.r[2] = abi.read32(abi.read32(0x0806F684) +% (slot << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x0806F64B)) return;

    const timer_ptr = proc_ptr +% 0x26;
    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next < 0) {
        abi.write16(timer_ptr, 0x3);
        rt.r[0] = abi.read8(abi.read32(0x0806F688));
        if (!proc.clearProcSlotCall(0x0806F663)) return;
        abi.write8(abi.read32(abi.read32(0x0806F68C)) +% 0x74 +% abi.read16(proc_ptr +% 0x1C), 1);
    }
    rt.recompReturn(saved_lr);
}

fn runTrigBadgeBCTail(a_in: u32, div_a: u32, div_b: u32) void {
    const proc_ptr = rt.r[7];
    const a = rt.sext16(@truncate(a_in));
    const b = calcScaledTrig(true, true, div_b, 0x0806F6D1, 0x0806F6DD) orelse return;
    const c = calcScaledTrig(true, false, div_a, 0x0806F6E9, 0x0806F6F3) orelse return;
    const d = calcScaledTrig(false, false, div_b, 0x0806F6FF, 0x0806F709) orelse return;

    abi.write32(rt.r[13], d);
    rt.r[0] = abi.read16(proc_ptr +% 0x1C);
    rt.r[1] = a;
    rt.r[2] = b;
    rt.r[3] = c;
    if (!sprite_anim.stepSpriteAnimCall(0x0806F71D)) return;

    const slot = abi.read16(proc_ptr +% 0x1C);
    rt.r[0] = (abi.read16(proc_ptr +% 0x28) +% 0x200) & abi.read32(0x0806F784);
    rt.r[1] = (rt.r[9] +% abi.read16(proc_ptr +% 0x2A)) & 0xFF;
    rt.r[2] = abi.read32(abi.read32(0x0806F788) +% (slot << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x0806F749)) return;

    const ctx_ptr_addr = abi.read32(0x0806F78C);
    abi.write8(abi.read32(ctx_ptr_addr) +% 0x74 +% abi.read16(proc_ptr +% 0x1C), 0xFF);
    const timer_ptr = proc_ptr +% 0x26;
    const next: u16 = @truncate(abi.read16(timer_ptr) -% 1);
    abi.write16(timer_ptr, next);
    if (next == 0) {
        abi.write8(abi.read32(ctx_ptr_addr) +% 0x74 +% abi.read16(proc_ptr +% 0x1C), 0);
        rt.r[0] = abi.read8(abi.read32(0x0806F790));
        if (!proc.clearProcSlotCall(0x0806F777)) return;
    }

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textDrawTrigBadgeBAbi() callconv(.c) void {
    if (!abi.enter(0x0806F690)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[9];
    rt.r[6] = rt.r[8];
    abi.pushRegs(&.{ 6, 7 });
    rt.r[13] -%= 0x4;
    rt.r[7] = rt.r[0];
    const step: i32 = @bitCast(rt.sext16(abi.read16(rt.r[7] +% 0x26)));
    const div_a: u32 = @bitCast(step << 6);
    const div_b: u32 = @bitCast(((3 -% step) << 6) +% 0x100);
    rt.r[9] = 0x100;
    const a = calcScaledTrig(false, false, div_a, 0x0806F6B7, 0x0806F6C1) orelse return;
    runTrigBadgeBCTail(a, div_a, div_b);
}

pub fn textDrawTrigBadgeCAbi() callconv(.c) void {
    if (!abi.enter(0x0806F6C4)) return;
    runTrigBadgeBCTail(rt.r[3], rt.r[4], rt.r[5]);
}

pub fn textPlaySfxQueueAAbi() callconv(.c) void {
    if (!abi.enter(0x0806F7E8)) return;
    const saved_lr = rt.r[14];
    const ctx_pool = abi.read32(0x0806F83C);
    const count: i32 = abi.read8(abi.read32(ctx_pool) +% 0x8);
    var table = abi.read32(0x0806F840);
    var idx: i32 = 0;
    while (idx < count) : ({
        idx += 1;
        table +%= 0x14;
    }) {
        const u_idx: u32 = @bitCast(idx);
        const ctx = abi.read32(ctx_pool);
        const slot_val: i8 = @bitCast(abi.read8(ctx +% 0x74 +% u_idx));
        const btn = abi.read16(table +% 0x4);
        if (slot_val == 0 and (btn & 0x1) != 0) {
            const obj = abi.read32(ctx +% 0x38 +% (u_idx << 2));
            rt.r[0] = u_idx;
            rt.r[1] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(obj +% 0x28)))) +% 4);
            rt.r[2] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(obj +% 0x2A)))) +% 8);
            if (!abi.call(ui.world_map.uiDlgProcSpawn16Abi, 0x0806F833)) return;
            if (!sound.playSfxCall(0x71, 0x0806F839)) return;
            break;
        }
        if (abi.read8(ctx +% 0x74 +% u_idx) == 1 and (btn & 0x2) != 0) {
            rt.r[0] = u_idx;
            if (!abi.call(textAudioCueHelperAbi, 0x0806F861)) return;
            if (!sound.playSfxCall(0x66, 0x0806F867)) return;
            break;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn textPlaySfxQueueBAbi() callconv(.c) void {
    if (!abi.enter(0x0806F880)) return;
    const saved_lr = rt.r[14];
    const ctx_pool = abi.read32(0x0806F8E0);
    const count: i32 = abi.read8(abi.read32(ctx_pool) +% 0x8);
    var table = abi.read32(0x0806F8E4);
    var idx: i32 = 0;
    while (idx < count) : ({
        idx += 1;
        table +%= 0x14;
    }) {
        const u_idx: u32 = @bitCast(idx);
        const ctx = abi.read32(ctx_pool);
        const slot_val: i8 = @bitCast(abi.read8(ctx +% 0x74 +% u_idx));
        const btn = abi.read16(table +% 0x4);
        if (slot_val == 0 and (btn & 0x1) != 0) {
            const obj = abi.read32(ctx +% 0x48 +% (u_idx << 2));
            const extra = abi.read8(ctx +% 0x11 +% u_idx) << 2;
            rt.r[0] = u_idx;
            rt.r[1] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(obj +% 0x28)))) +% 1);
            rt.r[2] = @as(u32, @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(obj +% 0x2A)))))) +% extra +% 8;
            if (!abi.call(ui.world_map.uiDlgProcSpawn16Abi, 0x0806F8D7)) return;
            if (!sound.playSfxCall(0x71, 0x0806F8DD)) return;
            break;
        }
        if (abi.read8(ctx +% 0x74 +% u_idx) == 1 and (btn & 0x2) != 0) {
            rt.r[0] = u_idx;
            if (!abi.call(textAudioCueHelperAbi, 0x0806F905)) return;
            if (!sound.playSfxCall(0x66, 0x0806F90B)) return;
            break;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn textClearPanelAndResetInputAbi() callconv(.c) void {
    if (!abi.enter(0x0806F96C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const timer_ptr = proc_ptr +% 0x26;
    const step: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(step));

    if (step == 6) {
        rt.r[0] = abi.read32(0x0806F9B4);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x0806F985)) return;
    }

    if (@as(u16, @bitCast(step)) == 3) {
        const ctx_pool = abi.read32(0x0806F9B8);
        const ctx = abi.read32(ctx_pool);
        const count = abi.read8(ctx +% 0x8);
        if (count == 2) {
            abi.write8(ctx +% 0x34, 0);
            abi.write8(abi.read32(ctx_pool) +% 0x26, count);
            rt.r[0] = abi.read32(0x0806F9BC);
            rt.r[1] = abi.read32(0x0806F9C0);
            if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806F9A9)) return;
            if (!abi.call(textAllocProcAndClearPanelAbi, 0x0806F9AD)) return;
            if (!abi.call(link.linkInputSyncResetAndSpawnAbi, 0x0806F9B1)) return;
            rt.recompReturn(saved_lr);
            return;
        } else {
            abi.write8(ctx +% 0x26, 1);
            for ([_]u32{ 0x0806FA04, 0x0806FA08, 0x0806FA0C }, [_]u32{ 0x0806F9D1, 0x0806F9D7, 0x0806F9DD }) |pool, ret_addr| {
                rt.r[0] = abi.read32(pool);
                switch (ret_addr) {
                    0x0806F9D1 => if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x0806F9D1)) return,
                    0x0806F9D7 => if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x0806F9D7)) return,
                    0x0806F9DD => if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x0806F9DD)) return,
                    else => unreachable,
                }
            }
        }
    }

    if (@as(i16, @bitCast(@as(u16, @truncate(abi.read16(timer_ptr))))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x0806FA10));
        if (!proc.clearProcSlotCall(0x0806F9ED)) return;
        const ptr = abi.read32(abi.read32(0x0806FA14)) +% 0x2D;
        abi.write8(ptr, @truncate(abi.read8(ptr) -% 1));
        if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806F9FD)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textUpdateWindowFlagsAndQueueAbi() callconv(.c) void {
    if (!abi.enter(0x0806FC1C)) return;
    const saved_lr = rt.r[14];
    const ctx_pool = abi.read32(0x0806FC9C);
    const ctx0 = abi.read32(ctx_pool);
    abi.write8(ctx0 +% 0x36, @truncate(abi.read8(ctx0 +% 0x25) << 1));

    const count: i32 = abi.read8(ctx0 +% 0x8);
    var table = abi.read32(0x0806FCA0);
    var any_btn: u32 = 0;
    var hit_neg1 = false;
    var i: i32 = 0;
    while (i < count) : ({
        i += 1;
        table +%= 0x14;
    }) {
        if ((abi.read16(table +% 0x4) & 0x2) != 0) any_btn +%= 1;
        const val: i8 = @bitCast(abi.read8(abi.read32(ctx_pool) +% 0x74 +% @as(u32, @bitCast(i))));
        if (val == -1) {
            hit_neg1 = true;
            break;
        }
    }

    if (!hit_neg1 and any_btn != 0) {
        if (!abi.call(battle.fx.linkFxWindowFlagSetAbi, 0x0806FC75)) return;
        rt.r[1] = abi.read32(0x0806FCA4);
        if (!abi.call(battle.fx.linkFxWindowFlagGetAbi, 0x0806FC7B)) return;
        const cb_arg = abi.read32(0x0806FCAC);
        for ([_]u32{ 0x0806FCA8, 0x0806FCB0, 0x0806FCB4 }, [_]u32{ 0x0806FC85, 0x0806FC8D, 0x0806FC95 }) |pool, ret_addr| {
            rt.r[0] = abi.read32(pool);
            rt.r[1] = cb_arg;
            switch (ret_addr) {
                0x0806FC85 => if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806FC85)) return,
                0x0806FC8D => if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806FC8D)) return,
                0x0806FC95 => if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806FC95)) return,
                else => unreachable,
            }
        }
        rt.r[0] = abi.read32(0x0806FCB8);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x0806FC9B)) return;
        rt.recompReturn(saved_lr);
        return;
    }

    if (!abi.call(textUploadCoTagsWrapAbi, 0x0806FCC1)) return;
    if (!abi.call(textPlaySfxQueueAAbi, 0x0806FCC5)) return;

    const ctx_pool2 = abi.read32(0x0806FD24);
    const ctx2 = abi.read32(ctx_pool2);
    const active_idx: i32 = @as(i8, @bitCast(abi.read8(ctx2 +% 0x25)));
    if (@as(i8, @bitCast(abi.read8(ctx2 +% 0x74 +% @as(u32, @bitCast(active_idx))))) == 0) {
        if (!abi.call(ui.world_map.uiDlgWorldMapStep3Abi, 0x0806FCE5)) return;
    }

    const ctx3 = abi.read32(ctx_pool2);
    const count3: i32 = abi.read8(ctx3 +% 0x8);
    var k: i32 = 0;
    while (k < count3) : (k += 1) {
        if (@as(i8, @bitCast(abi.read8(ctx3 +% 0x74 +% @as(u32, @bitCast(k))))) == 0) break;
    }
    if (k == abi.read8(abi.read32(ctx_pool2) +% 0x8)) {
        rt.r[0] = abi.read32(0x0806FD28);
        rt.r[1] = 0x4;
        if (!proc.spawnProcCall(0x0806FD1F)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textPlaySfxCueEAbi() callconv(.c) void {
    if (!abi.enter(0x0806FE58)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const cur_ptr = proc_ptr +% 0x48;
    const prev_ptr = proc_ptr +% 0x49;
    abi.write8(prev_ptr, abi.read8(cur_ptr));

    const wrap = abi.read8(proc_ptr +% 0x47) != 0;
    const input_pool: u32 = if (wrap) 0x0806FEF0 else 0x0806FEAC;
    const held = abi.read16(abi.read32(abi.read32(input_pool)) +% 0x2);

    if ((held & 0x40) != 0) {
        const cur = abi.read8(cur_ptr);
        if (wrap) {
            const base = if (cur != 0) cur else abi.read8(proc_ptr +% 0x4B);
            abi.write8(cur_ptr, @truncate(base -% 1));
        } else if (cur != 0) {
            abi.write8(cur_ptr, @truncate(cur -% 1));
        }
    }

    if ((held & 0x80) != 0) {
        const cur = abi.read8(cur_ptr);
        const max_m1: u8 = @truncate(abi.read8(proc_ptr +% 0x4B) -% 1);
        if (wrap) {
            abi.write8(cur_ptr, if (cur == max_m1) 0 else @truncate(cur +% 1));
        } else if (cur < max_m1) {
            abi.write8(cur_ptr, @truncate(cur +% 1));
        }
    }

    if (abi.read8(prev_ptr) != abi.read8(cur_ptr)) {
        if (!sound.playSfxCall(0x64, 0x0806FF0B)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textDialogSfxAllocAndUploadAbi() callconv(.c) void {
    if (!abi.enter(0x08070002)) return;
    const shifted: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    rt.r[0] = @bitCast(shifted << 2);
    rt.r[1] = rt.r[4];
    if (!math.divSigned32Call(0x0807000D)) return;

    abi.write32(rt.r[13], rt.sext16(@truncate(rt.r[0])));
    rt.r[0] = 0;
    rt.r[1] = rt.r[8];
    rt.r[2] = rt.r[6];
    rt.r[3] = rt.r[5];
    if (!sprite_anim.stepSpriteAnimCall(0x0807001F)) return;

    const btn = abi.read16(abi.read32(abi.read32(0x0807003C)) +% 0x4);
    if ((btn & 0x1) != 0) {
        rt.r[0] = abi.read32(0x08070040);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x08070035)) return;
    } else if ((btn & 0x2) != 0) {
        abi.write8(abi.read32(rt.r[7]) +% 0x35, 1);
        if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x08070057)) return;
        rt.r[0] = 0x2;
        if (!abi.call(ui.fx.linkDialogAllocAndClearAbi, 0x0807005D)) return;
        abi.write8(abi.read32(rt.r[7]) +% 0x34, 1);
        if (!sound.playSfxCall(0x66, 0x08070069)) return;

        const ctx = abi.read32(rt.r[7]);
        if (abi.read8(ctx +% 0x8) == 2) {
            abi.write8(ctx +% 0x26, 0);
            if (!abi.call(textUploadCoPortraitTagsCAbi, 0x0807007B)) return;
        } else {
            if (!abi.call(textUploadCoPortraitTagsBAbi, 0x08070081)) return;
            abi.write8(abi.read32(rt.r[7]) +% 0x26, 1);
        }
    }

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn runWinOverlayFillAndKillTail(ctx_pool: u32, ctx: u32, r1_in: u32) void {
    const mode = abi.read8(r1_in +% 0x34);
    var target: u32 = undefined;
    if (mode == 0) {
        if (abi.read8(ctx +% 0x37) == 6) {
            const sub_idx = abi.read8(abi.read32(ctx +% 0x70) +% 0x48);
            target = abi.read32(abi.read32(0x08070134) +% (@as(u32, sub_idx) << 2));
        } else {
            const idx: i32 = @as(i8, @bitCast(abi.read8(ctx +% 0x37)));
            target = abi.read32(abi.read32(0x08070124) +% @as(u32, @bitCast(idx << 2)));
        }
    } else if (@as(i8, @bitCast(abi.read8(ctx +% 0x26))) == 0) {
        const idx: i32 = @as(i8, @bitCast(abi.read8(ctx +% 0x36)));
        target = abi.read32(abi.read32(0x0807015C) +% @as(u32, @bitCast(idx << 2)));
    } else {
        target = abi.read32(0x080701B0);
    }

    if (target != abi.read32(abi.read32(ctx_pool) +% 0x30)) {
        if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0807016F)) return;
        const rect_ptr = abi.read32(0x080701B4);
        abi.write32(rt.r[13] +% 0x0, 0x2);
        abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
        rt.r[0] = rect_ptr;
        rt.r[1] = 0x3;
        rt.r[2] = 0x11;
        rt.r[3] = 0x1A;
        if (!hw.fillTileRectCall(0x08070187)) return;

        abi.write32(rt.r[13] +% 0x0, 0xC0 << 6);
        abi.write32(rt.r[13] +% 0x4, 0x80 << 1);
        rt.r[0] = 0x3;
        rt.r[1] = 0x11;
        rt.r[2] = rect_ptr;
        rt.r[3] = target;
        if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x0807019F)) return;
        abi.write8(rt.r[0] +% 0x3A, 0x2);
        abi.write32(abi.read32(ctx_pool) +% 0x30, target);
    }

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textWinOverlayFillAndKillAAbi() callconv(.c) void {
    if (!abi.enter(0x080700FC)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0x8;
    const pool = abi.read32(0x08070120);
    const ctx = abi.read32(pool);
    runWinOverlayFillAndKillTail(pool, ctx, ctx);
}

pub fn textWinOverlayFillAndKillBAbi() callconv(.c) void {
    if (!abi.enter(0x08070100)) return;
    const pool = abi.read32(0x08070120);
    const ctx = abi.read32(pool);
    runWinOverlayFillAndKillTail(pool, ctx, ctx);
}

pub fn textWinOverlayFillAndKillCAbi() callconv(.c) void {
    if (!abi.enter(0x08070106)) return;
    runWinOverlayFillAndKillTail(rt.r[0], rt.r[2], rt.r[1]);
}

pub fn textCreditsTrigDrawAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x08070508)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const angle_ptr = proc_ptr +% 0x46;
    var angle: i32 = @bitCast(rt.sext16(abi.read16(angle_ptr)));
    if (angle > 0x5A) angle = 0x5A;

    rt.r[0] = @bitCast(angle);
    if (!math.cosDegCall(0x08070525)) return;
    const cos_val: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const radius: i32 = @bitCast(abi.read32(proc_ptr +% 0x2C));
    const dx: i32 = (cos_val *% radius) >> 14;

    rt.r[0] = @bitCast(angle);
    if (!math.sinDegCall(0x08070535)) return;
    const sin_val: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    var dy_scaled: i32 = (radius *% sin_val) *% 0xD;
    if (dy_scaled < 0) dy_scaled +%= 0xF;
    const dy: i32 = dy_scaled >> 18;

    const x: i32 = dx +% @as(i32, @bitCast(abi.read32(proc_ptr +% 0x24)));
    const y: i32 = dy +% @as(i32, @bitCast(abi.read32(proc_ptr +% 0x28)));
    rt.r[0] = rt.sext16(@truncate(@as(u32, @bitCast(x))));
    rt.r[1] = rt.sext16(@truncate(@as(u32, @bitCast(y))));
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    const tile = abi.read16(proc_ptr +% 0x40);
    rt.r[3] = tile;
    rt.r[12] = tile;
    if (!hw.drawDispatchCall(0x08070569)) return;

    const next_angle: i16 = @bitCast(@as(u16, @truncate(abi.read16(angle_ptr) -% 5)));
    abi.write16(angle_ptr, @bitCast(next_angle));
    if (next_angle < 0) {
        rt.r[0] = abi.read32(0x080705C0);
        rt.r[1] = 0x4;
        if (!proc.spawnProcCall(0x0807057D)) return;
        const child = rt.r[0];
        abi.write32(child +% 0x20, proc_ptr);
        abi.write32(child +% 0x3C, abi.read32(proc_ptr +% 0x3C));
        const wave = (@as(u32, abi.read8(abi.read32(0x080705C4))) +% 1) << 12;
        abi.write16(child +% 0x40, @truncate(tile +% wave));
        abi.write16(child +% 0x44, 0xC);
        abi.write32(proc_ptr +% 0x24, @bitCast(x));
        abi.write32(proc_ptr +% 0x28, @bitCast(y));
        const slot = abi.read16(proc_ptr +% 0x1C);
        abi.write16(proc_ptr +% 0x42, @truncate((slot << 2) +% 0x20));
        rt.r[0] = abi.read8(abi.read32(0x080705C8));
        if (!proc.clearProcSlotCall(0x080705B5)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textStepTrigSpriteAnimAbi() callconv(.c) void {
    if (!abi.enter(0x0807063C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];

    rt.r[0] = 0;
    if (!math.cosDegCall(0x08070649)) return;
    var va: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    if (va < 0) va +%= 0x3F;
    const a: u32 = @bitCast(va >> 6);

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0807065B)) return;
    var vb: i32 = -(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))))) << 2);
    if (vb < 0) vb +%= 0xFF;
    const b: u32 = @bitCast(vb >> 8);

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0807066F)) return;
    var vc: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    if (vc < 0) vc +%= 0x3F;
    const c: u32 = @bitCast(vc >> 6);

    rt.r[0] = 0;
    if (!math.cosDegCall(0x08070681)) return;
    var vd: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    if (vd < 0) vd +%= 0x3F;
    const d: u32 = @bitCast(vd >> 6);

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], d);
    rt.r[0] = 0;
    rt.r[1] = a;
    rt.r[2] = b;
    rt.r[3] = c;
    if (!sprite_anim.stepSpriteAnimCall(0x0807069B)) {
        rt.r[13] +%= 0x4;
        return;
    }
    rt.r[13] +%= 0x4;

    abi.write16(proc_ptr +% 0x42, 0x1B);
    abi.write32(proc_ptr +% 0x28, 0);
    abi.write16(proc_ptr +% 0x44, 0x25);
    rt.recompReturn(saved_lr);
}

fn runModDrawAndClearProcTail(x_in: i32, table_addr: u32, timer_ptr: u32) void {
    const x: i32 = @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(x_in))))));
    abi.write32(rt.r[7] +% 0x24, @bitCast(x));

    var base_y: i32 = @bitCast(rt.sext16(abi.read16(table_addr +% @as(u32, @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(timer_ptr)))) << 1)))));
    base_y = @divTrunc(base_y, 2);
    const slot_idx = abi.read16(rt.r[7] +% 0x1C);
    const tbl_y = abi.read16(abi.read32(0x080707A4) +% (slot_idx << 1));
    const y_sum = tbl_y +% @as(u32, @bitCast(base_y));
    abi.write32(rt.r[7] +% 0x28, y_sum);

    rt.r[0] = y_sum;
    rt.r[1] = 0x4E;
    if (!math.modSigned32Call(0x08070747)) return;
    const mod_y: i32 = @bitCast(rt.r[0]);

    const obj_tbl = abi.read32(0x080707A8);
    rt.r[0] = @bitCast(x);
    rt.r[1] = @as(u32, @bitCast(mod_y -% 0x4E)) & 0xFF;
    rt.r[2] = abi.read32(obj_tbl +% (abi.read16(rt.r[7] +% 0x1C) << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08070767)) return;

    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(mod_y +% 0x4E))))))));
    rt.r[2] = abi.read32(obj_tbl +% (abi.read16(rt.r[7] +% 0x1C) << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x0807077F)) return;

    const rem: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(rem));
    if (rem < 0) {
        rt.r[0] = abi.read8(abi.read32(0x080707AC));
        if (!proc.clearProcSlotCall(0x08070795)) return;
    }

    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textModDrawAndClearProcAAbi() callconv(.c) void {
    if (!abi.enter(0x080706B8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[7] = rt.r[8];
    abi.pushRegs(&.{ 7 });
    rt.r[7] = rt.r[0];
    const delay: i16 = @bitCast(@as(u16, @truncate(abi.read16(rt.r[7] +% 0x42))));
    if (delay != 0) {
        abi.write16(rt.r[7] +% 0x42, @bitCast(delay -% 1));
        abi.popRegsSeq(&.{ 3 });
        rt.r[8] = rt.r[3];
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        abi.popRegsSeq(&.{ 0 });
        rt.r[15] = rt.r[0];
        rt.recompReturn(rt.r[0]);
        return;
    }
    const timer_ptr = rt.r[7] +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    if (abi.read16(rt.r[7] +% 0x1C) == 1) {
        const tbl = abi.read32(0x080706FC);
        const raw: i32 = @bitCast(rt.sext16(abi.read16(tbl +% @as(u32, @bitCast(step << 1)))));
        const x = (@as(i32, 0xA8) -% raw) & @as(i32, @bitCast(abi.read32(0x08070700)));
        runModDrawAndClearProcTail(x, tbl, timer_ptr);
    } else {
        const tbl = abi.read32(0x080707A0);
        const raw: i32 = @bitCast(rt.sext16(abi.read16(tbl +% @as(u32, @bitCast(step << 1)))));
        runModDrawAndClearProcTail(raw +% 0x28, tbl, timer_ptr);
    }
}

pub fn textModDrawAndClearProcBAbi() callconv(.c) void {
    if (!abi.enter(0x08070704)) return;
    const tbl = abi.read32(0x080707A0);
    const timer_ptr = rt.r[7] +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    const raw: i32 = @bitCast(rt.sext16(abi.read16(tbl +% @as(u32, @bitCast(step << 1)))));
    runModDrawAndClearProcTail(raw +% 0x28, tbl, timer_ptr);
}

pub fn textModDrawAndClearProcCAbi() callconv(.c) void {
    if (!abi.enter(0x08070706)) return;
    const timer_ptr = rt.r[7] +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    const raw: i32 = @bitCast(rt.sext16(abi.read16(rt.r[1] +% @as(u32, @bitCast(step << 1)))));
    runModDrawAndClearProcTail(raw +% 0x28, rt.r[1], timer_ptr);
}

pub fn textModDrawAndClearProcDAbi() callconv(.c) void {
    if (!abi.enter(0x08070708)) return;
    const timer_ptr = rt.r[2] +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    const raw: i32 = @bitCast(rt.sext16(abi.read16(rt.r[1] +% @as(u32, @bitCast(step << 1)))));
    runModDrawAndClearProcTail(raw +% 0x28, rt.r[1], timer_ptr);
}

pub fn textCreditsTrigModDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08070960)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const delay_ptr = proc_ptr +% 0x42;
    const delay: i32 = @bitCast(rt.sext16(abi.read16(delay_ptr)));
    if (delay != 0) {
        abi.write16(delay_ptr, @truncate(@as(u32, @bitCast(delay -% 1))));
        rt.recompReturn(saved_lr);
        return;
    }

    const timer_ptr = proc_ptr +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    const divisor: u32 = @bitCast(step << 3);

    const a = calcScaledTrig(false, false, divisor, 0x08070989, 0x0807099D) orelse return;
    rt.r[0] = 0;
    if (!math.sinDegCall(0x080709A7)) return;
    var vb: i32 = -(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))))) << 2);
    if (vb < 0) vb +%= 0xFF;
    const b: u32 = @bitCast(vb >> 8);
    const c = calcScaledTrig(true, false, divisor, 0x080709BB, 0x080709CB) orelse return;
    rt.r[0] = 0;
    if (!math.cosDegCall(0x080709D5)) return;
    var vd: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    if (vd < 0) vd +%= 0x3F;
    const d: u32 = @bitCast(vd >> 6);

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], d);
    rt.r[0] = 0;
    rt.r[1] = a;
    rt.r[2] = b;
    rt.r[3] = c;
    if (!sprite_anim.stepSpriteAnimCall(0x080709EF)) {
        rt.r[13] +%= 0x4;
        return;
    }
    rt.r[13] +%= 0x4;

    rt.r[0] = abi.read32(proc_ptr +% 0x28);
    rt.r[1] = 0x4E;
    if (!math.modSigned32Call(0x080709F7)) return;
    const mod_y: i32 = @bitCast(rt.r[0]);

    const x = (abi.read32(proc_ptr +% 0x24) +% 0x200) & abi.read32(0x08070A60);
    const tbl = abi.read32(0x08070A64);
    const obj = abi.read32(tbl +% (abi.read16(proc_ptr +% 0x1C) << 2));

    rt.r[0] = x;
    rt.r[1] = @as(u32, @bitCast(mod_y -% 0x4E)) & 0xFF;
    rt.r[2] = obj;
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08070A1F)) return;

    rt.r[0] = x;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(mod_y +% 0x4E))))))));
    rt.r[2] = abi.read32(tbl +% (abi.read16(proc_ptr +% 0x1C) << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08070A37)) return;

    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next <= 5) {
        abi.write32(proc_ptr +% 0x34, @bitCast(delay));
        rt.r[0] = abi.read8(abi.read32(0x08070A68));
        if (!proc.clearProcSlotCall(0x08070A53)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textCreditsTrigDivDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x08071070)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const divisor = abi.read32(proc_ptr +% 0x2C);

    const a = calcScaledTrig(false, false, divisor, 0x0807107D, 0x08071087) orelse return;
    const b = calcScaledTrig(true, true, divisor, 0x08071093, 0x0807109F) orelse return;
    const c = calcScaledTrig(true, false, divisor, 0x080710AB, 0x080710B5) orelse return;
    const d = calcScaledTrig(false, false, divisor, 0x080710C1, 0x080710CB) orelse return;

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], d);
    rt.r[0] = 0;
    rt.r[1] = a;
    rt.r[2] = b;
    rt.r[3] = c;
    if (!sprite_anim.stepSpriteAnimCall(0x080710DD)) {
        rt.r[13] +%= 0x4;
        return;
    }
    rt.r[13] +%= 0x4;

    const scale: i32 = @bitCast(abi.read32(proc_ptr +% 0x2C));
    const px: i32 = @bitCast(abi.read32(proc_ptr +% 0x24));
    const py: i32 = @bitCast(abi.read32(proc_ptr +% 0x28));
    const sx: i32 = (px *% scale) >> 8;
    const sy: i32 = (py *% scale) >> 8;
    const mask = abi.read32(0x08071148);

    rt.r[0] = @as(u32, @bitCast(sx +% (0x9E << 2))) & mask;
    rt.r[1] = @as(u32, @bitCast(sy +% (0xA8 << 1))) & 0xFF;
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    rt.r[3] = abi.read16(proc_ptr +% 0x40);
    if (!hw.drawDispatchCall(0x0807110D)) return;

    const timer_ptr = proc_ptr +% 0x44;
    const cur: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    if (cur <= 0xF) {
        abi.write16(abi.read32(0x0807114C), @truncate(@as(u32, @bitCast(cur))));
        abi.write16(abi.read32(0x08071150), @truncate(@as(u32, @bitCast(@as(i32, 0x10) -% cur))));
    }
    abi.write32(proc_ptr +% 0x2C, abi.read32(proc_ptr +% 0x2C) -% 0xE);
    const next: i16 = @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cur)) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08071154));
        if (!proc.clearProcSlotCall(0x08071141)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textCreditsTrigDivDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0807118C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const timer_ptr = proc_ptr +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    const divisor: u32 = @bitCast((8 -% step) << 5);

    const a = calcScaledTrig(false, false, divisor, 0x0807119D, 0x080711B3) orelse return;
    rt.r[0] = 0;
    if (!math.sinDegCall(0x080711BF)) return;
    var vb: i32 = -(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))))) << 2);
    if (vb < 0) vb +%= 0xFF;
    const b: u32 = @bitCast(vb >> 8);
    const c = calcScaledTrig(true, false, divisor, 0x080711D3, 0x080711E3) orelse return;
    rt.r[0] = 0;
    if (!math.cosDegCall(0x080711ED)) return;
    var vd: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    if (vd < 0) vd +%= 0x3F;
    const d: u32 = @bitCast(vd >> 6);

    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], d);
    rt.r[0] = 0;
    rt.r[1] = a;
    rt.r[2] = b;
    rt.r[3] = c;
    if (!sprite_anim.stepSpriteAnimCall(0x08071207)) {
        rt.r[13] +%= 0x4;
        return;
    }
    rt.r[13] +%= 0x4;

    rt.r[0] = rt.sext16(@truncate(abi.read32(proc_ptr +% 0x24) +% 0x78));
    rt.r[1] = rt.sext16(@truncate(abi.read32(proc_ptr +% 0x28) +% 0x50));
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    rt.r[3] = abi.read16(proc_ptr +% 0x40);
    if (!hw.drawDispatchCall(0x08071223)) return;

    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next < 0) {
        abi.write16(timer_ptr, 0xF);
        rt.r[0] = abi.read8(abi.read32(0x08071248));
        if (!proc.clearProcSlotCall(0x0807123B)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textCreditsTrigClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x0807124C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const timer_ptr = proc_ptr +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    const scale: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(0x080712E8) +% @as(u32, @bitCast(step << 1)))));

    var vx: i32 = @as(i32, @bitCast(abi.read32(proc_ptr +% 0x24))) *% scale;
    if (vx < 0) vx +%= 0xFF;
    const dx: i32 = vx >> 8;

    var vy: i32 = @as(i32, @bitCast(abi.read32(proc_ptr +% 0x28))) *% scale;
    if (vy < 0) vy +%= 0xFF;
    const dy: i32 = vy >> 8;

    rt.r[0] = rt.sext16(@truncate(@as(u32, @bitCast(dx +% 0x78))));
    rt.r[1] = rt.sext16(@truncate(@as(u32, @bitCast(dy +% 0x50))));
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    rt.r[3] = abi.read16(proc_ptr +% 0x40);
    if (!hw.drawDispatchCall(0x08071297)) return;

    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next < 0) {
        abi.write32(proc_ptr +% 0x24, @bitCast(dx << 8));
        abi.write32(proc_ptr +% 0x28, @bitCast(dy << 8));
        const angle: i32 = @bitCast(rt.sext16(abi.read16(proc_ptr +% 0x46)));

        rt.r[0] = @bitCast(angle);
        if (!math.cosDegCall(0x080712B7)) return;
        const c: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
        abi.write32(proc_ptr +% 0x30, @bitCast(((c << 1) +% c) >> 5));

        rt.r[0] = @bitCast(angle);
        if (!math.sinDegCall(0x080712CB)) return;
        const s: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
        abi.write32(proc_ptr +% 0x34, @bitCast(((s << 1) +% s) >> 5));

        abi.write16(timer_ptr, 0x10);
        rt.r[0] = abi.read8(abi.read32(0x080712EC));
        if (!proc.clearProcSlotCall(0x080712E3)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textDrawCreditsBadgeBAbi() callconv(.c) void {
    if (!abi.enter(0x08071524)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const timer_ptr = proc_ptr +% 0x44;
    const cur: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    abi.write16(timer_ptr, @truncate(@as(u32, @bitCast(cur +% 1))));
    const shift: i32 = @min(cur >> 2, 6);

    const mask = abi.read32(0x080715E8);
    const y_base: i32 = abi.read16(abi.read32(0x080715EC));
    const obj = abi.read32(0x080715F0);

    const x_a = ((0x96 << 2) +% @as(u32, @bitCast(shift))) & mask;
    const x_b = ((0x97 << 2) +% @as(u32, @bitCast(shift))) & mask;

    const specs = [_]struct { x: u32, y_off: u32, tile_off: u32, ret_addr: u32 }{
        .{ .x = x_a, .y_off = 0x49, .tile_off = 0x30, .ret_addr = 0x08071583 },
        .{ .x = x_b, .y_off = 0x4A, .tile_off = 0x34, .ret_addr = 0x080715B1 },
        .{ .x = x_a, .y_off = 0x4B, .tile_off = 0x38, .ret_addr = 0x080715D9 },
    };
    for (specs) |spec| {
        const y_val: i32 = @as(i32, abi.read8(proc_ptr +% spec.y_off)) -% y_base +% shift +% 0x100;
        rt.r[0] = spec.x;
        rt.r[1] = @as(u32, @bitCast(y_val)) & 0xFF;
        rt.r[2] = obj;
        rt.r[3] = @as(u16, @truncate(abi.read32(proc_ptr +% spec.tile_off) +% 0x4000));
        switch (spec.ret_addr) {
            0x08071583 => if (!hw.drawDispatchCall(0x08071583)) return,
            0x080715B1 => if (!hw.drawDispatchCall(0x080715B1)) return,
            0x080715D9 => if (!hw.drawDispatchCall(0x080715D9)) return,
            else => unreachable,
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn textCreditsPanelTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x08071744)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const timer2: i32 = @bitCast(rt.sext16(abi.read16(proc_ptr +% 0x44)));
    switch (timer2) {
        0x6E => {
            rt.r[0] = @bitCast(@as(i32, -0x10));
            rt.r[1] = 0;
            rt.r[2] = abi.read32(0x08071778);
            if (!abi.call(ui.world_map.uiDlgProcSpawn19Abi, 0x08071773)) return;
            rt.r[0] = 0x10;
            rt.r[1] = 0;
            rt.r[2] = abi.read32(0x0807177C);
            if (!abi.call(ui.world_map.uiDlgProcSpawn19Abi, 0x080717F5)) return;
        },
        0x89 => {
            const offsets = [_]i32{ -0x40, -0x20, 0x0, 0x20, 0x40 };
            const rom_ptrs = [_]u32{ 0x080717B4, 0x080717B8, 0x080717BC, 0x080717C0, 0x080717C4 };
            const ret_addrs = [_]u32{ 0x0807178D, 0x08071799, 0x080717A3, 0x080717AD, 0x080717F5 };
            inline for (offsets, rom_ptrs, ret_addrs) |off, ptr_addr, ret_addr| {
                rt.r[0] = @bitCast(off);
                rt.r[1] = 0;
                rt.r[2] = abi.read32(ptr_addr);
                if (!abi.call(ui.world_map.uiDlgProcSpawn19Abi, ret_addr)) return;
            }
        },
        0xA5 => {
            const offsets = [_]i32{ -0x30, -0x10, 0x10, 0x30 };
            const rom_ptrs = [_]u32{ 0x080717F8, 0x080717FC, 0x08071800, 0x08071804 };
            const ret_addrs = [_]u32{ 0x080717D5, 0x080717E1, 0x080717EB, 0x080717F5 };
            inline for (offsets, rom_ptrs, ret_addrs) |off, ptr_addr, ret_addr| {
                rt.r[0] = @bitCast(off);
                rt.r[1] = 0;
                rt.r[2] = abi.read32(ptr_addr);
                if (!abi.call(ui.world_map.uiDlgProcSpawn19Abi, ret_addr)) return;
            }
        },
        0xC0 => {
            if (!abi.call(ui.credits.uiDlgCreditsGalleryStep2Abi, 0x0807180D)) return;
        },
        else => {},
    }

    const t2: i32 = @bitCast(rt.sext16(abi.read16(proc_ptr +% 0x44)));
    const scroll_ptr = abi.read32(0x08071864);
    if (t2 > 0xD7) {
        abi.write16(scroll_ptr, abi.read16(scroll_ptr) +% 5);
    }
    abi.write16(scroll_ptr, abi.read16(scroll_ptr) +% 1);
    abi.write16(proc_ptr +% 0x44, abi.read16(proc_ptr +% 0x44) +% 1);

    const timer1_ptr = proc_ptr +% 0x42;
    const t1 = abi.read16(timer1_ptr) -% 1;
    abi.write16(timer1_ptr, t1);
    if (t1 == 0) {
        rt.r[0] = abi.read32(0x08071868);
        if (!proc.killProcByCallbackCall(0x08071841)) return;
        rt.r[0] = abi.read32(0x0807186C);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x08071847)) return;
        rt.r[0] = abi.read32(0x08071870);
        if (!proc.killProcByCallbackCall(0x0807184D)) return;
    }

    if (@as(i32, @bitCast(rt.sext16(abi.read16(timer1_ptr)))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08071874));
        if (!proc.clearProcSlotCall(0x0807185D)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textClearWindowShadowsAbi() callconv(.c) void {
    if (!abi.enter(0x08071878)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    if (proc_ptr != 0) {
        abi.write16(proc_ptr +% 0x44, 0xA);
        abi.write32(proc_ptr +% 0x2C, 4);
    }
    if (!abi.call(hw.clearWindowShadows, 0x08071897)) return;
    const reg_a = abi.read32(0x08071968);
    abi.write8(reg_a, (abi.read8(reg_a) & 0x3F) | 0x9F);
    abi.write8(reg_a +% 1, abi.read8(reg_a +% 1) & 0xE0);
    abi.write16(abi.read32(0x0807196C), 0x10);
    const reg_b = abi.read32(0x08071970);
    abi.write8(reg_b +% 1, abi.read8(reg_b +% 1) | 0x60);
    const reg_c = abi.read32(0x08071974);
    abi.write8(reg_c, (abi.read8(reg_c) & 0xEE) | 0x2E);
    abi.write8(reg_c +% 1, (abi.read8(reg_c +% 1) & 0xCE) | 0x0E);
    const reg_d = abi.read32(0x08071978);
    abi.write8(reg_d, (abi.read8(reg_d) & 0xD0) | 0x10);
    abi.write8(abi.read32(0x0807197C), 0);
    abi.write8(abi.read32(0x08071980), 0);
    abi.write8(abi.read32(0x08071984), 0);
    abi.write8(abi.read32(0x08071988), 0);
    rt.recompReturn(saved_lr);
}

pub fn textSpawnAndClearCreditsProcAbi() callconv(.c) void {
    if (!abi.enter(0x08071CE0)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const timer2: i32 = @bitCast(rt.sext16(abi.read16(proc_ptr +% 0x44)));
    switch (timer2) {
        0 => {
            rt.r[0] = abi.read32(0x08071D14);
            rt.r[1] = 0;
            if (!proc.spawnProcCall(0x08071D07)) return;
            const child = rt.r[0];
            abi.write16(child +% 0x1C, 1);
            abi.write32(child +% 0x24, @bitCast(timer2));
            abi.write32(child +% 0x28, 0x18);
            abi.write32(child +% 0x34, 0x18);
        },
        0x1B => {
            rt.r[0] = abi.read32(0x08071D34);
            rt.r[1] = 0;
            if (!proc.spawnProcCall(0x08071D21)) return;
            const child = rt.r[0];
            abi.write16(child +% 0x1C, 0);
            abi.write32(child +% 0x24, 0xF0);
            abi.write32(child +% 0x28, 0x50);
            abi.write32(child +% 0x34, @bitCast(@as(i32, -0x18)));
        },
        0x36 => {
            rt.r[0] = abi.read32(0x08071DAC);
            rt.r[1] = 0;
            if (!proc.spawnProcCall(0x08071D41)) return;
            const child = rt.r[0];
            abi.write16(child +% 0x1C, 1);
            abi.write32(child +% 0x24, 0);
            abi.write32(child +% 0x28, 0x88);
            abi.write32(child +% 0x34, 0x18);
        },
        else => {},
    }

    abi.write16(proc_ptr +% 0x44, abi.read16(proc_ptr +% 0x44) +% 1);
    const scroll_ptr = abi.read32(0x08071DB0);
    abi.write16(scroll_ptr, abi.read16(scroll_ptr) -% 1);

    const timer1_ptr = proc_ptr +% 0x42;
    if (abi.read16(timer1_ptr) == 8) {
        const clear_addrs = [_]u32{
            0x08071DB4, 0x08071DB8, 0x08071DBC, 0x08071DC0,
            0x08071DC4, 0x08071DC8, 0x08071DCC, 0x08071DD0,
        };
        inline for (clear_addrs) |addr| {
            abi.write8(abi.read32(addr), 0);
        }
    }

    const t1 = abi.read16(timer1_ptr) -% 1;
    abi.write16(timer1_ptr, t1);
    if (@as(i32, @bitCast(rt.sext16(t1))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08071DD4));
        if (!proc.clearProcSlotCall(0x08071DA5)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textDivClearCreditsProcAbi() callconv(.c) void {
    if (!abi.enter(0x08071E80)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const table = abi.read32(0x08071F58);
    const t2: i32 = @bitCast(rt.sext16(abi.read16(proc_ptr +% 0x44)));
    const val: i32 = @bitCast(rt.sext16(abi.read16(table +% @as(u32, @bitCast(t2 << 1)))));
    const buf_table = abi.read32(0x08071F5C);
    const idx_flag = abi.read32(abi.read32(0x08071F60));
    const buf_base = abi.read32(buf_table +% ((1 & ~idx_flag) << 2));

    var k: i32 = -0x19;
    var off: u32 = 0;
    while (k <= 0x17) : ({
        k += 1;
        off +%= 2;
    }) {
        abi.write16(buf_base +% off, @truncate(@as(u32, @bitCast(0x1A - k))));
        abi.write16(buf_base +% 0x70 +% off, @truncate(@as(u32, @bitCast(-0x1E - k))));
        abi.write16(buf_base +% 0xE0 +% off, @truncate(@as(u32, @bitCast(-0x56 - k))));
    }

    var j: i32 = -val;
    if (j < val) {
        const dbl_j: u32 = @bitCast(j << 1);
        var ptr_c = buf_base +% dbl_j +% (0x89 << 1);
        var ptr_b = buf_base +% dbl_j +% 0xA2;
        var ptr_a = buf_base +% dbl_j;
        var num: i32 = j * 24;
        while (j < val) : ({
            ptr_c +%= 2;
            ptr_b +%= 2;
            ptr_a +%= 2;
            num += 0x18;
            j += 1;
        }) {
            rt.r[0] = @bitCast(num);
            rt.r[1] = @bitCast(val);
            if (!math.divSigned32Call(0x08071F1B)) return;
            const q: i32 = @bitCast(rt.r[0]);
            const v: u16 = @truncate(@as(u32, @bitCast(q - j)));
            abi.write16(ptr_a +% 0x32, v);
            abi.write16(ptr_b, v);
            abi.write16(ptr_c, v);
        }
    }

    const t1 = abi.read16(proc_ptr +% 0x44) -% 1;
    abi.write16(proc_ptr +% 0x44, t1);
    if (t1 == 0) {
        rt.r[0] = abi.read8(abi.read32(0x08071F64));
        if (!proc.clearProcSlotCall(0x08071F49)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textClearAiOverlayAndFillBgAbi() callconv(.c) void {
    if (!abi.enter(0x08071FEC)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    abi.write32(proc_ptr +% 0x30, 0x15);
    abi.write32(proc_ptr +% 0x34, 0x4D);
    abi.write32(proc_ptr +% 0x38, 0x85);
    const draw_tbl = abi.read32(0x08072090);

    rt.r[0] = 0;
    rt.r[1] = 0x4D;
    rt.r[2] = draw_tbl;
    rt.r[3] = 0x80 << 6;
    if (!hw.drawDispatchCall(0x0807200F)) return;

    rt.r[0] = 0;
    rt.r[1] = rt.sext16(abi.read16(proc_ptr +% 0x30));
    rt.r[2] = draw_tbl;
    rt.r[3] = 0x80 << 5;
    if (!hw.drawDispatchCall(0x0807201F)) return;

    rt.r[0] = 0;
    rt.r[1] = rt.sext16(abi.read16(proc_ptr +% 0x38));
    rt.r[2] = draw_tbl;
    rt.r[3] = 0xC0 << 6;
    if (!hw.drawDispatchCall(0x0807202F)) return;

    const timer_ptr = proc_ptr +% 0x44;
    const t = abi.read16(timer_ptr);
    abi.write16(abi.read32(0x08072094), @truncate(t));
    abi.write16(abi.read32(0x08072098), @truncate(0x10 -% t));
    const next_t = t -% 1;
    abi.write16(timer_ptr, @truncate(next_t));
    if (@as(i32, @bitCast(rt.sext16(next_t))) < 0) {
        const reg = abi.read32(0x0807209C);
        abi.write8(reg +% 1, abi.read8(reg +% 1) & 0xF4);
        rt.r[13] -%= 8;
        abi.write32(rt.r[13], 0x14);
        abi.write32(rt.r[13] +% 4, 0xF0 << 2);
        rt.r[0] = abi.read32(0x080720A0);
        rt.r[1] = 0;
        rt.r[2] = 0;
        rt.r[3] = 0x20;
        if (!hw.fillTileRectCall(0x08072071)) return;
        rt.r[13] +%= 8;
        if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08072075)) return;
        if (!hw.markBgDirtyCall(0x08072079)) return;
        if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0807207D)) return;
        abi.write16(timer_ptr, 0x18);
        rt.r[0] = abi.read8(abi.read32(0x080720A4));
        if (!proc.clearProcSlotCall(0x08072089)) return;
    }
    rt.recompReturn(saved_lr);
}

fn runAllocPanelTail080643CF(init_val: u32) bool {
    var val = init_val;
    if (val == 0) {
        if (abi.read8(abi.read32(abi.read32(0x08064444))) != 0x40) {
            if (!abi.call(ai.actions.dispatchAiUnitByRole, 0x080643E1)) return false;
        }
        const reg = abi.read32(0x08064448);
        abi.write8(reg, abi.read8(reg) & 0xFC);
        rt.r[0] = abi.read32(abi.read32(0x0806444C));
        if (!abi.call(math.callViaR0, 0x080643F5)) return false;
        val = rt.r[0];
    }
    if (abi.read8(abi.read32(0x0806443C) +% 0x13) != 0) {
        const ptr = abi.read32(0x08064474);
        abi.write32(ptr, abi.read32(ptr) +% 1);
        abi.write16(abi.read32(0x08064478), 3);
        return true;
    }
    const state_ptr = abi.read32(0x08064444);
    if (abi.read8(abi.read32(state_ptr)) != 0x40) {
        const base = abi.read32(abi.read32(0x08064450));
        const cursors = abi.read32(abi.read32(0x08064454));
        const off = abi.read16(base +% abi.read32(0x08064458) +% (@as(u32, abi.read8(cursors +% 3)) << 1));
        abi.write8(base +% 0x12 +% @as(u32, abi.read8(cursors +% 2)) +% off, abi.read8(abi.read32(0x0806445C)));
    }
    const cursors = abi.read32(abi.read32(0x08064454));
    abi.write8(cursors +% 1, abi.read8(cursors +% 1) & 0xFB);
    abi.write32(state_ptr, abi.read32(state_ptr) +% 1);
    return true;
}

fn clearAllocPanelEntries() void {
    const holder = abi.read32(0x0806E7EC);
    const list_ptr = abi.read32(holder);
    const count: i32 = @as(i32, abi.read8(list_ptr +% 0x8));
    var i: i32 = 0;
    while (i < count) : (i += 1) {
        const cur_list = abi.read32(holder);
        const entry = abi.read32(cur_list +% 0x38 +% (@as(u32, @bitCast(i)) << 2));
        var val: i32 = @bitCast(rt.sext16(abi.read16(entry +% 0x28)));
        if (val < 0) val += 0x1F;
        abi.write16(entry +% 0x24, @truncate(@as(u32, @bitCast(val >> 5))));
        abi.write32(entry +% 0x34, @bitCast(@as(i32, -5)));
        abi.write32(entry +% 0x30, 0);
    }
}

pub fn textAllocProcAndClearPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0806E748)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x0806E74F)) return;
    rt.r[0] = abi.read32(0x0806E7E0);
    if (!proc.allocProcSlotCall(0x0806E755)) return;
    const slot_a: i32 = @bitCast(rt.asrConst(rt.r[0] << 24, 24));
    var check_gret = false;
    if (slot_a == -1) {
        rt.r[0] = abi.read32(0x0806E7E4);
        if (!proc.allocProcSlotCall(0x0806E767)) return;
        const slot_b: i32 = @bitCast(rt.asrConst(rt.r[0] << 24, 24));
        if (slot_b == -1) {
            rt.r[0] = abi.read32(0x0806E7E8);
            rt.r[14] = 0x0806E775;
            rt.g_ret = 0;
            proc.procFindSlotByScriptDefAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                rt.g_ret = 0;
                _ = runAllocPanelTail080643CF(rt.r[0]);
                rt.recompReturn(saved_lr);
                return;
            }
            if (!rt.recompCalled(0x0806E775)) return;
            const slot_c: i32 = @bitCast(rt.asrConst(rt.r[0] << 24, 24));
            if (slot_c == slot_b) {
                rt.recompReturn(saved_lr);
                return;
            }
            check_gret = true;
        }
    }

    clearAllocPanelEntries();
    const slot_ptrs = [_]u32{ 0x0806E7E0, 0x0806E7E4, 0x0806E7E8, 0x0806E7F0, 0x0806E7F4 };
    const ret_addrs = [_]u32{ 0x0806E7C1, 0x0806E7C7, 0x0806E7CD, 0x0806E7D3, 0x0806E7D9 };
    inline for (slot_ptrs, ret_addrs) |ptr_addr, ret_addr| {
        rt.r[0] = abi.read32(ptr_addr);
        if (check_gret) {
            rt.r[14] = ret_addr;
            rt.g_ret = 0;
            battle.fx.linkFxPanelClearSlotAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                rt.g_ret = 0;
                _ = runAllocPanelTail080643CF(rt.r[0]);
                rt.recompReturn(saved_lr);
                return;
            }
            if (!rt.recompCalled(ret_addr)) return;
        } else {
            if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, ret_addr)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn textPlaySfxCallbackAAbi() callconv(.c) void {
    if (!abi.enter(0x0806EEBC)) return;
    const saved_lr = rt.r[14];
    const count: i32 = @bitCast(rt.r[0]);
    const ptr_holder = abi.read32(0x0806EEEC);
    const input_holder = abi.read32(0x0806EEF0);
    var idx: i32 = @bitCast(rt.sext8(abi.read8(abi.read32(ptr_holder) +% 0x36)));

    const input_a = abi.read32(input_holder);
    if ((abi.read16(input_a +% 0x2) & 0x20) != 0) {
        if (idx != 0) {
            idx -= 1;
        } else if (abi.read16(input_a +% 0x4) != 0) {
            idx = count - 1;
        }
    }

    var check_gret = false;
    const input_b = abi.read32(input_holder);
    if ((abi.read16(input_b +% 0x2) & 0x10) != 0) {
        if (idx != count - 1) {
            idx += 1;
        } else if (abi.read16(input_b +% 0x4) != 0) {
            idx = 0;
            check_gret = true;
        }
    }

    const cur_idx: i32 = @bitCast(rt.sext8(abi.read8(abi.read32(ptr_holder) +% 0x36)));
    if (cur_idx != idx) {
        if (check_gret) {
            rt.r[0] = 0x64;
            rt.r[14] = 0x0806EF2D;
            rt.g_ret = 0;
            sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                rt.g_ret = 0;
                _ = runAllocPanelTail080643CF(rt.r[0]);
                rt.recompReturn(saved_lr);
                return;
            }
            if (!rt.recompCalled(0x0806EF2D)) return;
        } else {
            if (!sound.playSfxCall(0x64, 0x0806EF2D)) return;
        }
    }
    abi.write8(abi.read32(ptr_holder) +% 0x36, @truncate(@as(u32, @bitCast(idx))));
    rt.recompReturn(saved_lr);
}

pub fn textPlaySfxCallbackBAbi() callconv(.c) void {
    if (!abi.enter(0x0806EF38)) return;
    const saved_lr = rt.r[14];
    const ptr_holder = abi.read32(0x0806EF70);
    const obj = abi.read32(ptr_holder);
    const s_val: i32 = @bitCast(rt.sext8(abi.read8(obj +% 0x36)));
    const half_val: i32 = @divTrunc(s_val, 2);
    const keys = abi.read16(abi.read32(abi.read32(0x0806EF74)) +% 0x2);
    if ((keys & 0xC0) == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const slot_ptr = obj +% 0x9 +% @as(u32, @bitCast(half_val));
    abi.write8(slot_ptr, if (abi.read8(slot_ptr) == 1) 2 else 1);

    const cur = abi.read32(ptr_holder);
    const n: u32 = abi.read8(cur +% 0x8);
    var i: u32 = 0;
    while (i < n) : (i += 1) {
        if (abi.read8(cur +% 0x9 +% i) == 1) break;
    }

    if (i == 0 and n > 0) {
        if (!sound.playSfxCall(0x64, 0x0806EFBD)) return;
        rt.recompReturn(saved_lr);
        return;
    }

    if (i == n) {
        abi.write8(cur +% (if (half_val == 0) @as(u32, 0xA) else 0x9), 1);
    }

    rt.r[0] = 0x64;
    rt.r[14] = 0x0806EFBD;
    rt.g_ret = 0;
    sound.playSignedSfxAbi();
    if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
        rt.g_ret = 0;
        _ = runAllocPanelTail080643CF(rt.r[0]);
        rt.recompReturn(saved_lr);
        return;
    }
    if (!rt.recompCalled(0x0806EFBD)) return;
    rt.recompReturn(saved_lr);
}

pub fn textRunPanelFlagFlowAAbi() callconv(.c) void {
    if (!abi.enter(0x0806F1A8)) return;
    const saved_lr = rt.r[14];
    const obj_holder = abi.read32(0x0806F1FC);
    rt.r[0] = @as(u32, abi.read8(abi.read32(obj_holder) +% 0x8)) << 1;
    if (!abi.call(textPlaySfxCallbackAAbi, 0x0806F1B7)) return;
    if (!abi.call(textPlaySfxAndUploadTagsAbi, 0x0806F1BB)) return;
    if (!abi.call(ui.world_map.uiDlgWorldMapStep3Abi, 0x0806F1BF)) return;

    const keys: u16 = @truncate(abi.read16(abi.read32(abi.read32(0x0806F200)) +% 0x4));
    if ((keys & 0x2) != 0) {
        if (!abi.call(battle.fx.linkFxWindowFlagSetAbi, 0x0806F1D5)) return;
        rt.r[1] = abi.read32(0x0806F204);
        if (!abi.call(battle.fx.linkFxWindowFlagGetAbi, 0x0806F1DB)) return;
        const zero_flag = abi.read32(0x0806F20C);
        const target_ptrs = [_]u32{ 0x0806F208, 0x0806F210, 0x0806F214 };
        const ret_addrs = [_]u32{ 0x0806F1E5, 0x0806F1ED, 0x0806F1F5 };
        inline for (target_ptrs, ret_addrs) |ptr_addr, ret_addr| {
            rt.r[0] = abi.read32(ptr_addr);
            rt.r[1] = zero_flag;
            if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, ret_addr)) return;
        }
        if (!sound.playSfxCall(0x66, 0x0806F1FB)) return;
        rt.recompReturn(saved_lr);
        return;
    }

    if ((keys & 0x1) != 0) {
        rt.r[0] = 0x71;
        rt.r[14] = 0x0806F227;
        rt.g_ret = 0;
        sound.playSignedSfxAbi();
        if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
            rt.g_ret = 0;
            _ = runAllocPanelTail080643CF(rt.r[0]);
            rt.recompReturn(saved_lr);
            return;
        }
        if (!rt.recompCalled(0x0806F227)) return;

        const cur = abi.read32(obj_holder);
        if (abi.read8(cur +% 0x8) == 2) {
            abi.write8(cur +% 0x34, 0);
            abi.write8(abi.read32(obj_holder) +% 0x26, 2);
            rt.r[0] = abi.read32(0x0806F24C);
            rt.r[1] = abi.read32(0x0806F250);
            rt.r[14] = 0x0806F243;
            rt.g_ret = 0;
            battle.fx.linkFxInvokeViaR6Abi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                rt.g_ret = 0;
                _ = runAllocPanelTail080643CF(rt.r[0]);
                rt.recompReturn(saved_lr);
                return;
            }
            if (!rt.recompCalled(0x0806F243)) return;

            rt.r[14] = 0x0806F247;
            rt.g_ret = 0;
            textAllocProcAndClearPanelAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                rt.g_ret = 0;
                _ = runAllocPanelTail080643CF(rt.r[0]);
                rt.recompReturn(saved_lr);
                return;
            }
            if (!rt.recompCalled(0x0806F247)) return;

            rt.r[14] = 0x0806F24B;
            rt.g_ret = 0;
            link.linkInputSyncResetAndSpawnAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                rt.g_ret = 0;
                _ = runAllocPanelTail080643CF(rt.r[0]);
                rt.recompReturn(saved_lr);
                return;
            }
            if (!rt.recompCalled(0x0806F24B)) return;
        } else {
            abi.write8(cur +% 0x26, 1);
            abi.write8(abi.read32(obj_holder) +% 0x35, 0);
            const p36 = abi.read32(obj_holder) +% 0x36;
            const s36: i32 = @bitCast(rt.sext8(abi.read8(p36)));
            abi.write8(p36, @truncate(@as(u32, @bitCast(@divTrunc(s36, 2)))));
            const clear_ptrs = [_]u32{ 0x0806F28C, 0x0806F290, 0x0806F294 };
            const ret_addrs = [_]u32{ 0x0806F279, 0x0806F27F, 0x0806F285 };
            inline for (clear_ptrs, ret_addrs) |ptr_addr, ret_addr| {
                rt.r[0] = abi.read32(ptr_addr);
                rt.r[14] = ret_addr;
                rt.g_ret = 0;
                battle.fx.linkFxPanelClearSlotAbi();
                if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                    rt.g_ret = 0;
                    _ = runAllocPanelTail080643CF(rt.r[0]);
                    rt.recompReturn(saved_lr);
                    return;
                }
                if (!rt.recompCalled(ret_addr)) return;
            }
        }
    }
    rt.recompReturn(saved_lr);
}

fn callModSigned32MaybeTail(comptime ret_addr: u32, check_gret: bool) ?bool {
    if (!check_gret) {
        if (!math.modSigned32Call(ret_addr)) return null;
        return false;
    }
    rt.r[14] = ret_addr;
    rt.g_ret = 0;
    math.modsi3Abi();
    if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
        rt.g_ret = 0;
        _ = runAllocPanelTail080643CF(rt.r[0]);
        return true;
    }
    if (!rt.recompCalled(ret_addr)) return null;
    return false;
}

fn runModDispatchPass(
    obj_holder: u32,
    idx: u32,
    old_val: u32,
    n: i32,
    delta: i32,
    play_sfx: u32,
    comptime mod_ret_a: u32,
    comptime mod_ret_b: u32,
    comptime sfx_ret_eq: u32,
    comptime sfx_ret_ne: u32,
    check_mod_gret: bool,
) ?bool {
    const slot_a = abi.read32(obj_holder) +% 0x11 +% idx;
    rt.r[0] = abi.read8(slot_a) +% @as(u32, @bitCast(delta));
    rt.r[1] = @bitCast(n);
    const mod_a = callModSigned32MaybeTail(mod_ret_a, check_mod_gret) orelse return null;
    if (mod_a) return true;
    abi.write8(slot_a, @truncate(rt.r[0]));

    if (n > 0) {
        const base = abi.read32(obj_holder) +% 0x11;
        const first = abi.read8(base);
        var match_count: i32 = 0;
        var k: i32 = 0;
        while (k < n) : (k += 1) {
            if (abi.read8(base +% @as(u32, @bitCast(k))) == first) {
                match_count += 1;
            }
        }
        if (match_count == n) {
            const slot_b = abi.read32(obj_holder) +% 0x11 +% idx;
            rt.r[0] = abi.read8(slot_b) +% @as(u32, @bitCast(delta));
            rt.r[1] = @bitCast(n);
            const mod_b = callModSigned32MaybeTail(mod_ret_b, true) orelse return null;
            if (mod_b) return true;
            abi.write8(slot_b, @truncate(rt.r[0]));
        }
    }

    if (play_sfx != 0) {
        const cur_val = abi.read8(abi.read32(obj_holder) +% 0x11 +% idx);
        const sfx_ret = if (old_val == cur_val) sfx_ret_eq else sfx_ret_ne;
        rt.r[0] = if (old_val == cur_val) 0x68 else 0x64;
        rt.r[14] = sfx_ret;
        rt.g_ret = 0;
        sound.playSignedSfxAbi();
        if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
            rt.g_ret = 0;
            _ = runAllocPanelTail080643CF(rt.r[0]);
            return true;
        }
        if (!rt.recompCalled(sfx_ret)) return null;
    }
    return false;
}

pub fn textModDispatchCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0806F2F8)) return;
    const saved_lr = rt.r[14];
    const keys: u16 = @truncate(rt.r[0]);
    const idx = rt.r[1];
    const play_sfx: u32 = rt.r[2] & 0xFF;

    const obj_holder = abi.read32(0x0806F390);
    const obj = abi.read32(obj_holder);
    const n: i32 = @as(i32, abi.read8(obj +% 0x8));
    const old_val: u32 = abi.read8(obj +% 0x11 +% idx);

    var check_gret = false;
    if ((keys & 0x40) != 0) {
        const slot = obj +% 0x11 +% idx;
        rt.r[0] = old_val +% @as(u32, @bitCast(n - 1));
        rt.r[1] = @bitCast(n);
        if (!math.modSigned32Call(0x0806F33B)) return;
        abi.write8(slot, @truncate(rt.r[0]));

        if (n > 0) {
            const base = abi.read32(obj_holder) +% 0x11;
            const first = abi.read8(base);
            var match_count: i32 = 0;
            var k: i32 = 0;
            while (k < n) : (k += 1) {
                if (abi.read8(base +% @as(u32, @bitCast(k))) == first) {
                    match_count += 1;
                }
            }
            if (match_count == n) {
                const slot_b = abi.read32(obj_holder) +% 0x11 +% idx;
                rt.r[0] = abi.read8(slot_b) +% @as(u32, @bitCast(n - 1));
                rt.r[1] = @bitCast(n);
                if (!math.modSigned32Call(0x0806F373)) return;
                abi.write8(slot_b, @truncate(rt.r[0]));
            }
        }

        if (play_sfx != 0) {
            const cur_val = abi.read8(abi.read32(obj_holder) +% 0x11 +% idx);
            const sfx_ret: u32 = if (old_val == cur_val) 0x0806F39B else 0x0806F38D;
            rt.r[0] = if (old_val == cur_val) 0x68 else 0x64;
            rt.r[14] = sfx_ret;
            rt.g_ret = 0;
            sound.playSignedSfxAbi();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
                rt.g_ret = 0;
                _ = runAllocPanelTail080643CF(rt.r[0]);
                rt.recompReturn(saved_lr);
                return;
            }
            if (!rt.recompCalled(sfx_ret)) return;
            check_gret = true;
        }
    }

    if ((keys & 0x80) != 0) {
        const done = runModDispatchPass(
            0x0806F40C,
            idx,
            old_val,
            n,
            n + 1,
            play_sfx,
            0x0806F3B9,
            0x0806F3EF,
            0x0806F417,
            0x0806F409,
            check_gret,
        ) orelse return;
        if (done) {
            rt.recompReturn(saved_lr);
            return;
        }
    }
    rt.recompReturn(saved_lr);
}

fn callViaGret(comptime func: anytype, comptime ret_addr: u32) ?bool {
    rt.r[14] = ret_addr;
    rt.g_ret = 0;
    func();
    if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) {
        rt.g_ret = 0;
        _ = runAllocPanelTail080643CF(rt.r[0]);
        return true;
    }
    if (!rt.recompCalled(ret_addr)) return null;
    return false;
}

pub fn textRunPanelFlagFlowBAbi() callconv(.c) void {
    if (!abi.enter(0x0806F448)) return;
    const saved_lr = rt.r[14];
    const obj_holder = abi.read32(0x0806F484);
    rt.r[0] = abi.read8(abi.read32(obj_holder) +% 0x8);
    if (!abi.call(textPlaySfxCallbackAAbi, 0x0806F455)) return;

    const input_holder = abi.read32(0x0806F488);
    rt.r[0] = abi.read16(abi.read32(input_holder) +% 0x2);
    rt.r[1] = @bitCast(rt.sext8(abi.read8(abi.read32(obj_holder) +% 0x36)));
    rt.r[2] = 1;
    if (!abi.call(textModDispatchCoreAbi, 0x0806F46B)) return;
    if (!abi.call(ui.dialogs.uiDlgCursorUpdate9Abi, 0x0806F46F)) return;

    const cur = abi.read32(obj_holder);
    if (abi.read8(cur +% 0x8) == 2) {
        const inp = abi.read32(input_holder);
        abi.write16(inp +% 0x4, if (abi.read8(cur +% 0x35) == 1) 2 else 1);
    }

    const keys: u16 = @truncate(abi.read16(abi.read32(abi.read32(0x0806F4EC)) +% 0x4));
    if ((keys & 0x2) != 0) {
        const h = abi.read32(0x0806F4F0);
        abi.write8(abi.read32(h) +% 0x26, 0);
        const p36 = abi.read32(h) +% 0x36;
        abi.write8(p36, abi.read8(p36) << 1);

        const zero_flag = abi.read32(0x0806F4F8);
        const z_ptrs = [_]u32{ 0x0806F4F4, 0x0806F4FC, 0x0806F500 };
        const z_rets = [_]u32{ 0x0806F4C3, 0x0806F4CB, 0x0806F4D3 };
        inline for (z_ptrs, z_rets) |ptr_addr, ret_addr| {
            rt.r[0] = abi.read32(ptr_addr);
            rt.r[1] = zero_flag;
            if ((callViaGret(battle.fx.linkFxInvokeViaR6Abi, ret_addr) orelse return)) {
                rt.recompReturn(saved_lr);
                return;
            }
        }
        const one_flag = abi.read32(0x0806F508);
        const o_ptrs = [_]u32{ 0x0806F504, 0x0806F50C };
        const o_rets = [_]u32{ 0x0806F4DD, 0x0806F4E5 };
        inline for (o_ptrs, o_rets) |ptr_addr, ret_addr| {
            rt.r[0] = abi.read32(ptr_addr);
            rt.r[1] = one_flag;
            if ((callViaGret(battle.fx.linkFxInvokeViaR6Abi, ret_addr) orelse return)) {
                rt.recompReturn(saved_lr);
                return;
            }
        }
        rt.r[0] = 0x66;
        _ = callViaGret(sound.playSignedSfxAbi, 0x0806F4EB) orelse return;
    } else if ((keys & 0x1) != 0) {
        if ((callViaGret(textAllocProcAndClearPanelAbi, 0x0806F51D) orelse return)) {
            rt.recompReturn(saved_lr);
            return;
        }
        if ((callViaGret(link.linkInputSyncResetAndSpawnAbi, 0x0806F521) orelse return)) {
            rt.recompReturn(saved_lr);
            return;
        }
        abi.write8(abi.read32(abi.read32(0x0806F534)) +% 0x34, 0);
        rt.r[0] = 0x71;
        _ = callViaGret(sound.playSignedSfxAbi, 0x0806F52F) orelse return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textSpawnPanelWithModAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806FA80)) return;
    const saved_lr = rt.r[14];
    const obj_holder = abi.read32(0x0806FAE0);
    const obj = abi.read32(obj_holder);
    abi.write8(obj +% 0x36, abi.read8(obj +% 0x25));

    const n: i32 = @as(i32, abi.read8(obj +% 0x8));
    var b_count: i32 = 0;
    if (0 < n) {
        var inp = abi.read32(0x0806FAE4);
        var i: i32 = 0;
        while (i < n) : ({
            inp +%= 0x14;
            i += 1;
        }) {
            if ((abi.read16(inp +% 0x4) & 0x2) != 0) b_count += 1;
            const s74: i32 = @bitCast(rt.sext8(abi.read8(abi.read32(obj_holder) +% 0x74 +% @as(u32, @bitCast(i)))));
            if (s74 == -1) {
                b_count = 0;
                break;
            }
        }
    }

    const cur = abi.read32(obj_holder);
    const cur_n = abi.read8(cur +% 0x8);
    if ((cur_n == 2 and abi.read8(cur +% 0x35) == 1) or b_count != 0) {
        rt.r[0] = abi.read32(0x0806FB40);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x0806FB07)) return;
        abi.write8(abi.read32(abi.read32(0x0806FB44)) +% 0x26, 0);
        const flag1 = abi.read32(0x0806FB4C);
        const ptrs1 = [_]u32{ 0x0806FB48, 0x0806FB50, 0x0806FB54 };
        const rets1 = [_]u32{ 0x0806FB1B, 0x0806FB23, 0x0806FB2B };
        inline for (ptrs1, rets1) |ptr_addr, ret_addr| {
            rt.r[0] = abi.read32(ptr_addr);
            rt.r[1] = flag1;
            if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, ret_addr)) return;
        }
        const flag2 = abi.read32(0x0806FB5C);
        const ptrs2 = [_]u32{ 0x0806FB58, 0x0806FB60 };
        const rets2 = [_]u32{ 0x0806FB35, 0x0806FB3D };
        inline for (ptrs2, rets2) |ptr_addr, ret_addr| {
            rt.r[0] = abi.read32(ptr_addr);
            rt.r[1] = flag2;
            if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, ret_addr)) return;
        }
        rt.recompReturn(saved_lr);
        return;
    }

    if (cur_n == 2) {
        rt.r[0] = abi.read32(0x0806FAF8);
        rt.r[1] = 4;
        if (!proc.spawnProcCall(0x0806FAF5)) return;
        rt.recompReturn(saved_lr);
        return;
    }

    if (0 < @as(i32, cur_n)) {
        var inp = abi.read32(0x0806FC10);
        var i: i32 = 0;
        while (i < @as(i32, abi.read8(abi.read32(obj_holder) +% 0x8))) : ({
            inp +%= 0x14;
            i += 1;
        }) {
            const cur_i = abi.read32(obj_holder);
            const s74: i32 = @bitCast(rt.sext8(abi.read8(cur_i +% 0x74 +% @as(u32, @bitCast(i)))));
            if (s74 == 0) {
                const idx25: i32 = @bitCast(rt.sext8(abi.read8(cur_i +% 0x25)));
                rt.r[0] = abi.read16(inp +% 0x2);
                rt.r[1] = @bitCast(i);
                rt.r[2] = if (i == idx25) 1 else 0;
                if (!abi.call(textModDispatchCoreAbi, 0x0806FB9F)) return;
            }
        }
    }

    if (!abi.call(textPlaySfxQueueBAbi, 0x0806FBAF)) return;

    const h = abi.read32(0x0806FC14);
    const cur2 = abi.read32(h);
    const idx25: i32 = @bitCast(rt.sext8(abi.read8(cur2 +% 0x25)));
    if (@as(i32, @bitCast(rt.sext8(abi.read8(cur2 +% 0x74 +% @as(u32, @bitCast(idx25)))))) == 0) {
        if (!abi.call(ui.dialogs.uiDlgCursorUpdate9Abi, 0x0806FBCF)) return;
    }

    const cur3 = abi.read32(h);
    const count3: i32 = @as(i32, abi.read8(cur3 +% 0x8));
    var k: i32 = 0;
    while (k < count3) : (k += 1) {
        if (@as(i32, @bitCast(rt.sext8(abi.read8(cur3 +% 0x74 +% @as(u32, @bitCast(k)))))) == 0) break;
    }
    if (k == count3) {
        rt.r[0] = abi.read32(0x0806FC18);
        rt.r[1] = 4;
        if (!proc.spawnProcCall(0x0806FC09)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textDialogTrigAllocAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806FF54)) return;
    const saved_lr = rt.r[14];
    const obj_holder = abi.read32(0x08070038);
    const obj = abi.read32(obj_holder);
    abi.write16(obj +% 0x2A, abi.read16(obj +% 0x2A) +% 1);
    if (!abi.call(textPlaySfxCueAAbi, 0x0806FF6B)) return;

    const obj1 = abi.read32(obj_holder);
    const idx37: i32 = @bitCast(rt.sext8(abi.read8(obj1 +% 0x37)));
    rt.r[0] = abi.read32(obj1 +% 0x58 +% (@as(u32, @bitCast(idx37)) << 2));
    if (!abi.call(textPlaySfxCueEAbi, 0x0806FF83)) return;

    rt.r[0] = rt.sext8(abi.read8(abi.read32(obj_holder) +% 0x37));
    if (!abi.call(textDrawDualObjAttrAbi, 0x0806FF91)) return;
    if (!abi.call(textDialogTailStateAbi, 0x0806FF95)) return;

    rt.r[0] = rt.sext16(abi.read16(abi.read32(obj_holder) +% 0x2A)) << 4;
    rt.r[1] = 0xB4 << 1;
    if (!math.modSigned32Call(0x0806FFA5)) return;
    if (!math.sinDegCall(0x0806FFA9)) return;
    const scale: u32 = rt.asrConst(rt.r[0] << 16, 25) +% (0x80 << 1);

    rt.r[0] = 0;
    if (!math.cosDegCall(0x0806FFBB)) return;
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    rt.r[1] = scale;
    if (!math.divSigned32Call(0x0806FFC5)) return;
    const pa = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0806FFD5)) return;
    rt.r[0] = @bitCast(-@as(i32, @bitCast(rt.asrConst(rt.r[0] << 16, 14))));
    rt.r[1] = scale;
    if (!math.divSigned32Call(0x0806FFE1)) return;
    const pb = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0806FFED)) return;
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    rt.r[1] = scale;
    if (!math.divSigned32Call(0x0806FFF7)) return;
    const pc = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = 0;
    if (!math.cosDegCall(0x08070003)) return;
    rt.r[0] = rt.asrConst(rt.r[0] << 16, 14);
    rt.r[1] = scale;
    if (!math.divSigned32Call(0x0807000D)) return;
    const pd = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[13] -%= 4;
    abi.write32(rt.r[13], pd);
    rt.r[0] = 0;
    rt.r[1] = pa;
    rt.r[2] = pb;
    rt.r[3] = pc;
    if (!sprite_anim.stepSpriteAnimCall(0x0807001F)) return;
    rt.r[13] +%= 4;

    const keys: u16 = @truncate(abi.read16(abi.read32(abi.read32(0x0807003C)) +% 0x4));
    if ((keys & 0x1) != 0) {
        rt.r[0] = abi.read32(0x08070040);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x08070035)) return;
        rt.recompReturn(saved_lr);
        return;
    }

    if ((keys & 0x2) != 0) {
        abi.write8(abi.read32(obj_holder) +% 0x35, 1);
        if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x08070057)) return;
        rt.r[0] = 2;
        if (!abi.call(ui.fx.linkDialogAllocAndClearAbi, 0x0807005D)) return;
        abi.write8(abi.read32(obj_holder) +% 0x34, 1);
        if (!sound.playSfxCall(0x66, 0x08070069)) return;

        const cur = abi.read32(obj_holder);
        if (abi.read8(cur +% 0x8) == 2) {
            abi.write8(cur +% 0x26, 0);
            if (!abi.call(textUploadCoPortraitTagsCAbi, 0x0807007B)) return;
        } else {
            if (!abi.call(textUploadCoPortraitTagsBAbi, 0x08070081)) return;
            abi.write8(abi.read32(obj_holder) +% 0x26, 1);
        }
    }
    rt.recompReturn(saved_lr);
}

fn runSpawnProcEntryMode(
    proc_ptr: u32,
    comptime count: u32,
    comptime init_40: u32,
    comptime set_1c_to_i: bool,
    comptime x_tbl_ptr: u32,
    comptime spawn_def_ptr: u32,
    comptime spawn_ret: u32,
    comptime tbl38_ptr: u32,
    comptime tbl2c_ptr: u32,
    comptime cb_ptr: u32,
) bool {
    const x_tbl = abi.read32(x_tbl_ptr);
    var v40: u32 = init_40;
    var i: u32 = 0;
    while (i < count) : ({
        v40 +%= 4;
        i += 1;
    }) {
        rt.r[0] = abi.read32(spawn_def_ptr);
        rt.r[1] = 3;
        if (!proc.spawnProcCall(spawn_ret)) return false;
        const child = rt.r[0];
        if (!set_1c_to_i) {
            abi.write16(child +% 0x1C, @truncate(3 -% i));
        }
        const parent_1c = abi.read16(proc_ptr +% 0x1C);
        abi.write32(child +% 0x24, rt.sext16(abi.read16(x_tbl +% (parent_1c << 1))));
        abi.write32(child +% 0x38, rt.sext16(abi.read16(abi.read32(tbl38_ptr) +% (abi.read16(proc_ptr +% 0x1C) << 1))));
        abi.write32(child +% 0x28, 0x70);
        abi.write32(child +% 0x2C, rt.sext16(abi.read16(abi.read32(tbl2c_ptr) +% (i << 1))));
        abi.write16(child +% 0x46, 0xFA);
        abi.write16(child +% 0x44, 0);
        abi.write32(child +% 0x3C, abi.read32(cb_ptr));
        abi.write16(child +% 0x40, @truncate(v40));
        if (set_1c_to_i) {
            abi.write16(child +% 0x1C, @truncate(i));
        }
    }
    return true;
}

pub fn textSpawnProcEntryAAbi() callconv(.c) void {
    if (!abi.enter(0x080707B0)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    abi.write16(proc_ptr +% 0x44, 0x20);
    const parent_1c = abi.read16(proc_ptr +% 0x1C);
    abi.write32(proc_ptr +% 0x38, rt.sext16(abi.read16(abi.read32(0x080707E0) +% (parent_1c << 1))));
    switch (parent_1c) {
        0 => if (!runSpawnProcEntryMode(proc_ptr, 4, 0x60, false, 0x08070850, 0x08070854, 0x080707FB, 0x08070858, 0x0807085C, 0x08070860)) return,
        1 => if (!runSpawnProcEntryMode(proc_ptr, 3, 0x70, true, 0x080708C8, 0x080708CC, 0x08070875, 0x080708D0, 0x080708D4, 0x080708D8)) return,
        2 => if (!runSpawnProcEntryMode(proc_ptr, 4, 0x7C, false, 0x0807094C, 0x08070950, 0x080708ED, 0x08070954, 0x08070958, 0x0807095C)) return,
        else => {},
    }
    rt.recompReturn(saved_lr);
}

pub fn textCursorBoundsQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0806EBE8)) return;
    if ((abi.read32(abi.read32(0x0806EC08)) & 0x1) != 0) {
        const ptr_a = abi.read32(0x0806EC0C);
        abi.write16(ptr_a, @truncate(abi.read16(ptr_a) +% 1));
        const ptr_b = abi.read32(0x0806EC10);
        abi.write16(ptr_b, @truncate(abi.read16(ptr_b) -% 1));
    }
    abi.retLr();
}

pub fn textPlaySfxConfirmAbi() callconv(.c) void {
    if (!abi.enter(0x0806F1F4)) return;
    if (!sound.playSfxCall(0x66, 0x0806F1FB)) return;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textAudioCueHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806F7D0)) return;
    abi.fetches(11);
    rt.r[1] = abi.read32(0x0806F7E4);
    rt.r[1] = abi.read32(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] << 2);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x78, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    rt.r[1] = abi.read32(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write32(rt.r[1] +% 0x8, rt.r[0]);
    rt.recompReturn(rt.r[14]); return;
}

pub fn textPlaySfxAudioWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0806F900)) return;
    if (!abi.call(textAudioCueHelperAbi, 0x0806F905)) return;
    if (!sound.playSfxCall(0x66, 0x0806F90B)) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textResetLinkInputAAbi() callconv(.c) void {
    if (!abi.enter(0x0806F9F6)) return;
    abi.write8(rt.r[0], @truncate(rt.r[1]));
    if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806F9FD)) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textResetLinkInputBAbi() callconv(.c) void {
    if (!abi.enter(0x0806F9F8)) return;
    if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806F9FD)) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textOverlayResetTailAbi() callconv(.c) void {
    if (!abi.enter(0x080700E2)) return;
    abi.fetches(4);
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
}

pub fn textClearAiOverlayBufferAbi() callconv(.c) void {
    if (!abi.enter(0x080702EC)) return;
    abi.fetches(8);
    rt.r[1] = abi.read32(0x080702F8);
    abi.setRegNz(&rt.r[0], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.setRegNz(&rt.r[1], 0x0);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn textClearProcNoopStubAbi() callconv(.c) void {
    if (!abi.enter(0x08070600)) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textRegisterIrqSpriteSlotDAbi() callconv(.c) void {
    if (!abi.enter(0x08071B24)) return;
    const neg = @as(u32, 0) -% abi.read32(rt.r[0]);
    const val = ((neg << 1) +% neg) << 3;
    abi.write16(rt.r[2], @truncate(val));
    rt.r[0] = 0xA0;
    if (!abi.call(battle.fx.linkFxSpriteSlotWriteAbi, 0x08071B37)) return;
    rt.r[0] = abi.read32(0x08071B50);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08071B3D)) return;
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn runClearProcSlotABBody() bool {
    const step: i16 = @bitCast(@as(u16, @truncate(abi.read16(rt.r[4] +% 0x3A) +% abi.read16(rt.r[4] +% 0x3C))));
    abi.write16(rt.r[4] +% 0x3A, @bitCast(step));
    const y: i16 = @bitCast(@as(u16, @truncate(abi.read16(rt.r[4] +% 0x2A) +% @as(u16, @bitCast(step)))));
    abi.write16(rt.r[4] +% 0x2A, @bitCast(y));
    if (y < -0x28) {
        rt.r[0] = abi.read8(abi.read32(0x0806E318));
        if (!proc.clearProcSlotCall(0x0806E30B)) return false;
    }
    rt.r[0] = rt.r[4];
    if (!abi.call(ui.dialogs.uiDlgCursorUpdate8Abi, 0x0806E311)) return false;
    return true;
}

pub fn textClearProcSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x0806E2E4)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[4] = rt.r[0];
    if (!runClearProcSlotABBody()) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textClearProcSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x0806E2E8)) return;
    if (!runClearProcSlotABBody()) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textDivHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806E480)) return;
    const saved_lr = rt.r[14];
    const count: i32 = @bitCast(rt.r[0]);
    const n: u32 = abi.read8(abi.read32(abi.read32(0x0806E4B4)) +% 0x8);
    rt.r[0] = 0xF0 -% n *% 0x32;
    rt.r[1] = n +% 1;
    if (!math.divSigned32Call(0x0806E49B)) return;
    const step = rt.r[0];
    if (count > 0) {
        var acc = step;
        var rem = count;
        while (rem != 0) : (rem -= 1) {
            acc = acc +% 0x32 +% step;
        }
        rt.r[0] = acc;
    }
    rt.recompReturn(saved_lr);
}

pub fn textStateFlagHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806E8B0)) return;
    const target = rt.r[0];
    const flag = abi.read8(abi.read32(abi.read32(0x0806E8C8)) +% 0x34);
    if (flag != 0) {
        abi.write32(target +% 0x34, 0);
        abi.write32(target +% 0x38, 2);
    } else {
        abi.write32(target +% 0x34, 0);
        abi.write32(target +% 0x38, @as(u32, 0) -% 2);
    }
    abi.retLr();
}

pub fn textAllocProcAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0806E95C)) return;
    const saved_lr = rt.r[14];
    rt.r[2] = abi.read32(0x0806E988);
    rt.r[0] = 0xB0;
    rt.r[1] = 0x8;
    rt.r[3] = 0x0;
    if (!hw.drawDispatchCall(0x0806E96B)) return;
    rt.r[0] = abi.read32(0x0806E98C);
    if (!proc.allocProcSlotCall(0x0806E971)) return;
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) == -1) {
        rt.r[0] = abi.read8(abi.read32(0x0806E990));
        if (!proc.clearProcSlotCall(0x0806E985)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textPlaySfxAndUploadTagsAbi() callconv(.c) void {
    if (!abi.enter(0x0806F0CC)) return;
    const saved_lr = rt.r[14];
    const ptr = abi.read32(abi.read32(0x0806F0E8)) +% 0x36;
    const val: i8 = @bitCast(abi.read8(ptr));
    if ((@as(u8, @bitCast(val)) & 1) == 0) {
        const half: i32 = @divTrunc(@as(i32, val), 2);
        rt.r[0] = @bitCast(half);
        rt.r[1] = abi.read16(abi.read32(abi.read32(0x0806F108)) +% 0x2);
        rt.r[2] = 0x1;
        if (!abi.call(textModUploadCoTagsAbi, 0x0806F103)) return;
    } else {
        if (!abi.call(textPlaySfxCallbackBAbi, 0x0806F0E5)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textRunPanelFlowChainAbi() callconv(.c) void {
    if (!abi.enter(0x0806F538)) return;
    const saved_lr = rt.r[14];
    const state_val: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x0806F550)) +% 0x26));
    if (state_val == 0) {
        if (!abi.call(textRunPanelFlagFlowAAbi, 0x0806F559)) return;
    } else if (state_val == 1) {
        if (!abi.call(textRunPanelFlagFlowBAbi, 0x0806F55F)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textSpawnProcHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806FD00)) return;
    var idx: i32 = @bitCast(rt.r[3]);
    const limit: i32 = @bitCast(rt.r[4]);
    var entered = (rt.CPU_N == rt.CPU_V);
    while (!entered) {
        if (@as(i8, @bitCast(abi.read8(rt.r[2] +% @as(u32, @bitCast(idx))))) == 0) break;
        idx += 1;
        entered = (idx >= limit);
    }
    rt.r[3] = @bitCast(idx);
    if (idx == abi.read8(abi.read32(rt.r[7]))) {
        rt.r[0] = abi.read32(0x0806FD28);
        rt.r[1] = 0x4;
        if (!proc.spawnProcCall(0x0806FD1F)) return;
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textUpdatePanelAndSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0806FD2C)) return;
    const saved_lr = rt.r[14];
    const state_val: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x0806FD44)) +% 0x26));
    if (state_val == 0) {
        if (!abi.call(textUpdateWindowFlagsAndQueueAbi, 0x0806FD4D)) return;
    } else if (state_val == 1) {
        if (!abi.call(textSpawnPanelWithModAndSfxAbi, 0x0806FD53)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textCommitPanelFlowAbi() callconv(.c) void {
    if (!abi.enter(0x0806FD58)) return;
    const saved_lr = rt.r[14];
    const flag = abi.read8(abi.read32(abi.read32(0x0806FD6C)) +% 0x24);
    if (flag != 0) {
        if (!abi.call(textUpdatePanelAndSpawnAbi, 0x0806FD75)) return;
    } else {
        if (!abi.call(textRunPanelFlowChainAbi, 0x0806FD6B)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textKillOverlayAndResetWinAbi() callconv(.c) void {
    if (!abi.enter(0x08070248)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(ui.screens.uiEndProc6A8F0Abi, 0x0807024F)) return;
    if (abi.read8(abi.read32(0x08070264)) == 0) {
        if (!abi.call(textWindowStateHelperAbi, 0x0807025B)) return;
        rt.r[0] = abi.read32(0x08070268);
        if (!proc.killProcByCallbackCall(0x08070261)) return;
    }
    rt.recompReturn(saved_lr);
}

fn runClearProcSlotEFGBody() bool {
    const step: i32 = @bitCast(abi.read32(rt.r[4] +% 0x34) +% abi.read32(rt.r[4] +% 0x38));
    abi.write32(rt.r[4] +% 0x34, @bitCast(step));
    const y: i32 = @bitCast(abi.read32(rt.r[4] +% 0x24) +% @as(u32, @bitCast(step)));
    abi.write32(rt.r[4] +% 0x24, @bitCast(y));
    if (y > 0xF0) {
        rt.r[0] = abi.read8(abi.read32(0x08070638));
        if (!proc.clearProcSlotCall(0x08070623)) return false;
    }
    if (@as(i32, @bitCast(abi.read32(rt.r[4] +% 0x24))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08070638));
        if (!proc.clearProcSlotCall(0x08070631)) return false;
    }
    return true;
}

pub fn textClearProcSlotEAbi() callconv(.c) void {
    if (!abi.enter(0x08070604)) return;
    if (!runClearProcSlotEFGBody()) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textClearProcSlotFAbi() callconv(.c) void {
    if (!abi.enter(0x08070606)) return;
    if (!runClearProcSlotEFGBody()) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textClearProcSlotGAbi() callconv(.c) void {
    if (!abi.enter(0x08070608)) return;
    if (!runClearProcSlotEFGBody()) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textClearProcSlotHAbi() callconv(.c) void {
    if (!abi.enter(0x08070B5C)) return;
    const saved_lr = rt.r[14];
    const slot_ptr = rt.r[0] +% 0x44;
    const prev: i16 = @bitCast(abi.read16(slot_ptr));
    abi.write16(abi.read32(0x08070B80), @bitCast(prev));
    const next = prev +% 1;
    abi.write16(slot_ptr, @bitCast(next));
    if (next > 0x10) {
        rt.r[0] = abi.read8(abi.read32(0x08070B84));
        if (!proc.clearProcSlotCall(0x08070B7B)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textFadePaletteClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070ED0)) return;
    const saved_lr = rt.r[14];
    const timer_ptr = rt.r[0] +% 0x44;
    if (!abi.call(hw.fadePaletteChannels, 0x08070ED9)) return;
    if (!abi.call(hw.flushShadowPalette, 0x08070EDD)) return;
    const next: u16 = @truncate(abi.read16(timer_ptr) -% 1);
    abi.write16(timer_ptr, next);
    if (next == 0) {
        rt.r[0] = abi.read8(abi.read32(0x08070EF8));
        if (!proc.clearProcSlotCall(0x08070EF3)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textClearProcSlotIAbi() callconv(.c) void {
    if (!abi.enter(0x08070F98)) return;
    const saved_lr = rt.r[14];
    const timer_ptr = rt.r[0] +% 0x44;
    const cur = abi.read16(timer_ptr);
    abi.write16(abi.read32(0x08070FC8), @truncate(cur));
    if ((abi.read32(abi.read32(0x08070FCC)) & 0x3) == 0) {
        abi.write16(timer_ptr, @truncate(cur -% 1));
    }
    if (@as(i16, @bitCast(@as(u16, @truncate(abi.read16(timer_ptr))))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08070FD0));
        if (!proc.clearProcSlotCall(0x08070FC5)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textSwitchBgmClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070FD8)) return;
    const saved_lr = rt.r[14];
    const timer_ptr = rt.r[0] +% 0x42;
    const cur: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr))));
    if (cur == 0) {
        rt.r[0] = 0xC8;
        if (!abi.call(sound.switchBgmAndSyncVolume, 0x08070FF5)) return;
        rt.r[0] = abi.read8(abi.read32(0x08071000));
        if (!proc.clearProcSlotCall(0x08070FFD)) return;
    } else {
        abi.write16(timer_ptr, @bitCast(cur -% 1));
    }
    rt.recompReturn(saved_lr);
}

pub fn textClearProcSlotKAbi() callconv(.c) void {
    if (!abi.enter(0x08071A24)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const timer_ptr = proc_ptr +% 0x44;
    const next: u16 = @truncate(abi.read16(timer_ptr) -% 1);
    abi.write16(timer_ptr, next);
    abi.write16(abi.read32(0x08071A60), next);
    if (next == 0) {
        abi.write8(abi.read32(0x08071A64), 0);
        abi.write8(abi.read32(0x08071A68), 0);
        abi.write8(abi.read32(0x08071A6C), 0xF0);
        abi.write8(abi.read32(0x08071A70), @truncate(abi.read32(proc_ptr +% 0x28) +% 0x18));
        rt.r[0] = abi.read8(abi.read32(0x08071A74));
        if (!proc.clearProcSlotCall(0x08071A5B)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textRegisterIrqSpriteSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x08071A78)) return;
    const saved_lr = rt.r[14];
    var v: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(0x08071AB0))));
    if (v < 0) v += 3;
    abi.write16(abi.read32(0x08071AAC), @truncate(@as(u32, @bitCast(v >> 2))));
    const neg = @as(u32, 0) -% abi.read32(abi.read32(0x08071AB8));
    abi.write16(abi.read32(0x08071AB4), @truncate(((neg << 1) +% neg) << 3));
    rt.r[0] = 0x34;
    if (!abi.call(battle.fx.linkFxSpriteSlotWriteAbi, 0x08071AA3)) return;
    rt.r[0] = abi.read32(0x08071ABC);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08071AA9)) return;
    rt.recompReturn(saved_lr);
}

pub fn textRegisterIrqSpriteSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x08071AC0)) return;
    const saved_lr = rt.r[14];
    var v: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(0x08071AF8))));
    if (v < 0) v += 3;
    abi.write16(abi.read32(0x08071AFC), @truncate(0x70 -% @as(u32, @bitCast(v >> 2))));
    const val = abi.read32(abi.read32(0x08071B04));
    abi.write16(abi.read32(0x08071B00), @truncate(((val << 1) +% val) << 3));
    rt.r[0] = 0x6C;
    if (!abi.call(battle.fx.linkFxSpriteSlotWriteAbi, 0x08071AED)) return;
    rt.r[0] = abi.read32(0x08071B08);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08071AF3)) return;
    rt.recompReturn(saved_lr);
}

pub fn textRegisterIrqSpriteSlotCAbi() callconv(.c) void {
    if (!abi.enter(0x08071B0C)) return;
    const saved_lr = rt.r[14];
    var v: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(0x08071B40))));
    if (v < 0) v += 3;
    abi.write16(abi.read32(0x08071B44), @truncate(@as(u32, @bitCast(v >> 2))));
    const neg = @as(u32, 0) -% abi.read32(abi.read32(0x08071B4C));
    abi.write16(abi.read32(0x08071B48), @truncate(((neg << 1) +% neg) << 3));
    rt.r[0] = 0xA0;
    if (!abi.call(battle.fx.linkFxSpriteSlotWriteAbi, 0x08071B37)) return;
    rt.r[0] = abi.read32(0x08071B50);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08071B3D)) return;
    rt.recompReturn(saved_lr);
}

pub fn textDrawEntryDirectAbi() callconv(.c) void {
    if (!abi.enter(0x0806E044)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const idx = rt.r[2];
    const flag = abi.read8(abi.read32(abi.read32(0x0806E05C)) +% 0x9 +% idx);
    const tile = if (flag != 2) (idx << 3) +% abi.read32(0x0806E090) else abi.read32(0x0806E060);
    rt.r[0] = (x +% 0x1FA) & 0x1FF;
    rt.r[1] = y & 0xFF;
    rt.r[2] = abi.read32(0x0806E094);
    rt.r[3] = @as(u16, @truncate(tile));
    if (!hw.drawDispatchCall(0x0806E089)) return;
    rt.recompReturn(saved_lr);
}

pub fn textSyncInputClearAAbi() callconv(.c) void {
    if (!abi.enter(0x0806E180)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x26) -% 1)));
    abi.write16(proc_ptr +% 0x26, @bitCast(next));
    const offset = abi.read16(abi.read32(0x0806E1CC) +% @as(u32, @bitCast(@as(i32, next) << 1)));
    abi.write16(proc_ptr +% 0x2A, @truncate(offset +% 0x24));
    rt.r[0] = proc_ptr;
    if (!abi.call(ui.dialogs.uiDlgCursorUpdate8Abi, 0x0806E1A1)) return;
    if (@as(i16, @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x26))))) == 0) {
        const ptr = abi.read32(abi.read32(0x0806E1D0)) +% 0x2D;
        abi.write8(ptr, @truncate(abi.read8(ptr) -% 1));
        if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E1B9)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806E1D4));
        if (!proc.clearProcSlotCall(0x0806E1C1)) return;
        abi.write16(proc_ptr +% 0x2A, 0x24);
    }
    rt.recompReturn(saved_lr);
}

pub fn textSyncInputClearBAbi() callconv(.c) void {
    if (!abi.enter(0x0806E1D8)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x26) -% 1)));
    abi.write16(proc_ptr +% 0x26, @bitCast(next));
    const idx_u32: u32 = @bitCast((@as(i32, 0xB) -% @as(i32, next)) << 1);
    const offset = abi.read16(abi.read32(0x0806E228) +% idx_u32);
    abi.write16(proc_ptr +% 0x2A, @truncate(offset +% 0x24));
    rt.r[0] = proc_ptr;
    if (!abi.call(ui.dialogs.uiDlgCursorUpdate8Abi, 0x0806E1FD)) return;
    if (@as(i16, @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x26))))) == 0) {
        const ptr = abi.read32(abi.read32(0x0806E22C)) +% 0x2D;
        abi.write8(ptr, @truncate(abi.read8(ptr) -% 1));
        if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E215)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806E230));
        if (!proc.clearProcSlotCall(0x0806E21D)) return;
        abi.write16(proc_ptr +% 0x2A, 0x40);
    }
    rt.recompReturn(saved_lr);
}

fn runSyncInputClearTableStep(
    table_pool: u32,
    state_pool: u32,
    slot_pool: u32,
    comptime cursor_ret_addr: u32,
    comptime reset_ret_addr: u32,
    comptime clear_ret_addr: u32,
) void {
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const delay: i16 = @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x24))));
    if (delay != 0) {
        abi.write16(proc_ptr +% 0x24, @bitCast(delay -% 1));
        rt.recompReturn(saved_lr);
        return;
    }
    const step: i16 = @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x26))));
    const base = abi.read16(proc_ptr +% 0x38);
    const offset = abi.read16(abi.read32(table_pool) +% @as(u32, @bitCast(@as(i32, step) << 1)));
    abi.write16(proc_ptr +% 0x2A, @truncate(base +% offset));
    rt.r[0] = proc_ptr;
    if (!abi.call(ui.dialogs.uiDlgCursorUpdate8Abi, cursor_ret_addr)) return;
    const next_step: i16 = @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x26) -% 1)));
    abi.write16(proc_ptr +% 0x26, @bitCast(next_step));
    if (next_step < 0) {
        const ptr = abi.read32(abi.read32(state_pool)) +% 0x2D;
        abi.write8(ptr, @truncate(abi.read8(ptr) -% 1));
        if (!abi.call(state.link.resetLinkInputSyncBuffers, reset_ret_addr)) return;
        rt.r[0] = abi.read8(abi.read32(slot_pool));
        if (!proc.clearProcSlotCall(clear_ret_addr)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textSyncInputClearCAbi() callconv(.c) void {
    if (!abi.enter(0x0806E24C)) return;
    runSyncInputClearTableStep(0x0806E2A4, 0x0806E2A8, 0x0806E2AC, 0x0806E279, 0x0806E295, 0x0806E29D);
}

pub fn textSyncInputClearDAbi() callconv(.c) void {
    if (!abi.enter(0x0806E338)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const step: u16 = @truncate(abi.read16(proc_ptr +% 0x3A) +% abi.read16(proc_ptr +% 0x3C));
    abi.write16(proc_ptr +% 0x3A, step);
    const y: i16 = @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x2A) +% step)));
    abi.write16(proc_ptr +% 0x2A, @bitCast(y));
    if (y > 0xA0) {
        const ptr = abi.read32(abi.read32(0x0806E378)) +% 0x2D;
        abi.write8(ptr, @truncate(abi.read8(ptr) -% 1));
        if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806E363)) return;
        rt.r[0] = abi.read8(abi.read32(0x0806E37C));
        if (!proc.clearProcSlotCall(0x0806E36B)) return;
    }
    rt.r[0] = proc_ptr;
    if (!abi.call(ui.dialogs.uiDlgCursorUpdate8Abi, 0x0806E371)) return;
    rt.recompReturn(saved_lr);
}

pub fn textSyncInputClearEAbi() callconv(.c) void {
    if (!abi.enter(0x0806E39C)) return;
    runSyncInputClearTableStep(0x0806E3F4, 0x0806E3F8, 0x0806E3FC, 0x0806E3C9, 0x0806E3E5, 0x0806E3ED);
}

pub fn textSyncInputClearFAbi() callconv(.c) void {
    if (!abi.enter(0x0806E41C)) return;
    runSyncInputClearTableStep(0x0806E474, 0x0806E478, 0x0806E47C, 0x0806E449, 0x0806E465, 0x0806E46D);
}

pub fn textDrawAndClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x0806E8D8)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const step = abi.read32(proc_ptr +% 0x34) +% abi.read32(proc_ptr +% 0x38);
    abi.write32(proc_ptr +% 0x34, step);
    const x = abi.read32(proc_ptr +% 0x24) +% step;
    abi.write32(proc_ptr +% 0x24, x);
    const mask = abi.read32(0x0806E924);
    rt.r[0] = (x +% 0x200) & mask;
    rt.r[1] = (abi.read32(proc_ptr +% 0x28) +% (mask -% 0xFF)) & 0xFF;
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x0806E909)) return;
    if (abi.read32(proc_ptr +% 0x24) +% 0x30 > 0x120) {
        rt.r[0] = abi.read8(abi.read32(0x0806E928));
        if (!proc.clearProcSlotCall(0x0806E91D)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textUploadCoTagsWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0806F074)) return;
    const saved_lr = rt.r[14];
    const base_ptr_addr = abi.read32(0x0806F0C4);
    var table_ptr = abi.read32(0x0806F0C8);
    var idx: i32 = 0;
    const count: i32 = abi.read8(abi.read32(base_ptr_addr) +% 0x8);
    while (idx < count) : ({
        idx += 1;
        table_ptr +%= 0x14;
    }) {
        const ctx = abi.read32(base_ptr_addr);
        const slot_flag: i8 = @bitCast(abi.read8(ctx +% 0x74 +% @as(u32, @bitCast(idx))));
        if (slot_flag == 0) {
            const active_idx: i32 = @as(i8, @bitCast(abi.read8(ctx +% 0x25)));
            rt.r[0] = @bitCast(idx);
            rt.r[1] = abi.read16(table_ptr +% 0x2);
            rt.r[2] = if (idx == active_idx) 1 else 0;
            if (!abi.call(textModUploadCoTagsAbi, 0x0806F0B1)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn textPlaySfxQueueCAbi() callconv(.c) void {
    if (!abi.enter(0x0806F8FC)) return;
    var z_flag = rt.CPU_Z;
    while (true) {
        if (!z_flag) {
            rt.r[0] = rt.r[4];
            if (!abi.call(textAudioCueHelperAbi, 0x0806F905)) return;
            if (!sound.playSfxCall(0x66, 0x0806F90B)) return;
            break;
        }
        rt.r[2] +%= 0x14;
        rt.r[5] +%= 4;
        rt.r[4] +%= 1;
        rt.r[1] = rt.r[6];
        const count: i32 = abi.read8(abi.read32(rt.r[1]) +% 0x8);
        if (@as(i32, @bitCast(rt.r[4])) >= count) break;

        rt.r[3] = abi.read32(rt.r[1]);
        const slot_val: i8 = @bitCast(abi.read8(rt.r[3] +% 0x74 +% rt.r[4]));
        if (slot_val == 0 and (abi.read16(rt.r[2] +% 0x4) & 0x1) != 0) {
            const obj = abi.read32(rt.r[3] +% 0x48 +% rt.r[5]);
            const x: i32 = @bitCast(rt.sext16(abi.read16(obj +% 0x28)));
            const y: i32 = @bitCast(rt.sext16(abi.read16(obj +% 0x2A)));
            const extra = abi.read8(rt.r[3] +% 0x11 +% rt.r[4]) << 2;
            rt.r[0] = rt.r[4];
            rt.r[1] = @bitCast(x +% 1);
            rt.r[2] = @as(u32, @bitCast(y)) +% extra +% 8;
            if (!abi.call(ui.world_map.uiDlgProcSpawn16Abi, 0x0806F8D7)) return;
            if (!sound.playSfxCall(0x71, 0x0806F8DD)) return;
            break;
        }
        if (abi.read8(abi.read32(rt.r[6]) +% 0x74 +% rt.r[4]) == 1) {
            z_flag = (abi.read16(rt.r[2] +% 0x4) & 0x2) == 0;
        } else {
            z_flag = true;
        }
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textPanelStateNoopAbi() callconv(.c) void {
    if (!abi.enter(0x0806F924)) return;
    const proc_ptr = rt.r[0];
    const base_ptr_addr = abi.read32(0x0806F968);
    const count: i32 = abi.read8(abi.read32(base_ptr_addr) +% 0x8);
    var i: i32 = 0;
    while (i < count) : (i += 1) {
        abi.write8(abi.read32(base_ptr_addr) +% 0x74 +% @as(u32, @bitCast(i)), 0);
    }
    abi.write16(proc_ptr +% 0x26, 0x24);
    abi.write8(abi.read32(base_ptr_addr) +% 0x35, 0);
    const ptr = abi.read32(base_ptr_addr) +% 0x2D;
    abi.write8(ptr, @truncate(abi.read8(ptr) +% 1));
    abi.retLr();
}

pub fn textAllocPanelAndPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x0806FA18)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const step: i16 = @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x26) -% 1)));
    abi.write16(proc_ptr +% 0x26, @bitCast(step));
    if (step == 6) {
        rt.r[0] = abi.read32(0x0806FA74);
        if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x0806FA31)) return;
    }
    if (@as(u16, @bitCast(step)) == 3) {
        if (!sound.playSfxCall(0x67, 0x0806FA3D)) return;
        if (!abi.call(textAllocProcAndClearPanelAbi, 0x0806FA41)) return;
        if (!abi.call(link.linkInputSyncResetAndSpawnAbi, 0x0806FA45)) return;
        abi.write8(abi.read32(abi.read32(0x0806FA78)) +% 0x34, 0);
        rt.recompReturn(saved_lr);
        return;
    }
    if (@as(i16, @bitCast(@as(u16, @truncate(abi.read16(proc_ptr +% 0x26))))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x0806FA7C));
        if (!proc.clearProcSlotCall(0x0806FA5F)) return;
        const ptr = abi.read32(abi.read32(0x0806FA78)) +% 0x2D;
        abi.write8(ptr, @truncate(abi.read8(ptr) -% 1));
        if (!abi.call(state.link.resetLinkInputSyncBuffers, 0x0806FA6F)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textInvokeR6ClearPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0806FB00)) return;
    rt.r[0] = abi.read32(0x0806FB40);
    if (!abi.call(battle.fx.linkFxPanelClearSlotAbi, 0x0806FB07)) return;
    abi.write8(abi.read32(abi.read32(0x0806FB44)) +% 0x26, 0);

    const ctx1 = abi.read32(0x0806FB4C);
    for ([_]u32{ 0x0806FB48, 0x0806FB50, 0x0806FB54 }, [_]u32{ 0x0806FB1B, 0x0806FB23, 0x0806FB2B }) |pool, ret_addr| {
        rt.r[0] = abi.read32(pool);
        rt.r[1] = ctx1;
        switch (ret_addr) {
            0x0806FB1B => if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806FB1B)) return,
            0x0806FB23 => if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806FB23)) return,
            0x0806FB2B => if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806FB2B)) return,
            else => unreachable,
        }
    }

    const ctx2 = abi.read32(0x0806FB5C);
    rt.r[0] = abi.read32(0x0806FB58);
    rt.r[1] = ctx2;
    if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806FB35)) return;
    rt.r[0] = abi.read32(0x0806FB60);
    rt.r[1] = ctx2;
    if (!abi.call(battle.fx.linkFxInvokeViaR6Abi, 0x0806FB3D)) return;

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textDrawDualObjAttrAbi() callconv(.c) void {
    if (!abi.enter(0x0806FD78)) return;
    const saved_lr = rt.r[14];
    const obj = abi.read32(abi.read32(abi.read32(0x0806FDDC)) +% 0x58 +% (rt.r[0] << 2));
    const flag = abi.read8(obj +% 0x47);
    const val = abi.read8(obj +% 0x48);
    if (flag == 1 or val != 0) {
        rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(obj +% 0x28)))) +% 0x9);
        rt.r[1] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(obj +% 0x2A)))) -% 0x10);
        if (!abi.call(ui.fx.linkObjAttrDrawDispatchAAbi, 0x0806FDAB)) return;
    }
    const max_val = abi.read8(obj +% 0x4B) -% 1;
    if (flag == 1 or @as(i32, val) < @as(i32, max_val)) {
        rt.r[0] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(obj +% 0x28)))) +% 0x9);
        rt.r[1] = @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(obj +% 0x2A)))) +% 0x1F);
        if (!abi.call(ui.fx.linkObjAttrDrawDispatchBAbi, 0x0806FDD7)) return;
    }
    rt.recompReturn(saved_lr);
}

fn runPlaySfxCueTail() bool {
    const input = abi.read32(rt.r[1]);
    const held = abi.read16(input +% 0x2);
    if ((held & 0x10) != 0) {
        if (rt.r[4] != 6) {
            rt.r[4] +%= 1;
        } else if (held == abi.read16(input +% 0x4)) {
            rt.r[4] = 0;
        }
    }
    const ctx = abi.read32(rt.r[6]);
    const cur: i32 = @as(i8, @bitCast(abi.read8(ctx +% 0x37)));
    if (@as(i32, @bitCast(rt.r[4])) != cur) {
        abi.write16(ctx +% 0x2A, 0);
        if (!sound.playSfxCall(0x64, 0x0806FE4D)) return false;
    }
    abi.write8(abi.read32(rt.r[6]) +% 0x37, @truncate(rt.r[4]));
    return true;
}

fn runPlaySfxCueFromB() bool {
    rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% 0x37));
    rt.r[1] = abi.read32(0x0806FE10);
    const input = abi.read32(rt.r[1]);
    const held = abi.read16(input +% 0x2);
    rt.r[6] = rt.r[2];
    if ((held & 0x20) != 0) {
        if (rt.r[4] != 0) {
            rt.r[4] -%= 1;
        } else if (held == abi.read16(input +% 0x4)) {
            rt.r[4] = 6;
        }
    }
    return runPlaySfxCueTail();
}

pub fn textPlaySfxCueAAbi() callconv(.c) void {
    if (!abi.enter(0x0806FDE0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[2] = abi.read32(0x0806FE0C);
    rt.r[0] = abi.read32(rt.r[2]);
    if (!runPlaySfxCueFromB()) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textPlaySfxCueBAbi() callconv(.c) void {
    if (!abi.enter(0x0806FDE6)) return;
    if (!runPlaySfxCueFromB()) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textPlaySfxCueCAbi() callconv(.c) void {
    if (!abi.enter(0x0806FE08)) return;
    if (!runPlaySfxCueTail()) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textPlaySfxCueDAbi() callconv(.c) void {
    if (!abi.enter(0x0806FE12)) return;
    rt.r[4] -%= 1;
    if (!runPlaySfxCueTail()) return;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textDialogTailStateAbi() callconv(.c) void {
    if (!abi.enter(0x0806FF10)) return;
    const base_ptr_addr = abi.read32(0x0806FF50);
    const ctx = abi.read32(base_ptr_addr);
    var i: u32 = 0;
    while (i <= 6) : (i += 1) {
        abi.write8(abi.read32(ctx +% 0x58 +% (i << 2)) +% 0x46, 0);
    }
    const sel: i32 = @as(i8, @bitCast(abi.read8(ctx +% 0x37)));
    abi.write8(abi.read32(ctx +% 0x58 +% @as(u32, @bitCast(sel << 2))) +% 0x46, 1);
    abi.retLr();
}

pub fn textFlushShadowPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x08070094)) return;
    const saved_lr = rt.r[14];
    const tick = abi.read32(abi.read32(0x080700E8));
    var v = tick & 0x1F;
    if (@as(i32, @bitCast(v)) > 0xF) v = 0x1F -% v;
    const pal = abi.read32(0x080700EC);
    const ch = v +% 0xA;
    const rgb = (ch << 10) +% (ch << 5) +% ch;
    abi.write16(pal +% 0x290, @truncate(rgb));
    const idx = ((tick >> 1) & 0xF) +% 0x20;
    const color = abi.read16(abi.read32(0x080700F0) +% (idx << 1));
    abi.write16(pal +% abi.read32(0x080700F4), @truncate(color));
    abi.write16(pal +% abi.read32(0x080700F8), @truncate(color));
    if (!abi.call(hw.flushShadowPalette, 0x080700E1)) return;
    rt.recompReturn(saved_lr);
}

pub fn textCommitPanelAndFlushPalAbi() callconv(.c) void {
    if (!abi.enter(0x080701B8)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(textFlushShadowPaletteAbi, 0x080701BF)) return;
    const ctx = abi.read32(abi.read32(0x080701E4));
    if (abi.read8(ctx +% 0x2D) == 0 and abi.read8(abi.read32(0x080701E8)) != 1) {
        if (abi.read8(ctx +% 0x34) == 1) {
            if (!abi.call(textCommitPanelFlowAbi, 0x080701E3)) return;
        } else {
            if (!abi.call(textDialogTrigAllocAndDrawAbi, 0x080701F1)) return;
        }
        if (!abi.call(textWinOverlayFillAndKillAAbi, 0x080701F5)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textClearDialogOverlayAndKillAbi() callconv(.c) void {
    if (!abi.enter(0x080701F8)) return;
    const saved_lr = rt.r[14];
    if (abi.read8(abi.read32(0x0807020C)) == 0) {
        if (!sound.playSfxCall(0x71, 0x08070217)) return;
    } else {
        if (!sound.playSfxCall(0x66, 0x0807020B)) return;
    }
    rt.r[0] = @as(u32, 0) -% 2;
    if (!abi.call(ui.fx.linkDialogAllocAndClearAbi, 0x0807021F)) return;
    if (!abi.call(ui.world_map.uiDlgDispatchStep3Abi, 0x08070223)) return;
    if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08070227)) return;
    rt.r[13] -%= 0x8;
    abi.write32(rt.r[13] +% 0x0, 0x2);
    abi.write32(rt.r[13] +% 0x4, 0xBA << 1);
    rt.r[0] = abi.read32(0x08070244);
    rt.r[1] = 0x3;
    rt.r[2] = 0x11;
    rt.r[3] = 0x1A;
    if (!hw.fillTileRectCall(0x0807023D)) {
        rt.r[13] +%= 0x8;
        return;
    }
    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

pub fn textDivAndClearProcSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08070370)) return;
    const saved_lr = rt.r[14];
    const ptr = rt.r[0] +% 0x42;
    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(ptr) -% 1)));
    abi.write16(ptr, @bitCast(next));
    rt.r[0] = @bitCast(@as(i32, next));
    rt.r[1] = 3;
    if (!math.divSigned32Call(0x08070385)) return;
    var q: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    if (q > 0x10) q = 0x10;
    abi.write16(abi.read32(0x080703A8), @bitCast(q));
    if (next == 0) {
        rt.r[0] = abi.read8(abi.read32(0x080703AC));
        if (!proc.clearProcSlotCall(0x080703A1)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textClearProcSlotCAbi() callconv(.c) void {
    if (!abi.enter(0x0807042C)) return;
    const saved_lr = rt.r[14];
    const slot_ptr = rt.r[0] +% 0x44;
    const step: i32 = @bitCast(rt.sext16(abi.read16(slot_ptr)));
    const table = abi.read32(0x08070478);
    const val: i32 = @bitCast(rt.sext16(abi.read16(table +% @as(u32, @bitCast(step << 1)))));
    abi.write8(abi.read32(0x0807047C), 0);
    abi.write8(abi.read32(0x08070480), @truncate(@as(u32, @bitCast(@as(i32, 0x30) -% val))));
    abi.write8(abi.read32(0x08070484), 0xF0);
    abi.write8(abi.read32(0x08070488), @truncate(@as(u32, @bitCast(val +% 0x30))));
    if (step >= 0x34) {
        rt.r[0] = abi.read8(abi.read32(0x0807048C));
        if (!proc.clearProcSlotCall(0x0807046B)) return;
    }
    abi.write16(slot_ptr, @truncate(@as(u32, @bitCast(step +% 1))));
    rt.recompReturn(saved_lr);
}

pub fn textDivDrawAndClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070490)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const slot_ptr = proc_ptr +% 0x44;
    const rem: i32 = @bitCast(rt.sext16(abi.read16(slot_ptr)));
    rt.r[0] = @bitCast(@as(i32, 0xC) -% rem);
    rt.r[1] = 3;
    if (!math.divSigned32Call(0x080704A7)) return;
    const offset = rt.r[0];
    const target = abi.read32(proc_ptr +% 0x20);
    const mask = abi.read32(0x08070500);
    rt.r[0] = (abi.read32(target +% 0x24) +% (offset +% 0x200)) & mask;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(abi.read32(target +% 0x28) +% offset))))));
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    rt.r[3] = abi.read16(proc_ptr +% 0x40);
    if (!hw.drawDispatchCall(0x080704CD)) return;
    const cur: i16 = @bitCast(@as(u16, @truncate(abi.read16(slot_ptr))));
    if (cur != 0) {
        abi.write16(slot_ptr, @bitCast(cur -% 1));
    }
    const x: i32 = @bitCast(abi.read32(target +% 0x24));
    if (x > 0xF0) {
        rt.r[0] = abi.read8(abi.read32(0x08070504));
        if (!proc.clearProcSlotCall(0x080704EB)) return;
    }
    if (@as(i32, @bitCast(abi.read32(target +% 0x24))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08070504));
        if (!proc.clearProcSlotCall(0x080704FB)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textDrawDispatchClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x080705CC)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const mask = abi.read32(0x08070604);
    rt.r[0] = (abi.read32(proc_ptr +% 0x24) +% 0x200) & mask;
    rt.r[1] = rt.sext16(abi.read16(proc_ptr +% 0x28));
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    rt.r[3] = abi.read16(proc_ptr +% 0x40);
    if (!hw.drawDispatchCall(0x080705EF)) return;
    const timer_ptr = proc_ptr +% 0x42;
    const cur: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr))));
    if (cur != 0) {
        abi.write16(timer_ptr, @bitCast(cur -% 1));
    } else {
        const saved_r4 = rt.r[4];
        rt.r[4] = proc_ptr;
        defer rt.r[4] = saved_r4;
        if (!runClearProcSlotEFGBody()) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textClearProcSlotDAbi() callconv(.c) void {
    if (!abi.enter(0x08070602)) return;
    if (!runClearProcSlotEFGBody()) return;
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textModDrawAndClearProcEAbi() callconv(.c) void {
    if (!abi.enter(0x0807070E)) return;
    const x: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.sext16(abi.read16(rt.r[1] +% (rt.r[0] << 1))) +% 0x28))));
    const saved_r8 = rt.r[2];
    abi.write32(rt.r[7] +% 0x24, @bitCast(x));

    var base_y: i32 = @bitCast(rt.sext16(abi.read16(rt.r[1] +% @as(u32, @bitCast(@as(i32, @bitCast(rt.sext16(abi.read16(saved_r8)))) << 1)))));
    base_y = @divTrunc(base_y, 2);
    const slot_idx = abi.read16(rt.r[7] +% 0x1C);
    const tbl_y = abi.read16(abi.read32(0x080707A4) +% (slot_idx << 1));
    const y_sum = tbl_y +% @as(u32, @bitCast(base_y));
    abi.write32(rt.r[7] +% 0x28, y_sum);

    rt.r[0] = y_sum;
    rt.r[1] = 0x4E;
    if (!math.modSigned32Call(0x08070747)) return;
    const mod_y: i32 = @bitCast(rt.r[0]);

    const obj_tbl = abi.read32(0x080707A8);
    rt.r[0] = @bitCast(x);
    rt.r[1] = @as(u32, @bitCast(mod_y -% 0x4E)) & 0xFF;
    rt.r[2] = abi.read32(obj_tbl +% (abi.read16(rt.r[7] +% 0x1C) << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08070767)) return;

    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(mod_y +% 0x4E))))))));
    rt.r[2] = abi.read32(obj_tbl +% (abi.read16(rt.r[7] +% 0x1C) << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x0807077F)) return;

    const rem: i16 = @bitCast(@as(u16, @truncate(abi.read16(saved_r8) -% 1)));
    abi.write16(saved_r8, @bitCast(rem));
    if (rem < 0) {
        rt.r[0] = abi.read8(abi.read32(0x080707AC));
        if (!proc.clearProcSlotCall(0x08070795)) return;
    }

    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn runSpawnProcEntryLoop(
    pool_proc: u32,
    pool_tbl1: u32,
    pool_tbl2: u32,
    pool_cb: u32,
    comptime spawn_ret_addr: u32,
    start_with_tbl1: bool,
) void {
    var read_tbl1 = start_with_tbl1;
    while (true) {
        if (read_tbl1) {
            const tbl1 = abi.read32(pool_tbl1);
            const idx1 = abi.read16(rt.r[5] +% 0x1C);
            abi.write32(rt.r[2] +% 0x38, rt.sext16(abi.read16(tbl1 +% (idx1 << 1))));
        }
        read_tbl1 = true;

        abi.write32(rt.r[2] +% 0x28, 0x70);
        const tbl2 = abi.read32(pool_tbl2);
        abi.write32(rt.r[2] +% 0x2C, rt.sext16(abi.read16(tbl2 +% (rt.r[4] << 1))));
        abi.write16(rt.r[2] +% 0x46, 0xFA);
        abi.write16(rt.r[2] +% 0x44, @truncate(rt.r[8]));
        abi.write32(rt.r[2] +% 0x3C, abi.read32(pool_cb));
        abi.write16(rt.r[2] +% 0x40, @truncate(rt.r[6]));
        rt.r[6] +%= 0x4;
        rt.r[4] +%= 0x1;
        if (@as(i32, @bitCast(rt.r[4])) > 3) break;

        rt.r[0] = abi.read32(pool_proc);
        rt.r[1] = 0x3;
        if (!proc.spawnProcCall(spawn_ret_addr)) return;
        rt.r[2] = rt.r[0];
        abi.write16(rt.r[2] +% 0x1C, @truncate(0x3 -% rt.r[4]));
        const idx = abi.read16(rt.r[5] +% 0x1C);
        abi.write32(rt.r[2] +% 0x24, rt.sext16(abi.read16(rt.r[7] +% (idx << 1))));
    }
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textSpawnProcEntryBAbi() callconv(.c) void {
    if (!abi.enter(0x08070804)) return;
    abi.write32(rt.r[2] +% 0x24, rt.sext16(abi.read16(rt.r[7] +% (rt.r[1] << 1))));
    runSpawnProcEntryLoop(0x08070854, 0x08070858, 0x0807085C, 0x08070860, 0x080707FB, true);
}

pub fn textSpawnProcEntryCAbi() callconv(.c) void {
    if (!abi.enter(0x08070806)) return;
    abi.write32(rt.r[2] +% 0x24, rt.sext16(abi.read16(rt.r[0] +% rt.r[7])));
    runSpawnProcEntryLoop(0x08070854, 0x08070858, 0x0807085C, 0x08070860, 0x080707FB, true);
}

pub fn textSpawnProcEntryDAbi() callconv(.c) void {
    if (!abi.enter(0x08070808)) return;
    abi.write32(rt.r[2] +% 0x24, rt.sext16(abi.read16(rt.r[0])));
    runSpawnProcEntryLoop(0x08070854, 0x08070858, 0x0807085C, 0x08070860, 0x080707FB, true);
}

pub fn textSpawnProcEntryEAbi() callconv(.c) void {
    if (!abi.enter(0x0807080A)) return;
    abi.write32(rt.r[2] +% 0x24, rt.sext16(abi.read16(rt.r[0] +% rt.r[3])));
    runSpawnProcEntryLoop(0x08070854, 0x08070858, 0x0807085C, 0x08070860, 0x080707FB, true);
}

pub fn textSpawnProcEntryFAbi() callconv(.c) void {
    if (!abi.enter(0x0807080E)) return;
    runSpawnProcEntryLoop(0x08070854, 0x08070858, 0x0807085C, 0x08070860, 0x080707FB, true);
}

pub fn textSpawnProcEntryGAbi() callconv(.c) void {
    if (!abi.enter(0x08070900)) return;
    runSpawnProcEntryLoop(0x08070950, 0x08070954, 0x08070958, 0x0807095C, 0x080708ED, true);
}

pub fn textSpawnProcEntryHAbi() callconv(.c) void {
    if (!abi.enter(0x08070906)) return;
    abi.write32(rt.r[2] +% 0x38, rt.sext16(abi.read16(rt.r[0] +% rt.r[1])));
    runSpawnProcEntryLoop(0x08070950, 0x08070954, 0x08070958, 0x0807095C, 0x080708ED, false);
}

pub fn textSpawnProcEntryIAbi() callconv(.c) void {
    if (!abi.enter(0x08070908)) return;
    abi.write32(rt.r[2] +% 0x38, rt.sext16(abi.read16(rt.r[0])));
    runSpawnProcEntryLoop(0x08070950, 0x08070954, 0x08070958, 0x0807095C, 0x080708ED, false);
}

pub fn textSpawnProcEntryJAbi() callconv(.c) void {
    if (!abi.enter(0x0807090A)) return;
    abi.write32(rt.r[2] +% 0x38, rt.sext16(abi.read16(rt.r[0] +% rt.r[1])));
    runSpawnProcEntryLoop(0x08070950, 0x08070954, 0x08070958, 0x0807095C, 0x080708ED, false);
}

pub fn textDrawBadgeClearProcAAbi() callconv(.c) void {
    if (!abi.enter(0x08070A0A)) return;
    rt.r[1] &= rt.r[0];
    const tbl = abi.read32(0x08070A64);
    rt.r[6] = tbl;
    rt.r[2] = abi.read32(tbl +% (abi.read16(rt.r[7] +% 0x1C) << 2));
    rt.r[0] = rt.r[5];
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08070A1F)) return;

    const y: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[4] +% 0x4E))));
    rt.r[0] = rt.r[5];
    rt.r[1] = @bitCast(y);
    rt.r[2] = abi.read32(tbl +% (abi.read16(rt.r[7] +% 0x1C) << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08070A37)) return;

    const timer_ptr = rt.r[8];
    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next <= 5) {
        abi.write32(rt.r[7] +% 0x34, rt.r[9]);
        rt.r[0] = abi.read8(abi.read32(0x08070A68));
        if (!proc.clearProcSlotCall(0x08070A53)) return;
    }

    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textModDrawBadgeClearProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070A6C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    rt.r[0] = abi.read32(proc_ptr +% 0x28);
    rt.r[1] = 0x4E;
    if (!math.modSigned32Call(0x08070A79)) return;
    const mod_y: i32 = @bitCast(rt.r[0]);

    const step = abi.read32(proc_ptr +% 0x34) +% abi.read32(proc_ptr +% 0x38);
    abi.write32(proc_ptr +% 0x34, step);
    const x = abi.read32(proc_ptr +% 0x24) +% step;
    abi.write32(proc_ptr +% 0x24, x);
    const wrapped_x = (x +% 0x200) & 0x1FF;

    const tbl = abi.read32(0x08070AE8);
    const obj = abi.read32(tbl +% (abi.read16(proc_ptr +% 0x1C) << 2));
    rt.r[0] = wrapped_x;
    rt.r[1] = @as(u32, @bitCast(mod_y -% 0x4E)) & 0xFF;
    rt.r[2] = obj;
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08070AAD)) return;

    rt.r[0] = wrapped_x;
    rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(@as(u32, @bitCast(mod_y +% 0x4E))))))));
    rt.r[2] = abi.read32(tbl +% (abi.read16(proc_ptr +% 0x1C) << 2));
    rt.r[3] = 0;
    if (!hw.drawDispatchCall(0x08070AC5)) return;

    const x_signed: i32 = @bitCast(abi.read32(proc_ptr +% 0x24));
    if (x_signed > 0xF0) {
        rt.r[0] = abi.read8(abi.read32(0x08070AEC));
        if (!proc.clearProcSlotCall(0x08070AD3)) return;
    }
    if (@as(i32, @bitCast(abi.read32(proc_ptr +% 0x24))) < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08070AEC));
        if (!proc.clearProcSlotCall(0x08070AE1)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textSpawnAndClearProcSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08070B88)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const ptr1 = abi.read32(0x08070BD8);
    abi.write16(ptr1, @truncate(abi.read16(ptr1) +% abi.read32(proc_ptr +% 0x34)));
    if ((abi.read32(abi.read32(0x08070BDC)) & 1) != 0) {
        const ptr2 = abi.read32(0x08070BE0);
        abi.write16(ptr2, @truncate(abi.read16(ptr2) +% abi.read32(proc_ptr +% 0x38)));
    }
    const timer_ptr = proc_ptr +% 0x42;
    if (abi.read16(timer_ptr) == 0x18) {
        rt.r[0] = abi.read32(0x08070BE4);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08070BBF)) return;
    }
    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08070BE8));
        if (!proc.clearProcSlotCall(0x08070BD3)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textBgAffineSpawnProcAbi() callconv(.c) void {
    if (!abi.enter(0x08070F0C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const scale: i32 = @bitCast(abi.read32(proc_ptr +% 0x30) +% abi.read32(proc_ptr +% 0x34));
    abi.write32(proc_ptr +% 0x30, @bitCast(scale));

    rt.r[13] -%= 0x14;
    const stack_ptr = rt.r[13];
    abi.write32(stack_ptr +% 0x0, 0xF0 << 7);
    abi.write32(stack_ptr +% 0x4, 0xA0 << 7);
    abi.write16(stack_ptr +% 0x8, 0x78);
    abi.write16(stack_ptr +% 0xA, 0x50);
    const half_scale: u16 = @truncate(@as(u32, @bitCast(@divTrunc(scale, 2))));
    abi.write16(stack_ptr +% 0xC, half_scale);
    abi.write16(stack_ptr +% 0xE, half_scale);
    abi.write16(stack_ptr +% 0x10, 0);

    rt.r[0] = stack_ptr;
    rt.r[1] = abi.read32(0x08070F70);
    rt.r[2] = 0x1;
    if (!abi.call(bios.bgAffineSetAbi, 0x08070F49)) {
        rt.r[13] +%= 0x14;
        return;
    }

    const timer_ptr = proc_ptr +% 0x42;
    const next: u16 = @truncate(abi.read16(timer_ptr) -% 1);
    abi.write16(timer_ptr, next);
    if (next == 0) {
        rt.r[0] = abi.read32(0x08070F74);
        rt.r[1] = 0;
        if (!proc.spawnProcCall(0x08070F61)) {
            rt.r[13] +%= 0x14;
            return;
        }
        abi.write32(proc_ptr +% 0x34, @as(u32, 0) -% 0x10);
    }
    rt.r[13] +%= 0x14;
    rt.recompReturn(saved_lr);
}

pub fn textDrawBadgeClearProcBAbi() callconv(.c) void {
    if (!abi.enter(0x08071108)) return;
    if (!hw.drawDispatchCall(0x0807110D)) return;
    const timer_ptr = rt.r[7] +% 0x44;
    const cur: i32 = @bitCast(rt.sext16(abi.read16(timer_ptr)));
    if (cur <= 0xF) {
        abi.write16(abi.read32(0x0807114C), @truncate(@as(u32, @bitCast(cur))));
        abi.write16(abi.read32(0x08071150), @truncate(@as(u32, @bitCast(@as(i32, 0x10) -% cur))));
    }
    abi.write32(rt.r[7] +% 0x2C, abi.read32(rt.r[7] +% 0x2C) -% 0xE);
    const next: i16 = @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cur)) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next < 0) {
        rt.r[0] = abi.read8(abi.read32(0x08071154));
        if (!proc.clearProcSlotCall(0x08071141)) return;
    }
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn textDrawBadgeClearProcCAbi() callconv(.c) void {
    if (!abi.enter(0x080712F0)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const x: i32 = @bitCast(abi.read32(proc_ptr +% 0x24) +% abi.read32(proc_ptr +% 0x30));
    abi.write32(proc_ptr +% 0x24, @bitCast(x));
    const y: i32 = @bitCast(abi.read32(proc_ptr +% 0x28) +% abi.read32(proc_ptr +% 0x34));
    abi.write32(proc_ptr +% 0x28, @bitCast(y));

    const mask = abi.read32(0x08071348);
    rt.r[0] = @as(u32, @bitCast((x >> 8) +% (0x9E << 2))) & mask;
    rt.r[1] = @as(u32, @bitCast((y >> 8) +% (0xA8 << 1))) & 0xFF;
    rt.r[2] = abi.read32(proc_ptr +% 0x3C);
    rt.r[3] = abi.read16(proc_ptr +% 0x40);
    if (!hw.drawDispatchCall(0x0807132B)) return;

    const timer_ptr = proc_ptr +% 0x44;
    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next < 0) {
        rt.r[0] = abi.read8(abi.read32(0x0807134C));
        if (!proc.clearProcSlotCall(0x08071341)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textDrawCreditsBadgeAAbi() callconv(.c) void {
    if (!abi.enter(0x0807145C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const timer_ptr = proc_ptr +% 0x44;
    const cur: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr))));
    if (cur != 0) {
        abi.write16(timer_ptr, @bitCast(cur -% 1));
        const vel = abi.read32(proc_ptr +% 0x34) +% abi.read32(proc_ptr +% 0x38);
        abi.write32(proc_ptr +% 0x34, vel);
        abi.write32(proc_ptr +% 0x30, abi.read32(proc_ptr +% 0x30) +% vel);
        abi.write32(proc_ptr +% 0x28, abi.read32(proc_ptr +% 0x28) +% 1);
    }
    const mask = abi.read32(0x080714B8);
    rt.r[0] = (abi.read32(proc_ptr +% 0x30) +% 0x200) & mask;
    rt.r[1] = (abi.read32(proc_ptr +% 0x28) -% abi.read16(abi.read32(0x080714BC)) +% 0x100) & 0xFF;
    rt.r[2] = abi.read32(0x080714C0);
    rt.r[3] = abi.read16(proc_ptr +% 0x40);
    if (!hw.drawDispatchCall(0x080714B1)) return;
    rt.recompReturn(saved_lr);
}

pub fn textClearProcSlotJAbi() callconv(.c) void {
    if (!abi.enter(0x0807198C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    var r2: u32 = undefined;
    var r3: u32 = undefined;
    if (abi.read16(proc_ptr +% 0x1C) == 0) {
        const x = abi.read32(proc_ptr +% 0x24);
        const y = abi.read32(proc_ptr +% 0x28);
        const half = abi.read32(proc_ptr +% 0x2C);
        abi.write8(abi.read32(0x08071A10), @truncate(x));
        abi.write8(abi.read32(0x08071A14), @truncate(y -% half));
        abi.write8(abi.read32(0x08071A18), 0xF0);
        abi.write8(abi.read32(0x08071A1C), @truncate(y +% half));
        r2 = half;
        r3 = x;
    } else {
        const y = abi.read32(proc_ptr +% 0x28);
        const half = abi.read32(proc_ptr +% 0x2C);
        const x = abi.read32(proc_ptr +% 0x24);
        abi.write8(abi.read32(0x080719B4), 0);
        abi.write8(abi.read32(0x080719B8), @truncate(y -% half));
        abi.write8(abi.read32(0x080719BC), @truncate(x));
        abi.write8(abi.read32(0x080719C0), @truncate(y +% half));
        r2 = half;
        r3 = x;
    }
    abi.write32(proc_ptr +% 0x2C, r2 +% 0x2);
    abi.write32(proc_ptr +% 0x24, r3 +% abi.read32(proc_ptr +% 0x34));
    const timer_ptr = proc_ptr +% 0x44;
    const next: i16 = @bitCast(@as(u16, @truncate(abi.read16(timer_ptr) -% 1)));
    abi.write16(timer_ptr, @bitCast(next));
    if (next < 0) {
        abi.write16(timer_ptr, 0x10);
        rt.r[0] = abi.read8(abi.read32(0x08071A20));
        if (!proc.clearProcSlotCall(0x08071A0B)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn textRegisterIrqHandlerBAbi() callconv(.c) void {
    if (!abi.enter(0x08071E14)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const ptr_pair = abi.read32(0x08071E64);
    var dst_a: u32 = 0x80 << 18;
    var dst_b = abi.read32(0x08071E68);
    abi.write32(ptr_pair +% 0x0, dst_a);
    abi.write32(ptr_pair +% 0x4, dst_b);
    const handler = abi.read32(0x08071E6C);
    var rem: i32 = 0x9F;
    while (rem >= 0) : (rem -= 1) {
        abi.write16(dst_a, 0);
        abi.write16(dst_b, 0);
        dst_b +%= 2;
        dst_a +%= 2;
    }
    rt.r[0] = handler;
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerBAbi, 0x08071E3F)) return;
    abi.write8(abi.read32(0x08071E70), 0);
    abi.write8(abi.read32(0x08071E74), 0);
    abi.write8(abi.read32(0x08071E78), 0xF0);
    abi.write8(abi.read32(0x08071E7C), 0x1);
    abi.write16(proc_ptr +% 0x44, 0x1B);
    rt.recompReturn(saved_lr);
}

pub fn textForwardActionHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0806F426)) return;
    abi.fetches(3);
    rt.updateNz(rt.r[0]);
    ui.world_map.uiDlgDispatchStep6Abi();
}

pub fn textEnableDisplayMode42Abi() callconv(.c) void {
    if (!abi.enter(0x080702FA)) return;
    abi.fetches(3);
    abi.setRegNz(&rt.r[3], 0);
    hw.enableDisplayModePhase42Abi();
}

pub fn textModDispatchEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0806F2F4)) return;
    abi.fetches(4);
    abi.write32(rt.r[13] +% 0x230, rt.r[1]);
    abi.setRegNz(&rt.r[3], 0);
    textModDispatchCoreAbi();
}



fn runCreditsScrollStepBody() void {
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    textCreditsTrigDrawAndClearAbi();
}

fn runCreditsScrollTailBody(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], rt.r[0]);
    }
    abi.fetches(3);
    rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
    runCreditsScrollStepBody();
}

fn runWinOverlayStepBody(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(8);
        abi.setRegNz(&rt.r[0], rt.r[0] << 12);
        abi.stmRegs(0, &.{ 2, 5, 7 });
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[2], rt.r[6] << 14);
        abi.setRegNz(&rt.r[0], rt.r[0]);
        abi.setRegNz(&rt.r[6], rt.r[7] << 14);
    }
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], rt.r[0]);
    textWinOverlayFillAndKillAAbi();
}

fn runScrollBoundsTailBody(start_block: u32) void {
    if (start_block <= 1) rt.r[2] -%= 0x4;
    if (start_block <= 2) rt.r[1] &= rt.r[2];
    if (start_block <= 3) rt.r[2] = 0x10;
    rt.r[1] |= rt.r[2];
    abi.write8(rt.r[3], @truncate(rt.r[1]));
    abi.write16(rt.r[0] +% 0x44, 0);
    abi.retLr();
}

fn runWindowShadowClearBody(start_block: u32) void {
    if (start_block == 1) {
        abi.fetches(3);
        if (!abi.call(hw.clearWindowShadows, 0x08070305)) return;
    }
    abi.fetches(3);
    abi.fetches(50);
    rt.r[2] = abi.read32(0x08070364);
    abi.setRegNz(&rt.r[0], 0x3F);
    rt.r[1] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x80);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x2);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x4);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x8);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], 0x2);
    abi.negNzcv(0, rt.r[0]);
    rt.r[1] = abi.read8(rt.r[2] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x3);
    abi.negNzcv(1, rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08070368);
    abi.setRegNz(&rt.r[0], 0x20);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x0807036C);
    abi.setRegNz(&rt.r[0], 0x21);
    abi.negNzcv(0, rt.r[0]);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
    abi.setRegNz(&rt.r[0], 0x42);
    abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
    rt.r[4] = abi.popReg();
    abi.popReturnTo(0);
}

fn enterCreditsRollSetupBody(start_block: u32) void {
    if (start_block <= 34) {
        rt.r[2] = 0x80;
        if (!dma.copyPaletteCall(0x0806EE11)) return;
    }
    if (start_block <= 35) {
        rt.r[6] = abi.read8(rt.r[6] +% 0x4);
        rt.r[0] = (rt.r[6] << 5) +% rt.r[5];
        rt.r[1] = 0xC0 << 2;
        rt.r[2] = 0x20;
        if (!dma.copyPaletteCall(0x0806EE21)) return;
    }
    if (start_block <= 36) {
        abi.write8(abi.read32(rt.r[4]) +% 0x34, @truncate(rt.r[8]));
        rt.r[5] = abi.read32(0x0806EEB8);
        abi.write16(abi.read32(rt.r[5]) +% 0x4, @truncate(0x80 << 2));
        if (!abi.call(textUploadCoPortraitTagsAAbi, 0x0806EE37)) return;
    }
    abi.write8(abi.read32(rt.r[4]) +% 0x34, 1);
    abi.write16(abi.read32(rt.r[5]) +% 0x4, @truncate(rt.r[9]));
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

