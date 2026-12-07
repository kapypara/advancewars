//! Lifted Advance Wars campaign/save unlock bitsets (`0x0201_F9A8`) and mission record accessors (`0x0201_F9F0`).

const std = @import("std");
const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const abi = @import("../abi.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");
const pathfinding = @import("../pathfinding.zig");

const save_flags = @import("save_flags.zig");

const bios = @import("../bios.zig");
const dispatch = @import("../dispatch.zig");
const main_loop = @import("../main_loop.zig");
const turn = @import("../turn.zig");
const battle = @import("../battle.zig");
const flow = @import("flow.zig");
const minimap = @import("minimap.zig");
const tutorials = @import("tutorials.zig");

const scoring = @import("scoring.zig");
const world_map = @import("world_map.zig");







fn spawnCampaignProcPair(
    comptime proc_ref: u32,
    comptime call_arg1_zero_second: bool,
    comptime ret1: u32,
    comptime ret2: u32,
) void {
    _ = call_arg1_zero_second;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(proc_ref);
    if (!abi.call(proc.procKillByScriptDefAbi, ret1)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(proc_ref +% 4);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnChildAbi, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Show/hide animator `[0x0803B4F4]` via `0x080147B8` and `0x080148DC` (`0x0803B4D8`).
pub fn campaignAnimatorShowHideAbi() callconv(.c) void {
    if (!abi.enter(0x0803B4D8)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const slot_ptr = abi.read32(0x0803B4F4);
    rt.r[4] = slot_ptr;
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ptr)));
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procOamPalettePriorityBindAbi, 0x0803B4E5)) return;

    abi.fetches(6);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(slot_ptr)));
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(sprite_anim.animHideOamAbi, 0x0803B4ED)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Sync CO portrait via `0x0801BF50` and apply CO color palette `[CO * 292 + 0x10]` via `0x0807B44C` (`0x0803BAA0`).
pub fn campaignCoPortraitAndColorApplyAbi() callconv(.c) void {
    if (!abi.enter(0x0803BAA0)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const obj = rt.r[0];
    rt.r[4] = obj;
    rt.r[0] = abi.read16(obj +% 0x20) & 0xFF;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(co.coEntityFundsSetAbi, 0x0803BAB1)) return;

    abi.fetches(21);
    const ent_idx: u32 = @bitCast(abi.signExtend16(abi.read16(obj +% 0x20)));
    const ents = abi.read32(abi.read32(0x0803BAE0));
    const co_id = abi.read8(ents +% (ent_idx *% 0x68) +% 0x1D);
    const tbl_base = abi.read32(0x0803BADC) +% 0x10;
    rt.r[2] = tbl_base;
    rt.r[1] = co_id;
    rt.r[3] = ent_idx;
    rt.r[0] = abi.read32(tbl_base +% (@as(u32, co_id) *% 292));
    if (!abi.call(math.callViaR0, 0x0803BAD7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Enable campaign flags `[0x0803C708]` and `[0x0803C70C]` via `0x08015824(..., 1)` (`0x0803C6F0`).
pub fn campaignEnableOverlayFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C6F0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803C708);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x0803C6FB)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x0803C70C);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x0803C703)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn campaign sub-procs `[0x0803C88C]` and `[0x0803C890]` via `0x0801329C` (`0x0803C878`).
pub fn campaignSpawnChildProcsPairAbi() callconv(.c) void {
    if (!abi.enter(0x0803C878)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803C88C);
    if (!proc.killProcByCallbackCall(0x0803C881)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803C890);
    if (!proc.killProcByCallbackCall(0x0803C887)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear tileset `0x0800F894` and spawn proc `[0x0803D014]` via `0x0801320C` (`0x0803D000`).
pub fn campaignClearTilesetSpawnProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803D000)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(dma.copyBgTilemapBlockA, 0x0803D007)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x0803D014);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x0803D00F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset field sprites `0x0801B57C` and cursor shadow `0x08015FB4` (`0x0803D2E4`).
pub fn campaignResetFieldSpritesShadowAbi() callconv(.c) void {
    if (!abi.enter(0x0803D2E4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(co.coSaveRecordWriteAndStepAbi, 0x0803D2EB)) return;
    abi.fetches(4);
    if (!abi.call(sprite_anim.spritePoolCloneToSlotAbi, 0x0803D2EF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Focus proc `[0x0803DB94]` (`0x0801329C`) and spawn proc `[0x0803DB98]` (`0x0801320C`) (`0x0803DB80`).
pub fn campaignFocusAndSpawnChildProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803DB80)) return;
    spawnCampaignProcPair(0x0803DB94, true, 0x0803DB89, 0x0803DB91);
}

/// Reset CO screen `0x0803E37C` and upload background layer via `0x08011060` (`0x0803DBE0`).
pub fn campaignResetCoScreenAndUploadBgAbi() callconv(.c) void {
    if (!abi.enter(0x0803DBE0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(save_flags.campaignSaveFlagsSnapshotAbi, 0x0803DBE7)) return;
    abi.fetches(7);
    rt.r[0] = abi.read32(0x0803DBF4);
    rt.r[1] = abi.read32(0x0803DBF8);
    rt.r[2] = abi.read32(0x0803DBFC);
    if (!abi.call(proc.fadeIoProcSpawnAbi, 0x0803DBF1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Exit submenu (`0x08019608`, `0x080347A8`) and mark completion halfword `[0x0803E498] = 1` (`0x0803E484`).
pub fn campaignSubmenuExitMarkCompleteAbi() callconv(.c) void {
    if (!abi.enter(0x0803E484)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0803E48B)) return;
    abi.fetches(4);
    if (!abi.call(ui.screens.uiSpawnOverlayProc347B8Abi, 0x0803E48F)) return;
    abi.fetches(7);
    rt.r[1] = abi.read32(0x0803E498);
    abi.setRegNz(&rt.r[0], 1);
    abi.write16(rt.r[1], 1);
    abi.popReturn();
}

/// Invoke `0x0807B44C` on object handle `read32(r0 + 0x18)` (`0x0803FCEC`).
pub fn campaignObjHandleCallR0Abi() callconv(.c) void {
    if (!abi.enter(0x0803FCEC)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(rt.r[0] +% 0x18);
    if (!abi.call(math.callViaR0, 0x0803FCF5)) return;
    abi.fetches(6);
    abi.popReturn();
}

/// Invoke `0x08015DA8` on object byte `read8(r0 + 0x10)` (`0x0803FCF8`).
pub fn campaignObjSpritePoolSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x0803FCF8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read8(rt.r[0] +% 0x10);
    if (!abi.call(sprite_anim.spritePoolSpawnFromDescAbi, 0x0803FD01)) return;
    abi.fetches(6);
    abi.popReturn();
}

/// Trigger sound effect `0x85` via `0x0803D880` (`0x0803FD04`).
pub fn campaignPlaySfx85Abi() callconv(.c) void {
    if (!abi.enter(0x0803FD04)) return;
    abi.fetches(6);
    abi.pushLr();
    if (!sound.playSfxCall(0x85, 0x0803FD0D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Trigger sound effect `0x86` via `0x0803D880` (`0x0803FD10`).
pub fn campaignPlaySfx86Abi() callconv(.c) void {
    if (!abi.enter(0x0803FD10)) return;
    abi.fetches(6);
    abi.pushLr();
    if (!sound.playSfxCall(0x86, 0x0803FD19)) return;
    abi.fetches(6);
    abi.popReturn();
}

/// Prepare campaign sub-screen via `0x080385CC`, `0x08038674`, spawn proc `[0x080386B0]`, and flush `0x080385BC` (`0x08038694`).
pub fn campaignSubScreenPrepareAbi() callconv(.c) void {
    if (!abi.enter(0x08038694)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.loop.resetEngineAndEnterTitle, 0x0803869B)) return;
    abi.fetches(4);
    if (!abi.call(state.init.stateResetSecondaryMenuBuffersAbi, 0x0803869F)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x080386B0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnRootAbi, 0x080386A7)) return;
    abi.fetches(4);
    if (!abi.call(state.init.stateClearUiScrollHalfwordAbi, 0x080386AB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Tear down campaign child procs `[0x08038C64..0x08038C6C]` after `0x08014980` and flush `0x080385BC` (`0x08038C44`).
pub fn campaignChildProcsTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x08038C44)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sprite_anim.oamQueueBindSubAnimAbi, 0x08038C4B)) return;
    inline for ([_]u32{ 0x08038C64, 0x08038C68, 0x08038C6C }, [_]u32{ 0x08038C51, 0x08038C57, 0x08038C5D }) |ref, ret_addr| {
        abi.fetches(5);
        rt.r[0] = abi.read32(ref);
        if (!abi.call(proc.procKillByScriptDefAbi, ret_addr)) return;
    }
    abi.fetches(4);
    if (!abi.call(state.init.stateClearUiScrollHalfwordAbi, 0x08038C61)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Draw masked icon via `0x0801B888` at wrapped coordinates and apply `[0x08038D5C]` before `0x08038C90` (`0x08038D0C`).
pub fn campaignDrawMaskedIconAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08038D0C)) return;
    abi.fetches(27);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    const draw_attr = ((rt.r[3] << 16) +% abi.read32(0x08038D5C)) >> 16;
    rt.r[0] = a0 & abi.read32(0x08038D54);
    rt.r[1] = a1 & 0xFF;
    rt.r[2] = abi.read32(0x08038D58);
    abi.setRegNz(&rt.r[3], draw_attr);
    if (!hw.drawDispatchCall(0x08038D3F)) return;

    abi.fetches(8);
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    if (!abi.call(state.loop.drawDecimalNumberOam, 0x08038D4B)) return;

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
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Apply campaign cursor `0x08038C90`, then draw secondary sprite `0x0801B888` with `(-0x18, -8)` offset (`0x08038D60`).
pub fn campaignApplyCursorAndDrawSpriteAbi() callconv(.c) void {
    if (!abi.enter(0x08038D60)) return;
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    if (!abi.call(state.loop.drawDecimalNumberOam, 0x08038D83)) return;

    abi.fetches(19);
    rt.r[0] = (a0 -% 0x18) & abi.read32(0x08038DAC);
    rt.r[1] = (a1 -% 8) & 0xFF;
    rt.r[2] = abi.read32(0x08038DB0);
    rt.r[3] = (a3 +% abi.read32(0x08038DB4)) & 0xFFFF;
    if (!hw.drawDispatchCall(0x08038DA5)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn syncCampaignPanelScreen(
    comptime arg0_ref: u32,
    comptime arg1_ref: u32,
    comptime arg2_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
    comptime ret4: u32,
    comptime ret_r1: bool,
) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(arg0_ref) +% 1);
    if (!abi.call(map.overlay.mapLookupIndexAndPopulateMapsAbi, ret1)) return;
    abi.fetches(4);
    if (!abi.call(state.loop.loadBattleTilemapsAndUiGfx, ret2)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(arg1_ref);
    if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, ret3)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(arg2_ref);
    if (!abi.call(state.loop.setVBlankCallback, ret4)) return;
    abi.fetches(4);
    if (ret_r1) {
        save_flags.popReturnValue();
    } else {
        abi.popReturn();
    }
}

/// Sync campaign overview screen panel and exit via `pop {r0}` (`0x080398EC`).
pub fn campaignOverviewSyncPopR0Abi() callconv(.c) void {
    if (!abi.enter(0x080398EC)) return;
    syncCampaignPanelScreen(0x0803990C, 0x08039910, 0x08039914, 0x080398F7, 0x080398FB, 0x08039901, 0x08039907, false);
}

/// Sync campaign overview screen panel and exit via `pop {r1}; bx r1` (`0x08039918`).
pub fn campaignOverviewSyncPopR1Abi() callconv(.c) void {
    if (!abi.enter(0x08039918)) return;
    syncCampaignPanelScreen(0x08039938, 0x0803993C, 0x08039940, 0x08039923, 0x08039927, 0x0803992D, 0x08039933, true);
}

/// Enable BG2, upload palette `0x3E0` from `[0x0803C6EC]`, flush `0x080117EC(0)`, and sync `0x080221D0` (`0x0803C6CC`).
pub fn campaignEnableBg2AndUploadPalAbi() callconv(.c) void {
    if (!abi.enter(0x0803C6CC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x0803C6D3)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0803C6EC);
    abi.setRegNz(&rt.r[1], 0x3E0);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0803C6DF)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(proc.bgControlShadowSetAbi, 0x0803C6E5)) return;

    abi.fetches(4);
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup7Abi, 0x0803C6E9)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Open campaign mission card slot `u8(r0)` using active step `0x08013B70` and row table `[0x0803CD3C]` (`0x0803CCD0`).
pub fn campaignOpenMissionCardSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0803CCD0)) return;
    abi.fetches(11);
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

    const card_id = rt.r[0] & 0xFF;
    rt.r[0] = abi.read32(0x0803CD30);
    if (!proc.allocProcSlotCall(0x0803CCE3)) return;

    abi.fetches(11);
    const slot_i32 = abi.signExtend8(@truncate(rt.r[0]));
    const ctx = abi.read32(0x0803CD34);
    rt.r[0] = ctx;
    rt.r[1] = card_id;
    if (!abi.call(unit.records.initUnitRecordSupply, 0x0803CCF5)) return;

    abi.fetches(18);
    const state_ref = abi.read32(0x0803CD38);
    const ui_state = abi.read32(state_ref);
    abi.write32(ui_state +% 4, ctx);
    const row_ptr = abi.read32(0x0803CD3C) +% (@as(u32, @bitCast(slot_i32 *% 3)) << 5) +% 0x18;
    rt.r[0] = abi.read8(ui_state);
    rt.r[1] = abi.read32(row_ptr);
    if (!abi.call(scoring.campaignScoringUploadCoPortraitsAbi, 0x0803CD15)) return;

    abi.fetches(8);
    rt.r[0] = abi.read8(abi.read32(state_ref));
    rt.r[1] = abi.read32(row_ptr);
    if (!abi.call(world_map.campaignMapRowStripsPopulateAbi, 0x0803CD21)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(proc.bgControlShadowSetAbi, 0x0803CD27)) return;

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

/// Open default campaign card `u8(r0)` with `[0x0803CD80]` and refresh banner `campaignMapRowStripsPopulateAbi` (`0x0803CD40`).
pub fn campaignOpenDefaultMissionCardAbi() callconv(.c) void {
    if (!abi.enter(0x0803CD40)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const card_id = rt.r[0] & 0xFF;
    rt.r[0] = abi.read32(0x0803CD7C);
    if (!proc.allocProcSlotCall(0x0803CD4F)) return;

    abi.fetches(7);
    const ctx = abi.read32(0x0803CD80);
    rt.r[0] = ctx;
    rt.r[1] = card_id;
    if (!abi.call(unit.records.initUnitRecordSupply, 0x0803CD59)) return;

    abi.fetches(9);
    const state_ref = abi.read32(0x0803CD84);
    const ui_state = abi.read32(state_ref);
    abi.write32(ui_state +% 4, ctx);
    rt.r[0] = abi.read8(ui_state);
    rt.r[1] = ctx;
    if (!abi.call(scoring.campaignScoringUploadCoPortraitsAbi, 0x0803CD67)) return;

    abi.fetches(7);
    const st2 = abi.read32(state_ref);
    rt.r[0] = abi.read8(st2);
    rt.r[1] = abi.read32(st2 +% 4);
    if (!abi.call(world_map.campaignMapRowStripsPopulateAbi, 0x0803CD71)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(proc.bgControlShadowSetAbi, 0x0803CD77)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw animated campaign prompt badge at computed bobbing Y offset (`0x0803D5B0`).
pub fn campaignDrawBobbingPromptBadgeAbi() callconv(.c) void {
    if (!abi.enter(0x0803D5B0)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const y_tbl = abi.read32(0x0803D5F0);
    rt.r[0] = abi.read32(abi.read32(0x0803D5F4));
    abi.setRegNz(&rt.r[1], 3);
    if (!math.divUnsigned32Call(0x0803D5BF)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[1], 0xA);
    if (!math.modUnsigned32Call(0x0803D5C5)) return;

    abi.fetches(13);
    const dy: u16 = abi.read16(y_tbl +% (rt.r[0] << 1)) +% 0x6C;
    abi.setRegNz(&rt.r[0], 0x38);
    rt.r[1] = @bitCast(abi.signExtend16(dy));
    rt.r[2] = abi.read32(0x0803D5F8);
    rt.r[3] = abi.read32(0x0803D5FC);
    if (!hw.drawDispatchCall(0x0803D5DB)) return;

    abi.fetches(9);
    abi.setRegNz(&rt.r[0], 0x48);
    abi.setRegNz(&rt.r[1], 0x88);
    rt.r[2] = abi.read32(0x0803D600);
    abi.setRegNz(&rt.r[3], 0x2000);
    if (!hw.drawDispatchCall(0x0803D5E9)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Enter campaign theater scene: clear tiles `[0x0803E534]`, reset map/CO layers, fade `0x080399CC`, `0x08012A4C(0)` (`0x0803E514`).
pub fn campaignTheaterSceneEnterAbi() callconv(.c) void {
    if (!abi.enter(0x0803E514)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803E534);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0803E51D)) return;
    abi.fetches(4);
    if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x0803E521)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0803E527)) return;
    abi.fetches(4);
    if (!abi.call(state.init.stateClearScreenSwitchBg3Abi, 0x0803E52B)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(sprite_anim.spriteDescLoadSlotDAbi, 0x0803E531)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub const CampaignDmaPair = struct {
    src_pool: u32,
    dst_pool: u32,
    ret: u32,
};

pub fn uploadDmaBatch0800(comptime pairs: []const CampaignDmaPair) bool {
    inline for (pairs, 0..) |p, i| {
        abi.fetches(if (i == 0) 9 else 7);
        rt.r[0] = abi.read32(p.src_pool);
        rt.r[1] = abi.read32(p.dst_pool);
        rt.r[2] = 0x800;
        if (!abi.call(dma.copyAutoAbi, p.ret)) return false;
    }
    return true;
}

/// Set up CO/campaign battle summary screen VRAM, palettes, and UI (`0x08038864`).
pub fn campaignBattleSummaryScreenInitAbi() callconv(.c) void {
    if (!abi.enter(0x08038864)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = abi.read32(0x080388E4);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0803886D)) return;

    abi.fetches(9);
    const disp_ptr = abi.read32(0x080388E8);
    abi.write8(disp_ptr, abi.read8(disp_ptr) & 0x7F);
    if (!abi.call(proc.procVramSyncStepAbi, 0x0803887B)) return;
    abi.fetches(4);
    if (!abi.call(proc.fadeCommitAndStepAbi, 0x0803887F)) return;

    if (!uploadDmaBatch0800(&.{
        .{ .src_pool = 0x080388EC, .dst_pool = 0x080388F0, .ret = 0x0803888D },
        .{ .src_pool = 0x080388F4, .dst_pool = 0x080388F8, .ret = 0x08038897 },
        .{ .src_pool = 0x080388FC, .dst_pool = 0x08038900, .ret = 0x080388A1 },
        .{ .src_pool = 0x08038904, .dst_pool = 0x08038908, .ret = 0x080388AB },
    })) return;

    abi.fetches(5);
    rt.r[0] = 0;
    if (!abi.call(sprite_anim.spriteDescLoadSlotBAbi, 0x080388B1)) return;
    abi.fetches(4);
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup7Abi, 0x080388B5)) return;
    abi.fetches(5);
    rt.r[0] = 0;
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x080388BB)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0803890C);
    rt.r[1] = 0x140;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080388C7)) return;

    abi.fetches(4);
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x080388CB)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08038910);
    if (!abi.call(hw.setVBlankHookAbi, 0x080388D1)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08038914);
    if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x080388D7)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08038918);
    if (!abi.call(state.loop.setVBlankCallback, 0x080388DD)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Populate two-side CO/campaign pre-battle comparison state and trigger sound/UI (`0x08038A70`).
pub fn campaignPreBattleCompareSetupAbi() callconv(.c) void {
    if (!abi.enter(0x08038A70)) return;
    abi.fetches(144);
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
    rt.r[13] -%= 0x1C;

    const sp = rt.r[13];
    const a0 = rt.r[0] & 0xFF;
    const a1 = rt.r[1] & 0xFF;
    const a2 = rt.r[2] & 0xFF;
    const a3 = rt.r[3] & 0xFF;
    const s3c = abi.read32(sp +% 0x3C) & 0xFF;
    const s40 = abi.read32(sp +% 0x40) & 0xFF;
    const s44 = abi.read32(sp +% 0x44) & 0xFF;
    const s48 = abi.read32(sp +% 0x48) & 0xFF;
    const s4c = abi.read32(sp +% 0x4C) & 0xFF;
    const s50 = abi.read32(sp +% 0x50) & 0xFF;
    const s54 = abi.read32(sp +% 0x54) & 0xFF;
    const s58 = abi.read32(sp +% 0x58) & 0xFF;
    const s5c = abi.read32(sp +% 0x5C) & 0xFF;
    const s60 = abi.read32(sp +% 0x60) & 0xFF;
    const s64 = abi.read32(sp +% 0x64) & 0xFF;
    const s68 = abi.read32(sp +% 0x68) & 0xFF;
    const s6c = abi.read32(sp +% 0x6C) & 0xFFFF;

    abi.write32(sp +% 0x0, s3c);
    abi.write32(sp +% 0x4, s40);
    abi.write32(sp +% 0x8, s44);
    abi.write32(sp +% 0xC, s48);
    abi.write32(sp +% 0x18, s60);
    abi.write32(sp +% 0x10, s68);
    abi.write32(sp +% 0x14, s6c);

    abi.write16(abi.read32(0x08038BD0), 0);
    abi.write16(abi.read32(0x08038BD4), @truncate(s64));

    const buf = abi.read32(0x08038BD8);
    abi.write16(buf +% 0x00, @truncate(a1 -% 1));
    abi.write16(buf +% 0x10, @truncate(s4c -% 1));
    abi.write16(buf +% 0x02, @truncate(a3 -% 1));
    abi.write16(buf +% 0x12, @truncate(s54 -% 1));
    abi.write16(buf +% 0x04, @truncate(s3c));
    abi.write16(buf +% 0x14, @truncate(s58));
    abi.write16(buf +% 0x06, @truncate(a2));
    abi.write16(buf +% 0x16, @truncate(s50));
    abi.write16(buf +% 0x08, @truncate(a0));
    abi.write16(buf +% 0x18, @truncate(s48));
    abi.write16(buf +% 0x0A, @truncate(s40));
    abi.write16(buf +% 0x1A, @truncate(s5c));
    abi.write16(buf +% 0x0C, @truncate(s44));
    abi.write16(buf +% 0x1C, @truncate(s60));

    const co_tbl = abi.read32(0x08038BDC);
    abi.write16(buf +% 0x0E, @truncate(@as(u32, @bitCast(abi.signExtend8(abi.read8(co_tbl +% (a2 *% 20) +% 8))))));
    abi.write16(buf +% 0x1E, @truncate(@as(u32, @bitCast(abi.signExtend8(abi.read8(co_tbl +% (s50 *% 20) +% 8))))));

    const panel = abi.read32(0x08038BE0);
    abi.write8(panel +% 1, 0);
    const panel_refs = abi.read32(0x08038BE4);
    abi.write32(panel_refs +% 0, panel);
    abi.write32(panel_refs +% 4, panel);
    abi.write16(abi.read32(0x08038BE8), @truncate(s68));
    if (!abi.call(ui.screens.uiSetFlagsAndResetField02Abi, 0x08038B8D)) return;

    abi.fetches(27);
    const disp_state = abi.read32(0x08038BEC);
    abi.write8(disp_state, @truncate((1 | @as(u32, abi.read8(disp_state))) & ~@as(u32, 0x7E)));
    abi.write16(disp_state +% 2, @truncate(s6c));
    rt.r[0] = abi.read32(0x08038BF0);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x08038BBF)) return;

    abi.fetches(10);
    rt.r[13] +%= 0x1C;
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

/// Set up secondary campaign map/overview screen VRAM and sprite pools (`0x08039948`).
pub fn campaignSecondaryOverviewInitAbi() callconv(.c) void {
    if (!abi.enter(0x08039948)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = abi.read32(0x080399A0);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08039951)) return;
    abi.fetches(4);
    if (!abi.call(proc.procVramSyncStepAbi, 0x08039955)) return;
    abi.fetches(4);
    if (!abi.call(proc.fadeCommitAndStepAbi, 0x08039959)) return;

    if (!uploadDmaBatch0800(&.{
        .{ .src_pool = 0x080399A4, .dst_pool = 0x080399A8, .ret = 0x08039967 },
        .{ .src_pool = 0x080399AC, .dst_pool = 0x080399B0, .ret = 0x08039971 },
        .{ .src_pool = 0x080399B4, .dst_pool = 0x080399B8, .ret = 0x0803997B },
        .{ .src_pool = 0x080399BC, .dst_pool = 0x080399C0, .ret = 0x08039985 },
    })) return;

    abi.fetches(4);
    if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x08039989)) return;
    abi.fetches(5);
    rt.r[0] = 0;
    if (!abi.call(sprite_anim.winTileChain2SegAAbi, 0x0803998F)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080399C4);
    if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x08039995)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080399C8);
    if (!abi.call(state.loop.setVBlankCallback, 0x0803999B)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

const CampaignCardCfg = struct {
    stack_bytes: u32,
    init_a0_pool: u32,
    init_a1_pool: u32,
    state_ptr_pool: u32,
    init_stack_pool: u32,
    fade_before: bool,
    gfx0_src_pool: u32,
    gfx0_dst_pool: u32,
    pal_base_pool: u32,
    gfx1_src_pool: ?u32,
    gfx1_dst_pool: ?u32,
    ret_init: u32,
    ret_fade0: u32,
    ret_gfx0: u32,
    ret_pal0: u32,
    ret_pal1: u32,
    ret_gfx1: u32,
    ret_card: u32,
    ret_tail0: u32,
    ret_tail1: u32,
    ret_tail2: u32,
    portrait_args: ?struct {
        pal_tbl_pool: u32,
        ptr_tbl_pool: u32,
        lut_pool: u32,
        ret: u32,
    },
};

pub fn initCampaignCardDisplay(comptime cfg: CampaignCardCfg) void {
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= cfg.stack_bytes;

    const state_ptr_ref = abi.read32(cfg.state_ptr_pool);
    rt.r[5] = state_ptr_ref;
    rt.r[0] = abi.read32(cfg.init_a0_pool);
    rt.r[1] = abi.read32(cfg.init_a1_pool);
    rt.r[2] = abi.read8(abi.read32(state_ptr_ref)) >> 3;
    abi.write32(rt.r[13], abi.read32(cfg.init_stack_pool));
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(proc.fadeWindowRangeConfigAbi, cfg.ret_init)) return;

    if (cfg.fade_before) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[0], 2);
        if (!abi.call(proc.bgControlShadowSetAbi, cfg.ret_fade0)) return;
    }

    abi.fetches(6);
    rt.r[0] = abi.read32(cfg.gfx0_src_pool);
    rt.r[1] = abi.read32(cfg.gfx0_dst_pool);
    if (!abi.call(hw.dispatchDmaCallbackAbi, cfg.ret_gfx0)) return;

    abi.fetches(9);
    const pal_base = abi.read32(cfg.pal_base_pool);
    rt.r[4] = pal_base;
    rt.r[0] = pal_base;
    rt.r[1] = 0x2A0;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, cfg.ret_pal0)) return;

    abi.fetches(9);
    rt.r[4] = pal_base +% 0x40;
    rt.r[0] = pal_base +% 0x40;
    rt.r[1] = 0x2C0;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, cfg.ret_pal1)) return;

    if (cfg.gfx1_src_pool) |src_pool| {
        abi.fetches(6);
        rt.r[0] = abi.read32(src_pool);
        rt.r[1] = abi.read32(cfg.gfx1_dst_pool.?);
        if (!abi.call(hw.dispatchDmaCallbackAbi, cfg.ret_gfx1)) return;
    }

    abi.fetches(7);
    const ui_state = abi.read32(state_ptr_ref);
    rt.r[0] = abi.read8(ui_state);
    rt.r[1] = abi.read32(ui_state +% 4);
    if (!abi.call(scoring.campaignScoringUploadCoPortraitsAbi, cfg.ret_card)) return;

    if (cfg.portrait_args) |pa| {
        abi.fetches(5);
        abi.setRegNz(&rt.r[0], 0);
        if (!abi.call(proc.bgControlShadowSetAbi, cfg.ret_tail0)) return;

        abi.fetches(4);
        if (!abi.call(ui.dialogs.uiDlgBgTileSetup7Abi, cfg.ret_tail1)) return;

        abi.fetches(27);
        const cur_state = abi.read32(state_ptr_ref);
        const slot_val = (abi.read8(cur_state) >> 3) +% 1;
        const idx_ptr = abi.read32(cur_state +% 4);
        const lut_idx = abi.read8(idx_ptr);
        const slot_off = abi.read8(abi.read32(pa.lut_pool) +% lut_idx);
        const signed_off = abi.signExtend8(slot_off) -% 1;
        const ptr_base = abi.read32(pa.ptr_tbl_pool) +% (@as(u32, @bitCast(signed_off)) << 6);
        rt.r[0] = slot_val;
        rt.r[1] = 0xA;
        rt.r[2] = abi.read32(pa.pal_tbl_pool);
        rt.r[3] = abi.read32(ptr_base);
        abi.write32(rt.r[13], 0x8000);
        abi.write32(rt.r[13] +% 4, 0xF8);
        if (!abi.call(sprite_anim.winOverlayProcAllocAbi, pa.ret)) return;

        abi.fetches(9);
        abi.write8(rt.r[0] +% 0x3A, 1);
    } else {
        abi.fetches(7);
        const cur_state = abi.read32(state_ptr_ref);
        rt.r[0] = abi.read8(cur_state);
        rt.r[1] = abi.read32(cur_state +% 4);
        if (!abi.call(world_map.campaignMapRowStripsPopulateAbi, cfg.ret_tail2)) return;
        abi.fetches(6);
    }

    rt.r[13] +%= cfg.stack_bytes;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn campaign animator slot via `0x080133C0`, pack OAM attributes from `[sp+4..8]` (`0x0803B548`).
pub fn campaignAnimatorSlotSpawnPackAbi() callconv(.c) void {
    if (!abi.enter(0x0803B548)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0xC;

    const x_pos = rt.r[0];
    const anim_idx = rt.r[1];
    rt.r[6] = x_pos;
    rt.r[5] = anim_idx;
    rt.r[0] = abi.read32(0x0803B5CC);
    rt.r[2] = abi.read32(0x0803B5D0);
    abi.setRegNz(&rt.r[1], 0);
    abi.write32(rt.r[13], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(proc.procEntitySlotSpawnAbi, 0x0803B55F)) return;

    abi.fetches(9);
    const slot_i32 = abi.signExtend8(@truncate(rt.r[0]));
    const slot: u32 = @bitCast(slot_i32);
    rt.r[4] = slot;
    rt.r[0] = rt.r[13] +% 4;
    rt.r[1] = slot;
    if (!abi.call(sprite_anim.animCopyVecPairToPtrAbi, 0x0803B56D)) return;

    abi.fetches(21);
    const oam01 = abi.read32(rt.r[13] +% 4);
    const oam2_in = abi.read32(rt.r[13] +% 8);
    const tile_bits = ((oam2_in & abi.read32(0x0803B5D4)) | (0xC0 << 6)) & abi.read32(0x0803B5E0);
    const pal_bits = ((anim_idx << 3) +% abi.read32(0x0803B5D8)) & abi.read32(0x0803B5DC);
    rt.r[0] = slot;
    rt.r[1] = oam01;
    rt.r[2] = tile_bits | pal_bits;
    if (!abi.call(sprite_anim.animSetVecPairAbi, 0x0803B593)) return;

    abi.fetches(10);
    const sx = abi.signExtend16(@truncate(x_pos +% 0x14));
    rt.r[0] = slot;
    rt.r[1] = @bitCast(sx);
    abi.setRegNz(&rt.r[2], 0x50);
    if (!sprite_anim.updateSpriteAnimCall(0x0803B5A3)) return;

    abi.fetches(5);
    rt.r[0] = slot;
    if (!abi.call(proc.procOamPalettePriorityBindAbi, 0x0803B5A9)) return;

    abi.fetches(5);
    rt.r[0] = slot;
    if (!abi.call(sprite_anim.animHideOamAbi, 0x0803B5AF)) return;

    abi.fetches(8);
    rt.r[0] = slot;
    rt.r[1] = 0x200;
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803B5BB)) return;

    abi.fetches(6);
    rt.r[0] = slot;
    rt.r[1] = 0x200;
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803B5C3)) return;

    abi.fetches(6);
    rt.r[13] +%= 0xC;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Initialize campaign card screen without fade (`0x0803C644`).
pub fn campaignCardScreenInitNoFadeAbi() callconv(.c) void {
    if (!abi.enter(0x0803C644)) return;
    initCampaignCardDisplay(.{
        .stack_bytes = 4,
        .init_a0_pool = 0x0803C6A8,
        .init_a1_pool = 0x0803C6AC,
        .state_ptr_pool = 0x0803C6B0,
        .init_stack_pool = 0x0803C6B4,
        .fade_before = false,
        .gfx0_src_pool = 0x0803C6B8,
        .gfx0_dst_pool = 0x0803C6BC,
        .pal_base_pool = 0x0803C6C0,
        .gfx1_src_pool = 0x0803C6C4,
        .gfx1_dst_pool = 0x0803C6C8,
        .ret_init = 0x0803C65F,
        .ret_fade0 = 0,
        .ret_gfx0 = 0x0803C667,
        .ret_pal0 = 0x0803C675,
        .ret_pal1 = 0x0803C683,
        .ret_gfx1 = 0x0803C68B,
        .ret_card = 0x0803C695,
        .ret_tail0 = 0,
        .ret_tail1 = 0,
        .ret_tail2 = 0x0803C69F,
        .portrait_args = null,
    });
}

/// Spawn campaign cursor/icon animator slot at `(0xAA, 0x20)` with OAM flags `0x4074` (`0x0803D680`).
pub fn campaignSpawnCursorIconAnimatorAbi() callconv(.c) void {
    if (!abi.enter(0x0803D680)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 0xC;
    abi.write32(rt.r[13] +% 0x0, 0);
    rt.r[0] = abi.read32(0x0803D6F0);
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x0803D6F4);
    rt.r[3] = 0;
    rt.updateNz(0);
    if (!abi.call(proc.procEntitySlotSpawnAbi, 0x0803D693)) return;

    abi.fetches(9);
    const slot: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    rt.r[4] = slot;
    rt.r[0] = rt.r[13] +% 0x4;
    rt.r[1] = slot;
    if (!abi.call(sprite_anim.animCopyVecPairToPtrAbi, 0x0803D6A1)) return;

    abi.fetches(17);
    rt.r[1] = abi.read32(rt.r[13] +% 0x4);
    const old_flags = abi.read32(rt.r[13] +% 0x8);
    const flags = ((old_flags & abi.read32(0x0803D6F8)) | (0x80 << 7)) & abi.read32(0x0803D6FC) | 0x74;
    rt.r[0] = slot;
    rt.r[2] = flags;
    rt.updateNz(flags);
    if (!abi.call(sprite_anim.animSetVecPairAbi, 0x0803D6BF)) return;

    abi.fetches(7);
    rt.r[0] = slot;
    rt.r[1] = 0xAA;
    rt.r[2] = 0x20;
    rt.updateNz(0x20);
    if (!sprite_anim.updateSpriteAnimCall(0x0803D6C9)) return;

    abi.fetches(5);
    rt.r[0] = slot;
    if (!abi.call(proc.procOamPalettePriorityBindAbi, 0x0803D6CF)) return;

    abi.fetches(5);
    rt.r[0] = slot;
    if (!abi.call(sprite_anim.animHideOamAbi, 0x0803D6D5)) return;

    abi.fetches(10);
    rt.r[5] = 0x200;
    rt.r[0] = slot;
    rt.r[1] = 0x200;
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803D6E1)) return;

    abi.fetches(6);
    rt.r[0] = slot;
    rt.r[1] = 0x200;
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803D6E9)) return;

    abi.fetches(6);
    rt.r[13] +%= 0xC;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}


pub fn campaignPlaySfxHelperAbi() callconv(.c) void { abi.popReturnFetches4Legacy(0x0803FD0C); }

pub fn campaignAnimatorSetCoordsDirectAbi() callconv(.c) void {
    if (!abi.enter(0x0803D6DC)) return;
    abi.fetches(4);
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803D6E1)) return;
    abi.fetches(6);
    abi.copyRegFlags(&rt.r[0], rt.r[4]);
    abi.copyRegFlags(&rt.r[1], rt.r[5]);
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803D6E9)) return;
    abi.fetches(6);
    rt.r[13] +%= 0xC;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

pub fn campaignFactionDialogDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0803BB30)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    abi.write16(obj +% 0x1C, abi.read16(abi.read32(0x0803BBA4)));
    const st = abi.read32(0x0803BBA8);
    const mode = abi.read8(st +% 1);
    if (mode == 0) {
        rt.recompReturn(saved_lr);
        return;
    }
    if (mode == 1) {
        const tbl_ptr = abi.read32(abi.read32(0x0803BBAC) +% ((@as(u32, abi.read8(st +% 2)) -% 0x82) << 2));
        if (tbl_ptr != 0) {
            var entry = tbl_ptr;
            const slot_pp = abi.read32(0x0803BBB0);
            const players_pp = abi.read32(0x0803BBB4);
            while (true) {
                const co_byte: i8 = @bitCast(abi.read8(entry +% 1));
                if (co_byte == -1) break;
                const cur_slot: u32 = abi.read16(slot_pp);
                const cur_co = abi.read8(abi.read32(players_pp) +% cur_slot *% 0x68 +% 0x1D);
                if (@as(i32, co_byte) == @as(i32, cur_co)) {
                    rt.r[0] = cur_slot & 0xFF;
                    if (!abi.call(state.init.stateEntityReadByte25Abi, 0x0803BB83)) return;
                    if ((rt.r[0] & 0xFF) == abi.read8(entry +% 2)) {
                        const e0 = abi.read8(entry);
                        if (e0 == 0 or e0 == abi.read8(slot_pp)) {
                            rt.r[0] = abi.read32(entry +% 4);
                            if (!abi.call(unit.overlay.unitShowFactionDialogScriptAbi, 0x0803BBA1)) return;
                            break;
                        }
                    }
                }
                entry +%= 8;
            }
        }
    } else {
        const slot_p = abi.read32(0x0803BC00);
        rt.r[0] = abi.read8(slot_p);
        if (!abi.call(state.init.stateEntityReadByte25Abi, 0x0803BBCD)) return;
        if ((rt.r[0] & 0xFF) == 1) {
            const co_id: u32 = abi.read8(abi.read32(abi.read32(0x0803BC08)) +% @as(u32, abi.read16(slot_p)) *% 0x68 +% 0x1D);
            const script_ptr = abi.read32(abi.read32(0x0803BC04) +% 0x20 +% co_id *% 0x124);
            rt.r[0] = abi.read32(script_ptr +% 8);
            if (!abi.call(unit.overlay.unitShowFactionDialogScriptAbi, 0x0803BBFB)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignCoFactionProcAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0803BCC0)) return;
    const saved_lr = rt.r[14];
    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    const slot: u32 = abi.read16(abi.read32(0x0803BD44));
    rt.r[0] = abi.read8(abi.read32(abi.read32(0x0803BD48)) +% slot *% 0x68 +% 0x1D);
    if (!abi.call(co.coAliasRemapAbi, 0x0803BCF3)) return;
    const co_remapped = rt.r[0] & 0xFF;
    const cnt_ptr = abi.read32(0x0803BD4C);
    const sfx_idx = co_remapped *% 3 +% abi.read32(cnt_ptr);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(abi.read32(0x0803BD40) +% (sfx_idx << 1))))));
    if (!abi.call(sound.playSignedSfxAbi, 0x0803BD0D)) return;
    const next_cnt: i32 = @as(i32, @bitCast(abi.read32(cnt_ptr))) +% 1;
    abi.write32(cnt_ptr, if (next_cnt > 2) 0 else @bitCast(next_cnt));
    rt.r[0] = abi.read32(0x0803BD50);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x0803BD23)) return;
    const p = rt.r[0];
    abi.write8(p +% 0x1E, @truncate(a0));
    abi.write8(p +% 0x1F, @truncate(a1));
    abi.write16(p +% 0x20, @truncate(a2));
    abi.write16(p +% 0x22, @truncate(a3));
    abi.write16(p +% 0x24, 0);
    abi.write16(p +% 0x26, 0);
    rt.recompReturn(saved_lr);
}

pub fn campaignSpawnProcSfxAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x0803CBC4)) return;
    const saved_lr = rt.r[14];
    const unit_ptr = rt.r[0];
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0803CBCD)) return;
    abi.write16(abi.read32(0x0803CC0C), 0);
    abi.write16(abi.read32(0x0803CC10), 0);
    rt.r[0] = abi.read32(0x0803CC14);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x0803CBDF)) return;
    rt.r[0] = abi.read32(0x0803CC18);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x0803CBE7)) return;

    const cam = abi.read32(abi.read32(0x0803CC1C));
    const rel_x = @as(i32, abi.read8(unit_ptr +% 2)) -% @divTrunc(@as(i32, @as(i16, @bitCast(abi.read16(cam +% 4)))), 16);
    const st = abi.read32(abi.read32(0x0803CC20));
    if (rel_x > 6) {
        abi.write8(st +% 0, 0);
        abi.write8(st +% 2, 0xE);
    } else {
        abi.write8(st +% 0, 0x80);
        abi.write8(st +% 2, 0);
    }

    const cam2 = abi.read32(abi.read32(0x0803CC54));
    const rel_y = @as(i32, abi.read8(unit_ptr +% 3)) -% @divTrunc(@as(i32, @as(i16, @bitCast(abi.read16(cam2 +% 6)))), 16);
    abi.write8(st +% 3, if (rel_y > 4) 0 else 0xA);
    abi.write32(st +% 4, unit_ptr);
    const diff = unit_ptr -% abi.read32(abi.read32(0x0803CC8C));
    const slot_id = (@as(i32, @bitCast(-%(diff *% 0x55555555))) >> 8) +% 1;
    abi.write8(st +% 8, @truncate(@as(u32, @bitCast(slot_id))));
    if (!sound.playSfxCall(0x65, 0x0803CC87)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignBriefingDrawHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0803CD88)) return;
    const saved_lr = rt.r[14];
    const slot = rt.r[0] & 0xFF;
    const b1 = rt.r[1] & 0xFF;
    const b2 = rt.r[2] & 0xFF;
    const s3: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[3]))));
    const st_pp = abi.read32(0x0803CE60);
    const tbl = abi.read32(0x0803CE64);

    if (s3 >= 0) {
        const x_off: i32 = @bitCast(abi.read32(tbl +% (slot << 3)));
        const x: i32 = @as(i16, @truncate(@as(i32, abi.read8(abi.read32(st_pp))) +% x_off +% s3));
        const y = (abi.read32(tbl +% (slot << 3) +% 4) -% 1) & 0xFF;
        rt.r[0] = @bitCast(x);
        rt.r[1] = y;
        rt.r[2] = abi.read32(0x0803CE68);
        rt.r[3] = ((((b1 >> 1) << 2) +% abi.read32(0x0803CE6C)) | abi.read32(0x0803CE70)) & 0xFFFF;
        if (!hw.drawDispatchCall(0x0803CDEB)) return;
    }

    const x2_off: i32 = @bitCast(abi.read32(tbl +% (slot << 3)));
    const x2: i32 = @as(i16, @truncate(@as(i32, abi.read8(abi.read32(st_pp))) +% x2_off));
    const y2_base: i32 = @bitCast(abi.read32(tbl +% (slot << 3) +% 4));
    const y2: i32 = @as(i16, @truncate(y2_base +% 8));
    rt.r[0] = @bitCast(x2);
    rt.r[1] = @bitCast(y2);
    rt.r[2] = abi.read32(0x0803CE74);
    rt.r[3] = ((b1 << 20) +% abi.read32(0x0803CE78)) >> 16;
    if (!hw.drawDispatchCall(0x0803CE25)) return;

    const x3: i32 = @as(i16, @truncate(@as(i32, abi.read8(abi.read32(st_pp))) +% @as(i32, @bitCast(slot))));
    const y3: i32 = @as(i16, @truncate(y2_base));
    rt.r[0] = @bitCast(x3);
    rt.r[1] = @bitCast(y3);
    rt.r[2] = abi.read32(0x0803CE74);
    rt.r[3] = ((b2 << 4) +% ((b1 >> 1) << 5) +% abi.read32(0x0803CE7C)) & 0xFFFF;
    if (!hw.drawDispatchCall(0x0803CE51)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignBriefingDrawWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803CE80)) return;
    const saved_lr = rt.r[14];
    const unit_type: u32 = abi.read8(abi.read32(abi.read32(abi.read32(0x0803CEB4)) +% 4));
    const seq = abi.read32(abi.read32(0x0803CEB0) +% (unit_type << 2));
    var idx: u32 = 0;
    var row: u32 = 0;
    while (true) {
        const op = abi.read8(seq +% idx);
        if (op == 7) break;
        if (op == 6) {
            row = 4;
            idx = (idx +% 1) & 0xFF;
            continue;
        }
        const a = op;
        const b = abi.read8(seq +% idx +% 1);
        var c: i32 = 0;
        if ((a & 1) == 0) {
            const nxt = abi.read8(seq +% idx +% 2);
            if (a == (nxt & 0xFE)) c = 0xD;
        } else if (idx > 1 and abi.read8(seq +% idx -% 1) != 6) {
            if ((a & 0xFE) == abi.read8(seq +% idx -% 2)) c = -1;
        }
        rt.r[0] = row;
        rt.r[1] = a;
        rt.r[2] = b;
        rt.r[3] = @bitCast(c);
        if (!abi.call(campaignBriefingDrawHelperAbi, 0x0803CF01)) return;
        idx = (idx +% 2) & 0xFF;
        row = (row +% 1) & 0xFF;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignSpritePoolFindAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803E0C8)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = abi.read16(abi.read32(0x0803E124) +% 0x18);
    if (!abi.call(ui.screens.uiSetCursorByteFD93Abi, 0x0803E0D3)) return;
    const arr = abi.read32(0x0803E128);
    for (0..6) |i| {
        abi.write8(arr +% @as(u32, @intCast(i)), 0);
    }
    var slot: u32 = 0;
    while (slot <= 3) : (slot += 1) {
        rt.r[0] = slot;
        if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803E0F1)) return;
        if (slot == 1) {
            const name_id: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
            rt.r[0] = @bitCast(name_id);
            if (!abi.call(state.init.stateReadPoolSlotByteAbi, 0x0803E101)) return;
            var ok = false;
            if ((rt.r[0] & 0xFF) != 0) {
                rt.r[0] = @as(u32, @bitCast(name_id)) & 0xFF;
                if (!abi.call(sprite_anim.spritePoolFindByNameAbi, 0x0803E10D)) return;
                ok = (rt.r[0] & 0xFF) != 0;
            }
            if (!ok) {
                ok = abi.read8(abi.read32(0x0803E124) +% 0x20) != 0;
            }
            abi.write8(arr +% 1, if (ok) 1 else 0);
        } else {
            rt.r[0] = slot;
            if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803E137)) return;
            const name_id: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
            rt.r[0] = @bitCast(name_id);
            if (!abi.call(state.init.stateReadPoolSlotByteAbi, 0x0803E141)) return;
            var ok = false;
            if ((rt.r[0] & 0xFF) != 0) {
                rt.r[0] = @as(u32, @bitCast(name_id)) & 0xFF;
                if (!abi.call(sprite_anim.spritePoolFindByNameAbi, 0x0803E14D)) return;
                ok = (rt.r[0] & 0xFF) != 0;
            }
            abi.write8(arr +% slot, if (ok) 1 else 0);
        }
    }
    rt.recompReturn(saved_lr);
}

fn victoryScreenInitFromSecondary(pop_frame: bool) void {
    rt.r[0] = abi.read32(0x0803FC94);
    if (!abi.call(state.loop.setVBlankCallback, 0x0803FC01)) return;
    rt.r[0] = abi.read32(0x0803FC98);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0803FC07)) return;
    if (!abi.call(proc.procVramSyncStepAbi, 0x0803FC0B)) return;
    if (!abi.call(proc.fadeCommitAndStepAbi, 0x0803FC0F)) return;

    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = 0;
    if (!abi.call(ui.dialogs.uiDlgDmaPaletteUpload12Abi, 0x0803FC19)) return;

    const copy_pairs = [_][3]u32{
        .{ 0x0803FC9C, 0x0803FCA0, 0x0803FC27 },
        .{ 0x0803FCA4, 0x0803FCA8, 0x0803FC31 },
        .{ 0x0803FCAC, 0x0803FCB0, 0x0803FC3B },
        .{ 0x0803FCB4, 0x0803FCB8, 0x0803FC45 },
    };
    inline for (copy_pairs) |pair| {
        rt.r[0] = abi.read32(pair[0]);
        rt.r[1] = abi.read32(pair[1]);
        rt.r[2] = 0x80 << 4;
        if (!dma.copyAutoAbiCall(pair[2])) return;
    }

    if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x0803FC49)) return;
    rt.r[0] = 0;
    if (!unit.records.lookupUnitRecordCall(0x0803FC4F)) return;
    rt.r[0] = 0;
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0803FC55)) return;

    rt.r[0] = abi.read32(0x0803FCBC);
    rt.r[1] = 0xA0 << 1;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0803FC61)) return;

    const flag_ptr = abi.read32(0x0803FCC0);
    abi.write16(flag_ptr, 0);
    if (abi.read8(abi.read32(0x0803FCC4) +% 1) == 3) {
        abi.write16(flag_ptr, 1);
    } else {
        if (!abi.call(world_map.campaignFlowCheckArmyAliveAbi, 0x0803FC73)) return;
        if ((rt.r[0] & 0xFF) == 0) {
            abi.write16(flag_ptr, 1);
        }
    }

    if (pop_frame) {
        abi.popRegsSeq(&.{ 4 });
        abi.popRegsSeq(&.{ 0 });
        rt.r[15] = rt.r[0];
        rt.recompReturn(rt.r[0]);
    }
}

pub fn campaignVictoryScreenInitPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0803FBD4)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(proc.fadeChannelInitAbi, 0x0803FBDB)) return;
    const reg_p = abi.read32(0x0803FC84);
    abi.write8(reg_p, abi.read8(reg_p) | 0xC0);
    abi.write16(abi.read32(0x0803FC88), 0x1F);
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x0803FBEF)) return;
    rt.r[0] = abi.read32(0x0803FC8C);
    if (!abi.call(hw.setVBlankHookAbi, 0x0803FBF5)) return;
    rt.r[0] = abi.read32(0x0803FC90);
    if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x0803FBFB)) return;
    victoryScreenInitFromSecondary(false);
    rt.recompReturn(saved_lr);
}

pub fn campaignVictoryScreenInitSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0803FBFA)) return;
    victoryScreenInitFromSecondary(true);
}

pub fn campaignCoPortraitAndPaletteSetupAbi() callconv(.c) void {
    if (!abi.enter(0x0803B75C)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    const slot8 = @as(u32, abi.read16(obj +% 0x20)) & 0xFF;
    const slot_s16: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x20)));
    const players_pp = abi.read32(0x0803B804);
    const players0 = abi.read32(players_pp);
    abi.write8(abi.read32(0x0803B800), abi.read8(players0 +% @as(u32, @bitCast(slot_s16 *% 0x68)) +% 0x1D));

    const co_id: u32 = abi.read8(players0 +% slot8 *% 0x68 +% 0x1D);
    rt.r[0] = abi.read32(abi.read32(0x0803B808) +% co_id *% 0x24);
    rt.r[1] = abi.read32(0x0803B80C);
    if (!dma.copyVramCheckedCall(0x0803B79D)) return;

    const slot_s16_b: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x20)));
    rt.r[0] = abi.read8(abi.read32(players_pp) +% @as(u32, @bitCast(slot_s16_b *% 0x68)) +% 0x1D);
    if (!abi.call(co.coUnitPalettePtrAbi, 0x0803B7AD)) return;
    rt.r[1] = 0xA0 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0803B7B7)) return;

    rt.r[0] = abi.read32(0x0803B810);
    rt.r[1] = 1;
    if (!proc.spawnProcCall(0x0803B7BF)) return;
    abi.write32(obj +% 0x18, rt.r[0]);

    rt.r[0] = abi.read8(abi.read32(players_pp) +% slot8 *% 0x68 +% 0x1D);
    if (!abi.call(co.coAliasRemapAbi, 0x0803B7CD)) return;
    rt.r[0] = abi.read32(abi.read32(0x0803B814) +% ((rt.r[0] & 0xFF) << 2));
    if (!abi.call(scoring.campaignScoringCopyAndWinFrameAbi, 0x0803B7D9)) return;

    rt.r[0] = abi.read32(0x0803B818);
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0803B7E5)) return;

    const co_tbl = abi.read32(0x0803B81C);
    const flag_s = abi.read32(0x0803B820);
    const co_off: u32 = if (abi.read8(flag_s +% 8) == 0)
        0x124
    else
        @as(u32, abi.read8(abi.read32(players_pp) +% slot8 *% 0x68 +% 0x1D)) *% 0x124;
    const val18: i8 = @bitCast(abi.read8(co_tbl +% co_off +% 0x18));
    if (val18 >= 0 and val18 <= 1) {
        rt.r[0] = abi.read32(0x0803B860);
        rt.r[1] = (((abi.read32(abi.read32(0x0803B864)) & 0xC) >> 2) << 14) +% abi.read32(0x0803B868);
        rt.r[2] = 0x80 << 4;
        if (!dma.enqueueOrCopyAbiCall(0x0803B84D)) return;
        rt.r[13] -%= 4;
        abi.write32(rt.r[13] +% 0, abi.read32(0x0803B874));
        rt.r[0] = abi.read32(0x0803B86C);
        rt.r[1] = abi.read32(0x0803B870);
        rt.r[2] = 0;
        rt.r[3] = 0;
        if (!hw.copyTileRectCall(0x0803B85D)) return;
        rt.r[13] +%= 4;
    } else if (val18 >= 2 and val18 <= 3) {
        rt.r[0] = abi.read32(0x0803B8C0);
        rt.r[1] = (((abi.read32(abi.read32(0x0803B8C4)) & 0xC) >> 2) << 14) +% abi.read32(0x0803B8C8);
        rt.r[2] = 0x80 << 4;
        if (!dma.enqueueOrCopyAbiCall(0x0803B895)) return;
        rt.r[13] -%= 4;
        abi.write32(rt.r[13] +% 0, abi.read32(0x0803B8D4));
        rt.r[0] = abi.read32(0x0803B8CC);
        rt.r[1] = abi.read32(0x0803B8D0);
        rt.r[2] = 0;
        rt.r[3] = 0;
        if (!hw.copyTileRectCall(0x0803B8A5)) return;
        rt.r[13] +%= 4;
    }

    rt.r[0] = if (abi.read8(abi.read32(0x0803B8D8) +% 8) == 0)
        1
    else
        abi.read8(abi.read32(abi.read32(0x0803B8DC)) +% slot8 *% 0x68 +% 0x1D);
    if (!abi.call(co.coAliasRemapAbi, 0x0803B8E7)) return;
    rt.r[0] = ((rt.r[0] & 0xFF) << 5) +% abi.read32(0x0803B92C);
    rt.r[1] = 0x80 << 1;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0803B8F9)) return;
    if (!hw.markDisplayDirtyCall(0x0803B8FD)) return;

    rt.r[0] = abi.read32(0x0803B930);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x0803B905)) return;
    const p2 = rt.r[0];

    const co_off2: u32 = if (abi.read8(abi.read32(0x0803B938) +% 8) == 0)
        0x124
    else
        @as(u32, abi.read8(abi.read32(abi.read32(0x0803B93C)) +% slot8 *% 0x68 +% 0x1D)) *% 0x124;
    switch (abi.read8(abi.read32(0x0803B934) +% co_off2 +% 0x18)) {
        0 => {
            abi.write16(p2 +% 0x1E, 0x18);
            abi.write16(p2 +% 0x20, 0);
        },
        1 => {
            abi.write16(p2 +% 0x1E, @truncate(abi.read32(0x0803B970)));
            abi.write16(p2 +% 0x20, 0);
        },
        2 => {
            abi.write16(p2 +% 0x1E, 0);
            abi.write16(p2 +% 0x20, 0x18);
        },
        3 => {
            abi.write16(p2 +% 0x1E, 0);
            abi.write16(p2 +% 0x20, @truncate(abi.read32(0x0803B9CC)));
        },
        else => {},
    }

    if (!abi.call(ui.dialogs.uiDlgBgTileSetup6Abi, 0x0803B989)) return;
    const reg2 = abi.read32(0x0803B9D0);
    abi.write8(reg2 +% 0, (abi.read8(reg2 +% 0) & 0x3F) | 0x41);
    abi.write8(reg2 +% 1, abi.read8(reg2 +% 1) | 0x1E);
    abi.write16(abi.read32(0x0803B9D4), 0);
    abi.write16(abi.read32(0x0803B9D8), 0x10);
    rt.r[0] = 0xD0;
    if (!abi.call(sound.switchBgmAndSyncVolume, 0x0803B9C1)) return;
    rt.recompReturn(saved_lr);
}

fn panUnitEntryPtr(st: u32) u32 {
    const slot: i32 = @as(i8, @bitCast(abi.read8(st +% 9)));
    const flag: i32 = @as(i8, @bitCast(abi.read8(abi.read32(0x0803CB18) +% @as(u32, abi.read8(abi.read32(st +% 4))))));
    return abi.read32(0x0803CB14) +% @as(u32, @bitCast((slot << 2) +% ((flag -% 1) << 6)));
}

pub fn campaignCameraPanAndResetProcsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C95C)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = 2;
    if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0803C967)) return;

    const pad_pp = abi.read32(0x0803CB0C);
    const st_pp = abi.read32(0x0803CB10);

    if ((abi.read16(abi.read32(pad_pp) +% 2) & 0x60) != 0) {
        if (!sound.playSfxCall(0x67, 0x0803C97B)) return;
        while (true) {
            const st = abi.read32(st_pp);
            var cur: i8 = @bitCast(abi.read8(st +% 9));
            cur -%= 1;
            if (cur < 0) cur = 0xF;
            abi.write8(st +% 9, @bitCast(cur));
            if (abi.read32(panUnitEntryPtr(st)) != 0) break;
        }
    }

    if ((abi.read16(abi.read32(pad_pp) +% 2) & 0x90) != 0) {
        if (!sound.playSfxCall(0x67, 0x0803CA09)) return;
        while (true) {
            const st = abi.read32(st_pp);
            var cur: i8 = @bitCast(abi.read8(st +% 9));
            cur +%= 1;
            if (cur > 0xF) cur = 0;
            abi.write8(st +% 9, @bitCast(cur));
            if (abi.read32(panUnitEntryPtr(st)) != 0) break;
        }
    }

    const st = abi.read32(st_pp);
    const c9 = abi.read8(st +% 9);
    if (abi.read8(st +% 0xA) != c9) {
        abi.write8(st +% 0xA, c9);
        if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0803CA91)) return;
        const map_base = abi.read32(0x0803CB1C);
        var r: u32 = 1;
        while (r <= 7) : (r += 1) {
            var c: u32 = 1;
            while (c <= 0xE) : (c += 1) {
                const st_cur = abi.read32(st_pp);
                const px = @as(u32, abi.read8(st_cur +% 2)) +% c;
                const py = @as(u32, abi.read8(st_cur +% 3)) +% r;
                abi.write16(map_base +% (((py << 5) +% px) << 1), 0xBA << 1);
            }
        }
        rt.r[0] = 0;
        if (!abi.call(proc.bgControlShadowSetAbi, 0x0803CACF)) return;
        rt.r[13] -%= 8;
        abi.write32(rt.r[13] +% 0, 0x80 << 8);
        abi.write32(rt.r[13] +% 4, 0xF8);
        const st2 = abi.read32(st_pp);
        rt.r[0] = @as(u32, abi.read8(st2 +% 2)) +% 1;
        rt.r[1] = @as(u32, abi.read8(st2 +% 3)) +% 1;
        rt.r[2] = map_base;
        rt.r[3] = abi.read32(panUnitEntryPtr(st2));
        if (!abi.call(sprite_anim.winOverlaySecondarySpawnAbi, 0x0803CB0B)) return;
        rt.r[13] +%= 8;
        rt.recompReturn(saved_lr);
        return;
    }

    const btn4 = abi.read16(abi.read32(abi.read32(0x0803CB4C)) +% 4);
    if ((btn4 & 2) != 0) {
        if (!sound.playSfxCall(0x66, 0x0803CB35)) return;
        if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0803CB39)) return;
        if (!abi.call(campaignSpawnChildProcsPairAbi, 0x0803CB3D)) return;
        rt.r[0] = abi.read32(0x0803CB50);
        if (!proc.killProcByCallbackCall(0x0803CB43)) return;
        rt.r[0] = abi.read8(abi.read32(0x0803CB54));
        if (!proc.clearProcSlotCall(0x0803CB4B)) return;
    } else if ((btn4 & 0x100) != 0) {
        rt.r[0] = 0xC;
        if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0803CB69)) return;
        if (rt.r[0] != 2) {
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0803CB71)) return;
            if (!abi.call(campaignSpawnChildProcsPairAbi, 0x0803CB75)) return;
            rt.r[0] = abi.read32(0x0803CBAC);
            if (!proc.killProcByCallbackCall(0x0803CB7B)) return;
            rt.r[0] = abi.read8(abi.read32(0x0803CBB0));
            if (!proc.clearProcSlotCall(0x0803CB83)) return;
            const mhdr = abi.read32(abi.read32(0x0803CBB4));
            const cur = abi.read32(0x0803CBB8);
            const row_off = abi.read16(mhdr +% abi.read32(0x0803CBBC) +% (@as(u32, abi.read16(cur +% 2)) << 1));
            const off = @as(u32, abi.read16(cur +% 0)) +% row_off;
            rt.r[0] = abi.read8(mhdr +% abi.read32(0x0803CBC0) +% off);
            if (!abi.call(ui.screens.uiSpawnOverlayAndRefreshMapAbi, 0x0803CBA5)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

fn briefingPadDpadAndBStep(obj: u32, pad_pp: u32) void {
    const pad = abi.read32(pad_pp);
    if ((abi.read16(pad +% 4) & 2) != 0) {
        abi.write32(obj +% 8, 0);
        return;
    }
    if ((abi.read16(pad +% 2) & 0x40) != 0) {
        const c: i16 = @bitCast(abi.read16(obj +% 0x20));
        if (c > 0) abi.write16(obj +% 0x20, @bitCast(c -% 1));
    }
    if ((abi.read16(abi.read32(pad_pp) +% 2) & 0x80) != 0) {
        const c: i16 = @bitCast(abi.read16(obj +% 0x20));
        if (c <= 1) abi.write16(obj +% 0x20, @bitCast(c +% 1));
    }
}

pub fn campaignFadeOutAndAudioStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803D2F4)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    if (!abi.call(save_flags.campaignFlowNoopCallbackAbi, 0x0803D2FD)) return;
    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x0803D31C);
    if (!dma.copyOamOrTilesCall(0x0803D307)) return;

    const tbl = abi.read32(0x0803D36C);
    var i: u32 = 0;
    while (i <= 2) : (i += 1) {
        const arg0: u32 = if (@as(i32, @intCast(i)) == @as(i16, @bitCast(abi.read16(obj +% 0x20)))) blk: {
            if (!abi.call(proc.fadeProgressQueryAbi, 0x0803D315)) return;
            break :blk rt.r[0] & 0xFF;
        } else 0;
        rt.r[0] = arg0;
        rt.r[1] = ((i << 19) +% (0x80 << 12)) >> 16;
        rt.r[2] = abi.read32(tbl +% (i << 2));
        if (!dma.copyOamOrTilesCall(0x0803D33B)) return;
    }

    rt.r[0] = 0;
    rt.r[1] = ((@as(u32, abi.read16(obj +% 0x20)) << 19) +% (0x80 << 12)) >> 16;
    rt.r[2] = abi.read32(0x0803D370);
    if (!dma.copyOamOrTilesCall(0x0803D359)) return;

    const row: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x20)));
    var pad_pp: u32 = undefined;
    switch (row) {
        0 => {
            pad_pp = abi.read32(0x0803D398);
            if ((abi.read16(abi.read32(pad_pp) +% 4) & 1) != 0) {
                if (!abi.call(ui.screens.uiDispatchPanelCleanupB4F8Abi, 0x0803D397)) return;
                rt.recompReturn(saved_lr);
                return;
            }
        },
        1 => {
            pad_pp = abi.read32(0x0803D3C0);
            const pad = abi.read32(pad_pp);
            const mask: u32 = 0xC0 << 2;
            if ((abi.read16(pad) & mask) == mask and (abi.read16(pad +% 4) & 4) != 0) {
                if (!abi.call(ui.screens.uiDispatchPanelInitB478Abi, 0x0803D3BD)) return;
                rt.recompReturn(saved_lr);
                return;
            }
        },
        2 => {
            pad_pp = abi.read32(0x0803D3EC);
            const pad = abi.read32(pad_pp);
            const mask: u32 = 0xC0 << 2;
            if ((abi.read16(pad) & mask) == mask and (abi.read16(pad +% 4) & 4) != 0) {
                if (!abi.call(campaignResetFieldSpritesShadowAbi, 0x0803D3E5)) return;
                if (!abi.call(sound.fadeOutAudioFEAbi, 0x0803D3E9)) return;
                rt.recompReturn(saved_lr);
                return;
            }
        },
        else => {
            pad_pp = if (row < 0) abi.read32(0x0803D374) else abi.read32(0x0803D380);
        },
    }
    briefingPadDpadAndBStep(obj, pad_pp);
    rt.recompReturn(saved_lr);
}

pub fn campaignBriefingStateHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0803D598)) return;
    if (abi.read8(abi.read32(0x0803D5A8) +% 0x1D) != 0) {
        abi.write16(abi.read32(0x0803D5AC), 1);
    }
    abi.retLr();
}

pub fn campaignSelectStateStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803DFA0)) return;
    const v: i8 = @bitCast(abi.read8(abi.read32(0x0803DFB0)));
    rt.r[0] = if (v != 0) 2 else 1;
    abi.retLr();
}

pub fn campaignSelectStateStepDAbi() callconv(.c) void {
    if (!abi.enter(0x0803E008)) return;
    const v: i8 = @bitCast(abi.read8(abi.read32(0x0803E018) +% 3));
    rt.r[0] = if (v != 0) 2 else 1;
    abi.retLr();
}

pub fn campaignSelectStateStepEAbi() callconv(.c) void {
    if (!abi.enter(0x0803E024)) return;
    rt.r[0] = if (abi.read8(abi.read32(0x0803E030) +% 0x1D) > 1) 1 else 0;
    abi.retLr();
}

pub fn campaignSelectStateStepFAbi() callconv(.c) void {
    if (!abi.enter(0x0803E060)) return;
    rt.r[0] = if (abi.read8(abi.read32(0x0803E06C) +% 0x1D) > 1) 1 else 0;
    abi.retLr();
}

pub fn campaignClearProcSlotStatusAbi() callconv(.c) void {
    if (!abi.enter(0x0803BC0C)) return;
    const saved_lr = rt.r[14];
    if (abi.read16(rt.r[0] +% 0x1C) == abi.read16(abi.read32(0x0803BC24))) {
        rt.r[0] = abi.read8(abi.read32(0x0803BC28));
        if (!proc.clearProcSlotCall(0x0803BC21)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignBriefingTilemapCopyAbi() callconv(.c) void {
    if (!abi.enter(0x0803D450)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(dma.copyBgTilemapBlockA, 0x0803D457)) return;
    if ((abi.read16(abi.read32(0x0803D474)) & (0x80 << 2)) != 0) {
        if (!abi.call(ui.screens.uiSpawnProc3D2C0Abi, 0x0803D46B)) return;
        abi.write16(abi.read32(0x0803D478), 1);
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignBriefingRngDmaSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0803D4FC)) return;
    const saved_lr = rt.r[14];
    if ((abi.read16(abi.read32(0x0803D52C) +% 4) & 9) != 0) {
        if (!sound.playSfxCall(0x71, 0x0803D513)) return;
        rt.r[0] = abi.read8(abi.read32(0x0803D530));
        if (!proc.clearProcSlotCall(0x0803D51B)) return;
    }
    if (!abi.call(math.advanceRngAbi, 0x0803D51F)) return;
    rt.r[0] = 0;
    rt.r[1] = 0x98;
    rt.r[2] = abi.read32(0x0803D534);
    if (!dma.copyOamOrTilesCall(0x0803D529)) return;
    rt.recompReturn(saved_lr);
}

fn selectHelperIsStep2(comptime step_fn: *const fn () callconv(.c) void, comptime ret_addr: u32) void {
    const saved_lr = rt.r[14];
    if (!abi.call(step_fn, ret_addr)) return;
    rt.r[0] = if ((rt.r[0] & 0xFF) == 2) 1 else 0;
    rt.recompReturn(saved_lr);
}

fn selectStateStepFlagByte(flag_ptr: u32, val_ptr: u32) void {
    if (abi.read8(flag_ptr +% 0x1D) <= 1) {
        rt.r[0] = 0;
    } else {
        const v: i8 = @bitCast(abi.read8(val_ptr));
        rt.r[0] = if (v != 0) 2 else 1;
    }
    abi.retLr();
}

pub fn campaignSelectHelperAAbi() callconv(.c) void {
    if (!abi.enter(0x0803DF40)) return;
    selectHelperIsStep2(campaignSelectStateStepDAbi, 0x0803DF47);
}

pub fn campaignSelectHelperBAbi() callconv(.c) void {
    if (!abi.enter(0x0803DF58)) return;
    selectHelperIsStep2(campaignSelectStateStepAAbi, 0x0803DF5F);
}

pub fn campaignSelectHelperCAbi() callconv(.c) void {
    if (!abi.enter(0x0803DF70)) return;
    selectHelperIsStep2(campaignSelectStateStepBAbi, 0x0803DF77);
}

pub fn campaignSelectHelperDAbi() callconv(.c) void {
    if (!abi.enter(0x0803DF88)) return;
    selectHelperIsStep2(campaignSelectStateStepCAbi, 0x0803DF8F);
}

pub fn campaignSelectStateStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803DFB8)) return;
    selectStateStepFlagByte(abi.read32(0x0803DFC4), abi.read32(0x0803DFD8) +% 1);
}

pub fn campaignSelectStateStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803DFE0)) return;
    selectStateStepFlagByte(abi.read32(0x0803DFEC), abi.read32(0x0803E000) +% 2);
}

pub fn campaignSelectStateCheckBit21Abi() callconv(.c) void {
    if (!abi.enter(0x0803E038)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = 6;
    if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803E041)) return;
    rt.r[0] = if ((rt.r[0] & 0xFF) != 0 or abi.read32(abi.read32(0x0803E054) +% 0x14) != 0) 1 else 0;
    rt.recompReturn(saved_lr);
}

pub fn campaignCursorOamQueueStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803B41C)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    abi.write16(obj +% 0x24, abi.read16(obj +% 0x24) +% 0x80);
    const delta_raw: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x24)));
    const step: i32 = @divTrunc(delta_raw, 256);
    const next_pos: i32 = @as(i16, @truncate(@as(i16, @bitCast(abi.read16(obj +% 0x20))) -% step));
    if (next_pos < -0x80) {
        abi.write16(obj +% 0x20, @bitCast(@as(i16, -0x80)));
        abi.write32(obj +% 8, 0);
    } else {
        abi.write16(obj +% 0x20, @bitCast(@as(i16, @truncate(next_pos))));
    }
    rt.r[0] = obj;
    if (!abi.call(map.overlay.mapQueueCursorOamEntryAbi, 0x0803B451)) return;
    if (@as(i16, @bitCast(abi.read16(obj +% 0x1E))) != 0) {
        abi.write16(obj +% 0x1E, 0);
        abi.write32(obj +% 8, 0);
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignAnimatorStepAndClearAAbi() callconv(.c) void {
    if (!abi.enter(0x0803B464)) return;
    const saved_lr = rt.r[14];
    const slot_ptr = abi.read32(0x0803B4D0);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    if (!abi.call(proc.procAnimPosXSetAbi, 0x0803B471)) return;
    const pos: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const target: i32 = @bitCast(abi.read32(0x0803B4D4));
    var next_pos: i32 = @as(i16, @truncate(pos -% @divTrunc(pos +% target, 2)));
    if (next_pos +% target == 1) next_pos = 0x100;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    rt.r[1] = @bitCast(next_pos);
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803B49F)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    rt.r[1] = @bitCast(next_pos);
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803B4A9)) return;
    if (next_pos == 0x100) {
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
        if (!abi.call(proc.procAnimStepAndClearOamAbi, 0x0803B4B9)) return;
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
        rt.r[1] = 1;
        if (!abi.call(proc.procAnimFrameSetAbi, 0x0803B4C3)) return;
        rt.r[0] = abi.read8(slot_ptr);
        if (!proc.clearProcSlotCall(0x0803B4C9)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignAnimatorStepAndClearBAbi() callconv(.c) void {
    if (!abi.enter(0x0803B4F8)) return;
    const saved_lr = rt.r[14];
    const slot_ptr = abi.read32(0x0803B544);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    rt.r[1] = 0;
    if (!abi.call(proc.procAnimFrameSetAbi, 0x0803B507)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    if (!abi.call(proc.procAnimPosXSetAbi, 0x0803B50F)) return;
    const next_pos: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0])))) +% 0x20;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    rt.r[1] = @bitCast(next_pos);
    if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803B525)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    rt.r[1] = @bitCast(next_pos);
    if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803B52F)) return;
    if (next_pos == 0x200) {
        rt.r[0] = abi.read8(slot_ptr);
        if (!proc.clearProcSlotCall(0x0803B53D)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignAnimatorSlotSpawnWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803B5E4)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    while (true) {
        const t: i16 = @bitCast(abi.read16(obj +% 0x1E));
        abi.write16(obj +% 0x1E, @bitCast(t +% 1));
        if (t <= 1) break;
        abi.write16(obj +% 0x1E, 0);
        const pos: i32 = @as(i16, @bitCast(abi.read16(obj +% 0x20)));
        const ch = abi.read8(obj +% 0x26 +% @as(u32, @bitCast(pos)));
        if (ch == 0) {
            abi.write32(obj +% 8, 0);
            break;
        }
        if (ch == 0x20) {
            abi.write16(obj +% 0x20, abi.read16(obj +% 0x20) +% 1);
            abi.write16(obj +% 0x22, abi.read16(obj +% 0x22) +% 8);
            abi.write16(obj +% 0x1E, 2);
            continue;
        }
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(obj +% 0x22)))));
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(obj +% 0x24)))));
        if (!abi.call(campaignAnimatorSlotSpawnPackAbi, 0x0803B62D)) return;
        abi.write16(obj +% 0x20, abi.read16(obj +% 0x20) +% 1);
        abi.write16(obj +% 0x22, abi.read16(obj +% 0x22) +% 0xE);
        abi.write16(obj +% 0x24, abi.read16(obj +% 0x24) +% 1);
        break;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignBgLayersTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x0803BA54)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    const cnt: i16 = @bitCast(abi.read16(obj +% 0x1E));
    abi.write16(obj +% 0x1E, @bitCast(cnt +% 1));
    const p3 = abi.read32(0x0803BA94);
    if (cnt > 8) {
        abi.write16(p3, abi.read16(p3) -% 1);
        const p4 = abi.read32(0x0803BA98);
        abi.write16(p4, abi.read16(p4) +% 1);
        abi.write16(obj +% 0x1E, 0);
    }
    if (abi.read16(p3) == 0) {
        abi.write32(obj +% 8, 0);
        rt.r[0] = abi.read32(0x0803BA9C);
        if (!proc.killProcByCallbackCall(0x0803BA89)) return;
        if (!abi.call(proc.winBoxStyleInitAAbi, 0x0803BA8D)) return;
        if (!hw.markDisplayDirtyCall(0x0803BA91)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignTrigOrbitAnimStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803BD74)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    if (!abi.call(state.init.stateBindAnimatorPaletteAttrAbi, 0x0803BD7F)) return;
    const anim_id: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    abi.write16(obj +% 0x28, @bitCast(anim_id));
    if (anim_id == -1) {
        rt.r[0] = obj;
        if (!abi.call(proc.procWakeByScriptDefAbi, 0x0803BD93)) return;
    }

    rt.r[0] = 0;
    if (!math.cosDegCall(0x0803BD99)) return;
    const sx: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0] << 2))));

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0803BDA5)) return;
    const rx: i32 = @as(i16, @truncate(-%@as(i32, @bitCast(rt.r[0] << 2))));

    rt.r[0] = 0;
    if (!math.sinDegCall(0x0803BDB3)) return;
    const sy: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0] << 2))));

    rt.r[0] = 0;
    if (!math.cosDegCall(0x0803BDBF)) return;
    const ry: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0] << 2))));

    rt.r[13] -%= 4;
    abi.write32(rt.r[13] +% 0, @bitCast(ry));
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(obj +% 0x28)))));
    rt.r[1] = @bitCast(sx);
    rt.r[2] = @bitCast(rx);
    rt.r[3] = @bitCast(sy);
    if (!sprite_anim.stepSpriteAnimCall(0x0803BDD5)) return;
    rt.r[13] +%= 4;
    abi.write16(obj +% 0x24, 0);
    rt.recompReturn(saved_lr);
}

fn refreshViewportAndDisplayCore(
    base_ptr: u32,
    limit: i32,
    comptime ret_dirty: u32,
    comptime ret_bg: u32,
    comptime ret_ter: u32,
    comptime ret_ovl: u32,
) void {
    var i: i32 = 0;
    while (i <= limit) : (i += 1) {
        abi.write16(base_ptr +% (@as(u32, @bitCast(i)) << 1), 0xBA << 1);
    }
    if (!hw.markDisplayDirtyCall(ret_dirty)) return;
    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup2Abi, ret_bg)) return;
    if (!abi.call(map.terrain.refreshViewportTerrainTiles, ret_ter)) return;
    if (!abi.call(map.terrain.refreshViewportOverlayTiles, ret_ovl)) return;
}

pub fn campaignRefreshViewportAndDisplayAAbi() callconv(.c) void {
    if (!abi.enter(0x0803C710)) return;
    const saved_lr = rt.r[14];
    refreshViewportAndDisplayCore(
        abi.read32(0x0803C750),
        @bitCast(abi.read32(0x0803C754)),
        0x0803C737,
        0x0803C743,
        0x0803C747,
        0x0803C74B,
    );
    rt.recompReturn(saved_lr);
}

pub fn campaignRefreshViewportAndDisplayBAbi() callconv(.c) void {
    if (!abi.enter(0x0803C82C)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0803C833)) return;
    refreshViewportAndDisplayCore(
        abi.read32(0x0803C870),
        @bitCast(abi.read32(0x0803C874)),
        0x0803C857,
        0x0803C863,
        0x0803C867,
        0x0803C86B,
    );
    rt.recompReturn(saved_lr);
}

pub fn campaignDrawCursorBracketsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C894)) return;
    const saved_lr = rt.r[14];
    const st = abi.read32(abi.read32(0x0803C8C0));
    const idx: i32 = @as(i8, @bitCast(abi.read8(st +% 9)));
    const off: u32 = @bitCast(idx << 2);
    const tbl1 = abi.read32(0x0803C8BC) +% off;
    const tbl2 = abi.read32(0x0803C8C4) +% off;
    const x_off = abi.read8(tbl1);
    const y = abi.read8(tbl1 +% 2);
    var w: u32 = abi.read8(tbl2);
    const h = abi.read8(tbl2 +% 2);
    if (idx == 4 or idx == 11) {
        const unit_type: u32 = abi.read8(abi.read32(st +% 4));
        const pool = if (idx == 4) abi.read32(0x0803C8D8) +% 4 else abi.read32(0x0803C914) +% 8;
        rt.r[0] = abi.read32(unit_type *% 0x70 +% pool);
        if (!abi.call(state.init.stateCursorBracketCountQueryAbi, 0x0803C8F3)) return;
        w = (rt.r[0] +% 8) & 0xFF;
    }
    rt.r[0] = (@as(u32, abi.read8(abi.read32(abi.read32(0x0803C918)))) +% x_off) & 0xFF;
    rt.r[1] = y;
    rt.r[2] = w;
    rt.r[3] = h;
    if (!abi.call(map.cursor_fog.drawCursorCornerBrackets, 0x0803C90D)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignBriefingStepTransitionAAbi() callconv(.c) void {
    if (!abi.enter(0x0803D398)) return;
    const obj = rt.r[5];
    const pad_pp = abi.read32(0x0803D3C0);
    const pad = abi.read32(pad_pp);
    const mask: u32 = 0xC0 << 2;
    if ((abi.read16(pad +% 0) & mask) == mask and (abi.read16(pad +% 4) & 4) != 0) {
        if (!abi.call(ui.screens.uiDispatchPanelInitB478Abi, 0x0803D3BD)) return;
    } else if ((abi.read16(pad +% 4) & 2) != 0) {
        abi.write32(obj +% 8, 0);
    } else {
        if ((abi.read16(pad +% 2) & 0x40) != 0) {
            const c: i16 = @bitCast(abi.read16(obj +% 0x20));
            if (c > 0) abi.write16(obj +% 0x20, @bitCast(c -% 1));
        }
        if ((abi.read16(abi.read32(pad_pp) +% 2) & 0x80) != 0) {
            const c: i16 = @bitCast(abi.read16(obj +% 0x20));
            if (c <= 1) abi.write16(obj +% 0x20, @bitCast(c +% 1));
        }
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn campaignBriefingStepTransitionBAbi() callconv(.c) void {
    if (!abi.enter(0x0803D47C)) return;
    const saved_lr = rt.r[14];
    const obj = rt.r[0];
    if ((abi.read16(abi.read32(abi.read32(0x0803D4AC))) & 4) == 0) {
        rt.r[0] = obj;
        if (!abi.call(proc.procWakeByScriptDefAbi, 0x0803D4BB)) return;
    } else {
        const cnt: i16 = @bitCast(abi.read16(obj +% 0x1E));
        abi.write16(obj +% 0x1E, @bitCast(cnt +% 1));
        if (cnt +% 1 > 0x5A) {
            if (!abi.call(ui.screens.uiSpawnProc3D44CAbi, 0x0803D4A1)) return;
            rt.r[0] = abi.read8(abi.read32(0x0803D4B0));
            if (!proc.clearProcSlotCall(0x0803D4A9)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignAnimatorCoordOffsetSetAbi() callconv(.c) void {
    if (!abi.enter(0x0803D628)) return;
    const saved_lr = rt.r[14];
    const slot_ptr = abi.read32(0x0803D67C);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    if (!abi.call(proc.procAnimOffsetAddAbi, 0x0803D635)) return;
    const res1: i32 = @bitCast(rt.r[0]);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(res1))) +% 0x10);
    if (!abi.call(sprite_anim.animSetField40Abi, 0x0803D649)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
    if (!abi.call(proc.procAnimPosXSetAbi, 0x0803D651)) return;
    const pos_x: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    if (pos_x != 0x80) {
        const adj: i32 = @as(i16, @truncate(pos_x -% 0x10));
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
        rt.r[1] = @bitCast(adj);
        if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803D66B)) return;
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(slot_ptr)))));
        rt.r[1] = @bitCast(adj);
        if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803D675)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignSelectCallbackInvokeR0Abi() callconv(.c) void {
    if (!abi.enter(0x0803E074)) return;
    const saved_lr = rt.r[14];
    const tbl_pp = abi.read32(0x0803E0C0);
    const target = abi.read8(abi.read32(0x0803E0C4)) & 0x7F;
    var i: u32 = 0;
    while (true) {
        const entry = abi.read32(tbl_pp) +% i *% 20;
        const id = abi.read8(entry);
        if (id == 0xFF) break;
        if (id == target) {
            rt.r[0] = abi.read32(entry +% 8);
            if (!abi.call(math.callViaR0, 0x0803E0A3)) return;
        }
        i = (i +% 1) & 0xFF;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignSubmenuCompletionCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0803E4A0)) return;
    const limit: u32 = abi.read8(abi.read32(abi.read32(0x0803E504)));
    const flag_tbl = abi.read32(0x0803E508);
    if (limit >= 1) {
        for (1..limit + 1) |i| {
            abi.write8(flag_tbl +% @as(u32, @intCast(i)), 1);
        }
    }
    if (limit + 1 <= 4) {
        for (limit + 1..5) |i| {
            abi.write8(flag_tbl +% @as(u32, @intCast(i)), 0);
        }
    }
    const base = abi.read32(0x0803E50C);
    const val = abi.read32(0x0803E510);
    for (1..5) |i| {
        abi.write32(base +% 0x10 +% (@as(u32, @intCast(i)) << 2), val);
        abi.write32(base +% 0x28, 0xFA << 2);
    }
    abi.retLr();
}

pub fn campaignObjBranchTailAAbi() callconv(.c) void { abi.bxRegLegacy(0x0803FCF6, 0); }

pub fn campaignObjBranchTailBAbi() callconv(.c) void { abi.bxRegLegacy(0x0803FD02, 0); }

pub fn campaignObjBranchTailCAbi() callconv(.c) void { abi.bxRegLegacy(0x0803FD1A, 0); }
